"""Focused replay of new cleanup and branch-pattern fixtures at aea77792.

Source checks and real interpreter/native output are distinct from ownership
graph verdicts. Only an unconditional compiler graph with the expected verdict
is eligible for independent kernel replay. No proof credit for refusals.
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
PINS = {
    "stage0/tests/ownership_batches/patterns.rs": "c2ce48493a444aa77d1eeeddbdd08e9eb483d3d73f55665e6dad01e5db5c6c5f",
    "stage0/tests/ownership_rules.rs": "2f116ed93473a193c9f1bb7e7eb75f0c3a6c6c15122c36f1249261fcba723a64",
    "tests/compile_fail/drop/pattern_drop_moves.and": "5b2315dbd54d4a14ccbc0dd113852579f1a4dee955ae690ef4fabb2afe16c7f0",
    "tests/run/drop/operand_jump.and": "eb5040b1f865a526ca790ad0fccd9a3fd31e7f91dfe1e8d01b76e74c380c7ee9",
    "tests/run/drop/operand_jump.out": "0a2b1871a497712a08945a6b36455839e6f16601e38e66155c6a5cc7733bc3a7",
    "tests/run/drop/pattern_drop_whole.and": "63a7712ff8f78cc173c3a505e2a92bf425f41859b60a2cc12c1d2b3ba2ed7767",
    "tests/run/drop/pattern_drop_whole.out": "44074f2c4d57cb16aa202c71ae59a5de06fa6dc403a10091a1dff5c11b597465",
    "tests/run/drop/take_temporary.and": "053c6e473867b99dc7ba58cd9075f21cfe8c06b5c7af5277fa9b0d331195a208",
    "tests/run/drop/take_temporary.out": "5429f30cc09a227744f19a80baebf383470f0a9ad808b3c1b1fa0c45a12d908a",
    "tests/run/own/let_else_unmatched.and": "ef8230d45e06f6a6c2cd8de33a6d56e2151ee14107eadf7bb275de4d4b714f4b",
    "tests/run/own/let_else_unmatched.out": "5f9e69329fbb9aa1a59fe3b8a30ef4d0b13e3e0d8db7b63c80aafa7b26c8148c"
}
BAD = "tests/compile_fail/drop/pattern_drop_moves.and"
DIAGS = ((32,19), (33,25), (37,14), (41,14), (45,23), (48,28))
RUNS = ("tests/run/drop/operand_jump.and", "tests/run/drop/pattern_drop_whole.and",
        "tests/run/drop/take_temporary.and", "tests/run/own/let_else_unmatched.and")
PATTERNS = "stage0/tests/ownership_batches/patterns.rs"
RULES = "stage0/tests/ownership_rules.rs"
# Only rows introduced or reclassified in this upstream interval.
CASES = {
    "b36_r_guard_binds_right_of_and": (PATTERNS, "LegalPending", "3"),
    "b36_r_guard_binds_second_test": (PATTERNS, "LegalPending", "7"),
    "b36_r_guard_owned_right_of_and": (PATTERNS, "LegalPending", "1"),
    "s5k_f_second_binding_used_in_body": (PATTERNS, "LegalPending", "5"),
    "b24_t_let_else_reads_unmatched": (RULES, "LegalPending", "2"),
    "b24_t_let_else_takes_unmatched": (RULES, "LegalPending", "2"),
    "b24_t_let_else_other_variant": (RULES, "LegalPending", "5"),
    "b24_t_let_else_second_part_fails": (RULES, "LegalPending", "2"),
    "b24_f_let_else_take_in_test": (RULES, "Illegal", None),
    "b24_f_let_else_reads_after_match": (RULES, "Illegal", None),
    "b24_t_guard_is_binding_in_body": (RULES, "Legal", "2"),
    "ic_ref_guard_assign_join": (RULES, "LegalPending", "1"),
    "ic_ref_guard_bind_join": (RULES, "LegalPending", "x"),
}


def digest(b):
    return hashlib.sha256(b).hexdigest()


def inputs():
    for p, h in PINS.items():
        if digest((ROOT/p).read_bytes()) != h:
            raise ValueError(f"changed upstream input: {p}")
    sources = {}
    for name, (file, pin, output) in CASES.items():
        q = r'"(?:[^"\\]|\\.)*"'
        matches = re.findall(r'\("' + re.escape(name) + r'",\s*(' + q + r'),\s*(\w+)\b',
                             (ROOT/file).read_text())
        if len(matches) != 1 or matches[0][1] != pin:
            raise ValueError(f"changed or ambiguous upstream case: {name}")
        sources[name] = json.loads(matches[0][0])
    return sources


def diagnostics(path, r):
    rows = []
    for line in r.stderr.decode("utf-8", "replace").splitlines():
        m = re.fullmatch(r"(.+):(\d+):(\d+): error\[(E\d+)\]: .*", line)
        if not m or (ROOT/m[1]).resolve() != path.resolve():
            return None
        rows.append((int(m[2]), int(m[3]), m[4]))
    return sorted(rows)


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("compiler", type=Path)
    ap.add_argument("--runtime-only", action="store_true",
                    help="require source and execution checks only, not graph evidence")
    ap.add_argument("--output", type=Path)
    args = ap.parse_args()
    compiler = args.compiler.resolve(strict=True)
    evidence = {"upstream": "aea77792cc0b7db7d82ed2b7eb0af3bd449ffab9",
                "compiler_sha256": digest(compiler.read_bytes()),
                "observations": {}, "graphs": {}, "blockers": []}
    errors = evidence["blockers"]
    graphs = []
    with tempfile.TemporaryDirectory(prefix="operand-cleanup-") as work:
        tmp = Path(work)
        env = dict(os.environ, ANDLANG_STD_DIR=str(ROOT/"std"),
                   ANDLANG_RUNTIME_DIR=str(ROOT/"runtime"), ANDLANG_CACHE_DIR=str(tmp/"cache"))
        def run(key, cmd, path):
            argv = [str(compiler), cmd, "--error-format=short", str(path)]
            if cmd in ("interp", "run"):
                argv += ["--"]
            try:
                r = subprocess.run(argv, cwd=ROOT, env=env, capture_output=True, timeout=180)
            except (OSError, subprocess.TimeoutExpired) as ex:
                errors.append(f"{key}: {ex}")
                return None
            evidence["observations"][key] = {"status": r.returncode,
                "stdout": r.stdout.decode("utf-8", "replace"),
                "stderr": r.stderr.decode("utf-8", "replace")}
            return r
        def exercise(name, path, want, expected, exact=None):
            c = run(name+"_check", "check", path)
            valid = c is not None and (c.returncode == 0 and not c.stdout and not c.stderr
                                      if want == "true" else c.returncode == 1 and not c.stdout
                                      and (diagnostics(path,c) == exact if exact is not None else
                                           any(row[2] == "E0506" for row in diagnostics(path,c) or [])))
            if not valid:
                errors.append(name+": source diagnostic mismatch")
            if expected is not None and valid:
                for cmd in ("interp", "run"):
                    r = run(name+"_"+cmd, cmd, path)
                    if r is None or (r.returncode,r.stdout,r.stderr) != (0,expected,b""):
                        errors.append(name+": "+cmd+" output mismatch")
            row = {"source_sha256": digest(path.read_bytes()), "expected": want, "kernel": "pending"}
            evidence["graphs"][name] = row
            if args.runtime_only:
                row["status"] = "not requested"
                return
            run(name+"_census","oc-census",path)
            oc = run(name+"_oc","oc",path)
            if oc is None:
                errors.append(name+": graph export unavailable")
                return
            row["status"] = oc.returncode
            row["graph_sha256"] = digest(oc.stdout) if oc.stdout else None
            verdicts = re.findall(rb"main_rows result after = (true|false)\.", oc.stdout)
            row["compiler_verdicts"] = [v.decode() for v in verdicts]
            # A rejected graph exports the graph on stdout and one located
            # rejection on stderr. Never accept arbitrary diagnostics.
            stderr_ok = (not oc.stderr if want == "true" else
                         re.fullmatch(rb"ownership: rejected at PC [0-9]+ \(function [0-9]+\)\n", oc.stderr) is not None)
            if not valid or oc.returncode != 0 or not stderr_ok or verdicts != [want.encode()]:
                errors.append(name+": graph unavailable, conditional or not agreeing")
            else:
                graphs.append((name,want,oc.stdout))
        sources = inputs()
        exercise("pattern_drop_moves",ROOT/BAD,"false",None,
                 sorted((line,col,"E0532") for line,col in DIAGS))
        for p in RUNS:
            path = ROOT/p
            exercise(path.stem,path,"true",path.with_suffix(".out").read_bytes())
        for name, source in sources.items():
            path = tmp/(name+".and")
            path.write_text(source)
            output = CASES[name][2]
            # Fresh fixed-point source diagnostics distinguish a whole
            # moved value from a partially moved one. Preserve exact sites.
            exact = {"b24_f_let_else_take_in_test": [(2,75,"E0505")],
                     "b24_f_let_else_reads_after_match": [(1,74,"E0506")]}.get(name)
            if output is None and exact is None:
                raise ValueError(f"unclassified source rejection: {name}")
            exercise(name,path,"false" if output is None else "true",
                     None if output is None else (output+"\n").encode(),exact)
    if not args.runtime_only:
        if not (shutil.which("lean") and shutil.which("rocq")):
            errors.append("pinned Lean and Rocq required")
        elif graphs:
            try:
                from foreign_calls import replay
                with tempfile.TemporaryDirectory(prefix="cleanup-kernel-") as work:
                    cwd = Path.cwd()
                    try:
                        os.chdir(work)
                        replay(graphs)
                    finally:
                        os.chdir(cwd)
                for name, _, _ in graphs:
                    evidence["graphs"][name]["kernel"] = "concrete_caller_graph_replayed"
            except (OSError, subprocess.SubprocessError, AssertionError, ValueError, ImportError) as ex:
                errors.append("kernel replay failed: "+str(ex))
        if any(x["kernel"]=="pending" for x in evidence["graphs"].values()):
            errors.append("one or more graph obligations remain pending")
    text = json.dumps(evidence, indent=2, sort_keys=True)+"\n"
    if args.output:
        args.output.write_text(text)
    else:
        print(text,end="")
    if errors:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
