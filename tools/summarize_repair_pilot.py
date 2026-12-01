#!/usr/bin/env python3
"""Compare recorded repair outcomes on the same pilot cases without running code."""

import argparse
import hashlib
import json
from collections import Counter
from pathlib import Path

from check_repair_pilot import MANIFEST

MAX_ROUNDS = 3


def read_trial(path):
    data = path.read_bytes()
    trial = json.loads(data)
    if not isinstance(trial, dict) or trial.get("version") != 1 or trial.get("max_rounds") != MAX_ROUNDS:
        raise ValueError(f"{path}: unsupported trial version or round budget")
    case_ids = trial.get("case_ids")
    if (
        not isinstance(case_ids, list) or not case_ids
        or any(not isinstance(case, str) or not case for case in case_ids)
        or len(set(case_ids)) != len(case_ids)
    ):
        raise ValueError(f"{path}: trial must have nonempty, unique case IDs")
    if "seed_error_codes" in trial:
        codes = trial["seed_error_codes"]
        if (
            not isinstance(codes, dict) or codes.keys() != set(case_ids)
            or any(not isinstance(code, str) or not code for code in codes.values())
        ):
            raise ValueError(f"{path}: expected one seed error code per frozen case")
    hashes = trial.get("prompt_files_sha256")
    if not isinstance(hashes, dict) or hashes.keys() != {"json-prompts.jsonl", "short-prompts.jsonl"}:
        raise ValueError(f"{path}: expected hashes for both prompt exports")
    for name, digest in hashes.items():
        prompt_file = path.parent / name
        prompts = prompt_file.read_bytes()
        if hashlib.sha256(prompts).hexdigest() != digest:
            raise ValueError(f"{prompt_file}: does not match the frozen prompt hash")
        rows = [json.loads(line) for line in prompts.splitlines()]
        if any(not isinstance(row, dict) for row in rows) or [row.get("id") for row in rows] != case_ids:
            raise ValueError(f"{prompt_file}: case IDs do not match the frozen trial")
    return trial, hashlib.sha256(data).hexdigest()


def read_outcomes(path, case_ids, *, trial_hash=None, arm=None):
    outcomes = {}
    lines = iter(enumerate(path.read_text(encoding="utf-8").splitlines(), 1))
    if trial_hash is not None:
        _, header = next(lines, (1, "null"))
        try:
            header = json.loads(header)
        except ValueError as exc:
            raise ValueError(f"{path}:1: {exc}") from exc
        if header != {"trial_sha256": trial_hash, "arm": arm}:
            raise ValueError(f"{path}:1: expected frozen trial SHA-256 and arm {arm!r}")
    for line_no, line in lines:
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


def summarize(structured, short, codes=None):
    seed_counts = dict(sorted(Counter(codes.values()).items())) if codes is not None else None
    rounds = []
    for round_no in range(1, MAX_ROUNDS + 1):
        json_pass = {case for case, first in structured.items() if first is not None and first <= round_no}
        short_pass = {case for case, first in short.items() if first is not None and first <= round_no}
        row = {
            "round": round_no,
            "json_passed": len(json_pass),
            "short_passed": len(short_pass),
            "json_only": sorted(json_pass - short_pass),
            "short_only": sorted(short_pass - json_pass),
        }
        if seed_counts is not None:
            json_counts = Counter(codes[case] for case in json_pass)
            short_counts = Counter(codes[case] for case in short_pass)
            row["passed_by_seed_error"] = {
                code: {"json_passed": json_counts[code], "short_passed": short_counts[code]}
                for code in seed_counts
            }
        rounds.append(row)
    summary = {"cases": len(structured), "rounds": rounds}
    if seed_counts is not None:
        summary["seed_error_counts"] = seed_counts
    return summary


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--json-outcomes", type=Path, required=True)
    parser.add_argument("--short-outcomes", type=Path, required=True)
    parser.add_argument("--trial", type=Path, help="frozen trial.json next to its prompt exports")
    args = parser.parse_args()
    try:
        trial_hash = None
        if args.trial is not None:
            trial, trial_hash = read_trial(args.trial)
            case_ids = set(trial["case_ids"])
            codes = trial.get("seed_error_codes")
        else:
            manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))
            case_ids = {case["id"] for case in manifest}
            if not case_ids or len(case_ids) != len(manifest):
                raise ValueError("repair manifest must have nonempty, unique case IDs")
            codes = {case["id"]: case["error"]["code"] for case in manifest}
        structured = read_outcomes(args.json_outcomes, case_ids, trial_hash=trial_hash, arm="json")
        short = read_outcomes(args.short_outcomes, case_ids, trial_hash=trial_hash, arm="short")
    except (OSError, ValueError) as exc:
        parser.exit(2, f"{exc}\n")
    summary = summarize(structured, short, codes)
    if args.trial is not None:
        summary["trial_sha256"] = trial_hash
    print(json.dumps(summary, indent=2))


if __name__ == "__main__":
    main()
