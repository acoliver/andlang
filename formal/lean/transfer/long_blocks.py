"""Replay stage0/tests/ownership_graph.rs::long_block_last_read with ANDC."""
import os
from pathlib import Path
import subprocess
import sys
import tempfile

import check
import suite


# Mirror the 128 intervening statements. Pin PCs independently of diagnostics.
CASES = {
    "Released": ("", "println(v)\n    s.clear()", None),
    "Later": ("", "s.clear()\n    println(v)", 138),
    "Deferred": ("defer { println(v) }", "s.clear()", 139),
}


def compile_rocq(path):
    subprocess.run(["rocq", "compile", "-q", "-Q", check.FORMAL / "theories", "Core0",
                    "-Q", ".", "LongBlocks", path], check=True)


def generate(compiler):
    trial = [check.PRELUDE, "From Core0 Require OgRejected.\n"]
    expected = {}
    locations = {}
    gap = "    count = count + 1\n" * 128
    for case, (early, end, pc) in CASES.items():
        mod = "OgLong" + case
        name = "run" + mod
        source = Path(mod + ".and")
        source.write_text(f"""fn main() {{
    var s = "a".to_string()
    const v = s.as_str()
    var count: i64 = 0
    {early}
    println(v)
{gap}    {end}
}}
""")
        # Never use og-census here. It can substitute a stand-in.
        out = subprocess.run([compiler, "og", "--error-format=short", source],
                             capture_output=True, check=True)
        graph = source.with_suffix(".v")
        graph.write_bytes(out.stdout)
        compile_rocq(graph)
        verdict = "true" if pc is None else "false"
        expected[name] = verdict
        trial.append(f"""From LongBlocks Require {mod}.
Definition {name} (_ : unit) := GraphHandoff.validate11 {mod}.g {mod}.ifc {mod}.own {mod}.ph {mod}.evidence 0 {mod}.start {mod}.main_rows {mod}.result {mod}.after.
Example same{mod} : {name} tt = {verdict}.
Proof. exact {mod}.verdict. Qed.
""")
        if pc is not None:
            if f"rejected at PC {pc} (function 0)" not in out.stderr.decode():
                raise ValueError(f"unexpected rejection for {mod}: {out.stderr!r}")
            locations[name] = (case, 0, pc)
            args = f"{mod}.g {mod}.own {mod}.ph {mod}.evidence 0"
            trial.append(f"""Example location{mod} : OgRejected.only_at {args} {pc} = true.
Proof. vm_compute. reflexivity. Qed.
Example wrong{mod} : OgRejected.only_at {args} {pc+1} = false.
Proof. vm_compute. reflexivity. Qed.
""")
    trial.append('Extraction "trial.json" both lost ' + " ".join(expected) + ".\n")
    Path("Trial.v").write_text("".join(trial))
    compile_rocq("Trial.v")
    return expected, locations


def replay(compiler):
    expected, locations = generate(compiler)
    if suite.render("trial.json", locations) != set(expected) | {"both", "lost"}:
        raise ValueError("unexpected long-block extraction")
    if Path("Engine.lean").read_bytes() != (check.LEAN / "Pilot/Validator.lean").read_bytes():
        raise ValueError("long-block validator differs from the checked validator")
    os.environ["LEAN_PATH"] = str(Path.cwd())
    subprocess.run(["lean", "-DwarningAsError=true", "-o", "Engine.olean", "Engine.lean"], check=True)
    for name, verdict in expected.items():
        if check.run(name, verdict, replay=True) != verdict:
            raise ValueError(f"verdict mismatch for {name}")
        print(f"{name} replayed: {verdict}", flush=True)


if __name__ == "__main__":
    sys.setrecursionlimit(20000)
    compiler = Path(os.environ["ANDC"]).resolve(strict=True)
    with tempfile.TemporaryDirectory() as work:
        os.chdir(work)
        replay(compiler)
