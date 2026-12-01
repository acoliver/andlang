#!/usr/bin/env python3
"""Check and run one trusted candidate against the repair pilot's behavior oracle."""

import argparse
import hashlib
import json
import re
import subprocess
import sys
import tempfile
from pathlib import Path

from check_repair_pilot import (
    MANIFEST,
    PROGRAM_NAME,
    BehaviorBuildError,
    BehaviorMismatch,
    check_behavior,
    run_program,
    scoring_files_sha256,
)
from summarize_repair_pilot import read_trial


def has_source_error(stderr, format_name):
    if format_name == "short":
        path = re.escape(PROGRAM_NAME.encode("utf-8"))
        pattern = rb"^" + path + rb":[1-9][0-9]*:[1-9][0-9]*: error\[E[0-9]{4}\]: \S"
        # Short messages may span multiple lines; reject recognizable driver diagnostics.
        driver = rb"^(?:error|warning)\[[EW][0-9]{4}\]:"
        return re.search(pattern, stderr, re.M) is not None and not re.search(driver, stderr, re.M)
    try:
        rows = [json.loads(line) for line in stderr.splitlines() if line.strip()]
    except ValueError:
        return False
    return all(is_source_diagnostic(row) for row in rows) and any(row["severity"] == "error" for row in rows)


def is_source_diagnostic(row):
    if not isinstance(row, dict) or row.get("version") != 1 or row.get("path") != PROGRAM_NAME:
        return False
    prefix = {"error": "E", "warning": "W"}
    severity, code, span, message = (row.get(key) for key in ("severity", "code", "span", "message"))
    return (
        isinstance(severity, str) and severity in prefix
        and isinstance(code, str) and re.fullmatch(prefix[severity] + r"[0-9]{4}", code) is not None
        and isinstance(span, dict)
        and all(type(span.get(key)) is int and span[key] > 0 for key in ("line", "column"))
        and isinstance(message, str) and bool(message.strip())
    )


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
        cases = {case["id"]: case for case in json.loads(manifest)}
    except (OSError, ValueError) as exc:
        parser.exit(2, f"{args.case}: could not validate scoring inputs: {exc}\n")
    if args.case not in cases:
        parser.error(f"unknown repair case: {args.case}")

    try:
        source = args.candidate.read_bytes()
        with tempfile.TemporaryDirectory(prefix="andlang-repair-score-") as work:
            directory = Path(work)
            (directory / PROGRAM_NAME).write_bytes(source)
            format_name = args.check_only or args.retry_feedback or "json"
            checked = run_program(compiler, directory, "check", f"--error-format={format_name}")
            if checked.returncode not in (0, 1):
                parser.exit(2, f"{args.case}: compiler exited {checked.returncode}: {checked.stderr!r}\n")
            if checked.returncode == 1 and not has_source_error(checked.stderr, format_name):
                parser.exit(2, f"{args.case}: compiler exited 1 without a source error transcript: {checked.stderr!r}\n")
            if args.check_only:
                sys.stdout.buffer.write(checked.stderr)
                return checked.returncode
            if checked.returncode != 0:
                if args.retry_feedback:
                    sys.stdout.buffer.write(checked.stderr)
                    return 1
                parser.exit(1, f"{args.case}: candidate check failed: {checked.stderr!r}\n")
            check_behavior(compiler, cases[args.case], directory)
    except (BehaviorBuildError, OSError, subprocess.TimeoutExpired) as exc:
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
