"""Exact #378, #381, #382 and #386 ownership delta. Rejected fixtures are checked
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
    "compiler/src/borrow.and": "391311005a3005a2fb6d7119c08fb0c61aa0ee20",
    "compiler/src/borrow_cleanup_scan.and": "c1ae9f10105a5d0de9970e25f1d48eb5e974e3c8",
    "compiler/src/borrow_conflict.and": "2dedfa7cc211a142abb4f24e091a67656e325089",
    "compiler/src/borrow_expr.and": "7a597cb6748860610b05e8c018a84a5419320615",
    "compiler/src/borrow_flow.and": "d20efb0c9f9f64e82af20acdff0ff06c1f0161cf",
    "compiler/src/borrow_held.and": "052713d876084ca39cda465a1cbf325b380ede67",
    "compiler/src/borrow_live.and": "a99e030501ec16a75746952ad6ed3f465caa35a8",
    "compiler/src/borrow_live_agg.and": "d8e03e516c67846b0807e48702afc28d318b5519",
    "compiler/src/borrow_live_closures.and": "4079cda612ebeb9bc27a8d24561939587c00ccba",
    "compiler/src/borrow_live_loops.and": "c823919315484537405b12b7cead6e32b7377d68",
    "compiler/src/borrow_live_query.and": "d851a63357dcb2a41b4613eecf10eb3facae74fc",
    "compiler/src/borrow_places.and": "e2d01a4afb0a0ee867b575049f0c280f46021168",
    "compiler/src/borrow_plan_members.and": "24667669bcd8116ef145a7abaf6a393e624c6f48",
    "compiler/src/borrow_types.and": "6dbe37b573fd8d5440beab68bfb1372d0a1a7557",
    "compiler/src/borrow_views.and": "a851c6629cd2f60835e1a46b8c4f12166266f8a1",
    "compiler/src/borrow_walk.and": "f592f244ca29235e169883a6d72b23aef30da206",
    "compiler/src/check_calls.and": "0e97fc2d0c7edcdd198acc40caf1298243eb2778",
    "compiler/src/check_excl.and": "56e7f8a840445f4615742a922dcf0259f9ae8aee",
    "compiler/src/flow_branch.and": "77cdef57131c1b49be6fa98cfca23fc74249a615",
    "compiler/src/main.and": "aa18e0459cab06d58d949b88acd66679e4b77bc1",
    "docs/spec/errors.md": "3eac2f23fa79b2e929e6c3db3462e178d26970c2",
    "docs/spec/full/06-patterns.md": "e036ab83c8661d75097acff62dd2f73737481138",
    "formal/cases/ownership/README.md": "2ebbf6e1438edea49db96e93ccf5357d686f4da2",
    "formal/cases/ownership/check.py": "dd7930c90e6cc8ca9bd95965ed8bb960ca3380de",
    "formal/oracle/og_box_field.and": "50d290e999cfb0ac60dda98262be9a98ac473315",
    "formal/oracle/og_built_lend_bad.and": "00897cbae967265ed7d2d2138bd173eb6bfa10f2",
    "formal/oracle/og_builtin_temp_bad.and": "b4ed5aa9566b2b3a39764e6f463584523d052943",
    "formal/oracle/og_format_hold_bad.and": "9bfbe01f186a578da76e099fe6e90bfa59a852db",
    "formal/oracle/og_receiver_later_bad.and": "9158c7fd2bfb19f452f13ee61e73f9f1afda3c8f",
    "formal/oracle/og_view_list_alias.and": "ba96f304377f09f08bc1d97d9539f7f13a64f530",
    "formal/oracle/og_view_list_sort.and": "d3f789f99bd4739ff9ebf7992e67069d8ffdfe80",
    "stage0/src/borrow.rs": "2ca3160769435c17d0906c556869ed16844b0f82",
    "stage0/src/borrow/flow.rs": "8b8ac327f87928af964d1693da4cba186e86993c",
    "stage0/src/borrow/held.rs": "c69491620cc8c97692a8123e03a975afbddbe009",
    "stage0/src/borrow/live.rs": "56c27839a18a091ed8f8284ec46b57d33970831b",
    "stage0/src/borrow/live/blocks/cleanup.rs": "c3ec9421598f839cebe972ce09b19b1e9414b544",
    "stage0/src/borrow/live/blocks/results/members.rs": "aa1ff7073c3c6f24ca53357e072ba415f326de47",
    "stage0/src/borrow/live/closures.rs": "b993fcb5774f5e8ab8d4aedaeacf9ad9e086e400",
    "stage0/src/borrow/live/diagnostic.rs": "bf4f4e4b0a8e01bfcb57754eeb33dcd68468a514",
    "stage0/src/borrow/live/loops.rs": "63626e8465b23f239fcf12d39c719dbc4b3606e8",
    "stage0/src/borrow/live/places.rs": "d297c8f3d9b64792829ca35df315c838c45a9f31",
    "stage0/src/borrow/pattern.rs": "e3a16db1df3936db23beab3b886bfa37b5c18160",
    "stage0/src/check/args.rs": "0cae280c912963afca9ace9f723706f1405b154b",
    "stage0/src/check/unsafe_.rs": "054d1f7efb3797367139f1d47c5e8c95aa03f698",
    "stage0/src/flow/walk.rs": "bc7fab69e571830427863438ecac7b5a9886aa92",
    "stage0/tests/interpreter.rs": "8aaf0af1862deaae6580718804b50b47cd73fc60",
    "stage0/tests/module_parity.rs": "b4323c50e394ac25286dad3722cbb2cb1381c4cf",
    "stage0/tests/ownership_graph.rs": "1fde50233030d16dc2b2d778e3c56cbd98de3293",
    "stage0/tests/self_host.rs": "0c5f32f848a4fe3c10d45a76e4441ba721bc3af8",
    "tests/compile_fail/closure/live_body.and": "711e37eaa0f4a59f714764317741c6f29e2cfac3",
    "tests/compile_fail/match/or_binding_modes.and": "5e1a59097cddca8b1fd6dbfea1c3395a252a8ac9",
    "tests/compile_fail/own/call_argument_live.and": "58fc56301e6a25878565a4e3ff71bcb8faf714c5",
    "tests/compile_fail/own/mut_lend_index.and": "542a3ec56615c00f3ffcca72f01622952debd474",
    "tests/compile_fail/own/mut_lend_live.and": "564c56c81664413f6821d40080f3b0fe35b8bb58",
    "tests/compile_fail/own/returned_ref_live.and": "580d1edbeaf641d895b483c486b5e3e5d3fcf765",
    "tests/run/closure/live_body.and": "a51d5973c29c2e8c4e0227c1b045d1f10c4e8b52",
    "tests/run/closure/live_body.out": "31bfb6f7d292c0e59962254742a4f6b039a7676a",
    "tests/run/own/call_argument_controls.and": "97987d37ff0e722eb0ac4bcd5a4ec99a09d671c8",
    "tests/run/own/call_argument_controls.out": "ca3a9aa78de7df58a782ed364a0404eed3c14170",
    "tests/run/own/mut_lend_live.and": "d975fbb214f1d7964473f2f3c97e127159314fa3",
    "tests/run/own/mut_lend_live.out": "9b3c8d9eccd23c5139faac764a864e950744980b",
    "tests/run/own/returned_ref_controls.and": "30eaa0fff8d592cb33063c267ac88b99742f2eb9",
    "tests/run/own/returned_ref_controls.out": "44717994ca6ef775db755c62a9b8a97fe7889f5a",
    "tests/run/ref/mut_places.and": "4b908d854be299ef156dd03cfe9665c4fb900525"
}

DEPENDENCIES = {
    "formal/oracle/og_ref_later_bad.and": "0a0bb749b390d2419d1b7ed74aeb86c4579a27d4",
    "formal/oracle/og_ref_watch_bad.and": "b659bbaacd54739806f424f4b14b471d3b94e81b",
    "formal/oracle/og_ref_wide_bad.and": "4dd4c7f655241e6481e3f416a347e07b0ae1111f",
    "tests/run/ref/mut_places.out": "3936c2c91b6ef233d22f0ab7281bf338e634645e"
}

# #389/#390 superseding these current-check inputs; original pins are retained.
LATEST = {
    "compiler/src/borrow_live_agg.and": "063b881a36d203e356b3260ca7bb015dac6dafab",
    "compiler/src/borrow_live_query.and": "72f1d7db723a4130b1f72257f85413e8a93d85e8",
    "compiler/src/borrow_views.and": "681b5341e8b97ca91fae69a3e0eb6cdfeef0eddf",
    "stage0/src/borrow/live.rs": "e433c525b3f5bc5042608e6fb481fc18f633c0b0",
    "stage0/tests/interpreter.rs": "48286e9aad9bb47d9f8781600cd099cfab505bf3",
    "stage0/tests/self_host.rs": "9d3682b0ad32e82b3b5d7be13502d5b10f8149f3"
}

CURRENT = {
    "compiler/src/borrow_cleanup_scan.and": "237a604e437507aa8913eb2d9b1407bb90a5565e",
    "compiler/src/borrow_conflict.and": "b6e7f68ebf9d3a7feff4f2a516be1b1be46722a0",
    "compiler/src/borrow_flow.and": "102f5ad053d8edb883fc3327087a9def5b10b7f7",
    "compiler/src/borrow_held.and": "da31b11ef9164823539ac8390b88e84040527c51",
    "compiler/src/borrow_live.and": "8cc729b488cd1b535bd997e836537651583ef52e",
    "compiler/src/borrow_live_agg.and": "21ede823ee64edab020ce2f3416f6a55a0440e0d",
    "compiler/src/borrow_live_closures.and": "f1de4bf243bc303e6bb0a37fcc2dd03d9a40158d",
    "compiler/src/borrow_live_loops.and": "1fde7bf53d1668f4a48168ea38d0dcf9fe2a8c4b",
    "compiler/src/borrow_live_query.and": "cdd79cec1011e0b4c1f25254932b91a8cc2b75c5",
    "compiler/src/borrow_places.and": "977124cd7412264e88b0e486653a21fc1ed3f8a1",
    "compiler/src/borrow_plan_members.and": "17fff829e45be9b672d0773f53b6fc3c3bb4506d",
    "compiler/src/borrow_types.and": "bdc6a402953e3021578c7f2410faa20fc11f27ab",
    "compiler/src/borrow_views.and": "f4cea1515f2e6027b0f57bdc071328c75a4ec0cf",
    "compiler/src/check_excl.and": "610e0adf0c434dc51be61c1f1f53b374eba85cad",
    "compiler/src/main.and": "96e5f363b5806c7e48aedecaf0aa5fa627fa27a5",
    "stage0/src/borrow.rs": "dfa59206d2d3bc4d586d989713032c94a0943607",
    "stage0/src/borrow/flow.rs": "fdd10ca869fc03a7e8dd6d9e759a0141c98ea05c",
    "stage0/src/borrow/held.rs": "4dc28d5cf17a5da64e92be1ff1f5cea977c167a7",
    "stage0/src/borrow/live.rs": "1cf2a0e314c7df3a2a8d844bd275dd470372b1d7",
    "stage0/src/borrow/live/blocks/results/members.rs": "0a8e9ae18e7e6d53c7d7dd8a440a8bd5a542b6c8",
    "stage0/src/borrow/live/closures.rs": "1c94a9228d80dcac64d7809aa833c5e7c4fac793",
    "stage0/src/borrow/live/diagnostic.rs": "db9a0e121d198644ed76569ea66f997ccda9c937",
    "stage0/src/borrow/live/loops.rs": "05a0a94f8d833b4ae6eb8bdee0b45435498bc1b8",
    "stage0/src/borrow/live/places.rs": "52915a1b2845a77c1defef8dbb81bb183a7852f9",
    "stage0/src/borrow/pattern.rs": "51e12a49c72cd111d9d52f765b38491d7c7f693c",
    "stage0/src/check/args.rs": "ec1a667a263e7c535f389c7229741f673bbec2ed",
    "stage0/tests/interpreter.rs": "7252bcb0956ee0a1344cad032a87ffc636c075fd",
    "stage0/tests/module_parity.rs": "53f33a1a0843d409c275620f17ecec1ad405797e",
    "stage0/tests/self_host.rs": "fc7f77ae71e5fc414719b1c66d27fdc18c76901a"
}

def check_pins():
    for name, want in {**PINS, **DEPENDENCIES, **LATEST, **CURRENT}.items():
        got = blob_id((ROOT / name).read_bytes())
        if got != want:
            raise ValueError(f"upstream input drift: {name}: {got} != {want}")
    print(f"MATCH {len(PINS)} changed upstream path identities and unchanged verdict/output dependencies", flush=True)

def lean_check():
    source = HERE / "HeldLoanDelta.lean"
    if re.search(r"\b(?:axiom|unsafe|partial|sorry|admit)\b", source.read_text()):
        raise ValueError("source-level proof escape")
    version = subprocess.check_output(["lean", "--version"], text=True)
    if not version.startswith("Lean (version 4.10.0,"):
        raise ValueError(f"Lean 4.10.0 required: {version}")
    with tempfile.TemporaryDirectory(prefix="held-loan-lean-") as temp:
        tmp = Path(temp)
        for name in ("HeldLoanDelta.lean", "HeldLoanDeltaStatements.lean",
                     "HeldLoanDeltaReplay.lean"):
            shutil.copyfile(HERE / name, tmp / name)
        controls = {
            "WrongReturn": "example : reportAtReturn false true true = true :=\n"
                           "  no_return_no_report true true\n",
            "WrongIndex": "example : indexConflict false true false = false :=\n"
                          "  sibling_index_conflict\n",
        }
        env = dict(os.environ, LEAN_PATH=str(tmp))
        def lean(*args):
            return subprocess.run(["lean", "-j1", "-DwarningAsError=true", *args],
                                  cwd=tmp, env=env, capture_output=True, timeout=300)
        for args in (("-o", "HeldLoanDelta.olean", "HeldLoanDelta.lean"),
                     ("HeldLoanDeltaStatements.lean",),
                     ("--run", "HeldLoanDeltaReplay.lean")):
            r = lean(*args)
            print(r.stdout.decode(), end="")
            if r.returncode or r.stderr:
                raise RuntimeError((args, r.returncode, r.stderr, r.stdout))
        for name, body in controls.items():
            (tmp / (name + ".lean")).write_text("import HeldLoanDelta\nopen HeldLoanDelta\n" + body)
            r = lean(name + ".lean")
            if r.returncode != 1 or b"type mismatch" not in r.stdout + r.stderr:
                raise ValueError(f"reversed negative control did not fail: {name}")
            print(f"REJECT {name}", flush=True)


BAD = ['tests/compile_fail/closure/live_body.and', 'tests/compile_fail/match/or_binding_modes.and', 'tests/compile_fail/own/call_argument_live.and', 'tests/compile_fail/own/mut_lend_index.and', 'tests/compile_fail/own/mut_lend_live.and', 'tests/compile_fail/own/returned_ref_live.and']
GOOD = ['tests/run/closure/live_body.and', 'tests/run/own/call_argument_controls.and', 'tests/run/own/mut_lend_live.and', 'tests/run/own/returned_ref_controls.and', 'tests/run/ref/mut_places.and']
ORACLE = ['formal/oracle/og_box_field.and', 'formal/oracle/og_built_lend_bad.and', 'formal/oracle/og_builtin_temp_bad.and', 'formal/oracle/og_format_hold_bad.and', 'formal/oracle/og_receiver_later_bad.and', 'formal/oracle/og_view_list_alias.and', 'formal/oracle/og_view_list_sort.and', 'formal/oracle/og_ref_later_bad.and', 'formal/oracle/og_ref_watch_bad.and', 'formal/oracle/og_ref_wide_bad.and']

def reject(compiler, path):
    want = expected_rows(path)
    r = run(compiler, "check", path)
    assert (r.returncode, r.stdout, diagnostic_rows(path, r)) == (1, b"", want)
    print(f"MATCH {path.name} {len(want)} exact rows", flush=True)


def runtime(compiler, stage0):
    failures = []
    assert sum(len(expected_rows(ROOT / p)) for p in BAD) == 59
    for label, binary in (("self-hosted", compiler), ("stage0", stage0)):
        for name in BAD:
            try:
                reject(binary, ROOT / name)
            except (AssertionError, ValueError) as exc:
                failures.append(f"{label} {name}: {exc}")
        for name in ORACLE:
            r = run(binary, "check", ROOT / name)
            if r.returncode != 1 or r.stdout or not re.search(rb"error\[E06\d\d\]", r.stderr):
                failures.append(f"{label} {name}: updated source refusal not established: {r.returncode}, {r.stderr[:200]!r}")
            else:
                print(f"MATCH {label} {name} source rejection (not replay)", flush=True)
    for name in GOOD:
        path = ROOT / name
        expected = expected_output(path)
        c_outputs = []
        for label, binary in (("self-hosted", compiler), ("stage0", stage0)):
            commands = ("check", "emit-c", "interp", "run", "core") if label == "self-hosted" else ("check", "emit-c", "run")
            for command in commands:
                r = run(binary, command, path)
                ok = r.returncode == 0 and not r.stderr
                if command == "check":
                    ok = ok and not r.stdout
                elif command in ("core", "emit-c"):
                    ok = ok and bool(r.stdout)
                    if command == "emit-c" and ok:
                        c_outputs.append(r.stdout)
                else:
                    ok = ok and r.stdout == expected
                if ok:
                    print(f"MATCH {label} {command} {name}", flush=True)
                else:
                    failures.append(f"{label} {name} {command}: {r.returncode}, {r.stderr[:200]!r}")
        if len(c_outputs) != 2 or c_outputs[0] != c_outputs[1]:
            failures.append(f"{name}: independent C parity pending")
    import importlib.util
    directory = ROOT / "formal/cases/ownership"
    spec = importlib.util.spec_from_file_location("upstream_ownership_check", directory / "check.py")
    checker = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(checker)
    for label, binary in (("self-hosted", compiler), ("stage0", stage0)):
        for folder, names in ((directory, ("copy_payload", "index", "match_arm", "pattern", "stored")),
                              (directory / "challenges", ("implicit_trailing_take", "ref_trailing_take"))):
            cases = json.loads((folder / "cases.json").read_text())
            args = argparse.Namespace(compiler=str(binary), positive=None, baseline=False)
            for name in names:
                result = checker.check(args, folder, name, cases[name])
                if result != "PASS":
                    failures.append(f"{label} {name}: {result}")
                else:
                    print(f"MATCH {label} {name} newly closed ownership pair", flush=True)
    return failures


def graph_source(name):
    text = (ROOT / "stage0/tests/ownership_graph.rs").read_text()
    literal, = re.findall(r'"' + name + r'",\s*("(?:[^"\\]|\\.)*")', text)
    return json.loads(literal)


def graphs(compiler):
    from foreign_calls import replay
    failed = []
    # Reobserve the three source-rejected graph fixtures and the replacement
    # computed-index refusal; do not execute any rejected program.
    graph_only = {
        "sibling_mut_index": (1, "error[E0601]"),
        "sibling_mut_index_intrinsic": (1, "error[E0601]"),
        "sibling_mut_field_index": (1, "error[E0601]"),
        "sibling_moved_index": (3, "an index reading a local another argument lends `mut` or moves"),
        "hoist_unnamed_lend": (3, "a built value that computes, passed after a lent or owned argument"),
    }
    for name, (status, reason) in graph_only.items():
        with tempfile.TemporaryDirectory(prefix="held-index-") as temp:
            path = Path(temp) / (name + ".and")
            path.write_text(graph_source(name))
            out = run(compiler, "og", path)
            if out.returncode != status or out.stdout or reason.encode() not in out.stderr:
                failed.append(f"{name}: expected status {status}, got {out.returncode}, {out.stderr[:200]!r}")
            else:
                print(f"MATCH {name} state {status}, no graph proof", flush=True)
    # Actual compiler-emitted graph, not a hand-assembled witness. Independent
    # Rocq + Lean verification is attempted for every changed source.
    for name in BAD + ORACLE + GOOD:
        path = ROOT / name
        want = "true" if name in GOOD else "false"
        errors = []
        matched = False
        for command in ("og", "oc"):
            r = run(compiler, command, path)
            verdict = re.findall(rb"main_rows result after = (true|false)\.", r.stdout)
            if r.returncode != 0 or len(verdict) != 1:
                errors.append(f"{command} status {r.returncode}, {r.stderr[:160]!r}")
                continue
            actual = verdict[0].decode()
            try:
                with tempfile.TemporaryDirectory(prefix="held-graph-") as temp:
                    cwd = Path.cwd()
                    try:
                        os.chdir(temp)
                        replay([(path.stem, actual, r.stdout)])
                    finally:
                        os.chdir(cwd)
                print(f"KERNEL {name} {command} {actual}", flush=True)
                if actual == want:
                    matched = True
                    break
                errors.append(f"{command} replayed {actual}, expected {want}; source/graph divergence")
            except (AssertionError, OSError, ValueError, subprocess.SubprocessError) as exc:
                errors.append(f"{command} replay pending: {exc}")
        if not matched:
            failed.append(f"{name}: {'; '.join(errors)}")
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
