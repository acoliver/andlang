#!/bin/sh
# Run from the repository root with a fresh stage1 and an unused scratch path.
set -eu
compiler=$1
r=$2
case "$compiler:$r" in /*:/*) ;; *) echo 'Use absolute paths for stage1 and scratch' >&2; exit 2 ;; esac
mkdir "$r"
mkdir -p "$r/positive/pilot" "$r/mutant/pilot"
git rev-parse HEAD > "$r/revision"

expect_stale() {
    rc=0
    "$@" || rc=$?
    test "$rc" -eq 1
}

compile_modules() {
    for m in "$@"; do
        rocq compile -q -Q pilot ContractPilot "pilot/$m.v"
    done
}

cat > "$r/control.v.in" <<'ROC'
From Stdlib Require Import List Arith NArith Lia.
From ContractPilot Require Import Fragment SameBytesBoundary SameBytesCore BytesAtSpec BytesAtCore.
Import ListNotations.

Definition s := [88; 47; 90].
Definition p := [47; 90].

Example counterexample_spec : window_bit s 1 p = true.
Proof. reflexivity. Qed.

Example counterexample_run : bytes_at_run 100 false bytes_at same_bytes s 1 p = RESULT.
Proof. reflexivity. Qed.
ROC

export ANDLANG_CACHE_DIR="$r/positive-cache"
"$compiler" core --error-format=short compiler > "$r/positive.core"
python3 -B formal/pilot/export_bytes_at.py "$compiler" > "$r/positive/pilot/BytesAtCore.v"
cmp "$r/positive/pilot/BytesAtCore.v" formal/pilot/BytesAtCore.v
python3 -B formal/pilot/export_same_bytes.py "$compiler" --check formal/pilot/SameBytesCore.v
for m in Fragment SameBytesBoundary SameBytesSpec SameBytesCore SameBytesProof SameBytesFullProof \
    BytesAtSpec BytesAtProof BytesAtAssumptions; do
    cp "formal/pilot/$m.v" "$r/positive/pilot/"
done
sed 's/= RESULT\./= Returned true./' "$r/control.v.in" > "$r/positive/pilot/BoundsControl.v"
(
    cd "$r/positive"
    compile_modules Fragment SameBytesBoundary SameBytesSpec SameBytesCore SameBytesProof \
        SameBytesFullProof BytesAtSpec BytesAtCore BytesAtProof
    rocq compile -q -Q pilot ContractPilot pilot/BytesAtAssumptions.v > audit.log
    test "$(cat audit.log)" = 'Closed under the global context'
    cat audit.log
    compile_modules BoundsControl
    rocq check -silent -Q pilot ContractPilot ContractPilot.BytesAtProof ContractPilot.BoundsControl
    printf '%s\n' 'Positive freshness, assumptions and independent kernel replay passed'
)

sed '/^Definition u0_lexer_Lexer_bytes_at_body/,$d' formal/pilot/BytesAtCore.v > "$r/stale.v"
expect_stale python3 -B formal/pilot/export_bytes_at.py "$compiler" --check "$r/stale.v"
python3 -B formal/pilot/test_export_bytes_at.py "$r/positive.core"

# Lower a source edit with known-good stage1 and a separate package and cache.
# The mutant compiler is neither built nor executed.
cp -R compiler "$r/mutant/compiler"
mkdir "$r/mutant/stage0"
cp -R stage0/std "$r/mutant/stage0/std"
python3 - "$r/mutant/compiler/src/lexer.and" <<'PY'
from pathlib import Path
import sys

path = Path(sys.argv[1])
source = path.read_text()
old = "if i + p.len() > self.src.len() {"
assert source.count(old) == 1
path.write_text(source.replace(old, old.replace(" > ", " >= ")))
PY
export ANDLANG_CACHE_DIR="$r/mutant-cache"
"$compiler" core --error-format=short "$r/mutant/compiler" > "$r/mutant.core"
python3 -B formal/pilot/export_bytes_at.py "$compiler" --package "$r/mutant/compiler" \
    > "$r/mutant/pilot/BytesAtCore.v"
python3 -B formal/pilot/export_same_bytes.py "$compiler" --package "$r/mutant/compiler" \
    --check formal/pilot/SameBytesCore.v
expect_stale diff -u "$r/positive/pilot/BytesAtCore.v" "$r/mutant/pilot/BytesAtCore.v" > "$r/bounds.diff"
expect_stale python3 -B formal/pilot/export_bytes_at.py "$compiler" --package "$r/mutant/compiler" \
    --check formal/pilot/BytesAtCore.v
for m in Fragment SameBytesBoundary SameBytesSpec SameBytesCore BytesAtSpec; do
    cp "$r/positive/pilot/$m.v" "$r/mutant/pilot/"
done
sed 's/= RESULT\./= Returned false./' "$r/control.v.in" > "$r/mutant/pilot/BoundsControl.v"
cat >> "$r/mutant/pilot/BoundsControl.v" <<'ROC'

Theorem bounds_mutant_not_body : ~ u0_lexer_Lexer_bytes_at_body.
Proof.
  intro H.
  assert (Hwf : bytes_at_wf s 1 p).
  { unfold bytes_at_wf, bytes64, s, p; repeat split;
      try (vm_compute; reflexivity); repeat constructor; lia. }
  assert (Hreq : bytes_at_requires 1 p).
  { unfold bytes_at_requires; cbn [p length].
    pose proof (N2Nat.id usize_max).
    assert (Hmax : (3 <= usize_max)%N) by (vm_compute; discriminate). lia. }
  destruct (proj1 (H false s 1 p Hwf Hreq) 100) as [Htimeout | Hbit].
  - now rewrite counterexample_run in Htimeout.
  - now rewrite counterexample_run, counterexample_spec in Hbit.
Qed.
Print Assumptions bounds_mutant_not_body.
ROC
(
    cd "$r/mutant"
    compile_modules Fragment SameBytesBoundary SameBytesSpec SameBytesCore BytesAtSpec BytesAtCore
    rocq compile -q -Q pilot ContractPilot pilot/BoundsControl.v > audit.log
    test "$(cat audit.log)" = 'Closed under the global context'
    cat audit.log
    rocq check -silent -Q pilot ContractPilot ContractPilot.BoundsControl
    printf '%s\n' 'Mutant refutation independently kernel checked'
)
