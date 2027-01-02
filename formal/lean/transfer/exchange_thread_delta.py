"""Exact #396 and #384 exchange/thread delta. Rejected fixtures are checked
only; accepted fixtures are executed. No solver proof credit.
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
    "compiler/src/borrow.and": "2bb6a2b2cbdebbd218a76eecf386b198d78de504",
    "compiler/src/borrow_flow.and": "8591387f3248cc3beea50979bd124184c63a3be4",
    "compiler/src/borrow_types.and": "e2de283aeda5c697f78bfcceb6b62af460f6660a",
    "compiler/src/check_main.and": "0d1fed69547b469429137a1892e52360e4acbb1b",
    "compiler/src/emit_split.and": "82c0f29917be24f7a125a267699ebd4276447c0d",
    "compiler/src/exhaust.and": "ca0d1c7804fc7f8558509667e0bdc84e441e2bb6",
    "docs/releases/v0.1.0.md": "a25a2b80eb0682b5f0095c3a9bfe3af55f705504",
    "docs/spec/full/12-unsafe-ffi.md": "3df45a02e416e71f91538f503168e9157b4f9b6e",
    "runtime/andlang_rt.h": "aa9b269f9424a8861d7ddd667a55c3a7b74bfa71",
    "stage0/src/borrow.rs": "445d9d1addf52ff2d1fce80c7040f34650bf3fea",
    "stage0/src/borrow/flow.rs": "cf91a55f832c7d6dea1119bdf9c495131ad06bfb",
    "stage0/src/emit_c/program.rs": "b2ea33710dcf428cd6e18f5342ebd139b7ebee05",
    "stage0/tests/interpreter.rs": "87c1f070a74e8579906322796ed4912555fc118a",
    "stage0/tests/library.rs": "ae1fb0c1cb36ecbd1ba40a48a9f37a37cf0f30d6",
    "stage0/tests/module_parity.rs": "5b54091d73bd4690783a2640e6b4beb35e859609",
    "stage0/tests/self_host.rs": "7cf905ffdea49638fc4cb85b1242aef73ca17ab4",
    "tests/compile_fail/ref/exchange_escape.and": "a5d9bd6d011fdeed73372b1fd25fd8fa5c0a538e",
    "tests/lib/threads.and": "f03cc1d4bc1080f03bb23877ed61775c5be4c23f",
    "tests/lib/threads_host.c": "e1bba4701e9b4f4abce848f12eaa6e3294c325c0",
    "tests/lib/threads_state.c": "130ad728604a0d1d4ea0d9d00b06c7aedd564a94",
    "tests/run/ref/exchange_allowed.and": "fa38d936be9535ae1f0e77506dabfd62b0f9daa1",
    "tests/run/ref/exchange_allowed.out": "7b59f88a6b84e2a09d3cdbc415fc1902326b1e9d"
}
BAD = ROOT / "tests/compile_fail/ref/exchange_escape.and"
GOOD = ROOT / "tests/run/ref/exchange_allowed.and"

PRIOR_MAIN = "726d3a06b6faf384409a3473c4e83a67ab83b647"
SUPERSEDING = {
    "compiler/src/borrow_flow.and": "d20efb0c9f9f64e82af20acdff0ff06c1f0161cf",
    "compiler/src/borrow_types.and": "6dbe37b573fd8d5440beab68bfb1372d0a1a7557",
    "stage0/src/borrow.rs": "2ca3160769435c17d0906c556869ed16844b0f82",
    "stage0/src/borrow/flow.rs": "8b8ac327f87928af964d1693da4cba186e86993c",
    "stage0/tests/interpreter.rs": "8aaf0af1862deaae6580718804b50b47cd73fc60",
    "stage0/tests/module_parity.rs": "b4323c50e394ac25286dad3722cbb2cb1381c4cf",
    "stage0/tests/self_host.rs": "0c5f32f848a4fe3c10d45a76e4441ba721bc3af8",
    "compiler/src/borrow.and": "391311005a3005a2fb6d7119c08fb0c61aa0ee20"
}

# #389/#390 superseding these current-check inputs; original pins are retained.
LATEST = {
    "stage0/tests/interpreter.rs": "48286e9aad9bb47d9f8781600cd099cfab505bf3",
    "stage0/tests/self_host.rs": "9d3682b0ad32e82b3b5d7be13502d5b10f8149f3"
}

CURRENT = {
    "compiler/src/borrow_flow.and": "102f5ad053d8edb883fc3327087a9def5b10b7f7",
    "compiler/src/borrow_types.and": "bdc6a402953e3021578c7f2410faa20fc11f27ab",
    "stage0/src/borrow.rs": "dfa59206d2d3bc4d586d989713032c94a0943607",
    "stage0/src/borrow/flow.rs": "fdd10ca869fc03a7e8dd6d9e759a0141c98ea05c",
    "stage0/tests/interpreter.rs": "7252bcb0956ee0a1344cad032a87ffc636c075fd",
    "stage0/tests/module_parity.rs": "53f33a1a0843d409c275620f17ecec1ad405797e",
    "stage0/tests/self_host.rs": "fc7f77ae71e5fc414719b1c66d27fdc18c76901a"
}

def check_pins():
    # Check the historical exact input separately from the newer reviewed blobs.
    for name, want in PINS.items():
        old = subprocess.check_output(
            ["git", "-c", f"safe.directory={ROOT}", "rev-parse", f"{PRIOR_MAIN}:{name}"],
            cwd=ROOT, text=True).strip()
        got = blob_id((ROOT / name).read_bytes())
        if old != want or got != CURRENT.get(name, LATEST.get(name, SUPERSEDING.get(name, want))):
            raise ValueError(f"exchange/thread retry pin drift: {name}")
    print(f"MATCH {len(PINS)} exact exchange/thread inputs and reviewed replacements", flush=True)

def lean_check():
    source = HERE / "ExchangeThreadDelta.lean"
    if re.search(r"\b(?:axiom|unsafe|partial|sorry|admit)\b", source.read_text()):
        raise ValueError("source-level proof escape")
    version = subprocess.check_output(["lean", "--version"], text=True)
    if not version.startswith("Lean (version 4.10.0,"):
        raise ValueError(f"Lean 4.10.0 required: {version}")
    with tempfile.TemporaryDirectory(prefix="exchange-thread-lean-") as temp:
        tmp = Path(temp)
        for name in ("ExchangeThreadDelta.lean", "ExchangeThreadDeltaStatements.lean",
                     "ExchangeThreadDeltaReplay.lean"):
            shutil.copyfile(HERE / name, tmp / name)
        controls = {
            "WrongSlot": "example : callerSlot true 0 = none :=\n"
                         "  program_caller_slot 0\n",
            "WrongAllocation": "example : countsAllocations true true = true :=\n"
                               "  library_no_alloc_count true\n",
        }
        env = dict(os.environ, LEAN_PATH=str(tmp))
        def lean(*args):
            return subprocess.run(["lean", "-j1", "-DwarningAsError=true", *args],
                                  cwd=tmp, env=env, capture_output=True, timeout=300)
        for args in (("-o", "ExchangeThreadDelta.olean", "ExchangeThreadDelta.lean"),
                     ("ExchangeThreadDeltaStatements.lean",),
                     ("--run", "ExchangeThreadDeltaReplay.lean")):
            r = lean(*args)
            print(r.stdout.decode(), end="")
            if r.returncode or r.stderr:
                raise RuntimeError((args, r.returncode, r.stderr, r.stdout))
        for name, body in controls.items():
            (tmp / (name + ".lean")).write_text("import ExchangeThreadDelta\nopen ExchangeThreadDelta\n" + body)
            r = lean(name + ".lean")
            if r.returncode != 1 or b"type mismatch" not in r.stdout + r.stderr:
                raise ValueError(f"reversed negative control did not fail: {name}")
            print(f"REJECT {name}", flush=True)

def reject(compiler, command):
    r = run(compiler, command, BAD)
    want = expected_rows(BAD)
    assert len(want) == 11
    assert sorted(row[1] for row in want) == ["E0610"] * 9 + ["E0614"] * 2
    assert (r.returncode, r.stdout, diagnostic_rows(BAD, r)) == (1, b"", want)
    print(f"MATCH {command} rejected prior to graph construction, {len(want)} exact rows", flush=True)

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
            with tempfile.TemporaryDirectory(prefix="exchange-thread-graph-") as temp:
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
        failed.append("accepted exchange controls: " + "; ".join(reasons))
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
