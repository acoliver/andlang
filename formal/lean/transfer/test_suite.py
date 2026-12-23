"""Replays run outside formal/lean and must still use its pinned Lean."""
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

# The validator recurses through `termination_by`, which newer Lean releases
# make irreducible, so `rfl` stops evaluating it.
SOURCE = """def countdown : Nat → Nat
  | 0 => 0
  | n+1 => countdown n
termination_by n => n
theorem verdict : countdown 2 = {} := by rfl
"""

REPLAY = """import subprocess, sys
sys.path.insert(0, sys.argv[1])
import suite
sys.exit(subprocess.run(["lean", "-DwarningAsError=true", "Verdict.lean"]).returncode)
"""


class ReplayToolchain(unittest.TestCase):
    def test_replay_outside_the_project_keeps_true_and_false_verdicts(self):
        env = {k: v for k, v in os.environ.items() if k != "ELAN_TOOLCHAIN"}
        for value, accepted in (("0", True), ("1", False)):
            with self.subTest(value=value), tempfile.TemporaryDirectory() as tmp:
                Path(tmp, "Verdict.lean").write_text(SOURCE.format(value))
                proc = subprocess.run(
                    [sys.executable, "-B", "-c", REPLAY, str(Path(__file__).resolve().parent)],
                    cwd=tmp, env=env, capture_output=True, text=True, timeout=120)
                self.assertEqual(proc.returncode == 0, accepted, proc.stdout + proc.stderr)


if __name__ == "__main__":
    unittest.main()
