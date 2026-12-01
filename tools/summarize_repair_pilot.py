#!/usr/bin/env python3
"""Compare recorded repair outcomes on the same pilot cases without running code."""

import argparse
import json
from pathlib import Path

from check_repair_pilot import MANIFEST

MAX_ROUNDS = 3


def read_outcomes(path, case_ids):
    outcomes = {}
    for line_no, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
        try:
            row = json.loads(line)
        except ValueError as exc:
            raise ValueError(f"{path}:{line_no}: {exc}") from exc
        if not isinstance(row, dict) or row.keys() != {"id", "first_pass_round"}:
            raise ValueError(f"{path}:{line_no}: expected id and first_pass_round")
        case_id, first = row["id"], row["first_pass_round"]
        if not isinstance(case_id, str) or case_id not in case_ids:
            raise ValueError(f"{path}:{line_no}: unknown case ID {case_id!r}")
        if case_id in outcomes:
            raise ValueError(f"{path}:{line_no}: duplicate outcome for {case_id}")
        if first is not None and (type(first) is not int or not 1 <= first <= MAX_ROUNDS):
            raise ValueError(f"{path}:{line_no}: first_pass_round must be null or an integer from 1 to {MAX_ROUNDS}")
        outcomes[case_id] = first
    missing = case_ids - outcomes.keys()
    if missing:
        raise ValueError(f"{path}: missing outcomes for {', '.join(sorted(missing))}")
    return outcomes


def summarize(structured, short):
    rounds = []
    for round_no in range(1, MAX_ROUNDS + 1):
        json_pass = {case for case, first in structured.items() if first is not None and first <= round_no}
        short_pass = {case for case, first in short.items() if first is not None and first <= round_no}
        rounds.append({
            "round": round_no,
            "json_passed": len(json_pass),
            "short_passed": len(short_pass),
            "json_only": sorted(json_pass - short_pass),
            "short_only": sorted(short_pass - json_pass),
        })
    return {"cases": len(structured), "rounds": rounds}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--json-outcomes", type=Path, required=True)
    parser.add_argument("--short-outcomes", type=Path, required=True)
    args = parser.parse_args()
    try:
        manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))
        case_ids = {case["id"] for case in manifest}
        if not case_ids or len(case_ids) != len(manifest):
            raise ValueError("repair manifest must have nonempty, unique case IDs")
        structured = read_outcomes(args.json_outcomes, case_ids)
        short = read_outcomes(args.short_outcomes, case_ids)
    except (OSError, ValueError) as exc:
        parser.exit(2, f"{exc}\n")
    print(json.dumps(summarize(structured, short), indent=2))


if __name__ == "__main__":
    main()
