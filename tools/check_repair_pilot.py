#!/usr/bin/env python3
"""Validate the local repair pilot without calling a model."""

import argparse
import hashlib
import json
import math
import os
import re
import subprocess
import tempfile
from contextlib import contextmanager
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MANIFEST = ROOT / "docs/evals/repair-pilot.json"
PROGRAM_NAME = "main.and"
DIAGNOSTICS_SEPARATOR = "\nCompiler diagnostics:\n"
ORACLE_HEADERS = {b"stdout", b"stdout-file", b"stderr", b"stderr-contains", b"exit"}
OTHER_HEADERS = {b"spec", b"since", b"profile", b"args", b"expect-error", b"expect-warning", b"no-other-diagnostics"}


def load_unambiguous_json(data):
    if isinstance(data, (bytes, bytearray)):
        try:
            data = data.decode("utf-8")
        except UnicodeDecodeError as exc:
            raise ValueError("JSON input must be UTF-8") from exc

    def unique_object(pairs):
        result = {}
        for key, value in pairs:
            if key in result:
                raise ValueError(f"duplicate JSON key: {key!r}")
            result[key] = value
        return result

    def finite_number(token):
        value = float(token)
        if not math.isfinite(value):
            raise ValueError("JSON numbers must be finite")
        return value

    return json.loads(data, object_pairs_hook=unique_object,
                      parse_float=finite_number, parse_constant=finite_number)


def validate_settings(settings):
    if not isinstance(settings, dict) or settings.keys() != {"provider", "model", "revision", "sampling"}:
        raise ValueError("settings must contain provider, model, revision, and sampling")
    for key in ("provider", "model", "revision"):
        if not isinstance(settings[key], str) or not settings[key].strip():
            raise ValueError(f"settings.{key} must be a nonempty string")
    if not isinstance(settings["sampling"], dict) or not settings["sampling"]:
        raise ValueError("settings.sampling must record the actual decoding settings")
    try:
        encoded = json.dumps(settings, allow_nan=False, ensure_ascii=False).encode("utf-8")
    except UnicodeEncodeError as exc:
        raise ValueError("settings must contain only valid UTF-8 text") from exc
    except (TypeError, ValueError) as exc:
        raise ValueError("settings must be JSON-serializable and contain only finite numbers") from exc
    if load_unambiguous_json(encoded) != settings:
        raise ValueError("settings must round-trip through JSON without changing values or object keys")
    return settings


def load_cases(data):
    cases = load_unambiguous_json(data)
    if not isinstance(cases, list) or not cases:
        raise ValueError("repair manifest must be a nonempty list of cases")
    ids = set()
    for case in cases:
        if not isinstance(case, dict) or not isinstance(case.get("id"), str) or not case["id"].strip():
            raise ValueError("each repair case must have a nonempty string ID")
        try:
            case["id"].encode("utf-8")
        except UnicodeEncodeError as exc:
            raise ValueError("repair case ID must be valid UTF-8 text") from exc
        if case["id"] in ids:
            raise ValueError(f"duplicate repair case ID: {case['id']!r}")
        if "requirement" in case:
            requirement = case["requirement"]
            if not isinstance(requirement, str) or not requirement.strip():
                raise ValueError(f"{case['id']}: requirement must be a nonempty string when supplied")
            try:
                requirement.encode("utf-8")
            except UnicodeEncodeError as exc:
                raise ValueError(f"{case['id']}: requirement must be valid UTF-8 text") from exc
        ids.add(case["id"])
    return cases


def is_source_diagnostic(row):
    if (
        not isinstance(row, dict) or type(row.get("version")) is not int
        or row["version"] != 1 or row.get("path") != PROGRAM_NAME
    ):
        return False
    prefix = {"error": "E", "warning": "W"}
    severity, code, span, message = (row.get(key) for key in ("severity", "code", "span", "message"))
    if not isinstance(message, str) or not message.strip():
        return False
    try:
        message.encode("utf-8")
    except UnicodeEncodeError:
        return False
    return (
        isinstance(severity, str) and severity in prefix
        and isinstance(code, str) and re.fullmatch(prefix[severity] + r"[0-9]{4}", code) is not None
        and isinstance(span, dict)
        and all(type(span.get(key)) is int and span[key] > 0 for key in ("line", "column"))
    )


def read_source_diagnostics(stderr, label):
    records = stderr.removesuffix(b"\n").split(b"\n") if stderr else []
    try:
        rows = [load_unambiguous_json(line) for line in records]
    except ValueError as exc:
        raise ValueError(f"{label} returned invalid JSON diagnostics: {exc}") from exc
    if not all(is_source_diagnostic(row) for row in rows):
        raise ValueError(f"{label} returned an invalid JSON source diagnostic")
    return rows


def render_short_diagnostics(rows):
    return "".join(
        f"{row['path']}:{row['span']['line']}:{row['span']['column']}: "
        f"{row['severity']}[{row['code']}]: {row['message']}\n"
        for row in rows
    )


def scoring_files_sha256():
    tools = Path(__file__).resolve().parent
    names = ("check_repair_pilot.py", "score_repair_pilot.py", "summarize_repair_pilot.py")
    return {name: hashlib.sha256((tools / name).read_bytes()).hexdigest() for name in names}


def redact_behavior_headers(source):
    # Follow the conformance reader: the first non-directive ends the header.
    # Work in bytes so multibyte text and CRLF do not shift diagnostic spans.
    offset = 0
    redacted = bytearray(source)
    for line in source.splitlines(keepends=True):
        if not line.startswith(b"// "):
            break
        content = line.removesuffix(b"\n").removesuffix(b"\r")
        key = content[3:].partition(b":")[0].strip()
        if key in ORACLE_HEADERS:
            redacted[offset:offset + len(content)] = b" " * len(content)
        elif key not in OTHER_HEADERS:
            break
        offset += len(line)
    return bytes(redacted)


def matches_staged_source(program, expected):
    return not program.is_symlink() and program.is_file() and program.read_bytes() == expected


def run_program(compiler, directory, *args):
    return subprocess.run(
        [compiler, *args, PROGRAM_NAME],
        cwd=directory,
        env={**os.environ, "ANDLANG_CACHE_DIR": str(directory / "cache")},
        capture_output=True,
        timeout=30,
    )


class BehaviorMismatch(ValueError):
    """A candidate ran but did not match the case oracle."""


class BehaviorToolError(ValueError):
    """The harness could not obtain a trustworthy behavior result."""


class BehaviorBuildError(BehaviorToolError):
    """Stage0 could not produce an executable for the behavior check."""


def prepare_behavior_oracle(case):
    fragments = case.get("stderr_contains")
    if "stderr_contains" in case and (
        not isinstance(fragments, list) or not fragments
        or any(not isinstance(fragment, str) or not fragment.strip() for fragment in fragments)
    ):
        raise ValueError("stderr_contains must be a nonempty list of nonblank strings")
    exit_status = case.get("exit")
    stdout = case.get("stdout")
    if type(exit_status) is not int:
        raise ValueError("exit must be an integer")
    if not isinstance(stdout, str):
        raise ValueError("stdout must be a string")
    try:
        expected = (exit_status, stdout.encode("utf-8"))
    except UnicodeEncodeError as exc:
        raise ValueError("stdout must be valid UTF-8 text") from exc
    try:
        stderr_fragments = None if fragments is None else [fragment.encode("utf-8") for fragment in fragments]
    except UnicodeEncodeError as exc:
        raise ValueError("stderr_contains must contain valid UTF-8 text") from exc
    return expected, stderr_fragments


def check_behavior(compiler, case, directory):
    run_behavior(compiler, prepare_behavior_oracle(case), directory)


def run_behavior(compiler, oracle, directory, *, expected_compiler_digest=None):
    expected, stderr_fragments = oracle
    program = directory / PROGRAM_NAME
    source = program.read_bytes()
    executable = directory / "candidate-bin"
    if executable.exists() or executable.is_symlink():
        raise BehaviorBuildError("behavior build output already exists")

    def verify_compiler(message):
        if (
            expected_compiler_digest is not None
            and hashlib.sha256(compiler.read_bytes()).hexdigest() != expected_compiler_digest
        ):
            raise BehaviorBuildError(message)

    verify_compiler("compiler binary does not match the trial snapshot before behavior build")
    built = run_program(compiler, directory, "build", "-o", executable)
    verify_compiler("compiler binary changed during behavior build")

    if built.returncode != 0:
        raise BehaviorBuildError(f"behavior build failed (exit {built.returncode}): {built.stderr!r}")
    if not matches_staged_source(program, source):
        raise BehaviorBuildError("candidate source changed during behavior build")

    if executable.is_symlink() or not executable.is_file():
        raise BehaviorBuildError("behavior build did not produce a regular executable file")
    if not os.access(executable, os.X_OK):
        raise BehaviorBuildError("behavior build output is not executable")

    def verify_execution_source():
        if not matches_staged_source(program, source):
            raise BehaviorToolError("candidate source changed during behavior execution")

    try:
        result = subprocess.run([executable], cwd=directory, capture_output=True, timeout=30)
    except subprocess.TimeoutExpired as exc:
        verify_execution_source()
        raise BehaviorMismatch("candidate exceeded the execution timeout") from exc
    verify_execution_source()
    actual = (result.returncode, result.stdout)
    stderr_matches = (
        not result.stderr if stderr_fragments is None
        else all(fragment in result.stderr for fragment in stderr_fragments)
    )
    if actual != expected or not stderr_matches:
        raise BehaviorMismatch(
            f"expected behavior {expected!r} with stderr containing {stderr_fragments!r} "
            f"(null means empty), got {actual!r} with stderr {result.stderr!r}"
        )


def validate_seed_error(error):
    code = error.get("code") if isinstance(error, dict) else None
    span = error.get("span") if isinstance(error, dict) else None
    if not isinstance(code, str) or not re.fullmatch(r"E[0-9]{4}", code):
        raise ValueError("seed error must pin an error code")
    if not valid_pinned_span(span):
        raise ValueError("seed error must pin a valid byte span, line, and column")
    return error


def valid_pinned_span(span):
    return (
        isinstance(span, dict) and span.keys() == {"start", "end", "line", "column"}
        and all(type(value) is int for value in span.values())
        and 0 <= span["start"] <= span["end"]
        and span["line"] >= 1 and span["column"] >= 1
    )


def validate_seed_location(span, source):
    start, end = span["start"], span["end"]
    if end > len(source):
        raise ValueError("seed error byte span exceeds the seeded source length")
    if any(offset < len(source) and (source[offset] & 0xC0) == 0x80 for offset in (start, end)):
        raise ValueError("seed error byte span must start and end at UTF-8 character boundaries")
    line_start = source.rfind(b"\n", 0, start) + 1
    location = (source.count(b"\n", 0, start) + 1, len(source[line_start:start].decode("utf-8")) + 1)
    if location != (span["line"], span["column"]):
        line, column = location
        raise ValueError(f"seed error line and column do not match its byte offset; expected {line}:{column}")


def resolve_source_fixture(root, source_path):
    if not isinstance(source_path, str) or not source_path.strip():
        raise ValueError("source must be a nonempty path")
    relative_path = Path(source_path)
    if relative_path.is_absolute():
        raise ValueError("source must be relative to the repository")
    root = root.resolve()
    fixture_path = (root / relative_path).resolve()
    if not fixture_path.is_relative_to(root):
        raise ValueError("source must resolve inside the repository")
    return fixture_path


def verify_case(compiler, case, directory, *, expected_fixture=None, expected_compiler_digest=None):
    expected_error = validate_seed_error(case.get("error"))
    source_path = case.get("source")
    original = case.get("original")
    seed = case.get("seed")
    fixture_path = resolve_source_fixture(ROOT, source_path)
    if not isinstance(original, str) or not original or not isinstance(seed, str):
        raise ValueError("original must be a nonempty string and seed must be a string")
    source = fixture_path.read_bytes()
    if expected_fixture is not None and (fixture_path, hashlib.sha256(source).hexdigest()) != expected_fixture:
        raise ValueError("source fixture does not match its trial snapshot")
    original, seed = original.encode("utf-8"), seed.encode("utf-8")
    if original == seed or source.count(original) != 1:
        raise ValueError("seed must replace exactly one occurrence with different bytes")
    seeded_source = redact_behavior_headers(source.replace(original, seed, 1))
    redacted_original = redact_behavior_headers(source)
    if seeded_source == redacted_original:
        raise ValueError("seed must change the source after behavior header redaction")
    start = source.index(original)
    end = start + len(original)
    # A seed must not change which oracle headers are visible in the prompt.
    if (
        redacted_original[start:end] != original
        or seeded_source != redacted_original[:start] + seed + redacted_original[end:]
    ):
        raise ValueError("seed must preserve behavior header redaction")
    prompt_source = seeded_source.decode("utf-8")
    validate_seed_location(expected_error["span"], seeded_source)
    borrow_pins = case.get("borrow", {})
    if not isinstance(borrow_pins, dict):
        raise ValueError("borrow pins must be an object")
    for key in ("creation", "later_use"):
        if key in borrow_pins:
            span = borrow_pins[key]
            if not valid_pinned_span(span):
                raise ValueError(f"borrow {key}: must pin a valid byte span, line, and column")
            try:
                validate_seed_location(span, seeded_source)
            except ValueError as exc:
                raise ValueError(f"borrow {key}: {exc}") from exc
    oracle = prepare_behavior_oracle(case)
    directory.mkdir()
    program = directory / PROGRAM_NAME

    def check_staged_source(expected, option, label):
        def verify_compiler(when):
            if (
                expected_compiler_digest is not None
                and hashlib.sha256(compiler.read_bytes()).hexdigest() != expected_compiler_digest
            ):
                raise ValueError(f"compiler binary does not match the trial snapshot {when} {label}")

        verify_compiler("before")
        checked = run_program(compiler, directory, "check", option)
        verify_compiler("after")
        if not matches_staged_source(program, expected):
            raise ValueError(f"staged source changed during {label}")
        if checked.stdout:
            raise ValueError(f"{label} returned unexpected stdout")
        return checked

    program.write_bytes(source)
    checked = check_staged_source(source, "--format=json", "known-good check")
    if checked.returncode != 0:
        raise ValueError(f"known-good check failed: {checked.stderr!r}")
    known_good = read_source_diagnostics(checked.stderr, "known-good check")
    if any(row["severity"] == "error" for row in known_good):
        raise ValueError("known-good check exited 0 with an error diagnostic")
    run_behavior(compiler, oracle, directory, expected_compiler_digest=expected_compiler_digest)

    program.write_bytes(seeded_source)
    broken = check_staged_source(seeded_source, "--format=json", "JSON seed check")
    if broken.returncode != 1:
        raise ValueError(f"seed check exited {broken.returncode}, expected 1")
    diagnostics = read_source_diagnostics(broken.stderr, "seed check")
    errors = [diag for diag in diagnostics if diag["severity"] == "error"]
    if len(errors) != 1 or any(errors[0].get(key) != value for key, value in expected_error.items()):
        raise ValueError(f"seed diagnostic: expected one error {expected_error!r}, got {errors!r}")
    if errors[0].get("version") != 1 or errors[0].get("path") != PROGRAM_NAME:
        raise ValueError(f"unexpected diagnostic version or source path: {errors[0]!r}")

    borrow = errors[0].get("borrow")
    if borrow_pins and not isinstance(borrow, dict):
        raise ValueError("seed diagnostic must contain a borrow object")
    for key, expected_value in borrow_pins.items():
        if key in ("creation", "later_use"):
            expected_value = {"path": PROGRAM_NAME, **expected_value}
        if key not in borrow:
            raise ValueError(f"borrow {key}: missing from seed diagnostic")
        actual_value = borrow[key]
        if actual_value != expected_value:
            raise ValueError(f"borrow {key}: expected {expected_value!r}, got {actual_value!r}")

    short = check_staged_source(seeded_source, "--error-format=short", "short seed check")
    short_diagnostics = short.stderr.decode("utf-8")
    if short.returncode != 1:
        raise ValueError(f"short seed check exited {short.returncode}, expected 1")
    if short_diagnostics != render_short_diagnostics(diagnostics):
        raise ValueError("short arm does not match the rendered JSON seed diagnostics")

    if resolve_source_fixture(ROOT, source_path) != fixture_path or fixture_path.read_bytes() != source:
        raise ValueError("source fixture changed during preflight")

    return {
        "id": case["id"],
        "filename": PROGRAM_NAME,
        **({"requirement": case["requirement"]} if "requirement" in case else {}),
        "source": prompt_source,
        "diagnostics": {
            "json": broken.stderr.decode("utf-8"),
            "short": short_diagnostics,
        },
    }


def repair_prompt(spec, filename, source, diagnostics, requirement=None):
    task = f"Task requirement: {requirement}\n\n" if requirement else ""
    return (
        "Repair the Andlang program below using the language reference and compiler diagnostics. "
        "Preserve the intended behavior. Return only the complete corrected source, "
        "without Markdown fences or explanations.\n\n"
        f"{task}Language reference:\n{spec}\n\n"
        f"Source ({filename}):\n{source}"
        f"{DIAGNOSTICS_SEPARATOR}{diagnostics}"
    )


@contextmanager
def new_output_file(path, mode, **options):
    # An exclusive open makes it safe to clean up our own partial output.
    stream = path.open(mode, **options)
    try:
        with stream:
            yield stream
    except BaseException:
        path.unlink(missing_ok=True)
        raise


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--stage0", type=Path, required=True, help="built andlang executable")
    parser.add_argument("--emit-inputs", type=Path, help="write validated diagnostic pairs to a new JSONL file")
    parser.add_argument(
        "--render-prompts", action="store_true", help="export first-round prompts for a single arm",
    )
    parser.add_argument(
        "--diagnostic-format", choices=("paired", "json", "short"), default="paired",
        help="choose both streams or only the stream for one evaluation arm",
    )
    args = parser.parse_args()
    if args.emit_inputs is None and args.diagnostic_format != "paired":
        parser.error("--diagnostic-format requires --emit-inputs")
    if args.render_prompts and args.diagnostic_format == "paired":
        parser.error("--render-prompts requires --diagnostic-format json or short")
    if args.emit_inputs is not None and (args.emit_inputs.exists() or args.emit_inputs.is_symlink()):
        parser.exit(1, f"cannot export inputs: output already exists: {args.emit_inputs}\n")
    compiler = args.stage0.resolve()
    try:
        cases = load_cases(MANIFEST.read_bytes())
    except (OSError, ValueError) as exc:
        parser.exit(1, f"{MANIFEST}: {exc}\n")
    inputs = []
    with tempfile.TemporaryDirectory(prefix="andlang-repair-") as work:
        for index, case in enumerate(cases):
            try:
                inputs.append(verify_case(compiler, case, Path(work).resolve() / str(index)))
            except (OSError, ValueError, subprocess.TimeoutExpired) as exc:
                parser.exit(1, f"{case['id']}: {exc}\n")
            print(f"{case['id']}: verified")
    if args.emit_inputs is not None:
        try:
            if args.render_prompts:
                spec = (ROOT / "docs/spec/core/language.md").read_text(encoding="utf-8")
            with new_output_file(args.emit_inputs, "x", encoding="utf-8", newline="\n") as output:
                for pair in inputs:
                    if args.render_prompts:
                        prompt = repair_prompt(
                            spec, pair["filename"], pair["source"],
                            pair["diagnostics"][args.diagnostic_format],
                            requirement=pair.get("requirement"),
                        )
                        pair = {"id": pair["id"], "prompt": prompt}
                    elif args.diagnostic_format != "paired":
                        selected = args.diagnostic_format
                        pair = {**pair, "diagnostics": {selected: pair["diagnostics"][selected]}}
                    output.write(json.dumps(pair) + "\n")
        except OSError as exc:
            parser.exit(1, f"cannot export inputs: {exc}\n")
    print(f"Repair pilot: {len(cases)} cases verified (no model run)")


if __name__ == "__main__":
    main()
