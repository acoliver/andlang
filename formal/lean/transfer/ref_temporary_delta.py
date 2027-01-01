"""New upstream ref-temporary move admission at 5cbe7a42.

Reference lemmas, actual source diagnostics, runtime execution and graph
replay are separate evidence. Rejected fixtures are never executed.
"""
import argparse
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile

from discard_view_delta import ROOT, blob_id, diagnostic_rows, expected_rows, run

HERE = Path(__file__).resolve().parent
PINS = {
    "compiler/src/body.and": "89e79e692791ef7870ae6af24e12684425c49455",
    "compiler/src/check_borrow.and": "6335dfda5579477c0945609fddfd27ba86aefa10",
    "compiler/src/check_cast.and": "2f90d3168f7cdb77276d24c1bbe98edbe61ebf2d",
    "compiler/src/flow.and": "20f0621571927f460c26d41c7f843c75f65fe971",
    "compiler/src/ir.and": "1d5755a1bac8c07bb5762f9913a14d3784db7a3f",
    "stage0/src/check/expr.rs": "3f7f4c7643a47fe848c6cb3fd35b0c84d80bcab0",
    "stage0/src/check/finish.rs": "7e6a31ed401b3c90cf149b24c169d3d4e3db8a0e",
    "stage0/src/check/index.rs": "f4d36622bd216b800ba153aebf7668d975991c8a",
    "stage0/src/check/infer.rs": "7458f8981374e115819aecd3b5f76ac5fbed1a7d",
    "stage0/src/check/mod.rs": "1e8e6e99ead8d3f8374d4936587a7c0f1b516484",
    "stage0/src/check/program.rs": "a330cdf9c89b2ea709fe625972aa1fe8980248e0",
    "stage0/src/flow/mod.rs": "da20da83d316865a6516fa5e6378b1f67671ed2c",
    "stage0/src/ir/mod.rs": "2b50386f310100329382a94f8000096a3132f7e4",
    "stage0/tests/interpreter.rs": "126eb8214597a6b8b82fa9b25019fac1a4b8e462",
    "stage0/tests/module_parity.rs": "8d868852235d027001f75fd6feb30f0adcd32a3e",
    "stage0/tests/ownership_still.rs": "aec96af2810db4983fe984d3a24b77aa31abe08a",
    "stage0/tests/self_host.rs": "8d521c29a6c697e8813cddd4ef6102ed4e07a1b4",
    "tests/compile_fail/own/move_ref_temporary.and": "90d5a4f60a3fbfbb3d4b29d8bdab20b932d1f36b",
    "tests/compile_fail/own/move_ref_temporary_unmarked.and": "924ba37cc51539da34aa067fd730b0272649d6ad",
    "tests/run/own/ref_temporary_controls.and": "c05d386840874403387767b19c1099a406db68f1",
    "tests/run/own/ref_temporary_controls.out": "f87424fb65646a44d010124810cdb94bd00d4354"
}
BAD = (
    "tests/compile_fail/own/move_ref_temporary.and",
    "tests/compile_fail/own/move_ref_temporary_unmarked.and",
)
GOOD = "tests/run/own/ref_temporary_controls.and"
PREVIOUS_PENDING = (
    "tests/run/stmt/discarded_pattern.and",
    "tests/run/own/condition_temporary_controls.and",
    "tests/run/own/result_temporary_controls.and",
    "tests/run/own/returned_view_controls.and",
)


def check_pins():
    for name, want in PINS.items():
        got = blob_id((ROOT / name).read_bytes())
        if got != want:
            raise ValueError(f"upstream input drift: {name}: {got} != {want}")
    print(f"MATCH {len(PINS)} exact upstream path identities", flush=True)


def lean_check():
    source = (HERE / "RefTemporaryDelta.lean").read_text()
    if re.search(r"\b(?:axiom|unsafe|partial|sorry|admit)\b", source):
        raise ValueError("source-level proof escape")
    version = subprocess.check_output(["lean", "--version"], text=True)
    if not version.startswith("Lean (version 4.10.0,"):
        raise ValueError(f"Lean 4.10.0 required: {version}")
    with tempfile.TemporaryDirectory(prefix="ref-temp-lean-") as work:
        tmp = Path(work)
        for filename in ("RefTemporaryDelta.lean", "RefTemporaryDeltaStatements.lean",
                         "RefTemporaryDeltaReplay.lean"):
            shutil.copyfile(HERE / filename, tmp / filename)
        (tmp / "Wrong.lean").write_text(
            "import RefTemporaryDelta\nopen RefTemporaryDelta\n"
            "example : explicitAllowed (bindTemporary false) = true :=\n"
            "  (both_temporary_bindings_reject false).1\n")
        env = dict(os.environ, LEAN_PATH=str(tmp))
        def lean(*args):
            return subprocess.run(["lean", "-DwarningAsError=true", *args],
                                  cwd=tmp, env=env, capture_output=True, timeout=300)
        def require(result):
            if result.returncode or result.stderr:
                raise RuntimeError((result.args, result.returncode, result.stdout, result.stderr))
            print(result.stdout.decode(), end="")
        require(lean("-o", "RefTemporaryDelta.olean", "RefTemporaryDelta.lean"))
        require(lean("RefTemporaryDeltaStatements.lean"))
        require(lean("--run", "RefTemporaryDeltaReplay.lean"))
        wrong = lean("Wrong.lean")
        if wrong.returncode != 1 or b"type mismatch" not in wrong.stdout + wrong.stderr:
            raise ValueError("reversed temporary-ownership control did not fail by type mismatch")
        print("Frozen statements and reversed temporary-ownership negative control passed.")


def runtime(compiler):
    failures = []
    for name in BAD:
        path = ROOT / name
        expected = expected_rows(path)
        r = run(compiler, "check", path)
        try:
            assert (r.returncode, r.stdout, diagnostic_rows(path, r)) == (1, b"", expected)
            print(f"MATCH check {name}: {len(expected)} exact diagnostics", flush=True)
        except (AssertionError, ValueError) as exc:
            failures.append(f"{name}: diagnostic mismatch: {exc}")
    path = ROOT / GOOD
    expected = path.with_suffix(".out").read_bytes()
    r = run(compiler, "check", path)
    if (r.returncode, r.stdout, r.stderr) != (0, b"", b""):
        failures.append(f"{GOOD}: legal source check mismatch")
        return failures
    print(f"MATCH check {GOOD}", flush=True)
    for command in ("core", "interp", "run"):
        r = run(compiler, command, path)
        good = (r.returncode == 0 and not r.stderr and
                (bool(r.stdout) if command == "core" else r.stdout == expected))
        if good:
            print(f"MATCH {command} {GOOD}", flush=True)
        else:
            failures.append(f"{GOOD}: {command} mismatch, status {r.returncode}")
    return failures


def graphs(compiler):
    from foreign_calls import replay
    failures = []
    for name in (GOOD, *PREVIOUS_PENDING):
        path = ROOT / name
        valid = run(compiler, "check", path)
        if (valid.returncode, valid.stdout, valid.stderr) != (0, b"", b""):
            failures.append(f"{name}: unexpectedly failed source check")
            continue
        attempts = []
        for command in ("og", "oc"):
            r = run(compiler, command, path)
            verdicts = re.findall(rb"main_rows result after = (true|false)\.", r.stdout)
            if r.returncode != 0 or r.stderr or verdicts != [b"true"]:
                details = r.stderr.decode("utf-8", "replace").splitlines()
                attempts.append(f"{command}: status {r.returncode}; {details[:1]}")
                continue
            try:
                with tempfile.TemporaryDirectory(prefix="ref-temp-graph-") as work:
                    cwd = Path.cwd()
                    old_lean_path = os.environ.get("LEAN_PATH")
                    try:
                        os.chdir(work)
                        replay([(path.stem, "true", r.stdout)])
                    finally:
                        os.chdir(cwd)
                        if old_lean_path is None:
                            os.environ.pop("LEAN_PATH", None)
                        else:
                            os.environ["LEAN_PATH"] = old_lean_path
                print(f"KERNEL concrete caller graph replayed: {name} ({command})", flush=True)
                break
            except (AssertionError, OSError, ValueError, subprocess.SubprocessError) as exc:
                attempts.append(f"{command}: kernel replay failed: {exc}")
        else:
            failures.append(f"{name}: " + "; ".join(attempts))
    return failures


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("compiler", nargs="?", type=Path)
    ap.add_argument("--pins-only", action="store_true")
    ap.add_argument("--lean", action="store_true")
    ap.add_argument("--graphs", action="store_true")
    args = ap.parse_args()
    check_pins()
    if args.pins_only:
        return
    if args.lean:
        lean_check()
        return
    if not args.compiler:
        ap.error("compiler required")
    compiler = args.compiler.resolve(strict=True)
    failed = graphs(compiler) if args.graphs else runtime(compiler)
    for error in failed:
        print("PENDING", error, flush=True)
    if failed:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
