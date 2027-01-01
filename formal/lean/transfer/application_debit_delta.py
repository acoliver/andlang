"""Focused upstream #324 transfer. No compiler-to-model correspondence claimed.

The independent kernel replay is separate from real interpreter/native runs.
No solver invocation or solver proof credit. Run the modes separately when
the compiler or a prover is unavailable; each requested mode must pass.
"""
import argparse
import hashlib
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[3]
HERE = Path(__file__).resolve().parent
PINS = {
    "formal/cases/adequacy/ApplicationDebit.v": "d2cedc8985c3730aeb3a1b08f87a1470a2c4686ba4f25daebaa57f425f0aeee0",
    "formal/cases/adequacy/ApplicationDebitAssumptions.v": "26b4dd69367c085b743339f32cf0ef4550f207597b6a844446ef0197d530ab73",
    "formal/cases/adequacy/application_debit.and": "a4054adb449057d99f88c1b1a7deaeb8167e0fc9325d8e5e66da0963f38a06ea",
    "formal/cases/adequacy/application_debit_weak.and": "bf5750b86ae1573309f9a4fce8e5b1320dfdbc78b3e1a42572771b0d85d416dc"
}
AUDIT = (
    "correct_meets_strong", "wrong_meets_weak",
    "wrong_counterexample_not_strong", "correct_example",
)

# Freeze definitions and the precise four Rocq propositions independently
# from the candidate theorem bodies. These are model statements only.
STATEMENTS = """import ApplicationDebit
open ApplicationDebit
example : max_i64 = 9223372036854775807 := rfl
example (b w f : Nat) : admitted b w f =
  (b ≤ 9223372036854775807 ∧ w ≤ 9223372036854775807 ∧
   f ≤ 9223372036854775807 ∧ 0 < w ∧ w ≤ b ∧ f ≤ b - w) := rfl
example (b w f r : Nat) : strong_contract b w f r = (0 ≤ r ∧ r = b - w - f) := rfl
example (b r : Nat) : weak_contract b r = (0 ≤ r ∧ r < b) := rfl
example (b w f : Nat) : correct b w f = b - w - f := rfl
example (b w f : Nat) : waived_fee b w f = b - w := rfl
example : ∀ b w f, admitted b w f → strong_contract b w f (correct b w f) :=
  correct_meets_strong
example : ∀ b w f, admitted b w f → weak_contract b (waived_fee b w f) :=
  wrong_meets_weak
example : admitted 100 30 2 ∧ weak_contract 100 (waived_fee 100 30 2) ∧
    ¬ strong_contract 100 30 2 (waived_fee 100 30 2) :=
  wrong_counterexample_not_strong
example : correct 100 30 2 = 68 ∧ strong_contract 100 30 2 68 := correct_example
"""
WRONG = """import ApplicationDebit
open ApplicationDebit
example : ∀ b w f, admitted b w f → strong_contract b w f (waived_fee b w f) :=
  wrong_meets_weak
"""


def verify_pins():
    for p, checksum in PINS.items():
        actual = hashlib.sha256((ROOT / p).read_bytes()).hexdigest()
        if actual != checksum:
            raise ValueError(f"upstream source changed: {p}: {actual}")
    text = (ROOT / "formal/cases/adequacy/ApplicationDebitAssumptions.v").read_text()
    if tuple(re.findall(r"^Print Assumptions ApplicationDebit\.(\w+)\.$", text, re.M)) != AUDIT:
        raise ValueError("reference audit roots changed")


def run(argv, cwd, env=None, timeout=300):
    argv = [str(x) for x in argv]
    return subprocess.run(argv, cwd=cwd, env=env, capture_output=True,
                          timeout=timeout)


def require(r, expected=None):
    if r.returncode != 0 or (expected is not None and (r.stdout != expected or r.stderr)):
        raise RuntimeError(f"{r.args}: status {r.returncode}\n{r.stdout!r}\n{r.stderr!r}")
    return r.stdout


def lean_check(tmp):
    version = require(run(["lean", "--version"], tmp)).decode()
    if not version.startswith("Lean (version 4.10.0,"):
        raise ValueError(f"pinned Lean 4.10.0 required, actual: {version}")
    model = (HERE / "ApplicationDebit.lean").read_text()
    if re.search(r"\b(?:axiom|unsafe|partial|sorry|admit)\b", model):
        raise ValueError("unexpected source-level proof escape or unsafe/partial declaration")
    for name in ("ApplicationDebit.lean", "ApplicationDebitReplay.lean"):
        shutil.copyfile(HERE / name, tmp / name)
    (tmp / "Statements.lean").write_text(STATEMENTS)
    (tmp / "Wrong.lean").write_text(WRONG)
    env = dict(os.environ, LEAN_PATH=str(tmp))
    def lean(*args):
        return run(["lean", "-DwarningAsError=true", *args], tmp, env)
    require(lean("-o", "ApplicationDebit.olean", "ApplicationDebit.lean"))
    require(lean("Statements.lean"))
    print(require(lean("--run", "ApplicationDebitReplay.lean")).decode(), end="")
    wrong = lean("Wrong.lean")
    if wrong.returncode != 1 or b"type mismatch" not in wrong.stdout + wrong.stderr:
        raise RuntimeError(f"wrong-as-strong control did not fail by type mismatch: {wrong}")
    print("Exact statements and weak-as-strong negative control passed.")


def reference_check(tmp):
    for name in ("ApplicationDebit.v", "ApplicationDebitAssumptions.v"):
        shutil.copyfile(ROOT / "formal/cases/adequacy" / name, tmp / name)
    version = require(run(["rocq", "--version"], tmp)).decode()
    if "9.3" not in version:
        raise ValueError(f"Rocq 9.3 required, actual: {version}")
    require(run(["rocq", "compile", "ApplicationDebit.v"], tmp))
    audit = require(run(["rocq", "compile", "ApplicationDebitAssumptions.v"], tmp))
    if audit.decode().splitlines().count("Closed under the global context") != len(AUDIT):
        raise RuntimeError(f"unexpected Rocq assumption output: {audit!r}")
    require(run(["rocq", "check", "-silent", "ApplicationDebit"], tmp))
    print("Independent Rocq reference kernel and four assumption audits passed.")


def interpreter_check(tmp, compiler):
    env = dict(os.environ, ANDLANG_STD_DIR=str(ROOT / "std"),
               ANDLANG_RUNTIME_DIR=str(ROOT / "runtime"),
               ANDLANG_CACHE_DIR=str(tmp / "cache"))
    for stem, expected in (("application_debit", b"68\n"),
                           ("application_debit_weak", b"70\n")):
        source = ROOT / "formal/cases/adequacy" / (stem + ".and")
        require(run([compiler, "check", "--error-format=short", source], ROOT, env))
        require(run([compiler, "interp", "--error-format=short", "--contracts=all", source],
                    ROOT, env), expected)
        binary = tmp / stem
        require(run([compiler, "build", "--release", "--error-format=short", "--contracts=all",
                     source, "-o", binary], ROOT, env))
        require(run([binary], ROOT, env), expected)
        print(f"{stem}: checked interpreter and native result {expected.decode().strip()}")
    print("Concrete real-execution observations only; no source/Core proof.")


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--lean", action="store_true")
    ap.add_argument("--reference", action="store_true")
    ap.add_argument("--compiler", type=Path)
    args = ap.parse_args()
    if not (args.lean or args.reference or args.compiler):
        ap.error("select at least one requested replay mode")
    verify_pins()
    print("Exact upstream source hashes and audit names verified.")
    for mode in ("lean", "reference", "compiler"):
        selected = getattr(args, mode)
        if not selected:
            continue
        with tempfile.TemporaryDirectory(prefix="application-debit-") as work:
            tmp = Path(work)
            if mode == "lean":
                lean_check(tmp)
            elif mode == "reference":
                reference_check(tmp)
            else:
                interpreter_check(tmp, selected.resolve(strict=True))


if __name__ == "__main__":
    main()
