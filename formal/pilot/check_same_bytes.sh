#!/bin/sh
# Run from the repository root with a fresh stage1 and an unused scratch path.
set -eu
compiler=$1
r=$2
case "$compiler:$r" in /*:/*) ;; *) echo 'Use absolute paths for stage1 and scratch' >&2; exit 2 ;; esac
mkdir -p "$r"
mkdir "$r/positive" "$r/mutant"
git rev-parse HEAD > "$r/revision"

expect_stale() {
    rc=0
    "$@" || rc=$?
    test "$rc" -eq 1
}

prepare_pilot() {
    mkdir -p "$1/pilot"
    for m in Fragment SameBytesBoundary SameBytesSpec SameBytesProof SameBytesAssumptions; do
        cp "formal/pilot/$m.v" "$1/pilot/"
    done
}

compile_pilot() {
    for m in Fragment SameBytesBoundary SameBytesSpec SameBytesCore SameBytesProof SameBytesAssumptions; do
        rocq compile -q -Q pilot ContractPilot "pilot/$m.v"
    done
}

run_control() {
    rocq compile -q -Q pilot ContractPilot pilot/ContinuationControl.v
    rocq check -silent -Q pilot ContractPilot ContractPilot.SameBytesProof ContractPilot.ContinuationControl
    printf '%s\n' 'Independent kernel replay passed'
}

cat > "$r/control.v.in" <<'ROC'
From Stdlib Require Import List Arith Lia.
From ContractPilot Require Import Fragment SameBytesBoundary SameBytesSpec SameBytesCore.
Import ListNotations.

(* At i+k=2 both read 47. The deeper comparison is 90 versus 91.
   The differing byte before the suffix and the extra source byte are ignored. *)
Definition s := [88; 33; 47; 90; 93].
Definition p := [89; 47; 91].

Example same_first_edge checks :
  boundary_run 15 checks same_bytes s 1 p 1 = AtSelfCall s 1 p 2.
Proof. destruct checks; reflexivity. Qed.

Example timeout_at_call (checks : bool) :
  full_run (if checks then 11 else 5) checks same_bytes s 1 p 1 = Stopped Timeout.
Proof. destruct checks; reflexivity. Qed.

(* At caller fuel 60 the call receives 49 or 55 block depth. *)
Example deeper_result (checks : bool) :
  full_run (if checks then 49 else 55) checks same_bytes s 1 p 2 = Returned false.
Proof. destruct checks; reflexivity. Qed.

Example suffix_spec : suffix_bit s 1 p 1 = false.
Proof. reflexivity. Qed.

Example outer_result checks :
  full_run 60 checks same_bytes s 1 p 1 = Returned OUTER_BIT.
Proof. destruct checks; reflexivity. Qed.
ROC

export ANDLANG_CACHE_DIR="$r/positive-cache"
"$compiler" core --error-format=short compiler > "$r/positive.core"
python3 -B formal/pilot/export_same_bytes.py "$compiler" --check formal/pilot/SameBytesCore.v
sed '/^Definition u0_lexer_same_bytes_full/,$d' formal/pilot/SameBytesCore.v > "$r/stale.v"
expect_stale python3 -B formal/pilot/export_same_bytes.py "$compiler" --check "$r/stale.v"
python3 -B formal/pilot/test_export_same_bytes.py "$r/positive.core"
prepare_pilot "$r/positive"
cp formal/pilot/SameBytesFullProof.v formal/pilot/SameBytesFullAssumptions.v "$r/positive/pilot/"
python3 -B formal/pilot/export_same_bytes.py "$compiler" > "$r/positive/pilot/SameBytesCore.v"
sed 's/OUTER_BIT/false/' "$r/control.v.in" > "$r/positive/pilot/ContinuationControl.v"
(
    cd "$r/positive"
    compile_pilot
    rocq compile -q -Q pilot ContractPilot pilot/SameBytesFullProof.v
    rocq compile -q -Q pilot ContractPilot pilot/SameBytesFullAssumptions.v
    rocq check -silent -Q pilot ContractPilot ContractPilot.SameBytesFullProof
    run_control
)

# Only after the positive checks: lower the source mutation with the same
# stage1, but a separate package and a new cache. Do not execute the mutant.
git archive HEAD compiler stage0/std > "$r/source.tar"
tar -xf "$r/source.tar" -C "$r/mutant"
python3 - "$r/mutant/compiler/src/lexer.and" <<'PY'
from pathlib import Path
import sys

path = Path(sys.argv[1])
source = path.read_text()
call = "same_bytes(s, i, p, k + 1)"
assert source.count(call) == 1
path.write_text(source.replace(call, "!" + call))
PY
export ANDLANG_CACHE_DIR="$r/mutant-cache"
"$compiler" core --error-format=short "$r/mutant/compiler" > "$r/mutant.core"
prepare_pilot "$r/mutant"
python3 -B formal/pilot/export_same_bytes.py "$compiler" --package "$r/mutant/compiler" \
    > "$r/mutant/pilot/SameBytesCore.v"
expect_stale diff -u "$r/positive/pilot/SameBytesCore.v" "$r/mutant/pilot/SameBytesCore.v" \
    > "$r/continuation.diff"
expect_stale python3 -B formal/pilot/export_same_bytes.py "$compiler" --package "$r/mutant/compiler" \
    --check formal/pilot/SameBytesCore.v
sed 's/OUTER_BIT/true/' "$r/control.v.in" > "$r/mutant/pilot/ContinuationControl.v"
cat >> "$r/mutant/pilot/ContinuationControl.v" <<'ROC'

Theorem continuation_mutant_not_full (checks : bool) : ~ u0_lexer_same_bytes_full.
Proof.
  intro H.
  assert (Hwf : entry_wf s 1 p 1).
  { unfold entry_wf, bytes64, s, p; repeat split;
      try (vm_compute; reflexivity); repeat constructor; lia. }
  assert (Hreq : requires s 1 p 1) by (unfold requires, s, p; cbn; lia).
  destruct (proj1 (H checks s 1 p 1 Hwf Hreq) 60) as [Htimeout | Hbit].
  - now rewrite outer_result in Htimeout.
  - now rewrite outer_result, suffix_spec in Hbit.
Qed.
Print Assumptions continuation_mutant_not_full.
ROC
(
    cd "$r/mutant"
    compile_pilot  # Reprove the original general first-edge theorem on the mutant.
    run_control
)
