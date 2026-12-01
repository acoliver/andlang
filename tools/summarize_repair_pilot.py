#!/usr/bin/env python3
"""Compare recorded repair outcomes on the same pilot cases without running code."""

import argparse
import hashlib
import json
import re
from collections import Counter
from io import StringIO
from pathlib import Path

from check_repair_pilot import (
    DIAGNOSTICS_SEPARATOR, MANIFEST, load_cases, load_unambiguous_json, read_source_diagnostics,
    render_short_diagnostics, validate_settings,
)

MAX_ROUNDS = 3


def read_trial(path):
    trial, digest, _ = read_trial_archive(path)
    return trial, digest


def is_sha256(value):
    return isinstance(value, str) and re.fullmatch(r"[0-9a-f]{64}", value) is not None


def validate_provenance_hashes(trial):
    for field in ("manifest_sha256", "compiler_sha256", "language_reference_sha256"):
        if field in trial and not is_sha256(trial[field]):
            raise ValueError(f"{field} must be a lowercase SHA-256 digest")
    if "scoring_files_sha256" in trial:
        hashes = trial["scoring_files_sha256"]
        if not isinstance(hashes, dict) or not hashes or any(
            not name.strip() or not is_sha256(digest) for name, digest in hashes.items()
        ):
            raise ValueError("scoring_files_sha256 must map file names to lowercase SHA-256 digests")


def read_trial_archive(path):
    data = path.read_bytes()
    try:
        trial = load_unambiguous_json(data)
    except ValueError as exc:
        raise ValueError(f"{path}: invalid frozen trial JSON: {exc}") from exc
    if (
        not isinstance(trial, dict) or type(trial.get("version")) is not int or trial["version"] != 1
        or type(trial.get("max_rounds")) is not int or trial["max_rounds"] != MAX_ROUNDS
    ):
        raise ValueError(f"{path}: unsupported trial version or round budget")
    if "corpus_revision" in trial:
        revision = trial["corpus_revision"]
        if not isinstance(revision, str) or re.fullmatch(r"[0-9a-f]{40}(?:[0-9a-f]{24})?", revision) is None:
            raise ValueError(f"{path}: corpus_revision must be a full lowercase Git object ID")
    try:
        validate_provenance_hashes(trial)
        if "settings" in trial:
            validate_settings(trial["settings"])
    except ValueError as exc:
        raise ValueError(f"{path}: {exc}") from exc
    case_ids = trial.get("case_ids")
    if (
        not isinstance(case_ids, list) or not case_ids
        or any(not isinstance(case, str) or not case.strip() for case in case_ids)
        or len(set(case_ids)) != len(case_ids)
    ):
        raise ValueError(f"{path}: trial must have nonempty, unique case IDs")
    for case in case_ids:
        try:
            case.encode("utf-8")
        except UnicodeEncodeError as exc:
            raise ValueError(f"{path}: trial case IDs must be valid UTF-8 text") from exc
    if "source_fixture_sha256_by_case" in trial:
        fixture_hashes = trial["source_fixture_sha256_by_case"]
        if (
            not isinstance(fixture_hashes, dict) or fixture_hashes.keys() != set(case_ids)
            or not all(is_sha256(digest) for digest in fixture_hashes.values())
        ):
            raise ValueError(f"{path}: source_fixture_sha256_by_case must contain one lowercase SHA-256 digest per case")
    codes = trial.get("seed_error_codes")
    if "seed_error_codes" in trial:
        if not isinstance(codes, dict) or codes.keys() != set(case_ids):
            raise ValueError(f"{path}: expected one seed error code per frozen case")
        for case in case_ids:
            code = codes[case]
            if not isinstance(code, str) or re.fullmatch(r"E[0-9]{4}", code) is None:
                raise ValueError(f"{path}: {case}: seed error code must be E followed by four digits")
    hashes = trial.get("prompt_files_sha256")
    if not isinstance(hashes, dict) or hashes.keys() != {"json-prompts.jsonl", "short-prompts.jsonl"}:
        raise ValueError(f"{path}: expected hashes for both prompt exports")
    if not all(is_sha256(digest) for digest in hashes.values()):
        raise ValueError(f"{path}: prompt_files_sha256 must contain lowercase SHA-256 digests")
    prompt_exports = {}
    for name, digest in hashes.items():
        prompt_file = path.parent / name
        prompts = prompt_file.read_bytes()
        if hashlib.sha256(prompts).hexdigest() != digest:
            raise ValueError(f"{prompt_file}: does not match the frozen prompt hash")
        rows = []
        try:
            text = prompts.decode("utf-8")
        except UnicodeDecodeError as exc:
            raise ValueError(f"{prompt_file}: prompt export must be UTF-8 JSON Lines") from exc
        for line_no, line in enumerate(StringIO(text, newline="\n"), 1):
            try:
                row = load_unambiguous_json(line)
            except ValueError as exc:
                raise ValueError(f"{prompt_file}:{line_no}: {exc}") from exc
            if not isinstance(row, dict) or row.keys() != {"id", "prompt"}:
                raise ValueError(f"{prompt_file}:{line_no}: expected only id and prompt fields")
            rows.append(row)
        if [row["id"] for row in rows] != case_ids:
            raise ValueError(f"{prompt_file}: case IDs do not match the frozen trial")
        for row in rows:
            prompt = row.get("prompt")
            if not isinstance(prompt, str):
                raise ValueError(f"{prompt_file}: {row['id']}: expected a prompt string")
            try:
                prompt.encode("utf-8")
            except UnicodeEncodeError as exc:
                raise ValueError(f"{prompt_file}: {row['id']}: prompt must be valid UTF-8 text") from exc
            if DIAGNOSTICS_SEPARATOR not in prompt:
                raise ValueError(f"{prompt_file}: {row['id']}: expected context and compiler diagnostics")
        prompt_exports[name] = {row["id"]: row["prompt"] for row in rows}
    for case in case_ids:
        json_prompt = prompt_exports["json-prompts.jsonl"][case]
        short_prompt = prompt_exports["short-prompts.jsonl"][case]
        # JSON escapes message newlines; rendered short diagnostics need not.
        context, separator, json_diag = json_prompt.rpartition(DIAGNOSTICS_SEPARATOR)
        if not context.strip() or not json_diag.strip():
            raise ValueError(f"{path}: {case}: expected context and compiler diagnostics")
        prefix = context + separator
        short_diag = short_prompt.removeprefix(prefix)
        if short_diag == short_prompt or not short_diag.strip() or short_diag == json_diag:
            raise ValueError(f"{path}: {case}: prompt arms must share context and differ in compiler diagnostics")
        code = validate_diagnostic_pair(json_diag, short_diag, f"{path}: {case}")
        if codes is not None and codes[case] != code:
            raise ValueError(f"{path}: {case}: frozen seed error code {codes[case]!r} does not match {code!r} in prompts")
    return trial, hashlib.sha256(data).hexdigest(), prompt_exports


def validate_diagnostic_pair(json_diag, short_diag, label):
    try:
        rows = read_source_diagnostics(json_diag.encode("utf-8"), "archived seed check")
    except ValueError as exc:
        raise ValueError(f"{label}: expected JSON Lines compiler diagnostics in the JSON arm: {exc}") from exc
    errors = [row for row in rows if row.get("severity") == "error"]
    if len(errors) != 1:
        raise ValueError(f"{label}: expected one compiler error in the JSON arm")
    if short_diag != render_short_diagnostics(rows):
        raise ValueError(f"{label}: short arm does not match the rendered JSON seed diagnostics")
    return errors[0]["code"]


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
    # Unicode line separators are valid inside JSON strings, not record delimiters.
    data = path.read_bytes()
    lines = enumerate(StringIO(data.decode("utf-8"), newline="\n"), 1)
    if trial_hash is not None:
        _, header = next(lines, (1, "null"))
        try:
            header = load_unambiguous_json(header)
        except ValueError as exc:
            raise ValueError(f"{path}:1: {exc}") from exc
        if header != {"trial_sha256": trial_hash, "arm": arm}:
            raise ValueError(f"{path}:1: expected frozen trial SHA-256 and arm {arm!r}")
    for line_no, line in lines:
        try:
            row = load_unambiguous_json(line)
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
            try:
                reason.encode("utf-8")
            except UnicodeEncodeError as exc:
                raise ValueError(f"{path}:{line_no}: excluded_reason must be valid UTF-8 text") from exc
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
    return outcomes, excluded, hashlib.sha256(data).hexdigest()


def pass_difference(round_no, paired_cases, json_only, short_only):
    delta = json_only - short_only
    return {
        "round": round_no,
        "paired_cases": paired_cases,
        "json_minus_short_passes": delta,
        "json_minus_short_percentage_points": 100 * delta / paired_cases if paired_cases else None,
    }


def summarize(structured, short, codes=None):
    seed_counts = dict(sorted(Counter(codes.values()).items())) if codes is not None else None
    rounds = []
    for round_no in range(1, MAX_ROUNDS + 1):
        previous_json = rounds[-1]["json_passed"] if rounds else 0
        previous_short = rounds[-1]["short_passed"] if rounds else 0
        json_pass = {case for case, first in structured.items() if first is not None and first <= round_no}
        short_pass = {case for case, first in short.items() if first is not None and first <= round_no}
        paired = {
            "both_passed": json_pass & short_pass,
            "neither_passed": structured.keys() - (json_pass | short_pass),
            "json_only": json_pass - short_pass,
            "short_only": short_pass - json_pass,
        }
        row = {
            "round": round_no,
            "scored_attempts": {
                "json": len(structured) - previous_json,
                "short": len(short) - previous_short,
            },
            "new_passes": {"json": len(json_pass) - previous_json, "short": len(short_pass) - previous_short},
            "json_passed": len(json_pass),
            "short_passed": len(short_pass),
            "both_passed": len(paired["both_passed"]),
            "neither_passed": len(paired["neither_passed"]),
            "json_only": sorted(paired["json_only"]),
            "short_only": sorted(paired["short_only"]),
        }
        if seed_counts is not None:
            previous_passes = rounds[-1]["passed_by_seed_error"] if rounds else {}
            row["scored_attempts_by_seed_error"] = {
                code: {
                    arm: count - previous_passes.get(code, {}).get(f"{arm}_passed", 0)
                    for arm in ("json", "short")
                }
                for code, count in seed_counts.items()
            }
            json_counts = Counter(codes[case] for case in json_pass)
            short_counts = Counter(codes[case] for case in short_pass)
            row["new_passes_by_seed_error"] = {
                code: {
                    "json": json_counts[code] - previous_passes.get(code, {}).get("json_passed", 0),
                    "short": short_counts[code] - previous_passes.get(code, {}).get("short_passed", 0),
                }
                for code in seed_counts
            }
            row["passed_by_seed_error"] = {
                code: {"json_passed": json_counts[code], "short_passed": short_counts[code]}
                for code in seed_counts
            }
            paired_counts = {
                outcome: Counter(codes[case] for case in cases) for outcome, cases in paired.items()
            }
            row["paired_by_seed_error"] = {
                code: {outcome: counts[code] for outcome, counts in paired_counts.items()}
                for code in seed_counts
            }
        rounds.append(row)
    summary = {"cases": len(structured), "rounds": rounds}
    final = rounds[-1]
    summary["final_comparison"] = pass_difference(
        final["round"], len(structured), len(final["json_only"]), len(final["short_only"]),
    )
    if seed_counts is not None:
        paired = final["paired_by_seed_error"]
        summary["final_comparison_by_seed_error"] = {
            code: pass_difference(final["round"], count, paired[code]["json_only"], paired[code]["short_only"])
            for code, count in seed_counts.items()
        }
    summary["first_pass_rounds_by_case"] = {
        case: {"json": structured[case], "short": short[case]} for case in sorted(structured)
    }
    first_pass = {"json_earlier": [], "short_earlier": [], "same_round": []}
    for case in sorted(structured):
        json_round, short_round = structured[case], short[case]
        if json_round is None or short_round is None:
            continue
        if json_round < short_round:
            first_pass["json_earlier"].append(case)
        elif short_round < json_round:
            first_pass["short_earlier"].append(case)
        else:
            first_pass["same_round"].append(case)
    summary["first_pass_comparison"] = first_pass
    summary["scored_attempts"] = {
        arm: sum(row["scored_attempts"][arm] for row in rounds)
        for arm in ("json", "short")
    }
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
            manifest_data = MANIFEST.read_bytes()
            manifest_hash = hashlib.sha256(manifest_data).hexdigest()
            manifest = load_cases(manifest_data)
            case_ids = {case["id"] for case in manifest}
            codes = {case["id"]: case["error"]["code"] for case in manifest}
        structured, excluded, json_hash = read_outcomes(
            args.json_outcomes, case_ids, trial_hash=trial_hash, arm="json",
        )
        short, short_excluded, short_hash = read_outcomes(
            args.short_outcomes, case_ids, trial_hash=trial_hash, arm="short",
        )
        if excluded != short_excluded:
            raise ValueError("paired outcome files must declare identical exclusions and reasons")
    except (OSError, ValueError) as exc:
        parser.exit(2, f"{exc}\n")
    included_codes = None if codes is None else {case: codes[case] for case in structured}
    summary = summarize(structured, short, included_codes)
    summary["outcome_files_sha256"] = {"json": json_hash, "short": short_hash}
    if excluded:
        summary["excluded_cases"] = dict(sorted(excluded.items()))
        if codes is not None:
            summary["excluded_seed_error_counts"] = dict(sorted(Counter(codes[case] for case in excluded).items()))
    if args.trial is not None:
        summary["trial_sha256"] = trial_hash
        provenance = {
            field: trial[field]
            for field in ("corpus_revision", "compiler_sha256", "settings")
            if field in trial
        }
        if provenance:
            summary["recorded_trial_provenance"] = provenance
    else:
        summary["manifest_sha256"] = manifest_hash
    print(json.dumps(summary, indent=2))


if __name__ == "__main__":
    main()
