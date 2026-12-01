#!/usr/bin/env python3
"""Regression tests for frozen repair trial validation and reporting."""

import hashlib
import json
import os
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

import prepare_repair_trial as preparer

import check_repair_pilot as pilot
from check_repair_pilot import MANIFEST

TOOLS = Path(__file__).resolve().parent


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def write_jsonl(path, rows):
    path.write_text("".join(json.dumps(row) + "\n" for row in rows), encoding="utf-8")


class OracleRedactionTests(unittest.TestCase):
    def test_redacts_only_oracle_headers_and_preserves_byte_offsets(self):
        spec = b"// spec: items.fn\r\n"
        stdout = "// stdout : café".encode("utf-8")
        stderr = b"// stderr-contains: private"
        body = b"\r\nfn main() {}\r\n// stdout: ordinary source comment\r\n"
        original = spec + stdout + b"\r\n" + stderr + b"\r\n" + body
        expected = spec + b" " * len(stdout) + b"\r\n" + b" " * len(stderr) + b"\r\n" + body
        self.assertEqual(pilot.redact_behavior_headers(original), expected)

    def test_ordinary_comment_ends_header(self):
        source = b"// spec: items.fn\n// Ordinary comment\n// exit: 3\nfn main() {}\n"
        self.assertEqual(pilot.redact_behavior_headers(source), source)


class ManifestTests(unittest.TestCase):
    def test_manifest_rejects_lone_surrogates_in_public_fields(self):
        valid = {"id": "café", "requirement": "Preserve the output 🔍"}
        self.assertEqual(pilot.load_cases(json.dumps([valid])), [valid])
        for field, message in (
            ("id", "repair case ID must be valid UTF-8 text"),
            ("requirement", "café: requirement must be valid UTF-8 text"),
        ):
            with self.subTest(field=field):
                data = json.dumps([{**valid, field: "\ud800"}]).encode("utf-8")
                with self.assertRaisesRegex(ValueError, message):
                    pilot.load_cases(data)

    def test_manifest_requires_utf8(self):
        text = '[{"id":"fixture","requirement":"Preserve café"}]'
        self.assertEqual(pilot.load_cases(text.encode("utf-8")), json.loads(text))
        for encoding in ("utf-16", "utf-32"):
            with self.subTest(encoding=encoding):
                with self.assertRaisesRegex(ValueError, "JSON input must be UTF-8"):
                    pilot.load_cases(text.encode(encoding))

    def test_rejects_ambiguous_case_definitions(self):
        for data, message in (
            (b'[{"id":"same"},{"id":"same"}]', "duplicate repair case ID"),
            (b'[{"id":"first","id":"second"}]', "duplicate JSON key"),
            (b'[{"id":" "}]', "nonempty string ID"),
            (b'[null]', "nonempty string ID"),
            (b'[]', "nonempty list"),
        ):
            with self.subTest(data=data), self.assertRaisesRegex(ValueError, message):
                pilot.load_cases(data)

    def test_public_requirement_must_be_nonempty_text_when_present(self):
        for requirement in (None, False, [], {"stdout": "private"}, " \n"):
            with self.subTest(requirement=requirement):
                data = json.dumps([{"id": "fixture", "requirement": requirement}])
                with self.assertRaisesRegex(ValueError, "fixture: requirement must be a nonempty string"):
                    pilot.load_cases(data)
        case = {"id": "fixture", "requirement": "Preserve the output.\nKeep the input order."}
        self.assertEqual(pilot.load_cases(json.dumps([case])), [case])


class SeedPreflightTests(unittest.TestCase):
    def test_source_diagnostic_requires_integer_version(self):
        row = {"version": 1, "severity": "error", "code": "E0601", "path": "main.and",
               "span": {"line": 1, "column": 1}, "message": "fixture error"}
        self.assertTrue(pilot.is_source_diagnostic(row))
        for version in (True, 1.0):
            with self.subTest(version=version):
                self.assertFalse(pilot.is_source_diagnostic({**row, "version": version}))

    def test_invalid_oracle_stops_preflight_before_compiler_or_workspace(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "fixture.and").write_bytes(b"original")
            case = {"source": "fixture.and", "original": "original", "seed": "broken",
                    "error": {"code": "E0601", "span": {"start": 0, "end": 1, "line": 1, "column": 1}},
                    "exit": 0, "stdout": "", "stderr_contains": ["\ud800"]}
            directory = root / "preflight"
            with patch.object(pilot, "ROOT", root), patch.object(pilot, "run_program") as run:
                with self.assertRaisesRegex(ValueError, "stderr_contains must contain valid UTF-8 text"):
                    pilot.verify_case("fixture-compiler", case, directory)
            run.assert_not_called()
            self.assertFalse(directory.exists())

    def test_known_good_check_rejects_unexpected_stdout(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "fixture.and").write_bytes(b"original")
            span = {"start": 0, "end": 1, "line": 1, "column": 1}
            case = {"source": "fixture.and", "original": "original", "seed": "broken",
                    "exit": 0, "stdout": "", "error": {"code": "E0601", "span": span}}
            checked = subprocess.CompletedProcess([], 0, stdout=b"unexpected output")
            with (
                patch.object(pilot, "ROOT", root),
                patch.object(pilot, "run_program", return_value=checked) as run,
                patch.object(pilot, "run_behavior") as behavior,
            ):
                with self.assertRaisesRegex(ValueError, "known-good check returned unexpected stdout"):
                    pilot.verify_case("fixture-compiler", case, root / "preflight")
                run.assert_called_once()
                behavior.assert_not_called()

    def test_known_good_check_reconciles_diagnostics_before_behavior(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "fixture.and").write_bytes(b"original")
            span = {"start": 0, "end": 1, "line": 1, "column": 1}
            case = {"source": "fixture.and", "original": "original", "seed": "broken", "exit": 0, "stdout": "",
                    "error": {"code": "E0601", "span": span}}
            error = {"version": 1, "severity": "error", "code": "E0601", "path": "main.and",
                     "span": span, "message": "fixture error"}
            warning = {**error, "severity": "warning", "code": "W0801"}
            for feedback, message in ((error, "exited 0 with an error diagnostic"),
                                      ({**warning, "path": None}, "invalid JSON source diagnostic"),
                                      (warning, "seed check exited 0")):
                checked = subprocess.CompletedProcess([], 0, stderr=json.dumps(feedback).encode() + b"\n")
                with self.subTest(feedback=feedback), patch.object(pilot, "ROOT", root), \
                        patch.object(pilot, "run_program", return_value=checked) as run, \
                        patch.object(pilot, "run_behavior") as behavior:
                    with self.assertRaisesRegex(ValueError, message):
                        pilot.verify_case("fixture-compiler", case, root / message)
                    if feedback == warning:
                        behavior.assert_called_once()
                        self.assertEqual(run.call_count, 2)
                    else:
                        behavior.assert_not_called()
                        run.assert_called_once()

    def test_non_object_seed_diagnostic_is_a_preflight_error(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "fixture.and").write_bytes(b"original")
            case = {"source": "fixture.and", "original": "original", "seed": "broken", "exit": 0, "stdout": "",
                    "error": {"code": "E0601", "span": {"start": 0, "end": 1, "line": 1, "column": 1}}}
            results = [subprocess.CompletedProcess([], 0),
                       subprocess.CompletedProcess([], 1, stderr=b"null\n")]
            with patch.object(pilot, "ROOT", root), \
                    patch.object(pilot, "run_program", side_effect=results), \
                    patch.object(pilot, "run_behavior"):
                with self.assertRaisesRegex(ValueError, "invalid JSON source diagnostic"):
                    pilot.verify_case("fixture-compiler", case, root / "preflight")

    def test_preflight_stops_if_compiler_changes_during_known_good_check(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "fixture.and").write_bytes(b"original")
            compiler = root / "compiler"
            compiler.write_bytes(b"initial compiler")
            expected_digest = digest(compiler)
            case = {"id": "fixture", "source": "fixture.and", "original": "original", "seed": "broken",
                    "exit": 0, "stdout": "", "error": {
                        "code": "E0601", "span": {"start": 0, "end": 1, "line": 1, "column": 1},
                    }}

            def check(*_):
                compiler.write_bytes(b"changed compiler")
                return subprocess.CompletedProcess([], 0)

            with (
                patch.object(pilot, "ROOT", root),
                patch.object(pilot, "run_program", side_effect=check) as run,
                patch.object(pilot, "run_behavior") as behavior,
            ):
                with self.assertRaisesRegex(ValueError, "compiler binary does not match the trial snapshot after known-good check"):
                    pilot.verify_case(compiler, case, root / "preflight", expected_compiler_digest=expected_digest)
                run.assert_called_once()
                behavior.assert_not_called()

    def test_preflight_rejects_staged_source_rewrites_in_each_check(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "fixture.and").write_bytes(b"original")
            span = {"start": 0, "end": 1, "line": 1, "column": 1}
            case = {"id": "fixture", "source": "fixture.and", "original": "original", "seed": "broken",
                    "exit": 0, "stdout": "", "error": {"code": "E0601", "span": span}}
            row = {"version": 1, "severity": "error", "code": "E0601", "path": "main.and",
                   "span": span, "message": "fixture error"}
            results = [subprocess.CompletedProcess([], 0),
                       subprocess.CompletedProcess([], 1, stderr=json.dumps(row).encode() + b"\n"),
                       subprocess.CompletedProcess([], 1, stderr=pilot.render_short_diagnostics([row]).encode())]
            for index, label in enumerate(("known-good check", "JSON seed check", "short seed check")):
                checks = iter(enumerate(results))

                def check(_compiler, directory, *_):
                    step, result = next(checks)
                    if step == index:
                        (directory / pilot.PROGRAM_NAME).write_bytes(b"changed")
                    return result

                with (
                    self.subTest(check=label), patch.object(pilot, "ROOT", root),
                    patch.object(pilot, "run_program", side_effect=check) as run,
                    patch.object(pilot, "run_behavior") as behavior,
                ):
                    with self.assertRaisesRegex(ValueError, f"staged source changed during {label}"):
                        pilot.verify_case("fixture-compiler", case, root / str(index))
                    self.assertEqual(run.call_count, index + 1)
                    self.assertEqual(behavior.call_count, int(index > 0))

    def test_preflight_rejects_source_that_differs_from_trial_snapshot(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp).resolve()
            fixture = root / "fixture.and"
            fixture.write_bytes(b"original")
            snapshot = (fixture, digest(fixture))
            fixture.write_bytes(b"original changed")
            case = {"id": "fixture", "source": fixture.name, "original": "original", "seed": "broken",
                    "exit": 0, "stdout": "", "error": {"code": "E0601",
                    "span": {"start": 0, "end": 1, "line": 1, "column": 1}}}
            directory = root / "preflight"
            with patch.object(pilot, "ROOT", root), patch.object(pilot, "run_program") as run:
                with self.assertRaisesRegex(ValueError, "source fixture does not match its trial snapshot"):
                    pilot.verify_case("fixture-compiler", case, directory, expected_fixture=snapshot)
            run.assert_not_called()
            self.assertFalse(directory.exists())

    def test_preflight_rejects_fixture_drift_after_diagnostic_checks(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            fixture = root / "fixture.and"
            fixture.write_bytes(b"original")
            span = {"start": 0, "end": 1, "line": 1, "column": 1}
            case = {"id": "fixture", "source": fixture.name, "original": "original", "seed": "broken",
                    "exit": 0, "stdout": "", "error": {"code": "E0601", "span": span}}
            diagnostic = {"version": 1, "severity": "error", "code": "E0601", "path": "main.and",
                          "span": span, "message": "fixture error"}

            def short_check():
                fixture.write_bytes(b"changed")
                return subprocess.CompletedProcess([], 1, stderr=b"main.and:1:1: error[E0601]: fixture error\n")

            results = iter((subprocess.CompletedProcess([], 0),
                            subprocess.CompletedProcess([], 1, stderr=json.dumps(diagnostic).encode() + b"\n")))

            def run_program(_compiler, _directory, *args):
                return short_check() if "--error-format=short" in args else next(results)

            with (
                patch.object(pilot, "ROOT", root),
                patch.object(pilot, "run_program", side_effect=run_program),
                patch.object(pilot, "run_behavior"),
            ):
                with self.assertRaisesRegex(ValueError, "source fixture changed during preflight"):
                    pilot.verify_case("fixture-compiler", case, root / "preflight")

    def test_seed_preflight_rejects_extra_short_feedback(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "fixture.and").write_bytes(b"original")
            span = {"start": 0, "end": 1, "line": 1, "column": 1}
            case = {"source": "fixture.and", "original": "original", "seed": "broken", "exit": 0, "stdout": "",
                    "error": {"code": "E0601", "span": span}}
            diagnostic = {"version": 1, "severity": "error", "code": "E0601", "path": "main.and",
                          "span": span, "message": "fixture error"}
            results = [subprocess.CompletedProcess([], 0),
                       subprocess.CompletedProcess([], 1, stderr=json.dumps(diagnostic).encode() + b"\n"),
                       subprocess.CompletedProcess([], 1, stderr=b"main.and:1:1: error[E0601]: fixture error\nExtra advice.\n")]
            with patch.object(pilot, "ROOT", root), \
                    patch.object(pilot, "run_program", side_effect=results), \
                    patch.object(pilot, "run_behavior"):
                with self.assertRaisesRegex(ValueError, "short arm does not match"):
                    pilot.verify_case("fixture-compiler", case, root / "preflight")

    def test_pinned_null_binding_requires_an_explicit_json_field(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "fixture.and").write_bytes(b"original")
            span = {"start": 0, "end": 1, "line": 1, "column": 1}
            case = {"id": "fixture", "source": "fixture.and", "original": "original", "seed": "broken", "exit": 0, "stdout": "",
                    "error": {"code": "E0601", "span": span}, "borrow": {"binding": None}}
            for binding in ({}, {"binding": None}):
                diagnostic = {"version": 1, "severity": "error", "code": "E0601", "path": "main.and",
                              "span": span, "message": "fixture error", "borrow": binding}
                results = [subprocess.CompletedProcess([], 0),
                           subprocess.CompletedProcess([], 1, stderr=json.dumps(diagnostic).encode() + b"\n"),
                           subprocess.CompletedProcess([], 1, stderr=b"main.and:1:1: error[E0601]: fixture error\n")]
                with self.subTest(binding=binding), patch.object(pilot, "ROOT", root), patch.object(
                    pilot, "run_program", side_effect=results,
                ), patch.object(pilot, "run_behavior"):
                    if not binding:
                        with self.assertRaisesRegex(ValueError, "borrow binding: missing from seed diagnostic"):
                            pilot.verify_case("fixture-compiler", case, root / "missing")
                    else:
                        row = pilot.verify_case("fixture-compiler", case, root / "explicit")
                        self.assertIsNone(json.loads(row["diagnostics"]["json"])["borrow"]["binding"])

    def test_invalid_seed_pin_stops_preflight_before_compiler_invocation(self):
        for error, message in (
            (None, "must pin an error code"),
            ({"code": "W0801"}, "must pin an error code"),
            ({"code": "E0601"}, "must pin a valid byte span"),
            ({"code": "E0601", "span": {"start": 4, "end": 2, "line": 1, "column": 1}},
             "must pin a valid byte span"),
            ({"code": "E0601", "span": {"start": 0, "end": 2, "line": True, "column": 1}},
             "must pin a valid byte span"),
        ):
            with self.subTest(error=error), patch.object(pilot, "run_program") as compiler:
                with self.assertRaisesRegex(ValueError, message):
                    pilot.verify_case("fixture-compiler", {"error": error}, Path("unused"))
                compiler.assert_not_called()

    def test_seed_location_counts_unicode_columns_and_lf_rows(self):
        source = "first\r\né🙂x\r\n".encode("utf-8")
        start = source.index(b"x")
        span = {"start": start, "end": start + 1, "line": 2, "column": 3}
        pilot.validate_seed_location(span, source)
        with self.assertRaisesRegex(ValueError, "expected 2:3"):
            pilot.validate_seed_location({**span, "column": 7}, source)
        for invalid in ({**span, "start": start - 1}, {**span, "start": 7, "end": 8}):
            with self.subTest(span=invalid), self.assertRaisesRegex(ValueError, "UTF-8 character boundaries"):
                pilot.validate_seed_location(invalid, source)
        pilot.validate_seed_location(
            {"start": len(source), "end": len(source), "line": 3, "column": 1}, source,
        )

    def test_invalid_seed_source_stops_preflight_before_compiler_invocation(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "fixture.and").write_bytes(b"original")
            case = {"source": "fixture.and", "original": "original", "seed": "x",
                    "error": {"code": "E0601", "span": {"start": 0, "end": 2, "line": 1, "column": 1}}}
            for changes, message in (
                ({"source": None}, "source must be a nonempty path"),
                ({"original": ""}, "original must be a nonempty string"),
                ({"seed": False}, "seed must be a string"),
                ({}, "byte span exceeds the seeded source length"),
            ):
                with self.subTest(changes=changes), patch.object(pilot, "ROOT", root), \
                        patch.object(pilot, "run_program") as compiler:
                    directory = root / "preflight"
                    with self.assertRaisesRegex(ValueError, message):
                        pilot.verify_case("fixture-compiler", {**case, **changes}, directory)
                    compiler.assert_not_called()
                    self.assertFalse(directory.exists())

    def test_seed_erased_by_behavior_header_redaction_stops_preflight(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "fixture.and").write_bytes(b"// stdout: first\r\nfn main() {}\r\n")
            case = {"source": "fixture.and", "original": "stdout: first", "seed": "stdout: other",
                    "error": {"code": "E0601", "span": {"start": 0, "end": 1, "line": 1, "column": 1}}}
            with patch.object(pilot, "ROOT", root), patch.object(pilot, "run_program") as compiler:
                directory = root / "preflight"
                with self.assertRaisesRegex(ValueError, "seed must change the source after behavior header redaction"):
                    pilot.verify_case("fixture-compiler", case, directory)
                compiler.assert_not_called()
                self.assertFalse(directory.exists())

    def test_seed_cannot_expose_or_mask_behavior_headers(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            fixture = root / "fixture.and"
            case = {"source": "fixture.and", "error": {
                "code": "E0601", "span": {"start": 0, "end": 1, "line": 1, "column": 1},
            }}
            with patch.object(pilot, "ROOT", root), patch.object(pilot, "run_program") as compiler:
                for original, seed in (("// since: v0.07", "// note"), ("// note", "// since: v0.07")):
                    with self.subTest(original=original, seed=seed):
                        fixture.write_text(original + "\n// stdout: private result\nfn main() {}\n", encoding="utf-8")
                        with self.assertRaisesRegex(ValueError, "seed must preserve behavior header redaction"):
                            pilot.verify_case("fixture-compiler", {**case, "original": original, "seed": seed},
                                              root / "preflight")
                compiler.assert_not_called()
                self.assertFalse((root / "preflight").exists())

    def test_source_must_be_repository_relative_and_stay_inside_checkout(self):
        with tempfile.TemporaryDirectory() as tmp:
            parent = Path(tmp)
            root = parent / "repo"
            root.mkdir()
            outside = parent / "outside.and"
            outside.write_bytes(b"original")
            (root / "link.and").symlink_to(outside)
            case = {"original": "original", "seed": "broken",
                    "error": {"code": "E0601", "span": {"start": 0, "end": 1, "line": 1, "column": 1}}}
            with patch.object(pilot, "ROOT", root), patch.object(pilot, "run_program") as compiler:
                for source, message in (
                    (str(outside), "source must be relative to the repository"),
                    ("../outside.and", "source must resolve inside the repository"),
                    ("link.and", "source must resolve inside the repository"),
                ):
                    with self.subTest(source=source), self.assertRaisesRegex(ValueError, message):
                        pilot.verify_case("fixture-compiler", {**case, "source": source}, root / "preflight")
                compiler.assert_not_called()
                self.assertFalse((root / "preflight").exists())

    def test_invalid_borrow_pins_fail_before_compiler_invocation(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "fixture.and").write_text("original", encoding="utf-8")
            span = {"start": 0, "end": 2, "line": 1, "column": 1}
            case = {"source": "fixture.and", "original": "original", "seed": "éx",
                    "error": {"code": "E0601", "span": span}}
            with patch.object(pilot, "ROOT", root), patch.object(pilot, "run_program") as compiler:
                for borrow, message in (
                    ([], "borrow pins must be an object"),
                    ({"creation": {}}, "borrow creation: must pin a valid byte span"),
                    ({"later_use": {**span, "start": 1}}, "borrow later_use:.*UTF-8 character boundaries"),
                    ({"creation": {**span, "column": 2}}, "borrow creation:.*expected 1:1"),
                    ({"later_use": {**span, "end": 4}}, "borrow later_use:.*exceeds the seeded source length"),
                ):
                    with self.subTest(borrow=borrow), self.assertRaisesRegex(ValueError, message):
                        pilot.verify_case("fixture-compiler", {**case, "borrow": borrow}, root / "preflight")
                compiler.assert_not_called()
                self.assertFalse((root / "preflight").exists())


class ExportTests(unittest.TestCase):
    def test_failed_export_removes_only_the_new_file(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "inputs.jsonl"
            with self.assertRaisesRegex(OSError, "fixture write failure"):
                with pilot.new_output_file(path, "x", encoding="utf-8") as output:
                    output.write('{"id":"partial"}\n')
                    raise OSError("fixture write failure")
            self.assertFalse(path.exists())
            path.write_bytes(b"existing export")
            with self.assertRaises(FileExistsError):
                with pilot.new_output_file(path, "x", encoding="utf-8"):
                    self.fail("export unexpectedly opened an existing file")
            self.assertEqual(path.read_bytes(), b"existing export")


class PrepareTrialTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        root = Path(tmp.name)
        self.compiler = root / "stage0"
        self.compiler.write_bytes(b"fixture compiler")
        self.output = root / "trial"
        self.manifest = root / "manifest.json"
        self.fixture = root / "fixture.and"
        self.fixture.write_bytes(b"fixture source")
        self.manifest.write_text(json.dumps([
            {"id": "fixture", "source": self.fixture.name, "error": {"code": "E0601"}},
        ]), encoding="utf-8")
        spec = root / "docs/spec/core/language.md"
        spec.parent.mkdir(parents=True)
        spec.write_text("fixture specification", encoding="utf-8")
        self.settings = {
            "provider": "test-only", "model": "fixture", "revision": "synthetic",
            "sampling": {"temperature": 0},
        }
        self.sample = {
            "id": "fixture", "filename": "main.and", "source": "fixture source",
            "requirement": "fixture requirement",
            "diagnostics": {
                "json": json.dumps({
                    "version": 1, "severity": "error", "code": "E0601", "path": "main.and",
                    "span": {"line": 2, "column": 3}, "message": "fixture error",
                }) + "\n",
                "short": "main.and:2:3: error[E0601]: fixture error\n",
            },
        }
        paths = patch.multiple(preparer, ROOT=root, MANIFEST=self.manifest)
        paths.start()
        self.addCleanup(paths.stop)

    def test_read_settings_requires_utf8(self):
        path = self.output.with_name("settings.json")
        text = json.dumps(self.settings)
        path.write_bytes(text.encode("utf-8"))
        self.assertEqual(preparer.read_settings(path), self.settings)
        path.write_bytes(text.encode("utf-16"))
        with self.assertRaisesRegex(ValueError, "settings must be UTF-8 JSON"):
            preparer.read_settings(path)

    def test_read_settings_rejects_duplicate_nested_keys(self):
        settings = self.output.with_name("settings.json")
        settings.write_text(
            '{"provider":"test","model":"fixture","revision":"synthetic",'
            '"sampling":{"temperature":0,"temperature":1}}', encoding="utf-8",
        )
        with self.assertRaisesRegex(ValueError, "duplicate JSON key: 'temperature'"):
            preparer.read_settings(settings)

    def test_prepare_rejects_nonfinite_sampling_before_preflight(self):
        for value in (float("nan"), float("inf"), -float("inf")):
            with self.subTest(value=value), patch.object(preparer, "git_revision") as revision:
                self.settings["sampling"]["temperature"] = value
                with self.assertRaisesRegex(ValueError, "only finite numbers"):
                    preparer.prepare(self.compiler, self.settings, self.output)
                revision.assert_not_called()
                self.assertFalse(self.output.exists())

    def test_prepare_rejects_lone_surrogates_in_settings_before_preflight(self):
        self.settings["sampling"]["stop"] = ["café", "🔍"]
        self.assertEqual(pilot.validate_settings(self.settings), self.settings)
        for invalid in (
            {**self.settings, "revision": "\ud800"},
            {**self.settings, "sampling": {"stop": ["\ud800"]}},
            {**self.settings, "sampling": {"options": {"\ud800": 1}}},
        ):
            with self.subTest(settings=invalid), patch.object(preparer, "git_revision") as revision:
                with self.assertRaisesRegex(ValueError, "settings must contain only valid UTF-8 text"):
                    preparer.prepare(self.compiler, invalid, self.output)
                revision.assert_not_called()
                self.assertFalse(self.output.exists())

    def test_prepare_rejects_sampling_that_changes_during_serialization(self):
        for sampling in ({"options": [{1: "value"}]}, {"stop": ("end",)}):
            with self.subTest(sampling=sampling), patch.object(preparer, "git_revision") as revision:
                self.settings["sampling"] = sampling
                with self.assertRaisesRegex(ValueError, "round-trip through JSON"):
                    preparer.prepare(self.compiler, self.settings, self.output)
                revision.assert_not_called()
                self.assertFalse(self.output.exists())

    def test_prepare_freezes_matched_prompts_and_settings(self):
        with patch.object(preparer, "git_revision", return_value="fixture-revision"), \
                patch.object(preparer, "verify_case", return_value=self.sample) as verify:
            self.assertEqual(preparer.prepare(self.compiler, self.settings, self.output), 1)
            verify.assert_called_once()
            self.assertEqual(verify.call_args.kwargs["expected_fixture"], (self.fixture.resolve(), digest(self.fixture)))
            self.assertEqual(verify.call_args.kwargs["expected_compiler_digest"], digest(self.compiler))
        trial = json.loads((self.output / "trial.json").read_bytes())
        self.assertEqual(trial["corpus_revision"], "fixture-revision")
        self.assertEqual(trial["case_ids"], ["fixture"])
        self.assertEqual(trial["seed_error_codes"], {"fixture": "E0601"})
        self.assertEqual(trial["settings"], self.settings)
        self.assertEqual(trial["max_rounds"], 3)
        self.assertEqual(trial["manifest_sha256"], digest(self.manifest))
        self.assertEqual(trial["language_reference_sha256"], digest(preparer.ROOT / "docs/spec/core/language.md"))
        self.assertEqual(trial["source_fixture_sha256_by_case"], {"fixture": digest(self.fixture)})
        self.assertEqual(trial["compiler_sha256"], digest(self.compiler))
        self.assertEqual(trial["scoring_files_sha256"], {
            name: digest(TOOLS / name) for name in (
                "check_repair_pilot.py", "score_repair_pilot.py", "summarize_repair_pilot.py",
            )
        })
        prefixes = []
        for arm, diagnostics in self.sample["diagnostics"].items():
            path = self.output / f"{arm}-prompts.jsonl"
            self.assertEqual(trial["prompt_files_sha256"][path.name], digest(path))
            row = json.loads(path.read_bytes())
            self.assertEqual(set(row), {"id", "prompt"})
            self.assertEqual(row["id"], "fixture")
            prefix, separator, feedback = row["prompt"].rpartition("\nCompiler diagnostics:\n")
            self.assertTrue(separator)
            self.assertEqual(feedback, diagnostics)
            for key in ("source", "requirement"):
                self.assertIn(self.sample[key], prefix)
            self.assertIn("fixture specification", prefix)
            prefixes.append(prefix)
        self.assertEqual(prefixes[0], prefixes[1])

    def test_prepare_refuses_existing_output_before_preflight(self):
        self.output.mkdir()
        existing = self.output / "trial.json"
        existing.write_bytes(b"previous trial")
        with patch.object(preparer, "verify_case") as verify:
            with self.assertRaisesRegex(FileExistsError, "trial output already exists"):
                preparer.prepare(self.compiler, self.settings, self.output)
            verify.assert_not_called()
        self.assertEqual(existing.read_bytes(), b"previous trial")

    def test_prepare_cleans_partial_output_after_write_failure(self):
        open_path = Path.open

        def fail_manifest_write(path, mode, *args, **kwargs):
            if path == self.output / "trial.json" and mode == "xb":
                self.assertTrue((self.output / "json-prompts.jsonl").is_file())
                self.assertTrue((self.output / "short-prompts.jsonl").is_file())
                raise OSError("fixture write failure")
            return open_path(path, mode, *args, **kwargs)

        with patch.object(preparer, "git_revision", return_value="fixture-revision"), \
                patch.object(preparer, "verify_case", return_value=self.sample), \
                patch.object(Path, "open", fail_manifest_write):
            with self.assertRaisesRegex(OSError, "fixture write failure"):
                preparer.prepare(self.compiler, self.settings, self.output)
        self.assertFalse(self.output.exists())

    def test_prepare_refuses_checkout_drift_without_publishing(self):
        with patch.object(preparer, "git_revision", side_effect=["before", "after"]), \
                patch.object(preparer, "verify_case", return_value=self.sample):
            with self.assertRaisesRegex(ValueError, "changed during preflight"):
                preparer.prepare(self.compiler, self.settings, self.output)
        self.assertFalse(self.output.exists())

    def test_prepare_refuses_compiler_drift_without_publishing(self):
        def replace_compiler(*_, **__):
            self.compiler.write_bytes(b"changed compiler")
            return self.sample

        with patch.object(preparer, "git_revision", return_value="fixture-revision"), \
                patch.object(preparer, "verify_case", side_effect=replace_compiler):
            with self.assertRaisesRegex(ValueError, "changed during preflight"):
                preparer.prepare(self.compiler, self.settings, self.output)
        self.assertFalse(self.output.exists())

    def test_prepare_refuses_manifest_or_reference_drift_without_publishing(self):
        for path, label in (
            (self.manifest, "corpus manifest"),
            (preparer.ROOT / "docs/spec/core/language.md", "language reference"),
        ):
            original = path.read_bytes()
            self.addCleanup(path.write_bytes, original)

            def change_input(*_, **__):
                path.write_bytes(original + b"\n")
                return self.sample

            with self.subTest(label=label), patch.object(preparer, "git_revision", return_value="fixture-revision"), \
                    patch.object(preparer, "verify_case", side_effect=change_input):
                with self.assertRaisesRegex(ValueError, f"{label} changed during preflight"):
                    preparer.prepare(self.compiler, self.settings, self.output)
            self.assertFalse(self.output.exists())
            path.write_bytes(original)

    def test_prepare_rechecks_a_fixture_after_later_cases(self):
        cases = json.loads(self.manifest.read_bytes())
        other = self.fixture.with_name("other.and")
        other.write_bytes(b"second fixture")
        cases.append({**cases[0], "id": "other", "source": other.name})
        self.manifest.write_text(json.dumps(cases), encoding="utf-8")

        def verify(_compiler, case, _directory, **_snapshots):
            if case["id"] == "other":
                self.fixture.write_bytes(b"changed after the first check")
            return {**self.sample, "id": case["id"]}

        with (patch.object(preparer, "git_revision", return_value="fixture-revision"),
              patch.object(preparer, "verify_case", side_effect=verify) as checked):
            with self.assertRaisesRegex(ValueError, "fixture.and: source fixture changed during trial preparation"):
                preparer.prepare(self.compiler, self.settings, self.output)
            self.assertEqual(checked.call_count, 2)
        self.assertFalse(self.output.exists())

    def test_prepare_refuses_scoring_tool_drift_without_publishing(self):
        hashes = [{"fixture": "before"}, {"fixture": "after"}]
        with patch.object(preparer, "git_revision", return_value="fixture-revision"), \
                patch.object(preparer, "verify_case", return_value=self.sample), \
                patch.object(preparer, "scoring_files_sha256", side_effect=hashes):
            with self.assertRaisesRegex(ValueError, "scoring tools changed during preflight"):
                preparer.prepare(self.compiler, self.settings, self.output)
        self.assertFalse(self.output.exists())


class FrozenTrialTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.trial = self.root / "trial.json"
        self.compiler = self.root / "fixture-compiler"
        self.compiler.write_bytes(b"not an executable")
        self.case_ids = ["unknown-print-function", "wrong-call-argument-type"]
        self.prompts = {arm: self.root / f"{arm}-prompts.jsonl" for arm in ("json", "short")}
        self.seed_diagnostics = {
            "json": json.dumps({
                "version": 1, "severity": "error", "code": "E0601", "path": "main.and",
                "span": {"line": 2, "column": 3}, "message": "fixture error\nwith details",
            }) + "\n",
            "short": "main.and:2:3: error[E0601]: fixture error\nwith details\n",
        }
        self.write_prompt_exports(dict.fromkeys(self.case_ids, "E0601"))
        self.record = {
            "version": 1,
            "max_rounds": 3,
            "case_ids": self.case_ids,
            "manifest_sha256": digest(MANIFEST),
            "compiler_sha256": digest(self.compiler),
            "prompt_files_sha256": {path.name: digest(path) for path in self.prompts.values()},
        }
        self.write_trial()
        self.outcomes = {arm: self.root / f"{arm}-outcomes.jsonl" for arm in self.prompts}
        for arm, rounds in [("json", (1, None)), ("short", (2, 3))]:
            self.write_outcomes(arm, rounds)

    def write_prompt_exports(self, codes):
        for arm, path in self.prompts.items():
            write_jsonl(path, (
                {"id": case, "prompt": f"Repair {case}{pilot.DIAGNOSTICS_SEPARATOR}"
                 + self.seed_diagnostics[arm].replace("E0601", codes[case])}
                for case in self.case_ids
            ))

    def write_seed_codes(self, codes):
        self.write_prompt_exports(codes)
        self.record["seed_error_codes"] = codes
        self.record["prompt_files_sha256"] = {path.name: digest(path) for path in self.prompts.values()}
        self.write_trial()

    def write_outcomes(self, arm, rounds):
        header = {"trial_sha256": digest(self.trial), "arm": arm}
        rows = [{"id": case, "first_pass_round": first} for case, first in zip(self.case_ids, rounds)]
        write_jsonl(self.outcomes[arm], [header, *rows])

    def write_trial(self):
        self.trial.write_text(json.dumps(self.record), encoding="utf-8")

    def summarize(self):
        return subprocess.run(
            [sys.executable, TOOLS / "summarize_repair_pilot.py", "--trial", self.trial,
             "--json-outcomes", self.outcomes["json"], "--short-outcomes", self.outcomes["short"]],
            capture_output=True,
        )

    def assert_tooling_error(self, result, message):
        self.assertEqual(result.returncode, 2, result.stderr)
        self.assertEqual(result.stdout, b"")
        self.assertIn(message, result.stderr)

    def show_prompt(self, arm, case):
        return subprocess.run(
            [sys.executable, TOOLS / "show_repair_prompt.py", "--trial", self.trial, "--arm", arm, case],
            capture_output=True,
        )

    def test_show_prompt_emits_only_the_selected_prompt_bytes(self):
        for arm, path in self.prompts.items():
            for row in map(json.loads, path.read_bytes().splitlines()):
                with self.subTest(arm=arm, case=row["id"]):
                    result = self.show_prompt(arm, row["id"])
                    self.assertEqual((result.returncode, result.stdout, result.stderr),
                                     (0, row["prompt"].encode("utf-8"), b""))

    def test_show_prompt_rejects_unknown_case_and_drift_in_other_arm(self):
        self.assert_tooling_error(self.show_prompt("json", "unknown-case"), b"case is not in the frozen trial")
        self.prompts["short"].write_bytes(b"changed\n")
        self.assert_tooling_error(self.show_prompt("json", self.case_ids[0]),
                                  b"does not match the frozen prompt hash")

    def test_show_prompt_rejects_ambiguous_rows_even_with_matching_hash(self):
        path = self.prompts["short"]
        original = path.read_bytes()
        for prefix, message in (
            (b'{"prompt":"alternate instructions", ', b"duplicate JSON key: 'prompt'"),
            (b'{"extra":"unrecognized metadata", ', b"expected only id and prompt fields"),
        ):
            with self.subTest(prefix=prefix):
                path.write_bytes(prefix + original[1:])
                self.record["prompt_files_sha256"][path.name] = digest(path)
                self.write_trial()
                self.assert_tooling_error(self.show_prompt("json", self.case_ids[0]), message)

    def test_show_prompt_requires_utf8_jsonl_with_lf_or_crlf_records(self):
        for path in self.prompts.values():
            rows = list(map(json.loads, path.read_bytes().splitlines()))
            rows[0]["prompt"] = "Café\u2028" + rows[0]["prompt"]
            write_jsonl(path, rows)
            self.record["prompt_files_sha256"][path.name] = digest(path)
        path = self.prompts["short"]
        records = list(map(json.loads, path.read_bytes().splitlines()))
        text = "\n".join(json.dumps(row, ensure_ascii=False) for row in records) + "\n"
        for data, error in (
            (text.replace("\n", "\r\n").encode(), None),
            (text.replace("\n", "\r").encode(), b"Extra data"),
            (text.encode("utf-16"), b"prompt export must be UTF-8 JSON Lines"),
        ):
            path.write_bytes(data)
            self.record["prompt_files_sha256"][path.name] = digest(path)
            self.write_trial()
            result = self.show_prompt("short", self.case_ids[0])
            if error is None:
                self.assertEqual((result.returncode, result.stdout), (0, records[0]["prompt"].encode()))
            else:
                self.assert_tooling_error(result, error)

    def test_show_prompt_rejects_non_utf8_text_in_an_unselected_case(self):
        for path in self.prompts.values():
            rows = list(map(json.loads, path.read_bytes().splitlines()))
            rows[1]["prompt"] = "\ud800" + rows[1]["prompt"]
            write_jsonl(path, rows)
            self.record["prompt_files_sha256"][path.name] = digest(path)
        self.write_trial()
        self.assert_tooling_error(self.show_prompt("json", self.case_ids[0]),
                                  f"{self.case_ids[1]}: prompt must be valid UTF-8 text".encode())

    def test_summary_uses_frozen_cases_and_hash(self):
        result = self.summarize()
        self.assertEqual(result.returncode, 0, result.stderr)
        summary = json.loads(result.stdout)
        self.assertEqual(summary["cases"], 2)
        self.assertEqual(summary["scored_attempts"], {"json": 4, "short": 5})
        self.assertEqual([row["scored_attempts"] for row in summary["rounds"]], [
            {"json": 2, "short": 2}, {"json": 1, "short": 2}, {"json": 1, "short": 1},
        ])
        self.assertEqual([row["new_passes"] for row in summary["rounds"]], [
            {"json": 1, "short": 0}, {"json": 0, "short": 1}, {"json": 0, "short": 1},
        ])
        self.assertNotIn("seed_error_counts", summary)
        self.assertNotIn("final_comparison_by_seed_error", summary)
        self.assertTrue(all("passed_by_seed_error" not in row for row in summary["rounds"]))
        self.assertTrue(all("paired_by_seed_error" not in row for row in summary["rounds"]))
        self.assertTrue(all("scored_attempts_by_seed_error" not in row for row in summary["rounds"]))
        self.assertTrue(all("new_passes_by_seed_error" not in row for row in summary["rounds"]))
        self.assertEqual(summary["trial_sha256"], digest(self.trial))
        self.assertNotIn("manifest_sha256", summary)
        self.assertEqual(
            [(row["json_passed"], row["short_passed"]) for row in summary["rounds"]],
            [(1, 0), (1, 1), (1, 2)],
        )
        self.assertEqual(
            [(row["both_passed"], row["neither_passed"]) for row in summary["rounds"]],
            [(0, 1), (1, 1), (1, 0)],
        )
        self.assertEqual(summary["rounds"][2]["short_only"], [self.case_ids[1]])
        self.assertEqual(summary["final_comparison"], {
            "round": 3, "paired_cases": 2,
            "json_minus_short_passes": -1, "json_minus_short_percentage_points": -50.0,
        })

    def test_legacy_summary_records_manifest_hash(self):
        manifest = MANIFEST.read_bytes()
        rows = [{"id": case["id"], "first_pass_round": 1} for case in pilot.load_cases(manifest)]
        for path in self.outcomes.values():
            write_jsonl(path, rows)
        result = subprocess.run(
            [sys.executable, TOOLS / "summarize_repair_pilot.py",
             "--json-outcomes", self.outcomes["json"], "--short-outcomes", self.outcomes["short"]],
            capture_output=True,
        )
        self.assertEqual(result.returncode, 0, result.stderr)
        summary = json.loads(result.stdout)
        self.assertEqual(summary["manifest_sha256"], hashlib.sha256(manifest).hexdigest())
        self.assertEqual(summary["cases"], len(rows))
        self.assertNotIn("trial_sha256", summary)

    def test_summary_compares_first_passing_round_only_for_joint_successes(self):
        for json_rounds, short_rounds, expected in (
            ((1, None), (2, 3), {"json_earlier": [self.case_ids[0]], "short_earlier": [], "same_round": []}),
            ((1, None), (1, 2), {"json_earlier": [], "short_earlier": [], "same_round": [self.case_ids[0]]}),
            ((2, None), (1, None), {"json_earlier": [], "short_earlier": [self.case_ids[0]], "same_round": []}),
        ):
            with self.subTest(json_rounds=json_rounds, short_rounds=short_rounds):
                self.write_outcomes("json", json_rounds)
                self.write_outcomes("short", short_rounds)
                result = self.summarize()
                self.assertEqual(result.returncode, 0, result.stderr)
                self.assertEqual(json.loads(result.stdout)["first_pass_comparison"], expected)

    def test_summary_counts_frozen_seed_errors(self):
        self.record["seed_error_codes"] = dict.fromkeys(self.case_ids, "E0601")
        self.write_trial()
        self.write_outcomes("json", (1, None))
        self.write_outcomes("short", (2, 3))
        result = self.summarize()
        self.assertEqual(result.returncode, 0, result.stderr)
        summary = json.loads(result.stdout)
        self.assertEqual(summary["seed_error_counts"], {"E0601": 2})
        self.assertEqual(
            [row["passed_by_seed_error"]["E0601"] for row in summary["rounds"]],
            [{"json_passed": 1, "short_passed": count} for count in (0, 1, 2)],
        )

    def test_summary_counts_scored_attempts_by_seed_error_and_round(self):
        self.write_seed_codes(dict(zip(self.case_ids, ("E0601", "E0305"))))
        self.write_outcomes("json", (1, None))
        self.write_outcomes("short", (2, 3))
        result = self.summarize()
        self.assertEqual(result.returncode, 0, result.stderr)
        rounds = json.loads(result.stdout)["rounds"]
        self.assertEqual([row["new_passes_by_seed_error"] for row in rounds], [
            {"E0601": {"json": 1, "short": 0}, "E0305": {"json": 0, "short": 0}},
            {"E0601": {"json": 0, "short": 1}, "E0305": {"json": 0, "short": 0}},
            {"E0601": {"json": 0, "short": 0}, "E0305": {"json": 0, "short": 1}},
        ])
        counts = [row["scored_attempts_by_seed_error"] for row in rounds]
        self.assertEqual(counts, [
            {"E0601": {"json": 1, "short": 1}, "E0305": {"json": 1, "short": 1}},
            {"E0601": {"json": 0, "short": 1}, "E0305": {"json": 1, "short": 1}},
            {"E0601": {"json": 0, "short": 0}, "E0305": {"json": 1, "short": 1}},
        ])

    def test_summary_counts_paired_outcomes_by_seed_error_and_round(self):
        self.write_seed_codes(dict.fromkeys(self.case_ids, "E0601"))
        self.write_outcomes("json", (1, None))
        self.write_outcomes("short", (2, 3))
        result = self.summarize()
        self.assertEqual(result.returncode, 0, result.stderr)
        rounds = json.loads(result.stdout)["rounds"]
        self.assertEqual([row["paired_by_seed_error"]["E0601"] for row in rounds], [
            {"both_passed": 0, "neither_passed": 1, "json_only": 1, "short_only": 0},
            {"both_passed": 1, "neither_passed": 1, "json_only": 0, "short_only": 0},
            {"both_passed": 1, "neither_passed": 0, "json_only": 0, "short_only": 1},
        ])

    def test_summary_reports_final_pass_difference_within_each_seed_group(self):
        self.write_seed_codes(dict(zip(self.case_ids, ("E0601", "E0305"))))
        self.write_outcomes("json", (1, None))
        self.write_outcomes("short", (None, 3))
        result = self.summarize()
        self.assertEqual(result.returncode, 0, result.stderr)
        summary = json.loads(result.stdout)
        self.assertEqual(summary["final_comparison"]["json_minus_short_passes"], 0)
        self.assertEqual(summary["final_comparison_by_seed_error"], {
            "E0601": {"round": 3, "paired_cases": 1, "json_minus_short_passes": 1,
                      "json_minus_short_percentage_points": 100.0},
            "E0305": {"round": 3, "paired_cases": 1, "json_minus_short_passes": -1,
                      "json_minus_short_percentage_points": -100.0},
        })

    def test_summary_reports_seed_groups_without_successes(self):
        self.write_seed_codes(dict(zip(self.case_ids, ("E0601", "E0305"))))
        self.write_outcomes("json", (1, None))
        self.write_outcomes("short", (2, None))
        result = self.summarize()
        self.assertEqual(result.returncode, 0, result.stderr)
        summary = json.loads(result.stdout)
        self.assertEqual(summary["seed_error_counts"], {"E0305": 1, "E0601": 1})
        for row in summary["rounds"]:
            self.assertEqual(row["passed_by_seed_error"], {
                "E0305": {"json_passed": 0, "short_passed": 0},
                "E0601": {"json_passed": 1, "short_passed": int(row["round"] >= 2)},
            })

    def test_summary_rejects_missing_frozen_seed_error(self):
        self.record["seed_error_codes"] = {self.case_ids[0]: "E0601"}
        self.write_trial()
        self.assert_tooling_error(self.summarize(), b"expected one seed error code per frozen case")

    def test_show_prompt_rejects_malformed_seed_codes_before_opening_exports(self):
        self.prompts["json"].unlink()
        case = self.case_ids[0]
        for code in (None, "W0601", "E601", "E0601\n", "E０６０１"):
            with self.subTest(code=code):
                self.record["seed_error_codes"] = {**dict.fromkeys(self.case_ids, "E0601"), case: code}
                self.write_trial()
                self.assert_tooling_error(self.show_prompt("json", case),
                                          f"{case}: seed error code must be E followed by four digits".encode())

    def test_summary_rejects_seed_code_metadata_that_disagrees_with_prompts(self):
        self.record["seed_error_codes"] = dict(zip(self.case_ids, ("E0305", "E0601")))
        self.write_trial()
        self.write_outcomes("json", (1, None))
        self.write_outcomes("short", (2, 3))
        result = self.summarize()
        self.assert_tooling_error(result, b"frozen seed error code 'E0305' does not match 'E0601' in prompts")
        self.assertIn(self.case_ids[0].encode(), result.stderr)

    def write_excluded_outcome(self, arm, reason):
        write_jsonl(self.outcomes[arm], [
            {"trial_sha256": digest(self.trial), "arm": arm},
            {"id": self.case_ids[0], "first_pass_round": 1},
            {"id": self.case_ids[1], "excluded_reason": reason},
        ])

    def test_summary_reports_paired_exclusions_outside_denominators(self):
        self.write_seed_codes(dict(zip(self.case_ids, ("E0305", "E0401"))))
        for arm in self.outcomes:
            self.write_excluded_outcome(arm, "backend unavailable")
        result = self.summarize()
        self.assertEqual(result.returncode, 0, result.stderr)
        summary = json.loads(result.stdout)
        self.assertEqual(summary["cases"], 1)
        self.assertEqual(summary["scored_attempts"], {"json": 1, "short": 1})
        self.assertEqual([row["scored_attempts"] for row in summary["rounds"]], [
            {"json": 1, "short": 1}, {"json": 0, "short": 0}, {"json": 0, "short": 0},
        ])
        self.assertEqual([row["new_passes"] for row in summary["rounds"]], [
            {"json": 1, "short": 1}, {"json": 0, "short": 0}, {"json": 0, "short": 0},
        ])
        self.assertEqual(summary["excluded_cases"], {self.case_ids[1]: "backend unavailable"})
        self.assertEqual(summary["first_pass_rounds_by_case"], {self.case_ids[0]: {"json": 1, "short": 1}})
        self.assertEqual(summary["seed_error_counts"], {"E0305": 1})
        self.assertEqual(summary["excluded_seed_error_counts"], {"E0401": 1})
        self.assertEqual(summary["final_comparison_by_seed_error"], {"E0305": summary["final_comparison"]})
        for row in summary["rounds"]:
            self.assertEqual(row["scored_attempts_by_seed_error"], {"E0305": row["scored_attempts"]})
            self.assertEqual(row["new_passes_by_seed_error"], {"E0305": row["new_passes"]})
            self.assertEqual((row["both_passed"], row["neither_passed"]), (1, 0))
            self.assertEqual(row["paired_by_seed_error"], {
                "E0305": {"both_passed": 1, "neither_passed": 0, "json_only": 0, "short_only": 0},
            })
            self.assertEqual(row["passed_by_seed_error"], {"E0305": {"json_passed": 1, "short_passed": 1}})

    def test_summary_omits_excluded_seed_counts_without_archived_codes(self):
        for arm in self.outcomes:
            self.write_excluded_outcome(arm, "backend unavailable")
        result = self.summarize()
        self.assertEqual(result.returncode, 0, result.stderr)
        summary = json.loads(result.stdout)
        self.assertEqual(summary["excluded_cases"], {self.case_ids[1]: "backend unavailable"})
        self.assertNotIn("excluded_seed_error_counts", summary)

    def test_summary_preserves_both_arms_first_pass_rounds_by_case(self):
        self.write_outcomes("json", (None, 3))
        self.write_outcomes("short", (None, 1))
        result = self.summarize()
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(json.loads(result.stdout)["first_pass_rounds_by_case"], {
            self.case_ids[0]: {"json": None, "short": None},
            self.case_ids[1]: {"json": 3, "short": 1},
        })

    def test_summary_reports_no_percentage_difference_when_all_pairs_are_excluded(self):
        for arm, path in self.outcomes.items():
            write_jsonl(path, [
                {"trial_sha256": digest(self.trial), "arm": arm},
                *({"id": case, "excluded_reason": "backend unavailable"} for case in self.case_ids),
            ])
        result = self.summarize()
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(json.loads(result.stdout)["final_comparison"], {
            "round": 3, "paired_cases": 0,
            "json_minus_short_passes": 0, "json_minus_short_percentage_points": None,
        })

    def test_summary_preserves_unicode_line_separator_in_exclusion_reason(self):
        reason = "backend unavailable\u2028retry not possible"
        for arm, path in self.outcomes.items():
            self.write_excluded_outcome(arm, reason)
            data = path.read_text(encoding="utf-8").replace(r"\u2028", "\u2028")
            path.write_bytes(data.replace("\n", "\r\n").encode("utf-8"))
        result = self.summarize()
        self.assertEqual(result.returncode, 0, result.stderr)
        summary = json.loads(result.stdout)
        self.assertEqual(summary["excluded_cases"], {self.case_ids[1]: reason})
        self.assertEqual(summary["outcome_files_sha256"], {arm: digest(path) for arm, path in self.outcomes.items()})

    def test_summary_rejects_mismatched_paired_exclusions(self):
        self.write_excluded_outcome("json", "backend unavailable")
        self.assert_tooling_error(self.summarize(), b"identical exclusions and reasons")
        self.write_excluded_outcome("short", "different reason")
        self.assert_tooling_error(self.summarize(), b"identical exclusions and reasons")

    def test_summary_rejects_lone_surrogate_in_paired_exclusion_reason(self):
        for arm in self.outcomes:
            self.write_excluded_outcome(arm, "backend unavailable\ud800")
        self.assert_tooling_error(self.summarize(), b":3: excluded_reason must be valid UTF-8 text")

    def test_summary_rejects_blank_exclusion_reason(self):
        self.write_excluded_outcome("json", " ")
        self.assert_tooling_error(self.summarize(), b"excluded_reason must be a nonempty string")

    def write_attempts(self, arm, first, second):
        write_jsonl(self.outcomes[arm], [
            {"trial_sha256": digest(self.trial), "arm": arm},
            {"id": self.case_ids[0], "attempts": first},
            {"id": self.case_ids[1], "attempts": second},
        ])

    def test_summary_derives_pass_rounds_from_attempts(self):
        self.write_attempts("json", ["failed", "passed"], ["failed"] * 3)
        self.write_attempts("short", ["passed"], ["failed", "failed", "passed"])
        result = self.summarize()
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(
            [(row["json_passed"], row["short_passed"]) for row in json.loads(result.stdout)["rounds"]],
            [(0, 1), (1, 1), (1, 2)],
        )

    def test_summary_rejects_invalid_or_incomplete_attempts(self):
        for attempts, message in [
            (["failed"], b"must exhaust the round budget"),
            (["passed", "failed"], b"must stop at the first pass"),
            (["tooling-error"], b"as failed or passed"),
            (["failed"] * 4, b"as failed or passed"),
            ([], b"as failed or passed"),
        ]:
            with self.subTest(attempts=attempts):
                self.write_attempts("json", attempts, ["passed"])
                self.assert_tooling_error(self.summarize(), message)

    def test_summary_rejects_changed_prompt(self):
        self.prompts["short"].write_bytes(b"changed\n")
        self.assert_tooling_error(self.summarize(), b"does not match the frozen prompt hash")

    def test_summary_rejects_changed_case_list_even_with_matching_hashes(self):
        self.record["case_ids"] = list(reversed(self.case_ids))
        self.write_trial()
        self.assert_tooling_error(self.summarize(), b"case IDs do not match the frozen trial")

    def test_summary_rejects_invalid_prompt_pairs_even_with_matching_hashes(self):
        path = self.prompts["short"]
        baseline = [json.loads(line) for line in path.read_bytes().splitlines()]
        for prompt, message in [
            (None, b"expected a prompt string"),
            ("No diagnostic section", b"expected context and compiler diagnostics"),
            (f"Repair changed task{pilot.DIAGNOSTICS_SEPARATOR}short\n",
             b"prompt arms must share context and differ in compiler diagnostics"),
            (f"Repair {self.case_ids[0]}{pilot.DIAGNOSTICS_SEPARATOR}{self.seed_diagnostics['json']}",
             b"prompt arms must share context and differ in compiler diagnostics"),
        ]:
            with self.subTest(prompt=prompt):
                write_jsonl(path, [{**baseline[0], "prompt": prompt}, *baseline[1:]])
                self.record["prompt_files_sha256"][path.name] = digest(path)
                self.write_trial()
                self.write_outcomes("json", (1, None))
                self.write_outcomes("short", (2, 3))
                result = self.summarize()
                self.assert_tooling_error(result, message)
                self.assertIn(self.case_ids[0].encode(), result.stderr)

    def test_show_prompt_preserves_section_marker_in_short_diagnostic_message(self):
        marker = pilot.DIAGNOSTICS_SEPARATOR
        row = json.loads(self.seed_diagnostics["json"])
        row["message"] += marker + "still part of the diagnostic"
        diagnostics = {"json": json.dumps(row) + "\n", "short": pilot.render_short_diagnostics([row])}
        expected = f"Repair {self.case_ids[0]}{marker}{diagnostics['short']}".encode("utf-8")
        self.seed_diagnostics = diagnostics
        self.write_seed_codes(dict.fromkeys(self.case_ids, "E0601"))
        result = self.show_prompt("short", self.case_ids[0])
        self.assertEqual((result.returncode, result.stdout, result.stderr), (0, expected, b""))

    def test_summary_rejects_swapped_or_mismatched_seed_diagnostics(self):
        json_feedback, short_feedback = (self.seed_diagnostics[arm] for arm in ("json", "short"))
        warning = json.dumps({
            "version": 1, "severity": "warning", "code": "W0801", "path": "main.and",
            "span": {"line": 3, "column": 1}, "message": "unreachable match arm",
        }) + "\n"
        for diagnostics, message in [
            ((short_feedback, json_feedback), b"expected JSON Lines compiler diagnostics in the JSON arm"),
            ((json_feedback + "\n", short_feedback), b"expected JSON Lines compiler diagnostics in the JSON arm"),
            ((json_feedback, short_feedback.replace("E0601", "E0401")), b"short arm does not match the rendered JSON seed diagnostics"),
            ((json_feedback, short_feedback.replace(":2:3:", ":2:4:")), b"short arm does not match the rendered JSON seed diagnostics"),
            ((json_feedback, short_feedback.replace("with details", "different advice")),
             b"short arm does not match the rendered JSON seed diagnostics"),
            ((json_feedback, short_feedback + "Try a different approach.\n"),
             b"short arm does not match the rendered JSON seed diagnostics"),
            ((json_feedback + warning, short_feedback),
             b"short arm does not match the rendered JSON seed diagnostics"),
        ]:
            with self.subTest(diagnostics=diagnostics):
                for path, feedback in zip(self.prompts.values(), diagnostics, strict=True):
                    write_jsonl(path, (
                        {"id": case, "prompt": f"Repair {case}{pilot.DIAGNOSTICS_SEPARATOR}{feedback}"}
                        for case in self.case_ids
                    ))
                    self.record["prompt_files_sha256"][path.name] = digest(path)
                self.write_trial()
                self.write_outcomes("json", (1, None))
                self.write_outcomes("short", (2, 3))
                self.assert_tooling_error(self.summarize(), message)

    def test_seed_diagnostic_parity_accepts_matching_warnings(self):
        from summarize_repair_pilot import validate_diagnostic_pair

        warning = json.dumps({
            "version": 1, "severity": "warning", "code": "W0801", "path": "main.and",
            "span": {"line": 3, "column": 1}, "message": "unreachable match arm",
        }) + "\n"
        self.assertEqual(validate_diagnostic_pair(
            self.seed_diagnostics["json"] + warning,
            self.seed_diagnostics["short"] + "main.and:3:1: warning[W0801]: unreachable match arm\n",
            "fixture",
        ), "E0601")

    def test_summary_requires_outcome_for_every_frozen_case(self):
        self.write_outcomes("short", (2,))
        self.assert_tooling_error(self.summarize(), b"missing outcomes for wrong-call-argument-type")

    def test_summary_rejects_ambiguous_frozen_trial_metadata(self):
        original = self.trial.read_text(encoding="utf-8")
        for settings, message in (
            ('{"revision":"first","revision":"second"}', b"duplicate JSON key: 'revision'"),
            ('{"sampling":{"temperature":NaN}}', b"JSON numbers must be finite"),
            ('{"sampling":{"temperature":1e999}}', b"JSON numbers must be finite"),
        ):
            with self.subTest(settings=settings):
                self.trial.write_text(original[:-1] + ', "settings": ' + settings + '}', encoding="utf-8")
                self.assert_tooling_error(self.summarize(), message)

    def test_show_prompt_rejects_utf16_trial_metadata(self):
        self.trial.write_text(json.dumps(self.record), encoding="utf-16")
        self.assert_tooling_error(self.show_prompt("json", self.case_ids[0]), b"invalid frozen trial JSON")

    def test_show_prompt_requires_integer_trial_version_and_budget(self):
        original = self.record.copy()
        for field, value in (("version", True), ("version", 1.0), ("max_rounds", 3.0)):
            with self.subTest(field=field, value=value):
                self.record = {**original, field: value}
                self.write_trial()
                self.assert_tooling_error(self.show_prompt("json", self.case_ids[0]),
                                          b"unsupported trial version or round budget")

    def test_show_prompt_checks_full_corpus_revision_when_present(self):
        for revision in ("main", "abc1234", "A" * 40, None):
            with self.subTest(revision=revision):
                self.record["corpus_revision"] = revision
                self.write_trial()
                self.assert_tooling_error(self.show_prompt("json", self.case_ids[0]),
                                          b"corpus_revision must be a full lowercase Git object ID")
        for length in (40, 64):
            with self.subTest(length=length):
                self.record["corpus_revision"] = "a" * length
                self.write_trial()
                expected = json.loads(self.prompts["json"].read_bytes().splitlines()[0])["prompt"].encode("utf-8")
                result = self.show_prompt("json", self.case_ids[0])
                self.assertEqual((result.returncode, result.stdout, result.stderr), (0, expected, b""))

    def test_show_prompt_rejects_lone_surrogate_in_frozen_case_id(self):
        self.record["case_ids"] = ["\ud800", self.case_ids[1]]
        self.write_trial()
        self.prompts["json"].unlink()
        self.assert_tooling_error(self.show_prompt("short", self.case_ids[1]),
                                  b"trial case IDs must be valid UTF-8 text")

    def test_show_prompt_rejects_blank_case_ids(self):
        self.record["case_ids"] = [" \t"]
        self.write_trial()
        self.assert_tooling_error(self.show_prompt("json", self.case_ids[0]),
                                  b"trial must have nonempty, unique case IDs")

    def test_show_prompt_validates_fixture_digests_before_opening_exports(self):
        self.prompts["json"].unlink()
        valid = dict.fromkeys(self.case_ids, "0" * 64)
        for hashes in (
            {self.case_ids[0]: "0" * 64},
            {**valid, self.case_ids[0]: "bad"},
            {**valid, "extra": "0" * 64},
        ):
            with self.subTest(hashes=hashes):
                self.record["source_fixture_sha256_by_case"] = hashes
                self.write_trial()
                self.assert_tooling_error(
                    self.show_prompt("short", self.case_ids[0]),
                    b"source_fixture_sha256_by_case must contain one lowercase SHA-256 digest per case",
                )

    def test_show_prompt_validates_prompt_hashes_before_opening_exports(self):
        path = self.prompts["short"]
        path.unlink()
        for invalid in (None, "A" * 64, "0" * 63):
            with self.subTest(digest=invalid):
                self.record["prompt_files_sha256"][path.name] = invalid
                self.write_trial()
                self.assert_tooling_error(self.show_prompt("json", self.case_ids[0]),
                                          b"prompt_files_sha256 must contain lowercase SHA-256 digests")

    def test_show_prompt_rejects_invalid_provenance_hashes(self):
        original = self.record.copy()
        for field, value in (
            ("manifest_sha256", None),
            ("compiler_sha256", "A" * 64),
            ("language_reference_sha256", "0" * 63),
            ("scoring_files_sha256", {}),
            ("scoring_files_sha256", {"score_repair_pilot.py": "not a digest"}),
        ):
            with self.subTest(field=field, value=value):
                self.record = {**original, field: value}
                self.write_trial()
                self.assert_tooling_error(self.show_prompt("json", self.case_ids[0]),
                                          f"{field} must ".encode())

    def test_show_prompt_rejects_invalid_archived_settings(self):
        settings = {"provider": "test", "model": "fixture", "revision": "synthetic", "sampling": {"temperature": 0}}
        for invalid, message in (
            (None, b"settings must contain provider, model, revision, and sampling"),
            ({**settings, "revision": " "}, b"settings.revision must be a nonempty string"),
            ({**settings, "sampling": {}}, b"settings.sampling must record the actual decoding settings"),
        ):
            with self.subTest(settings=invalid):
                self.record["settings"] = invalid
                self.write_trial()
                self.assert_tooling_error(self.show_prompt("json", self.case_ids[0]), message)

    def test_summary_copies_recorded_provenance_from_the_frozen_trial(self):
        provenance = {
            "corpus_revision": "a" * 40,
            "compiler_sha256": digest(self.compiler),
            "settings": {
                "provider": "test", "model": "fixture", "revision": "synthetic",
                "sampling": {"temperature": 0},
            },
        }
        self.record.update(provenance)
        self.write_trial()
        self.write_outcomes("json", (1, None))
        self.write_outcomes("short", (2, 3))
        result = self.summarize()
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(json.loads(result.stdout)["recorded_trial_provenance"], provenance)

    def test_summary_rejects_outcomes_from_another_trial(self):
        self.record["settings"] = {
            "provider": "test", "model": "fixture", "revision": "new-model", "sampling": {"temperature": 0},
        }
        self.write_trial()
        self.assert_tooling_error(self.summarize(), b"expected frozen trial SHA-256 and arm 'json'")

    def test_summary_rejects_duplicate_fields_in_outcome_stream(self):
        path = self.outcomes["json"]
        original = path.read_text(encoding="utf-8").splitlines()
        for index, field in ((0, "arm"), (1, "first_pass_round")):
            with self.subTest(field=field):
                lines = original.copy()
                lines[index] = '{' + json.dumps(field) + ': null, ' + lines[index][1:]
                path.write_text("\n".join(lines) + "\n", encoding="utf-8")
                message = f"{path}:{index + 1}: duplicate JSON key: {field!r}"
                self.assert_tooling_error(self.summarize(), message.encode())

    def test_summary_rejects_swapped_arms(self):
        self.outcomes["json"], self.outcomes["short"] = self.outcomes["short"], self.outcomes["json"]
        self.assert_tooling_error(self.summarize(), b"expected frozen trial SHA-256 and arm 'json'")

    def test_frozen_summary_requires_outcome_header(self):
        write_jsonl(self.outcomes["json"], [{"id": self.case_ids[0], "first_pass_round": 1}])
        self.assert_tooling_error(self.summarize(), b"expected frozen trial SHA-256 and arm 'json'")

    def test_frozen_scorer_rejects_compiler_drift_during_behavior_build(self):
        sentinel = self.root / "launched"
        self.compiler.write_text(
            '#!/bin/sh\n'
            'if [ "$1" = check ]; then exit 0; fi\n'
            'printf "\\n" >> "$0"\n'
            f'''printf '#!/bin/sh\\ntouch "%s"\\n' '{sentinel}' > "$3"\n'''
            'chmod 700 "$3"\n',
            encoding="utf-8",
        )
        self.compiler.chmod(0o700)
        self.record["compiler_sha256"] = digest(self.compiler)
        self.write_trial()
        candidate = self.root / "candidate.and"
        candidate.write_text("fixture candidate", encoding="utf-8")
        result = subprocess.run([
            sys.executable, TOOLS / "score_repair_pilot.py", "--trial", self.trial,
            "--stage0", self.compiler, "--retry-feedback", "short", self.case_ids[0], candidate,
        ], capture_output=True)
        self.assert_tooling_error(result, b"compiler binary changed during behavior build")
        self.assertFalse(sentinel.exists())

    def test_scorer_rechecks_frozen_compiler_after_reading_candidate(self):
        import score_repair_pilot as scorer

        candidate = self.root / "candidate.and"
        candidate.write_bytes(b"fixture candidate")
        read_bytes = Path.read_bytes

        def read_and_replace(path):
            data = read_bytes(path)
            if path == candidate:
                self.compiler.write_bytes(b"changed compiler")
            return data

        argv = ["score_repair_pilot.py", "--trial", str(self.trial), "--stage0", str(self.compiler),
                "--check-only", "json", self.case_ids[0], str(candidate)]
        with (patch.object(sys, "argv", argv), patch.object(Path, "read_bytes", read_and_replace),
              patch.object(scorer, "run_program") as check, patch.object(sys.stderr, "write") as stderr):
            with self.assertRaises(SystemExit) as error:
                scorer.main()
            self.assertEqual(error.exception.code, 2)
            stderr.assert_called_once_with(f"{self.case_ids[0]}: compiler binary changed before candidate check\n")
            check.assert_not_called()

    def test_scorer_withholds_feedback_if_frozen_compiler_changes_during_check(self):
        self.compiler.write_text(
            '#!/bin/sh\n'
            'printf "\\n" >> "$0"\n'
            'printf "main.and:1:1: error[E0305]: unknown name\\n" >&2\n'
            'exit 1\n',
            encoding="utf-8",
        )
        self.compiler.chmod(0o700)
        self.record["compiler_sha256"] = digest(self.compiler)
        self.write_trial()
        candidate = self.root / "candidate.and"
        candidate.write_text("fixture candidate", encoding="utf-8")
        result = subprocess.run([
            sys.executable, TOOLS / "score_repair_pilot.py", "--trial", self.trial,
            "--stage0", self.compiler, "--retry-feedback", "short", self.case_ids[0], candidate,
        ], capture_output=True)
        self.assert_tooling_error(result, b"compiler binary changed during candidate check")

    def test_scorer_rejects_changed_inputs_before_reading_candidate(self):
        command = [
            sys.executable, TOOLS / "score_repair_pilot.py", "--trial", self.trial,
            "--stage0", self.compiler, "--check-only", "json", self.case_ids[0], self.root / "missing.and",
        ]
        for key, message in [("manifest_sha256", b"current corpus manifest"), ("compiler_sha256", b"compiler binary")]:
            with self.subTest(key=key):
                expected = self.record[key]
                self.record[key] = "0" * 64
                self.write_trial()
                self.assert_tooling_error(subprocess.run(command, capture_output=True), message)
                self.record[key] = expected

    def test_scorer_rejects_seed_code_disagreement_with_current_manifest(self):
        case_id = self.case_ids[0]
        case = next(case for case in pilot.load_cases(MANIFEST.read_bytes()) if case["id"] == case_id)
        expected = case["error"]["code"]
        archived = "E0601" if expected != "E0601" else "E0305"
        codes = dict.fromkeys(self.case_ids, archived)
        command = [
            sys.executable, TOOLS / "score_repair_pilot.py", "--trial", self.trial,
            "--stage0", self.compiler, "--check-only", "json", case_id, self.root / "missing.and",
        ]
        self.write_seed_codes(codes)
        self.assert_tooling_error(subprocess.run(command, capture_output=True),
                                  b"current seed error code does not match the frozen trial")
        self.write_seed_codes({**codes, case_id: expected})
        self.assert_tooling_error(subprocess.run(command, capture_output=True), b"missing.and")

    def test_scorer_checks_selected_fixture_digest_before_reading_candidate(self):
        case_id = self.case_ids[0]
        case = next(case for case in pilot.load_cases(MANIFEST.read_bytes()) if case["id"] == case_id)
        fixture = pilot.resolve_source_fixture(pilot.ROOT, case["source"])
        self.record["source_fixture_sha256_by_case"] = dict.fromkeys(self.case_ids, "0" * 64)
        candidate = self.root / "missing.and"
        command = [
            sys.executable, TOOLS / "score_repair_pilot.py", "--trial", self.trial,
            "--stage0", self.compiler, "--check-only", "json", case_id, candidate,
        ]
        self.write_trial()
        self.assert_tooling_error(subprocess.run(command, capture_output=True),
                                  b"current source fixture does not match the frozen trial")
        self.record["source_fixture_sha256_by_case"][case_id] = digest(fixture)
        self.write_trial()
        self.assert_tooling_error(subprocess.run(command, capture_output=True), b"missing.and")

    def test_scorer_rejects_scoring_tool_drift_before_reading_candidate(self):
        hashes = pilot.scoring_files_sha256()
        self.record["scoring_files_sha256"] = {**hashes, "check_repair_pilot.py": "0" * 64}
        self.write_trial()
        result = subprocess.run([
            sys.executable, TOOLS / "score_repair_pilot.py", "--trial", self.trial,
            "--stage0", self.compiler, "--retry-feedback", "json", self.case_ids[0], self.root / "missing.and",
        ], capture_output=True)
        self.assert_tooling_error(result, b"scoring tools do not match the frozen trial")


def mock_behavior_build(_compiler, directory, *_):
    executable = directory / "candidate-bin"
    executable.write_bytes(b"fixture executable")
    executable.chmod(0o700)
    return subprocess.CompletedProcess([], 0)


class BehaviorStderrTests(unittest.TestCase):
    def test_compiler_digest_mismatch_prevents_build_or_execution(self):
        with tempfile.TemporaryDirectory() as tmp:
            directory = Path(tmp)
            (directory / pilot.PROGRAM_NAME).write_bytes(b"fixture")
            compiler = directory / "compiler"
            compiler.write_bytes(b"initial compiler")
            expected_digest = digest(compiler)
            compiler.write_bytes(b"changed compiler")
            oracle = pilot.prepare_behavior_oracle({"exit": 0, "stdout": ""})
            with (patch.object(pilot, "run_program") as build,
                  patch.object(pilot.subprocess, "run") as run):
                with self.assertRaisesRegex(pilot.BehaviorBuildError, "trial snapshot before behavior build"):
                    pilot.run_behavior(compiler, oracle, directory, expected_compiler_digest=expected_digest)
                build.assert_not_called()
                run.assert_not_called()

    def test_preexisting_artifact_prevents_build_or_execution(self):
        for artifact in ("regular file", "dangling symlink"):
            with self.subTest(artifact=artifact), tempfile.TemporaryDirectory() as tmp:
                directory = Path(tmp)
                (directory / pilot.PROGRAM_NAME).write_bytes(b"fixture")
                executable = directory / "candidate-bin"
                if artifact == "regular file":
                    executable.write_bytes(b"stale executable")
                else:
                    executable.symlink_to("missing-target")
                with (patch.object(pilot, "run_program") as build,
                      patch.object(pilot.subprocess, "run") as run):
                    with self.assertRaisesRegex(pilot.BehaviorBuildError, "build output already exists"):
                        pilot.check_behavior("fixture-compiler", {"exit": 0, "stdout": ""}, directory)
                    build.assert_not_called()
                    run.assert_not_called()

    def test_successful_build_with_nonexecutable_output_is_not_launched(self):
        with tempfile.TemporaryDirectory() as tmp:
            directory = Path(tmp)
            (directory / pilot.PROGRAM_NAME).write_bytes(b"fixture")

            def build(*_):
                executable = directory / "candidate-bin"
                executable.write_bytes(b"fixture executable")
                executable.chmod(0o600)
                return subprocess.CompletedProcess([], 0)

            with (patch.object(pilot, "run_program", side_effect=build),
                  patch.object(pilot.subprocess, "run") as run):
                with self.assertRaisesRegex(pilot.BehaviorBuildError, "build output is not executable"):
                    pilot.check_behavior("fixture-compiler", {"exit": 0, "stdout": ""}, directory)
                run.assert_not_called()

    def test_successful_build_must_produce_a_regular_executable(self):
        for artifact in ("missing", "symlink", "directory"):
            with self.subTest(artifact=artifact), tempfile.TemporaryDirectory() as tmp:
                directory = Path(tmp)
                (directory / pilot.PROGRAM_NAME).write_bytes(b"fixture")
                executable = directory / "candidate-bin"

                def build(*_):
                    if artifact == "symlink":
                        target = directory / "other-bin"
                        target.write_bytes(b"fixture executable")
                        executable.symlink_to(target)
                    elif artifact == "directory":
                        executable.mkdir()
                    return subprocess.CompletedProcess([], 0)

                with (patch.object(pilot, "run_program", side_effect=build),
                      patch.object(pilot.subprocess, "run") as run):
                    with self.assertRaisesRegex(pilot.BehaviorBuildError, "regular executable file"):
                        pilot.check_behavior("fixture-compiler", {"exit": 0, "stdout": ""}, directory)
                    run.assert_not_called()

    def test_build_rewrite_prevents_execution(self):
        with tempfile.TemporaryDirectory() as tmp:
            directory = Path(tmp)
            program = directory / pilot.PROGRAM_NAME
            program.write_bytes(b"original")

            def rewrite(*_):
                program.write_bytes(b"changed")
                return subprocess.CompletedProcess([], 0)

            with (patch.object(pilot, "run_program", side_effect=rewrite),
                  patch.object(pilot.subprocess, "run") as run):
                with self.assertRaisesRegex(pilot.BehaviorBuildError, "source changed during behavior build"):
                    pilot.check_behavior("fixture-compiler", {"exit": 0, "stdout": ""}, directory)
                run.assert_not_called()

    def test_execution_rewrite_invalidates_matching_behavior(self):
        with tempfile.TemporaryDirectory() as tmp:
            directory = Path(tmp)
            program = directory / pilot.PROGRAM_NAME
            program.write_bytes(b"original")

            def execute(*_, **__):
                program.write_bytes(b"changed")
                return subprocess.CompletedProcess([], 0, b"", b"")

            with (
                patch.object(pilot, "run_program", side_effect=mock_behavior_build),
                patch.object(pilot.subprocess, "run", side_effect=execute),
            ):
                with self.assertRaisesRegex(pilot.BehaviorToolError, "source changed during behavior execution"):
                    pilot.check_behavior("fixture-compiler", {"exit": 0, "stdout": ""}, directory)

    def test_stderr_requires_each_fragment_and_allows_source_frames(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        directory = Path(tmp.name)
        (directory / pilot.PROGRAM_NAME).write_bytes(b"fixture")
        case = {"exit": 101, "stdout": "before\n", "stderr_contains": ["panic: ", "custom failure 42\n"]}
        run = subprocess.CompletedProcess([], 101, b"before\n", b"panic: custom failure 42\n  at main.and:12:5\n")
        with patch.object(pilot, "run_program", side_effect=mock_behavior_build), \
                patch.object(pilot.subprocess, "run", return_value=run):
            pilot.check_behavior("fixture-compiler", case, directory)
            (directory / "candidate-bin").unlink()
            case["stderr_contains"][1] = "wrong message"
            with self.assertRaises(pilot.BehaviorMismatch):
                pilot.check_behavior("fixture-compiler", case, directory)
            (directory / "candidate-bin").unlink()
            del case["stderr_contains"]
            with self.assertRaises(pilot.BehaviorMismatch):
                pilot.check_behavior("fixture-compiler", case, directory)

    def test_empty_stderr_fragment_is_invalid(self):
        with patch.object(pilot, "run_program") as build:
            with self.assertRaisesRegex(ValueError, "stderr_contains"):
                pilot.check_behavior("fixture-compiler", {"stderr_contains": [" "]}, Path("unused"))
            build.assert_not_called()

    def test_invalid_oracle_unicode_is_rejected_before_build_or_execution(self):
        for field, value in (("stdout", "\ud800"), ("stderr_contains", ["valid", "\ud800"])):
            with (
                self.subTest(field=field),
                patch.object(pilot, "run_program") as build,
                patch.object(pilot.subprocess, "run") as run,
            ):
                case = {"exit": 0, "stdout": "", field: value}
                with self.assertRaisesRegex(ValueError, rf"{field} must .*valid UTF-8 text"):
                    pilot.check_behavior("fixture-compiler", case, Path("unused"))
                build.assert_not_called()
                run.assert_not_called()

    def test_invalid_exit_or_stdout_is_rejected_before_build(self):
        for case, message in (
            ({"stdout": ""}, "exit must be an integer"),
            ({"exit": True, "stdout": ""}, "exit must be an integer"),
            ({"exit": 0}, "stdout must be a string"),
            ({"exit": 0, "stdout": []}, "stdout must be a string"),
        ):
            with self.subTest(case=case), patch.object(pilot, "run_program") as build:
                with self.assertRaisesRegex(ValueError, message):
                    pilot.check_behavior("fixture-compiler", case, Path("unused"))
                build.assert_not_called()


class BehaviorTimeoutTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.directory = Path(tmp.name)
        (self.directory / pilot.PROGRAM_NAME).write_bytes(b"fixture")

    def test_execution_timeout_is_a_behavior_failure(self):
        directory = self.directory
        executable = directory / "candidate-bin"
        timeout = subprocess.TimeoutExpired([executable], 30, output=b"private output")
        with patch.object(pilot, "run_program", side_effect=mock_behavior_build), \
                patch.object(pilot.subprocess, "run", side_effect=timeout):
            with self.assertRaisesRegex(pilot.BehaviorMismatch, "candidate exceeded the execution timeout"):
                pilot.check_behavior("fixture-compiler", {"exit": 0, "stdout": ""}, directory)

    def test_execution_timeout_with_source_rewrite_is_a_tooling_failure(self):
        def execute(*_, **__):
            (self.directory / pilot.PROGRAM_NAME).write_bytes(b"changed")
            raise subprocess.TimeoutExpired([self.directory / "candidate-bin"], 30)

        with (
            patch.object(pilot, "run_program", side_effect=mock_behavior_build),
            patch.object(pilot.subprocess, "run", side_effect=execute),
        ):
            with self.assertRaisesRegex(pilot.BehaviorToolError, "source changed during behavior execution"):
                pilot.check_behavior("fixture-compiler", {"exit": 0, "stdout": ""}, self.directory)

    def test_build_timeout_remains_a_tooling_failure(self):
        timeout = subprocess.TimeoutExpired(["fixture-compiler", "build"], 30)
        with patch.object(pilot, "run_program", side_effect=timeout):
            with self.assertRaises(subprocess.TimeoutExpired):
                pilot.check_behavior("fixture-compiler", {"exit": 0, "stdout": ""}, self.directory)


class RetryFeedbackTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.compiler = self.root / "compiler"
        self.candidate = self.root / "candidate.and"
        self.candidate.write_text("candidate", encoding="utf-8")

    def test_invalid_oracle_stops_scoring_before_candidate_check(self):
        from contextlib import redirect_stderr, redirect_stdout
        from io import StringIO

        import score_repair_pilot as scorer

        manifest = self.root / "manifest.json"
        manifest.write_text(json.dumps([{"id": "fixture", "exit": 0, "stdout": "\ud800"}]), encoding="utf-8")
        stderr, stdout = StringIO(), StringIO()
        argv = ["score_repair_pilot.py", "--stage0", str(self.compiler), "--retry-feedback", "json",
                "fixture", str(self.candidate)]
        with (patch.object(scorer, "MANIFEST", manifest), patch.object(sys, "argv", argv),
              patch.object(scorer, "run_program") as run, redirect_stderr(stderr), redirect_stdout(stdout)):
            with self.assertRaises(SystemExit) as exc:
                scorer.main()
        self.assertEqual(exc.exception.code, 2)
        self.assertEqual(stdout.getvalue(), "")
        self.assertIn("invalid behavior oracle: stdout must be valid UTF-8 text", stderr.getvalue())
        run.assert_not_called()

    def score(self, script, *flags):
        self.compiler.write_text("#!/bin/sh\n" + script, encoding="utf-8")
        self.compiler.chmod(0o700)
        return subprocess.run(
            [sys.executable, TOOLS / "score_repair_pilot.py", "--stage0", self.compiler,
             *flags, "unknown-print-function", self.candidate],
            capture_output=True,
        )

    def score_behavior(self, script, *flags):
        build = f'''if [ "$1" = build ]; then
    cat > "$3" <<'CANDIDATE'
#!/bin/sh
{script}
CANDIDATE
    chmod 700 "$3"
fi
'''
        return self.score(build, *flags)

    def test_retry_feedback_uses_only_the_selected_compiler_diagnostics(self):
        json_error = json.dumps({
            "version": 1, "severity": "error", "path": "main.and", "code": "E0305",
            "span": {"line": 1, "column": 1}, "message": "unknown name",
        })
        short_error = "main.and:1:1: error[E0305]: unknown name"
        script = f'''test "$1" = check || exit 9
case "$2" in
    --error-format=json) echo '{json_error}' >&2 ;;
    --error-format=short) echo '{short_error}' >&2 ;;
    *) exit 9 ;;
esac
exit 1
'''
        for arm, diagnostic in (("json", json_error), ("short", short_error)):
            with self.subTest(arm=arm):
                result = self.score(script, "--retry-feedback", arm)
                self.assertEqual((result.returncode, result.stdout, result.stderr),
                                 (1, (diagnostic + "\n").encode(), b""))

    def test_exit_one_without_source_error_is_not_forwarded(self):
        for arm, output in (
            ("json", 'echo private-tooling-error >&2'),
            ("short", 'echo "error[E0200]: private-tooling-error" >&2'),
            ("short", 'echo "main.and:1:1: warning[W0801]: warning only" >&2'),
            ("json", """echo '{"version":1,"severity":"error","code":"E0200","span":null}' >&2"""),
            ("json", ''),
        ):
            for mode in ("--retry-feedback", "--check-only"):
                with self.subTest(arm=arm, mode=mode, output=output):
                    result = self.score(output + "\nexit 1\n", mode, arm)
                    self.assertEqual((result.returncode, result.stdout), (2, b""))
                    self.assertIn(b"without a source error", result.stderr)

    def test_retry_feedback_rejects_mixed_source_and_driver_diagnostics(self):
        error = {"version": 1, "severity": "error", "path": "main.and", "code": "E0305",
                 "span": {"line": 1, "column": 1}, "message": "unknown name"}
        driver = {**error, "path": "", "span": None, "message": "private tooling detail"}
        for arm, transcript in (
            ("json", json.dumps(error) + "\n" + json.dumps(driver)),
            ("short", "main.and:1:1: error[E0305]: unknown name\nerror[E0200]: private tooling detail"),
        ):
            with self.subTest(arm=arm):
                result = self.score(f"printf '%s\\n' '{transcript}' >&2\nexit 1\n", "--retry-feedback", arm)
                self.assertEqual((result.returncode, result.stdout), (2, b""))

    def test_short_retry_rejects_leading_noise_and_foreign_source_headers(self):
        local = "main.and:1:1: error[E0305]: unknown name"
        for transcript in (
            f"private tooling detail\n{local}",
            f"{local}\nother.and:2:1: warning[W0801]: private tooling detail",
        ):
            with self.subTest(transcript=transcript):
                result = self.score(f"printf '%s\\n' '{transcript}' >&2\nexit 1\n", "--retry-feedback", "short")
                self.assertEqual((result.returncode, result.stdout), (2, b""))
        valid = local + "\nwith details\nmain.and:2:1: warning[W0801]: warning"
        result = self.score(f"printf '%s\\n' '{valid}' >&2\nexit 1\n", "--retry-feedback", "short")
        self.assertEqual((result.returncode, result.stdout), (1, (valid + "\n").encode()))

    def test_short_retry_accepts_crlf_but_rejects_bare_cr(self):
        diagnostic = "main.and:1:1: error[E0305]: unknown name"
        warning = "main.and:2:1: warning[W0801]: warning"
        for separator, expected_status in (("\\r\\n", 1), ("\\r", 2)):
            with self.subTest(separator=separator):
                result = self.score(
                    f"printf '%s{separator}%s\\n' '{diagnostic}' '{warning}' >&2\nexit 1\n",
                    "--retry-feedback", "short",
                )
                expected_output = f"{diagnostic}\r\n{warning}\n".encode() if expected_status == 1 else b""
                self.assertEqual((result.returncode, result.stdout), (expected_status, expected_output))

    def test_short_retry_rejects_malformed_headers_after_a_valid_error(self):
        local = "main.and:1:1: error[E0305]: unknown name"
        for malformed in (
            "main.and:0:1: error[E0305]: invalid location",
            "main.and:1:0: warning[W0801]: invalid location",
            "main.and:1:1: warning[E0305]: invalid code prefix",
            "main.and:1:1: error[E305]: truncated code",
            "main.and:1:1: error[E0305]: ",
        ):
            with self.subTest(header=malformed):
                transcript = f"{local}\n{malformed}"
                result = self.score(f"printf '%s\\n' '{transcript}' >&2\nexit 1\n", "--retry-feedback", "short")
                self.assertEqual((result.returncode, result.stdout), (2, b""))
                self.assertIn(b"without a source error transcript", result.stderr)

    def test_exit_zero_with_error_is_not_forwarded_or_executed(self):
        error = {"version": 1, "severity": "error", "path": "main.and", "code": "E0305",
                 "span": {"line": 1, "column": 1}, "message": "unknown name"}
        for arm, transcript in (("json", json.dumps(error)), ("short", "main.and:1:1: error[E0305]: unknown name")):
            with self.subTest(arm=arm):
                script = (
                    'test "$1" = check || { echo unexpected-build >&2; exit 9; }\n'
                    f"printf '%s\\n' '{transcript}' >&2\n"
                )
                result = self.score(script, "--retry-feedback", arm)
                self.assertEqual((result.returncode, result.stdout), (2, b""))
                self.assertIn(b"exited 0 with inconsistent diagnostics", result.stderr)
                self.assertNotIn(b"unexpected-build", result.stderr)

    def test_check_only_exit_zero_preserves_source_warnings(self):
        warning = {"version": 1, "severity": "warning", "path": "main.and", "code": "W0801",
                   "span": {"line": 1, "column": 1}, "message": "unreachable match arm"}
        for arm, transcript in (
            ("json", json.dumps(warning)),
            ("short", "main.and:1:1: warning[W0801]: unreachable match arm"),
        ):
            with self.subTest(arm=arm):
                result = self.score(f"printf '%s\\n' '{transcript}' >&2\n", "--check-only", arm)
                self.assertEqual((result.returncode, result.stdout, result.stderr),
                                 (0, (transcript + "\n").encode(), b""))

    def test_retry_feedback_requires_utf8_short_diagnostics(self):
        prefix = "main.and:1:1: error[E0305]: unknown name "
        valid = self.score(f"printf '%s\\n' '{prefix}café' >&2\nexit 1\n", "--retry-feedback", "short")
        self.assertEqual((valid.returncode, valid.stdout), (1, f"{prefix}café\n".encode("utf-8")))
        invalid = self.score(f"printf '%s\\377\\n' '{prefix}' >&2\nexit 1\n", "--retry-feedback", "short")
        self.assertEqual((invalid.returncode, invalid.stdout), (2, b""))
        self.assertIn(b"without a source error transcript", invalid.stderr)

    def test_retry_feedback_requires_lf_between_json_records(self):
        row = {"version": 1, "severity": "error", "path": "main.and", "code": "E0305",
               "span": {"line": 1, "column": 1}, "message": "unknown name"}
        error = json.dumps(row)
        warning = json.dumps({**row, "severity": "warning", "code": "W0801"})
        crlf = self.score(f"printf '%s\\r\\n' '{error}' '{warning}' >&2\nexit 1\n", "--retry-feedback", "json")
        self.assertEqual((crlf.returncode, crlf.stdout), (1, f"{error}\r\n{warning}\r\n".encode()))
        bare_cr = self.score(f"printf '%s\\r' '{error}' '{warning}' >&2\nexit 1\n", "--retry-feedback", "json")
        self.assertEqual((bare_cr.returncode, bare_cr.stdout), (2, b""))
        self.assertIn(b"without a source error transcript", bare_cr.stderr)

    def test_retry_feedback_rejects_blank_json_records(self):
        row = {"version": 1, "severity": "error", "path": "main.and", "code": "E0305",
               "span": {"line": 1, "column": 1}, "message": "unknown name"}
        transcript = json.dumps(row)
        result = self.score(f"printf '%s\\n' '{transcript}' '' '{transcript}' >&2\nexit 1\n",
                            "--retry-feedback", "json")
        self.assertEqual((result.returncode, result.stdout), (2, b""))
        self.assertIn(b"without a source error transcript", result.stderr)

    def test_retry_feedback_rejects_lone_surrogate_in_json_message(self):
        row = {"version": 1, "severity": "error", "path": "main.and", "code": "E0305",
               "span": {"line": 1, "column": 1}, "message": "unknown name"}
        for message, status in (("unknown name 🔍", 1), ("unknown name \ud800", 2)):
            with self.subTest(message=message):
                transcript = json.dumps({**row, "message": message})
                result = self.score(f"printf '%s\\n' '{transcript}' >&2\nexit 1\n", "--retry-feedback", "json")
                output = (transcript + "\n").encode("utf-8") if status == 1 else b""
                self.assertEqual((result.returncode, result.stdout), (status, output))
                if status == 2:
                    self.assertIn(b"without a source error transcript", result.stderr)

    def test_retry_feedback_rejects_ambiguous_json_diagnostics(self):
        fields = '"version":1,"severity":"error","path":"main.and","code":"E0305",'
        fields += '"span":{"line":1,"column":1},"message":"unknown name"'
        for extra in ('"severity":"warning",', '"extra":NaN,'):
            with self.subTest(extra=extra):
                transcript = "{" + extra + fields + "}"
                result = self.score(f"printf '%s\\n' '{transcript}' >&2\nexit 1\n", "--retry-feedback", "json")
                self.assertEqual((result.returncode, result.stdout), (2, b""))
                self.assertIn(b"without a source error transcript", result.stderr)

    def test_retry_feedback_hides_behavior_details_in_both_arms(self):
        script = "echo private-actual-output; echo private-stderr >&2; exit 3"
        feedback = b"The candidate passed the compiler check but did not preserve the required behavior.\n"
        for arm in ("json", "short"):
            with self.subTest(arm=arm):
                result = self.score_behavior(script, "--retry-feedback", arm)
                self.assertEqual((result.returncode, result.stdout, result.stderr), (1, feedback, b""))
        result = self.score_behavior(script)
        self.assertEqual(result.returncode, 1)
        self.assertIn(b"expected behavior", result.stderr)

    def test_retry_feedback_success_is_silent(self):
        result = self.score_behavior('echo "Hello, world!"', "--retry-feedback", "json")
        self.assertEqual((result.returncode, result.stdout, result.stderr), (0, b"", b""))

    def test_retry_feedback_rejects_link_replacing_staged_source(self):
        script = """if [ "$1" = check ]; then
    mv main.and same-source.and
    ln -s same-source.and main.and
    exit 0
fi
printf 'unexpected build' >&2
exit 1
"""
        result = self.score(script, "--retry-feedback", "json")
        self.assertEqual((result.returncode, result.stdout), (2, b""))
        self.assertIn(b"candidate source changed during compiler check", result.stderr)
        self.assertNotIn(b"unexpected build", result.stderr)

    def test_retry_feedback_rejects_source_changed_during_check(self):
        script = """if [ "$1" = check ]; then
    printf 'different candidate' > main.and
    exit 0
fi
printf 'unexpected build' >&2
exit 1
"""
        result = self.score(script, "--retry-feedback", "json")
        self.assertEqual((result.returncode, result.stdout), (2, b""))
        self.assertIn(b"candidate source changed during compiler check", result.stderr)
        self.assertNotIn(b"unexpected build", result.stderr)

    def test_retry_feedback_rejects_unexpected_compiler_stdout(self):
        for status, diagnostic in (
            (0, ""),
            (1, "main.and:1:1: error[E0305]: unknown name"),
        ):
            with self.subTest(status=status):
                script = "printf 'private unexpected output\\n'\n"
                if diagnostic:
                    script += f"printf '%s\\n' '{diagnostic}' >&2\n"
                result = self.score(script + f"exit {status}\n", "--retry-feedback", "short")
                self.assertEqual((result.returncode, result.stdout), (2, b""))
                self.assertIn(b"compiler check returned unexpected stdout", result.stderr)
                self.assertNotIn(b"private unexpected output", result.stderr)

    def test_retry_feedback_tooling_failure_is_not_forwarded(self):
        result = self.score('echo private-tooling-error >&2\nexit 9\n', "--retry-feedback", "short")
        self.assertEqual((result.returncode, result.stdout), (2, b""))
        self.assertIn(b"compiler exited 9", result.stderr)

    def test_retry_feedback_does_not_count_build_failure_as_behavior_mismatch(self):
        script = 'if [ "$1" = build ]; then echo backend-unavailable >&2; exit 1; fi\n'
        result = self.score(script, "--retry-feedback", "json")
        self.assertEqual((result.returncode, result.stdout), (2, b""))
        self.assertIn(b"behavior build failed", result.stderr)
        self.assertIn(b"backend-unavailable", result.stderr)


@unittest.skipUnless(os.environ.get("ANDLANG_STAGE0"), "set ANDLANG_STAGE0 for compiler-backed preflight")
class CompilerTrialTests(unittest.TestCase):
    def test_prepared_prompts_match_frozen_scorer_feedback(self):
        compiler = Path(os.environ["ANDLANG_STAGE0"]).resolve()
        cases = json.loads(MANIFEST.read_bytes())
        case = next(case for case in cases if case["id"] == "mutation-during-match-result-cleanup")
        settings = {
            "provider": "test-only", "model": "fixture", "revision": "synthetic",
            "sampling": {"temperature": 0},
        }
        with tempfile.TemporaryDirectory() as tmp:
            directory = Path(tmp)
            trial = directory / "trial"
            self.assertEqual(preparer.prepare(compiler, settings, trial), len(cases))
            candidate = directory / "seeded.and"
            original = (pilot.ROOT / case["source"]).read_bytes()
            seeded = original.replace(case["original"].encode(), case["seed"].encode(), 1)
            candidate.write_bytes(pilot.redact_behavior_headers(seeded))
            cmd = [sys.executable, TOOLS / "score_repair_pilot.py", "--stage0", compiler,
                   "--trial", trial / "trial.json"]
            prefixes = []
            for arm in ("json", "short"):
                rows = [json.loads(line) for line in (trial / f"{arm}-prompts.jsonl").read_bytes().splitlines()]
                prompt = next(row["prompt"] for row in rows if row["id"] == case["id"])
                prefix, separator, feedback = prompt.rpartition("\nCompiler diagnostics:\n")
                self.assertTrue(separator)
                self.assertIn(case["requirement"], prefix)
                self.assertTrue(prefix.endswith(candidate.read_bytes().decode("utf-8")))
                prefixes.append(prefix)
                result = subprocess.run(
                    [*cmd, "--retry-feedback", arm, case["id"], candidate],
                    capture_output=True, timeout=90,
                )
                self.assertEqual((result.returncode, result.stdout, result.stderr), (1, feedback.encode(), b""))
            self.assertEqual(prefixes[0], prefixes[1])

            candidate.write_bytes(original)
            result = subprocess.run(
                [*cmd, "--retry-feedback", "json", case["id"], candidate],
                capture_output=True, timeout=90,
            )
            self.assertEqual((result.returncode, result.stdout, result.stderr), (0, b"", b""))


if __name__ == "__main__":
    unittest.main()
