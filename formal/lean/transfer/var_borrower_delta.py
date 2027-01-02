"""Exact #376 var-borrower delta. Rejected fixtures are checked
only; accepted fixtures are executed. No solver proof credit.
"""
import argparse
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile

from discard_view_delta import ROOT, blob_id, run, diagnostic_rows, expected_rows, expected_output

HERE = Path(__file__).resolve().parent
PINS = {
    "compiler/src/borrow_cleanup_scan.and": "0c9105fa6b44dde363029c473eafe2948aca809a",
    "compiler/src/borrow_conflict.and": "6f7f9c5d47b2d3a30b901fe17a346e57c5cd2904",
    "compiler/src/borrow_expr.and": "c0f20091217549824c09524fe6f6245f7a734e07",
    "compiler/src/borrow_flow.and": "d8c976e3bd34b47c73f92df30a699858a87bb477",
    "compiler/src/borrow_ir.and": "2765b5716adc360b9529cdd7781ad67591c1dae8",
    "compiler/src/borrow_live_query.and": "4c0597fd30c015895b9301fa4bc5599d561237bc",
    "compiler/src/borrow_places.and": "91f34e51ca56b7527bf9e9d1deca490dcedede35",
    "compiler/src/borrow_types.and": "5e4ac2e5c842cf1b24e487df4414c8b28d5aa3dc",
    "compiler/src/borrow_views.and": "2583e5a394e39cd8f3777a1914f6da7c432f894f",
    "compiler/src/borrow_walk.and": "7dd67d2df9f36d22d12332f7c26c9b4ef7e1efe0",
    "formal/cases/ownership/README.md": "42391b074046013dc53984a15f49d265402a6e3e",
    "formal/cases/ownership/check.py": "a44623086aee8eeb98df603c554892ce463bb9ad",
    "stage0/src/borrow.rs": "4bd834daa1f1827f3153d769618fcb7d8868547c",
    "stage0/src/borrow/flow.rs": "4c56fb06e4eb55aae2c25c6103fc8ca1a1c28cdd",
    "stage0/src/borrow/live.rs": "2e8d5c5cc94bc47440f890d51f77dd79f552c39b",
    "stage0/src/borrow/live/diagnostic.rs": "1d6b47d9dbf498b02a736d2f5e56789f8d4909fd",
    "stage0/src/borrow/live/places.rs": "239aa381fde8a7182de16ada8413ceff99a00f6d",
    "stage0/src/borrow/storage.rs": "7c79b61cc6d5a7c205c83ef3fa8ddb7c93218383",
    "stage0/src/ir/walk.rs": "80ff19186407d0e6dd3afcac933ae2ba67a0ae7e",
    "stage0/tests/interpreter.rs": "170b07fdef7278e19fc534b130375aef41c6710e",
    "stage0/tests/module_parity.rs": "3f253f7f4702c93e936ad38015bd32ba7fee686b",
    "stage0/tests/ownership_mir.rs": "8208a4fea3e6e510769e9614182d237c52ff58dd",
    "stage0/tests/self_host.rs": "0fd3598bbfaf26723328f86247ba86dc752098c6",
    "tests/compile_fail/own/var_borrower_live.and": "6d3383274e003413b7e3ad8641f282b157ff5bcc",
    "tests/run/own/var_borrower_controls.and": "13de1aeca83c7c77772d5427704b23c0a9beb22a",
    "tests/run/own/var_borrower_controls.out": "83d3ebcc4e90121a3269d607d339153997ff9286"
}
BAD = ROOT / "tests/compile_fail/own/var_borrower_live.and"
GOOD = ROOT / "tests/run/own/var_borrower_controls.and"

PRIOR_MAIN = "5dae1b9a03af86ba866ec12464062371903b4c77"
SUPERSEDING = {
    "compiler/src/borrow_cleanup_scan.and": "c1ae9f10105a5d0de9970e25f1d48eb5e974e3c8",
    "compiler/src/borrow_conflict.and": "2dedfa7cc211a142abb4f24e091a67656e325089",
    "compiler/src/borrow_expr.and": "7a597cb6748860610b05e8c018a84a5419320615",
    "compiler/src/borrow_flow.and": "d20efb0c9f9f64e82af20acdff0ff06c1f0161cf",
    "compiler/src/borrow_live_query.and": "d851a63357dcb2a41b4613eecf10eb3facae74fc",
    "compiler/src/borrow_places.and": "e2d01a4afb0a0ee867b575049f0c280f46021168",
    "compiler/src/borrow_types.and": "6dbe37b573fd8d5440beab68bfb1372d0a1a7557",
    "compiler/src/borrow_views.and": "a851c6629cd2f60835e1a46b8c4f12166266f8a1",
    "compiler/src/borrow_walk.and": "f592f244ca29235e169883a6d72b23aef30da206",
    "formal/cases/ownership/README.md": "2ebbf6e1438edea49db96e93ccf5357d686f4da2",
    "formal/cases/ownership/check.py": "dd7930c90e6cc8ca9bd95965ed8bb960ca3380de",
    "stage0/src/borrow.rs": "2ca3160769435c17d0906c556869ed16844b0f82",
    "stage0/src/borrow/flow.rs": "8b8ac327f87928af964d1693da4cba186e86993c",
    "stage0/src/borrow/live.rs": "56c27839a18a091ed8f8284ec46b57d33970831b",
    "stage0/src/borrow/live/diagnostic.rs": "bf4f4e4b0a8e01bfcb57754eeb33dcd68468a514",
    "stage0/src/borrow/live/places.rs": "d297c8f3d9b64792829ca35df315c838c45a9f31",
    "stage0/tests/interpreter.rs": "8aaf0af1862deaae6580718804b50b47cd73fc60",
    "stage0/tests/module_parity.rs": "b4323c50e394ac25286dad3722cbb2cb1381c4cf",
    "stage0/tests/self_host.rs": "0c5f32f848a4fe3c10d45a76e4441ba721bc3af8"
}

# #389/#390 superseding these current-check inputs; original pins are retained.
LATEST = {
    "compiler/src/borrow_live_query.and": "72f1d7db723a4130b1f72257f85413e8a93d85e8",
    "compiler/src/borrow_views.and": "681b5341e8b97ca91fae69a3e0eb6cdfeef0eddf",
    "stage0/src/borrow/live.rs": "e433c525b3f5bc5042608e6fb481fc18f633c0b0",
    "stage0/src/borrow/storage.rs": "46705088bc56d954c572ce644dc24dd458959cff",
    "stage0/tests/interpreter.rs": "48286e9aad9bb47d9f8781600cd099cfab505bf3",
    "stage0/tests/self_host.rs": "9d3682b0ad32e82b3b5d7be13502d5b10f8149f3"
}

CURRENT = {
    "compiler/src/borrow_cleanup_scan.and": "237a604e437507aa8913eb2d9b1407bb90a5565e",
    "compiler/src/borrow_conflict.and": "b6e7f68ebf9d3a7feff4f2a516be1b1be46722a0",
    "compiler/src/borrow_flow.and": "102f5ad053d8edb883fc3327087a9def5b10b7f7",
    "compiler/src/borrow_live_query.and": "cdd79cec1011e0b4c1f25254932b91a8cc2b75c5",
    "compiler/src/borrow_places.and": "977124cd7412264e88b0e486653a21fc1ed3f8a1",
    "compiler/src/borrow_types.and": "bdc6a402953e3021578c7f2410faa20fc11f27ab",
    "compiler/src/borrow_views.and": "f4cea1515f2e6027b0f57bdc071328c75a4ec0cf",
    "stage0/src/borrow.rs": "dfa59206d2d3bc4d586d989713032c94a0943607",
    "stage0/src/borrow/flow.rs": "fdd10ca869fc03a7e8dd6d9e759a0141c98ea05c",
    "stage0/src/borrow/live.rs": "1cf2a0e314c7df3a2a8d844bd275dd470372b1d7",
    "stage0/src/borrow/live/diagnostic.rs": "db9a0e121d198644ed76569ea66f997ccda9c937",
    "stage0/src/borrow/live/places.rs": "52915a1b2845a77c1defef8dbb81bb183a7852f9",
    "stage0/src/borrow/storage.rs": "e1fb6c8da03b4a6b1497a46d351692db1afa34ed",
    "stage0/tests/interpreter.rs": "7252bcb0956ee0a1344cad032a87ffc636c075fd",
    "stage0/tests/module_parity.rs": "53f33a1a0843d409c275620f17ecec1ad405797e",
    "stage0/tests/ownership_mir.rs": "92389501900523c7b1054fa446ac3529adac7d60",
    "stage0/tests/self_host.rs": "fc7f77ae71e5fc414719b1c66d27fdc18c76901a"
}

def check_pins():
    for name, want in PINS.items():
        old = subprocess.check_output(
            ["git", "-c", f"safe.directory={ROOT}", "rev-parse", f"{PRIOR_MAIN}:{name}"],
            cwd=ROOT, text=True).strip()
        got = blob_id((ROOT / name).read_bytes())
        if old != want or got != CURRENT.get(name, LATEST.get(name, SUPERSEDING.get(name, want))):
            raise ValueError(f"var borrower retry pin drift: {name}")
    print(f"MATCH {len(PINS)} exact var borrower inputs and reviewed replacements", flush=True)

def lean_check():
    source = HERE / "VarBorrowerDelta.lean"
    if re.search(r"\b(?:axiom|unsafe|partial|sorry|admit)\b", source.read_text()):
        raise ValueError("source-level proof escape")
    version = subprocess.check_output(["lean", "--version"], text=True)
    if not version.startswith("Lean (version 4.10.0,"):
        raise ValueError(f"Lean 4.10.0 required: {version}")
    with tempfile.TemporaryDirectory(prefix="var-borrower-lean-") as temp:
        tmp = Path(temp)
        for name in ("VarBorrowerDelta.lean", "VarBorrowerDeltaStatements.lean",
                     "VarBorrowerDeltaReplay.lean"):
            shutil.copyfile(HERE / name, tmp / name)
        controls = {
            "WrongReplacement": "example : liveBeforeStore true true true = true :=\n"
                                "  replacement_kills_old_live true\n",
            "WrongExact": "example : partialConflict true true false true = false :=\n"
                          "  live_exact_overlap false\n",
        }
        env = dict(os.environ, LEAN_PATH=str(tmp))
        def lean(*args):
            return subprocess.run(["lean", "-j1", "-DwarningAsError=true", *args],
                                  cwd=tmp, env=env, capture_output=True, timeout=300)
        for args in (("-o", "VarBorrowerDelta.olean", "VarBorrowerDelta.lean"),
                     ("VarBorrowerDeltaStatements.lean",),
                     ("--run", "VarBorrowerDeltaReplay.lean")):
            r = lean(*args)
            print(r.stdout.decode(), end="")
            if r.returncode or r.stderr:
                raise RuntimeError((args, r.returncode, r.stderr, r.stdout))
        for name, body in controls.items():
            (tmp / (name + ".lean")).write_text("import VarBorrowerDelta\nopen VarBorrowerDelta\n" + body)
            r = lean(name + ".lean")
            if r.returncode != 1 or b"type mismatch" not in r.stdout + r.stderr:
                raise ValueError(f"reversed negative control did not fail: {name}")
            print(f"REJECT {name}", flush=True)

def reject(compiler, command):
    r = run(compiler, command, BAD)
    want = expected_rows(BAD)
    assert len(want) == 17
    assert sorted(row[1] for row in want) == ["E0601"] * 13 + ["E0603"] * 4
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
    # These five case verdict changes are specifically identified by #376.
    # Reuse upstream's exact marked-operation checker without running
    # unrelated challenge backlog or executing any negative case.
    import importlib.util
    directory = ROOT / "formal/cases/ownership"
    spec = importlib.util.spec_from_file_location("upstream_ownership_check", directory / "check.py")
    checker = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(checker)
    for label, binary in (("self-hosted", compiler), ("stage0", stage0)):
        for folder, names in ((directory, ("join", "reassign")),
                              (directory / "challenges", ("assigned_field", "assigned_sibling", "assigned_projection"))):
            cases = json.loads((folder / "cases.json").read_text())
            args = argparse.Namespace(compiler=str(binary), positive=None, baseline=False)
            for name in names:
                result = checker.check(args, folder, name, cases[name])
                if result != "PASS":
                    failures.append(f"{label} {name}: {result}")
                else:
                    print(f"MATCH {label} {name} changed ownership verdict", flush=True)
    return failures

# The three cases moved from source refusal to graph-only refusal by #376.
# Parse the exact upstream Rust literals, not a rewritten fixture.
def mir_delta_sources():
    text = (ROOT / "stage0/tests/ownership_mir.rs").read_text()
    table = text.split("fn var_view_narrowing_is_stricter() {", 1)[1].split("fn var_view_unions_never_validate()", 1)[0]
    for name in ("vs_both_good", "vs_loophead_good", "vs_selfassign_good"):
        literal, = re.findall(r'\("' + name + r'", ("(?:[^"\\]|\\.)*")\)', table)
        yield name, json.loads(literal)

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
            with tempfile.TemporaryDirectory(prefix="var-borrower-graph-") as temp:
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
        failed.append("accepted var-borrower controls: " + "; ".join(reasons))
    # These are accepted by source checking but conservatively refused by
    # MIR; false graph replay is evidence of divergence, not source unsafety.
    for name, source in mir_delta_sources():
        try:
            with tempfile.TemporaryDirectory(prefix="var-borrower-mir-") as temp:
                path = Path(temp) / (name + ".and")
                path.write_text(source)
                checked = run(compiler, "check", path)
                assert (checked.returncode, checked.stdout, checked.stderr) == (0, b"", b"")
                graph = run(compiler, "oc", path)
                verdict = re.findall(rb"main_rows result after = (true|false)\.", graph.stdout)
                assert graph.returncode == 0 and verdict == [b"false"], (graph.returncode, verdict)
                cwd = Path.cwd()
                try:
                    os.chdir(temp)
                    replay([(name, "false", graph.stdout)])
                finally:
                    os.chdir(cwd)
            print(f"KERNEL confirmed source/graph divergence: {name}", flush=True)
        except (AssertionError, OSError, ValueError, subprocess.SubprocessError) as exc:
            failed.append(f"{name}: graph divergence replay pending: {exc}")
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
