"""Fail-closed checks for the migration inventory, independent of either prover."""
from contextlib import redirect_stderr, redirect_stdout
from io import StringIO
import os
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch
import port


def git(repo, *args):
    """Run git in a throwaway repository, isolated from user configuration."""
    env = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}
    env.update(GIT_CONFIG_GLOBAL=os.devnull, GIT_CONFIG_NOSYSTEM="1")
    return subprocess.run(
        ["git", "-c", "user.name=t", "-c", "user.email=t@example.invalid", *args],
        cwd=repo, env=env, check=True, capture_output=True, text=True).stdout.strip()


def commit(repo, message):
    git(repo, "add", "-A")
    git(repo, "commit", "-q", "-m", message)
    return git(repo, "rev-parse", "HEAD")


class Inventory(unittest.TestCase):
    def setUp(self):
        tmp = TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        # Leaf mappings need the Rocq sources, which are empty here.
        leaves = patch.dict(port.LEAVES, clear=True)
        leaves.start()
        self.addCleanup(leaves.stop)
        manifest = port.FORMAL / "_CoqProject"
        (self.root / manifest.name).write_bytes(manifest.read_bytes())
        for name in manifest.read_text().splitlines() + ["lean/Replay.lean"]:
            if not name.endswith((".v", ".lean")):
                continue
            dest = self.root / name
            dest.parent.mkdir(exist_ok=True, parents=True)
            if name.endswith(("Assumptions.v", ".lean")):
                dest.write_bytes((port.FORMAL / name).read_bytes())
            else:
                dest.touch()

    def scan(self):
        with redirect_stdout(StringIO()):
            return port.inventory(self.root)

    def edit(self, name, old, new):
        path = self.root / name
        text = path.read_text()
        self.assertIn(old, text)
        path.write_text(text.replace(old, new, 1))

    def records(self, name):
        return [r for r in port.audit_records(self.root, port.manifest(self.root))
                if r["source_path"] == name]

    def test_unrelated_root_with_same_name(self):
        name = "theories/NewAssumptions.v"
        (self.root / name).write_text(
            "Print Assumptions core0_safety.\nPrint Assumptions core1_safety.\n"
            "Print Assumptions core2_safety.\n")
        with (self.root / "_CoqProject").open("a") as manifest:
            manifest.write("\n" + name + "\n")
        pending = self.scan()
        self.assertIn((name, "core0_safety"), pending)
        self.assertIn((name, "core1_safety"), pending)
        self.assertIn((name, "core2_safety"), pending)

    def test_missing_kernel_root(self):
        self.edit("lean/Replay.lean", "`Core0.core0_safety", "`Core0.other")
        with self.assertRaisesRegex(ValueError, "missing required replay"):
            self.scan()

    def test_commented_out_kernel_root(self):
        for comment in ("/- `Core0.core0_safety, -/", "-- `Core0.core0_safety,\n"):
            with self.subTest(comment=comment):
                original = (port.FORMAL / "lean/Replay.lean").read_text()
                (self.root / "lean/Replay.lean").write_text(
                    original.replace("`Core0.core0_safety,", comment, 1))
                with self.assertRaisesRegex(ValueError, "missing required replay"):
                    self.scan()

    def test_missing_evidence(self):
        self.edit("pilot/ReportAssumptions.v", "Print Assumptions report_evidence_1.", "")
        with self.assertRaisesRegex(ValueError, "report aliases"):
            self.scan()

    def test_report_alias_keeps_its_goal_and_theorem(self):
        path = self.root / port.REPORT
        original = path.read_text()
        for old, new in (
                ("u0_lexer_same_bytes_full := same_bytes_full.",
                 "u0_lexer_same_bytes_boundary := same_bytes_boundary."),
                (":= same_bytes_full.", ":= same_bytes_boundary."),
                (": u0_lexer_same_bytes_full :=", ": u0_lexer_same_bytes_boundary :="),
                ("Definition report_evidence_1 ",
                 "Definition same_bytes_full := same_bytes_boundary.\n"
                 "Definition report_evidence_1 "),
                ("BytesAtProof.", "BytesAtProof Shadow.")):
            with self.subTest(new=new):
                self.assertIn(old, original)
                path.write_text(original.replace(old, new, 1))
                with self.assertRaisesRegex(ValueError, "report aliases"):
                    self.scan()

    def test_commented_out_audit_command(self):
        self.edit("theories/DeferredAssumptions.v", "Print Assumptions defer_safety.",
                  "(* Print Assumptions defer_safety. *)\nPrint Assumptions other.")
        with self.assertRaisesRegex(ValueError, "mapped root disappeared"):
            self.scan()

    def test_audit_command_layouts(self):
        name = "theories/DeferredAssumptions.v"
        original = (self.root / name).read_text()
        baseline = self.records(name)
        for command in (
                "Print  Assumptions\tdefer_safety .",
                "Print\nAssumptions\n  defer_safety.",
                "  Print Assumptions defer_safety.",
                "Print (* a (* nested *) note *) Assumptions(**)defer_safety(* end *)."):
            with self.subTest(command=command):
                (self.root / name).write_text(original.replace(
                    "Print Assumptions defer_safety.", command))
                self.assertEqual(self.records(name), baseline)

    def test_extra_obligation_in_any_layout_is_pending(self):
        name = "theories/DeferredAssumptions.v"
        original = (self.root / name).read_text()
        for command in (
                "Print Assumptions unknown.",
                "Print  Assumptions unknown.",
                "Print\n\nAssumptions\nunknown\n.",
                "Print (* note *) Assumptions unknown.",
                "Print Assumptions (* note\n *) unknown.",
                "  Print Assumptions unknown.",
                "Check nat. Print Assumptions unknown."):
            with self.subTest(command=command):
                (self.root / name).write_text(original + command + "\n")
                self.assertEqual([r["member"] for r in self.records(name)],
                                 ["defer_safety", "unknown"])
                self.assertIn((name, "unknown"), self.scan())

    def test_audit_text_in_comments_and_strings_is_ignored(self):
        name = "theories/DeferredAssumptions.v"
        baseline = self.records(name)
        with (self.root / name).open("a") as audit:
            audit.write('(* Print\n  Assumptions ghost. *)\n'
                        'Definition note := "Print  Assumptions ghost.".\n')
        self.assertEqual(self.records(name), baseline)

    def test_unreadable_audit_command_is_rejected(self):
        name = "theories/DeferredAssumptions.v"
        original = (self.root / name).read_text()
        for command in (
                "Fail Print Assumptions unknown.",
                "Fail\nPrint Assumptions unknown.",
                "Time  Print\nAssumptions unknown.",
                "Print  Assumptions @unknown.",
                "Print\nAssumptions unknown"):
            with self.subTest(command=command):
                (self.root / name).write_text(original + command + "\n")
                with self.assertRaisesRegex(ValueError, "unrecognized audit"):
                    self.records(name)

    def test_audit_outside_an_audit_file_is_counted(self):
        name = "theories/Syntax.v"
        (self.root / name).write_text("(* Print Assumptions ghost. *)\n")
        self.assertEqual(self.records(name), [])
        (self.root / name).write_text("Print Assumptions unknown.\n")
        self.assertEqual([r["member"] for r in self.records(name)], ["unknown"])
        self.assertIn((name, "unknown"), self.scan())
        (self.root / name).write_text("Fail Print Assumptions unknown.\n")
        with self.assertRaisesRegex(ValueError, "unrecognized audit"):
            self.scan()

    def test_local_tuple_must_be_the_whole_body(self):
        name = "theories/OriginsAssumptions.v"
        original = (self.root / name).read_text()
        for body, message in (
                ("(origin_safety,invalidation_exact) = 0", "unsupported audit tuple"),
                ("(origin_safety,id invalidation_exact)", "unsupported audit tuple"),
                ("(origin_safety,invalidation_exact).\nDefinition audited := (origin_safety)",
                 "ambiguous audit tuple")):
            with self.subTest(body=body):
                (self.root / name).write_text(original.replace(
                    "(origin_safety,invalidation_exact)", body))
                with self.assertRaisesRegex(ValueError, message):
                    self.scan()

    def test_missing_manifest_input(self):
        (self.root / "theories/Syntax.v").unlink()
        with self.assertRaisesRegex(ValueError, "unexpected manifest"):
            self.scan()

    def test_duplicate_replay_root(self):
        self.edit("lean/Replay.lean", "`Core0.core0_safety",
                  "`Core0.core0_safety, `Core0.core0_safety")
        with self.assertRaisesRegex(ValueError, "duplicate replay root"):
            self.scan()

    def test_tuple_member_changes(self):
        name = "theories/OriginsAssumptions.v"
        original = (self.root / name).read_text()
        for members, message in (
                ("(origin_safety)", "audit members changed"),
                ("(origin_safety,other)", "audit members changed"),
                ("(origin_safety,invalidation_exact,extra)", "audit members changed"),
                ("(origin_safety,origin_safety)", "duplicate audit member")):
            with self.subTest(members=members):
                (self.root / name).write_text(original.replace(
                    "(origin_safety,invalidation_exact)", members))
                with self.assertRaisesRegex(ValueError, message):
                    self.scan()

    def test_duplicate_audit_command(self):
        self.edit("theories/DeferredAssumptions.v", "Print Assumptions defer_safety.",
                  "Print Assumptions defer_safety.\nPrint Assumptions defer_safety.")
        with self.assertRaisesRegex(ValueError, "duplicate audit command"):
            self.scan()

    def test_each_member_has_only_its_own_targets(self):
        records = {r["member"]: r for r in self.records("theories/AdequacyAssumptions.v")}
        self.assertEqual(records["Finite.exact"]["lean_targets"], ["D028.Finite.exactCheck"])
        self.assertEqual(records["Caller.filtered"]["lean_targets"], ["D028.Caller.filtered"])
        claimed = {t for r in records.values() for t in r["lean_targets"]}
        self.assertNotIn("D028.Finite.Boundary.controls", claimed)

    def test_core_safety_mapping(self):
        for n in (1, 2):
            with self.subTest(core=n):
                record, = self.records(f"theories/Core{n}Assumptions.v")
                self.assertEqual(
                    (record["member"], record["status"], record["lean_targets"]),
                    (f"core{n}_safety", "mapped-audit", [f"Core{n}.core{n}_safety"]))

    def test_core_safety_requires_its_replay_root(self):
        original = (port.FORMAL / "lean/Replay.lean").read_text()
        for n in (1, 2):
            with self.subTest(core=n):
                (self.root / "lean/Replay.lean").write_text(original)
                self.edit("lean/Replay.lean", f"`Core{n}.core{n}_safety", f"`Core{n}.other")
                with self.assertRaisesRegex(
                        ValueError, f"missing required replay.*Core{n}.core{n}_safety"):
                    self.scan()

    def test_core_safety_audit_cannot_be_replaced(self):
        for n in (1, 2):
            with self.subTest(core=n):
                name = f"theories/Core{n}Assumptions.v"
                original = (self.root / name).read_text()
                self.edit(name, f"Print Assumptions core{n}_safety.", "Print Assumptions other.")
                with self.assertRaisesRegex(
                        ValueError, f"mapped root disappeared.*Core{n}Assumptions"):
                    self.scan()
                (self.root / name).write_text(original)

    def test_unresolved_member_stays_unmapped(self):
        name = "theories/OriginsAssumptions.v"
        partial = {"audited": {"origin_safety": "Origins.originSafety",
                               "invalidation_exact": None}}
        with patch.dict(port.GROUPS, {name: partial}):
            status = {r["member"]: (r["status"], r["lean_targets"])
                      for r in self.records(name)}
            self.assertIn((name, "audited"), self.scan())
        self.assertEqual(status["invalidation_exact"], ("unmapped", []))
        self.assertEqual(status["origin_safety"],
                         ("mapped-audit", ["Origins.originSafety"]))

    def test_require_all_finds_no_source_gaps(self):
        result = subprocess.run(
            [sys.executable, str(Path(port.__file__).resolve()), "--require-all"],
            cwd=Path(port.__file__).resolve().parent.parent,
            capture_output=True, text=True, check=False)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertRegex(result.stdout, r"\b0 pending\b")
        self.assertRegex(result.stdout, r"\b0 unmapped\b")
        self.assertNotIn("unused mapping", result.stderr)
        self.assertNotIn("Traceback", result.stderr)

    def test_ghost_mapping(self):
        with patch.dict(port.MAP, {"nobody_audits_this": "Core0.core0_safety"}):
            with self.assertRaisesRegex(ValueError, "unused mapping"):
                self.scan()


    def test_case_groups_map_exact_replay_roots_and_single_leaf_removal_is_pending(self):
        pending = self.scan()
        for module, count in [("LastCases", 15), ("DropCases", 12)]:
            source = f"theories/{module}Assumptions.v"
            records = self.records(source)
            self.assertEqual(len(records), count)
            self.assertNotIn((source, "audited"), pending)
            for record in records:
                owner, _, name = record["member"].rpartition(".")
                namespace = "Live" if owner == "Live" else f"Core0.{owner or module}"
                first, *rest = name.split("_")
                target = first + "".join(word.capitalize() for word in rest)
                self.assertEqual(record["status"], "mapped-audit")
                self.assertEqual(record["lean_targets"], [f"{namespace}.{target}"])

        groups = {name: dict(group) for name, group in port.GROUPS.items()}
        drop = "theories/DropCasesAssumptions.v"
        groups[drop] = {kind: dict(members) for kind, members in groups[drop].items()}
        groups[drop]["audited"]["Lifetime.plan_exact"] = None
        with patch.dict(port.__dict__, {"GROUPS": groups}):
            pending = self.scan()
            self.assertIn((drop, "audited"), pending)
            record = next(r for r in self.records(drop)
                          if r["member"] == "Lifetime.plan_exact")
            self.assertEqual(record["status"], "unmapped")
            self.assertEqual(record["lean_targets"], [])


class Since(unittest.TestCase):
    def setUp(self):
        tmp = TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.repo = Path(tmp.name)
        git(self.repo, "init", "-q")
        (self.repo / "formal").mkdir()
        (self.repo / "formal/old name.v").write_text("Definition a := 1.\n" * 20)
        self.first = commit(self.repo, "first")
        git(self.repo, "mv", "formal/old name.v", "formal/new.v")
        (self.repo / "compiler.rs").write_text("fn main() {}\n")
        self.upstream = commit(self.repo, "upstream")
        (self.repo / "topic.txt").write_text("topic only\n")
        commit(self.repo, "topic")

    def test_rename_keeps_both_paths_through_named_commit(self):
        rows = port.since_delta(self.first, through=self.upstream, repo=self.repo)
        self.assertIn(("R100", "formal/old name.v", "formal/new.v"), rows)
        self.assertIn(("A", "compiler.rs"), rows)
        self.assertNotIn(("A", "topic.txt"), rows)

    def test_through_defaults_to_head(self):
        self.assertIn(("A", "topic.txt"), port.since_delta(self.first, repo=self.repo))

    def test_unknown_revisions(self):
        for since, through in (("deadbeefdeadbeef", "HEAD"), (self.first, "nope")):
            with self.subTest(since=since, through=through):
                with self.assertRaises(subprocess.CalledProcessError):
                    port.since_delta(since, through=through, repo=self.repo)

    def test_through_requires_since(self):
        with redirect_stderr(StringIO()), self.assertRaises(SystemExit) as raised:
            port.main(["--through", "HEAD"])
        self.assertEqual(raised.exception.code, 2)


if __name__ == "__main__":
    unittest.main()
