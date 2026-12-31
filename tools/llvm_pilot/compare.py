#!/usr/bin/env python3
"""Compare the LLVM pilot, generated C executable, and Core interpreter."""

from __future__ import annotations

import os
from pathlib import Path
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[2]
OUT = Path(os.environ["OUT"]).resolve()
PILOT = OUT / "llvm-pilot"
ANDC = OUT / "bootstrap/andlang2"
WORK = OUT / "compare"
TESTS = Path(__file__).resolve().parent / "tests"
EXPECTED = {
    "safe-add": (42, b"", b""),
    "safe-mul": (214, b"", b""),
    "overflow-mul": (101, b"", b"panic: attempt to multiply with overflow\n  at overflow-mul.and:3:23\n"),
    "call-overflow-mul": (101, b"", b"panic: attempt to multiply with overflow\n  at call-overflow-mul.and:2:5\n"),
    "overflow-sub": (101, b"", b"panic: attempt to subtract with overflow\n  at overflow-sub.and:3:23\n"),
    "call-sub": (2, b"", b""),
    "call-bit-xor": (255, b"", b""),
    "call-bit-or": (249, b"", b""),
    "call-bit-and": (248, b"", b""),
    "call-bit-not": (255, b"", b""),
    "call-sub-overflow-positive": (101, b"", b"panic: attempt to subtract with overflow\n  at call-sub-overflow-positive.and:2:5\n"),
    "call-sub-overflow-negative": (101, b"", b"panic: attempt to subtract with overflow\n  at call-sub-overflow-negative.and:2:5\n"),
    "call-shl": (248, b"", b""),
    "call-shr": (255, b"", b""),
    "call-shl-negative-count": (101, b"", b"panic: attempt to shift left with overflow\n  at call-shl-negative-count.and:2:5\n"),
    "call-shl-oversized": (101, b"", b"panic: attempt to shift left with overflow\n  at call-shl-oversized.and:2:5\n"),
    "call-shr-negative-count": (101, b"", b"panic: attempt to shift right with overflow\n  at call-shr-negative-count.and:2:5\n"),
    "call-shr-oversized": (101, b"", b"panic: attempt to shift right with overflow\n  at call-shr-oversized.and:2:5\n"),
    "overflow-shl": (101, b"", b"panic: attempt to shift left with overflow\n  at overflow-shl.and:3:23\n"),
    "call-order": (23, b"", b""),
    "call-return": (12, b"", b""),
    "call-unit": (0, b"", b""),
    "call-overflow": (101, b"", b"panic: attempt to add with overflow\n  at call-overflow.and:2:5\n"),
    "call-div-negative": (254, b"", b""),
    "call-div-zero": (101, b"", b"panic: attempt to divide by zero\n  at call-div-zero.and:2:5\n"),
    "call-div-overflow": (101, b"", b"panic: attempt to divide with overflow\n  at call-div-overflow.and:2:5\n"),
    "call-rem-negative-left": (255, b"", b""),
    "call-rem-negative-right": (1, b"", b""),
    "call-rem-zero": (101, b"", b"panic: attempt to calculate the remainder with a divisor of zero\n  at call-rem-zero.and:2:5\n"),
    "call-rem-overflow": (101, b"", b"panic: attempt to calculate the remainder with overflow\n  at call-rem-overflow.and:2:5\n"),
    "overflow-add": (101, b"", b"panic: attempt to add with overflow\n  at overflow-add.and:3:23\n"),
}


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
    if stem in EXPECTED:
        same = same and outcome(llvm) == EXPECTED[stem]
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


def refused_callee() -> bool:
    passed = True
    for source in sorted((TESTS / "refuse").glob("*.and")):
        with tempfile.TemporaryDirectory(dir=WORK) as directory:
            obj = Path(directory) / "callee.o"
            result = run([str(PILOT), str(source), str(obj)])
            expected = (4, b"", b"llvm-pilot: unsupported Core operation Compute\n")
            refused = outcome(result) == expected and not obj.exists()
            print(f"{source.name}: {'REFUSED' if refused else 'REFUSAL-FAIL'} {show(result)}")
            passed = refused and passed
    return passed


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
    missing = EXPECTED.keys() - {source.stem for source in sources}
    if missing:
        print(f"compare: missing required fixtures: {sorted(missing)}")
        return 1
    passed = True
    for source in sources:
        passed = compare_one(source) and passed
    passed = damage_control(TESTS / "overflow-add.and") and passed
    passed = refused_callee() and passed
    return 0 if passed else 1


if __name__ == "__main__":
    sys.exit(main())
