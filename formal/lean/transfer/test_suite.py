"""Replays run outside formal/lean and must still use its pinned Lean."""
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

# The validator recurses through `termination_by`, which newer Lean releases
# make irreducible, so `rfl` stops evaluating it.
PIN = (Path(__file__).resolve().parents[1] / "lean-toolchain").read_text().strip().rpartition(":v")[2]

SOURCE = """def countdown : Nat → Nat
  | 0 => 0
  | n+1 => countdown n
termination_by n => n
theorem verdict : countdown 2 = {} := by rfl
"""

REPLAY = """import subprocess, sys
sys.path.insert(0, sys.argv[1])
import suite
subprocess.run(["lean", "--version"], check=True)
sys.exit(subprocess.run(["lean", "-DwarningAsError=true", "Verdict.lean"]).returncode)
"""

# Any other failure, such as a parse error or a missing module, is not a verdict.
MISMATCH = """Verdict.lean:5:40: error: The rfl tactic failed. Possible reasons:
- The goal is not a reflexive relation (neither `=` nor a relation with a @[refl] lemma).
- The arguments of the relation are not equal.
Try using the reflexivity lemma for your relation explicitly, e.g. `exact Eq.refl _` or
`exact HEq.rfl` etc.
⊢ countdown 2 = 1
"""


class ReplayToolchain(unittest.TestCase):
    def test_replay_outside_the_project_keeps_true_and_false_verdicts(self):
        env = {k: v for k, v in os.environ.items() if k != "ELAN_TOOLCHAIN"}
        for value, expected in (("0", (0, "")), ("1", (1, MISMATCH))):
            with self.subTest(value=value), tempfile.TemporaryDirectory() as tmp:
                Path(tmp, "Verdict.lean").write_text(SOURCE.format(value))
                proc = subprocess.run(
                    [sys.executable, "-B", "-c", REPLAY, str(Path(__file__).resolve().parent)],
                    cwd=tmp, env=env, capture_output=True, text=True, timeout=120)
                version, _, diagnostics = proc.stdout.partition("\n")
                self.assertTrue(version.startswith(f"Lean (version {PIN},"), proc.stdout + proc.stderr)
                self.assertEqual((proc.returncode, diagnostics), expected, proc.stderr)


if __name__ == "__main__":
    unittest.main()
