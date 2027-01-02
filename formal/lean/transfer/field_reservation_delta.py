"""Exact #391, #393 and #397 ownership delta. Rejected fixtures are checked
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
    "compiler/src/borrow_cfg_scan.and": "3eb25e1dceece99c8cfa1b3d2a56aff9e391015b",
    "compiler/src/borrow_cleanup_scan.and": "237a604e437507aa8913eb2d9b1407bb90a5565e",
    "compiler/src/borrow_conflict.and": "b6e7f68ebf9d3a7feff4f2a516be1b1be46722a0",
    "compiler/src/borrow_flow.and": "102f5ad053d8edb883fc3327087a9def5b10b7f7",
    "compiler/src/borrow_held.and": "da31b11ef9164823539ac8390b88e84040527c51",
    "compiler/src/borrow_live.and": "8cc729b488cd1b535bd997e836537651583ef52e",
    "compiler/src/borrow_live_agg.and": "21ede823ee64edab020ce2f3416f6a55a0440e0d",
    "compiler/src/borrow_live_closures.and": "f1de4bf243bc303e6bb0a37fcc2dd03d9a40158d",
    "compiler/src/borrow_live_fields.and": "b34eacc219bc5ef4339e182bda0da1ed5709bdef",
    "compiler/src/borrow_live_loops.and": "1fde7bf53d1668f4a48168ea38d0dcf9fe2a8c4b",
    "compiler/src/borrow_live_query.and": "cdd79cec1011e0b4c1f25254932b91a8cc2b75c5",
    "compiler/src/borrow_live_slices.and": "85b7207bc6c925045d3fe5fe0155906315c2caff",
    "compiler/src/borrow_parts.and": "59bf4d7271aa255862ff33681a1798aa7a91aa15",
    "compiler/src/borrow_places.and": "977124cd7412264e88b0e486653a21fc1ed3f8a1",
    "compiler/src/borrow_plan.and": "3120ff305283564fa2caac0893ce07a8c8f8b751",
    "compiler/src/borrow_plan_members.and": "17fff829e45be9b672d0773f53b6fc3c3bb4506d",
    "compiler/src/borrow_types.and": "bdc6a402953e3021578c7f2410faa20fc11f27ab",
    "compiler/src/borrow_views.and": "f4cea1515f2e6027b0f57bdc071328c75a4ec0cf",
    "compiler/src/check_excl.and": "610e0adf0c434dc51be61c1f1f53b374eba85cad",
    "compiler/src/check_for.and": "f50cac4968b7f55d143528094a10bfc5e4379cbb",
    "compiler/src/check_methods.and": "9b31bdac8ba860823771480358de0f534e117cc8",
    "compiler/src/check_ops.and": "b1a34443fde5a29f42af9112fec274df6e2581a2",
    "compiler/src/core_control.and": "6719b1475aa774276fa249fd90bb58d7bd47b06f",
    "compiler/src/core_lower.and": "146aa544553676aee50ee396d0cfe8596ef92004",
    "compiler/src/core_match.and": "e3bb42f739d077b6c0780936d25a0c5ce5062303",
    "compiler/src/core_place.and": "e478fa53bb828cfebc086712c05acc95991f7d2f",
    "compiler/src/emit_call.and": "8198894d4f09c12979c7b3667a2e5699a9702cc1",
    "compiler/src/emit_match.and": "d103e1d8b5f3f1ad33893c71696fdcae707477ee",
    "compiler/src/emit_pat.and": "28841ba082c01e9e1707f422662de4242533a465",
    "compiler/src/main.and": "96e5f363b5806c7e48aedecaf0aa5fa627fa27a5",
    "compiler/src/oc_args.and": "af586bdd6158b25db8c8ed141b1fc0aa4679a885",
    "docs/spec/full/07-ownership.md": "eb37018899888106f2adf977cd339f7c6fe5e70f",
    "stage0/src/borrow.rs": "dfa59206d2d3bc4d586d989713032c94a0943607",
    "stage0/src/borrow/flow.rs": "fdd10ca869fc03a7e8dd6d9e759a0141c98ea05c",
    "stage0/src/borrow/held.rs": "4dc28d5cf17a5da64e92be1ff1f5cea977c167a7",
    "stage0/src/borrow/live.rs": "1cf2a0e314c7df3a2a8d844bd275dd470372b1d7",
    "stage0/src/borrow/live/blocks.rs": "60808d303ef830eab8f65af89843484539ca2798",
    "stage0/src/borrow/live/blocks/results.rs": "8c7da23f8da2981de06450433deb472ddb554d0e",
    "stage0/src/borrow/live/blocks/results/cfg.rs": "9be7ad61920f85f206a4e428b51823dcc0347f13",
    "stage0/src/borrow/live/blocks/results/members.rs": "0a8e9ae18e7e6d53c7d7dd8a440a8bd5a542b6c8",
    "stage0/src/borrow/live/calls.rs": "196d55548573923c38c7114b6ac1c7e097e80ac8",
    "stage0/src/borrow/live/closures.rs": "1c94a9228d80dcac64d7809aa833c5e7c4fac793",
    "stage0/src/borrow/live/diagnostic.rs": "db9a0e121d198644ed76569ea66f997ccda9c937",
    "stage0/src/borrow/live/fields.rs": "bfd64215e315ef51e1be7e74760036d708948ed8",
    "stage0/src/borrow/live/loops.rs": "05a0a94f8d833b4ae6eb8bdee0b45435498bc1b8",
    "stage0/src/borrow/live/places.rs": "52915a1b2845a77c1defef8dbb81bb183a7852f9",
    "stage0/src/borrow/live/slices.rs": "f0de5b02f8cb709fde6ef28045b864b0beeeb04b",
    "stage0/src/borrow/pattern.rs": "51e12a49c72cd111d9d52f765b38491d7c7f693c",
    "stage0/src/borrow/storage.rs": "e1fb6c8da03b4a6b1497a46d351692db1afa34ed",
    "stage0/src/check/args.rs": "ec1a667a263e7c535f389c7229741f673bbec2ed",
    "stage0/tests/interpreter.rs": "7252bcb0956ee0a1344cad032a87ffc636c075fd",
    "stage0/tests/module_parity.rs": "53f33a1a0843d409c275620f17ecec1ad405797e",
    "stage0/tests/ownership_batches/params.rs": "12f11f5ac268e0ef83e0dbbe4221695d28692b8a",
    "stage0/tests/ownership_mir.rs": "92389501900523c7b1054fa446ac3529adac7d60",
    "stage0/tests/ownership_slices.rs": "b24bbe4908c45da5446f2228b82c743a0b9bf978",
    "stage0/tests/ownership_values.rs": "949628b4b2777417600a484af8ae75c5c7645359",
    "stage0/tests/self_host.rs": "fc7f77ae71e5fc414719b1c66d27fdc18c76901a",
    "tests/compile_fail/own/field_live_uses.and": "277cf34c8dd2601197a114edbdad7076c6b9cf75",
    "tests/compile_fail/own/field_views.and": "18527fbb6a0b21f111e4b17bbf05d7633ecc99df",
    "tests/compile_fail/own/reserved_receiver.and": "c5b1558aaa78ab3a270b77ea93ab8457e8e7dc02",
    "tests/compile_fail/own/reserved_receiver_same_call.and": "2b700e7d3e2256b163a573986ea8e240ebcaaf17",
    "tests/run/own/field_live_uses.and": "f77386af6f15ad0df41dc4170a2d8be005a895c9",
    "tests/run/own/field_live_uses.out": "5c6bab41620721827a3e2d74d787ad67ca37847c",
    "tests/run/own/field_views.and": "b09fbb20b58925bb18b21847232512e4f682a82f",
    "tests/run/own/field_views.out": "6e2a1dfb6a55e4ffd71a98564a83a3201dadcc8c",
    "tests/run/own/reserved_receiver.and": "c48c5630efef43bd1555a142184011b47e839deb",
    "tests/run/own/reserved_receiver.out": "e6c29d8dd5b26bec1f9c77fe542ac5e1fe3d1cd8"
}

def check_pins():
    for name, want in PINS.items():
        got = blob_id((ROOT / name).read_bytes())
        if got != want:
            raise ValueError(f"upstream input drift: {name}: {got} != {want}")
    print(f"MATCH {len(PINS)} changed upstream path identities", flush=True)

def lean_check():
    source = HERE / "FieldReservationDelta.lean"
    if re.search(r"\b(?:axiom|unsafe|partial|sorry|admit)\b", source.read_text()):
        raise ValueError("source-level proof escape")
    version = subprocess.check_output(["lean", "--version"], text=True)
    if not version.startswith("Lean (version 4.10.0,"):
        raise ValueError(f"Lean 4.10.0 required: {version}")
    with tempfile.TemporaryDirectory(prefix="field-reservation-lean-") as temp:
        tmp = Path(temp)
        for name in ("FieldReservationDelta.lean", "FieldReservationDeltaStatements.lean",
                     "FieldReservationDeltaReplay.lean"):
            shutil.copyfile(HERE / name, tmp / name)
        controls = {
            "WrongSibling": "example : onOnePath [0,1] [0,2] = true :=\n  sibling_disjoint\n",
            "WrongReservation": "example : recordBreak true true .write = false :=\n  write_breaks\n",
        }
        env = dict(os.environ, LEAN_PATH=str(tmp))
        def lean(*args):
            return subprocess.run(["lean", "-j1", "-DwarningAsError=true", *args],
                                  cwd=tmp, env=env, capture_output=True, timeout=300)
        for args in (("-o", "FieldReservationDelta.olean", "FieldReservationDelta.lean"),
                     ("FieldReservationDeltaStatements.lean",),
                     ("--run", "FieldReservationDeltaReplay.lean")):
            r = lean(*args)
            print(r.stdout.decode(), end="")
            if r.returncode or r.stderr:
                raise RuntimeError((args, r.returncode, r.stderr, r.stdout))
        for name, body in controls.items():
            (tmp / (name + ".lean")).write_text("import FieldReservationDelta\nopen FieldReservationDelta\n" + body)
            r = lean(name + ".lean")
            if r.returncode != 1 or b"type mismatch" not in r.stdout + r.stderr:
                raise ValueError(f"reversed negative control did not fail: {name}")
            print(f"REJECT {name}", flush=True)

BAD = ['tests/compile_fail/own/field_live_uses.and', 'tests/compile_fail/own/field_views.and', 'tests/compile_fail/own/reserved_receiver.and', 'tests/compile_fail/own/reserved_receiver_same_call.and']
GOOD = ['tests/run/own/field_live_uses.and', 'tests/run/own/field_views.and', 'tests/run/own/reserved_receiver.and']

RECEIVERS = (
    "recv_param_nested_write_bad", "recv_write_bad", "recv_move_bad",
    "recv_field_write_bad", "recv_hold_mut_bad", "recv_read_good",
    "recv_other_mut_good",
)

def receiver_source(name):
    data = (ROOT / "stage0/tests/ownership_mir.rs").read_text()
    literal, = re.findall(r'"' + re.escape(name) + r'",\s*("(?:[^"\\]|\\.)*")', data)
    return json.loads(literal)

def receiver_checks(compiler, stage0):
    failures = []
    with tempfile.TemporaryDirectory(prefix="receiver-source-") as temp:
        for name in RECEIVERS:
            path = Path(temp) / (name + ".and")
            path.write_text(receiver_source(name))
            good = name.endswith("_good")
            for label, binary in (("self-hosted", compiler), ("stage0", stage0)):
                r = run(binary, "check", path)
                ok = (r.returncode == 0 and not r.stdout and not r.stderr) if good else (
                    r.returncode == 1 and not r.stdout and re.search(rb"error\[E06\d\d\]", r.stderr))
                if ok:
                    print(f"MATCH {label} receiver {name} source", flush=True)
                else:
                    failures.append(f"{label} {name}: {r.returncode}, {r.stderr[:200]!r}")
    return failures

def receiver_graphs(compiler, replay):
    failures = []
    with tempfile.TemporaryDirectory(prefix="receiver-graph-") as temp:
        for name in RECEIVERS:
            path = Path(temp) / (name + ".and")
            path.write_text(receiver_source(name))
            want = "true" if name.endswith("_good") else "false"
            r = run(compiler, "oc", path)
            verdict = re.findall(rb"main_rows result after = (true|false)\.", r.stdout)
            if r.returncode or len(verdict) != 1:
                failures.append(f"{name}: oc status {r.returncode}, {r.stderr[:200]!r}")
                continue
            actual = verdict[0].decode()
            try:
                with tempfile.TemporaryDirectory(prefix="receiver-replay-") as wd:
                    cwd = Path.cwd()
                    try:
                        os.chdir(wd)
                        replay([(name, actual, r.stdout)])
                    finally:
                        os.chdir(cwd)
                print(f"KERNEL receiver {name} {actual}", flush=True)
                if actual != want:
                    failures.append(f"{name}: source/graph divergence {actual} != {want}")
            except (AssertionError, OSError, ValueError, subprocess.SubprocessError) as exc:
                failures.append(f"{name}: replay pending: {exc}")
    return failures

def reject(compiler, path):
    want = expected_rows(path)
    r = run(compiler, "check", path)
    assert (r.returncode, r.stdout, diagnostic_rows(path, r)) == (1, b"", want)
    print(f"MATCH {path.name} {len(want)} exact rows", flush=True)


def runtime(compiler, stage0):
    failures = []
    assert sum(len(expected_rows(ROOT / p)) for p in BAD) == 43
    for label, binary in (("self-hosted", compiler), ("stage0", stage0)):
        for name in BAD:
            try:
                reject(binary, ROOT / name)
            except (AssertionError, ValueError) as exc:
                failures.append(f"{label} {name}: {exc}")
    for name in GOOD:
        path = ROOT / name
        expected = expected_output(path)
        checks = [run(binary, "check", path) for binary in (compiler, stage0)]
        if any((r.returncode, r.stdout, r.stderr) != (0, b"", b"") for r in checks):
            failures.append(f"{name}: source acceptance pending; not executed")
            continue
        c_outputs = []
        for label, binary in (("self-hosted", compiler), ("stage0", stage0)):
            commands = ("emit-c", "interp", "run", "core") if label == "self-hosted" else ("emit-c", "run")
            for command in commands:
                r = run(binary, command, path)
                ok = r.returncode == 0 and not r.stderr
                if command in ("core", "emit-c"):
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
    return failures + receiver_checks(compiler, stage0)


def graphs(compiler):
    from foreign_calls import replay
    failed = []
    # Actual compiler-emitted graph, not a hand-assembled witness. Independent
    # Rocq + Lean verification is attempted for every changed source.
    for name in BAD + GOOD:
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
                with tempfile.TemporaryDirectory(prefix="field-reservation-graph-") as temp:
                    cwd = Path.cwd()
                    try:
                        os.chdir(temp)
                        replay([(path.stem, actual, r.stdout)])
                    finally:
                        os.chdir(cwd)
                print(f"KERNEL {name} {command} {actual}", flush=True)
                if actual == want:
                    matched = True
                    # Replay the other exporter independently as well.
                else:
                    errors.append(f"{command} replayed {actual}, expected {want}; source/graph divergence")
            except (AssertionError, OSError, ValueError, subprocess.SubprocessError) as exc:
                errors.append(f"{command} replay pending: {exc}")
        if errors:
            print(f"UNRESOLVED_EXPORTS {name}: {errors}", flush=True)
        if not matched or errors:
            failed.append(f"{name}: {'; '.join(errors)}")
    return failed + receiver_graphs(compiler, replay)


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
