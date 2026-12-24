"""Check the target rules. Never execute a negative fixture."""
import argparse
import json
from pathlib import Path
import re
import subprocess
import sys

HERE = Path(__file__).resolve().parent
# Illegal programs stage0 may still accept under --baseline, with the open
# issue that tracks each. #99 is closed, so #247 tracks what stage0 keeps of it.
GAPS = {"argument": "#247", "argument_closure": "#247", "argument_take": "#247",
        "break_value": "#16", "capture_view": "#16", "closure_gap": "#15",
        "copy_payload": "#35", "index": "#247", "join": "#16", "match_arm": "#35",
        "pattern": "#35", "reassign": "#16", "returned": "#16", "saved": "#16",
        "stored": "#16"}


def invoke(binary, command, path):
    args = [binary, command]
    if command == "check":
        args.append("--error-format=short")
    return subprocess.run(args + [str(path)], capture_output=True, text=True, timeout=60)


def check(args, directory, name, spec):
    good = directory / (name + ".good.and")
    bad = directory / (name + ".bad.and")
    lines = [i for i, line in enumerate(bad.read_text().splitlines(), 1)
             if "// conflict" in line]
    if len(lines) != 1:
        return "FAIL missing or ambiguous conflict marker"
    result = invoke(args.compiler, "check", good)
    if result.returncode or "error[" in result.stderr + result.stdout:
        return "FAIL legal neighbor rejected " + result.stderr + result.stdout
    if args.positive:
        run = invoke(args.compiler, args.positive, good)
        if run.returncode or run.stdout != spec["stdout"]:
            return f"FAIL legal execution {run.returncode} {run.stdout!r} {run.stderr}"
    result = invoke(args.compiler, "check", bad)
    output = result.stdout + result.stderr
    if result.returncode == 0 and "error[" not in output:
        if args.baseline and name in GAPS:
            return (f"PENDING {GAPS[name]} required: {'/'.join(spec['codes'])} at line {lines[0]}; "
                    "actual: accepted")
        return "FAIL invalid program accepted"
    errors = re.findall(r"^(.*):(\d+):\d+: error\[(E\d+)\]", output, re.M)
    if (result.returncode != 1 or len(errors) != 1 or output.count("error[") != 1
            or Path(errors[0][0]).resolve() != bad or int(errors[0][1]) != lines[0]
            or errors[0][2] not in spec["codes"]):
        return f"FAIL wrong rejection (status {result.returncode}) {output}"
    return "CLOSED" if name in GAPS else "PASS"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("compiler")
    parser.add_argument("--positive", choices=["run", "interp"])
    parser.add_argument("--baseline", action="store_true",
                        help="tolerate only the documented accepted negatives")
    parser.add_argument("--challenges", action="store_true",
                        help="check only the extra candidate pairs, without a baseline or execution")
    args = parser.parse_args()
    if args.challenges and (args.baseline or args.positive):
        parser.error("--challenges is strict and check-only")
    directory = HERE / "challenges" if args.challenges else HERE
    cases = json.loads((directory / "cases.json").read_text())
    expected = {f"{name}.{side}.and" for name in cases for side in ("good", "bad")}
    if not args.challenges and not GAPS.keys() <= cases.keys():
        parser.error("historical gap missing from case manifest")
    if not cases or expected != {p.name for p in directory.glob("*.and")}:
        parser.error("case manifest and fixture inventory disagree")
    results = []
    for name, spec in cases.items():
        status = check(args, directory, name, spec)
        print(name, status)
        results.append(status.split()[0])
    gaps = "" if args.challenges else f"{results.count('PENDING')} pending, "
    print(f"{len(results)} pairs, {gaps}{results.count('FAIL')} failures")
    return int("FAIL" in results)


if __name__ == "__main__":
    sys.exit(main())
