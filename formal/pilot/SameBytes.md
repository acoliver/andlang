# Generated Core: the first `same_bytes` recursive edge

`SameBytesCore.v` is generated from the **full** `u0:lexer:same_bytes` in the
self-hosted `andlang core compiler` dump, including the inline `requires.0`,
its failure block, and the continuation after the recursive call. The exporter
checks owner, function header, clause and absence of a predicate link; exact
instruction/terminator and copy-operand syntax; frame bounds and definite
initialization/types on both branch arms and at joins; block targets and
acyclic connected CFG; and check-site owner, location and rule. It checks the
call targets this exact function and resolves each `const` through its unique
literal table row, checking type and unsigned 64-bit range. Program-local
function, clause and literal IDs are resolved before emitting `CallSelf`,
`RequiresFail` and the actual `ConstUsize` payload. No particular literal
value or call-argument wiring is required by the exporter. Unsupported
shapes are rejected. The byte-for-byte freshness test checks both exports
using one stage1 build. `ByteIsCore.v` and its goals are unchanged.

`same_bytes_boundary` (`SameBytesProof.v`) is about this generated code:

- For either value of `contracts_on.2` and every fuel, on a well-formed
  entry satisfying `k <= p.len()`, `i <= s.len()`, and
  `p.len() <= s.len() - i`, execution either times out, returns as specified
  below, or exposes the first recursive edge. There is no pre-call
  contract failure, invalid Core, arithmetic overflow/underflow, or
  out-of-bounds read. The supported fragment has no other panic operation.
- Fuel of at least 15 (the block count) suffices. If `k = p.len()` the
  result is `true`. Otherwise both indexed bytes exist; unequal bytes
  return `false`, and equal bytes reach the actual self-call. These cases
  are specified by a lookup relation, not by another evaluator.
- `CallSelf` reads the **actual** operand values and stops before entering
  the callee or writing a result. If reached at any fuel, it forwards
  `s, i, p` unchanged and passes `S k`. The new entry is well formed,
  satisfies the same requires, and `p.len() - S k < p.len() - k`.

The model uses immutable byte strings (`list nat`, each element below 256)
and 64-bit representable lengths and indices. Bytes are not decoded. Addition
checks representability of its result; subtraction checks underflow as well
as representability. The bound `2^64` is binary `N`, not unary `nat`.
Fuel counts block depth, not machine steps. The selected ABI and the correspondence
of dump text to typed Core and of fragment steps to interpreter steps are
trusted. In particular the dump omits ABI types and the failure side; the
exporter uses the selected signature and `requires.0` identity. The printed
clause text is provenance; the generated instructions execute the checks.
The Rocq theorem is closed under the global context. It does **not** establish
full recursive execution, termination, runtime or C backend correctness, or
anything about `bytes_at`. The continuation is exported and validated, not
executed on a recursive edge. No observer or compiler CLI changed.

## Reproduce (Rocq 9.3, Python 3, Cargo/C toolchain)

From the repository root, run the positive checks before controls:

```sh
cargo test --test contract_pilot
cargo test --test interpreter scalar_clauses::compiler_byte_is_links_its_own_postcondition -- --exact
make -C formal check
cargo fmt --check
cargo clippy --all-targets -- -D warnings
cargo test --test size_limits
```

For standalone generation and controls, keep outputs/caches in scratch:

```sh
set -eu
r=$(mktemp -d)
printf 'receipts: %s\n' "$r"
cargo build --bin andlang
ANDLANG_CACHE_DIR="$r/build-cache" target/debug/andlang build --release \
  --error-format=short compiler -o "$r/andlang"
export ANDLANG_CACHE_DIR="$r/core-cache"
python3 -B formal/pilot/export_same_bytes.py "$r/andlang" --check formal/pilot/SameBytesCore.v
"$r/andlang" core --error-format=short compiler > "$r/positive.core"

cp formal/pilot/SameBytesCore.v "$r/stale.v"
printf '\n(* intentionally stale *)\n' >> "$r/stale.v"
rc=0
python3 -B formal/pilot/export_same_bytes.py "$r/andlang" --check "$r/stale.v" || rc=$?
test "$rc" -eq 1
python3 -B formal/pilot/test_export_same_bytes.py "$r/positive.core"

mkdir -p "$r/mutant/formal/pilot"
git archive 299fbe1c compiler stage0/std | tar -xf - -C "$r/mutant"
python3 - "$r/mutant/compiler/src/lexer.and" <<'PY'
from pathlib import Path
import sys
p = Path(sys.argv[1]); s = p.read_text()
old = 'same_bytes(s, i, p, k + 1)'
assert s.count(old) == 1
p.write_text(s.replace(old, 'same_bytes(s, i, p, k)'))
PY
# Lower the changed source with the known-good stage1 and a fresh cache.
export ANDLANG_CACHE_DIR="$r/mutant-core-cache"
"$r/andlang" core --error-format=short "$r/mutant/compiler" > "$r/mutant.core"
p="$r/mutant/formal/pilot"
cp formal/pilot/Fragment.v formal/pilot/SameBytesBoundary.v formal/pilot/SameBytesProof.v "$p/"
python3 -B formal/pilot/export_same_bytes.py "$r/andlang" --package "$r/mutant/compiler" \
  > "$p/SameBytesCore.v"
rc=0
diff -u formal/pilot/SameBytesCore.v "$p/SameBytesCore.v" || rc=$?
test "$rc" -eq 1
rc=0
python3 -B formal/pilot/export_same_bytes.py "$r/andlang" --package "$r/mutant/compiler" \
  --check formal/pilot/SameBytesCore.v || rc=$?
test "$rc" -eq 1
(
  cd "$r/mutant/formal"
  for m in Fragment SameBytesBoundary SameBytesCore; do
    rocq compile -q -Q pilot ContractPilot "pilot/$m.v"
  done
  rc=0
  rocq compile -q -Q pilot ContractPilot pilot/SameBytesProof.v || rc=$?
  test "$rc" -eq 1  # The proof fails in the equal-byte case.
)
```

The dump controls reject wrong targets, extra or wrongly typed call operands,
missing, nonrepresentable or wrongly typed literals, and missing sites. A changed
**well-typed** literal is reflected in the terms. `--check` returns 1 for
stale bytes, 2 for unsupported input or an export error. To regenerate
intentionally, omit `--check`, redirect to scratch, inspect the diff, and
then copy and replay.

The source mutant eliminates the literal and addition and passes the old
`k` from its parameter. On `s = [88;89;47], i = 1, p = [89;47], k = 1`, the
positive export takes the edge with `k' = 2` (`boundary_run 15` for both
settings). The mutant instead takes it with `k' = 1`: the measure stays 1.
The following replay refutes the mutant goal directly using its strict-decrease
conjunct; a failed proof tactic alone would not establish that.

```sh
cat > "$p/MutantCounterexample.v" <<'ROC'
From Stdlib Require Import List Arith Lia.
From ContractPilot Require Import Fragment SameBytesBoundary SameBytesCore.
Import ListNotations.

Example mutant_edge checks :
  boundary_run 15 checks same_bytes [88; 89; 47] 1 [89; 47] 1 =
  AtSelfCall [88; 89; 47] 1 [89; 47] 1.
Proof. destruct checks; reflexivity. Qed.

Theorem mutant_not_decreasing (checks : bool) : ~ u0_lexer_same_bytes_boundary.
Proof.
  intro H.
  assert (Hwf : entry_wf [88; 89; 47] 1 [89; 47] 1).
  { unfold entry_wf, bytes64; repeat split;
      try (vm_compute; reflexivity); repeat constructor; lia. }
  assert (Hreq : requires [88; 89; 47] 1 [89; 47] 1).
  { unfold requires; cbn; lia. }
  destruct (H checks _ _ _ _ Hwf Hreq) as [_ [_ Hedge]].
  specialize (Hedge 15 _ _ _ _ (mutant_edge checks)).
  destruct Hedge as [_ [_ [_ [_ [_ [_ Hdec]]]]]].
  exact (Nat.lt_irrefl _ Hdec).
Qed.
Print Assumptions mutant_not_decreasing.
ROC
(
  cd "$r/mutant/formal"
  rocq compile -q -Q pilot ContractPilot pilot/MutantCounterexample.v
  rocq check -silent -Q pilot ContractPilot ContractPilot.MutantCounterexample
)
```
