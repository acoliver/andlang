"""Check the same header the self-hosted compiler emits, with UBSan enabled."""
import pathlib
import subprocess
import tempfile

cases = []
for width, name in [(8, "8"), (16, "16"), (32, "32"), (64, "64"), (16, "size")]:
    for signed in (False, True):
        kind = ("i" if signed else "u") + name
        hi = (1 << (width - int(signed))) - 1
        lo = -hi - 1 if signed else 0
        mask = (1 << width) - 1
        values = sorted({lo, lo + 1, hi, hi - 1, 0, 1, 2, *([-1, -2] if signed else [])})
        def case(op, args, result, wrap=False):
            # Pass two's-complement bit patterns, including INT64_MIN.
            call = "and_" + ("wrapping_" if wrap else "") + op + "_" + kind
            inputs = [str(v & mask) + "ULL" for v in args]
            if not wrap:
                inputs.append("0")
            expr = call + "(" + ",".join(inputs) + ")"
            ok = wrap or result is not None and lo <= result <= hi
            expected = str(result & mask) + "ULL" if ok else "0"
            cases.append(f"CHECK({expr}, {int(not ok)}, {expected}, {mask}ULL);")
        for x in values:
            case("neg", [x], -x)
            case("neg", [x], -x, True)
            for y in values:
                for op, res in [("add", x+y), ("sub", x-y), ("mul", x*y)]:
                    case(op, [x,y], res)
                    case(op, [x,y], res, True)
                valid = y != 0 and not (signed and x == lo and y == -1)
                q = abs(x)//abs(y) * (-1 if (x<0) != (y<0) else 1) if valid else None
                case("div", [x,y], q)
                case("rem", [x,y], x-y*q if valid else None)
            for k in [0, width-1, width, width+1]:
                for op in ("shl", "shr"):
                    val = (x << (k%width)) if op == "shl" else (x >> (k%width))
                    bits = val & mask
                    val = bits - mask - 1 if signed and bits > hi else bits
                    case(op, [x,k], val if k < width else None)
                    case(op, [x,k], val, True)

# Substitute a test-only nonlocal exit for the host trap. A real trap is
# independently required in the compiled Andlang tests in check.sh.
with tempfile.TemporaryDirectory() as tmp:
    path = pathlib.Path(tmp)
    test = path / "ops.c"
    chunks = [cases[i:i+64] for i in range(0, len(cases), 64)]
    suite = []
    for i, chunk in enumerate(chunks):
        suite += [f"static int batch_{i}(void) {{", *chunk, "return 0; }"]
    suite.append("int main(void) {")
    for i in range(len(chunks)):
        suite.append(f"if (batch_{i}()) return {i+1};")
    test.write_text(r"""
static void *checkpoint[5];
#define __builtin_trap() __builtin_longjmp(checkpoint, 1)
#include "andlang_kernel.h"
#define CHECK(expr, fail, value, mask) do { \
    if (__builtin_setjmp(checkpoint)) { if (!(fail)) return 1; } \
    else { uint64_t got = (uint64_t)(expr) & (mask); if ((fail) || got != (value)) return 2; } \
} while (0)
""" + "\n".join(suite) + "\nreturn 0;\n}\n")
    subprocess.run(["cc", "-std=c11", "-O0", "-w", "-fsanitize=undefined",
                    "-fno-sanitize-recover=all", "-Iruntime", str(test),
                    "-o", str(path / "ops")], check=True)
    subprocess.run([str(path / "ops")], check=True, timeout=15)
print(f"PASS: {len(cases)} checked and wrapping cases across 10 integer types")
