"""Search the D028 money model. Recheck every counterexample with Lean."""
from pathlib import Path
import os
import subprocess
import tempfile

from z3 import And, Bool, If, Ints, Not, Or, Solver, sat, unsat

LEAN = Path(__file__).resolve().parents[1] / "lean"


def query(label, constraints, expected):
    solver = Solver()
    solver.set(timeout=10000)
    solver.add(*constraints)
    status = solver.check()
    if status != expected:
        raise ValueError(f"{label}: expected {expected}, got {status} ({solver.reason_unknown()})")
    print(f"{label}: {status}", flush=True)
    if status == sat:
        return solver.model()


def check():
    b, w, f, x, y = Ints("balance amount fee first second")
    p, q = Bool("paid"), Bool("otherPaid")
    domain = [v >= 0 for v in (b, w, f, x, y)]

    def money(tag, n):
        return Or(And(tag, w + f <= b, n == b - (w + f)),
                  And(Not(tag), b < w + f, n == b))

    def weak(tag, n):
        return If(tag, n < b, n == b)

    def contract(tag, n):
        # Nat.sub truncates. Preserve it even in the branch for insufficient funds.
        rest = If(w <= b, b - w, 0)
        return If(tag, And(w <= b, f <= rest, n == rest - f),
                  And(Or(b < w, rest < f), n == b))

    query("contract vs independent law", domain + [contract(p, x) != money(p, x)], unsat)
    query("two distinct exact results", domain + [
        contract(p, x), contract(q, y), Or(p != q, x != y)], unsat)
    # The strictly positive withdrawal premise matters for the weaker property.
    query("exact implies weak for positive withdrawals", domain + [
        w > 0, contract(p, x), Not(weak(p, x))], unsat)

    cases = [
        ("waived fee", [p, q, w > 0, f > 0, contract(p, x), weak(q, y), y == b - w, y != x]),
        ("fee only", [p, q, w > 0, f > 0, contract(p, x), weak(q, y), y == b - f, y != x]),
        ("lost NSF balance", [Not(p), Not(q), contract(p, x), y == 0, y != x]),
        ("exact funds refused", [p, Not(q), w > 0, b == w + f, contract(p, x), y == b]),
        ("zero withdrawal", [p, q, contract(p, x), x == y, Not(weak(p, x))]),
    ]
    text = ["import Pilot.Adequacy", "open D028.Debit D028.Debit.Outcome"]
    for i, (label, conditions) in enumerate(cases):
        model = query(label, domain + conditions, sat)
        bal, amt, fee, a, other = (model[v].as_long() for v in (b, w, f, x, y))
        actual = "paid" if bool(model[p]) else "nsf"
        alternate = "paid" if bool(model[q]) else "nsf"
        args = f"{bal} {amt} {fee}"
        checks = [f"body {args} = {actual} {a}", f"requirement {args} ({actual} {a})"]
        if i == 4:
            checks.extend([f"{amt} = 0", f"{fee} = 0", f"¬weak {bal} ({actual} {a})"])
        else:
            checks.append(f"¬requirement {args} ({alternate} {other})")
            if i < 2:
                ignored = amt if i == 0 else fee
                checks.extend([f"{amt} > 0", f"{fee} > 0", f"{other} = {bal} - {ignored}",
                               f"weak {bal} ({alternate} {other})",
                               f"tag ({actual} {a}) = tag ({alternate} {other})"])
            if i == 2:
                checks.extend([f"{other} = 0", f"{bal} ≠ {other}"])
            if i == 3:
                checks.append(f"{bal} = {amt} + {fee}")
        text.append(f"theorem witness{i} : " + " ∧ ".join(checks) +
                    " := by\n  simp only [requirement, weak, tag, body]; decide")
    return "\n".join(text) + "\n"


def replay(text):
    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        (root / "Pilot").mkdir()
        source = root / "Witnesses.lean"
        source.write_text(text)
        env = dict(os.environ, LEAN_PATH=tmp)
        for args in (["-o", root / "Pilot/Adequacy.olean", "Pilot/Adequacy.lean"], [source]):
            subprocess.run(["lean", "-DwarningAsError=true", *args], cwd=LEAN, env=env, check=True)


if __name__ == "__main__":
    replay(check())
    print("Lean rechecked all five Z3 witnesses in the D028 definitions")
