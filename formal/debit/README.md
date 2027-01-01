# Debit proof and replay pilot

For `(100, 30, 2)`, [debit](../cases/adequacy/application_debit.and) returns
68 and rejects 70. [The weak version](../cases/adequacy/application_debit_weak.and)
returns 70. Its postcondition permits both 68 and 70. The second result
violates the independent law `r = b - w - f`.

This pilot starts at [#324, e4f328f8](https://github.com/acoliver/andlang/pull/324).
It checks a subset of [the obligations](../../docs/verification-application-debit.md)
for [#273](https://github.com/acoliver/andlang/issues/273) and
[#274](https://github.com/acoliver/andlang/issues/274). It runs outside the
compiler. It does not activate app1, define a bundle format for other programs,
or implement the batch, baseline or strict policy checks.

## What the proofs cover

[The compiler](../../compiler/src/interp_main.and#L72-L97) validates the lowered
program before dumping Core. [The decoder](decode.py) consumes the fixed
listings, including the literal pool, main's call, owners, predicate links,
load and store slots, SSA operands, branches, failure edges and return. It
checks both arms of each short-circuit join. For example, the second helper
receives `fee, balance, withdrawal`, in that order. The decoder substitutes
the caller's slots before comparing the recovered expressions with the source.
It checks the listing's clause labels but never uses the labels as predicates.

Both listings contain two `requires` helpers and **one** `ensures.0` helper.
The latter joins nonnegativity and the result test with `&&`. The example
document splits them into two rows. The pilot follows the emitted clauses.

[Goal reconstruction](goals.py) interprets values as mathematical integers
and generates a signed 64-bit range check for every evaluated subtraction,
including intermediate results. Only a true left operand requires a defined
right operand of `&&`. Comparisons and typed reads are total. A clause with
no partial operation has a trivial definedness goal.

| Replayed roots | Scope |
| --- | --- |
| `requires0Defined`, `requires1Defined` | All i64 entries for the first check. The second assumes the first passed. |
| `bodyDefined`, `ensures0Defined`, `ensures0Holds` | All admitted entries. The postcondition must be defined for every i64 candidate and hold on the decoded return. |
| `feeLaw` (strong only) | Every admitted entry and every i64 candidate satisfying the strong clause, without assuming the body produced it. |
| `callAllowed`, `returns`, `candidate68`, `candidate70` | The actual call arguments from `main`, the checked return, both clause evaluations and both comparisons with the independent law. |

The [producer](submit.py) sends goal text and a restricted proof script per
root. [Preparation](prepare.py) reads the trusted source and Core again. It
derives the selection and targets without importing the producer, verifies
identities and open premises, compares each proposition and accepts only
three fixed proof instructions. It generates the Lean types from its own
reconstruction. Preparation alone gives no verdict.

Only use fresh local objects built from those generated files. Never import
an object supplied by the producer. [Replay](Replay.lean) runs in a separate
process. It replays the new declarations over `Std`, checks every required
theorem against its named goal and inspects reachable axioms. Lean 4.10.0
checked all 19 roots with `propext`, `Classical.choice` and `Quot.sound`.
The zero exit code means the evidence checked, including the counterexample.
It does not mean the weak provider satisfies the law.

**`front` stays open** for both providers: no theorem proves that the resolved
source elaborates to the checked Core. The source comparison and byte pins
bind this experiment to specific inputs. The compiler's validation, listing
decoder, goal generator, chosen fee law and correspondence between the model
and runtime remain trusted. Checks use contracts on, no cleanup and a straight
line of arithmetic between checks. The pilot proves no general frontend,
backend, printing, frame or termination theorem. It does not use the
handwritten Rocq arithmetic proof as evidence.

## Reproduction

Use a fresh external directory `$out` and absolute paths `$root` for the
checkout and `$andc` for the self-hosted compiler. The tested binary had
SHA-256 `d988c0ea5a281a586bdeb034cdb5a8d2fb47c218d7cae28a10da4777cf8d0704`.
The three input pairs are pinned in `goals.py`. A different listing requires
review. Python 3.11 and Lean 4.10.0 need no project packages.

Here `guard` stands for the operator's external supervisor. Run a small proof
first. Serialize compiler jobs with one shared lock, stop on memory pressure
or 2 GiB across the process group, and do not retry. Keep output and logs on
the external volume. The supervisor must preserve stdout for Core capture.

```sh
set -eu
p="$root/formal/debit"
c="$root/formal/cases/adequacy"
mkdir -p "$out/tmp" "$out/cache" "$out/core" "$out/stale" "$out/strong" "$out/weak"
export TMPDIR="$out/tmp" TMP="$out/tmp" TEMP="$out/tmp" XDG_CACHE_HOME="$out/cache"
export ANDLANG_CACHE_DIR="$out/cache" ANDLANG_STD_DIR="$root/std" ANDLANG_RUNTIME_DIR="$root/runtime"
export LEAN_NUM_THREADS=1 ELAN_TOOLCHAIN=leanprover/lean4:v4.10.0
cp "$c/application_debit.and" "$out/strong/"
cp "$c/application_debit_weak.and" "$out/weak/"
sed '/^    ensures /s/ - fee$//' "$c/application_debit.and" > "$out/stale/application_debit.and"
for k in strong weak stale; do
  (cd "$out/$k" && guard "$andc" core --error-format=short application_debit*.and) > "$out/core/$k.core"
done
python3 -B "$p/submit.py" "$out/core" "$out/evidence.json"
python3 -B "$p/prepare.py" "$out/core" "$out/evidence.json" "$out/replay"
cp "$p/Replay.lean" "$out/replay/"
cd "$out/replay"
export LEAN_PATH="$PWD"
guard lean -j1 -M1536 -DwarningAsError=true -o Goals.olean Goals.lean
guard lean -j1 -M1536 -DwarningAsError=true -o Proofs.olean Proofs.lean
guard lean -j1 -M1536 -DwarningAsError=true --run Replay.lean
python3 -B "$p/controls.py" "$out/core" "$out/evidence.json"
```

The reference bundle SHA-256 was `4e53ac8ce58b8f8131336a02834ec378ebaaf057a355d5cbf0927d53bafddbe6`.
The fee edit removes only `- fee` from the strong postcondition. The body
still subtracts it. This command must exit 1 before creating `$out/rejected`:

```sh
python3 -B "$p/prepare.py" --fee-edit "$out/core" "$out/evidence.json" "$out/rejected"
```

The edit changes six goals. Even after replacing the old identity with the
new one, [the controls](controls.py) reject stale definedness and clause-holds
statements. They also reject a provider swap, a missing law, a hidden `front`,
an arbitrary Lean instruction and six listing mutations below the pin check.
