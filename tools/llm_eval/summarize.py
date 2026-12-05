#!/usr/bin/env python3
"""Summarizes LLM eval runs (run_eval.py --condition agent) for the
report: pass@1 zero-shot and with compiler feedback, compile rates, the
error codes of failing first answers, tokens, and the Andlang/Rust ratio
on the problems both languages have.

    python3 tools/llm_eval/summarize.py --and DIR --rs DIR [--json OUT]

pass@1 is the unbiased estimator with n samples per problem (the mean of
c/n, which for k = 1 is the fraction of passing samples per problem).
"""

import argparse
import collections
import json
import pathlib


def load(d):
    rows = [json.loads(l) for l in open(pathlib.Path(d) / "samples.jsonl")]
    by = collections.defaultdict(list)
    for r in rows:
        by[r["name"]].append(r)
    return by


def pass_at_1(by, key, names):
    vals = [sum(r[key] for r in by[n]) / len(by[n]) for n in names if by[n]]
    return sum(vals) / len(vals) if vals else 0.0


def stats(by, names):
    rows = [r for n in names for r in by[n]]
    first_codes = collections.Counter()
    for r in rows:
        if not r["first_passed"]:
            first_codes.update(set(r["first_error_codes"] or []))
    tokens = [sum(u.get("completion_tokens", 0) for u in r["usage"]) for r in rows]
    first_tokens = [r["usage"][0].get("completion_tokens", 0) for r in rows if r["usage"]]
    truncated = sum(1 for r in rows for x in r["round_log"] if x["finish"] == "length")
    return {
        "problems": len(names), "samples": len(rows),
        "zero_shot_pass_at_1": pass_at_1(by, "first_passed", names),
        "agent_pass_at_1": pass_at_1(by, "passed", names),
        "zero_shot_compile_rate": sum(r["first_compiled"] for r in rows) / len(rows),
        "agent_compile_rate": sum(r["compiled"] for r in rows) / len(rows),
        "repaired": sum(1 for r in rows if r["passed"] and not r["first_passed"]),
        "first_answer_compile_errors": sum(1 for r in rows if r["first_error_codes"]),
        "first_error_codes": dict(first_codes.most_common()),
        "mean_completion_tokens_first_answer": sum(first_tokens) / max(1, len(first_tokens)),
        "mean_completion_tokens_all_rounds": sum(tokens) / max(1, len(tokens)),
        "answers_cut_off_at_max_tokens": truncated,
        "port_gaps": sorted({r["port_gap"].splitlines()[0] for r in rows if r.get("port_gap")}),
    }


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--and", dest="andlang", required=True)
    ap.add_argument("--rs", required=True)
    ap.add_argument("--json")
    args = ap.parse_args()
    a, r = load(args.andlang), load(args.rs)
    shared = sorted(set(a) & set(r))
    out = {"andlang_all": stats(a, sorted(a)), "rust_all": stats(r, sorted(r)),
           "andlang_shared": stats(a, shared), "rust_shared": stats(r, shared)}
    for cond in ("zero_shot", "agent"):
        rs = out["rust_shared"][f"{cond}_pass_at_1"]
        out[f"{cond}_ratio_vs_rust"] = out["andlang_shared"][f"{cond}_pass_at_1"] / rs if rs else None
    out["andlang_agent_vs_rust_zero_shot"] = (out["andlang_shared"]["agent_pass_at_1"]
                                              / out["rust_shared"]["zero_shot_pass_at_1"])
    print(json.dumps(out, indent=1))
    if args.json:
        pathlib.Path(args.json).write_text(json.dumps(out, indent=1) + "\n")


if __name__ == "__main__":
    main()
