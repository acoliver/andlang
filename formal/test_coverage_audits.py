"""Negative controls for imported audit tuples and their leaf mappings.

Synthetic cases mutate a small git repository. Real-source cases change
copies or patch the mapping tables, so the checkout is not written.
"""
from collections import Counter
from contextlib import redirect_stdout
from io import StringIO
from pathlib import Path
import sys
import tempfile
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parent))
import coverage_audits
import port
import port_coverage
from test_coverage import Synthetic, rocq, source


class NestedTree(unittest.TestCase):
    """A synthetic tree with one nested audit aggregate."""

    INNER = ("Lemma a : True.\nProof. exact I. Qed.\n"
             "Lemma b : True.\nProof. exact I. Qed.\n"
             "Definition both := (a, b).\n"
             "Definition outer := (both).\n")
    AUDIT = ("From Core0 Require Import Inner.\n"
             "Definition audited := (outer, Inner.a).\n"
             "Print Assumptions audited.\n")
    PATH = "theories/NestedAssumptions.v"

    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.tree = Synthetic(self, Path(tmp.name))
        self.tree.edit("_CoqProject", "-Q theories Core0\n",
                       f"-Q theories Core0\ntheories/Inner.v\n{self.PATH}\n")
        self.tree.write("theories/Inner.v", self.INNER)
        self.tree.write(self.PATH, self.AUDIT)

    def build(self):
        return port_coverage.build_coverage(self.tree.root)

    def claims(self):
        return [c for c in self.build()["audit_claims"] if c["source_path"] == self.PATH]

    def assert_rejected(self, message):
        with self.assertRaisesRegex(ValueError, message):
            self.build()

    def mapped(self, targets, command="audited"):
        return patch.dict(port.GROUPS, {self.PATH: {command: targets}})


class NestedAudits(NestedTree):
    """Imported tuples in audits."""

    def test_crlf_aggregate_preserves_member_offsets(self):
        expected = self.claims()
        text = "(* heading *)\r\n" * 40 + self.INNER.replace("\n", "\r\n")
        self.tree.write("theories/Inner.v", text)
        self.assertEqual(self.claims(), expected)

    def test_ancestry_and_repeated_occurrences(self):
        outer, both = "theories/Inner.outer", "theories/Inner.both"
        self.assertEqual(
            [(c["names"], c["chain"], c["declaration"]) for c in self.claims()],
            [(["outer", "both", "a"], [outer, both], "theories/Inner.a"),
             (["outer", "both", "b"], [outer, both], "theories/Inner.b"),
             (["Inner.a"], [], "theories/Inner.a")])
        summary = self.build()["summary"]
        # Two Origins claims join the three occurrences of a and b.
        self.assertEqual(
            (summary["audit_claim_occurrences"], summary["audit_claims_unique"],
             summary["audit_aggregate_members"], summary["audit_claim_occurrences_nested"]),
            (5, 4, 1, 2))

    def test_repeats_inside_an_inner_tuple_are_kept(self):
        self.tree.write("theories/Inner.v", self.INNER.replace("(a, b)", "(a, b, a)"))
        self.assertEqual([c["names"][-1] for c in self.claims()], ["a", "b", "a", "Inner.a"])
        port_coverage.write_baseline(self.tree.root)
        self.tree.write("theories/Inner.v", self.INNER)
        with self.assertRaisesRegex(
                ValueError, "audit claim changed: .*audited outer > both > a"):
            port_coverage.check_baseline(self.tree.root)

    def test_cycle(self):
        self.tree.write("theories/Inner.v", self.INNER.replace(
            "Definition both := (a, b).", "Definition both := (a, outer)."))
        self.assert_rejected("audit tuple cycle: theories/Inner.outer")

    def test_unsupported_aggregates(self):
        for body in (
                "Definition both := conj a b.",
                "Definition both := a.",
                "Definition both := [a; b].",
                "Definition both := (a, id b).",
                "Definition both := (a, b) = (a, b).",
                "Definition both (a : nat) := (a, b).",
                "Definition both : True.\nProof. exact I. Defined.",
                "Inductive both := one."):
            with self.subTest(body=body):
                self.tree.write("theories/Inner.v", self.INNER.replace(
                    "Definition both := (a, b).", body))
                self.assert_rejected("unsupported audit (aggregate|tuple)")

    def test_ghost_and_ambiguous_inner_member(self):
        self.tree.write("theories/Inner.v", self.INNER.replace("(a, b)", "(a, ghost)"))
        self.assert_rejected("ghost audit member in theories/Inner.v: ghost")
        self.tree.write("theories/Inner.v", self.INNER.replace(
            "Definition both",
            "Module M.\nLemma c : True.\nProof. exact I. Qed.\nEnd M.\n"
            "Module N.\nLemma c : True.\nProof. exact I. Qed.\nEnd N.\n"
            "Definition both").replace("(a, b)", "(a, c)"))
        self.assert_rejected("ambiguous audit tuple member.*Inner.both: c")

    def test_aggregate_cannot_take_one_target(self):
        with self.mapped({"outer": "Origins.extra", "Inner.a": None}):
            self.assert_rejected("imported audit tuple cannot be mapped as one claim.*outer")

    def test_require_all_checks_the_resolved_claims(self):
        with patch.object(port, "FORMAL", self.tree.root), \
                patch.object(port, "inventory", return_value=[]):
            # Every member looks mapped to port.py, but inner claims are not.
            self.assertEqual(port.main(["--require-all"]), 1)
            with self.mapped({"outer": "Origins.extra", "Inner.a": None}):
                with self.assertRaisesRegex(ValueError, "cannot be mapped as one claim"):
                    port.main(["--require-all"])

    def test_assumption_is_never_a_proof(self):
        for kind in ("Axiom", "Parameter", "Conjecture"):
            with self.subTest(kind=kind):
                self.tree.write("theories/Inner.v", self.INNER.replace(
                    "Lemma a : True.\nProof. exact I. Qed.", f"{kind} a : True."))
                direct = self.claims()[-1]
                self.assertEqual((direct["kind"], direct["status"]), (kind, "unmapped"))
                self.assertIn("assumption", direct["blocker"])
                with self.mapped({"outer": None, "Inner.a": "Origins.extra"}):
                    self.assert_rejected(f"cannot be mapped as a proof.*Inner.a is {kind}")

    def test_baseline_reports_a_deleted_inner_member(self):
        port_coverage.write_baseline(self.tree.root)
        self.tree.write("theories/Inner.v", self.INNER.replace("(a, b)", "(a)"))
        with self.assertRaisesRegex(
                ValueError, "audit claim removed: .*NestedAssumptions.v audited outer > both > b"):
            port_coverage.check_baseline(self.tree.root)

    def test_baseline_pins_identity_and_targets(self):
        port_coverage.write_baseline(self.tree.root)
        with self.mapped({"outer": None, "Inner.a": "Origins.extra"}):
            with self.assertRaisesRegex(
                    ValueError, "audit claim changed: .*audited Inner.a"):
                port_coverage.check_baseline(self.tree.root)
        self.tree.write("theories/Inner.v", self.INNER.replace(
            "Definition both", "Definition twin").replace("(both)", "(twin)"))
        with self.assertRaisesRegex(ValueError, "audit claim removed: .*outer > both > a"):
            port_coverage.check_baseline(self.tree.root)

    def test_one_declaration_cannot_have_two_target_lists(self):
        self.tree.write(self.PATH, self.AUDIT + "Print Assumptions a.\n")
        with patch.dict(port.GROUPS, {self.PATH: {
                "audited": {"outer": None, "Inner.a": "Origins.extra"},
                "a": {"a": "Origins.originSafety"}}}):
            self.assert_rejected("conflicting audit targets for theories/Inner.a")

    def test_off_suffix_audit(self):
        before = self.build()["summary"]
        self.tree.write("theories/Inner.v", self.INNER + "(* Print Assumptions a. *)\n")
        self.assertEqual(self.build()["summary"]["audit_files_off_suffix"], 0)
        self.tree.write("theories/Inner.v", self.INNER + "Print Assumptions outer.\n")
        after = self.build()["summary"]
        self.assertEqual(after["audit_files_off_suffix"], 1)
        self.assertEqual(after["audit_files"], before["audit_files"] + 1)
        self.assertEqual(after["audit_claim_occurrences"],
                         before["audit_claim_occurrences"] + 2)


class LeafMappings(NestedTree):
    """Lean targets for the claims inside an imported tuple."""

    A, B = "theories/Inner.a", "theories/Inner.b"
    FULL = {A: "Origins.leafA", B: "Origins.leafB"}
    DIRECT_A = {"outer": None, "Inner.a": "Origins.leafA"}
    LEAN = "lean/Pilot/Origins.lean"

    def setUp(self):
        super().setUp()
        self.tree.edit(self.LEAN, "end Origins",
                       "theorem leafA : True := trivial\ntheorem leafB : True := trivial\n"
                       "def bundle : Nat := 0\nend Origins")
        self.tree.edit("lean/Replay.lean", "`Origins.extra]",
                       "`Origins.extra,\n      `Origins.leafA, `Origins.leafB, `Origins.bundle]")

    def leaves(self, mapping):
        return patch.dict(port.LEAVES, mapping, clear=True)

    def member(self, coverage, name):
        record, = [r for r in coverage["audits"]
                   if (r["source_path"], r["member"]) == (self.PATH, name)]
        return record

    def assert_both_reject(self, message):
        """The map and port.py refuse the same mapping."""
        self.assert_rejected(message)
        with self.assertRaisesRegex(ValueError, message):
            port_coverage.audit_members(self.tree.root, port.manifest(self.tree.root))

    def require_all(self):
        groups = {"theories/OriginsAssumptions.v":
                  port.GROUPS["theories/OriginsAssumptions.v"],
                  self.PATH: {"audited": self.DIRECT_A}}
        # The synthetic tree has no pilot report, so any unaudited source stands in.
        with patch.object(port, "FORMAL", self.tree.root), \
                patch.object(port, "REPORT", "theories/Origins.v"), \
                patch.dict(port.MAP, clear=True), patch.dict(port.DIRECT, clear=True), \
                patch.dict(port.GROUPS, groups, clear=True), \
                redirect_stdout(StringIO()):
            return port.main(["--require-all"])

    def test_every_occurrence_of_a_leaf_takes_its_target(self):
        self.tree.write("theories/Inner.v", self.INNER.replace("(a, b)", "(a, b, b)"))
        with self.leaves(self.FULL), self.mapped(self.DIRECT_A):
            coverage = self.build()
        claims = [c for c in coverage["audit_claims"] if c["source_path"] == self.PATH]
        self.assertEqual([(c["names"][-1], c["lean_targets"]) for c in claims],
                         [("a", ["Origins.leafA"]), ("b", ["Origins.leafB"]),
                          ("b", ["Origins.leafB"]), ("Inner.a", ["Origins.leafA"])])
        outer = self.member(coverage, "outer")
        # The container is covered by its claims and names no target itself.
        self.assertEqual((outer["status"], outer["lean_targets"], outer["blocker"]),
                         ("mapped-audit", [], ""))
        self.assertEqual(
            [s["declaration"] for s in coverage["targets"]["Origins.leafB"]["sources"]],
            [self.B, self.B])

    def test_partial_mapping_stays_pending(self):
        with self.leaves({self.A: "Origins.leafA"}):
            coverage = self.build()
        outer = self.member(coverage, "outer")
        self.assertEqual(outer["status"], "unmapped")
        self.assertEqual(outer["blocker"], "imported tuple, 1 of 2 claims have no mapping")
        self.assertEqual(len(coverage["targets"]["Origins.leafA"]["sources"]), 1)

    def test_require_all_needs_every_leaf(self):
        with self.leaves(self.FULL):
            self.assertEqual(self.require_all(), 0)
        for mapping in ({}, {self.A: "Origins.leafA"}, {self.B: "Origins.leafB"}):
            with self.subTest(mapping=mapping), self.leaves(mapping):
                self.assertEqual(self.require_all(), 1)

    def test_only_a_qualified_imported_leaf_is_a_key(self):
        for key in ("a", "Inner.a", "theories/Inner.ghost", "theories/Inner.both",
                    "theories/Inner.outer", "theories/NestedAssumptions.audited",
                    "theories/Origins.origin_safety"):
            with self.subTest(key=key), self.leaves({key: "Origins.leafA"}):
                self.assert_both_reject(f"stale imported leaf mapping: {key}")

    def test_missing_replay_root(self):
        with self.leaves({**self.FULL, self.B: "Origins.absent"}):
            self.assert_both_reject("missing required replay roots.*Origins.absent")

    def test_target_must_be_a_theorem(self):
        with self.leaves({**self.FULL, self.B: "Origins.bundle"}):
            self.assert_rejected("audit target is not a theorem: Origins.bundle")

    def test_one_theorem_cannot_stand_for_two_claims(self):
        for target in ("Origins.leafA", "Origins.originSafety"):
            with self.subTest(target=target), self.leaves({**self.FULL, self.B: target}):
                self.assert_rejected(f"imported claim shares a Lean target: {target}")

    def test_direct_and_leaf_targets_must_agree(self):
        with self.leaves({self.A: "Origins.leafB"}), self.mapped(self.DIRECT_A):
            self.assert_rejected("conflicting audit targets for theories/Inner.a")

    def test_leaf_must_be_a_completed_proof(self):
        lemma = "Lemma b : True.\nProof. exact I. Qed."
        for text, message in (
                ("Axiom b : True.", "cannot be mapped as a proof.*Inner.b is Axiom"),
                ("Lemma b : True.\nProof. Admitted.", "no completed proof.*Inner.b"),
                ("Definition b := a.", "unsupported audit tuple")):
            with self.subTest(text=text), self.leaves(self.FULL):
                self.tree.write("theories/Inner.v", self.INNER.replace(lemma, text))
                self.assert_both_reject(message)

    def test_untyped_example_is_not_a_proof(self):
        for body in ("(a, b)", "a", "(a : True)"):
            with self.subTest(body=body), self.leaves({"theories/Inner.wrap": "Origins.leafA"}):
                self.tree.write("theories/Inner.v", self.INNER.replace(
                    "Definition outer := (both).",
                    f"Example wrap := {body}.\nDefinition outer := (both, wrap)."))
                self.assert_both_reject("unsupported audit aggregate.*Inner.wrap is Example")

    def test_alias_or_container_takes_no_mapping(self):
        lemma = "Lemma b : True.\nProof. exact I. Qed."
        for text in ("Example b : True := a.", "Example b : True := @Inner.a.",
                     "Example b : True * True := (a, a).", "Example b : _ := (a)."):
            with self.subTest(text=text):
                self.tree.write("theories/Inner.v", self.INNER.replace(lemma, text))
                with self.leaves({}):
                    self.assertEqual(self.claims()[1]["status"], "unmapped")
                with self.leaves(self.FULL):
                    self.assert_both_reject("alias or tuple cannot be mapped.*Inner.b")
        # A constructor is a proof of its own, not a name for another claim.
        for text in ("Example b : True := I.", "Example b : 0 = 0 := eq_refl."):
            with self.subTest(text=text), self.leaves(self.FULL):
                self.tree.write("theories/Inner.v", self.INNER.replace(lemma, text))
                self.assertEqual(self.claims()[1]["status"], "mapped-audit")

    def test_deleting_a_mapped_member_is_stale(self):
        with self.leaves(self.FULL):
            port_coverage.write_baseline(self.tree.root)
        self.tree.write("theories/Inner.v", self.INNER.replace("(a, b)", "(a)"))
        with self.leaves(self.FULL):
            self.assert_both_reject(f"stale imported leaf mapping: {self.B}")
        # Dropping the mapping too still leaves the deletion for review.
        with self.leaves({self.A: "Origins.leafA"}):
            with self.assertRaisesRegex(
                    ValueError, "audit claim removed: .*audited outer > both > b"):
                port_coverage.check_baseline(self.tree.root)

    def test_baseline_pins_leaf_targets(self):
        port_coverage.write_baseline(self.tree.root)
        with self.leaves(self.FULL):
            with self.assertRaisesRegex(
                    ValueError, "audit claim changed: .*audited outer > both > b"):
                port_coverage.check_baseline(self.tree.root)


class RealAggregates(unittest.TestCase):
    """The imported tuples that the real audits name."""

    SIZES = {
        ("theories/ReviewSuiteAssumptions.v", "regressions"): 58,
        ("theories/ClosureCasesAssumptions.v", "gap_obligations"): 8,
        ("theories/NeighborsAssumptions.v", "ClosureCases.gap_obligations"): 8,
        ("theories/NeighborsAssumptions.v", "legal_neighbors"): 9,
    }

    @classmethod
    def setUpClass(cls):
        cls.coverage = port_coverage.build_coverage(port.FORMAL)

    def test_inner_member_counts(self):
        nested = Counter((c["source_path"], c["member"])
                         for c in self.coverage["audit_claims"] if c["chain"])
        self.assertEqual(dict(nested), self.SIZES)
        summary = self.coverage["summary"]
        self.assertEqual(summary["audit_aggregate_members"], 4)
        self.assertEqual(summary["audit_aggregate_declarations"], 3)
        self.assertEqual(summary["audit_claim_occurrences_nested"], 83)
        self.assertEqual(summary["audit_claim_occurrences"],
                         summary["audit_members"] - 4 + 83)
        claims = {c["declaration"] for c in self.coverage["audit_claims"]}
        self.assertEqual(summary["audit_claims_unique"], len(claims))
        shared = Counter(c["declaration"] for c in self.coverage["audit_claims"]
                         if c["chain"] and c["chain"][-1].endswith(".gap_obligations"))
        self.assertEqual(sorted(shared.values()), [2] * 8)

    def test_every_real_leaf_can_be_mapped(self):
        """Placeholder names show the path is open. They are not proofs."""
        manifests = port.manifest(port.FORMAL)
        leaves = {c["declaration"] for c in self.coverage["audit_claims"] if c["chain"]}
        placeholders = {d: f"Placeholder.leaf{i}" for i, d in enumerate(sorted(leaves))}
        roots = [*port.replay_roots(port.FORMAL), *placeholders.values()]
        with patch.dict(port.LEAVES, placeholders, clear=True), \
                patch.object(port, "replay_roots", return_value=roots):
            records, claims = port_coverage.audit_members(port.FORMAL, manifests)
        nested = [c for c in claims if c["chain"]]
        self.assertEqual((len(nested), len(leaves)), (83, 75))
        self.assertTrue(all(c["lean_targets"] for c in nested))
        covered = [r for r in records if (r["source_path"], r["member"]) in self.SIZES]
        self.assertEqual([r["status"] for r in covered], ["mapped-audit"] * 4)

    @patch.dict(port.LEAVES, clear=True)
    def test_deleting_an_inner_member_changes_the_pinned_claims(self):
        manifests = port.manifest(port.FORMAL)
        expected = port_coverage._snapshot(self.coverage)
        rows = [r for p in manifests for r in rocq(p)[0].values()]
        for rel, old, removed in (
                ("theories/ReviewSuite.v", "  ReviewCalls.borrow_then_read,\n", 1),
                ("theories/ClosureCases.v", "reassignment_bad,", 2),
                ("theories/Neighbors.v", "overwritten_slot,", 1)):
            with self.subTest(rel=rel), tempfile.TemporaryDirectory() as tmp:
                root = Path(tmp)
                for name in ["_CoqProject", "lean/Replay.lean", *manifests]:
                    (root / name).parent.mkdir(parents=True, exist_ok=True)
                    (root / name).write_bytes((port.FORMAL / name).read_bytes())
                text = source(rel)
                self.assertEqual(text.count(old), 1)
                (root / rel).write_text(text.replace(old, ""))
                changed = [r for r in rows if r["source_path"] != rel]
                changed += rocq(rel, text.replace(old, ""))[0].values()
                claims = port_coverage.audit_members(root, manifests, changed)[1]
                actual = {**expected, "audit_claims": port_coverage._claim_pins(claims)}
                problems = port_coverage._diff(expected, actual)
                self.assertEqual(
                    len([p for p in problems if p.startswith("audit claim removed: ")]),
                    removed, problems)

    def test_audit_target_must_match_the_declaration_pair(self):
        path = "theories/ArgumentLoanAssumptions.v"
        for member, target in (
                ("argument_protected", "Core2.ArgumentLoan.copyResult"),
                ("argument_protected", "Core2.ArgumentLoan.argumentProtected "
                                       "Core2.ArgumentLoan.copyResult")):
            with self.subTest(target=target):
                group = {**port.GROUPS[path]["audited"], member: target}
                with patch.dict(port.GROUPS, {path: {"audited": group}}):
                    with self.assertRaisesRegex(
                            ValueError, "disagrees with its declaration pair.*argument_protected"):
                        port_coverage.build_coverage(port.FORMAL)

    def test_origins_audit_must_match_its_pair(self):
        name = "theories/OriginsAssumptions.v"
        group = {**port.GROUPS[name]["audited"],
                 "origin_safety": "Core2.ArgumentLoan.copyResult"}
        with patch.dict(port.GROUPS, {name: {"audited": group}}):
            with self.assertRaisesRegex(ValueError, "origin_safety is paired with Origins.originSafety"):
                port_coverage.build_coverage(port.FORMAL)

    def test_target_paired_with_another_declaration(self):
        # Exercise ownership independently of which real sources remain unpaired.
        claim = {"source_path": "theories/OtherAssumptions.v", "member": "other",
                 "declaration": "theories/Other.other",
                 "lean_targets": ["Core2.ArgumentLoan.copyResult"]}
        with self.assertRaisesRegex(ValueError, "copyResult is paired with .*copy_result"):
            coverage_audits.check_targets([claim], self.coverage["correspondence"],
                                          self.coverage["lean_targets"])


if __name__ == "__main__":
    unittest.main()
