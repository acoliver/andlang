"""Exact upstream #379 orphan guard delta; independent retry of prior Lean proof.

Legal fixtures alone are executed. An illegal implementation must be rejected
before graph export; that rejection is checker evidence, not a graph proof.
"""
import argparse
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile

from discard_view_delta import ROOT, blob_id, run, diagnostic_rows, expected_rows, expected_output

HERE = Path(__file__).resolve().parent
PINS = {
    "compiler/src/impls.and": "3b3102e9fc01f7deb510e5f9044f568cf3511957",
    "stage0/src/check/impls.rs": "34ceda478f7cdc11b6ac3072d89ac8f4bb475e73",
    "stage0/tests/interpreter.rs": "43c7714af230e4da4281e613ffd4a8d9fd127c4c",
    "stage0/tests/module_parity.rs": "0eee23a9f6207029754766f8f6e031f80284a718",
    "stage0/tests/ownership_graph.rs": "f72c164aa723cf7278d63600107e0d972c07c9da",
    "stage0/tests/self_host.rs": "cbea53d0175aed9073ab2528b7a17168a083fabc",
    "tests/compile_fail/drop/library_type.and": "0b6bc8f875ed6ccfde963c41024a8eb108455695",
    "tests/run/drop/own_types.and": "3e4b46f288b52245457cd717d346633e35c5a6b5"
}
PRIOR_MAIN = "6cf51717238ea03c517026f17e669532ca3f4cd2"
BAD = ROOT / "tests/compile_fail/drop/library_type.and"
GOOD = ROOT / "tests/run/drop/own_types.and"

def check_pins():
    for name, want in PINS.items():
        got = blob_id((ROOT / name).read_bytes())
        if got != want:
            raise ValueError(f"upstream input drift: {name}: {got} != {want}")
    print(f"MATCH {len(PINS)} exact new upstream path identities", flush=True)

def retry_ref_lean():
    import ref_loan_flow_delta as prior
    # The old manifest is retained, including its three old test-count
    # blobs. Verify those exact historical identities and only accept
    # current replacements explicitly pinned by this delta.
    for name, want in prior.PINS.items():
        old = subprocess.check_output(["git", "rev-parse", f"{PRIOR_MAIN}:{name}"],
                                      cwd=ROOT, text=True).strip()
        current = blob_id((ROOT / name).read_bytes())
        if old != want or current != PINS.get(name, want):
            raise ValueError(f"reference retry pin drift: {name}")
    print(f"MATCH {len(prior.PINS)} reference-delta identities with reviewed superseding test counts",
          flush=True)
    prior.lean_check()

def lean_check():
    source = HERE / "DropOrphanDelta.lean"
    if re.search(r"\b(?:axiom|unsafe|partial|sorry|admit)\b", source.read_text()):
        raise ValueError("source-level proof escape")
    version = subprocess.check_output(["lean", "--version"], text=True)
    if not version.startswith("Lean (version 4.10.0,"):
        raise ValueError(f"Lean 4.10.0 required: {version}")
    with tempfile.TemporaryDirectory(prefix="drop-orphan-lean-") as temp:
        tmp = Path(temp)
        for name in ("DropOrphanDelta.lean", "DropOrphanDeltaStatements.lean",
                     "DropOrphanDeltaReplay.lean"):
            shutil.copyfile(HERE / name, tmp / name)
        controls = {
            "WrongOrphan": "example : rejectDrop false (.structType true) = false :=\n"
                          "  package_library_struct\n",
            "WrongOwn": "example : rejectDrop false (.structType false) = true :=\n"
                        "  package_own_struct\n",
        }
        env = dict(os.environ, LEAN_PATH=str(tmp))
        def lean(*args):
            return subprocess.run(["lean", "-j1", "-DwarningAsError=true", *args],
                                  cwd=tmp, env=env, capture_output=True, timeout=300)
        for args in (("-o", "DropOrphanDelta.olean", "DropOrphanDelta.lean"),
                     ("DropOrphanDeltaStatements.lean",),
                     ("--run", "DropOrphanDeltaReplay.lean")):
            r = lean(*args)
            print(r.stdout.decode(), end="")
            if r.returncode or r.stderr:
                raise RuntimeError((args, r.returncode, r.stderr, r.stdout))
        for name, body in controls.items():
            (tmp / (name + ".lean")).write_text("import DropOrphanDelta\nopen DropOrphanDelta\n" + body)
            r = lean(name + ".lean")
            if r.returncode != 1 or b"type mismatch" not in r.stdout + r.stderr:
                raise ValueError(f"reversed negative control did not fail: {name}")
            print(f"REJECT {name}", flush=True)

def reject(compiler, command):
    r = run(compiler, command, BAD)
    want = expected_rows(BAD)
    assert len(want) == 5 and all(row[:2] == ("error", "E0713") for row in want)
    assert (r.returncode, r.stdout, diagnostic_rows(BAD, r)) == (1, b"", want)
    print(f"MATCH {command} rejected prior to graph construction, {len(want)} E0713", flush=True)

def runtime(compiler, stage0):
    failures = []
    c_outputs = []
    expected = expected_output(GOOD)
    for label, binary in (("self-hosted", compiler), ("stage0", stage0)):
        try:
            reject(binary, "check")
            print(f"MATCH {label} exact diagnostics", flush=True)
        except (AssertionError, ValueError) as exc:
            failures.append(f"{label} diagnostic failure: {exc}")
        # Native run and self-hosted interp are independent observations.
        commands = ("check", "emit-c", "interp", "run", "core") if label == "self-hosted" else ("check", "emit-c", "run")
        for command in commands:
            r = run(binary, command, GOOD)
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
                print(f"MATCH {label} {command} {GOOD.name}", flush=True)
            else:
                failures.append(f"{label} {command}: status {r.returncode}, {r.stderr[:200]!r}")
    if len(c_outputs) == 2 and c_outputs[0] == c_outputs[1]:
        print("MATCH independent C bytes", flush=True)
    else:
        failures.append("C parity not established")
    return failures

def graphs(compiler):
    from foreign_calls import replay
    failed = []
    for cmd in ("og", "oc"):
        try:
            reject(compiler, cmd)
        except (AssertionError, ValueError) as exc:
            failed.append(f"{cmd}: prior-to-export rejection not established: {exc}")
    reasons = []
    for cmd in ("og", "oc"):
        r = run(compiler, cmd, GOOD)
        verdicts = re.findall(rb"main_rows result after = (true|false)\.", r.stdout)
        if r.returncode or r.stderr or verdicts != [b"true"]:
            reasons.append(f"{cmd}: status {r.returncode}, verdicts {verdicts}, {r.stderr[:200]!r}")
            continue
        try:
            with tempfile.TemporaryDirectory(prefix="drop-orphan-graph-") as temp:
                cwd = Path.cwd()
                try:
                    os.chdir(temp)
                    replay([(GOOD.stem, "true", r.stdout)])
                finally:
                    os.chdir(cwd)
            print(f"KERNEL concrete caller graph replayed via {cmd}", flush=True)
            break
        except (AssertionError, OSError, ValueError, subprocess.SubprocessError) as exc:
            reasons.append(f"{cmd}: replay failed: {exc}")
    else:
        failed.append("accepted destructor case: " + "; ".join(reasons))
    return failed

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("compiler", nargs="?", type=Path)
    p.add_argument("--stage0", type=Path)
    p.add_argument("--pins-only", action="store_true")
    p.add_argument("--lean", action="store_true")
    p.add_argument("--retry-ref-lean", action="store_true")
    p.add_argument("--graphs", action="store_true")
    args = p.parse_args()
    check_pins()
    if args.pins_only:
        return
    if args.lean:
        lean_check()
        return
    if args.retry_ref_lean:
        retry_ref_lean()
        return
    if not args.compiler or (not args.graphs and not args.stage0):
        p.error("compiler and, for runtime, stage0 required")
    compiler = args.compiler.resolve(strict=True)
    failures = graphs(compiler) if args.graphs else runtime(compiler, args.stage0.resolve(strict=True))
    for reason in failures:
        print("PENDING", reason, flush=True)
    if failures:
        raise SystemExit(1)

if __name__ == "__main__":
    main()
