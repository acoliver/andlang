#!/usr/bin/env python3
"""Check and run one trusted candidate against the repair pilot's behavior oracle."""

import argparse
import hashlib
import re
import subprocess
import sys
import tempfile
from pathlib import Path

from check_repair_pilot import (
    MANIFEST,
    PROGRAM_NAME,
    ROOT,
    BehaviorToolError,
    BehaviorMismatch,
    load_cases,
    matches_staged_source,
    prepare_behavior_oracle,
    read_source_diagnostics,
    resolve_source_fixture,
    run_behavior,
    run_program,
    scoring_files_sha256,
)
from summarize_repair_pilot import read_trial


def source_check_status(stderr, format_name):
    """Return the exit status supported by the transcript, or None if invalid."""
    if format_name == "short":
        # Keep the original bytes for feedback, but reject text the model cannot decode.
        try:
            stderr.decode("utf-8")
        except UnicodeDecodeError:
            return None
        # A bare CR can hide a diagnostic from the line-anchored header checks.
        if b"\r" in stderr.replace(b"\r\n", b"\n"):
            return None
        if not stderr.strip():
            return 0
        # Short messages can have continuation lines, but the first line must
        # be a source header and any other diagnostic headers must also be local.
        header = re.compile(
            rb"^(?P<path>[^\r\n]+?):(?P<line>[0-9]+):(?P<column>[0-9]+): "
            rb"(?P<severity>error|warning)\[(?P<code>[^\]\r\n]*)\]:(?P<message>[^\r\n]*)",
            re.M,
        )
        if not header.match(stderr) or re.search(rb"^(?:error|warning)\[[EW][0-9]{4}\]:", stderr, re.M):
            return None
        path = PROGRAM_NAME.encode("utf-8")
        has_error = False
        for match in header.finditer(stderr):
            is_error = match["severity"] == b"error"
            code = rb"E[0-9]{4}" if is_error else rb"W[0-9]{4}"
            if (
                match["path"] != path
                or match["line"].startswith(b"0") or match["column"].startswith(b"0")
                or not re.fullmatch(code, match["code"])
                or not re.match(rb" \S", match["message"])
            ):
                return None
            has_error |= is_error
        return int(has_error)
    try:
        rows = read_source_diagnostics(stderr, "candidate check")
    except ValueError:
        return None
    return int(any(row["severity"] == "error" for row in rows))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--stage0", type=Path, required=True, help="built andlang executable")
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument(
        "--check-only", choices=("json", "short"),
        help="write compiler feedback to stdout without executing the candidate",
    )
    mode.add_argument(
        "--retry-feedback", choices=("json", "short"),
        help="score reviewed source and write only model-facing retry feedback to stdout",
    )
    parser.add_argument("--trial", type=Path, help="verify inputs against a frozen trial.json")
    parser.add_argument("case", help="case ID from the pilot manifest")
    parser.add_argument("candidate", type=Path, help="reviewed Andlang source to execute locally")
    args = parser.parse_args()
    compiler = args.stage0.resolve()
    try:
        manifest = MANIFEST.read_bytes()
        trial = None
        if args.trial is not None:
            trial, _ = read_trial(args.trial)
            if hashlib.sha256(manifest).hexdigest() != trial.get("manifest_sha256"):
                raise ValueError("current corpus manifest does not match the frozen trial")
            if args.case not in trial["case_ids"]:
                raise ValueError(f"case is not in the frozen trial: {args.case}")
            if hashlib.sha256(compiler.read_bytes()).hexdigest() != trial.get("compiler_sha256"):
                raise ValueError("compiler binary does not match the frozen trial")
            if "scoring_files_sha256" in trial and trial["scoring_files_sha256"] != scoring_files_sha256():
                raise ValueError("scoring tools do not match the frozen trial")
        cases = {case["id"]: case for case in load_cases(manifest)}
        if trial is not None and args.case in cases:
            case = cases[args.case]
            if "seed_error_codes" in trial:
                error = case.get("error")
                if not isinstance(error, dict) or error.get("code") != trial["seed_error_codes"][args.case]:
                    raise ValueError("current seed error code does not match the frozen trial")
            if "source_fixture_sha256_by_case" in trial:
                fixture = resolve_source_fixture(ROOT, case.get("source"))
                expected = trial["source_fixture_sha256_by_case"][args.case]
                if hashlib.sha256(fixture.read_bytes()).hexdigest() != expected:
                    raise ValueError("current source fixture does not match the frozen trial")
    except (OSError, ValueError) as exc:
        parser.exit(2, f"{args.case}: could not validate scoring inputs: {exc}\n")
    if args.case not in cases:
        parser.error(f"unknown repair case: {args.case}")

    try:
        oracle = None if args.check_only else prepare_behavior_oracle(cases[args.case])
        source = args.candidate.read_bytes()
        with tempfile.TemporaryDirectory(prefix="andlang-repair-score-") as work:
            directory = Path(work)
            program = directory / PROGRAM_NAME
            program.write_bytes(source)
            format_name = args.check_only or args.retry_feedback or "json"
            if trial is not None and hashlib.sha256(compiler.read_bytes()).hexdigest() != trial["compiler_sha256"]:
                parser.exit(2, f"{args.case}: compiler binary changed before candidate check\n")
            checked = run_program(compiler, directory, "check", f"--error-format={format_name}")
            if trial is not None and hashlib.sha256(compiler.read_bytes()).hexdigest() != trial["compiler_sha256"]:
                parser.exit(2, f"{args.case}: compiler binary changed during candidate check\n")
            if not matches_staged_source(program, source):
                parser.exit(2, f"{args.case}: candidate source changed during compiler check\n")
            if checked.stdout:
                parser.exit(2, f"{args.case}: compiler check returned unexpected stdout\n")
            if checked.returncode not in (0, 1):
                parser.exit(2, f"{args.case}: compiler exited {checked.returncode}: {checked.stderr!r}\n")
            if source_check_status(checked.stderr, format_name) != checked.returncode:
                detail = "without a source error transcript" if checked.returncode == 1 else "with inconsistent diagnostics"
                parser.exit(2, f"{args.case}: compiler exited {checked.returncode} {detail}: {checked.stderr!r}\n")
            if args.check_only:
                sys.stdout.buffer.write(checked.stderr)
                return checked.returncode
            if checked.returncode != 0:
                if args.retry_feedback:
                    sys.stdout.buffer.write(checked.stderr)
                    return 1
                parser.exit(1, f"{args.case}: candidate check failed: {checked.stderr!r}\n")
            run_behavior(
                compiler, oracle, directory,
                expected_compiler_digest=trial["compiler_sha256"] if trial is not None else None,
            )
    except (BehaviorToolError, OSError, subprocess.TimeoutExpired) as exc:
        parser.exit(2, f"{args.case}: could not score candidate: {exc}\n")
    except BehaviorMismatch as exc:
        if args.retry_feedback:
            print("The candidate passed the compiler check but did not preserve the required behavior.")
            return 1
        parser.exit(1, f"{args.case}: {exc}\n")
    except ValueError as exc:
        parser.exit(2, f"{args.case}: invalid behavior oracle: {exc}\n")
    if args.retry_feedback:
        return 0
    print(f"{args.case}: candidate passed check and behavior")


if __name__ == "__main__":
    sys.exit(main())
