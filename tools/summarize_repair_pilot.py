#!/usr/bin/env python3
"""Compare recorded repair outcomes on the same pilot cases without running code."""

import argparse
import hashlib
import json
import re
from collections import Counter
from pathlib import Path

from check_repair_pilot import DIAGNOSTICS_SEPARATOR, MANIFEST, PROGRAM_NAME

MAX_ROUNDS = 3


def read_trial(path):
    trial, digest, _ = read_trial_archive(path)
    return trial, digest


def read_trial_archive(path):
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
    codes = trial.get("seed_error_codes")
    if "seed_error_codes" in trial:
        if (
            not isinstance(codes, dict) or codes.keys() != set(case_ids)
            or any(not isinstance(code, str) or not code for code in codes.values())
        ):
            raise ValueError(f"{path}: expected one seed error code per frozen case")
    hashes = trial.get("prompt_files_sha256")
    if not isinstance(hashes, dict) or hashes.keys() != {"json-prompts.jsonl", "short-prompts.jsonl"}:
        raise ValueError(f"{path}: expected hashes for both prompt exports")
    prompt_parts = {}
    prompt_exports = {}
    for name, digest in hashes.items():
        prompt_file = path.parent / name
        prompts = prompt_file.read_bytes()
        if hashlib.sha256(prompts).hexdigest() != digest:
            raise ValueError(f"{prompt_file}: does not match the frozen prompt hash")
        rows = [json.loads(line) for line in prompts.splitlines()]
        if any(not isinstance(row, dict) for row in rows) or [row.get("id") for row in rows] != case_ids:
            raise ValueError(f"{prompt_file}: case IDs do not match the frozen trial")
        parts = []
        for row in rows:
            prompt = row.get("prompt")
            if not isinstance(prompt, str):
                raise ValueError(f"{prompt_file}: {row['id']}: expected a prompt string")
            context, separator, diagnostics = prompt.rpartition(DIAGNOSTICS_SEPARATOR)
            if not separator or not context.strip() or not diagnostics.strip():
                raise ValueError(f"{prompt_file}: {row['id']}: expected context and compiler diagnostics")
            parts.append((context, diagnostics))
        prompt_parts[name] = parts
        prompt_exports[name] = {row["id"]: row["prompt"] for row in rows}
    for case, (json_context, json_diag), (short_context, short_diag) in zip(
        case_ids, prompt_parts["json-prompts.jsonl"], prompt_parts["short-prompts.jsonl"], strict=True
    ):
        if json_context != short_context or json_diag == short_diag:
            raise ValueError(f"{path}: {case}: prompt arms must share context and differ in compiler diagnostics")
        code = validate_diagnostic_pair(json_diag, short_diag, f"{path}: {case}")
        if codes is not None and codes[case] != code:
            raise ValueError(f"{path}: {case}: frozen seed error code {codes[case]!r} does not match {code!r} in prompts")
    return trial, hashlib.sha256(data).hexdigest(), prompt_exports


def validate_diagnostic_pair(json_diag, short_diag, label):
    try:
        rows = [json.loads(line) for line in json_diag.split("\n") if line.strip()]
    except ValueError as exc:
        raise ValueError(f"{label}: expected JSON Lines compiler diagnostics in the JSON arm") from exc
    if any(not isinstance(row, dict) or row.get("version") != 1 for row in rows):
        raise ValueError(f"{label}: expected version 1 compiler diagnostics in the JSON arm")
    errors = [row for row in rows if row.get("severity") == "error"]
    if len(errors) != 1:
        raise ValueError(f"{label}: expected one compiler error in the JSON arm")
    error = errors[0]
    span = error.get("span")
    code = error.get("code")
    if (
        error.get("path") != PROGRAM_NAME or not isinstance(span, dict)
        or any(type(span.get(key)) is not int or span[key] < 1 for key in ("line", "column"))
        or not isinstance(code, str) or not re.fullmatch(r"E[0-9]{4}", code)
    ):
        raise ValueError(f"{label}: expected a valid JSON seed error code and location")
    prefix = f"{PROGRAM_NAME}:{span['line']}:{span['column']}: error[{code}]: "
    short_lines = short_diag.split("\n")
    short_errors = [index for index, line in enumerate(short_lines) if ": error[" in line]
    if len(short_errors) != 1 or not short_lines[short_errors[0]].startswith(prefix):
        raise ValueError(f"{label}: expected the same seed error code and location in the short arm")
    message = error.get("message")
    if not isinstance(message, str) or not message.strip():
        raise ValueError(f"{label}: expected a JSON seed error message")
    expected_lines = (prefix + message).split("\n")
    start = short_errors[0]
    if short_lines[start:start + len(expected_lines)] != expected_lines:
        raise ValueError(f"{label}: expected the same seed error message in the short arm")
    return code


def first_pass_from_attempts(attempts):
    if (
        not isinstance(attempts, list) or not 1 <= len(attempts) <= MAX_ROUNDS
        or any(result not in ("failed", "passed") for result in attempts)
    ):
        raise ValueError(f"attempts must list 1 to {MAX_ROUNDS} results as failed or passed")
    if "passed" in attempts[:-1]:
        raise ValueError("attempts must stop at the first pass")
    if attempts[-1] == "passed":
        return len(attempts)
    if len(attempts) != MAX_ROUNDS:
        raise ValueError("attempts without a pass must exhaust the round budget")
    return None


def read_outcomes(path, case_ids, *, trial_hash=None, arm=None):
    outcomes = {}
    excluded = {}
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
        if not isinstance(row, dict) or row.keys() not in (
            {"id", "first_pass_round"}, {"id", "attempts"}, {"id", "excluded_reason"},
        ):
            raise ValueError(f"{path}:{line_no}: expected id and one of first_pass_round, attempts, or excluded_reason")
        case_id = row["id"]
        if not isinstance(case_id, str) or case_id not in case_ids:
            raise ValueError(f"{path}:{line_no}: unknown case ID {case_id!r}")
        if case_id in outcomes or case_id in excluded:
            raise ValueError(f"{path}:{line_no}: duplicate outcome for {case_id}")
        if "excluded_reason" in row:
            reason = row["excluded_reason"]
            if not isinstance(reason, str) or not reason.strip():
                raise ValueError(f"{path}:{line_no}: excluded_reason must be a nonempty string")
            excluded[case_id] = reason.strip()
            continue
        if "attempts" in row:
            try:
                outcomes[case_id] = first_pass_from_attempts(row["attempts"])
            except ValueError as exc:
                raise ValueError(f"{path}:{line_no}: {exc}") from exc
            continue
        first = row["first_pass_round"]
        if first is not None and (type(first) is not int or not 1 <= first <= MAX_ROUNDS):
            raise ValueError(f"{path}:{line_no}: first_pass_round must be null or an integer from 1 to {MAX_ROUNDS}")
        outcomes[case_id] = first
    missing = case_ids - outcomes.keys() - excluded.keys()
    if missing:
        raise ValueError(f"{path}: missing outcomes for {', '.join(sorted(missing))}")
    return outcomes, excluded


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
            "both_passed": len(json_pass & short_pass),
            "neither_passed": len(structured.keys() - (json_pass | short_pass)),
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
        structured, excluded = read_outcomes(args.json_outcomes, case_ids, trial_hash=trial_hash, arm="json")
        short, short_excluded = read_outcomes(args.short_outcomes, case_ids, trial_hash=trial_hash, arm="short")
        if excluded != short_excluded:
            raise ValueError("paired outcome files must declare identical exclusions and reasons")
        if codes is not None and excluded:
            codes = {case: code for case, code in codes.items() if case not in excluded}
    except (OSError, ValueError) as exc:
        parser.exit(2, f"{exc}\n")
    summary = summarize(structured, short, codes)
    if excluded:
        summary["excluded_cases"] = dict(sorted(excluded.items()))
    if args.trial is not None:
        summary["trial_sha256"] = trial_hash
    print(json.dumps(summary, indent=2))


if __name__ == "__main__":
    main()
