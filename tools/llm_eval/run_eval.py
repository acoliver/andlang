#!/usr/bin/env python3
"""Runs the HumanEval part of the LLM eval (docs/evals/llm.md) against a
model behind an OpenAI-compatible endpoint, configured by an llxprt
profile (its base URL, model, key and sampling parameters).

    python3 tools/llm_eval/run_eval.py --profile PROFILE.json \
        --prompts DIR --lang and|rs --condition zero|agent \
        --out DIR [--samples N] [--jobs J] [--effort high] [--max-tokens N]

Conditions (llm.md):
  zero   one answer per sample. For Andlang the system message is the
         core language reference (docs/spec/core/language.md); Rust gets
         no extra context.
  agent  as zero (whose result is also recorded, as `first_passed`),
         then up to --rounds rounds of compiler feedback: while
         the function does not compile (checked with an empty `main`, so
         the tests are never shown), its diagnostics are sent back and
         the model answers again. Andlang feedback is `andlang check
         --format=json`; Rust feedback is rustc's short format.

A sample passes when the function compiles together with the translated
tests and the program exits with status 0 within the time limit.
Andlang programs are built and run by --andlang (the self-hosted
compiler for the v0.1 results), checked for feedback by --andlang-check
(stage0, which has the JSON format). Writes one JSON line per sample to
OUT/samples.jsonl (resumable: finished samples are skipped) and prints a
summary; summarize.py turns the samples into the report's tables.
"""

import argparse
import json
import os
import pathlib
import re
import shutil
import subprocess
import sys
import tempfile
import threading
import time
import urllib.request
from concurrent.futures import ThreadPoolExecutor

ROOT = pathlib.Path(__file__).resolve().parents[2]
LANG_NAME = {"and": "Andlang", "rs": "Rust"}
FENCE = {"and": "andlang", "rs": "rust"}


def load_profile(path):
    d = json.loads(pathlib.Path(path).read_text())
    e = d["ephemeralSettings"]
    return {"url": e["base-url"].rstrip("/") + "/chat/completions", "key": e.get("auth-key", ""),
            "model": d["model"], "params": d.get("modelParams", {})}


def chat(profile, messages, max_tokens, effort, timeout=1800):
    p = profile["params"]
    body = {"model": profile["model"], "messages": messages, "max_tokens": max_tokens,
            "temperature": p.get("temperature", 0.2), "top_p": p.get("top_p", 1.0)}
    for k in ("top_k", "min_p", "presence_penalty", "repetition_penalty", "thinking_token_budget"):
        if k in p:
            body[k] = p[k]
    if effort:
        body["reasoning_effort"] = effort
    req = urllib.request.Request(profile["url"], data=json.dumps(body).encode(),
                                 headers={"Content-Type": "application/json",
                                          "Authorization": "Bearer " + profile["key"]})
    for attempt in range(4):
        try:
            t = time.time()
            r = json.load(urllib.request.urlopen(req, timeout=timeout))
            m = r["choices"][0]["message"]
            return {"content": m.get("content") or "", "usage": r.get("usage", {}),
                    "finish": r["choices"][0].get("finish_reason"), "seconds": time.time() - t}
        except Exception as e:  # transient server errors: retry
            if attempt == 3:
                return {"content": "", "usage": {}, "finish": f"error: {e}", "seconds": 0.0}
            time.sleep(10 * (attempt + 1))


REFERENCE = ROOT / "docs/spec/core/language.md"


def system_message(lang, reference=None):
    if lang == "and":
        spec = (reference or REFERENCE).read_text()
        return ("Andlang is a new programming language. This is its reference:\n\n" + spec)
    return None


def task_message(lang, prompt):
    name = LANG_NAME[lang]
    return (f"Complete the following {name} function. Reply with the complete function (its "
            f"documentation comment and signature unchanged, and its body) in one ```{FENCE[lang]} "
            f"code block. You may add helper functions before it. Do not write a `main` function "
            f"or tests.\n\n```{FENCE[lang]}\n{prompt}```")


def extract_code(text):
    blocks = re.findall(r"```[a-zA-Z]*\n(.*?)```", text, re.S)
    if blocks:
        return max(blocks, key=len)
    return text


def with_prefix(code, prompt):
    """The model's function with the prompt's lines before its
    documentation comment (Rust's `use std::collections::HashMap;`) if the
    answer left them out, as a completion of the prompt would have them."""
    lead = prompt.split("///", 1)[0].strip()
    if lead and lead not in code:
        return lead + "\n\n" + code
    return code


def tests_body(tests):
    # The translated tests start with the function's closing brace (the
    # stop word); the model's answer already closes it.
    return tests.split("\n", 1)[1]


class Toolchain:
    def __init__(self, args):
        self.andlang, self.check = args.andlang, args.andlang_check
        self.timeout = args.run_timeout
        self.cache = tempfile.mkdtemp(prefix="llm-eval-cache-")

    def run(self, cmd, timeout, cwd=None):
        env = dict(os.environ, ANDLANG_CACHE_DIR=self.cache)
        try:
            r = subprocess.run(cmd, capture_output=True, text=True, timeout=timeout, env=env, cwd=cwd)
            return r.returncode, r.stdout, r.stderr
        except subprocess.TimeoutExpired:
            return None, "", "timeout"

    def feedback(self, lang, code, name, work):
        """Compiler diagnostics for the function alone (no tests), or None.
        `main` names the function, so an answer without it does not pass."""
        if lang == "and":
            f = work / "check.and"
            f.write_text(code + f"\n\nfn main() {{\n    const _ = {name}\n}}\n")
            rc, out, err = self.run([self.check, "check", "--format=json", str(f)], 120)
            return None if rc == 0 else (out + err).strip()
        f = work / "check.rs"
        f.write_text(code + f"\n\nfn main() {{\n    let _ = {name};\n}}\n")
        rc, _, err = self.run(["rustc", "--edition", "2021", "--error-format=short", "--emit=metadata",
                               "-A", "warnings", "-o", str(work / "check.rmeta"), str(f)], 120)
        return None if rc == 0 else err.strip()

    def execute(self, lang, code, tests, work):
        """(compiled, passed, detail) for the function with its tests."""
        src = work / ("main.and" if lang == "and" else "main.rs")
        exe = work / "main"
        src.write_text(code + "\n" + tests_body(tests))
        gap = None
        if lang == "and":
            rc, _, err = self.run([self.andlang, "build", "--error-format=short", str(src), "-o", str(exe)], 300)
            if rc == 3 and "not yet ported" in err:
                # A path the self-hosted compiler does not have yet: stage0
                # gives what it would, and the gap is recorded.
                gap = err.strip()
                rc, _, err = self.run([self.check, "build", "--error-format=short", str(src), "-o", str(exe)], 300)
        else:
            rc, _, err = self.run(["rustc", "--edition", "2021", "-A", "warnings", "-o", str(exe), str(src)], 300)
        if rc != 0:
            return False, False, err.strip()[-2000:], gap
        rc, _, err = self.run([str(exe)], self.timeout)
        return True, rc == 0, ("" if rc == 0 else err.strip()[-2000:] or f"status {rc}"), gap


def error_codes(lang, diagnostics):
    if not diagnostics:
        return []
    if lang == "and":
        codes = []
        for line in diagnostics.splitlines():
            try:
                d = json.loads(line)
            except ValueError:
                continue
            if d.get("severity") == "error":
                codes.append(d.get("code"))
        return codes
    return re.findall(r"error\[(E\d+)\]", diagnostics) or (["error"] if "error" in diagnostics else [])


def sample(args, profile, tools, problem, k):
    lang = problem["language"]
    work = pathlib.Path(tempfile.mkdtemp(prefix="llm-eval-"))
    messages = []
    sm = system_message(lang, args.reference)
    if sm:
        messages.append({"role": "system", "content": sm})
    messages.append({"role": "user", "content": task_message(lang, problem["prompt"])})
    rounds, first_codes, usage, seconds = [], None, [], 0.0
    rounds_allowed = args.rounds if args.condition == "agent" else 0
    code = ""
    for r in range(rounds_allowed + 1):
        reply = chat(profile, messages, args.max_tokens, args.effort)
        usage.append(reply["usage"])
        seconds += reply["seconds"]
        code = with_prefix(extract_code(reply["content"]), problem["prompt"])
        diag = tools.feedback(lang, code, problem["name"].split("_", 2)[2], work)
        codes = error_codes(lang, diag)
        if first_codes is None:
            first_codes, first_code, first_diag = codes, code, (diag or "")[:3000]
        rounds.append({"finish": reply["finish"], "compiles_alone": diag is None, "codes": codes})
        if diag is None or r == rounds_allowed:
            break
        messages.append({"role": "assistant", "content": reply["content"]})
        messages.append({"role": "user", "content":
                         "The compiler rejected the function:\n\n```\n" + diag[:6000] + "\n```\n\n"
                         f"Reply with the complete corrected function in one ```{FENCE[lang]} code block."})
    compiled, passed, detail, gap = tools.execute(lang, code, problem["tests"], work)
    # The first answer is the zero-shot answer: the agent condition also
    # records whether it passed.
    first = (compiled, passed) if len(rounds) == 1 else tools.execute(lang, first_code, problem["tests"], work)[:2]
    shutil.rmtree(work, ignore_errors=True)
    return {"name": problem["name"], "lang": lang, "condition": args.condition, "sample": k,
            "passed": passed, "compiled": compiled, "first_passed": first[1], "first_compiled": first[0],
            "rounds": len(rounds), "round_log": rounds, "port_gap": gap,
            "first_error_codes": first_codes, "first_diagnostics": first_diag, "detail": detail[:1500], "code": code,
            "usage": usage, "seconds": round(seconds, 1)}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--profile", required=True)
    ap.add_argument("--prompts", required=True, type=pathlib.Path)
    ap.add_argument("--lang", required=True, choices=["and", "rs"])
    ap.add_argument("--condition", required=True, choices=["zero", "agent"])
    ap.add_argument("--out", required=True, type=pathlib.Path)
    ap.add_argument("--samples", type=int, default=1)
    ap.add_argument("--jobs", type=int, default=4)
    ap.add_argument("--rounds", type=int, default=3)
    ap.add_argument("--effort", default="high")
    ap.add_argument("--max-tokens", type=int, default=16384)
    ap.add_argument("--run-timeout", type=int, default=15)
    ap.add_argument("--andlang", default=str(ROOT / "target/release/andlang"))
    ap.add_argument("--andlang-check", default=str(ROOT / "target/release/andlang"),
                    help="stage0: JSON feedback, and builds the self-hosted compiler has not ported")
    ap.add_argument("--only", nargs="*", help="problem names (default: all)")
    ap.add_argument("--reference", type=pathlib.Path, default=REFERENCE,
                    help="the Andlang reference sent as the system message (default: the core reference)")
    args = ap.parse_args()
    profile = load_profile(args.profile)
    problems = [json.loads(l) for l in open(args.prompts / f"humaneval-{args.lang}.jsonl")]
    if args.only:
        problems = [p for p in problems if p["name"] in args.only]
    args.out.mkdir(parents=True, exist_ok=True)
    out_file = args.out / "samples.jsonl"
    done = set()
    if out_file.exists():
        for line in open(out_file):
            s = json.loads(line)
            done.add((s["name"], s["sample"]))
    todo = [(p, k) for p in problems for k in range(args.samples) if (p["name"], k) not in done]
    meta = {"profile_model": profile["model"], "params": profile["params"], "effort": args.effort,
            "max_tokens": args.max_tokens, "rounds": args.rounds, "lang": args.lang,
            "condition": args.condition, "samples": args.samples, "problems": len(problems),
            "reference": str(args.reference)}
    (args.out / "config.json").write_text(json.dumps(meta, indent=1) + "\n")
    tools = Toolchain(args)
    lock = threading.Lock()
    count = [len(done), 0]

    def one(item):
        p, k = item
        s = sample(args, profile, tools, p, k)
        with lock:
            with open(out_file, "a") as f:
                f.write(json.dumps(s) + "\n")
            count[0] += 1
            count[1] += s["passed"]
            print(f"[{count[0]}/{len(problems) * args.samples}] {s['name']}#{k} "
                  f"{'PASS' if s['passed'] else 'fail'} rounds={s['rounds']} {s['seconds']}s", flush=True)

    with ThreadPoolExecutor(args.jobs) as ex:
        list(ex.map(one, todo))
    shutil.rmtree(tools.cache, ignore_errors=True)
    rows = [json.loads(l) for l in open(out_file)]
    passed = sum(r["passed"] for r in rows)
    print(f"{args.lang} {args.condition}: {passed}/{len(rows)} samples passed")


if __name__ == "__main__":
    main()
