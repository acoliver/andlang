"""Exact new #372/#374 reference-loan transfer, plus #385 runtime retry.

Only accepted upstream controls are executed. Rejected fixtures are checked
without execution. Concrete graph observations are not checker soundness.
"""
import argparse
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile

from discard_view_delta import ROOT, blob_id, run, diagnostic_rows, expected_rows

HERE = Path(__file__).resolve().parent
PINS = {
    "compiler/src/borrow.and": "f800f57c0beb2104f41c4e87812a8a0fa7304401",
    "compiler/src/borrow_capture.and": "b6bfa89794865838e2ab6d9d37d29cffcb589d55",
    "compiler/src/borrow_conflict.and": "8471e8d6ca5713893ef0664add550c52898d86a0",
    "compiler/src/borrow_expr.and": "5fff0d085d997dc3c16fdba7b36d538bbdd79c12",
    "compiler/src/borrow_flow.and": "a084857658897844385110d0aff339395f0b925a",
    "compiler/src/borrow_live_loops.and": "f2d551c100d5eb93904aa2b65d981569db55382b",
    "compiler/src/borrow_places.and": "d38cc2990870d17d92abbc9d62761803ce87a906",
    "compiler/src/borrow_types.and": "a6d2e6b689d6059961c0bf593ceb8a3f7560c338",
    "compiler/src/borrow_views.and": "2c2d14f80d8b06a17a0b0680c3cc519567178dad",
    "compiler/src/borrow_walk.and": "574a02faa6dac957086c9ea2377f6b5ecabf701f",
    "compiler/src/main.and": "cc12afcb1e09273cbd28e3b147d7a6f2f324c4b4",
    "stage0/src/borrow.rs": "ac9121c6ce9d6f91889cac3a51172f84625ea389",
    "stage0/src/borrow/flow.rs": "4f5c9a7ebdf05e5234e1f4519a1b6d856e4edca0",
    "stage0/src/borrow/live/diagnostic.rs": "4cc75378fba7b1fe431fe12d15de49d004934b6c",
    "stage0/src/borrow/live/loops.rs": "4a4dc40eb52f7e3e3265ecb3a49286e339367d5c",
    "stage0/src/borrow/live/places.rs": "7e88a7cc68190543cafb32d139b0aede94b6fbe9",
    "stage0/src/borrow/pattern.rs": "42a8ec22a5d7f6f935fd657ded61b139efbdf609",
    "stage0/tests/interpreter.rs": "0c8bb2e5c3c3759430d4aad20a01c671a0acc259",
    "stage0/tests/module_parity.rs": "1d758c78ab276bce626a6ef9958c90e347fc9c56",
    "stage0/tests/self_host.rs": "7b7cd3abcae65608d09bf4790cd05639d1cb4721",
    "tests/compile_fail/own/ref_chain_field_freed.and": "6bbdad5add72987ac9833fbe983c12b5ad15742a",
    "tests/compile_fail/own/ref_reassigned_freed.and": "230b5efa4531fbb517cdef10e41e778a6fec56ed",
    "tests/compile_fail/own/ref_reassigned_later.and": "723808b322f0a2275457ab666adc6d6a7143ba40",
    "tests/run/own/ref_chain_field_controls.and": "465324042ce5bb0b958ebc2db6144e1ad2e2f429",
    "tests/run/own/ref_chain_field_controls.out": "3bb946f2b0df74ae7dd477c1eca40cfdff6c98f3",
    "tests/run/own/ref_reassigned_controls.and": "6ebf29c0ad568937d30071b7ffa5e1020b412659",
    "tests/run/own/ref_reassigned_controls.out": "3207a9247a6e4d965371f999da2a054c8efb1395",
    "tests/run/own/ref_reassigned_later_controls.and": "fd1594e5bb8d579412f1ba94ae38dd39f10d52e4",
    "tests/run/own/ref_reassigned_later_controls.out": "c42b35dbda96a604e7cf221e134217c1d2db83dc",
    "tests/run/expr/operand_never_finishes.and": "4efd178b473f4a30612a9e6951e7837bb2464914",
    "tests/run/expr/operand_never_finishes.out": "1d6b7700ffc2259f47d8694b855b757b2b2188f8"
}
# #379 changes only the three aggregate fixture-count gates in the original
# reference-flow cohort. Preserve PINS as the original main identities.
SUPERSEDING_GATE_PINS = {
    "stage0/tests/interpreter.rs": "43c7714af230e4da4281e613ffd4a8d9fd127c4c",
    "stage0/tests/module_parity.rs": "0eee23a9f6207029754766f8f6e031f80284a718",
    "stage0/tests/self_host.rs": "cbea53d0175aed9073ab2528b7a17168a083fabc"
}

CHECKS = tuple(p for p in PINS if p.startswith("tests/compile_fail/"))
RUNS = tuple(p for p in PINS if p.startswith("tests/run/") and p.endswith(".and"))

def check_pins():
    for name, original in PINS.items():
        want = SUPERSEDING_GATE_PINS.get(name, original)
        got = blob_id((ROOT / name).read_bytes())
        if got != want:
            raise ValueError(f"upstream input drift: {name}: {got} != {want}")
    print(f"MATCH {len(PINS)} reference-flow path identities (including three reviewed #379 gate updates)", flush=True)

def lean_check():
    source = HERE / "RefLoanFlowDelta.lean"
    if re.search(r"\b(?:axiom|unsafe|partial|sorry|admit)\b", source.read_text()):
        raise ValueError("source-level proof escape")
    version = subprocess.check_output(["lean", "--version"], text=True)
    if not version.startswith("Lean (version 4.10.0,"):
        raise ValueError(f"Lean 4.10.0 required: {version}")
    with tempfile.TemporaryDirectory(prefix="ref-loan-lean-") as temp:
        tmp = Path(temp)
        for name in ("RefLoanFlowDelta.lean", "RefLoanFlowDeltaStatements.lean",
                     "RefLoanFlowDeltaReplay.lean"):
            shutil.copyfile(HERE / name, tmp / name)
        controls = {
            "WrongJoin": "example : mergeFlag (some false) (some true) = some true :=\n"
                         "  joined_any_opaque_left (some true)\n",
            "WrongProjection": "example : project ⟨⟨0, []⟩, false⟩ [1] true true = ⟨⟨0, [1]⟩, true⟩ :=\n"
                               "  opaque_stays_outer ⟨0, []⟩ [1] true true\n",
        }
        env = dict(os.environ, LEAN_PATH=str(tmp))
        def lean(*args):
            return subprocess.run(["lean", "-j1", "-DwarningAsError=true", *args],
                                  cwd=tmp, env=env, capture_output=True, timeout=300)
        for args in (("-o", "RefLoanFlowDelta.olean", "RefLoanFlowDelta.lean"),
                     ("RefLoanFlowDeltaStatements.lean",),
                     ("--run", "RefLoanFlowDeltaReplay.lean")):
            r = lean(*args)
            print(r.stdout.decode(), end="")
            if r.returncode or r.stderr:
                raise RuntimeError((args, r.returncode, r.stderr, r.stdout))
        for name, body in controls.items():
            (tmp / (name + ".lean")).write_text("import RefLoanFlowDelta\nopen RefLoanFlowDelta\n" + body)
            Wrong = lean(name + ".lean")
            if Wrong.returncode != 1 or b"type mismatch" not in Wrong.stdout + Wrong.stderr:
                raise ValueError(f"reversed negative control did not fail: {name}")
            print(f"REJECT {name}", flush=True)

def runtime(compiler, stage0):
    failed = []
    for name in CHECKS:
        path = ROOT / name
        want = expected_rows(path)
        for label, binary in (("self-hosted", compiler), ("stage0", stage0)):
            r = run(binary, "check", path)
            try:
                assert (r.returncode, r.stdout, diagnostic_rows(path, r)) == (1, b"", want)
                print(f"MATCH {label} {name}: {len(want)} diagnostics", flush=True)
            except (AssertionError, ValueError) as exc:
                failed.append(f"{label} {name}: diagnostic mismatch: {exc}")
    for name in RUNS:
        path = ROOT / name
        expected = path.with_suffix(".out").read_bytes()
        c_outputs = []
        for label, binary in (("self-hosted", compiler), ("stage0", stage0)):
            commands = ("check", "emit-c", "interp", "run", "core") if label == "self-hosted" else ("check", "emit-c", "run")
            for command in commands:
                r = run(binary, command, path)
                ok = r.returncode == 0 and not r.stderr
                if command == "check":
                    ok = ok and not r.stdout
                elif command in ("emit-c", "core"):
                    ok = ok and bool(r.stdout)
                    if command == "emit-c" and ok:
                        c_outputs.append(r.stdout)
                else:
                    ok = ok and r.stdout == expected
                if ok:
                    print(f"MATCH {label} {command} {name}", flush=True)
                else:
                    failed.append(f"{label} {command} {name}: status {r.returncode}, {r.stderr[:200]!r}")
        if len(c_outputs) == 2 and c_outputs[0] == c_outputs[1]:
            print(f"MATCH independent C bytes {name}", flush=True)
        else:
            failed.append(f"{name}: C parity not established")
    return failed

def graphs(compiler):
    from foreign_calls import replay
    failed = []
    for name in (*CHECKS, *RUNS):
        path = ROOT / name
        want = "false" if name in CHECKS else "true"
        reasons = []
        for command in ("og", "oc"):
            r = run(compiler, command, path)
            verdicts = re.findall(rb"main_rows result after = (true|false)\.", r.stdout)
            if r.returncode or r.stderr or verdicts != [want.encode()]:
                reasons.append(f"{command}: status {r.returncode}, verdicts {verdicts}, {r.stderr[:200]!r}")
                continue
            try:
                with tempfile.TemporaryDirectory(prefix="ref-loan-graph-") as temp:
                    cwd = Path.cwd()
                    try:
                        os.chdir(temp)
                        replay([(path.stem, want, r.stdout)])
                    finally:
                        os.chdir(cwd)
                print(f"KERNEL concrete graph replayed {name} via {command}", flush=True)
                break
            except (AssertionError, OSError, ValueError, subprocess.SubprocessError) as exc:
                reasons.append(f"{command}: replay failed: {exc}")
        else:
            failed.append(f"{name}: " + "; ".join(reasons))
    return failed

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("compiler", nargs="?", type=Path)
    p.add_argument("--stage0", type=Path)
    p.add_argument("--pins-only", action="store_true")
    p.add_argument("--lean", action="store_true")
    p.add_argument("--graphs", action="store_true")
    args = p.parse_args()
    check_pins()
    if args.pins_only:
        return
    if args.lean:
        lean_check()
        return
    if not args.compiler or (not args.graphs and not args.stage0):
        p.error("compiler and, for runtime, stage0 required")
    compiler = args.compiler.resolve(strict=True)
    failed = graphs(compiler) if args.graphs else runtime(compiler, args.stage0.resolve(strict=True))
    for reason in failed:
        print("PENDING", reason, flush=True)
    if failed:
        raise SystemExit(1)

if __name__ == "__main__":
    main()
