#!/usr/bin/env python3
"""Check and run one trusted candidate against the repair pilot's behavior oracle."""

import argparse
import json
import subprocess
import sys
import tempfile
from pathlib import Path

from check_repair_pilot import MANIFEST, PROGRAM_NAME, check_behavior, run_program


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--stage0", type=Path, required=True, help="built andlang executable")
    parser.add_argument(
        "--check-only", choices=("json", "short"),
        help="write compiler feedback to stdout without executing the candidate",
    )
    parser.add_argument("case", help="case ID from the pilot manifest")
    parser.add_argument("candidate", type=Path, help="reviewed Andlang source to execute locally")
    args = parser.parse_args()
    cases = {case["id"]: case for case in json.loads(MANIFEST.read_text(encoding="utf-8"))}
    if args.case not in cases:
        parser.error(f"unknown repair case: {args.case}")

    compiler = args.stage0.resolve()
    try:
        source = args.candidate.read_bytes()
        with tempfile.TemporaryDirectory(prefix="andlang-repair-score-") as work:
            directory = Path(work)
            (directory / PROGRAM_NAME).write_bytes(source)
            format_name = args.check_only or "json"
            checked = run_program(compiler, directory, "check", f"--error-format={format_name}")
            if checked.returncode not in (0, 1):
                parser.exit(2, f"{args.case}: compiler exited {checked.returncode}: {checked.stderr!r}\n")
            if args.check_only:
                sys.stdout.buffer.write(checked.stderr)
                return checked.returncode
            if checked.returncode != 0:
                parser.exit(1, f"{args.case}: candidate check failed: {checked.stderr!r}\n")
            check_behavior(compiler, cases[args.case], directory)
    except (OSError, subprocess.TimeoutExpired) as exc:
        parser.exit(2, f"{args.case}: could not score candidate: {exc}\n")
    except ValueError as exc:
        parser.exit(1, f"{args.case}: {exc}\n")
    print(f"{args.case}: candidate passed check and behavior")


if __name__ == "__main__":
    sys.exit(main())
