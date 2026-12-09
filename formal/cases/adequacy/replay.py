"""Replay actual clauses. This records observations, never a static proof."""
import argparse
import json
from pathlib import Path
import re
import subprocess

HERE = Path(__file__).resolve().parent
EXPECTED = """permitted 68 70
ok 68
ok 0
NSF unchanged 31
ok 0
NSF unchanged 9223372036854775807
"""
PANIC = "panic: postcondition failed: result == balance - withdrawal - fee"


def invoke(args, name, mode):
    result = subprocess.run(
        [args.compiler, args.engine, "--contracts=" + mode, str(HERE / name)],
        capture_output=True, text=True, timeout=60,
    )
    return result.returncode, result.stdout, result.stderr


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("compiler")
    parser.add_argument("--engine", choices=["interp", "run"], default="interp")
    args = parser.parse_args()
    source = (HERE / "withdraw.and").read_text()
    # A different contract on the alternative body invalidates the comparison.
    clauses = re.findall(r"fn (?:charged|waived)(\([^{}]+)\{", source)
    if len(clauses) != 2 or clauses[0] != clauses[1]:
        raise SystemExit("expected identical signatures and contract clauses")
    observed = invoke(args, "withdraw.and", "all")
    if observed != (0, EXPECTED, ""):
        raise SystemExit(f"alternative or boundary replay failed: {observed!r}")
    unchecked = invoke(args, "omitted_fee.and", "none")
    if unchecked != (0, "70\n", ""):
        raise SystemExit(f"wrong body result: {unchecked!r}")
    code, out, err = invoke(args, "omitted_fee.and", "all")
    if (code != 101 or out or PANIC not in err.splitlines()
            or not re.search(r"in debit, at .*omitted_fee\.and:\d+:\d+", err)):
        raise SystemExit(f"expected the fee postcondition failure: {(code, out, err)!r}")
    print(json.dumps({
        "engine": args.engine, "inputs": [100, 30, 2],
        "weak_clause_accepted": [68, 70], "required": 68,
        "faulty_body_without_checks": 70, "exact_clause_failure": PANIC,
    }, sort_keys=True))


if __name__ == "__main__":
    main()
