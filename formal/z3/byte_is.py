"""Symbolically execute the checked byte_is Core fragment. Search only."""
from pathlib import Path
import argparse
import shutil
import subprocess
import sys
import tempfile

import z3 as z

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "formal/pilot"))
import export_byte_is as core
import observed_calls as obs


def require(condition, message):
    if not condition:
        raise ValueError(message)


def execute(fn, inputs, checks, helper=None):
    """Return disjoint conditions for false, true, bounds and contract failure.

    extract() has already validated the acyclic graph, register types, arity,
    predicates and link. There is one text value, represented by (length, bytes).
    """
    outcomes = {tag: [] for tag in ("false", "true", "bounds", "fail")}
    work = [(fn.entry, dict(enumerate(inputs)), {}, z.BoolVal(True))]
    visits = 0
    while work:
        pc, slots, regs, path = work.pop()
        visits += 1
        require(visits <= 128, "path budget exceeded")
        ops, (term, args) = fn.blocks[pc]
        for op, (dst, *src), _ in ops:
            if op in ("Load", "GetSrc"):
                regs[dst] = slots[src[0]]
                continue
            r = [regs[x] for x in src]
            if op == "Store":
                slots[dst] = r[0]
            elif op == "Len":
                regs[dst] = r[0][0]
            elif op == "ByteAt":
                length, data = r[0]
                valid = z.ULT(r[1], length)
                outcomes["bounds"].append(z.And(path, z.Not(valid)))
                path = z.And(path, valid)
                regs[dst] = z.Select(data, r[1])
            elif op == "Lt":
                regs[dst] = z.ULT(*r)
            elif op == "Eq":
                regs[dst] = r[0] == r[1]
            elif op == "Ne":
                regs[dst] = r[0] != r[1]
            elif op == "Not":
                regs[dst] = z.Not(r[0])
            elif op == "ContractsOn":
                regs[dst] = checks
            elif op == "CallEnsures" and helper is not None:
                pred = execute(helper, r, checks)
                for tag in ("bounds", "fail"):
                    outcomes[tag].append(z.And(path, pred[tag]))
                path = z.And(path, z.Or(pred["true"], pred["false"]))
                regs[dst] = pred["true"]
            else:
                raise ValueError(f"unsupported instruction {op}")
        if term == "Ret":
            bit = regs[args[0]]
            outcomes["true"].append(z.And(path, bit))
            outcomes["false"].append(z.And(path, z.Not(bit)))
        elif term == "ContractFail":
            outcomes["fail"].append(path)
        elif term == "Goto":
            work.append((args[0], slots, regs, path))
        elif term == "Branch":
            test, yes, no = args
            work.append((yes, slots.copy(), regs.copy(), z.And(path, regs[test])))
            work.append((no, slots, regs, z.And(path, z.Not(regs[test]))))
        else:
            raise ValueError(f"unsupported exit {term}")
    return {key: z.Or(*paths) for key, paths in outcomes.items()}


def query(label, formula, expected):
    solver = z.Solver()
    solver.set(timeout=10000)
    solver.add(formula)
    result = solver.check()
    require(result == expected, f"{label}: {result}, expected {expected}")
    print(f"{label}: {result}")
    return solver.model() if result == z.sat else None


def analyze(body, pred, weak=False):
    n, i = z.BitVecs("length index", 64)
    b = z.BitVec("needle", 8)
    data = z.Array("text", z.BitVecSort(64), z.BitVecSort(8))
    checks, result = z.Bools("checks result")
    text = (n, data)
    run = execute(body, [text, i, b], checks, pred)
    clause = execute(pred, [result, i, text, b], checks)
    expected = z.And(z.ULT(i, n), z.Select(data, i) == b)
    for name, out in (("body", run), ("predicate", clause)):
        query(name + " trap or missing return", z.Or(out["bounds"], out["fail"],
              z.Not(z.Xor(out["true"], out["false"]))), z.unsat)
    query("wrong body", run["true"] != expected, z.unsat)
    query("rejects correct result", z.And(result == expected, clause["false"]), z.unsat)
    for bit in ("false", "true"):
        query("reachable body " + bit, run[bit], z.sat)
    both = z.And(*(z.substitute(clause["true"], (result, z.BoolVal(v))) for v in (False, True)))
    query("two acceptable results", both, z.sat if weak else z.unsat)
    if weak:
        query("weakness outside end position", z.And(both, i != n), z.unsat)
        # A small, ASCII-realizable input for the real lexer. The source is
        # fixed. Let the solver pick the index and sought delimiter.
        probe = obs.OBSERVED / "byte_is.and"
        model = query("concrete witness", z.And(both, n == len(probe.read_bytes()),
                      z.Or(b == ord("/"), b == ord("*"))), z.sat)
        return probe.read_bytes(), model[i].as_long(), model[b].as_long()


def load(andc, package):
    dump = subprocess.check_output([andc, "core", "--error-format=short", package],
                                   cwd=ROOT, timeout=180).decode("utf-8")
    return core.extract(dump)[:2]


def replay(andc, package, dest, witness, weak):
    probe = obs.PROBES[0]
    require(probe.function == "byte_is", "probe changed")
    subprocess.run([andc, "interp", "--error-format=short", "--contracts=all",
                    "--observe", "Lexer.byte_is", "--alternative", "true", "-o", dest,
                    package, "--", "lex", obs.OBSERVED / "byte_is.and"],
                   cwd=ROOT, check=True, timeout=180, stdout=subprocess.DEVNULL)
    _, calls = obs.load_record(dest, probe, "true")
    matches = [row for args, row in calls if args == witness]
    require(bool(matches), "solver witness never executed")
    for row in matches:
        require(row["result"] is False and row["weak"] is weak and
                row["ensures"][0]["alternative"] is weak, "interpreter disagrees")


def main(andc):
    package = ROOT / "compiler"
    body, pred = load(andc, package)
    analyze(body, pred)
    with tempfile.TemporaryDirectory() as tmp:
        scratch = Path(tmp) / "compiler"
        shutil.copytree(package / "src", scratch / "src")
        shutil.copyfile(package / "andlang.toml", scratch / "andlang.toml")
        lexer = scratch / "src/lexer.and"
        original = lexer.read_text(encoding="utf8")
        expr = "result == (i < self.src.len() && self.src.byte_at(i) == b)"
        require(original.count("ensures " + expr) == 1, "expected one byte_is clause")
        lexer.write_text(original.replace("ensures " + expr,
                         f"ensures ({expr}) || i == self.src.len()"), encoding="utf8")
        changed, weak = load(andc, scratch)
        require(changed == body, "mutation changed body Core")
        witness = analyze(changed, weak, True)
        replay(andc, package, Path(tmp) / "exact.json", witness, False)
        replay(andc, scratch, Path(tmp) / "weak.json", witness, True)
        print(f"Replayed {witness!r}. Only the changed contract admitted true.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("compiler", type=Path)
    main(parser.parse_args().compiler.resolve())
