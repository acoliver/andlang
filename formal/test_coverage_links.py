"""Negative controls for declaration pairs and their linked evidence.

A synthetic tree with one porting table, so each mutation has one cause.
The .glob and Lean reference files are written by hand in the formats the
real tools emit. No prover runs here.
"""
from contextlib import redirect_stderr
from copy import deepcopy
import hashlib
import io
from pathlib import Path
import sys
import tempfile
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parent))
import coverage_links
import coverage_rocq
import coverage_refs
import port
import port_coverage
from test_coverage import Synthetic

ROCQ = (
    "Inductive tree := Leaf | Node (t : tree).\n"
    "Definition pick := Leaf.\n"
    "Lemma picked : pick = Leaf.\nProof. reflexivity. Qed.\n"
)
LEAN = (
    "namespace Tree\n"
    "inductive Tree where\n  | leaf\n  | node (t : Tree)\n"
    "def pick : Tree := .leaf\n"
    "theorem picked : pick = .leaf := rfl\n"
    "theorem helper : True := trivial\n"
    "end Tree\n"
)
TABLE = "lean/BackfillTree.md"


def table(source):
    data = source.encode()
    blob = hashlib.sha1(b"blob %d\0" % len(data) + data).hexdigest()
    return (
        f"Base `{'0' * 40}`.\n\n"
        f"| `formal/theories/Tree.v` | `{blob}` | `{hashlib.sha256(data).hexdigest()}` |\n\n"
        "The only Lean-only declaration is `Tree.helper`.\n\n"
        "## Declaration map\n\n"
        "### `Core0.Tree` (3)\n\n"
        "```text\n"
        "Core0.Tree.tree -> Tree.Tree\n"
        "    constructors: Leaf=leaf Node=node\n"
        "Core0.Tree.pick -> Tree.pick\n"
        "Core0.Tree.picked -> Tree.picked\n"
        "```\n"
    )


class Paired(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        repo = Path(tmp.name) / "repo"
        repo.mkdir()
        self.tree = Synthetic(self, repo)
        self.globs = Path(tmp.name) / "globs"
        self.tree.edit("_CoqProject", "-Q theories Core0\n",
                       "-Q theories Core0\ntheories/Tree.v\n")
        self.tree.edit("lean/Pilot.lean", "import Pilot.Origins\n",
                       "import Pilot.Origins\nimport Pilot.Tree\n")
        self.tree.edit("lean/Replay.lean", "`Origins.extra",
                       "`Origins.extra, `Tree.picked, `Tree.helper")
        self.tree.write("theories/Tree.v", ROCQ)
        self.tree.write("lean/Pilot/Tree.lean", LEAN)
        self.tree.write(TABLE, table(ROCQ))

    def build(self, **evidence):
        return port_coverage.build_coverage(self.tree.root, **evidence)

    def assert_rejected(self, message, **evidence):
        with self.assertRaisesRegex(ValueError, message):
            self.build(**evidence)

    def records(self, **evidence):
        return {r["rocq"].split(".")[-1]: r
                for r in self.build(**evidence)["correspondence"]}

    def glob(self, digest=None, source=ROCQ):
        at = source.index("pick = Leaf")
        path = self.globs / "theories/Tree.glob"
        path.parent.mkdir(parents=True, exist_ok=True)
        declarations = (
            (source.index("Inductive tree"), "tree", "ind"),
            (source.index("Definition pick"), "pick", "def"),
            (source.index("Lemma picked"), "picked", "thm"),
        )
        path.write_text(
            f"DIGEST {digest or hashlib.md5(source.encode()).hexdigest()}\n"
            "FCore0.Tree\n"
            + "".join(f"{kind} {offset}:{offset + len(name)} <> {name}\n"
                     for offset, name, kind in declarations)
            + f"R{at}:{at + 3} Core0.Tree <> pick def\n"
            + f"R{at + 7}:{at + 10} Core0.Tree <> Leaf constr\n"
            + f"R{at}:{at + 3} Corelib.Init.Logic <> eq ind\n")
        return self.globs

    def lean_refs(self, axioms=()):
        def constant(name, types=(), values=(), parent=None):
            return {"name": name, "module": "Pilot.Tree", "internal": False,
                    "parent": parent, "type": list(types), "value": list(values),
                    "axioms": list(axioms)}
        files = ("lean/Pilot/Tree.lean", "lean/lakefile.lean", "lean/lean-toolchain")
        return {
            "sources": {p: port_coverage.sha256((self.tree.root / p).read_bytes())
                        for p in files},
            "constants": [
                constant("Tree.Tree", ["Tree.Tree"]),
                constant("Tree.Tree.leaf", ["Tree.Tree"], parent="Tree.Tree"),
                constant("Tree.pick", ["Tree.Tree"], ["Tree.Tree.leaf"]),
                constant("Tree.picked", ["Tree.pick", "Tree.Tree.leaf", "Eq"],
                         ["Tree.pick.match_1"]),
                constant("Tree.pick.match_1", values=["Tree.helper"]),
                constant("Tree.helper"),
            ],
        }

    def test_pairs_reverse_records_and_totals(self):
        coverage = self.build()
        records = self.records()
        self.assertEqual(sorted(records), ["pick", "picked", "tree"])
        self.assertEqual(records["picked"]["status"], "paired-replay-listed")
        self.assertEqual(records["picked"]["category"], "translated-statement")
        self.assertEqual(records["pick"]["status"], "paired-imported")
        self.assertEqual(coverage["lean_targets"]["Tree.picked"]["rocq"],
                         ["theories/Tree.picked"])
        self.assertEqual(coverage["targets"]["Tree.picked"]["declarations"],
                         ["theories/Tree.picked"])
        self.assertEqual(coverage["lean_targets"]["Tree.helper"]["lean_only_in"], TABLE)
        self.assertEqual(coverage["modules"]["theories/Tree.v"]["status"],
                         {"paired-imported": 2, "paired-replay-listed": 1})
        self.assertEqual(coverage["modules"]["lean/Pilot/Tree.lean"]["status"],
                         {"paired-target": 3, "lean-only": 1})
        self.assertEqual(coverage["summary"]["paired_declarations"], 3)
        self.assertEqual(coverage["summary"]["replay_roots_without_mapping_lean_only"], 1)
        self.assertEqual(coverage["summary"]["replay_roots_without_mapping_unclassified"], 1)
        self.assertEqual(coverage["summary"]["replay_roots_without_any_mapping"], 1)

    def test_paired_theorem_requires_an_imported_replay_root(self):
        port_coverage.write_baseline(self.tree.root)
        self.tree.edit("lean/Replay.lean", ", `Tree.picked, `Tree.helper", ", `Tree.helper")
        message = "paired theorem Tree.picked is not a required imported replay root"
        self.assert_rejected(message)
        for action in (port_coverage.check_baseline, port_coverage.write_baseline):
            with self.subTest(action=action.__name__), self.assertRaisesRegex(ValueError, message):
                action(self.tree.root)

    def test_references_are_unknown_without_evidence(self):
        dependencies = self.records()["picked"]["dependencies"]
        self.assertEqual(dependencies["lean"]["imports"], [])
        self.assertIsNone(dependencies["rocq"]["references"])
        self.assertIsNone(dependencies["lean"]["body_references"])
        self.assertIsNone(dependencies["lean"]["axioms"])
        self.assertIn("lean declaration references are unknown",
                      self.records()["picked"]["limitations"])

    def test_unimported_paired_theorem_is_rejected(self):
        self.tree.edit("lean/Pilot.lean", "import Pilot.Tree\n", "")
        self.tree.edit("lean/Replay.lean", ", `Tree.picked, `Tree.helper", "")
        self.assert_rejected("paired theorem Tree.picked is not a required imported replay root")

    def test_mapping_omission(self):
        self.tree.edit(TABLE, "Core0.Tree.pick -> Tree.pick\n", "")
        self.assert_rejected("heading says 3, lists 2")
        self.tree.edit(TABLE, "(3)", "(2)")
        self.assert_rejected("unpaired Rocq declaration theories/Tree.pick$")

    def test_new_declaration_on_either_side(self):
        self.tree.write("lean/Pilot/Tree.lean",
                        LEAN.replace("end Tree", "def stray := 0\nend Tree"))
        self.assert_rejected("unclassified Lean declaration: Tree.stray")
        self.tree.write("lean/Pilot/Tree.lean", LEAN)
        source = ROCQ + "Definition more := Leaf.\n"
        self.tree.write("theories/Tree.v", source)
        self.tree.write(TABLE, table(source))
        self.assert_rejected("unpaired Rocq declaration theories/Tree.more")

    def test_indented_public_declaration_in_a_paired_module(self):
        for added in (
                "  theorem stray : True := trivial\n",
                "  @[simp] theorem stray : True := trivial\n",
                "  @[simp]\n  def stray := 0\n",
                "  set_option autoImplicit false in def stray := 0\n",
                "/- note -/ def stray := 0\n",
                "section\n    lemma stray : True := trivial\nend\n"):
            with self.subTest(added=added):
                self.tree.write("lean/Pilot/Tree.lean",
                                LEAN.replace("end Tree", added + "end Tree"))
                self.assert_rejected(
                    r"unindexed public Lean declaration in a paired module: "
                    r"lean/Pilot/Tree\.lean:")

    def test_indented_text_that_needs_no_classification(self):
        for added in (
                "  private theorem stray : True := trivial\n",
                "/- prose\n  theorem ghost : False\n-/\n",
                "-- note\n  -- theorem ghost : False\n",
                'private def note := "\n  theorem ghost : False\n"\n'):
            with self.subTest(added=added):
                self.tree.write("lean/Pilot/Tree.lean",
                                LEAN.replace("end Tree", added + "end Tree"))
                self.assertEqual(sorted(self.records()), ["pick", "picked", "tree"])

    def test_indented_declaration_outside_paired_modules_is_a_gap(self):
        self.tree.edit("lean/Pilot/Machine.lean", "def machine : Nat := 0\n",
                       "def machine : Nat := 0\n  def stray := 0\n")
        self.assertIn("lean/Pilot/Machine.lean", [
            g["source_path"] for g in self.build()["gaps"] if g.get("public_declaration")])

    def test_unfinished_theorem_is_not_a_counterpart(self):
        for closer in ("Admitted", "Abort"):
            with self.subTest(closer=closer):
                source = ROCQ.replace("Qed", closer)
                self.tree.write("theories/Tree.v", source)
                self.tree.write(TABLE, table(source))
                self.assert_rejected(
                    f"Core0.Tree.picked has no completed proof: {closer}")

    def test_conjunct_only_module_requires_full_classification(self):
        self.tree.write("lean/Pilot/Parts.lean",
                        "theorem firstPart : True := trivial\n"
                        "theorem secondPart : True := trivial\n")
        self.tree.edit("lean/Pilot.lean", "import Pilot.Tree\n",
                       "import Pilot.Tree\nimport Pilot.Parts\n")
        self.tree.edit(TABLE, "`Tree.helper`", "`Tree.helper`, `firstPart`")
        self.assert_rejected("unclassified Lean declaration: secondPart")
        self.tree.edit(TABLE, "`firstPart`", "`firstPart`, `secondPart`")
        self.assertEqual(self.build()["lean_targets"]["secondPart"]["lean_only_in"], TABLE)

    def test_audit_cannot_target_a_lean_only_declaration(self):
        path = "theories/OriginsAssumptions.v"
        group = {**port.GROUPS[path]["audited"], "origin_safety": "Tree.helper"}
        with patch.dict(port.GROUPS, {path: {"audited": group}}):
            self.assert_rejected("audit target is listed as Lean-only.*Tree.helper")

    def test_generator_label_cannot_be_applied_to_manual_pair(self):
        self.tree.edit(TABLE, "-> Tree.pick\n", "-> Tree.pick [emitLoans]\n")
        self.assert_rejected("unexpected emitLoans label")

    def test_dangling_names(self):
        for old, new, message in (
                ("-> Tree.pick\n", "-> Tree.ghost\n", "dangling Lean name Tree.ghost"),
                ("Tree.pick ->", "Tree.ghost ->", "dangling Rocq name Core0.Tree.ghost"),
                ("Node=node", "Node=ghost", "dangling constructors name ghost"),
                ("`Tree.helper`", "`Tree.ghost`", "dangling Lean-only name Tree.ghost"),
                ("theories/Tree.v", "theories/Gone.v", "dangling source theories/Gone.v"),
                ("-> Tree.picked", "-> Tree.pick", "Lemma paired with def"),
                ("`Tree.helper`", "`Tree.pick`", "both paired and Lean-only")):
            with self.subTest(message=message):
                self.tree.write(TABLE, table(ROCQ).replace(old, new))
                self.assert_rejected(message)

    def test_incompatible_kinds(self):
        for old, new, message in (
                ("def pick : Tree := .leaf", "axiom pick : Tree", "Definition paired with axiom"),
                ("def pick : Tree := .leaf", "theorem pick : True := trivial",
                 "Definition paired with theorem"),
                ("inductive Tree where\n  | leaf\n  | node (t : Tree)\n", "def Tree := Nat\n",
                 "Inductive paired with def")):
            with self.subTest(message=message):
                self.tree.write("lean/Pilot/Tree.lean", LEAN.replace(old, new))
                self.assert_rejected(message)

    def test_lean_target_is_paired_once(self):
        source = ROCQ + "Definition again := Leaf.\n"
        self.tree.write("theories/Tree.v", source)
        self.tree.write(TABLE, table(source).replace("(3)", "(4)").replace(
            "picked -> Tree.picked\n",
            "picked -> Tree.picked\nCore0.Tree.again -> Tree.pick\n"))
        self.assert_rejected("Tree.pick is paired twice")

    def test_constructor_sets_are_exact_and_unique(self):
        listed = "Leaf=leaf Node=node"
        for new, message in (
                ("Leaf=leaf", "unlisted constructors name Node"),
                (listed + " Leaf=leaf", "repeated constructors name Leaf"),
                ("Leaf=leaf Node=leaf", "repeated constructors name leaf"),
                (listed + "\n    constructors: " + listed, "repeated constructors list"),
                (listed + "\n    fields: t=t", "dangling fields name t")):
            with self.subTest(members=new):
                self.tree.write(TABLE, table(ROCQ).replace(listed, new))
                self.assert_rejected(message)
        self.tree.write(TABLE, table(ROCQ).replace("    constructors: " + listed + "\n", ""))
        self.assert_rejected("unlisted constructors name Leaf")
        self.tree.write(TABLE, table(ROCQ))
        self.tree.write("lean/Pilot/Tree.lean", LEAN.replace("  | leaf\n", "  | leaf | stump\n"))
        self.assert_rejected("unlisted constructors name stump")
        self.tree.write("lean/Pilot/Tree.lean", LEAN)
        self.tree.write(TABLE, table(ROCQ).replace(
            "Core0.Tree.pick -> Tree.pick\n",
            "Core0.Tree.pick -> Tree.pick\n    constructors: Leaf=leaf\n"))
        self.assert_rejected("Definition takes no member list")

    def record(self, rocq="Record box := Box { width : nat; height : nat }.",
               lean="structure Box where\n  width : Nat\n  height : Nat\n",
               members="    constructors: Box=mk\n    fields: width=width height=height\n"):
        source = ROCQ + rocq + "\n"
        self.tree.write("theories/Tree.v", source)
        self.tree.write("lean/Pilot/Tree.lean", LEAN.replace("end Tree", lean + "end Tree"))
        self.tree.write(TABLE, table(source).replace("(3)", "(4)").replace(
            "picked -> Tree.picked\n",
            "picked -> Tree.picked\nCore0.Tree.box -> Tree.Box\n" + members))

    def test_record_fields_are_exact_and_unique(self):
        self.record()
        self.assertIn("box", self.records())
        for options, message in (
                ({"members": "    constructors: Box=mk\n    fields: width=width\n"},
                 "unlisted fields name height"),
                ({"members": "    fields: width=width height=height\n"},
                 "unlisted constructors name Box"),
                ({"members": "    constructors: Box=mk\n    fields: width=width height=width\n"},
                 "repeated fields name width"),
                ({"lean": "structure Box where\n  width : Nat\n  height : Nat\n  depth : Nat\n"},
                 "unlisted fields name depth"),
                ({"lean": "structure Box where\n  make ::\n  width : Nat\n  height : Nat\n"},
                 "dangling constructors name mk"),
                ({"rocq": "Record box := Box { width : nat; height : nat; depth : nat }."},
                 "unlisted fields name depth")):
            with self.subTest(message=message, options=options):
                self.record(**options)
                self.assert_rejected(message)

    def test_unnamed_record_constructor_needs_no_entry(self):
        self.record(rocq="Record box := { width : nat; height : nat }.",
                    members="    fields: width=width height=height\n")
        self.assertIn("box", self.records())

    def test_unsupported_member_syntax_is_refused(self):
        head = "structure Box where\n"
        for lean in (head + "  (width height : Nat)\n",
                     "structure Box extends Nat where\n  width : Nat\n  height : Nat\n",
                     head + "  width : Nat\n    height : Nat\n",
                     head + "  @[simp] width : Nat\n  height : Nat\n"):
            with self.subTest(lean=lean):
                self.record(lean=lean)
                self.assert_rejected("unsupported member syntax")
        self.record(rocq="Class box := width : nat.", lean="class Box where\n  width : Nat\n")
        self.assert_rejected("unsupported member syntax")
        self.tree.write("theories/Tree.v", ROCQ)
        self.tree.write(TABLE, table(ROCQ))
        for new in ("inductive Tree where\n  leaf : Tree\n  | node (t : Tree)\n",
                    "inductive Tree : match 0 with | _ => Type where\n  | leaf\n"
                    "  | node (t : Tree)\n",
                    "inductive Tree where\n  | leaf : match 0 with\n    | node => Tree\n"):
            with self.subTest(lean=new):
                self.tree.write("lean/Pilot/Tree.lean", LEAN.replace(
                    "inductive Tree where\n  | leaf\n  | node (t : Tree)\n", new))
                self.assert_rejected("unsupported member syntax")

    def test_stale_source(self):
        self.tree.edit("theories/Tree.v", "pick = Leaf", "Leaf = Leaf")
        self.assert_rejected("stale mapping table lean/BackfillTree.md: theories/Tree.v")

    def test_mutual_members_can_be_paired(self):
        block = ("mutual\n  inductive Tree where\n    | leaf\n    | node (t : Tree)\n"
                 "  inductive Other where\n    | one\nend\n")
        text = LEAN.replace("inductive Tree where\n  | leaf\n  | node (t : Tree)\n", block)
        self.tree.write("lean/Pilot/Tree.lean", text)
        self.assert_rejected("unclassified Lean declaration: Tree.Other")
        self.tree.edit(TABLE, "`Tree.helper`", "`Tree.helper` and `Tree.Other`")
        self.assertEqual(self.records()["tree"]["target"]["line"], 3)

    def test_universe_in_is_not_an_ambient_premise(self):
        self.tree.write("lean/Pilot/Tree.lean", LEAN.replace(
            "def pick", "universe u in\ntheorem wide : True := trivial\ndef pick").replace(
            "end Tree", "end Tree\n"))
        self.tree.edit(TABLE, "`Tree.helper`", "`Tree.helper` and `Tree.wide`")
        self.assertEqual(self.records()["pick"]["premises"]["lean"], [])

    def test_table_without_a_map_is_a_gap(self):
        self.tree.write("lean/BackfillOther.md", "# prose only\n")
        gaps = self.build()["gaps"]
        self.assertIn("lean/BackfillOther.md", [g["source_path"] for g in gaps])

    def test_baseline_reports_changed_and_dropped_pairs(self):
        port_coverage.write_baseline(self.tree.root)
        self.tree.edit("lean/Pilot/Tree.lean", "pick = .leaf := rfl", "True := trivial")
        with self.assertRaisesRegex(ValueError, "correspondence changed: theories/Tree.picked"):
            port_coverage.check_baseline(self.tree.root)
        (self.tree.root / TABLE).unlink()
        with self.assertRaisesRegex(ValueError, "correspondence removed: theories/Tree.pick"):
            port_coverage.check_baseline(self.tree.root)

    def test_rocq_references(self):
        records = self.records(rocq_globs=self.glob())
        self.assertIsNone(records["picked"]["dependencies"]["lean"]["body_references"])
        self.assertEqual(records["picked"]["dependencies"]["rocq"]["references"],
                         ["theories/Tree.Leaf", "theories/Tree.pick"])
        self.assertEqual(records["pick"]["dependencies"]["rocq"]["references"], [])

    def test_crlf_constructor_and_proof_offsets(self):
        source = "(* heading *)\r\n" * 40 + ROCQ.replace("\n", "\r\n")
        self.tree.write("theories/Tree.v", source)
        self.tree.write(TABLE, table(source))
        records = self.records(rocq_globs=self.glob(source=source))
        self.assertEqual(records["tree"]["source"]["byte_name"], source.index("tree"))
        self.assertIn("theories/Tree.pick", records["picked"]["dependencies"]["rocq"]["references"])

    def test_stale_and_missing_glob(self):
        self.assert_rejected("stale Rocq glob", rocq_globs=self.glob("0" * 32))
        self.assert_rejected("no .glob for any paired source",
                             rocq_globs=self.globs / "absent")
    def test_truncated_glob_is_rejected(self):
        globs = self.glob()
        path = globs / "theories/Tree.glob"
        path.write_text("\n".join(line for line in path.read_text().splitlines()
                                   if not line.endswith(" picked")) + "\n")
        self.assert_rejected("incomplete Rocq glob:.*theories/Tree.picked", rocq_globs=globs)

    def test_reference_free_source_needs_no_invented_edges(self):
        globs = self.glob()
        path = globs / "theories/Tree.glob"
        path.write_text("\n".join(line for line in path.read_text().splitlines()
                                   if not line.startswith("R")) + "\n")
        self.assertEqual(self.records(rocq_globs=globs)["picked"]["dependencies"]["rocq"][
            "references"], [])

    def test_local_binders_are_not_dependencies(self):
        globs = self.glob()
        path = globs / "theories/Tree.glob"
        path.write_text(path.read_text() +
                        "R" + str(ROCQ.index("picked")) + ":" +
                        str(ROCQ.index("picked") + 2) + " Core0.Tree <> local var\n")
        picked = self.records(rocq_globs=globs)["picked"]["dependencies"]["rocq"]["references"]
        self.assertNotIn("theories/Tree.local", picked)

    def test_digest_only_glob_is_rejected(self):
        globs = self.glob()
        path = globs / "theories/Tree.glob"
        path.write_text(path.read_text().splitlines()[0] + "\n")
        self.assert_rejected(
            "incomplete Rocq glob:.*(?:lacks declaration record|no meaningful reference records)",
            rocq_globs=globs)

    def test_wrong_module_glob_declaration_is_rejected(self):
        globs = self.glob()
        path = globs / "theories/Tree.glob"
        path.write_text(path.read_text().replace(
            "<> picked", "Other picked"))
        self.assert_rejected("incomplete Rocq glob:.*theories/Tree.picked", rocq_globs=globs)

    def test_complete_real_format_glob_recovers_after_rejection(self):
        globs = self.glob()
        self.assertEqual(self.records(rocq_globs=globs)["picked"]["dependencies"]["rocq"][
            "reference_evidence"].split(":")[0], "rocq .glob")

    def test_lean_references(self):
        records = self.records(lean_refs=self.lean_refs())
        lean = records["picked"]["dependencies"]["lean"]
        self.assertEqual(lean["statement_references"], ["Tree.Tree", "Tree.pick"])
        self.assertEqual(lean["body_references"], ["Tree.helper"])
        self.assertEqual(lean["axioms"], [])

    def test_import_only_glob_requires_references_and_recovers(self):
        source = "Require Import Logic.\n" + ROCQ
        self.tree.write("theories/Tree.v", source)
        self.tree.write(TABLE, table(source))
        globs = self.glob(source=source)
        records = self.records(rocq_globs=globs)
        self.assertEqual(records["picked"]["dependencies"]["rocq"]["reference_evidence"].split(":")[0],
                         "rocq .glob")

        path = globs / "theories/Tree.glob"
        original = path.read_text()
        path.write_text("\n".join(line for line in original.splitlines()
                                   if not line.startswith("R")) + "\n")
        self.assert_rejected("no meaningful reference records", rocq_globs=globs)

        path.write_text(original)
        self.assertEqual(self.records(rocq_globs=globs)["picked"]["dependencies"]["rocq"][
            "reference_evidence"].split(":")[0], "rocq .glob")

    def test_missing_glob_removal_and_recovery(self):
        globs = self.glob()
        path = globs / "theories/Tree.glob"
        original = path.read_text()
        path.unlink()
        self.assert_rejected(r"no \.glob for any paired source", rocq_globs=globs)
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(original)
        self.assertEqual(self.records(rocq_globs=globs)["picked"]["dependencies"]["rocq"][
            "reference_evidence"].split(":")[0], "rocq .glob")

    def test_linked_verification_requires_a_glob_for_every_pair(self):
        with self.assertRaisesRegex(ValueError, r"no \.glob for any paired source"):
            self.build(rocq_globs=self.globs, lean_refs=self.lean_refs(), require_linked=True)

    def test_linked_verification_requires_lean_references_for_every_pair(self):
        evidence = self.lean_refs()
        evidence["constants"] = [c for c in evidence["constants"] if c["name"] != "Tree.picked"]
        with self.assertRaisesRegex(ValueError, "Lean references lack target Tree.picked"):
            self.build(rocq_globs=self.glob(), lean_refs=evidence, require_linked=True)

    def linked_rocq_fixture(self, globs):
        coverage = self.build(rocq_globs=globs)
        return {record["rocq"]: record["dependencies"]["rocq"]["references"]
                for record in coverage["correspondence"]}

    def test_linked_verification_succeeds_after_both_references_are_present(self):
        globs = self.glob()
        rocq_fresh = self.linked_rocq_fixture(globs)
        lean_fresh = self.lean_refs()
        with patch.object(coverage_rocq, "fresh_references", return_value=rocq_fresh) as rocq_call, \
                patch.object(coverage_refs, "generate", return_value=lean_fresh) as lean_call:
            coverage = self.build(rocq_globs=globs, lean_refs=self.lean_refs(), require_linked=True)
        rocq_call.assert_called_once()
        lean_call.assert_called_once_with(self.tree.root)
        self.assertEqual(coverage["summary"]["paired_declarations"], 3)
        self.assertTrue(all(
            pair["dependencies"][language]["reference_evidence"] != "unknown"
            for pair in coverage["correspondence"]
            for language in ("rocq", "lean")))

    def test_linked_verification_rejects_one_lost_dependency_and_recovers(self):
        globs = self.glob()
        path = globs / "theories/Tree.glob"
        original = path.read_text()
        stale_rocq = self.linked_rocq_fixture(globs)
        lost_line = next(line for line in original.splitlines()
                         if line.startswith("R") and line.endswith(" Leaf constr"))
        path.write_text("\n".join(line for line in original.splitlines() if line != lost_line) + "\n")
        lean_fresh = self.lean_refs()
        with patch.object(coverage_rocq, "fresh_references", return_value=stale_rocq), \
                patch.object(coverage_refs, "generate", return_value=lean_fresh):
            with self.assertRaisesRegex(ValueError, "Rocq references differ from fresh extraction"):
                self.build(rocq_globs=globs, lean_refs=self.lean_refs(), require_linked=True)

        path.write_text(original)
        recovered_rocq = self.linked_rocq_fixture(globs)
        recovered_lean = self.lean_refs()
        with patch.object(coverage_rocq, "fresh_references", return_value=recovered_rocq) as rocq_call, \
                patch.object(coverage_refs, "generate", return_value=recovered_lean) as lean_call:
            coverage = self.build(rocq_globs=globs, lean_refs=self.lean_refs(), require_linked=True)
        rocq_call.assert_called_once()
        lean_call.assert_called_once_with(self.tree.root)
        self.assertEqual(coverage["summary"]["paired_declarations"], 3)

    def test_diagnostic_mode_keeps_partial_evidence(self):
        records = self.records(rocq_globs=self.glob())
        self.assertEqual(records["picked"]["dependencies"]["rocq"]["reference_evidence"].split(":")[0],
                         "rocq .glob")
        self.assertIsNone(records["picked"]["dependencies"]["lean"]["statement_references"])
        self.assertEqual(records["picked"]["dependencies"]["lean"]["reference_evidence"], "unknown")

    def test_missing_transitive_lean_dependency_hash(self):
        self.tree.edit("lean/Pilot/Tree.lean", "namespace Tree", "import Pilot.Origins\nnamespace Tree")
        evidence = self.lean_refs()
        self.assertTrue((self.tree.root / "lean/Pilot/Origins.lean").is_file())
        with self.assertRaisesRegex(ValueError, "Lean references lack source hash: lean/Pilot/Origins.lean"):
            self.records(lean_refs=evidence)

    def test_stale_lean_references(self):
        evidence = self.lean_refs()
        self.tree.edit("lean/Pilot/Tree.lean", "True := trivial", "True := .intro")
        self.assert_rejected("stale Lean references", lean_refs=evidence)

    def test_dangling_lean_reference_target(self):
        evidence = self.lean_refs()
        evidence["constants"] = evidence["constants"][:-3]
        self.assert_rejected("Lean references lack target Tree.picked", lean_refs=evidence)

    def test_generator_rejects_missing_project_import(self):
        self.tree.edit("lean/Pilot/Tree.lean", "namespace Tree", "import Pilot.Generated\nnamespace Tree")
        with self.assertRaisesRegex(ValueError, "missing Lean dependency source: lean/Pilot/Generated.lean"):
            coverage_refs._dependency_sources(self.tree.root, ["lean/Pilot/Tree.lean"])

    def test_missing_generated_sources_reject_reference_evidence(self):
        evidence = self.lean_refs()
        for rel in ("lean/Pilot/Generated.lean", "lean/Pilot/Observed.lean"):
            evidence["sources"][rel] = "0" * 64
        with self.assertRaisesRegex(ValueError, "missing Lean dependency source:.*Generated.lean"):
            self.records(lean_refs=evidence)

    def test_external_lexer_digest_is_checked_by_baseline(self):
        external = self.tree.root.parent / "compiler/src/lexer.and"
        external.parent.mkdir(parents=True)
        external.write_text("lexer input\n")
        digest = port_coverage.sha256(external.read_bytes())
        with patch.dict(port_coverage.EXTERNAL_INPUTS, {"compiler/src/lexer.and": digest}):
            port_coverage.write_baseline(self.tree.root)
            port_coverage.check_baseline(self.tree.root)
            external.write_text("changed lexer input\n")
            for action in (port_coverage.check_baseline, port_coverage.write_baseline):
                with self.subTest(action=action.__name__):
                    with self.assertRaisesRegex(ValueError, "external input changed: compiler/src/lexer.and"):
                        action(self.tree.root)
            external.unlink()
            for action in (port_coverage.check_baseline, port_coverage.write_baseline):
                with self.subTest(action=action.__name__):
                    with self.assertRaisesRegex(ValueError, "external input missing: compiler/src/lexer.and"):
                        action(self.tree.root)

    def test_forbidden_axiom(self):
        self.assert_rejected("unapproved axiom under .*sorryAx",
                             lean_refs=self.lean_refs(["sorryAx"]))

    def test_evidence_cannot_enter_the_baseline(self):
        errors = io.StringIO()
        with redirect_stderr(errors), self.assertRaises(SystemExit):
            port_coverage.main(["--root", str(self.tree.root), "--check",
                                "--rocq-globs", str(self.globs)])
        self.assertIn("applies only to the printed map", errors.getvalue())


class ExitContracts(unittest.TestCase):
    def test_exit_contracts_keep_the_original_audits(self):
        coverage = port_coverage.build_coverage(port.FORMAL)
        routes = [r for r in coverage["correspondence"] if "lifted" in r]
        self.assertEqual(len(routes), 11)
        self.assertEqual(len({r["rocq"] for r in routes}), 11)
        for row in routes:
            self.assertEqual(row["source"]["source_path"], "theories/Exit.v")
            self.assertEqual(row["source"]["section_path"], ["Route"])
            previous = row["target"]["name"]
            for role in ("lifted", "consumer"):
                link = row[role]
                self.assertEqual(link["requires_body_reference"], previous)
                previous = link["target"]["name"]
                self.assertEqual(coverage["lean_targets"][previous]["rocq"], [row["rocq"]])
                self.assertEqual(coverage["targets"][previous]["declarations"], [row["rocq"]])
                self.assertFalse(coverage["targets"][previous]["sources"])
                self.assertIsNone(link["dependencies"]["lean"]["body_consumers"])
        self.assertEqual(sum(bool(coverage["targets"][r["target"]["name"]]["sources"])
                             for r in routes), 4)

    def test_exit_rejects_missing_or_narrowed_lifted_contract(self):
        root = port.FORMAL
        source = "theories/Exit.v"
        rows, _ = port_coverage.rocq_declarations((root / source).read_text(), source)
        table = "lean/BackfillExit.md"
        roots = port.replay_roots(root)
        lean = []
        for module in ("Exit", "BackfillExit", "BackfillExitSort", "BackfillExitContracts"):
            path = f"lean/Pilot/{module}.lean"
            lean.extend(port_coverage.lean_declarations((root / path).read_text(), path)[0])

        def link(entries):
            return coverage_links.correspond(root, [table], [source], rows, entries, [], roots, [])

        name = "Core0.Exit.Lifted.exitSafety"
        with self.assertRaisesRegex(ValueError, "missing lifted theorem " + name):
            link([r for r in lean if r["qualified_name"] != name])
        path = "lean/Pilot/BackfillExitSort.lean"
        text = (root / path).read_text().replace("variable {A : Sort u}", "variable {A : Type u}")
        narrowed, _ = port_coverage.lean_declarations(text, path)
        with self.assertRaisesRegex(ValueError, "requires A : Sort u"):
            link([r for r in lean if r["source_path"] != path] + narrowed)
        records, _, _ = link(lean)
        self.assertEqual(len(records), 34)

        row = next(r for r in records if r["rocq"] == "theories/Exit.exit_safety")
        coverage_links.add_imports([row], lambda p, lang: port_coverage._imports(root, p, lang))
        path = row["consumer"]["target"]["source_path"]
        paths = coverage_refs._dependency_sources(root, [path])
        constants = []
        for entry in coverage_links.lean_links([row]):
            target = entry["target"]
            module = target["source_path"][5:-5].replace("/", ".")
            constants.append({"name": target["name"], "module": module, "type": [],
                              "value": [], "axioms": [], "parent": None, "internal": False})
        direct, lifted, consumer = constants
        lifted["value"] = [direct["name"]]
        consumer["type"] = [lifted["name"]]
        refs = {"sources": {p: port_coverage.sha256((root / p).read_bytes()) for p in paths},
                "constants": constants}
        with self.assertRaisesRegex(ValueError, "must use .*Lifted.exitSafety in its proof body"):
            coverage_links.add_lean_references(root, refs, [row], lean)
        consumer["value"] = [lifted["name"]]
        coverage_links.add_lean_references(root, refs, [row], lean)
        self.assertEqual(row["lifted"]["dependencies"]["lean"]["body_consumers"],
                         [consumer["name"]])


class RealTables(unittest.TestCase):
    @unittest.skipUnless((port.FORMAL / "theories/GraphView.glob").is_file(),
                         "requires post-build Rocq .glob artifacts")
    def test_view_references_follow_section_and_glob_position(self):
        coverage = port_coverage.build_coverage(port.FORMAL)
        prefix = "theories/GraphView."
        pairs = {r["rocq"][len(prefix):]: r for r in coverage["correspondence"]
                 if r["rocq"].startswith(prefix)}
        path = Path("theories/GraphView.glob")
        original = (port.FORMAL / path).read_text()
        with tempfile.TemporaryDirectory() as tmp:
            globs = Path(tmp)
            (globs / path).parent.mkdir()

            def link(text):
                (globs / path).write_text(text)
                coverage_links.add_rocq_references(port.FORMAL, globs, pairs.values(),
                                                  coverage["rows"])

            alias = "abbrev 18236:18237 <> FR"
            self.assertEqual(original.count(alias), 1)
            for bad in ("", alias + "\n" + alias, "abbrev 12879:12880 <> FR",
                        alias + "\nabbrev 18288:18289 <> FR"):
                with self.subTest(bad=bad), self.assertRaisesRegex(ValueError, "abbreviation"):
                    link(original.replace(alias, bad))
            link(original)
            first = {prefix + n for n in ("FR", "I", "C")}
            second = {n + "#2" for n in first}
            for name, expected in (("inv6", first), ("call_reserve", second),
                                   ("frame6_stable", second)):
                refs = pairs[name]["dependencies"]["rocq"]["references"]
                self.assertEqual(set(refs) & (first | second), expected, name)

    def test_pilot_audits_have_distinct_whole_claims(self):
        coverage = port_coverage.build_coverage(port.FORMAL)
        pairs = {r["rocq"]: r for r in coverage["correspondence"]}
        claims = [c for c in coverage["audit_claims"] if c["source_path"].startswith("pilot/")]
        owners = {}
        for claim in claims:
            declaration = claim["declaration"]
            target, = claim["lean_targets"]
            self.assertEqual(owners.setdefault(target, declaration), declaration)
            self.assertEqual(pairs[declaration]["target"]["name"], target)
            self.assertEqual(pairs[declaration]["status"], "paired-replay-listed")
        self.assertEqual(len(owners), 13)
        components = {"Pilot." + name for name in (
            "bodyAll bodyExact clauseAll exactClause determination ensuresOnReturn".split())}
        self.assertTrue(components.isdisjoint(owners))
        self.assertTrue(components <= set(port.replay_roots(port.FORMAL)))
        for part in ("body", "predicate", "adequate", "ensures", "evidence"):
            target = "Pilot.Historical.byteIs" + part.title()
            self.assertEqual(owners[target], "pilot/ByteIsProof.byte_is_" + part)
        pilot = {r["qualified_name"] for r in coverage["rows"] if r["source_path"].startswith("pilot/")}
        self.assertEqual(pilot, {name for name in pairs if name.startswith("pilot/")})
        for name in pilot:
            pair = pairs[name]
            if name.startswith("pilot/ReportAssumptions."):
                self.assertEqual(pair["category"], "definition-port")
                self.assertNotIn(pair["target"]["name"], owners)
            if pair["category"] == "translated-statement":
                self.assertEqual(pair["status"], "paired-replay-listed", name)

    def test_payload_and_family_domain_limits_are_grouped(self):
        coverage = port_coverage.build_coverage(port.FORMAL)
        pairs = {pair["target"]["name"]: pair for pair in coverage["correspondence"]}
        list_helpers = (
            "Core1.nthShift", "Core1.relatedApp", "Core1.replaceLocalShift", "Core1.replaceLocalSame",
            "Core0.GraphCheck.inCombineLeft", "Core0.GraphCall.somes", "Core0.GraphCall.somesMap",
            "Core0.GraphCall.somesNth", "Core0.GraphForward.somesIndex", "Core0.GraphForward.somesIn",
            "Core0.GraphRegion.listEqb", "Core0.GraphRegion.listEqbSpec",
            "Core0.GraphNested.inSomes", "Pilot.Memory.replaceLocal", "Pilot.Memory.relatedNth",
            "Pilot.Memory.relatedReplaceLocal")
        tree_helpers = (
            "Core0.GraphCheck.getFieldsApp", "Core1.putGetSameFields", "Core1.putGetSame",
            "Core1.getFieldsApp", "Pilot.Memory.Tree", "Pilot.Memory.treeMap", "Pilot.Memory.shape",
            "Pilot.Memory.getFields", "Pilot.Memory.setFields", "Pilot.Memory.get", "Pilot.Memory.put",
            "Pilot.Memory.TreeRel", "Pilot.Memory.MemRel", "Pilot.Memory.relatedShape",
            "Pilot.Memory.relatedGetFields", "Pilot.Memory.relatedGet", "Pilot.Memory.relatedSetFields",
            "Pilot.Memory.relatedPut")
        for name in list_helpers + tree_helpers:
            with self.subTest(name=name):
                limit, = [text for text in pairs[name]["limitations"] if "payload domain:" in text]
                self.assertIn("True itself", limit)
                self.assertIn("Prop", limit)
                self.assertEqual("Type 1" in limit, name in tree_helpers)
                self.assertEqual("list payload domain" in limit, name in list_helpers)
        self.assertIsNone(coverage_links._domain_limit("Core0.GraphCall.callOk"))

    def test_direct_regions_and_ordinary_word_adapters(self):
        coverage = port_coverage.build_coverage(port.FORMAL)
        pairs = {pair["target"]["name"]: pair for pair in coverage["correspondence"]}
        region = pairs["Core0.Exit.Region"]
        limit, = [text for text in region["limitations"] if "narrower domain" in text]
        self.assertIn("@region True", limit)
        self.assertIn("cannot be True", limit)
        self.assertIn("full equivalence is blocked", limit)
        for name in ("Generate.words", "Generate.inWords"):
            limit, = [s for s in pairs[name]["limitations"] if "@words True" in s]
            self.assertIn("Sort u", limit)
            self.assertIn("PLift", limit)
        for name in ("Generate.listWords", "Generate.inListWords"):
            entry = coverage["lean_targets"][name]
            self.assertEqual(entry["lean_only_in"], "lean/BackfillGenerate.md")
            self.assertEqual(entry["rocq"], [])
        self.assertIsNone(coverage_links._domain_limit("Core0.Generate.bound"))

    @unittest.skipUnless((port.FORMAL / "theories/Generate.glob").is_file(),
                         "requires post-build Rocq .glob artifacts")
    def test_real_globs_require_declaration_references_despite_library_imports(self):
        coverage = port_coverage.build_coverage(port.FORMAL)
        for module, target in (("Generate", "Core0.Generate.words"),
                               ("Origins", "Core0.Origins.origin")):
            with self.subTest(module=module), tempfile.TemporaryDirectory() as tmp:
                globs = Path(tmp)
                source = f"theories/{module}.v"
                path = globs / f"theories/{module}.glob"
                path.parent.mkdir(parents=True)
                original = (port.FORMAL / f"theories/{module}.glob").read_text()
                path.write_text(original)
                records = deepcopy([pair for pair in coverage["correspondence"]
                                    if pair["source"]["source_path"] == source])
                rows = coverage["rows"]
                coverage_links.add_rocq_references(port.FORMAL, globs, records, rows)
                self.assertTrue(records)
                declarations = [line for line in original.splitlines()
                                if line.split()[:1] and line.split()[0] in
                                coverage_links._GLOB_DECLARATION_KINDS
                                and line.endswith(" " + target.rsplit(".", 1)[-1])]
                self.assertEqual(len(declarations), 1)
                stripped = "\n".join(line for line in original.splitlines()
                                      if line != declarations[0]) + "\n"
                path.write_text(stripped)
                with self.assertRaisesRegex(
                        ValueError, f"lacks declaration record theories/{module}.{target.rsplit('.', 1)[-1]}"):
                    coverage_links.add_rocq_references(
                        port.FORMAL, globs, deepcopy(records), rows)
                path.write_text(original)
                recovered = deepcopy(records)
                coverage_links.add_rocq_references(port.FORMAL, globs, recovered, rows)
                self.assertTrue(all(pair["dependencies"]["rocq"]["reference_evidence"] != "unknown"
                                    for pair in recovered))

    @unittest.skipUnless((port.FORMAL / "theories/Generate.glob").is_file(),
                         "requires post-build Rocq .glob artifacts")
    def test_real_glob_library_rows_do_not_satisfy_import_reference_check(self):
        coverage = port_coverage.build_coverage(port.FORMAL)
        source = "theories/Generate.v"
        with tempfile.TemporaryDirectory() as tmp:
            globs = Path(tmp)
            path = globs / "theories/Generate.glob"
            path.parent.mkdir(parents=True)
            original = (port.FORMAL / "theories/Generate.glob").read_text()
            path.write_text("\n".join(line for line in original.splitlines()
                                      if line.startswith("DIGEST ") or line.startswith("F")
                                      or (line.startswith("R") and line.endswith(" lib"))) + "\n")
            records = deepcopy([pair for pair in coverage["correspondence"]
                                if pair["source"]["source_path"] == source])
            with self.assertRaisesRegex(ValueError, "no meaningful reference records"):
                coverage_links.add_rocq_references(port.FORMAL, globs, records, coverage["rows"])


    def test_first_batch_covers_whole_claims(self):
        coverage = port_coverage.build_coverage(port.FORMAL)
        table = coverage_links.read_table(port.FORMAL, "lean/Backfill.md")
        self.assertIsNotNone(table)
        files = {f"theories/{stem}.v" for stem in (
            "Syntax Memory Semantics Typing Soundness Examples Adequacy Determination".split())}
        self.assertEqual(set(table["sources"]), files)
        records = {r["rocq"]: r for r in coverage["correspondence"]
                   if r["source"]["source_path"] in files}
        self.assertEqual(len(records), 259)
        for name, record in records.items():
            if record["category"] == "translated-statement":
                self.assertEqual(record["status"], "paired-replay-listed", name)
        limitations = {r["target"]["name"]: r["limitations"] for r in records.values()}
        self.assertIn("Lean payloads may be Prop, but not True itself, unlike Rocq's Type domain",
                      limitations["Core0.present"])
        self.assertTrue(any("mathematical naturals" in limit
                            for limit in limitations["D028.DebitControls.exactMoney"]))
        for source, target in (
                ("Finite.Boundary.unreachable_overlap", "Finite.Boundary.unreachableOverlap"),
                ("Debit.omitted_fee", "Debit.omittedFee"), ("Debit.fee_only", "Debit.feeOnly"),
                ("Lease.caller_owes", "Lease.callerOwes"), ("Caller.gap", "Caller.gap9"),
                ("one_is_not_prime", "Caller.oneIsNotPrime")):
            self.assertEqual(records["theories/Adequacy." + source]["target"]["name"],
                             "D028." + target)
        for name in ("D028.Debit.controls", "D028.Caller.gap", "D028.Debit.omittedFeeWeak68",
                     "D028.Choice.noVacuousPartition", "D028.DebitControls.positiveExactSearch"):
            self.assertEqual(coverage["lean_targets"][name]["lean_only_in"], table["path"])
        loans = [r for r in records.values() if r["target"]["source_path"] == "lean/Pilot/Loans.lean"]
        self.assertEqual(len(loans), 14)
        for r in loans:
            self.assertIn("emitLoans", r["transfer_method"])
            self.assertIn("equivalence is not machine-checked", r["limitations"])

    def test_generated_pair_cannot_be_manual_or_crossed(self):
        read = coverage_links.read_table

        def changed(root, rel):
            table = read(root, rel)
            for pair in table["pairs"] if table else []:
                if pair["rocq"] == "Core0.Syntax.path":
                    pair.update(change)
            return table

        with patch.object(coverage_links, "read_table", changed):
            for change in ({"generated": False}, {"lean": "Pilot.Ownership.place"}):
                with self.subTest(change=change), self.assertRaisesRegex(ValueError, "emitLoans"):
                    port_coverage.build_coverage(port.FORMAL)

    def test_repeated_abbreviation_identities_reject_swaps_and_omissions(self):
        read = coverage_links.read_table
        mutations = (
            ({"rocq": "Core0.GraphView.FR", "byte": 18236}, "section abbreviation identity differs"),
            ({"rocq": "Core0.GraphView.FR", "section": "Stable6"},
             "section abbreviation identity differs"),
            ({"rocq": "Core0.GraphView.FR", "byte": None},
             "missing section abbreviation identity"),
            ({"rocq": "Core0.GraphView.FR#2", "lean": "Core0.GraphView.Frame6.FR"},
             "section abbreviation target differs"),
        )
        for changes, error in mutations:
            def changed(root, rel):
                table = read(root, rel)
                for pair in table["pairs"] if table and rel == "lean/BackfillGraphView.md" else []:
                    if pair["rocq"] == changes["rocq"]:
                        pair.update({k: v for k, v in changes.items() if k != "rocq"})
                return table
            with self.subTest(changes=changes), patch.object(coverage_links, "read_table", changed):
                with self.assertRaisesRegex(ValueError, error):
                    port_coverage.build_coverage(port.FORMAL)

    def test_dropping_one_real_constructor_is_rejected(self):
        read = coverage_links.read_table

        def without_by_take(root, rel):
            table = read(root, rel)
            for pair in table["pairs"] if table else []:
                if pair["rocq"] == "Core0.Core1.passing":
                    pair["members"]["constructors"].remove(["ByTake", "byTake"])
            return table

        with patch.object(coverage_links, "read_table", without_by_take):
            with self.assertRaisesRegex(ValueError, "unlisted constructors name ByTake"):
                port_coverage.build_coverage(port.FORMAL)

    def test_tables_pair_every_declaration_of_their_sources(self):
        coverage = port_coverage.build_coverage(port.FORMAL)
        tables = ["lean/BackfillCore1.md"] + [
            p for p in coverage["files"] if p == "lean/BackfillCore2.md"]
        for name in tables:
            with self.subTest(table=name):
                sources = coverage_links.read_table(port.FORMAL, name)["sources"]
                rows = [r for r in coverage["rows"] if r["source_path"] in sources]
                self.assertTrue(rows)
                self.assertNotIn("unpaired", {r["correspondence"] for r in rows})


if __name__ == "__main__":
    unittest.main()
