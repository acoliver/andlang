"""Kernel replay a group of rendered graphs without rechecking Engine per case.

Each case retains its generated operands, reduction proof and any pinned
rejection controls. All proofs are elaborated and replayed in a fresh kernel
over Std. Compiled Lean execution is checked separately for every verdict.
"""
from pathlib import Path
import re
import subprocess
import os
import suite

HERE = Path(__file__).resolve().parent


def replay(name, expected, locations=None):
    if not expected:
        raise ValueError("empty graph batch")
    roots, checks = [], []
    parts = [suite.CASE]
    for graph, want in expected.items():
        if not re.fullmatch(r"\w+", graph) or want not in ("true", "false"):
            raise ValueError(graph)
        body = Path(graph + ".lean").read_text()
        if not body.startswith(suite.CASE):
            raise ValueError(f"unexpected graph header {graph}")
        body = body[len(suite.CASE):]
        body, count = re.subn(r"^def main : IO Unit := IO.println .*\n", "", body, flags=re.M)
        if count != 1:
            raise ValueError(f"missing executable entry {graph}")
        # A rendered file may already have the exact verdict theorem from
        # a prior isolated run; always require the independently pinned one.
        body = re.sub(r"^theorem verdict :.*\n", "", body, flags=re.M)
        ns = "Batch_" + graph
        parts.extend([f"namespace {ns}\n", body,
                      f"theorem verdict : r_{graph} () = {want} := by rfl\n",
                      f"end {ns}\n"])
        roots.append(f"{ns}.verdict")
        checks.append(f"({ns}.r_{graph} (), {want})")
        if locations and graph in locations:
            control = ["location", "wrongPC"]
            if len(locations[graph]) == 4:
                control.extend(["wrongPC2", "singlePC1", "singlePC2"])
            roots.extend(f"{ns}.{r}" for r in control)
    parts.append("def main : IO Unit := do\n")
    parts.append("  for (got, want) in [" + ", ".join(checks) + "] do\n")
    parts.append('    unless got == want do throw (IO.userError "compiled verdict disagreement")\n')
    parts.append('  IO.println "Compiled batch verdicts matched"\n')
    path = Path(name + ".lean")
    path.write_text("".join(parts))
    flags = ["lean", "-DwarningAsError=true", "-j1", "-s65536"]
    subprocess.run([*flags, "-o", name + ".olean", path], check=True, timeout=600)
    subprocess.run([*flags, "--run", path], check=True, timeout=600)
    subprocess.run([*flags, "--run", HERE / "ReplayBatch.lean", name, *roots],
                   check=True, timeout=600)
