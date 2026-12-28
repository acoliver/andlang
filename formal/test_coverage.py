"""Negative controls for the declaration-level coverage map.

Scanner tests read real sources and mutate them in memory. Omission
tests use a small synthetic git repository, so each mutation has one
cause and nothing in the checkout is written.
"""
from contextlib import redirect_stderr, redirect_stdout
from io import StringIO
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parent))
import port
import port_coverage
import coverage_refs
import coverage_links
import coverage_rocq
from test_port import commit, git


def source(rel):
    return (port.FORMAL / rel).read_text()


def rocq(rel, text=None):
    rows, gaps = port_coverage.rocq_declarations(
        source(rel) if text is None else text, rel)
    return {r["qualified_name"]: r for r in rows}, gaps


def lean(rel, text=None):
    rows, gaps = port_coverage.lean_declarations(
        source(rel) if text is None else text, rel)
    return {r["qualified_name"]: r for r in rows}, gaps


def digest(rows, name):
    return rows[name]["declaration_sha256"]


class RocqScanner(unittest.TestCase):
    def assert_weakening_detected(self, rel, name, old, new):
        text = source(rel)
        self.assertIn(old, text)
        before = digest(rocq(rel)[0], name)
        after = digest(rocq(rel, text.replace(old, new, 1))[0], name)
        self.assertNotEqual(before, after)

    def test_strict_acceptance_final_conjunct(self):
        self.assert_weakening_detected(
            "theories/Determination.v",
            "theories/Determination.Bounded.strict_acceptance",
            "(requested = true -> universally_determined).", "True.")

    def test_sections_are_not_exported(self):
        rows = rocq("theories/Determination.v")[0]
        self.assertFalse([n for n in rows if ".Search." in n])
        self.assertIn("theories/Adequacy.Finite.exact", rocq("theories/Adequacy.v")[0])

    def test_mutual_members(self):
        rows = rocq("theories/Core2.v")[0]
        for name in ("expression", "argument", "request"):
            self.assertIn("theories/Core2." + name, rows)
        self.assert_weakening_detected(
            "theories/Core2.v", "theories/Core2.argument",
            "| TakeLiteral (v : value)", "")

    def test_section_abbreviations_may_repeat(self):
        text = ("Section A.\nAbbreviation f := 1.\nEnd A.\n"
                "Section B.\nAbbreviation f := 2.\nEnd B.\n")
        rows = rocq("theories/S.v", text)[0]
        self.assertEqual(list(rows), ["theories/S.f", "theories/S.f#2"])
        self.assertEqual([row["section_path"] for row in rows.values()], [["A"], ["B"]])

    def test_multibyte_comment_does_not_shift_glob_byte_offsets(self):
        text = "(* λé雪 *)\nSection A.\nAbbreviation f := 1.\nEnd A.\n"
        row = rocq("theories/S.v", text)[0]["theories/S.f"]
        start = len(text[:text.index("Abbreviation")].encode())
        end = len(text[:text.index(".", text.index("Abbreviation")) + 1].encode())
        self.assertEqual((row["byte_start"], row["byte_end"]), (start, end))

    def test_statement_and_complete_proof_spans_are_separate(self):
        text = "Lemma t : True.\nProof.\n  exact I.\nQed.\n"
        row = rocq("theories/A.v", text)[0]["theories/A.t"]
        statement_end = text.index("\n")
        self.assertEqual(row["end_offset"], statement_end)
        self.assertEqual(row["proof_start_offset"], text.index("Proof."))
        self.assertEqual(row["proof_end_offset"], len(text.rstrip("\n")))
        self.assertEqual(row["proof_end_byte"], len(text.rstrip("\n").encode()))

    def test_weakening_request(self):
        self.assert_weakening_detected(
            "theories/Core2.v", "theories/Core2.request",
            "| WantView (s : statement) (k : kont)", "")

    def test_weakening_finite_exact(self):
        self.assert_weakening_detected(
            "theories/Adequacy.v", "theories/Adequacy.Finite.exact",
            "adequate = true <-> meaning.", "adequate = true -> meaning.")

    def test_local_forms(self):
        rows = rocq("pilot/BytesAtProof.v")[0]
        for name in ("at_block", "pred_block", "candidates"):
            self.assertIn("pilot/BytesAtProof." + name, rows)

    def test_comments_strings_and_qualified_periods(self):
        text = ('(* Lemma ghost : False. " *) " *)\n'
                'Module M.\n'
                'Lemma real : forall n,\n'
                '  Nat.add n 0 = n (* not the end. *) /\\\n'
                '  label "a.  (* b" = label "c. d".\n'
                'Proof. auto. Qed.\n'
                'End M.\n')
        rows, _ = rocq("theories/X.v", text)
        self.assertEqual(list(rows), ["theories/X.M.real"])
        self.assertEqual((rows["theories/X.M.real"]["line"],
                          rows["theories/X.M.real"]["end_line"]), (3, 5))
        same = rocq("theories/X.v", text.replace("(* not the end. *)", ""))[0]
        self.assertEqual(digest(rows, "theories/X.M.real"), digest(same, "theories/X.M.real"))
        spaced = rocq("theories/X.v", text.replace('"c. d"', '"c.  d"'))[0]
        self.assertNotEqual(digest(rows, "theories/X.M.real"),
                            digest(spaced, "theories/X.M.real"))

    def test_weakening_a_new_theorem(self):
        strong = "Theorem fresh :\n  forall n, n = n /\\\n  0 <= n.\nProof. auto. Qed.\n"
        before = rocq("theories/New.v", strong)[0]
        after = rocq("theories/New.v", strong.replace("0 <= n", "True"))[0]
        self.assertNotEqual(digest(before, "theories/New.fresh"),
                            digest(after, "theories/New.fresh"))

    def test_section_premises_reach_their_readers(self):
        text = ("Section S.\nHypothesis H : 0 = 0.\nLemma inner : True.\nProof. auto. Qed.\n"
                "End S.\nLemma outer : True.\nProof. auto. Qed.\n")
        before = rocq("theories/P.v", text)[0]
        after = rocq("theories/P.v", text.replace("H : 0 = 0", "H : False"))[0]
        self.assertNotEqual(before["theories/P.inner"]["premises_sha256"],
                            after["theories/P.inner"]["premises_sha256"])
        self.assertEqual(before["theories/P.outer"]["premises_sha256"], "")

    def test_defined_body_is_part_of_the_declaration(self):
        text = "Definition pick : nat.\nProof. exact 1. Defined.\n"
        before = rocq("theories/D.v", text)[0]
        after = rocq("theories/D.v", text.replace("exact 1", "exact 2"))[0]
        self.assertNotEqual(digest(before, "theories/D.pick"), digest(after, "theories/D.pick"))

    def test_unfinished_proofs_are_marked(self):
        for statement in (
                "Theorem t : True.\nProof.",
                "Theorem t : True.",
                "Theorem t : let x := 0 in x = 0.",
                "Example t : let x := 0 in x = 0.",
                "Theorem t : forall (P := True), P.",
                "Lemma t : exists n, {| field := n |} = {| field := 0 |}."):
            for command, closer in (("Admitted", "Admitted"), ("Abort", "Abort"),
                                    ("Time Admitted", "Admitted")):
                with self.subTest(statement=statement, command=command):
                    rows, gaps = rocq("theories/A.v", f"{statement}\n{command}.\n")
                    self.assertEqual(rows["theories/A.t"].get("unfinished"), closer)
                    self.assertEqual([g["command"] for g in gaps], [closer])

    def test_finished_proofs_are_not_marked(self):
        for text in (
                "Theorem t : True.\nProof. exact I. Qed.\n",
                "Theorem t : let x := 0 in x = 0.\nreflexivity. Qed.\n",
                "Example t : True := I.\n",
                "Definition t : nat := let x := 0 in x.\n",
                "Theorem t : True.\nProof. exact I. (* Admitted. *) Qed.\nGoal True. Abort.\n"):
            with self.subTest(text=text):
                self.assertNotIn("unfinished", rocq("theories/A.v", text)[0]["theories/A.t"])

    def test_anonymous_proof_does_not_touch_the_previous_declaration(self):
        text = "Lemma t : True.\nProof. exact I. Qed.\n"
        before = rocq("theories/A.v", text)[0]["theories/A.t"]
        after = rocq("theories/A.v",
                     text + "Instance : Inhabited nat.\nProof. Admitted.\n")[0]["theories/A.t"]
        self.assertEqual(after, before)

    def test_unsupported_syntax_is_listed(self):
        text = ('Local Notation "\'g\'\'" := (1).\nFail Definition bad : nat := true.\n'
                'Frobnicate thing.\n')
        rows, gaps = rocq("theories/U.v", text)
        self.assertEqual(rows, {})
        self.assertEqual([g["command"] for g in gaps], ["Notation", "Fail", "Frobnicate"])

    def test_duplicate_and_unbalanced(self):
        for text, message in (
                ("Definition a := 1.\nDefinition a := 2.\n", "duplicate Rocq declaration"),
                ("Module M.\nDefinition a := 1.\n", "unclosed module"),
                ("End M.\n", "unmatched End"),
                ("Definition a := 1", "unterminated sentence"),
                ("(* open", "unterminated comment")):
            with self.subTest(message=message):
                with self.assertRaisesRegex(ValueError, message):
                    rocq("theories/E.v", text)


class LeanScanner(unittest.TestCase):
    TEXT = ('import Std\n'
            '/- theorem ghost : False -/\n'
            'namespace N\n'
            'section\n'
            'variable (n : Nat)\n'
            '/-- doc: theorem ghost2 -/\n'
            '@[simp] private theorem hidden : n = n := rfl\n'
            'theorem wide :\n'
            '    n = n ∧\n'
            '    "-- end N" = "-- end N" := ⟨rfl, rfl⟩\n'
            'end\n'
            'mutual\n'
            'inductive A : Type where\n  | mk : B → A\n'
            'inductive B : Type where\n  | nil : B\n'
            'end\n'
            'def byCases : Nat → Nat\n| 0 => 1\n| _ => 0\ntermination_by n => n\n'
            'example : True := trivial\n'
            'end N\n')

    def test_multiline_mutual_private_and_gaps(self):
        rows, gaps = lean("lean/Pilot/T.lean", self.TEXT)
        self.assertEqual(sorted(rows), ["N.A", "N.B", "N.byCases", "N.hidden", "N.wide"])
        self.assertTrue(rows["N.hidden"]["private"])
        self.assertEqual((rows["N.wide"]["line"], rows["N.wide"]["end_line"]), (8, 10))
        self.assertTrue(rows["N.wide"]["premises_sha256"])
        self.assertEqual(rows["N.byCases"]["premises_sha256"], "")
        self.assertEqual(rows["N.byCases"]["end_line"], 21)
        self.assertEqual([g["command"] for g in gaps], ["example"])
        nested = lean("lean/Pilot/I.lean", "mutual\n  inductive C : Type\nend\n")[1]
        self.assertEqual([g["reason"] for g in nested], ["indented declaration not indexed"])
        changed = lean("lean/Pilot/T.lean", self.TEXT.replace("| nil : B", "| nil : Nat → B"))[0]
        self.assertNotEqual(digest(rows, "N.A"), digest(changed, "N.A"))

    def test_indented_declarations_outside_the_index(self):
        for text, public in (
                ("  theorem stray : True := trivial\n", True),
                ("  @[simp] theorem stray : True := trivial\n", True),
                ("  @[simp]\n  protected theorem stray : True := trivial\n", True),
                ("  @[attr #[1]] theorem stray : True := trivial\n", True),
                ("  set_option autoImplicit false in def stray := 0\n", True),
                ("/- note -/ theorem stray : True := trivial\n", True),
                ("  instance : Inhabited Nat := ⟨0⟩\n", True),
                ("  private theorem stray : True := trivial\n", False),
                ("  @[simp] private theorem stray : True := trivial\n", False)):
            with self.subTest(text=text):
                rows, gaps = lean("lean/Pilot/I.lean", "def first := 0\n" + text)
                self.assertEqual(list(rows), ["first"])
                self.assertEqual(
                    [(g["reason"], g.get("public_declaration", False)) for g in gaps],
                    [("indented declaration not indexed", public)])

    def test_indented_declaration_after_a_prefix_line_is_indexed(self):
        for prefix in ("@[simp]", "set_option autoImplicit false in"):
            with self.subTest(prefix=prefix):
                rows, gaps = lean("lean/Pilot/I.lean", (
                    f"{prefix}\n  theorem a : True := trivial\n"
                    "theorem b : True := trivial\n"))
                self.assertEqual(list(rows), ["a", "b"])
                self.assertEqual(gaps, [])

    def test_multiline_digests_keep_strings(self):
        for scan, name, text in (
                (lean, "s", 'def s : String :=\n  "left"\n'),
                (lean, "s", 'def s : String :=\n  "left" -- note\n\ndef t := 0\n'),
                (lean, "s", 'def s : String := "a\nleft"\n'),
                (lean, "s", "def s : Char :=\n  'l'\n"),
                (rocq, "x/S.s", 'Definition s :=\n  "left".\n')):
            with self.subTest(text=text):
                new = text.replace("'l'", "'r'").replace("left", "right")
                self.assertNotEqual(digest(scan("x/S.v", text)[0], name),
                                    digest(scan("x/S.v", new)[0], name))
        spaced = 'def s : String := "a \n\nb"\n'
        self.assertNotEqual(
            digest(lean("x/S.lean", spaced)[0], "s"),
            digest(lean("x/S.lean", spaced.replace(" \n\n", "\n"))[0], "s"))

    def test_strict_acceptance_final_conjunct(self):
        rel = "lean/Pilot/Determination.lean"
        old = "(requested = true → universal xs ys req adm rs obs) := by"
        self.assertIn(old, source(rel))
        before = lean(rel)[0]
        after = lean(rel, source(rel).replace(old, "True := by"))[0]
        name = "D028.Bounded.strictAcceptance"
        self.assertNotEqual(digest(before, name), digest(after, name))


class Synthetic:
    """A git repository with the smallest tree build_coverage accepts."""

    FILES = {
        "_CoqProject": "-Q theories Core0\ntheories/Origins.v\ntheories/OriginsAssumptions.v\n",
        "lean/lakefile.lean": "import Lake\\nopen Lake DSL\\npackage synthetic\\n",
        "lean/lean-toolchain": "leanprover/lean4:v4.0.0\\n",
        "theories/Origins.v": (
            "Lemma origin_safety : True.\nProof. exact I. Qed.\n"
            "Lemma invalidation_exact : True.\nProof. exact I. Qed.\n"),
        "theories/OriginsAssumptions.v": (
            "From Core0 Require Import Origins.\n"
            "Definition audited := (origin_safety,invalidation_exact).\n"
            "Print Assumptions audited.\n"),
        "lean/.gitignore": "Pilot/Generated.lean\n",
        "lean/Pilot.lean": "import Pilot.Origins\nimport Pilot.Generated\n",
        "lean/Pilot/Machine.lean": "def machine : Nat := 0\n",
        "lean/Pilot/Origins.lean": (
            "namespace Origins\ntheorem originSafety : True := trivial\n"
            "theorem invalidationExact : True := trivial\n"
            "theorem extra : True := trivial\nend Origins\n"),
        "lean/Replay.lean": (
            "def main : IO Unit := do\n  for root in [`Origins.originSafety,\n"
            "      `Origins.invalidationExact, `Origins.extra] do\n    pure ()\n"),
    }

    def __init__(self, case, repo):
        # The real retirement records name commits this repository lacks.
        # Real leaf mappings name declarations this tree lacks.
        for patcher in (patch.object(port_coverage, "RETIRED", []),
                        patch.dict(port_coverage.EXTERNAL_INPUTS, clear=True),
                        patch.dict(port.LEAVES, clear=True)):
            patcher.start()
            case.addCleanup(patcher.stop)
        self.repo = repo
        self.root = repo / "formal"
        git(repo, "init", "-q")
        for name, text in self.FILES.items():
            self.write(name, text)
        self.baseline = self.root / port_coverage.BASELINE_NAME

    def write(self, name, text):
        path = self.root / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text)

    def edit(self, name, old, new):
        text = (self.root / name).read_text()
        assert old in text, old
        self.write(name, text.replace(old, new, 1))


class FreshLeanEvidence(unittest.TestCase):
    def setUp(self):
        self.record = {
            "rocq": "theories/A.target",
            "dependencies": {"lean": {
                "statement_references": ["A.statement"],
                "body_references": ["A.helper"],
                "axioms": ["propext"],
            }},
        }
        self.fresh = {
            "theories/A.target": {
                "statement_references": ["A.statement"],
                "body_references": ["A.helper"],
                "axioms": ["propext"],
            }
        }

    def verify(self):
        def apply_fresh(_root, evidence, records, _lean):
            for record in records:
                record["dependencies"]["lean"].update(
                    evidence[record["rocq"]], reference_evidence="fresh")

        with patch.object(coverage_refs, "generate", return_value=self.fresh):
            with patch.object(port_coverage.coverage_links, "add_lean_references",
                              side_effect=apply_fresh):
                port_coverage._verify_fresh_lean_references(Path("."), [self.record], [])

    def test_stripped_dependency_is_rejected_and_recovers(self):
        self.record["dependencies"]["lean"]["body_references"] = []
        with self.assertRaisesRegex(ValueError, "body references differ from fresh extraction"):
            self.verify()
        self.record["dependencies"]["lean"]["body_references"] = ["A.helper"]
        self.verify()

    def test_stripped_axiom_is_rejected_and_recovers(self):
        self.record["dependencies"]["lean"]["axioms"] = []
        with self.assertRaisesRegex(ValueError, "axioms differ from fresh extraction"):
            self.verify()
        self.record["dependencies"]["lean"]["axioms"] = ["propext"]
        self.verify()


class FreshRocqEvidence(unittest.TestCase):
    def test_graph_check_link_reference_is_rejected_and_recovers(self):
        glob = port.FORMAL / "theories/GraphCheck.glob"
        if not glob.is_file():
            self.skipTest("built-tree GraphCheck.glob is not available")
        coverage = port_coverage.build_coverage(port.FORMAL)
        name = "theories/GraphCheck.validated_certified"
        record, = [item for item in coverage["correspondence"] if item["rocq"] == name]
        rows = coverage["rows"]
        with tempfile.TemporaryDirectory() as tmp:
            copied = Path(tmp) / "theories/GraphCheck.glob"
            copied.parent.mkdir(parents=True)
            shutil.copyfile(glob, copied)
            original = copied.read_text()
            link_lines = [line for line in original.splitlines()
                          if "Core0.Modular <> link thm" in line]
            self.assertEqual(len(link_lines), 1)

            def extracted():
                fresh_record = {**record, "dependencies": {"rocq": {"references": None}}}
                coverage_links.add_rocq_references(
                    port.FORMAL, Path(tmp), [fresh_record], rows)
                return fresh_record["dependencies"]["rocq"]["references"]

            actual = extracted()
            supplied = {"rocq": name, "dependencies": {"rocq": {"references": actual}}}
            copied.write_text("\n".join(line for line in original.splitlines()
                                        if line not in link_lines) + "\n")
            weakened = extracted()
            with self.assertRaisesRegex(ValueError, "Rocq references differ from fresh extraction"):
                coverage_rocq.compare_references([supplied], {name: weakened})
            copied.write_text(original)
            coverage_rocq.compare_references([supplied], {name: extracted()})

    def test_missing_compiler_is_actionable(self):
        with patch.dict(os.environ, {"ROCQ": "missing-rocq-compiler"}), \
                patch.object(coverage_rocq.shutil, "which", return_value=None):
            with self.assertRaisesRegex(ValueError, "Rocq compiler not found on PATH"):
                coverage_rocq.fresh_references(port.FORMAL, [], [])

    def test_compile_failure_is_actionable(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "_CoqProject").write_text("-Q theories Core0\ntheories/A.v\n")
            (root / "theories").mkdir()
            (root / "theories/A.v").write_text("Definition a := 0.\n")
            with patch.dict(os.environ, {"ROCQ": "rocq"}), \
                    patch.object(coverage_rocq.shutil, "which", return_value="/bin/rocq"), \
                    patch.object(port, "manifest", return_value=["theories/A.v"]), \
                    patch.object(coverage_rocq.subprocess, "run",
                                 return_value=subprocess.CompletedProcess([], 1, "", "bad source")):
                with self.assertRaisesRegex(ValueError, "fresh Rocq compile failed.*bad source"):
                    coverage_rocq.fresh_references(root, [], [])

    def test_missing_fresh_glob_is_actionable_and_rocq_on_path_is_accepted(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "_CoqProject").write_text("-Q theories Core0\ntheories/A.v\n")
            (root / "theories").mkdir()
            (root / "theories/A.v").write_text("Definition a := 0.\n")
            with patch.dict(os.environ, {"ROCQ": "rocq"}), \
                    patch.object(coverage_rocq.shutil, "which", return_value="/bin/rocq") as which, \
                    patch.object(port, "manifest", return_value=["theories/A.v"]), \
                    patch.object(coverage_rocq.subprocess, "run",
                                 return_value=subprocess.CompletedProcess([], 0, "", "")):
                with self.assertRaisesRegex(ValueError, r"did not produce \.glob files"):
                    coverage_rocq.fresh_references(root, [], [])
                which.assert_called_once_with("rocq")


class Imports(unittest.TestCase):
    def test_wrapped_require(self):
        with tempfile.TemporaryDirectory() as tmp:
            (Path(tmp) / "A.v").write_text("From Core0 Require Import B\n  Core0.C.\n")
            self.assertEqual(port_coverage._imports(Path(tmp), "A.v", "rocq"), ["B", "Core0.C"])


class Omissions(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.tree = Synthetic(self, Path(tmp.name))
        port_coverage.write_baseline(self.tree.root)

    def check(self):
        return port_coverage.check_baseline(self.tree.root)

    def assert_drift(self, message):
        with self.assertRaisesRegex(ValueError, message):
            self.check()

    def require_all(self, invalidation_target):
        path = "theories/OriginsAssumptions.v"
        members = {"origin_safety": "Origins.originSafety",
                   "invalidation_exact": invalidation_target}
        output, errors = StringIO(), StringIO()
        # The synthetic tree has no pilot report. Use its unaudited source.
        with patch.object(port, "FORMAL", self.tree.root), \
                patch.object(port, "REPORT", "theories/Origins.v"), \
                patch.dict(port.MAP, clear=True), patch.dict(port.DIRECT, clear=True), \
                patch.dict(port.GROUPS, {path: {"audited": members}}, clear=True), \
                redirect_stdout(output), redirect_stderr(errors):
            status = port.main(["--require-all", "--pending"])
            records = port.audit_records(self.tree.root, port.manifest(self.tree.root))
        self.assertEqual(errors.getvalue(), "")
        missing = [(r["source_path"], r["audit_command"], r["member"])
                   for r in records if r["status"] == "unmapped"]
        return status, missing, output.getvalue().splitlines()

    def test_require_all_rejects_one_missing_member(self):
        status, missing, lines = self.require_all(None)
        self.assertEqual(status, 1)
        self.assertEqual(missing, [
            ("theories/OriginsAssumptions.v", "audited", "invalidation_exact")])
        self.assertIn("0 mapped Print Assumptions commands including aliases, 1 pending", lines)
        self.assertIn("1 mapped audit members, 1 unmapped", lines)
        self.assertIn("theories/OriginsAssumptions.v audited", lines)

    def test_require_all_accepts_complete_mapping(self):
        status, missing, lines = self.require_all("Origins.invalidationExact")
        self.assertEqual((status, missing), (0, []))
        self.assertIn("1 mapped Print Assumptions commands including aliases, 0 pending", lines)
        self.assertIn("2 mapped audit members, 0 unmapped", lines)

    def test_stable_across_rewrite_build_products_and_commit(self):
        first = self.tree.baseline.read_bytes()
        self.tree.write("lean/Pilot/Generated.lean", "theorem generated : True := trivial\n")
        port_coverage.write_baseline(self.tree.root)
        self.assertEqual(self.tree.baseline.read_bytes(), first)
        self.assertNotIn(port_coverage.BASELINE_NAME, self.check()["files"])
        commit(self.tree.repo, "all")
        self.check()

    def test_full_map_reports_the_build_product_gap(self):
        coverage = port_coverage.build_coverage(self.tree.root)
        self.assertIn("lean/Pilot/Generated.lean",
                      [g["source_path"] for g in coverage["gaps"]])
        self.assertEqual(coverage["unreached_lean_modules"], [])

    def test_import_without_a_source(self):
        self.tree.edit("lean/Pilot.lean", "Pilot.Origins", "Pilot.Missing")
        self.assert_drift("no listed source: lean/Pilot/Missing.lean")

    def test_new_untracked_file(self):
        self.tree.write("lean/Pilot/New.lean", "theorem new : True := trivial\n")
        self.assert_drift("file added: lean/Pilot/New.lean")
        coverage = port_coverage.build_coverage(self.tree.root)
        self.assertIn("lean/Pilot/New.lean", coverage["unreached_lean_modules"])

    def test_deleted_tracked_file(self):
        self.tree.write("lean/notes.md", "n\n")
        port_coverage.write_baseline(self.tree.root)
        commit(self.tree.repo, "all")
        (self.tree.root / "lean/notes.md").unlink()
        self.assert_drift("file removed: lean/notes.md")

    def test_weakened_statement(self):
        self.tree.edit("lean/Pilot/Origins.lean", "extra : True", "extra : True ∨ False")
        self.assert_drift("file changed: lean/Pilot/Origins.lean")

    def test_unmanifested_rocq(self):
        self.tree.write("theories/Loose.v", "Definition a := 1.\n")
        self.assert_drift("unmanifested Rocq source.*Loose")

    def test_removed_and_commented_replay_roots(self):
        replay = self.tree.FILES["lean/Replay.lean"]
        for replacement in ("", "/- `Origins.extra -/"):
            with self.subTest(replacement=replacement):
                self.tree.write("lean/Replay.lean", replay.replace(
                    "`Origins.extra", replacement).replace(", ]", "]").replace(", /", " /"))
                self.assert_drift("replay root removed: Origins.extra")

    def test_audit_target_must_be_a_theorem(self):
        for new in ("axiom originSafety : True", "def originSafety : Nat := 0"):
            with self.subTest(new=new):
                text = self.tree.FILES["lean/Pilot/Origins.lean"]
                self.tree.write("lean/Pilot/Origins.lean", text.replace(
                    "theorem originSafety : True := trivial", new))
                self.assert_drift("audit target is not a theorem: Origins.originSafety")

    def test_ghost_replay_root(self):
        self.tree.edit("lean/Replay.lean", "`Origins.extra", "`Origins.ghost")
        self.assert_drift("replay root has no declaration: Origins.ghost")

    def test_ghost_audit_member(self):
        with patch.dict(port.GROUPS, {"theories/OriginsAssumptions.v": {"audited": {
                "origin_safety": "Origins.originSafety", "ghost": None}}}):
            self.tree.edit("theories/OriginsAssumptions.v", "invalidation_exact", "ghost")
            self.assert_drift("ghost audit member.*ghost")

    def test_audit_counterpart_needs_a_completed_proof(self):
        for closer in ("Admitted", "Abort"):
            with self.subTest(closer=closer):
                text = self.tree.FILES["theories/Origins.v"]
                self.tree.write("theories/Origins.v", text.replace("Qed", closer, 1))
                self.assert_drift(
                    "audit counterpart has no completed proof.*origin_safety.*" + closer)

    def test_replaced_member(self):
        self.tree.edit("theories/OriginsAssumptions.v", "invalidation_exact", "origin_other")
        self.assert_drift("audit members changed")

    def test_duplicate_lean_declaration(self):
        self.tree.edit("lean/Pilot/Origins.lean", "end Origins",
                       "theorem extra : True := trivial\nend Origins")
        self.assert_drift("duplicate Lean declaration Origins.extra")

    def test_missing_baseline(self):
        self.tree.baseline.unlink()
        self.assert_drift("missing reviewed baseline")

    def test_map_output_must_stay_outside_the_tree(self):
        with self.assertRaisesRegex(SystemExit, "outside"):
            port_coverage.main(["--root", str(self.tree.root),
                                "--output", str(self.tree.root / "map.json")])


class Retirements(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.tree = Synthetic(self, Path(tmp.name))
        repo = self.tree.repo
        self.tree.write("theories/Gone.v", "Definition gone := 1.\n")
        self.older = commit(repo, "added")
        self.tree.write("lean/notes.md", "n\n")
        self.last = commit(repo, "last")
        (self.tree.root / "theories/Gone.v").unlink()
        self.removed = commit(repo, "removed")
        self.tree.write("lean/notes.md", "later\n")
        self.later = commit(repo, "later")
        self.record = {"path": "theories/Gone.v", "last_sha": self.last,
                       "removed_in": self.removed, "replacement": "none, dead code",
                       "reviewer": "R"}

    def retired(self, *records):
        return patch.object(port_coverage, "RETIRED", list(records))

    def invalid(self):
        def change(**fields):
            return [{**self.record, **fields}]

        missing = {k: v for k, v in self.record.items() if k != "reviewer"}
        return (
            (change(reviewer=""), "empty retirement reviewer"),
            (change(reviewer="  "), "empty retirement reviewer"),
            (change(reviewer="unapproved"), "unapproved retirement"),
            (change(replacement=""), "empty retirement replacement"),
            (change(path=""), "empty retirement path"),
            ([missing], "retirement record needs exactly"),
            (change(extra="x"), "retirement record needs exactly"),
            (change(last_sha=self.last[:12]), "full commit SHA"),
            (change(removed_in="HEAD"), "full commit SHA"),
            (change(last_sha="0" * 40), "unknown retirement commit"),
            (change(last_sha=self.older), "is not a parent of"),
            (change(path="theories/Never.v"), "not present at last_sha"),
            (change(last_sha=self.removed, removed_in=self.later), "not present at last_sha"),
            (change(last_sha=self.older, removed_in=self.last), "still present at removed_in"),
            (change() + change(replacement="other"), "duplicate retirement path"),
            (change() + change(path="./theories/Gone.v"), "not a plain relative path"),
            (change(path="theories//Gone.v"), "not a plain relative path"),
            (change(path="lean/../theories/Gone.v"), "not a plain relative path"),
            (change(path="../formal/theories/Gone.v"), "not a plain relative path"),
        )

    def assert_rejected_on_write(self, records, message):
        with self.retired(*records):
            with self.assertRaisesRegex(ValueError, message):
                port_coverage.write_baseline(self.tree.root)

    def test_valid_record_is_written_and_checked(self):
        with self.retired(self.record):
            port_coverage.write_baseline(self.tree.root)
            port_coverage.check_baseline(self.tree.root)

    def test_clone_needs_the_retirement_history(self):
        with self.retired(self.record):
            port_coverage.write_baseline(self.tree.root)
            commit(self.tree.repo, "baseline")
            source = self.tree.repo.as_uri()
            with tempfile.TemporaryDirectory() as tmp:
                full, shallow = Path(tmp) / "full", Path(tmp) / "shallow"
                git(Path(tmp), "clone", "-q", "--no-local", source, str(full))
                port_coverage.check_baseline(full / "formal")
                # last_sha is the fourth commit back, so three are one short.
                git(Path(tmp), "clone", "-q", "--depth", "3", source, str(shallow))
                with self.assertRaisesRegex(ValueError, "needs full Git history"):
                    port_coverage.check_baseline(shallow / "formal")
                git(shallow, "fetch", "-q", "--deepen", "1")
                port_coverage.check_baseline(shallow / "formal")

    def test_invalid_record_at_initial_creation(self):
        for records, message in self.invalid():
            with self.subTest(message=message, records=records):
                self.assert_rejected_on_write(records, message)
                self.assertFalse(self.tree.baseline.exists())

    def test_invalid_record_at_a_later_change(self):
        with self.retired(self.record):
            port_coverage.write_baseline(self.tree.root)
        before = self.tree.baseline.read_bytes()
        for records, message in self.invalid():
            with self.subTest(message=message, records=records):
                self.assert_rejected_on_write(records, message)
                self.assertEqual(self.tree.baseline.read_bytes(), before)

    def test_removal_must_be_in_history(self):
        git(self.tree.repo, "checkout", "-q", "-b", "side", self.older)
        with self.retired(self.record):
            with self.assertRaisesRegex(ValueError, "not an ancestor of HEAD"):
                port_coverage.build_coverage(self.tree.root)

    def test_record_cannot_be_dropped(self):
        with self.retired(self.record):
            port_coverage.write_baseline(self.tree.root)
        with self.assertRaisesRegex(ValueError, "retirement record changed"):
            port_coverage.check_baseline(self.tree.root)
        self.assert_rejected_on_write([], "unapproved retirement change")

    def test_stored_baseline_cannot_repeat_a_path(self):
        with self.retired(self.record):
            port_coverage.write_baseline(self.tree.root)
            stored = json.loads(self.tree.baseline.read_text())
            stored["retired"] *= 2
            self.tree.baseline.write_text(json.dumps(stored))
            for action in (port_coverage.check_baseline, port_coverage.write_baseline):
                with self.subTest(action=action.__name__):
                    with self.assertRaisesRegex(ValueError, "duplicate retirement path"):
                        action(self.tree.root)

    def test_retired_path_cannot_be_present(self):
        self.tree.write("theories/Gone.v", "Definition gone := 1.\n")
        self.tree.edit("_CoqProject", "theories/Origins.v\n",
                       "theories/Origins.v\ntheories/Gone.v\n")
        with self.retired(self.record):
            with self.assertRaisesRegex(ValueError, "retired path is present"):
                port_coverage.build_coverage(self.tree.root)


class RealTree(unittest.TestCase):
    def test_determinism_and_record_consistency(self):
        first = port_coverage.build_coverage(port.FORMAL)
        self.assertEqual(first, port_coverage.build_coverage(port.FORMAL))
        summary, audits = first["summary"], first["audits"]
        commands = {(a["source_path"], a["audit_command"]) for a in audits}
        self.assertEqual(summary["audit_commands"], len(commands))
        self.assertEqual(summary["audit_members"], len(audits))
        for kind in ("commands", "members"):
            self.assertEqual(summary[f"audit_{kind}"],
                             summary[f"audit_{kind}_mapped"] + summary[f"audit_{kind}_unmapped"])
        self.assertEqual({r["status"] for r in first["rows"]}, {"unmapped"})
        forward = {(c["source_path"], c["member"], t)
                   for c in first["audit_claims"] for t in c["lean_targets"]}
        reverse = {(s["source_path"], s["member"], t)
                   for t, record in first["targets"].items() for s in record["sources"]}
        self.assertEqual(forward, reverse)
        self.assertNotIn(port_coverage.BASELINE_NAME, first["files"])
        self.assertNotIn("lean/Pilot/Generated.lean", first["files"])

    def test_core_safety_members_resolve(self):
        coverage = port_coverage.build_coverage(port.FORMAL)
        for n in (1, 2):
            with self.subTest(core=n):
                record, = [a for a in coverage["audits"]
                           if a["source_path"] == f"theories/Core{n}Assumptions.v"]
                self.assertEqual(
                    (record["member"], record["declaration"], record["lean_targets"]),
                    (f"core{n}_safety", f"theories/Core{n}Soundness.core{n}_safety",
                     [f"Core{n}.core{n}_safety"]))
                self.assertEqual(
                    coverage["targets"][f"Core{n}.core{n}_safety"]["source_path"],
                    f"lean/Pilot/BackfillCore{n}Soundness.lean")

    def test_finite_exact_member_resolves(self):
        audits = port_coverage.build_coverage(port.FORMAL)["audits"]
        record, = [a for a in audits if a["member"] == "Finite.exact"]
        self.assertEqual(record["declaration"], "theories/Adequacy.Finite.exact")


if __name__ == "__main__":
    unittest.main()
