#!/usr/bin/env python3
"""Focused synthetic controls for paired ownership comparisons."""

import subprocess
import tempfile
import unittest
from pathlib import Path
from unittest import mock

if __package__:
    from . import oc_paired
else:
    import oc_paired


MOVES = (
    "CONTROL\tmove removed\t8 of 8 noticed\n"
    "EDGES\t6 of 6 noticed\n"
    "MOVES\t4 same\t0 flow-only\t0 graph-only\t0 skipped\n"
)
DROPS = (
    "TEMPS\t2 same\t0 graph-only\t0 core-only\n"
    "LOCALS\t1 same\t0 graph-only\t0 core-only\n"
    "DROPS\t3 same\t0 graph-only\t0 core-only\t0 skipped\n"
    "COREMOVES\t4 same\t0 core-only\t0 graph-only\t8 of 8 removed\t6 of 6 relabelled\n"
    "COREEDGE\t7\t0\troot\t1\t1\t2\t4\t3\t1\t1\n"
    "COREEDGE\t7\t0\troot\t1\t1\t3\t4\t3\t1\t1\n"
    "COREEDGE\t7\t0\troot\t1\t2\t1\t4\t3\t1\t1\n"
    "COREEDGE\t7\t0\troot\t1\t2\t3\t4\t3\t1\t1\n"
    "COREEDGE\t7\t0\troot\t1\t3\t1\t4\t3\t1\t1\n"
    "COREEDGE\t7\t0\troot\t1\t3\t2\t4\t3\t1\t1\n"
    "RETIRE\t0\t2\t1\t00\n"
    "RETIRE\t0\t2\t1\t11\n"
    "RETIRE\t1\t4\t1\t10\n"
    "RETIRE\t1\t4\t3\t101\n"
    "HELD\t1\t5\t0\t1:1 3:01\n"
    "HELD\t2\t8\t3\t-\n"
    "BOUNDARIES\t2 same\t0 graph-only\t0 core-only\n"
    "RETIRED\t4 same\t16 of 16 noticed\n"
    "CLEANUP\t5 graph\t4 core\t27 of 27 noticed\n"
    "BALANCE\t1 graph\t1 core\t1 joint\t6 of 6 noticed\n"
)


def completed(stdout, rc=0, stderr=""):
    return subprocess.CompletedProcess(["andlang"], rc, stdout, stderr)


class PairedParserTests(unittest.TestCase):
    def test_accepts_complete_zero_summaries_and_numeric_skipped_counts(self):
        for mode, summary in (("moves", MOVES), ("drops", DROPS)):
            self.assertTrue(oc_paired.validate_output(mode, summary))
            for count in (1, 10):
                with self.subTest(mode=mode, count=count):
                    output = summary.replace("0 skipped", f"{count} skipped")
                    with self.assertRaises(oc_paired.IncompleteComparison):
                        oc_paired.validate_output(mode, output)
            with self.assertRaises(oc_paired.IncompleteComparison):
                oc_paired.validate_output(mode, summary + "SKIP\tmain\tno body\n")

    def test_rejects_each_nonzero_difference(self):
        for mode, summary in (("moves", MOVES), ("drops", DROPS)):
            for line in summary.splitlines():
                for side in ("flow-only", "graph-only", "core-only"):
                    if side in line:
                        changed = line.replace(f"0 {side}", f"1 {side}")
                        with self.subTest(line=changed):
                            with self.assertRaises(oc_paired.IncompleteComparison):
                                oc_paired.validate_output(mode, summary.replace(line, changed))
        with self.assertRaises(oc_paired.IncompleteComparison):
            oc_paired.validate_output("moves", MOVES.replace("8 of 8", "7 of 8"))

    def test_requires_each_summary_exactly_once_and_well_formed(self):
        cases = (
            ("moves", MOVES.replace("CONTROL\tmove removed\t8 of 8 noticed\n", "")),
            ("moves", MOVES.replace("MOVES\t4 same\t0 flow-only\t0 graph-only\t0 skipped\n", "")),
            ("moves", MOVES.replace("CONTROL\tmove removed\t8 of 8 noticed", "CONTROL\tmove removed\ttwo of 2 noticed")),
            ("moves", MOVES.replace("MOVES\t4 same", "MOVES\tthree same")),
            ("moves", MOVES + "CONTROL\tmove removed\t6 of 6 noticed\n"),
            ("moves", MOVES + "MOVES\t4 same\t0 flow-only\t0 graph-only\t0 skipped\n"),
            ("drops", DROPS.replace("TEMPS\t2 same\t0 graph-only\t0 core-only\n", "")),
            ("drops", DROPS.replace("LOCALS\t1 same\t0 graph-only\t0 core-only\n", "")),
            ("drops", DROPS.replace("DROPS\t3 same\t0 graph-only\t0 core-only\t0 skipped\n", "")),
            ("drops", DROPS.replace("COREMOVES\t4 same\t0 core-only\t0 graph-only\t8 of 8 removed\t6 of 6 relabelled\n", "")),

            ("drops", DROPS + "COREMOVES\t4 same\t0 core-only\t0 graph-only\t8 of 8 removed\t6 of 6 relabelled\n"),
            ("drops", DROPS.replace("6 of 6 relabelled", "5 of 6 relabelled")),
            ("drops", DROPS.replace("TEMPS\t2 same", "TEMPS\ttwo same")),
            ("drops", DROPS.replace("COREMOVES\t4 same\t0 core-only\t0 graph-only\t8 of 8 removed\t6 of 6 relabelled", "COREMOVES\t4 same\t0 core-only\t0 graph-only\t7 of 8 removed\t6 of 6 relabelled")),
            ("drops", DROPS.replace("COREMOVES\t4 same\t0 core-only\t0 graph-only\t8 of 8 removed\t6 of 6 relabelled", "COREMOVES\t4 same\t0 core-only\t0 graph-only\t8 of 7 removed\t6 of 6 relabelled")),
            ("drops", DROPS.replace("COREMOVES\t4 same\t0 core-only\t0 graph-only\t8 of 8 removed\t6 of 6 relabelled", "COREMOVES\t4 same\t0 core-only\t0 graph-only\t8 of 8 removed\t5 of 5 relabelled")),
            ("drops", DROPS.replace("COREMOVES\t4 same\t0 core-only\t0 graph-only\t8 of 8 removed\t6 of 6 relabelled", "COREMOVES\t4 same\t0 core-only\t0 graph-only\t8 of 8 removed\t14 of 14 relabelled")),
            ("drops", DROPS.replace("LOCALS\t1 same", "LOCALS\tone same")),
            ("drops", DROPS.replace("DROPS\t3 same", "DROPS\tfour same")),
            ("drops", DROPS + "TEMPS\t2 same\t0 graph-only\t0 core-only\n"),
            ("drops", DROPS + "LOCALS\t1 same\t0 graph-only\t0 core-only\n"),
            ("drops", DROPS + "DROPS\t3 same\t0 graph-only\t0 core-only\t0 skipped\n"),
        )
        for mode, output in cases:
            with self.subTest(mode=mode, output=output):
                with self.assertRaises(oc_paired.IncompleteComparison):
                    oc_paired.validate_output(mode, output)
    def test_core_edge_details_require_complete_valid_directed_substitutions(self):
        self.assertEqual(sum(line.startswith("COREEDGE\t") for line in DROPS.splitlines()), 6)
        cases = (
            DROPS.replace("COREEDGE\t7\t0\troot\t1\t1\t2\t4\t3\t1\t1\n", ""),
            DROPS + "COREEDGE\t7\t0\troot\t1\t1\t2\t4\t3\t1\t1\n",
            DROPS.replace("COREEDGE\t7\t0\troot\t1\t1\t2\t4\t3\t1\t1", "COREEDGE\t7\t0\troot\t1\t0\t2\t4\t3\t1\t1"),
            DROPS.replace("COREEDGE\t7\t0\troot\t1\t1\t2\t4\t3\t1\t1", "COREEDGE\t7\t0\troot\t1\t2\t2\t4\t3\t1\t1"),
            DROPS.replace("COREEDGE\t7\t0\troot\t1\t1\t2\t4\t3\t1\t1", "COREEDGE\t7\t0\troot\t1\t1\t2\t5\t4\t1\t1"),
            DROPS.replace("COREEDGE\t7\t0\troot\t1\t1\t2\t4\t3\t1\t1", "COREEDGE\t7\t0\troot\t1\t1\t2\t4\t2\t1\t1"),
            DROPS.replace("COREEDGE\t7\t0\troot\t1\t1\t2\t4\t3\t1\t1", "COREEDGE\t7\t0\troot\t1\t1\t2\t4\t3\t2\t1"),
            DROPS.replace("COREEDGE\t7\t0\troot\t1\t1\t2\t4\t3\t1\t1", "COREEDGE\t7\t0\troot\t1\t1\t3\t4\t3\t1\t1"),
        )
        for output in cases:
            with self.subTest(output=output):
                with self.assertRaises(oc_paired.IncompleteComparison):
                    oc_paired.validate_output("drops", output)


    def test_retirement_summary_accepts_empty_and_paired_facts(self):
        empty = (
            "TEMPS\t0 same\t0 graph-only\t0 core-only\n"
            "LOCALS\t0 same\t0 graph-only\t0 core-only\n"
            "DROPS\t0 same\t0 graph-only\t0 core-only\t0 skipped\n"
            "COREMOVES\t0 same\t0 core-only\t0 graph-only\t0 of 0 removed\t0 of 0 relabelled\n"
            "BOUNDARIES\t0 same\t0 graph-only\t0 core-only\n"
            "RETIRED\t0 same\t0 of 0 noticed\n"
            "CLEANUP\t0 graph\t0 core\t0 of 0 noticed\n"
            "BALANCE\t0 graph\t0 core\t0 joint\t0 of 0 noticed\n"
        )
        self.assertTrue(oc_paired.validate_output("drops", empty))
        self.assertTrue(oc_paired.validate_output("drops", DROPS))

    def test_boundary_records_must_be_whole_distinct_and_counted(self):
        summary = "BOUNDARIES\t2 same\t0 graph-only\t0 core-only\n"
        record = "HELD\t1\t5\t0\t1:1 3:01\n"
        for damaged in (
            DROPS.replace(summary, ""),
            DROPS.replace(summary, summary.replace("0 graph-only", "1 graph-only")),
            DROPS.replace(summary, summary.replace("2 same", "3 same")),
            DROPS.replace(record, ""),
            DROPS.replace(record, "HELD\t2\t8\t3\t-\n"),
            DROPS.replace(record, "HELD\t1\t5\t0\t\n"),
            DROPS + "BOUND\tgraph-only\tu0:a:f\t5\t0\t1:1\n",
        ):
            with self.assertRaises(oc_paired.IncompleteComparison):
                oc_paired.validate_output("drops", damaged)

    def test_balance_summary_is_mandatory_and_controls_joint_empty_states(self):
        valid = DROPS
        self.assertTrue(oc_paired.validate_output("drops", valid))
        cases = (
            valid.replace("BALANCE\t1 graph\t1 core\t1 joint\t6 of 6 noticed\n", ""),
            valid.replace("BALANCE\t1 graph\t1 core\t1 joint\t6 of 6 noticed", "BALANCE\tone graph\t1 core\t1 joint\t6 of 6 noticed"),
            valid.replace("BALANCE\t1 graph\t1 core\t1 joint\t6 of 6 noticed", "BALANCE\t1 graph\t1 core\t1 joint\t5 of 6 noticed"),
            valid.replace("BALANCE\t1 graph\t1 core\t1 joint\t6 of 6 noticed", "BALANCE\t1 graph\t1 core\t1 joint\t6 of 5 noticed"),
            valid.replace("BALANCE\t1 graph\t1 core\t1 joint\t6 of 6 noticed", "BALANCE\t1 graph\t1 core\t2 joint\t8 of 8 noticed"),
            valid.replace("BALANCE\t1 graph\t1 core\t1 joint\t6 of 6 noticed", "BALANCE\t1 graph\t1 core\t0 joint\t4 of 4 noticed"),
            valid.replace("BALANCE\t1 graph\t1 core\t1 joint\t6 of 6 noticed", "BALANCE\t1 graph\t1 core\t1 joint\t7 of 7 noticed"),
            valid.replace("CLEANUP\t5 graph\t4 core\t27 of 27 noticed\nBALANCE", "BALANCE"),
        )
        for output in cases:
            with self.subTest(output=output):
                with self.assertRaises(oc_paired.IncompleteComparison):
                    oc_paired.validate_output("drops", output)

    def test_cleanup_summary_requires_complete_integer_realizations(self):
        cases = (
            DROPS.replace("CLEANUP\t5 graph\t4 core\t27 of 27 noticed\n", ""),
            DROPS + "CLEANUP\t5 graph\t4 core\t27 of 27 noticed\n",
            DROPS.replace("CLEANUP\t5 graph\t4 core\t27 of 27 noticed", "CLEANUP\tfive graph\t4 core\t27 of 27 noticed"),
            DROPS.replace("CLEANUP\t5 graph\t4 core\t27 of 27 noticed", "CLEANUP\t5 graph\tfour core\t27 of 27 noticed"),
            DROPS.replace("CLEANUP\t5 graph\t4 core\t27 of 27 noticed", "CLEANUP\t5 graph\t4 core\ttwenty-seven of 27 noticed"),
            DROPS.replace("CLEANUP\t5 graph\t4 core\t27 of 27 noticed", "CLEANUP\t3 graph\t4 core\t21 of 21 noticed"),
            DROPS.replace("CLEANUP\t5 graph\t4 core\t27 of 27 noticed", "CLEANUP\t5 graph\t3 core\t24 of 24 noticed"),
            DROPS.replace("CLEANUP\t5 graph\t4 core\t27 of 27 noticed", "CLEANUP\t5 graph\t4 core\t26 of 27 noticed"),
            DROPS.replace("CLEANUP\t5 graph\t4 core\t27 of 27 noticed", "CLEANUP\t5 graph\t4 core\t27 of 26 noticed"),
            DROPS.replace("CLEANUP\t5 graph\t4 core\t27 of 27 noticed", "CLEANUP\t5 graph\t4 core\t26 of 26 noticed"),
        )
        for output in cases:
            with self.subTest(output=output):
                with self.assertRaises(oc_paired.IncompleteComparison):
                    oc_paired.validate_output("drops", output)


    def test_retirement_summary_rejects_incomplete_or_inconsistent_facts(self):
        cases = (
            DROPS.replace("RETIRE\t1\t4\t3\t101\n", ""),
            DROPS.replace("RETIRE\t1\t4\t3\t101\n", "RETIRE\t1\t4\t1\t10\n"),
            DROPS.replace("RETIRE\t0\t2\t1\t00", "RETIRE\t0\t2\t1\t"),
            DROPS.replace("RETIRED\t4 same\t16 of 16 noticed", "RETIRED\t3 same\t16 of 16 noticed"),
            DROPS.replace("RETIRED\t4 same\t16 of 16 noticed", "RETIRED\t4 same\t16 of 12 noticed"),
            DROPS.replace("RETIRED\t4 same\t16 of 16 noticed", "RETIRED\t4 same\t15 of 16 noticed"),
            DROPS.replace("DROPS\t3 same", "DROPS\t2 same"),
        )
        for output in cases:
            with self.subTest(output=output):
                with self.assertRaises(oc_paired.IncompleteComparison):
                    oc_paired.validate_output("drops", output)
        missing = (
            "TEMPS\t0 same\t0 graph-only\t0 core-only\n"
            "LOCALS\t0 same\t0 graph-only\t0 core-only\n"
            "DROPS\t0 same\t0 graph-only\t0 core-only\t0 skipped\n"
        )
        with self.assertRaises(oc_paired.IncompleteComparison):
            oc_paired.validate_output("drops", missing)
        wrong_sum = "RETIRED\t4 same\t16 of 15 noticed\n"
        with self.assertRaises(oc_paired.IncompleteComparison):
            oc_paired.validate_output("drops", DROPS.replace("RETIRED\t4 same\t16 of 16 noticed\n", wrong_sum))

    def test_checks_damage_coverage(self):
        for bad in ("", "EDGES\t1 of 2 noticed\n", "EDGES\t3 of 3 noticed\n",
                    "EDGES\t10 of 10 noticed\n", "EDGES\t2 of 2 noticed\n" * 2):
            with self.assertRaises(oc_paired.IncompleteComparison):
                oc_paired.validate_output("moves", MOVES.replace("EDGES\t6 of 6 noticed\n", bad))
        with self.assertRaises(oc_paired.IncompleteComparison):
            oc_paired.validate_output("moves", MOVES.replace("EDGES\t6 of 6 noticed", "EDGES\t5 of 6 noticed"))

    def test_skipped_field_is_required_and_numeric_for_both_summaries(self):
        cases = (
            ("moves", MOVES.replace("\t0 skipped", "")),
            ("moves", MOVES.replace("\t0 skipped", "\tskipped")),
            ("drops", DROPS.replace("\t0 skipped", "")),
            ("drops", DROPS.replace("\t0 skipped", "\tskipped")),
        )
        for mode, output in cases:
            with self.subTest(mode=mode, output=output):
                with self.assertRaises(oc_paired.IncompleteComparison):
                    oc_paired.validate_output(mode, output)

    def test_coverage_rejects_missing_unexpected_duplicate_and_nonzero_exit(self):
        rows = [("a.and", "moves", completed(MOVES)), ("a.and", "drops", completed(DROPS))]
        self.assertTrue(oc_paired.validate_coverage(["a.and"], rows))
        self.assertTrue(oc_paired.validate_coverage(["a.and"], list(reversed(rows))))
        mismatched_drops = DROPS.replace("COREMOVES\t4 same", "COREMOVES\t5 same").replace("8 of 8 removed", "10 of 10 removed")
        with self.assertRaises(oc_paired.IncompleteComparison):
            oc_paired.validate_coverage(["a.and"], [rows[0], ("a.and", "drops", completed(mismatched_drops))])
        bad = (
            rows[:1],
            rows + [("b.and", "moves", completed(MOVES))],
            rows + [rows[0]],
            [("a.and", "moves", completed(MOVES, 3, "failed")), rows[1]],
            [rows[0], ("a.and", "drops", completed(DROPS, 1, "failed"))],
        )
        for entries in bad:
            with self.subTest(entries=entries):
                with self.assertRaises(oc_paired.IncompleteComparison):
                    oc_paired.validate_coverage(["a.and"], entries)

    def test_coverage_checks_each_mode_for_two_inputs_and_empty_expected_inputs(self):
        rows = [
            ("a.and", "moves", completed(MOVES)),
            ("a.and", "drops", completed(DROPS)),
            ("b.and", "moves", completed(MOVES)),
            ("b.and", "drops", completed(DROPS)),
        ]
        self.assertTrue(oc_paired.validate_coverage(["a.and", "b.and"], rows))
        for index in range(len(rows)):
            with self.subTest(missing=rows[index][:2]):
                with self.assertRaises(oc_paired.IncompleteComparison):
                    oc_paired.validate_coverage(["a.and", "b.and"], rows[:index] + rows[index + 1:])
            with self.subTest(duplicate=rows[index][:2]):
                with self.assertRaises(oc_paired.IncompleteComparison):
                    oc_paired.validate_coverage(["a.and", "b.and"], rows + [rows[index]])
        for extra in (("a.and", "other", completed(MOVES)), ("b.and", "other", completed(DROPS)),
                      ("c.and", "moves", completed(MOVES)), ("c.and", "drops", completed(DROPS))):
            with self.subTest(extra=extra[:2]):
                with self.assertRaises(oc_paired.IncompleteComparison):
                    oc_paired.validate_coverage(["a.and", "b.and"], rows + [extra])
        with self.assertRaises(oc_paired.IncompleteComparison):
            oc_paired.validate_coverage([], [])

    def test_main_retains_first_failure_receipts_and_does_not_retry(self):
        with tempfile.TemporaryDirectory() as parent:
            failed = completed("bad output", 7, "failure detail")
            with mock.patch.dict("os.environ", {"TMPDIR": parent}), mock.patch.object(
                tempfile, "tempdir", None
            ), mock.patch.object(oc_paired.subprocess, "run", return_value=failed) as run:
                self.assertEqual(oc_paired.main(["andlang", "a.and", "b.and"]), 1)
            self.assertEqual(run.call_count, 1)
            evidence = list(Path(parent).iterdir())
            self.assertEqual(len(evidence), 1)
            receipt_dir = evidence[0]
            self.assertEqual((receipt_dir / "0001-moves.stdout").read_text(), "bad output")
            self.assertEqual((receipt_dir / "0001-moves.stderr").read_text(), "failure detail")
            self.assertEqual((receipt_dir / "0001-moves.rc").read_text(), "7\n")
            self.assertEqual((receipt_dir / "0001-moves.input").read_text(), "a.and\n")
            self.assertEqual(sorted(p.name for p in receipt_dir.iterdir()), [
                "0001-moves.input", "0001-moves.rc", "0001-moves.stderr", "0001-moves.stdout"
            ])

    def test_main_accepts_valid_mocked_cli(self):
        with tempfile.TemporaryDirectory() as parent:
            with mock.patch.dict("os.environ", {"TMPDIR": parent}), mock.patch.object(
                tempfile, "tempdir", None
            ), mock.patch.object(
                oc_paired.subprocess, "run", side_effect=[completed(MOVES), completed(DROPS)]
            ) as run:
                self.assertEqual(oc_paired.main(["andlang", "a.and"]), 0)
            self.assertEqual(run.call_count, 2)
            self.assertEqual([call.args[0][1] for call in run.call_args_list], ["oc-moves", "oc-drops"])
            evidence = next(Path(parent).iterdir())
            self.assertEqual(len(list(evidence.iterdir())), 8)


if __name__ == "__main__":
    unittest.main()
