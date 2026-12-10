# Generated Core contract pilot: `Lexer.byte_is`

This is the `byte_is` slice of [decision 4](../../docs/design/contract-pilot.md#4-export-and-replay),
measured on `f394be48`. The [separate `same_bytes` slice](SameBytes.md)
proves both the first recursive edge and the result of full execution.
The [`bytes_at` slice](BytesAt.md) links its generated ensures helper to
`same_bytes` and proves both implementation (I) and clause-only determination
(A) on generated Core. Its weak-clause control is a Rocq refutation; the
interpreter-observed witness for the same weakening is separate evidence
([observed calls](../../docs/design/observed-calls.md)).

## Export and proof boundary

- `export_byte_is.py` invokes the **self-hosted** `andlang core` on the real
  `compiler/` package. It is a temporary dump translator, **not** a new
  `core --rocq` CLI or a source-language evaluator. It selects
  `u0:lexer:Lexer.byte_is`, validates its `ensures.0` declaration and
  `predicate` link, and exports the parent and linked helper as block terms.
  It validates all instructions and operands in both functions: exact arity
  and copy operand syntax, the sole projection `s0.0`, slot/value indices and
  definite initialization and types at block joins, entry/branch targets,
  terminators, and the helper and failure targets. It checks the marked
  `ByteAt`, call, and failure positions against the selected site rows. An
  unsupported instruction or operand fails with its function and block/offset;
  unsupported shapes (including cycles and disconnected blocks) and
  compiler errors also fail without emitting a replacement artifact.
- `ByteIsCore.v` is generated, not transcribed. The dump's program-local
  function/clause numbers are validated before normalizing them to the one
  linked call and one failure clause. Block/slot/value numbers, order,
  operands, declaration identity and check-site identities are preserved.
  The suite test rebuilds the self-hosted compiler with stage0, re-exports
  the compiler package, and compares **bytes**, not just an opcode count or
  hash. The translator recognizes only these two functions and does not
  validate unrelated rows of a Core dump.
- `Fragment.v` defines a deterministic interpreter of the exported block
  terms: separate frame slots and values, immutable byte text, a receiver
  exposing only `src`, scratch stores, scalar `lt`/`eq`/`ne`/`not`, length,
  checked byte reads, the `contracts_on.2` test, a fresh helper frame, and
  `goto`/branch/return/contract failure. A helper stop propagates. The model
  distinguishes out of bounds, invalid Core, failed ensures, and fuel
  exhaustion. Fuel bounds recursive block/call depth, **not** machine steps.
  `byte_match` specifies the expected bit by list lookup and byte equality;
  it does not evaluate the body or a second rendering of the source clause.
- `ByteIsProof.v` inhabits the generated `Prop` definitions. For every
  well-formed input, both contract settings, and **every** fuel, the parent
  can only return the specified bit or time out; with fuel at least 14
  (the sum of the two block counts) it returns that bit. Thus neither byte
  read, the helper call, nor the postcondition failure can stop the parent.
  The helper itself can only time out or return whether the proposed result
  equals that bit, and it returns at fuel 3. The determination theorem uses
  only the helper, for two independently proposed results and fuels. A
  separate theorem runs the helper on any result the body returns and proves
  it accepts, even when checks are disabled. `ByteIsAssumptions.v` audits the
  conjunction of all four theorems; `make check` rechecks them with the kernel.

**Premises and limits.** `str-length` and the entry ABI are explicit:
source length and index fit unsigned 64-bit `usize`, each byte and the
byte argument fit `u8`, the parent has a live shared receiver with immutable
`src` at field 0, and the helper ABI is `(result, index, src, byte)`.
The receiver premise is the abstraction used to construct the Rocq entry,
not a proof about a `Lexer` heap object. This fragment has no arithmetic
instruction; `nat` represents unsigned magnitudes, and the length premise
makes `Len` representable. Proofs are in fact insensitive to the upper bounds;
no character decoding/alignment is required for a byte read.
`core-export` still trusts the compiler dump, its textual encoding (which
omits ABI types, receiver layout, and contract failure side), and the
translator; `core-fragment` trusts correspondence of these Rocq transitions
to the interpreter on such entries. The printed contract text is provenance,
not executed. Neither correspondence, ownership/liveness, the C backend,
nor the full language is proved. [ObservedCalls.v](ObservedCalls.v) is a
finite differential check of interpreter results and actual and alternative
clause outcomes on the exported Core for 20 recorded `Lexer.byte_is` and
`Lexer.bytes_at` calls, not a proof of either premise. There is no solver,
generalized CLI, or per-site report generator in this slice; the universal
no-fault goal covers all selected sites together.

## Reproduce from the repository root

Requires Python 3, the usual Cargo/C toolchain, and Rocq 9.3. First run the
positive freshness and replay checks:

```sh
cargo test --test contract_pilot contract_pilot_rocq_exports_are_fresh -- --exact
make -C formal check-pilot       # focused source audit, compile, independent kernel replay
make -C formal check             # whole development, including the pilot
```

For a standalone run, keep outputs and caches outside the checkout:

```sh
set -eu
r=$(mktemp -d)
printf 'receipts: %s\n' "$r"
cargo build --bin andlang
ANDLANG_CACHE_DIR="$r/build-cache" target/debug/andlang build --release \
  --error-format=short compiler -o "$r/andlang"
export ANDLANG_CACHE_DIR="$r/core-cache"
python3 formal/pilot/export_byte_is.py "$r/andlang" --check formal/pilot/ByteIsCore.v
"$r/andlang" core --error-format=short compiler > "$r/positive.core"
python3 -B formal/pilot/test_export_byte_is.py "$r/positive.core"
```

To regenerate intentionally, omit `--check` and redirect to a **scratch**
file first, then inspect the diff, copy it over `ByteIsCore.v`, and replay.
Exit 1 from `--check` means stale bytes; exit 2 means no supported export.

## Negative controls (after the positive checks)

```sh
cp formal/pilot/ByteIsCore.v "$r/stale.v"
printf '\n(* intentionally stale *)\n' >> "$r/stale.v"
rc=0
python3 formal/pilot/export_byte_is.py "$r/andlang" --check "$r/stale.v" || rc=$?
test "$rc" -eq 1

mkdir "$r/mutant"
git archive f394be48 compiler stage0/std | tar -xf - -C "$r/mutant"
python3 - "$r/mutant/compiler/src/lexer.and" <<'PY'
from pathlib import Path
import sys
p = Path(sys.argv[1]); s = p.read_text()
old = '        i < self.src.len() && self.src.byte_at(i) == b\n'
assert s.count(old) == 1
p.write_text(s.replace(old, old.replace(' == ', ' != ')))
PY
# Build the changed compiler too, with a clean cache. Do not use it to
# lower itself: its changed lexer misreads the package's block comments.
ANDLANG_CACHE_DIR="$r/mutant-build-cache" target/debug/andlang build --release \
  --error-format=short "$r/mutant/compiler" -o "$r/andlang-mutant"

p="$r/mutant/formal/pilot"
mkdir -p "$p"
cp formal/pilot/Fragment.v formal/pilot/ByteIsProof.v "$p/"
export ANDLANG_CACHE_DIR="$r/mutant-core-cache"
python3 formal/pilot/export_byte_is.py "$r/andlang" --package "$r/mutant/compiler" \
  > "$p/ByteIsCore.v"
rc=0
diff -u formal/pilot/ByteIsCore.v "$p/ByteIsCore.v" || rc=$?
test "$rc" -eq 1  # Only the parent Eq -> Ne changes; helper/goal text is unchanged.
rc=0
python3 formal/pilot/export_byte_is.py "$r/andlang" --package "$r/mutant/compiler" \
  --check formal/pilot/ByteIsCore.v || rc=$?
test "$rc" -eq 1

(
  cd "$r/mutant/formal"
  rocq compile -q -Q pilot ContractPilot pilot/Fragment.v
  rocq compile -q -Q pilot ContractPilot pilot/ByteIsCore.v
  rc=0
  rocq compile -q -Q pilot ContractPilot pilot/ByteIsProof.v || rc=$?
  test "$rc" -eq 1  # Fails in byte_is_body, not in the helper proof.
)
```

Using the regenerated mutant terms, this scratch-only Rocq module checks that
rejection is semantic and not just a tactic failure. The input is `/` at
index 0, comparing with `/` (byte 47). Nothing here executes an ownership
negative program.

```sh
cat > "$p/MutantCounterexample.v" <<'ROC'
From Stdlib Require Import List Arith Lia.
From ContractPilot Require Import Fragment ByteIsCore.
Import ListNotations.

Example unchecked :
  body_run 14 false byte_is byte_is_ensures_0 [47] 0 47 = Returned false.
Proof. reflexivity. Qed.

Example checked :
  body_run 14 true byte_is byte_is_ensures_0 [47] 0 47 = Stopped FailedEnsures.
Proof. reflexivity. Qed.

Theorem mutant_not_correct : ~ u0_lexer_Lexer_byte_is_body.
Proof.
  intro H.
  assert (Hwf : well_formed [47] 0 47).
  { repeat split; try (vm_compute; reflexivity); try lia.
    all: repeat constructor. }
  destruct (proj1 (H true [47] 0 47 Hwf) 14) as [Heq | Heq];
    rewrite checked in Heq; discriminate.
Qed.
Print Assumptions mutant_not_correct.
ROC
(
  cd "$r/mutant/formal"
  rocq compile -q -Q pilot ContractPilot pilot/MutantCounterexample.v
  rocq check -silent -Q pilot ContractPilot ContractPilot.MutantCounterexample
)
```
