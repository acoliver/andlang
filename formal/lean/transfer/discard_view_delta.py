"""Exact new upstream discard and scoped-view delta at e3d91f58.

Compiler checks, runtime observations and concrete graph replay are separate.
Rejected source fixtures are checked only, never executed. No solver credit.
"""
import argparse
import codecs
import hashlib
import os
from pathlib import Path
import re
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[3]
PINS = {
    "compiler/src/body.and": "a34576f348f0cfe944ecb7e710473015f0adcbd9",
    "compiler/src/borrow.and": "c7273a6e488e87271debd73390274301a434dad8",
    "compiler/src/borrow_capture.and": "4d1243cce551c0789167b199883bc4c3c8ff5dc3",
    "compiler/src/borrow_conflict.and": "3273bee83497209e9e64358580895ea52647fe5b",
    "compiler/src/borrow_escape.and": "c4d3d10415df5484d6525e58a0b8ba704a637bbe",
    "compiler/src/borrow_expr.and": "08022ae7d61d3c64415b7e85687f2aae03e7d210",
    "compiler/src/borrow_live_loops.and": "f3adccef968a7878a76dbd92eaf0c9d5815869ce",
    "compiler/src/borrow_places.and": "3b5dde8041a92e6a0ed214c60029278a8d907d2e",
    "compiler/src/borrow_temps.and": "b8b925c25b424b875aec954afd9b76f28f59ca70",
    "compiler/src/borrow_types.and": "9c8c72b834483ad481904d83721408d95443a801",
    "compiler/src/borrow_walk.and": "da9d7b80b2d3327fcd1d1e2a5bab805436d3e307",
    "compiler/src/check_body.and": "c84b6e6efc5cc9bb49fc82ba2599d768a7b707db",
    "compiler/src/check_calls.and": "c1563caaa5b273d9c1d551d198b0f24d01611383",
    "compiler/src/check_closure.and": "1de490552a5e34a25fbc1906a50ef5f002873d03",
    "compiler/src/check_discard.and": "722f947d69b7f8aea987deaa5769f0bd13149e84",
    "compiler/src/check_loops.and": "67be127b0e5c15d8c346fe36a115fc0cc75f74d8",
    "compiler/src/check_ops.and": "e9b5fa841f47e8789fcee5f67efadc39ae28571e",
    "compiler/src/core_lower.and": "ca0d2da1776dad65378ba14bb1b9820ec0463c7e",
    "compiler/src/emit_block.and": "350b1f3e1b84c522ff680db041752dfd1e353d1c",
    "compiler/src/emit_pat.and": "4e991b8cd32dec340e55e7c84545eb8bd7e3846d",
    "compiler/src/finish_body.and": "1c3c68dcb370c7953e6e83ff0c356cb60158a097",
    "compiler/src/globals.and": "e053d2d5c7697787a503b7499e023ed49e95e2cf",
    "compiler/src/main.and": "840f6f94043bef86cb6daa92658b2154c265e966",
    "docs/design/decisions.md": "fe85e6dddf03c99eccf10970dd69d899b67eaede",
    "docs/spec/full/04-items.md": "e25d62d82e8ff221639a697f5f7e62e2838da558",
    "docs/spec/full/05-expressions.md": "a0b7eb892965201fb71c34ec371c158009e03bc8",
    "formal/oracle/og_element_arg_bad.and": "ea47f04c08053ce2aca3bc9ab367fedd9a36b1cd",
    "formal/oracle/og_element_builtin_bad.and": "52b6ca4576aa39ab5c07cfbb48623664870f3ae0",
    "formal/oracle/og_element_store_bad.and": "a45bdb17c7dc6704177195a32f8838f9ce5f9ef6",
    "formal/oracle/og_own_index_bad.and": "ed53f2ac5334a43b1f0b711232546340bcb408a3",
    "formal/theories/OgInstance.v": "28252c320481a20edbbd1dad260ae45150031355",
    "stage0/src/borrow.rs": "321dce719cf52d190ea129f2eeda9b062690b996",
    "stage0/src/borrow/escape.rs": "0a6b9c4c833db3dfb4090520aa8a48ff11d9b871",
    "stage0/src/borrow/live.rs": "f26fa740c2f4db93b87e9dbb8305064349d8a15e",
    "stage0/src/borrow/live/blocks.rs": "3551f24cb74bee1b2284d590b439016718694624",
    "stage0/src/borrow/live/diagnostic.rs": "ede2152b83b01f6414e810d5514fc613ac3072df",
    "stage0/src/borrow/live/loops.rs": "50cdca7f80d1e94028dcf5ed5b5b3fc2ce0e9469",
    "stage0/src/borrow/live/places.rs": "9f44e78db2b1505ac86ae38bb8cb3b47a8278890",
    "stage0/src/borrow/pattern.rs": "53b8469d50e584c828c8de561220335d49ce1720",
    "stage0/src/borrow/temporaries.rs": "fad16ecabfc21a46c1f2adc86ad780e74abf5946",
    "stage0/src/check/closure.rs": "e722a430da566569ddb3fb3251dc1416f5dacf51",
    "stage0/src/check/contracts.rs": "3222cdb3b0ec666a49c1fc8aea79213a36a8e5f2",
    "stage0/src/check/finish.rs": "02d14a8493808d0a3cadc40f03f71972a39df94b",
    "stage0/src/check/index.rs": "fe5690bb393662a2a0dc1614a27516581ef68772",
    "stage0/src/check/infer.rs": "ede91a5a497e15c55b6bd18f5fe672edf58b3101",
    "stage0/src/check/mod.rs": "d67c17484a56ced24c7b28530f6cdcb13dee1a9e",
    "stage0/src/check/ops.rs": "ccd74e18d8ce01e815bba3e8e407bb329f04a2c1",
    "stage0/src/check/paths.rs": "19201cf20947d5efebe4dd72b060f577418abcac",
    "stage0/src/check/program.rs": "086623d8d5213aa5fabddf797600f37a937831c6",
    "stage0/src/check/stmt.rs": "8b844363edd317969e2143a6a98807f075495abd",
    "stage0/src/emit_c/block.rs": "2ca08983e661be61e923235ef52ebb6418b49ba7",
    "stage0/src/emit_c/control.rs": "f36dc89743cad3cbcae4b6f9bcb089df1cff82fa",
    "stage0/src/emit_c/expr.rs": "7f4fde6fbc69cc74cfe7780f78f2ecbf09579cdb",
    "stage0/src/emit_c/mod.rs": "6d0b8e648aa370ded841db774e4d639799bc7123",
    "stage0/src/emit_c/program.rs": "e10a1082d743dcd36f73087c14ee72e58bb81f1e",
    "stage0/tests/conformance.rs": "b3685f5cff75402a83eb85c8e4699bc9af4ab133",
    "stage0/tests/discarded_tails.rs": "142cf0ced0533831f30ce8595069633cb456a9f9",
    "stage0/tests/interpreter.rs": "196315ff3614b6c945c556ac91c5214d8c8b35ce",
    "stage0/tests/ir_dump.rs": "addcea15dd9726ad81b16471a1da1558897b0b9c",
    "stage0/tests/module_parity.rs": "b18e4d89fb20e7f1578c6d96209b74d5b88204af",
    "stage0/tests/ownership_batches/scoped.rs": "36e4cc81418b94c0e33ef1d81e2ca398619c0d8a",
    "stage0/tests/ownership_batches/views.rs": "e30e32a15775e4fcc9b38a2990d07c5070ccdf95",
    "stage0/tests/ownership_elements.rs": "d2617a811a98c6d341707f4d7bfde051669b56f3",
    "stage0/tests/ownership_mir.rs": "0ed2213c063fbbd361d8cc879a9c500e807803b6",
    "stage0/tests/ownership_rules.rs": "6f2ec54b995bebcdc333bebda3a7336deca239bb",
    "stage0/tests/ownership_still.rs": "0ea5c5a8a1a8ec9395ed033c3a3e7783646b2e7a",
    "stage0/tests/self_host.rs": "3f95d5f5fbb1af500a3ee30c00ab5740b1f71775",
    "tests/check/body_not_unit.and": "bbe7596872b321dbc92e4764c8ebe23eace2a947",
    "tests/check/discarded_inference.and": "72c3a965191a2f0cd810e15ae5c51bf2cf339d7d",
    "tests/check/discarded_inference_warnings.and": "923a6ab4816583b590685c8dad784c177cd06bbf",
    "tests/compile_fail/loop/body_not_unit.and": None,
    "tests/compile_fail/own/block_local_view_escapes.and": "a448b43ab79f492c28e35c76628be7b26283aa6a",
    "tests/compile_fail/own/condition_temporary_views.and": "b8f22519f0a6309a4e293b536de84a19103874f8",
    "tests/compile_fail/own/result_temporary_views.and": "cac9605b9e1a676e6349ac7b5ba56ae56c7426c6",
    "tests/compile_fail/own/returned_view_field_freed.and": "97e6b3504f9663658d415d2c830f421fb125bf8a",
    "tests/compile_fail/stmt/discarded_inference.and": "84e706aaa0bf7668b7c4442b4e68812abdb554c6",
    "tests/run/own/condition_temporary_controls.and": "c52efb8e49b4ca7cb90872cd0deda36f197fa18d",
    "tests/run/own/condition_temporary_controls.out": "84846f0abbc5abffeb4b13fbb9b2e51bd4764b1b",
    "tests/run/own/result_temporary_controls.and": "a1916a6a1a606357531c78ffdca3c5f05aea0724",
    "tests/run/own/result_temporary_controls.out": "a589a420382cb3aded884473d4e2a9963e0d4cca",
    "tests/run/own/returned_view_controls.and": "813056c50aacc77c2c344762a5f5c24eda1c0488",
    "tests/run/own/returned_view_controls.out": "161a8ac1e4cd14692cc65262272bc22ba5d9dc34",
    "tests/run/stmt/discarded_pattern.and": "1438c2b263fb9d61f26e7aa8c026c3d81f818950"
}
CHECKS = (
    "tests/check/body_not_unit.and",
    "tests/check/discarded_inference.and",
    "tests/check/discarded_inference_warnings.and",
    "tests/compile_fail/stmt/discarded_inference.and",
    "tests/compile_fail/own/block_local_view_escapes.and",
    "tests/compile_fail/own/condition_temporary_views.and",
    "tests/compile_fail/own/result_temporary_views.and",
    "tests/compile_fail/own/returned_view_field_freed.and",
)
RUNS = (
    "tests/run/stmt/discarded_pattern.and",
    "tests/run/own/condition_temporary_controls.and",
    "tests/run/own/result_temporary_controls.and",
    "tests/run/own/returned_view_controls.and",
)
ORACLE = "formal/oracle/og_instance.and"
GENERATED = "formal/theories/OgInstance.v"


def blob_id(data):
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()


def check_pins():
    for name, want in PINS.items():
        path = ROOT / name
        got = blob_id(path.read_bytes()) if path.is_file() else None
        if got != want:
            raise ValueError(f"upstream input drift: {name}: {got} != {want}")
    print(f"MATCH {len(PINS)} upstream path identities (including deletion)", flush=True)


def diagnostic_rows(path, result):
    rows = []
    for line in result.stderr.decode("utf-8").splitlines():
        m = re.fullmatch(r"(.+):(\d+):(\d+): (error|warning)\[([EW]\d+)\]: .*", line)
        if not m or (ROOT / m[1]).resolve() != path.resolve():
            raise ValueError(f"unexpected diagnostic for {path.name}: {line}")
        rows.append((m[4], m[5], int(m[2]), int(m[3])))
    return sorted(rows)


def expected_rows(path):
    text = path.read_text()
    assert "// no-other-diagnostics" in text, path
    return sorted((kind, code, int(line), int(col))
                  for kind, code, line, col in re.findall(
                      r"^// expect-(error|warning): ([EW]\d+) at (\d+):(\d+)$", text, re.M))


def expected_output(path):
    out = path.with_suffix(".out")
    if out.is_file():
        return out.read_bytes()
    value, = re.findall(r"^// stdout: (.*)$", path.read_text(), re.M)
    return codecs.decode(value, "unicode_escape").encode("utf-8")


def runtime(compiler):
    failed = []
    for name in CHECKS:
        path = ROOT / name
        want = expected_rows(path)
        status = int(any(row[0] == "error" for row in want))
        r = run(compiler, "check", path)
        try:
            assert (r.returncode, r.stdout, diagnostic_rows(path, r)) == (status, b"", want)
            print(f"MATCH check {name}: {len(want)} diagnostics", flush=True)
        except (AssertionError, ValueError) as exc:
            failed.append(f"{name}: check mismatch: {exc}")
    for name in RUNS:
        path = ROOT / name
        expected = expected_output(path)
        r = run(compiler, "check", path)
        if (r.returncode, r.stdout, r.stderr) != (0, b"", b""):
            failed.append(name + ": legal source check mismatch")
            continue
        for command in ("core", "interp", "run"):
            r = run(compiler, command, path)
            good = (r.returncode == 0 and not r.stderr and
                    (bool(r.stdout) if command == "core" else r.stdout == expected))
            if good:
                print(f"MATCH {command} {name}", flush=True)
            else:
                failed.append(f"{name}: {command} mismatch, status {r.returncode}")
    return failed


def run(compiler, command, path):
    env = dict(os.environ, ANDLANG_STD_DIR=str(ROOT / "std"),
               ANDLANG_RUNTIME_DIR=str(ROOT / "runtime"))
    args = [str(compiler), command, "--error-format=short", str(path)]
    if command in ("interp", "run"):
        args += ["--"]
    return subprocess.run(args, cwd=ROOT, env=env, capture_output=True, timeout=180)


def graphs(compiler):
    from foreign_calls import replay
    failed = []
    # Every graph has an exact independent verdict requirement. A refusal,
    # conditional export, or disagreement is an open obligation, not evidence.
    for name in (ORACLE, *RUNS):
        path = ROOT / name
        r = run(compiler, "og", path)
        verdicts = re.findall(rb"main_rows result after = (true|false)\.", r.stdout)
        if r.returncode != 0 or r.stderr or verdicts != [b"true"]:
            failed.append(f"{name}: no matching unconditional graph (status {r.returncode})")
            continue
        if name == ORACLE and r.stdout != (ROOT / GENERATED).read_bytes():
            failed.append(f"{name}: fresh export differs from checked-in {GENERATED}")
            continue
        if name == ORACLE:
            print("MATCH exact OgInstance.v compiler export", flush=True)
        try:
            with tempfile.TemporaryDirectory(prefix="discard-graph-") as work:
                cwd = Path.cwd()
                try:
                    os.chdir(work)
                    replay([(path.stem, "true", r.stdout)])
                finally:
                    os.chdir(cwd)
            print(f"KERNEL concrete caller graph replayed: {name}", flush=True)
        except (AssertionError, OSError, ValueError, subprocess.SubprocessError) as exc:
            failed.append(f"{name}: kernel replay failed: {exc}")
    return failed


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("compiler", nargs="?", type=Path)
    p.add_argument("--pins-only", action="store_true")
    p.add_argument("--graphs", action="store_true")
    args = p.parse_args()
    check_pins()
    if args.pins_only:
        return
    if not args.compiler:
        p.error("compiler required")
    compiler = args.compiler.resolve(strict=True)
    failed = graphs(compiler) if args.graphs else runtime(compiler)
    for error in failed:
        print("PENDING", error, flush=True)
    if failed:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
