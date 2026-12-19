"""Replay the supported part of census_scoped_parameters with ordinary og.

The original upstream census fixture has unsupported functions and locals.
Keep all of its supported functions' bodies, omit the unsupported functions,
and use an empty main. No census graph or stand-in is used for proof inputs.
"""
import os
from pathlib import Path
import subprocess
import sys
import tempfile

import check
import suite

COMMON = """scoped struct Lex {
    src: str,
    pos: usize,
    names: List[String],
}

fn more(l: Lex) -> bool {
    l.pos < l.src.len()
}

fn advance(mut l: Lex) {
    if more(l) {
        l.pos += 1
    }
}

fn whole(mut l: Lex) -> str {
    l.src
}

"""

GROW = """fn grow(mut l: Lex) -> usize {
    for s in l.names {
        l.names.push(s.clone())
    }
    l.pos
}

"""
CASES = {"OgScopedGood": ("", "true"), "OgScopedBad": (GROW, "false")}
LOCATION = (3, 20)


def compile_rocq(path):
    subprocess.run(["rocq", "compile", "-q", "-Q", check.FORMAL / "theories", "Core0",
                    "-Q", ".", "ScopedParameters", path], check=True)


def replay(compiler):
    trial = [check.PRELUDE, "From Core0 Require OgRejected.\n"]
    expected = {}
    locations = {}
    for mod, (body, verdict) in CASES.items():
        source = Path(mod + ".and")
        source.write_text(COMMON + body + "fn main() {}\n")
        graph = source.with_suffix(".v")
        out = subprocess.run([compiler, "og", "--error-format=short", source],
                             capture_output=True, check=True)
        graph.write_bytes(out.stdout)
        compile_rocq(graph)
        name = "run" + mod
        expected[name] = verdict
        trial.append(f"""From ScopedParameters Require {mod}.
Definition {name} (_ : unit) := GraphHandoff.validate11 {mod}.g {mod}.ifc {mod}.own {mod}.ph {mod}.evidence 0 {mod}.start {mod}.main_rows {mod}.result {mod}.after.
Example same{mod} : {name} tt = {verdict}.
Proof. exact {mod}.verdict. Qed.
""")
        if verdict == "false":
            fn, pc = LOCATION
            if f"rejected at PC {pc} (function {fn})" not in out.stderr.decode():
                raise ValueError(f"unexpected rejection: {out.stderr!r}")
            locations[name] = ("grow", fn, pc)
            args = f"{mod}.g {mod}.own {mod}.ph {mod}.evidence {fn}"
            trial.append(f"""Example location{mod} : OgRejected.only_at {args} {pc} = true.
Proof. vm_compute. reflexivity. Qed.
Example wrong{mod} : OgRejected.only_at {args} {pc+1} = false.
Proof. vm_compute. reflexivity. Qed.
""")
    trial.append('Extraction "trial.json" both lost ' + " ".join(expected) + ".\n")
    Path("Trial.v").write_text("".join(trial))
    compile_rocq("Trial.v")
    if suite.render("trial.json", locations) != set(expected) | {"both", "lost"}:
        raise ValueError("unexpected scoped-parameter extraction")
    if Path("Engine.lean").read_bytes() != (check.LEAN / "Pilot/Validator.lean").read_bytes():
        raise ValueError("scoped-parameter validator differs from the checked validator")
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
