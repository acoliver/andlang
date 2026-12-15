"""Search bounded pattern lengths in the exported loop and recursive call."""
import argparse
import copy
from pathlib import Path
import subprocess
import z3 as z

from byte_is import ROOT, query
from symbolic import execute, require
import export_bytes_at as core
import export_same_bytes as recursive


def load(andc):
    dump = subprocess.check_output([andc, "core", "--error-format=short", "compiler"],
                                   cwd=ROOT, timeout=180).decode("utf8")
    body, pred = core.extract(dump)[:2]
    same = recursive.extract(dump)[0]
    return body, pred, same


def bad(out, expected):
    return z.Or(out["bounds"], out["overflow"], out["fail"], out["requires"],
                out["true"] != expected, out["false"] != z.Not(expected))


def check(program, length):
    body, pred, same = program
    u64, u8 = z.BitVecSort(64), z.BitVecSort(8)
    n, i = z.BitVecs("source_size start", 64)
    result = z.Bool("result")
    a = z.Array("source", u64, u8)
    b = z.Array("pattern", u64, u8)
    text = (n, a)
    pattern = (z.BitVecVal(length, 64), b)
    valid = z.ULE(i, 2**64 - 1 - length)
    fits = z.ULE(i + length, n)
    equal = [a[i+j] == b[j] for j in range(length)]
    expected = z.And(fits, *equal)
    query(f"length {length}, legal match", z.And(valid, expected), z.sat)
    query(f"length {length}, legal miss", z.And(valid, z.Not(expected)), z.sat)
    for mode in (True, False):
        checks = z.BoolVal(mode)
        run = execute(body, [text, i, pattern], checks, pred, links=(same,))
        clause = execute(pred, [result, i, pattern, text], checks, same)
        errors = [bad(run, expected), bad(clause, result == expected)]
        for k in range(length + 1):
            helper = execute(same, [text, i, pattern, z.BitVecVal(k, 64)], checks)
            errors.append(z.And(fits, bad(helper, z.And(*equal[k:]))))
        query(f"length {length}, checks {mode}, disagreement", z.And(valid, z.Or(*errors)), z.unsat)
        if length:
            trap = "requires" if mode else "overflow"
            query(f"length {length}, wrong {trap} exit",
                  z.And(z.Not(valid), z.Or(z.Not(run[trap]),
                        *(cond for name, cond in run.items() if name != trap))), z.unsat)


def mutation(program):
    # Change the exported loop's Ne comparison to Eq. A one-byte match
    # should now reach the actual postcondition's failure path.
    body, pred, same = copy.deepcopy(program)
    found = 0
    for ops, _ in body.blocks:
        for j, (op, args, rule) in enumerate(ops):
            if op == "Ne":
                ops[j] = ("Eq", args, rule)
                found += 1
    require(found == 1, "unexpected comparison sites")
    one = z.BitVecVal(1, 64)
    zero = z.BitVecVal(0, 64)
    text = (one, z.K(z.BitVecSort(64), z.BitVecVal(65, 8)))
    out = execute(body, [text, zero, text], z.BoolVal(True), pred, links=(same,))
    query("inverted loop comparison triggers contract on A/A", out["fail"], z.sat)
    try:
        execute(body, [text, zero, text], z.BoolVal(True))
    except ValueError as exc:
        require(str(exc) == "missing callee", str(exc))
    else:
        raise ValueError("missing call target was ignored")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("compiler", type=Path)
    args = parser.parse_args()
    program = load(args.compiler.resolve())
    for size in range(5):
        check(program, size)
    mutation(program)
