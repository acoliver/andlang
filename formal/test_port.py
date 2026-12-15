"""Fail-closed checks for the migration inventory, independent of either prover."""
from contextlib import redirect_stdout
from io import StringIO
from pathlib import Path
from tempfile import TemporaryDirectory
import unittest
import port


class Inventory(unittest.TestCase):
    def setUp(self):
        tmp = TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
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

    def test_unrelated_root_with_same_name(self):
        name = "theories/NewAssumptions.v"
        (self.root / name).write_text("Print Assumptions core0_safety.\n")
        with (self.root / "_CoqProject").open("a") as manifest:
            manifest.write("\n" + name + "\n")
        self.assertIn((name, "core0_safety"), self.scan())

    def test_missing_kernel_root(self):
        replay = self.root / "lean/Replay.lean"
        replay.write_text(replay.read_text().replace("`Core0.core0_safety", "`Core0.other"))
        with self.assertRaisesRegex(ValueError, "missing required replay"):
            self.scan()

    def test_missing_evidence(self):
        report = self.root / "pilot/ReportAssumptions.v"
        report.write_text(report.read_text().replace("Print Assumptions report_evidence_1.", ""))
        with self.assertRaisesRegex(ValueError, "report aliases"):
            self.scan()

    def test_missing_manifest_input(self):
        (self.root / "theories/Syntax.v").unlink()
        with self.assertRaisesRegex(ValueError, "unexpected manifest"):
            self.scan()


if __name__ == "__main__":
    unittest.main()
