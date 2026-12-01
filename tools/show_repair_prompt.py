#!/usr/bin/env python3
"""Print one validated frozen repair prompt without calling a model."""

import argparse
import sys
from pathlib import Path

from summarize_repair_pilot import read_trial_archive


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--trial", required=True, type=Path, help="frozen trial.json next to its prompt exports")
    parser.add_argument("--arm", required=True, choices=("json", "short"))
    parser.add_argument("case", help="case ID in the frozen trial")
    args = parser.parse_args()
    try:
        _, _, exports = read_trial_archive(args.trial)
        prompts = exports[f"{args.arm}-prompts.jsonl"]
        if args.case not in prompts:
            raise ValueError(f"case is not in the frozen trial: {args.case}")
        data = prompts[args.case].encode("utf-8")
    except (OSError, ValueError) as exc:
        parser.exit(2, f"cannot select prompt: {exc}\n")
    sys.stdout.buffer.write(data)


if __name__ == "__main__":
    main()
