#!/usr/bin/env python3
"""Check paired ownership comparisons for an explicit list of inputs.

    python3 tools/oc_paired.py ANDLANG INPUT [INPUT ...]

Run from the repository root. Only ``oc-moves`` and ``oc-drops`` are invoked.
The first incomplete comparison stops the run. Each run keeps the input paths,
stdout, stderr and statuses in a new directory under TMPDIR. Both MOVES and
DROPS must report an explicit skipped count, including when it is zero.
"""

from pathlib import Path
import re
import subprocess
import sys
import tempfile


class IncompleteComparison(Exception):
    """An output or run did not establish a complete zero-difference result."""


SUMMARY_PATTERNS = {
    "CONTROL": re.compile(r"CONTROL\tmove removed\t([0-9]+) of ([0-9]+) noticed\Z"),
    "EDGES": re.compile(r"EDGES\t([0-9]+) of ([0-9]+) noticed\Z"),
    "MOVES": re.compile(r"MOVES\t([0-9]+) same\t([0-9]+) flow-only\t([0-9]+) graph-only\t([0-9]+) skipped\Z"),
    "TEMPS": re.compile(r"TEMPS\t([0-9]+) same\t([0-9]+) graph-only\t([0-9]+) core-only\Z"),
    "LOCALS": re.compile(r"LOCALS\t([0-9]+) same\t([0-9]+) graph-only\t([0-9]+) core-only\Z"),
    "DROPS": re.compile(r"DROPS\t([0-9]+) same\t([0-9]+) graph-only\t([0-9]+) core-only\t([0-9]+) skipped\Z"),
    "RETIRED": re.compile(r"RETIRED\t([0-9]+) same\t([0-9]+) of ([0-9]+) noticed\Z"),
}
RETIRE_PATTERN = re.compile(r"RETIRE\t([0-9]+)\t([0-9]+)\t([0-9]+)\t([01]+)\Z")
EXPECTED = {
    "moves": {"CONTROL", "EDGES", "MOVES"},
    "drops": {"TEMPS", "LOCALS", "DROPS", "RETIRED"},
}
DIFFERENCE_PREFIXES = ("MOVE\t", "DROP\t", "TEMP\t", "LOCAL\t", "ORDER\t", "SKIP\t")


def validate_output(mode, output):
    """Require one well-formed, complete, all-zero summary set for a mode."""
    if mode not in EXPECTED:
        raise IncompleteComparison(f"unknown mode: {mode}")
    summaries = {}
    retirements = []
    for line in output.splitlines():
        if line.startswith(DIFFERENCE_PREFIXES):
            raise IncompleteComparison(f"difference or skip record: {line}")
        label = line.split("\t", 1)[0]
        if label == "RETIRE":
            match = RETIRE_PATTERN.fullmatch(line)
            if mode != "drops" or match is None:
                raise IncompleteComparison(f"malformed or unexpected retirement record: {line}")
            retirements.append((int(match[1]), int(match[2]), int(match[3]), match[4]))
            continue
        if label not in EXPECTED[mode]:
            raise IncompleteComparison(f"unexpected output record: {line}")
        if label in summaries:
            raise IncompleteComparison(f"duplicate {label} summary")
        match = SUMMARY_PATTERNS[label].fullmatch(line)
        if match is None:
            raise IncompleteComparison(f"malformed {label} summary: {line}")
        summaries[label] = tuple(int(value) for value in match.groups())

    if set(summaries) != EXPECTED[mode]:
        missing = sorted(EXPECTED[mode] - set(summaries))
        raise IncompleteComparison(f"missing summary: {', '.join(missing)}")
    if mode == "moves":
        noticed, tried = summaries["CONTROL"]
        same, flow_only, graph_only, skipped = summaries["MOVES"]
        detected, changed = summaries["EDGES"]
        if detected != changed or changed % 2 or changed > 2 * same:
            raise IncompleteComparison("executing-edge damage control incomplete")
        if tried != 2 * same:
            raise IncompleteComparison("removal control does not cover both producers")
        if noticed != tried:
            raise IncompleteComparison(f"move removal control noticed {noticed} of {tried}")
        if flow_only or graph_only or skipped:
            raise IncompleteComparison("moves summary reports differences or skipped comparisons")
    else:
        for label in ("TEMPS", "LOCALS"):
            _, graph_only, core_only = summaries[label]
            if graph_only or core_only:
                raise IncompleteComparison(f"{label} summary reports differences")
        drops_same, graph_only, core_only, skipped = summaries["DROPS"]
        if graph_only or core_only or skipped:
            raise IncompleteComparison("drops summary reports differences or skipped comparisons")
        retired_same, noticed, tried = summaries["RETIRED"]
        retirement_keys = set(retirements)
        if len(retirement_keys) != len(retirements):
            raise IncompleteComparison("duplicate retirement detail state")
        if len(retirements) != retired_same:
            raise IncompleteComparison("retirement detail count does not match summary")
        if tried != 4 * retired_same:
            raise IncompleteComparison("retirement control does not cover both sides")
        if noticed != tried:
            raise IncompleteComparison(f"retirement control noticed {noticed} of {tried}")
        held = sum("1" in bits for _, _, _, bits in retirements)
        if held != drops_same:
            raise IncompleteComparison("held retirement count does not match DROPS.same")
    return True


def validate_coverage(expected_inputs, entries):
    """Validate successful results for the exact input/mode Cartesian set."""
    expected_inputs = list(expected_inputs)
    if not expected_inputs:
        raise IncompleteComparison("no expected inputs")
    if len(set(expected_inputs)) != len(expected_inputs):
        raise IncompleteComparison("duplicate expected input")
    expected = {(str(path), mode) for path in expected_inputs for mode in ("moves", "drops")}
    seen = set()
    for input_path, mode, result in entries:
        key = (str(input_path), mode)
        if key not in expected:
            raise IncompleteComparison(f"unexpected result: {key[0]} {mode}")
        if key in seen:
            raise IncompleteComparison(f"duplicate result: {key[0]} {mode}")
        seen.add(key)
        if result.stderr:
            raise IncompleteComparison(f"{input_path} {mode}: unexpected diagnostics")
        if result.returncode != 0:
            raise IncompleteComparison(f"{input_path} {mode} failed (status {result.returncode})")
        try:
            output = result.stdout.decode("utf-8", errors="strict") if isinstance(result.stdout, bytes) else result.stdout
        except UnicodeError as error:
            raise IncompleteComparison(f"{input_path} {mode}: output is not valid UTF-8: {error}") from error
        try:
            validate_output(mode, output)
        except IncompleteComparison as error:
            raise IncompleteComparison(f"{input_path} {mode}: {error}") from error
    missing = expected - seen
    if missing:
        rendered = ", ".join(f"{path} {mode}" for path, mode in sorted(missing))
        raise IncompleteComparison(f"missing results: {rendered}")
    return True


def retain_attempt(directory, number, input_path, mode, result):
    stem = f"{number:04d}-{mode}"
    stdout = result.stdout.encode("utf-8") if isinstance(result.stdout, str) else result.stdout
    stderr = result.stderr.encode("utf-8") if isinstance(result.stderr, str) else result.stderr
    (directory / f"{stem}.stdout").write_bytes(stdout)
    (directory / f"{stem}.stderr").write_bytes(stderr)
    (directory / f"{stem}.rc").write_text(f"{result.returncode}\n", encoding="ascii")
    (directory / f"{stem}.input").write_text(str(input_path) + "\n", encoding="utf-8")


def main(argv=None):
    argv = sys.argv[1:] if argv is None else argv
    if len(argv) < 2:
        raise SystemExit(__doc__)
    compiler, *inputs = argv
    try:
        if len(set(inputs)) != len(inputs):
            raise IncompleteComparison("duplicate expected input")
        evidence = Path(tempfile.mkdtemp(prefix="oc-paired-"))

        def attempts():
            for number, input_path in enumerate(inputs, 1):
                for mode, command in (("moves", "oc-moves"), ("drops", "oc-drops")):
                    try:
                        result = subprocess.run(
                            [compiler, command, input_path],
                            cwd=Path(__file__).resolve().parents[1],
                            capture_output=True,
                            check=False,
                        )
                    except OSError as error:
                        stem = f"{number:04d}-{mode}"
                        (evidence / f"{stem}.stdout").write_bytes(b"")
                        (evidence / f"{stem}.stderr").write_text(str(error), encoding="utf-8")
                        (evidence / f"{stem}.rc").write_text("launch-error\n", encoding="ascii")
                        (evidence / f"{stem}.input").write_text(str(input_path) + "\n", encoding="utf-8")
                        raise IncompleteComparison(f"{input_path} {mode}: launch failed: {error}") from error
                    retain_attempt(evidence, number, input_path, mode, result)
                    yield input_path, mode, result

        validate_coverage(inputs, attempts())
    except (IncompleteComparison, OSError, UnicodeError) as error:
        print(f"oc-paired: incomplete: {error}", file=sys.stderr)
        if "evidence" in locals():
            print(f"attempts retained: {evidence}", file=sys.stderr)
        return 1
    print(f"oc-paired: {len(inputs)} inputs, {2 * len(inputs)} comparisons complete; attempts: {evidence}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
