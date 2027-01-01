"""New upstream LLVM pilot and module-diagnostic delta only.
The arithmetic model, Core export, actual interpreter/native observations,
and LLVM object parity are separate evidence. No solver proof credit.
"""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[3]
HERE = Path(__file__).resolve().parent
UPSTREAM = "5cbe7a42717e093821c67878c29d8b18e580d348"
# Previous LLVM fixture census retained; shared source pins advanced for the new upstream delta.
PINS = {
    "compiler/src/check_main.and": "d1c0a09cf7326b603cefa470b7ff35e390e31bb2",
    "compiler/src/timings.and": "07ef046f435d2598ec4124870b38c42515c05f7e",
    # Pilot source below pins the conversion-only timing-argument adapter.
    # Unmodified upstream pilot blob: c3dbe82eb5c7b01c4edcc9f55bf33c6e7dfe930c
    "compiler/src/check_user_calls.and": "c7fa69b4446a99ee3b581357ba4dd5f210cfe8ef",
    "compiler/src/check_user_methods.and": "63eead3b18b7dcd3a1a133365cef263729cf195c",
    "compiler/src/driver.and": "b7da0e8e2e3f1f7013c410cb6e5afde3f5c5479c",
    "compiler/src/emit_def.and": "6f41e9775d3a8bcdfff76e7fd75cabe0f8c09ff8",
    "compiler/src/facts.and": "43f7ffc3e2752d5fda75639d6c516f7a28f803d6",
    "compiler/src/loader.and": "1c3b0e7d4cb1ee1b58fb1b03d988691bf62d8782",
    "compiler/src/modules.and": "38ddea3442714e388634c219ab9e75e95516455a",
    "compiler/src/packages.and": "62e6d431b71d693e70eb2bb5cad1263f0e2a5e7a",
    "compiler/src/typeres.and": "37383462d0b55f04004cb83f53e01b84977ecdfd",
    "docs/design/llvm-pilot-status.md": "e727187029b15d6792b2fda7dd1971f2195ba4ba",
    "stage0/tests/module_parity.rs": "8d868852235d027001f75fd6feb30f0adcd32a3e",
    "stage0/tests/package_deps.rs": "d9fd32d726c49fb8901a7c1faed49a71dbb91649",
    "stage0/tests/package.rs": "a996aa8c595f04a9fbe81ba0c18f0b0ab92d34e3",
    "stage0/tests/package/module_aliases.rs": "1dc3f0591b9019ac04e4d73ac3718d1221d248b8",
    "stage0/tests/package/module_types.rs": "de54a5e70c51297de4cc646d98cf3550bc64b428",
    "stage0/tests/package/std_fs.rs": "b224571f0b9fb7f73a372b9a0b5258bb953c14b5",
    "tools/llvm_pilot/andlang.toml": "c00630246b87666937e54085f816e55bc8ee6570",
    "tools/llvm_pilot/compare.and": "6a2c94dda3f124a368b71284265127de35175cd3",
    "tools/llvm_pilot/src/main.and": "ffece06e717c02ceba6d6043bc328fe839640aa5",
    "tools/llvm_pilot/tests/call-bit-and.and": "40361e0d0e637114a4982b3964dff285727599cf",
    "tools/llvm_pilot/tests/call-bit-not.and": "11e540b62b512602555de1d77a70baa358913a61",
    "tools/llvm_pilot/tests/call-bit-or.and": "2814a8332c46ffbff287a6ba971c2eae35a390fa",
    "tools/llvm_pilot/tests/call-bit-xor.and": "ab0a092093890e94e2e44dd259acd131207e45dd",
    "tools/llvm_pilot/tests/call-div-negative.and": "1590f44a904b4e2137bdb6d2fa0be2957d6eeb23",
    "tools/llvm_pilot/tests/call-div-overflow.and": "0658c6287a8d1131b9ebea35f8fe7466713044ea",
    "tools/llvm_pilot/tests/call-div-zero.and": "5bb66d33be7b6db76e686442b02746f7f06541ac",
    "tools/llvm_pilot/tests/call-order.and": "7954b0d3d213220e7b8acc7078ec9877d8d26629",
    "tools/llvm_pilot/tests/call-overflow-mul.and": "90655f8d4b767878c3574b760a33b909ed451ded",
    "tools/llvm_pilot/tests/call-overflow.and": "af26963055afcbb85e9300f185dfcd2607f9c0e9",
    "tools/llvm_pilot/tests/call-rem-negative-left.and": "773e86d3937da779bf37d3bf6eac4b0d7d882f25",
    "tools/llvm_pilot/tests/call-rem-negative-right.and": "488e3e16a27bbe87f390a40d9cc7f3fd2d2ec16d",
    "tools/llvm_pilot/tests/call-rem-overflow.and": "13b12238f63fbf70fb2ead9f38e83aeddb33b5dd",
    "tools/llvm_pilot/tests/call-rem-zero.and": "05a33a3d0972188039c009007dbe9b5df159fff8",
    "tools/llvm_pilot/tests/call-return.and": "07da9b804b547d98afac46174aa5e5f4d736aa92",
    "tools/llvm_pilot/tests/call-shl-negative-count.and": "c9a1a253fdb70a948394f6a5c2b8785f9b064d4b",
    "tools/llvm_pilot/tests/call-shl-oversized.and": "e57bec2850edf13608f64d2a1ca8a904a182d786",
    "tools/llvm_pilot/tests/call-shl.and": "c35eebaba3889fa75c35c059964b3eb1017784b4",
    "tools/llvm_pilot/tests/call-shr-negative-count.and": "e1e90ebaedcc3935a65f7c2985bbcfac30344ee7",
    "tools/llvm_pilot/tests/call-shr-oversized.and": "8890b4e2cfc7ea0bd8f03b16bff3fcfe8e0f5abb",
    "tools/llvm_pilot/tests/call-shr.and": "2bfe053a7bd69c60a01ea8128544fbf145274033",
    "tools/llvm_pilot/tests/call-sub-overflow-negative.and": "b3ef11864c51fa2538395321047e64b1100b693f",
    "tools/llvm_pilot/tests/call-sub-overflow-positive.and": "c5750a26ea771b41ba6029cf5d3cd9e3f8cdb058",
    "tools/llvm_pilot/tests/call-sub.and": "eedf4dd735861addacd18bd95da187843e0df004",
    "tools/llvm_pilot/tests/call-u64.and": "bf6d6e5c6b574b17b9bd973149564601d03c10b1",
    "tools/llvm_pilot/tests/call-unit.and": "a9d201e7caf85282e6e210b97dfb3f964e49192e",
    "tools/llvm_pilot/tests/loop-slot.and": "479ff7205a13a29a2ce3acf837bfb3051cfdd023",
    "tools/llvm_pilot/tests/overflow-add-negative.and": "f1920554787cb748c5094b70a28d6cb229be8c48",
    "tools/llvm_pilot/tests/overflow-add.and": "b63c39e6f7e52c52bcd28a683351fe11e9582f64",
    "tools/llvm_pilot/tests/overflow-mul-negative.and": "433332692fa681c24647680cdc797f011aa5f7a1",
    "tools/llvm_pilot/tests/overflow-mul.and": "be682eb3b1daa549ec26b3ed4364d2c7316951e9",
    "tools/llvm_pilot/tests/overflow-shl-u8.and": "c2283cf71de5d91df1aec13d70ace7732f1d0e65",
    "tools/llvm_pilot/tests/overflow-shl.and": "54aceb7bd0e997ef2f4b3a17ebe3e96407b9e2dc",
    "tools/llvm_pilot/tests/overflow-sub.and": "ad00380d4ab07cddec7245910272786453abf70a",
    "tools/llvm_pilot/tests/refuse/add-i8.and": "a03720ac82131a3473e9452634dc5d2297039a0c",
    "tools/llvm_pilot/tests/refuse/add-u64.and": "4f61103b6894101fdb512530a49a524396aed751",
    "tools/llvm_pilot/tests/refuse/and-i32.and": "19155614e0f92031c6d57262e4e2c01fa0fc19a5",
    "tools/llvm_pilot/tests/refuse/branch-bool.and": "e9241686194e972cc493efdedcff4b410c097079",
    "tools/llvm_pilot/tests/refuse/callee-neg.and": "e4ab645e107b2f54b44c7648717713ab28808429",
    "tools/llvm_pilot/tests/refuse/convert-u8.and": "3c2234ec17e56389aa92910597a7d15b07933ae7",
    "tools/llvm_pilot/tests/refuse/recursion-mutual.and": "bb2809c852bd78e639bed96d1ef51e79fae288b7",
    "tools/llvm_pilot/tests/refuse/recursion.and": "f6d1a1e418256632bed0c7e88bad49d4ac8a690c",
    "tools/llvm_pilot/tests/safe-add.and": "3a1f382171b6ebed79882acc4fd1038ea0f7b640",
    "tools/llvm_pilot/tests/safe-bounds.and": "d8b17e7bbcee1f39db57a704d3d0601f627eb891",
    "tools/llvm_pilot/tests/safe-mul.and": "484b109b44ec3b69c7aa465a9a7ed7d74d82a71c",
    "tools/llvm_pilot/tests/shift-count-u8.and": "04b0d6252d3462bded991fb8fda4407ccbcc8823"
}
TESTS = ROOT / "tools/llvm_pilot/tests"

def sha(data):
    return hashlib.sha256(data).hexdigest()

def git_blob(data):
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()

def require_pins():
    for path, want in PINS.items():
        if git_blob((ROOT / path).read_bytes()) != want:
            raise ValueError(f"upstream delta changed: {path}")
    print(f"Exact conversion inputs at upstream {UPSTREAM}: {len(PINS)} blobs verified, including the timing-argument adapter.")

def cases():
    text = (ROOT / "tools/llvm_pilot/compare.and").read_text()
    fixtures = {}
    for name, status in re.findall(r'all\.push\(exits\("([a-z0-9-]+)", (\d+)\)\)', text):
        if name in fixtures:
            raise ValueError(f"duplicate fixture: {name}")
        fixtures[name] = (int(status), b"", b"")
    for name, message, site in re.findall(r'all\.push\(panics\("([a-z0-9-]+)", "([^"]+)", "([0-9]+:[0-9]+)"\)\)', text):
        if name in fixtures:
            raise ValueError(f"duplicate fixture: {name}")
        fixtures[name] = (101, b"", f"panic: {message}\n  at {name}.and:{site}\n".encode())
    refused = re.findall(r'all\.push\(refuses\("([a-z0-9-]+)", "([^"]+)"\)\)', text)
    if len(fixtures) != 38 or len(refused) != 8:
        raise ValueError("fixture census changed")
    if set(fixtures) != {p.stem for p in TESTS.glob("*.and")}:
        raise ValueError("fixture list differs from directory")
    if {n for n,_ in refused} != {p.stem for p in (TESTS/"refuse").glob("*.and")}:
        raise ValueError("refusal list differs from directory")
    return fixtures, refused

def run(argv, cwd, env=None, timeout=300):
    return subprocess.run([str(x) for x in argv], cwd=cwd, env=env,
                          capture_output=True, timeout=timeout)

def require(r):
    if r.returncode:
        raise RuntimeError(f"{r.args} status={r.returncode}\n{r.stdout!r}\n{r.stderr!r}")
    return r.stdout

def lean_check(tmp):
    version = require(run(["lean", "--version"], tmp)).decode()
    if not version.startswith("Lean (version 4.10.0,"):
        raise ValueError(f"pinned Lean 4.10.0 required: {version}")
    model = (HERE / "LLVMPilot.lean").read_text()
    if re.search(r"\b(?:axiom|unsafe|partial|sorry|admit)\b", model):
        raise ValueError("source-level proof escape")
    for name in ("LLVMPilot.lean", "LLVMPilotReplay.lean",
                 "LLVMPilotStatements.lean"):
        shutil.copyfile(HERE / name, tmp / name)
    (tmp / "Wrong.lean").write_text("import LLVMPilot\nopen LLVMPilot\nexample (a b : Int) (ha : inRange a) (hb : inRange b) :\n  addSignGuard a b (wrapOne (a+b)) ↔ inRange (a+b) :=\n  add_sign_guard a b ha hb\n")
    env = dict(os.environ, LEAN_PATH=str(tmp))
    def lean(*args):
        return run(["lean", "-DwarningAsError=true", *args], tmp, env)
    require(lean("-o", "LLVMPilot.olean", "LLVMPilot.lean"))
    require(lean("LLVMPilotStatements.lean"))
    print(require(lean("--run", "LLVMPilotReplay.lean")).decode(), end="")
    wrong = lean("Wrong.lean")
    if wrong.returncode != 1 or b"type mismatch" not in wrong.stdout + wrong.stderr:
        raise RuntimeError(f"inverted guard control did not fail by type mismatch: {wrong}")
    print("Frozen statements and inverted-guard negative control passed.")

def env_for(tmp):
    return dict(os.environ, ANDLANG_STD_DIR=str(ROOT/"std"),
                ANDLANG_RUNTIME_DIR=str(ROOT/"runtime"),
                ANDLANG_CACHE_DIR=str(tmp/"cache"))

def reference_check(tmp, compiler, fixtures, refused):
    env = env_for(tmp)
    failures = []
    for name in sorted(fixtures):
        source = TESTS / (name + ".and")
        rel = source.relative_to(ROOT)
        core = run([compiler,"core","--error-format=short",rel], ROOT, env)
        # The textual Core dump is an observation, not a theorem.
        print("CORE", name, core.returncode, sha(core.stdout), flush=True)
        if core.returncode != 0 or not core.stdout or core.stderr:
            failures.append(f"{name}: checked Core export {core.stderr!r}")
        interp = run([compiler,"interp","--error-format=short",rel], ROOT, env)
        binary = tmp / name
        build = run([compiler,"build",rel,"-o",binary], ROOT, env)
        if build.returncode or not binary.is_file():
            failures.append(f"{name}: C build {build.returncode} {build.stderr!r}")
            continue
        native = run([binary], ROOT, env)
        def outcome(r): return (r.returncode,r.stdout,r.stderr)
        want = fixtures[name]
        if outcome(interp) != want or outcome(native) != want:
            failures.append(f"{name}: want={want!r} interp={outcome(interp)!r} native={outcome(native)!r}")
        else:
            print(f"REFERENCE MATCH {name} status={want[0]}", flush=True)
    # These are valid/refused Core exports, not LLVM rejection evidence.
    # Do not execute the recursion controls.
    for name,_ in refused:
        rel = (TESTS/"refuse"/(name+".and")).relative_to(ROOT)
        core=run([compiler,"core","--error-format=short",rel],ROOT,env)
        print("REFUSAL CORE OBSERVATION",name,core.returncode,sha(core.stdout),repr(core.stderr),flush=True)
    print(json.dumps({"reference_failures":failures},indent=2))
    if failures:
        raise SystemExit(1)

def llvm_check(tmp, compiler, config):
    ver = require(run([config,"--version"], ROOT)).decode().strip()
    if ver != "21.1.8":
        raise RuntimeError(f"LLVM 21.1.8 required, got {ver}")
    lib = require(run([config,"--libdir"], ROOT)).decode().strip()
    env = env_for(tmp)
    env["LIBRARY_PATH"] = lib + os.pathsep + env.get("LIBRARY_PATH","")
    env["LD_LIBRARY_PATH"] = lib + os.pathsep + env.get("LD_LIBRARY_PATH","")
    harness = tmp/"compare"
    require(run([compiler,"build","tools/llvm_pilot/compare.and","-o",harness],ROOT,env))
    r = run([harness,compiler,tmp],ROOT,env,timeout=900)
    log = r.stdout.decode(errors="replace")
    print(log,end="")
    if r.stderr:
        print(r.stderr.decode(errors="replace"))
    checks = (len(re.findall(r": MATCH llvm\[",log)) == 38,
              len(re.findall(r": REFUSED ",log)) == 8,
              len(re.findall(r": EXACT ",log)) == 5,
              log.count(": DAMAGE-FOUND ") == 1,
              log.endswith("compare: ok\n"))
    if r.returncode != 0 or not all(checks):
        raise RuntimeError(f"LLVM parity/refusal/path/damage checks failed: {checks}")

def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--lean",action="store_true")
    ap.add_argument("--compiler",type=Path)
    ap.add_argument("--llvm-config")
    args=ap.parse_args()
    if args.llvm_config and not args.compiler:
        ap.error("LLVM mode requires a compiler")
    require_pins()
    fixtures,refused=cases()
    print(f"Exact fixture census: {len(fixtures)} execution cases and {len(refused)} refusal cases.")
    if args.lean:
        with tempfile.TemporaryDirectory(prefix="llvm-lean-") as work:
            lean_check(Path(work))
    if args.compiler:
        with tempfile.TemporaryDirectory(prefix="llvm-delta-") as work:
            if args.llvm_config:
                llvm_check(Path(work),args.compiler.resolve(strict=True),args.llvm_config)
            else:
                reference_check(Path(work),args.compiler.resolve(strict=True),fixtures,refused)

if __name__ == "__main__":
    main()
