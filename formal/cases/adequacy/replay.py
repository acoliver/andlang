"""Replay actual clauses. This records observations, never a static proof."""
import argparse
import json
from pathlib import Path
import re
import subprocess
import tempfile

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


def expected_call(balance, result, alternate_checks, weak):
    return {
        "args": [balance, 30, 2], "requires_passed": True,
        "result": result, "alternative": 70, "weak": weak,
        "ensures": [
            {"index": i, "actual": True, "alternative": passed}
            for i, passed in enumerate(alternate_checks)
        ],
    }


def check_observation(compiler, program, stdout, expected):
    with tempfile.TemporaryDirectory(prefix="andlang-adequacy-") as tmp:
        evidence = Path(tmp) / "calls.json"
        result = subprocess.run(
            [compiler, "interp", "--contracts=all", "--error-format=short",
             "--observe", "charged", "--alternative", "70", "-o", str(evidence), str(program)],
            capture_output=True, text=True, timeout=60,
        )
        if (result.returncode, result.stdout, result.stderr) != (0, stdout, ""):
            raise SystemExit(f"observing {program.name} changed its execution: {result!r}")
        if not evidence.is_file():
            raise SystemExit(f"no evidence for {program.name}")
        record = json.loads(evidence.read_text())
    owner = f"u0:{program.stem}:charged"
    if (record["schema"], record["function"], record["owner"]) != (
            "andlang-observed-calls-v1", "charged", owner):
        raise SystemExit(f"wrong observation target or format: {record!r}")
    # Comparing JSON keeps true distinct from 1 and false distinct from 0.
    if json.dumps(record["calls"], sort_keys=True) != json.dumps(expected, sort_keys=True):
        raise SystemExit(f"wrong observed calls for {owner}: {record['calls']!r}")
    return record["calls"]


def replay_observations(compiler, here, withdraw_output):
    weak = check_observation(compiler, here / "withdraw.and", withdraw_output, [
        expected_call(100, 68, [True], True),
    ])
    check_observation(compiler, here / "exact_fee.and", "68\n70\n", [
        expected_call(100, 68, [True, False], False),
        expected_call(102, 70, [True, True], False),
    ])
    return weak[0]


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
    evidence = {}
    if args.engine == "interp":
        evidence["observed_call"] = replay_observations(args.compiler, HERE, EXPECTED)
    print(json.dumps({
        **evidence,
        "engine": args.engine, "inputs": [100, 30, 2],
        "weak_clause_accepted": [68, 70], "required": 68,
        "faulty_body_without_checks": 70, "exact_clause_failure": PANIC,
    }, sort_keys=True))


if __name__ == "__main__":
    main()
