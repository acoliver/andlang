"""Exact #380 temporary pattern ownership delta. Rejected fixtures are
checked only; accepted fixtures are executed. No solver proof credit.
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
    "compiler/src/flow_branch.and": "c6801bf70e7bd68774815c1fe7785a001460df8b",
    "stage0/src/flow/walk.rs": "6380c73a1b90f156c2cfbb7e1f28c06b8f456af2",
    "stage0/tests/interpreter.rs": "433f24ed334471b5ddb953f85001111c0994b6a9",
    "stage0/tests/module_parity.rs": "f767e12c62aa399a86a85270ad813fd227cce908",
    "stage0/tests/ownership_graph.rs": "bbce319b9b3b16f5f7fbb67976fc93d4be4c922f",
    "stage0/tests/self_host.rs": "fdf98dce2aefc03dc622506de6b8e5c91be81905",
    "tests/compile_fail/own/at_binding_moves.and": "9e995a91fd3f365c47b4d5e5f0df9f46ed031fea",
    "tests/run/own/at_binding_controls.and": "8cd040214bad6f68ce71214f5aa02d2c607d1fd8",
    "tests/run/own/at_binding_controls.out": "46645451d23a3d2ddd29fe1a18737d5df3eaaa41"
}
BAD = ROOT / "tests/compile_fail/own/at_binding_moves.and"
GOOD = ROOT / "tests/run/own/at_binding_controls.and"

SUPERSEDING = {
    "stage0/tests/interpreter.rs": "8aaf0af1862deaae6580718804b50b47cd73fc60",
    "stage0/tests/module_parity.rs": "b4323c50e394ac25286dad3722cbb2cb1381c4cf",
    "stage0/tests/self_host.rs": "0c5f32f848a4fe3c10d45a76e4441ba721bc3af8",
    "compiler/src/flow_branch.and": "77cdef57131c1b49be6fa98cfca23fc74249a615",
    "stage0/src/flow/walk.rs": "bc7fab69e571830427863438ecac7b5a9886aa92",
    "stage0/tests/ownership_graph.rs": "1fde50233030d16dc2b2d778e3c56cbd98de3293"
}
PRIOR_MAIN = "c480c436868e4369d27ac2d83f9e8b5308efcd8b"

# #389/#390 superseding these current-check inputs; original pins are retained.
LATEST = {
    "stage0/tests/interpreter.rs": "48286e9aad9bb47d9f8781600cd099cfab505bf3",
    "stage0/tests/self_host.rs": "9d3682b0ad32e82b3b5d7be13502d5b10f8149f3"
}

CURRENT = {
    "stage0/tests/interpreter.rs": "7252bcb0956ee0a1344cad032a87ffc636c075fd",
    "stage0/tests/module_parity.rs": "53f33a1a0843d409c275620f17ecec1ad405797e",
    "stage0/tests/self_host.rs": "fc7f77ae71e5fc414719b1c66d27fdc18c76901a"
}

def check_pins():
    # A retry verifies the original #380 blobs in history, plus the exact
    # current reviewed replacements for the aggregate fixture-count files.
    for name, want in PINS.items():
        old = subprocess.check_output(["git", "-c", f"safe.directory={ROOT}", "rev-parse", f"{PRIOR_MAIN}:{name}"],
                                      cwd=ROOT, text=True).strip()
        got = blob_id((ROOT / name).read_bytes())
        if old != want or got != CURRENT.get(name, LATEST.get(name, SUPERSEDING.get(name, want))):
            raise ValueError(f"pattern retry pin drift: {name}")
    print(f"MATCH {len(PINS)} exact #380 original blob identities and reviewed replacements",
          flush=True)

def lean_check():
    source = HERE / "AtBindingDelta.lean"
    if re.search(r"\b(?:axiom|unsafe|partial|sorry|admit)\b", source.read_text()):
        raise ValueError("source-level proof escape")
    version = subprocess.check_output(["lean", "--version"], text=True)
    if not version.startswith("Lean (version 4.10.0,"):
        raise ValueError(f"Lean 4.10.0 required: {version}")
    with tempfile.TemporaryDirectory(prefix="at-binding-lean-") as temp:
        tmp = Path(temp)
        for name in ("AtBindingDelta.lean", "AtBindingDeltaStatements.lean",
                     "AtBindingDeltaReplay.lean"):
            shutil.copyfile(HERE / name, tmp / name)
        controls = {
            "WrongPlace": "example : temporaryRejects false .leaf = true :=\n"
                          "  place_skips_new_guard .leaf\n",
            "WrongBorrow": "example : rejects true (.borrow .leaf) = true :=\n"
                           "  borrowed_subtree true .leaf\n",
        }
        env = dict(os.environ, LEAN_PATH=str(tmp))
        def lean(*args):
            return subprocess.run(["lean", "-j1", "-DwarningAsError=true", *args],
                                  cwd=tmp, env=env, capture_output=True, timeout=300)
        for args in (("-o", "AtBindingDelta.olean", "AtBindingDelta.lean"),
                     ("AtBindingDeltaStatements.lean",),
                     ("--run", "AtBindingDeltaReplay.lean")):
            r = lean(*args)
            print(r.stdout.decode(), end="")
            if r.returncode or r.stderr:
                raise RuntimeError((args, r.returncode, r.stderr, r.stdout))
        for name, body in controls.items():
            (tmp / (name + ".lean")).write_text("import AtBindingDelta\nopen AtBindingDelta\n" + body)
            r = lean(name + ".lean")
            if r.returncode != 1 or b"type mismatch" not in r.stdout + r.stderr:
                raise ValueError(f"reversed negative control did not fail: {name}")
            print(f"REJECT {name}", flush=True)

def reject(compiler, command):
    r = run(compiler, command, BAD)
    want = expected_rows(BAD)
    assert len(want) == 8 and all(row[:2] == ("error", "E0505") for row in want)
    assert (r.returncode, r.stdout, diagnostic_rows(BAD, r)) == (1, b"", want)
    print(f"MATCH {command} rejected prior to graph construction, {len(want)} E0505", flush=True)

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
            with tempfile.TemporaryDirectory(prefix="at-binding-graph-") as temp:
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
        failed.append("accepted pattern controls: " + "; ".join(reasons))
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
    failures = graphs(compiler) if args.graphs else runtime(compiler, args.stage0.resolve(strict=True))
    for reason in failures:
        print("PENDING", reason, flush=True)
    if failures:
        raise SystemExit(1)

if __name__ == "__main__":
    main()
