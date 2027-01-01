"""Focused transfer probe for upstream #317 (102566d1), not historical backfill.

Source diagnostics, real execution, compiler graph verdicts and kernel replay
are separate evidence. A refusal or rejected source without a graph is not
a replayed proof. No Z3 proof credit and no solver witness is produced here.
"""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[3]
BAD = ROOT / "tests/compile_fail/own/live_view_pattern_move.and"
GOOD = ROOT / "tests/run/own/live_view_pattern_other_part.and"
OUT = GOOD.with_suffix(".out")
NEGATIVE = dict(zip(
    ("field", "tuple", "or_else", "text_view", "whole", "nested",
     "enclosing", "in_loop", "in_branch"),
    ((28, 15), (36, 12), (44, 16), (52, 15), (60, 15), (68, 22),
     (76, 15), (85, 19), (95, 19))))
POSITIVE = ("other_part", "used_before", "copied", "borrowed")


def sha(data):
    return hashlib.sha256(data).hexdigest()


def isolate(source, names, selected):
    # Retain declarations/helpers and line numbers; blank other cases.
    starts = list(re.finditer(r"^fn (\w+)\(", source, re.M))
    index = {m[1]: i for i, m in enumerate(starts)}
    assert tuple(m[1] for m in starts if m[1] in names) == tuple(names)
    assert starts[-1][1] == "main"
    parts = [source[:starts[index[names[0]]].start()]]
    for name in names:
        i = index[name]
        body = source[starts[i].start():starts[i+1].start()]
        parts.append(body if name == selected else "\n" * body.count("\n"))
    arg = "true" if selected == "in_branch" else ""
    parts.append(f"fn main() {{ {selected}({arg}) }}\n")
    return "".join(parts)


def diagnostic_ok(path, got, expected):
    if got.returncode != 1 or got.stdout:
        return False
    rows = []
    for line in got.stderr.decode("utf-8", errors="replace").splitlines():
        m = re.fullmatch(r"(.+):(\d+):(\d+): error\[(E\d+)\]: .*", line)
        if not m or (ROOT / m[1]).resolve() != path.resolve():
            return False
        rows.append((int(m[2]), int(m[3]), m[4]))
    return sorted(rows) == sorted((line, col, "E0603") for line, col in expected)


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("compiler", type=Path)
    ap.add_argument("--output", type=Path)
    ap.add_argument("--observe-only", action="store_true",
                    help="skip kernel replay; still report failures and pending graphs")
    args = ap.parse_args()
    compiler = args.compiler.resolve(strict=True)
    evidence = {"compiler_sha256": sha(compiler.read_bytes()),
                "upstream": "102566d1b09ac1e55df511da6a5e46665a976e1c",
                "inputs_sha256": {str(p.relative_to(ROOT)): sha(p.read_bytes())
                                  for p in (BAD, GOOD, OUT)},
                "checks": {}, "graphs": {}, "blockers": []}
    blockers = evidence["blockers"]
    graphs = []
    with tempfile.TemporaryDirectory(prefix="live-pattern-move-") as work:
        tmp = Path(work)
        env = dict(os.environ, ANDLANG_STD_DIR=str(ROOT/"std"),
                   ANDLANG_RUNTIME_DIR=str(ROOT/"runtime"), ANDLANG_CACHE_DIR=str(tmp/"cache"))

        def run(key, cmd, path):
            argv = [str(compiler), cmd, "--error-format=short", str(path)]
            if cmd in ("interp", "run"):
                argv += ["--"]
            try:
                r = subprocess.run(argv, cwd=ROOT, env=env, capture_output=True, timeout=180)
            except (OSError, subprocess.TimeoutExpired) as e:
                blockers.append(f"{key}: {e}")
                return None
            evidence["checks"][key] = {
                "status": r.returncode, "stdout": r.stdout.decode("utf-8", errors="replace"),
                "stderr": r.stderr.decode("utf-8", errors="replace")}
            return r

        r = run("all_negative_check", "check", BAD)
        if r is None or not diagnostic_ok(BAD, r, NEGATIVE.values()):
            blockers.append("exact nine negative E0603 diagnostics")
        for cmd in ("interp", "run"):
            r = run("all_positive_" + cmd, cmd, GOOD)
            if r is None or (r.returncode, r.stdout, r.stderr) != (0, OUT.read_bytes(), b""):
                blockers.append("legal neighbor " + cmd + " output")

        for original, names, want in ((BAD, tuple(NEGATIVE), "false"),
                                      (GOOD, POSITIVE, "true")):
            for name in names:
                source = isolate(original.read_text(), names, name)
                path = tmp / (name + ".and")
                path.write_text(source)
                c = run(name + "_check", "check", path)
                match = c is not None and (
                    diagnostic_ok(path, c, [NEGATIVE[name]]) if want == "false"
                    else (c.returncode, c.stdout, c.stderr) == (0, b"", b""))
                if not match:
                    blockers.append(name + ": isolated source check")
                run(name + "_census", "oc-census", path)
                o = run(name + "_oc", "oc", path)
                row = {"source_sha256": sha(source.encode()), "expected": want,
                       "kernel": "pending", "graph_sha256": None}
                evidence["graphs"][name] = row
                if o is None:
                    blockers.append(name + ": no graph observation")
                    continue
                row["export_status"] = o.returncode
                row["graph_sha256"] = sha(o.stdout) if o.stdout else None
                verdict = re.findall(rb"main_rows result after = (true|false)\.", o.stdout)
                row["compiler_verdict"] = [v.decode() for v in verdict]
                stderr_ok = (not o.stderr if want == "true" else
                             re.fullmatch(rb"ownership: rejected at PC [0-9]+ \(function [0-9]+\)\n", o.stderr) is not None)
                if o.returncode != 0 or not stderr_ok or verdict != [want.encode()]:
                    blockers.append(name + ": missing, conditional or disagreeing graph")
                    continue
                if not match:
                    blockers.append(name + ": graph not credited without source check")
                    continue
                graphs.append((name, want, o.stdout))

    if args.observe_only:
        blockers.append("kernel replay not requested")
    elif not (shutil.which("rocq") and shutil.which("lean")):
        blockers.append("pinned Rocq and Lean required for kernel replay")
    elif graphs:
        try:
            from foreign_calls import replay
            with tempfile.TemporaryDirectory(prefix="live-pattern-kernel-") as work:
                old = Path.cwd()
                try:
                    os.chdir(work)
                    replay(graphs)
                finally:
                    os.chdir(old)
            for name, _, _ in graphs:
                evidence["graphs"][name]["kernel"] = "concrete_caller_graph_replayed"
        except (OSError, subprocess.SubprocessError, AssertionError, ValueError, ImportError) as e:
            blockers.append("kernel replay failed: " + str(e))
    if any(r["kernel"] == "pending" for r in evidence["graphs"].values()):
        blockers.append("one or more isolated graphs remain unreplayed")
    result = json.dumps(evidence, indent=2, sort_keys=True) + "\n"
    if args.output:
        args.output.write_text(result)
    else:
        print(result, end="")
    if blockers:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
