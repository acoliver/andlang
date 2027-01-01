"""Exact upstream #385 operand completion delta; no historical proof changes."""
import argparse
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile

from discard_view_delta import ROOT, blob_id, run

HERE = Path(__file__).resolve().parent
PINS = {
  "compiler/src/emit_call.and": "86210c3668c25e6221924f8979d3f67ed33f6184",
  "compiler/src/emit_expr.and": "f11203c95cb9674362ad75e9abce071f0b1ede74",
  "stage0/src/emit_c/expr.rs": "b17c19a77c847463a374b67de5e0639ddd6e80e6",
  "stage0/tests/interpreter.rs": "d2ba98b2d97ae4676c7092694f2ffbaca886573b",
  "stage0/tests/self_host.rs": "372f81937aff9b6186295d63c46ed69c6974461a",
  "tests/run/expr/operand_never_finishes.and": "4efd178b473f4a30612a9e6951e7837bb2464914",
  "tests/run/expr/operand_never_finishes.out": "1d6b7700ffc2259f47d8694b855b757b2b2188f8"
}
CASE = ROOT / "tests/run/expr/operand_never_finishes.and"

def check_pins():
    for name, want in PINS.items():
        got = blob_id((ROOT / name).read_bytes())
        if got != want:
            raise ValueError(f"upstream input drift: {name}: {got} != {want}")
    print(f"MATCH {len(PINS)} exact upstream path identities", flush=True)

def lean_check():
    source = HERE / "OperandNeverDelta.lean"
    if re.search(r"\b(?:axiom|unsafe|partial|sorry|admit)\b", source.read_text()):
        raise ValueError("source-level proof escape")
    version = subprocess.check_output(["lean", "--version"], text=True)
    if not version.startswith("Lean (version 4.10.0,"):
        raise ValueError(f"Lean 4.10.0 required: {version}")
    with tempfile.TemporaryDirectory(prefix="operand-never-lean-") as temp:
        tmp = Path(temp)
        for name in ("OperandNeverDelta.lean", "OperandNeverDeltaStatements.lean",
                     "OperandNeverDeltaReplay.lean"):
            shutil.copyfile(HERE / name, tmp / name)
        (tmp / "Wrong.lean").write_text(
            "import OperandNeverDelta\nopen OperandNeverDelta\n"
            "example : emitsEnclosing (scan [⟨false, .never⟩] []) = true :=\n"
            "  no_enclosing_after_abrupt [] [] false []\n")
        env = dict(os.environ, LEAN_PATH=str(tmp))
        def lean(*args):
            return subprocess.run(["lean", "-j1", "-DwarningAsError=true", *args],
                                  cwd=tmp, env=env, capture_output=True, timeout=300)
        for args in (("-o", "OperandNeverDelta.olean", "OperandNeverDelta.lean"),
                     ("OperandNeverDeltaStatements.lean",),
                     ("--run", "OperandNeverDeltaReplay.lean")):
            r = lean(*args)
            print(r.stdout.decode(), end="")
            if r.returncode or r.stderr:
                raise RuntimeError((args, r.returncode, r.stderr))
        wrong = lean("Wrong.lean")
        if wrong.returncode != 1 or b"type mismatch" not in wrong.stdout + wrong.stderr:
            raise ValueError("reversed enclosing emission statement did not fail")
        print("Frozen statements and reversed abrupt-operand control passed.")

def runtime(compiler, stage0):
    expected = CASE.with_suffix(".out").read_bytes()
    c_outputs = []
    for label, binary in (("self-hosted", compiler), ("stage0", stage0)):
        for command in ("check", "emit-c", "interp", "run"):
            r = run(binary, command, CASE)
            if r.returncode or r.stderr:
                raise RuntimeError((label, command, r.returncode, r.stderr))
            if command == "check":
                assert r.stdout == b"", (label, command, r.stdout)
            elif command == "emit-c":
                assert r.stdout, (label, command)
                c_outputs.append(r.stdout)
            else:
                assert r.stdout == expected, (label, command, r.stdout, expected)
            print(f"MATCH {label} {command}: {CASE.name}", flush=True)
    assert c_outputs[0] == c_outputs[1], "C emission parity mismatch"
    print("MATCH stage0 and self-hosted C bytes")
    r = run(compiler, "core", CASE)
    if r.returncode or r.stderr or not r.stdout:
        raise RuntimeError(("core", r.returncode, r.stderr))
    print("MATCH checked Core export (observation only)")

def graph(compiler):
    from foreign_calls import replay
    failures = []
    for command in ("og", "oc"):
        r = run(compiler, command, CASE)
        verdicts = re.findall(rb"main_rows result after = (true|false)\.", r.stdout)
        if r.returncode or r.stderr or verdicts != [b"true"]:
            failures.append(f"{command}: status {r.returncode}; {r.stderr.decode(errors='replace').splitlines()[:1]}")
            continue
        with tempfile.TemporaryDirectory(prefix="operand-never-graph-") as temp:
            cwd = Path.cwd()
            try:
                os.chdir(temp)
                replay([(CASE.stem, "true", r.stdout)])
            finally:
                os.chdir(cwd)
        print(f"KERNEL concrete caller graph replayed ({command})")
        return
    raise RuntimeError("PENDING ordinary graph export: " + "; ".join(failures))

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("compiler", nargs="?", type=Path)
    parser.add_argument("--stage0", type=Path)
    parser.add_argument("--pins-only", action="store_true")
    parser.add_argument("--lean", action="store_true")
    parser.add_argument("--graphs", action="store_true")
    args = parser.parse_args()
    check_pins()
    if args.pins_only:
        return
    if args.lean:
        lean_check()
    elif args.graphs:
        graph(args.compiler.resolve(strict=True))
    else:
        runtime(args.compiler.resolve(strict=True), args.stage0.resolve(strict=True))

if __name__ == "__main__":
    main()
