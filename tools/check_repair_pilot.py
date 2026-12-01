#!/usr/bin/env python3
"""Validate the local repair pilot without calling a model."""

import argparse
import json
import os
import subprocess
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MANIFEST = ROOT / "docs/evals/repair-pilot.json"


def verify_case(compiler, case, directory):
    directory.mkdir()
    source = (ROOT / case["source"]).read_bytes()
    original = case["original"].encode("utf-8")
    seed = case["seed"].encode("utf-8")
    if original == seed or source.count(original) != 1:
        raise ValueError("seed must replace exactly one occurrence with different bytes")
    program = directory / "main.and"

    def run(*args):
        return subprocess.run(
            [compiler, *args, program],
            cwd=directory,
            env={**os.environ, "ANDLANG_CACHE_DIR": str(directory / "cache")},
            capture_output=True,
            timeout=30,
        )

    program.write_bytes(source)
    checked = run("check", "--format=json")
    if checked.returncode != 0:
        raise ValueError(f"known-good check failed: {checked.stderr!r}")
    result = run("run")
    expected = (case["exit"], case["stdout"].encode("utf-8"), b"")
    actual = (result.returncode, result.stdout, result.stderr)
    if actual != expected:
        raise ValueError(f"known-good behavior: expected {expected!r}, got {actual!r}")

    program.write_bytes(source.replace(original, seed, 1))
    broken = run("check", "--format=json")
    if broken.returncode != 1:
        raise ValueError(f"seed check exited {broken.returncode}, expected 1")
    diagnostics = [json.loads(line) for line in broken.stderr.splitlines()]
    errors = [diag for diag in diagnostics if diag.get("severity") == "error"]
    expected_error = case["error"]
    if len(errors) != 1 or any(errors[0].get(key) != value for key, value in expected_error.items()):
        raise ValueError(f"seed diagnostic: expected one error {expected_error!r}, got {errors!r}")
    if errors[0].get("version") != 1 or errors[0].get("path") != str(program):
        raise ValueError(f"unexpected diagnostic version or source path: {errors[0]!r}")

    borrow = errors[0].get("borrow") or {}
    for key, expected_value in case.get("borrow", {}).items():
        if key in ("creation", "later_use"):
            expected_value = {"path": str(program), **expected_value}
        actual_value = borrow.get(key)
        if actual_value != expected_value:
            raise ValueError(f"borrow {key}: expected {expected_value!r}, got {actual_value!r}")

    short = run("check", "--error-format=short")
    span = expected_error["span"]
    prefix = f"{program}:{span['line']}:{span['column']}: error[{expected_error['code']}]: "
    # Allow warning lines, as in the JSON check, but require exactly one error.
    short_errors = [
        line
        for line in short.stderr.decode("utf-8").splitlines()
        if ": error[" in line
    ]
    if short.returncode != 1 or len(short_errors) != 1 or not short_errors[0].startswith(prefix):
        raise ValueError(
            f"short diagnostic: expected exit 1 and one error at {prefix!r}, "
            f"got exit {short.returncode} and {short.stderr!r}"
        )


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--stage0", type=Path, required=True, help="built andlang executable")
    args = parser.parse_args()
    compiler = args.stage0.resolve()
    cases = json.loads(MANIFEST.read_text(encoding="utf-8"))
    with tempfile.TemporaryDirectory(prefix="andlang-repair-") as work:
        for index, case in enumerate(cases):
            try:
                verify_case(compiler, case, Path(work).resolve() / str(index))
            except (OSError, ValueError, subprocess.TimeoutExpired) as exc:
                parser.exit(1, f"{case['id']}: {exc}\n")
            print(f"{case['id']}: verified")
    print(f"Repair pilot: {len(cases)} cases verified (no model run)")


if __name__ == "__main__":
    main()
