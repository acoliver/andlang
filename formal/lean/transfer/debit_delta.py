"""Replay only upstream #349's fixed debit proof experiments and real interpreter cases."""
import argparse
import hashlib
import os
from pathlib import Path
import shutil
import signal
import subprocess
import sys
import tempfile
import time

ROOT = Path(__file__).resolve().parents[3]
DEBIT = ROOT / "formal/debit"
CASES = ROOT / "formal/cases/adequacy"
PINS = {
  "formal/debit/README.md": "32c923edf3759adf62d9a66f86ae43d90423adf8",
  "formal/debit/Replay.lean": "872b28dcff6d3766037798736efb1024435344d3",
  "formal/debit/amounts/AmountsModel.lean": "81fcec710692b8cf53b7826809a3ce50cf55fa06",
  "formal/debit/amounts/AmountsProofs.lean": "162b5e6862402b60686fd136bdc359a3f1f37d08",
  "formal/debit/amounts/AmountsReplay.lean": "75d82a7f6d037fbec0d4e981f6adbeb3d0ee4aaa",
  "formal/debit/amounts/README.md": "8008e64a260883cb5ce446981e33be2938dd5349",
  "formal/debit/amounts/amounts.and": "5dc30a3b1a46b5af96c8914aa6aeae105670ddbc",
  "formal/debit/amounts/controls.py": "3e872274b1335bd82255d7d49d5f197c26178061",
  "formal/debit/amounts/reconstruct.py": "aa54c7f3ced991f3f15fe2d0eba9561ea8b05be0",
  "formal/debit/amounts/replay.py": "9df7a893e8946ddad6c00f174dcb52776caccf19",
  "formal/debit/amounts/shape.core": "1a168f170b238cd85916d1c5bfca6cd983952b58",
  "formal/debit/batch/Model.lean": "827721b12cf2f068f815f73be6b03b7743b0e859",
  "formal/debit/batch/Proofs.lean": "6bad4c3d2adbd6d23bd5a2e28005ddf22351391b",
  "formal/debit/batch/README.md": "9d689f9e5e36fe11354694b31316f43e9e201c68",
  "formal/debit/batch/Replay.lean": "d1497aab8393288b8a44c898339d1e5095d13756",
  "formal/debit/batch/batch.and": "5b2f91dadbf598522cc9ecc66005f2daa7a8fc27",
  "formal/debit/batch/controls.py": "f42c3fc8846ae879b81698e235b9f8e2f0eb3d28",
  "formal/debit/batch/reconstruct.py": "9de0d41169b22a475d90d0418b30b8c0f8b16ede",
  "formal/debit/batch/replay.py": "61d7448b47d98ce2da140172fef376a584cde6b1",
  "formal/debit/controls.py": "7cf8ef4c615aee7abb31877f454933129f813478",
  "formal/debit/decode.py": "c9a39cc86d776d22ec469eb50ea7c9c91614b40f",
  "formal/debit/goals.py": "b5a8e49b2f9de9d199230d0ed50d93aaf2e49a9b",
  "formal/debit/prepare.py": "e7ce04b982854fe81b60568de71adf084810c5e6",
  "formal/debit/submit.py": "b8fce0dc1e1f0d4d7210a740cd4e80761bcf8767",
  "formal/cases/adequacy/application_debit.and": "7d3d01fc2eb069c48c77d5a1720c3b3d896d2c7c",
  "formal/cases/adequacy/application_debit_weak.and": "aebfb7e617a3885b24ccfefda551d1552a9f52c0"
}

def require(ok, message):
    if not ok:
        raise RuntimeError(message)

def pins(root):
    for path, expected in PINS.items():
        data = (root / path).read_bytes()
        actual = hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()
        require(actual == expected, f"unreviewed input: {path}: {actual}")
    print(f"Exact Git blob identities: {len(PINS)} (24 upstream paths, two input fixtures)")

def group_rss(pid):
    # Linux CI; each subprocess has its own process group, all helpers serialized.
    total = 0
    for entry in Path("/proc").glob("[0-9]*/stat"):
        try:
            row = entry.read_text().rsplit(")", 1)[1].split()
            if int(row[2]) == pid:
                total += int(row[21]) * os.sysconf("SC_PAGE_SIZE")
        except (FileNotFoundError, ProcessLookupError, PermissionError):
            continue
    return total

def run(argv, cwd, env, expected=0, stdout=None, contains=None, quiet=False):
    print("+", " ".join(map(str, argv)), flush=True)
    with tempfile.TemporaryFile() as out, tempfile.TemporaryFile() as err:
        proc = subprocess.Popen(list(map(str, argv)), cwd=cwd, env=env,
                                stdout=out, stderr=err, start_new_session=True)
        start = time.monotonic()
        try:
            while proc.poll() is None:
                if group_rss(proc.pid) > 2 * 1024**3:
                    raise RuntimeError("process group exceeded 2 GiB")
                if time.monotonic() - start > 180:
                    raise RuntimeError("command timed out")
                available = next(int(line.split()[1]) for line in
                                 Path("/proc/meminfo").read_text().splitlines()
                                 if line.startswith("MemAvailable:"))
                if available < 512 * 1024:
                    raise RuntimeError("host memory pressure")
                time.sleep(0.2)
        finally:
            if proc.poll() is None:
                os.killpg(proc.pid, signal.SIGKILL)
                proc.wait()
        out.seek(0)
        err.seek(0)
        output, errors = out.read(), err.read()
    if not quiet or proc.returncode != expected:
        if output: print(output.decode(errors="replace"), end="")
        if errors: print(errors.decode(errors="replace"), end="", file=sys.stderr)
    require(proc.returncode == expected, f"expected exit {expected}, got {proc.returncode}")
    if stdout is not None:
        require(output == stdout, f"unexpected stdout: {output!r}")
    if contains is not None:
        require(contains in output + errors, f"missing diagnostic {contains!r}")
    return output

def edit(data, old, new):
    require(data.count(old) == 1, f"expected one edit: {old!r}")
    return data.replace(old, new)

def source(folder, filename, data):
    folder.mkdir()
    (folder / filename).write_bytes(data)
    return folder

def main(andc, work):
    env = dict(os.environ)
    for name in ("tmp", "cache"):
        (work / name).mkdir()
    env.update(TMPDIR=str(work/"tmp"), TMP=str(work/"tmp"), TEMP=str(work/"tmp"),
               XDG_CACHE_HOME=str(work/"cache"), ANDLANG_CACHE_DIR=str(work/"cache"),
               ANDLANG_STD_DIR=str(ROOT/"std"), ANDLANG_RUNTIME_DIR=str(ROOT/"runtime"),
               LEAN_NUM_THREADS="1", ELAN_TOOLCHAIN="leanprover/lean4:v4.10.0")
    py = [sys.executable, "-B"]
    lean = ["lean", "-j1", "-M1536", "-DwarningAsError=true"]
    version = run(["lean", "--version"], work, env)
    require(b"4.10.0" in version, "expected pinned Lean 4.10.0")
    smoke = work/"Smoke.lean"
    smoke.write_text("import Std\nexample : (1 : Nat) = 1 := rfl\n")
    run(lean + [smoke], work, env)

    def checked(folder, filename, listing):
        listing.write_bytes(run([andc, "core", "--error-format=short", filename],
                                folder, env, quiet=True))

    def interp(folder, filename, output, expected=0, diagnostic=None):
        run([andc, "interp", "--error-format=short", "--contracts=all", filename],
            folder, env, expected=expected, stdout=output, contains=diagnostic)

    core = work/"core"
    core.mkdir()
    strong = (CASES/"application_debit.and").read_bytes()
    weak = (CASES/"application_debit_weak.and").read_bytes()
    stale = edit(strong, b"ensures result >= 0 && result == balance - withdrawal - fee",
                 b"ensures result >= 0 && result == balance - withdrawal")
    for name, data, filename in (
        ("strong", strong, "application_debit.and"),
        ("weak", weak, "application_debit_weak.and"),
        ("stale", stale, "application_debit.and"),
    ):
        folder = source(work/name, filename, data)
        checked(folder, filename, core/(name+".core"))
        if name in ("strong", "weak"):
            interp(folder, filename, b"68\n" if name == "strong" else b"70\n")
    evidence = work/"debit.evidence"
    replay = work/"debit-replay"
    run(py+[DEBIT/"submit.py", core, evidence], work, env)
    run(py+[DEBIT/"prepare.py", core, evidence, replay], work, env)
    shutil.copyfile(DEBIT/"Replay.lean", replay/"Replay.lean")
    lean_env = dict(env, LEAN_PATH=str(replay))
    for name in ("Goals", "Proofs"):
        run(lean+["-o", name+".olean", name+".lean"], replay, lean_env)
    run(lean+["--run", "Replay.lean"], replay, lean_env,
        contains=b"weak: fee law refuted at (100, 30, 2) by 70")
    run(py+[DEBIT/"controls.py", core, evidence], work, env)
    rejected = work/"debit-rejected"
    run(py+[DEBIT/"prepare.py", "--fee-edit", core, evidence, rejected],
        work, env, expected=1, contains=b"uncovered: stale evidence")
    require(not rejected.exists(), "stale evidence produced a replay directory")

    def loop_pilot(name, changed, base_names):
        pilot = DEBIT/name
        filename = name+".and"
        current = (pilot/filename).read_bytes()
        original, mutant = (source(work/(name+"-"+label), filename, data)
                            for label, data in (("original", current), ("changed", changed)))
        for folder in (original, mutant):
            checked(folder, filename, folder/(name+".core"))
        interp(original, filename, b"376\n364\n")
        interp(mutant, filename, b"378\n368\n" if name == "batch" else b"376\n364\n")
        build = work/(name+"-replay")
        build.mkdir()
        build_env = dict(env, LEAN_PATH=str(build))
        for module, directory in base_names:
            shutil.copyfile(directory/(module+".lean"), build/(module+".lean"))
            run(lean+["-o", module+".olean", module+".lean"], build, build_env)
        bundle, relabeled = work/(name+".evidence"), work/(name+".relabeled")
        run(py+[pilot/"replay.py", "submit", original, bundle], build, build_env)
        run(py+[pilot/"controls.py", original, mutant, bundle, relabeled], build, build_env)
        for folder, proof, code, message in (
            (original, bundle, 0, b"conditional:"),
            (mutant, bundle, 1, b"uncovered: stale source or Core"),
            (mutant, relabeled, 3, b"tool-error: substituted"),
        ):
            run(py+[pilot/"replay.py", "check", folder, proof], build, build_env,
                expected=code, contains=message)

    batch_dir = DEBIT/"batch"
    amount_dir = DEBIT/"amounts"
    batch = (batch_dir/"batch.and").read_bytes()
    amounts = (amount_dir/"amounts.and").read_bytes()
    no_fee = edit(batch, b"left = left - xs[i] - 2", b"left = left - xs[i]")
    loose = edit(amounts, b"xs[j] > 100", b"xs[j] > 200")
    base_modules = [(name, batch_dir) for name in ("Model", "Proofs")]
    loop_pilot("batch", no_fee, base_modules)
    loop_pilot("amounts", loose, base_modules+[(name, amount_dir) for name in
                                              ("AmountsModel", "AmountsProofs")])
    for payment in (0, 101):
        data = edit(amounts, b"[30, 10]", f"[30, {payment}]".encode())
        folder = source(work/f"amount-invalid-{payment}", "amounts.and", data)
        interp(folder, "amounts.and", None, 101, b"precondition failed: payable(xs)")
    folder = source(work/"amount-cap-witness", "amounts.and",
                    edit(loose, b"[30]", b"[150]"))
    interp(folder, "amounts.and", b"256\n364\n")
    print("Replay complete: 19 debit, 7 batch and 6 amounts root checks (2 repeated roots).")
    print("Conditional only: frontend, validator, model and shared-borrow premises remain open/trusted.")

if __name__ == "__main__":
    args = argparse.ArgumentParser(description=__doc__)
    args.add_argument("andc", nargs="?", type=Path)
    args.add_argument("--pins-only", action="store_true")
    opts = args.parse_args()
    pins(ROOT)
    if not opts.pins_only:
        require(opts.andc is not None, "required self-hosted compiler")
        with tempfile.TemporaryDirectory(prefix="debit-delta-") as tmp:
            main(opts.andc.resolve(), Path(tmp))
