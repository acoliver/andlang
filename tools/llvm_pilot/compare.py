#!/usr/bin/env python3
"""Compare the LLVM pilot, generated C executable, and Core interpreter."""

from __future__ import annotations

import os
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[2]
OUT = Path(os.environ["OUT"]).resolve()
PILOT = OUT / "llvm-pilot"
ANDC = OUT / "bootstrap/andlang2"
WORK = OUT / "compare"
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
    if stem == "overflow-add":
        expected = b"panic: attempt to add with overflow\n  at overflow-add.and:3:23\n"
        same = same and outcome(llvm) == (101, b"", expected)
    elif stem == "safe-add":
        same = same and outcome(llvm) == (42, b"", b"")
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
    mismatch = outcome(damaged) == (0, b"", b"") and reference.returncode == 101
    print(f"{source.name}: {'DAMAGE-MISMATCH-FOUND' if mismatch else 'DAMAGE-MISMATCH-MISSING'} damaged[{show(damaged)}] interp[{show(reference)}]")
    return mismatch


def main() -> int:
    WORK.mkdir(parents=True, exist_ok=True)
    tmp = OUT / "tmp"
    tmp.mkdir(exist_ok=True)
    for key in ("TMPDIR", "TMP", "TEMP"):
        os.environ[key] = str(tmp)
    os.environ["ANDLANG_CACHE_DIR"] = str(OUT / "cache/andlang")
    built = run([str(ANDC), "build", "tools/llvm_pilot", "-o", str(PILOT)])
    if built.returncode != 0:
        print(f"pilot: BUILD-FAIL {show(built)}")
        return 1
    sources = sorted(TESTS.glob("*.and"))
    if TESTS / "safe-add.and" not in sources:
        print("compare: required safe-add.and is missing")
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
