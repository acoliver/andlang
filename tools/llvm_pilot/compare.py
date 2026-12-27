#!/usr/bin/env python3
"""Compare the LLVM pilot, generated C executable, and Core interpreter."""

from __future__ import annotations

import os
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[2]
PILOT = ROOT / ".andlang-tmp/llvm-pilot"
ANDC = ROOT.parent / "gate3-cut/.andlang-tmp/andc_base"
WORK = ROOT / ".andlang-tmp/compare"
TESTS = Path(__file__).resolve().parent / "tests"


def run(argv: list[str]) -> subprocess.CompletedProcess[bytes]:
    return subprocess.run(argv, cwd=ROOT, env=os.environ.copy(), capture_output=True)


def outcome(result: subprocess.CompletedProcess[bytes]) -> tuple[int, bytes, bytes]:
    return result.returncode, result.stdout, result.stderr


def show(result: subprocess.CompletedProcess[bytes]) -> str:
    return f"status={result.returncode} stdout={result.stdout!r} stderr={result.stderr!r}"


def compare_one(source: Path) -> bool:
    stem = source.stem
    obj = WORK / f"{stem}.o"
    llvm_exe = WORK / f"{stem}-llvm"
    c_exe = WORK / f"{stem}-c"
    emitted = run([str(PILOT), str(source), str(obj)])
    if emitted.returncode != 0:
        print(f"{source.name}: BUILD-FAIL llvm {show(emitted)}")
        return False
    linked = run(["cc", str(obj), "-o", str(llvm_exe)])
    if linked.returncode != 0:
        print(f"{source.name}: BUILD-FAIL link {show(linked)}")
        return False
    built = run([str(ANDC), "build", str(source), "-o", str(c_exe)])
    if built.returncode != 0:
        print(f"{source.name}: BUILD-FAIL c {show(built)}")
        return False
    llvm = run([str(llvm_exe)])
    c = run([str(c_exe)])
    interp = run([str(ANDC), "interp", "--error-format=short", str(source)])
    same = outcome(llvm) == outcome(c) == outcome(interp)
    print(f"{source.name}: {'MATCH' if same else 'MISMATCH'} llvm[{show(llvm)}] c[{show(c)}] interp[{show(interp)}]")
    return same


def damage_control(source: Path) -> bool:
    stem = source.stem + "-damaged"
    obj = WORK / f"{stem}.o"
    executable = WORK / stem
    emitted = run([str(PILOT), str(source), str(obj), "--omit-add-check"])
    if emitted.returncode != 0:
        print(f"{source.name}: DAMAGE-FAIL emit {show(emitted)}")
        return False
    linked = run(["cc", str(obj), "-o", str(executable)])
    if linked.returncode != 0:
        print(f"{source.name}: DAMAGE-FAIL link {show(linked)}")
        return False
    damaged = run([str(executable)])
    reference = run([str(ANDC), "interp", "--error-format=short", str(source)])
    mismatch = outcome(damaged) != outcome(reference)
    print(f"{source.name}: {'DAMAGE-MISMATCH-FOUND' if mismatch else 'DAMAGE-MISMATCH-MISSING'} damaged[{show(damaged)}] interp[{show(reference)}]")
    return mismatch


def main() -> int:
    WORK.mkdir(parents=True, exist_ok=True)
    env = os.environ.copy()
    env.update({"TMPDIR": str(ROOT / ".andlang-tmp"), "TMP": str(ROOT / ".andlang-tmp"), "TEMP": str(ROOT / ".andlang-tmp"), "ANDLANG_CACHE_DIR": str(ROOT / ".andlang-tmp/cache"), "LIBRARY_PATH": "/opt/homebrew/opt/llvm@21/lib"})
    os.environ.update(env)
    built = run([str(ANDC), "build", "tools/llvm_pilot", "-o", str(PILOT)])
    if built.returncode != 0:
        print(f"pilot: BUILD-FAIL {show(built)}")
        return 1
    sources = sorted(TESTS.glob("*.and"))
    if not sources:
        print("compare: no test programs found")
        return 1
    passed = True
    for source in sources:
        passed = compare_one(source) and passed
    overflow = next((p for p in sources if p.stem == "overflow-add"), None)
    if overflow is None:
        print("damage control: required overflow-add.and is missing")
        passed = False
    else:
        passed = damage_control(overflow) and passed
    return 0 if passed else 1


if __name__ == "__main__":
    sys.exit(main())
