"""Check the target rules. Never execute a negative fixture."""
import argparse
import json
from pathlib import Path
import re
import subprocess
import sys

HERE = Path(__file__).resolve().parent
GAPS = set("argument argument_closure argument_take break_value capture_view closure_gap copy_payload "
           "index join match_arm pattern reassign returned saved stored".split())


def invoke(binary, command, path):
    args = [binary, command]
    if command == "check":
        args.append("--error-format=short")
    return subprocess.run(args + [str(path)], capture_output=True, text=True, timeout=60)


def check(args, name, spec):
    good = HERE / (name + ".good.and")
    bad = HERE / (name + ".bad.and")
    lines = [i for i, line in enumerate(bad.read_text().splitlines(), 1)
             if "// conflict" in line]
    if len(lines) != 1:
        return "FAIL missing or ambiguous conflict marker"
    result = invoke(args.compiler, "check", good)
    if result.returncode:
        return "FAIL legal neighbor rejected " + result.stderr + result.stdout
    if args.positive:
        run = invoke(args.compiler, args.positive, good)
        if run.returncode or run.stdout != spec["stdout"]:
            return f"FAIL legal execution {run.returncode} {run.stdout!r} {run.stderr}"
    result = invoke(args.compiler, "check", bad)
    output = result.stdout + result.stderr
    if result.returncode == 0 and "error[" not in output:
        return "GAP" if args.baseline and name in GAPS else "FAIL invalid program accepted"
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
    args = parser.parse_args()
    cases = json.loads((HERE / "cases.json").read_text())
    expected = {f"{name}.{side}.and" for name in cases for side in ("good", "bad")}
    if not cases or not GAPS <= cases.keys() or expected != {p.name for p in HERE.glob("*.and")}:
        parser.error("case manifest and fixture inventory disagree")
    results = []
    for name, spec in cases.items():
        status = check(args, name, spec)
        print(name, status)
        results.append(status.split()[0])
    print(f"{len(results)} pairs, {results.count('GAP')} known gaps, "
          f"{results.count('FAIL')} failures")
    return int("FAIL" in results)


if __name__ == "__main__":
    sys.exit(main())
