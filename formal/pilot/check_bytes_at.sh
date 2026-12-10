#!/bin/sh
# Run from the repository root with a fresh stage1 and an unused scratch path.
set -eu
compiler=$1
r=$2
case "$compiler:$r" in /*:/*) ;; *) echo 'Use absolute paths for stage1 and scratch' >&2; exit 2 ;; esac
export ANDLANG_STD_DIR="${ANDLANG_STD_DIR:-$PWD/stage0/std}"
export ANDLANG_RUNTIME_DIR="${ANDLANG_RUNTIME_DIR:-$PWD/stage0/runtime}"
mkdir "$r"
mkdir -p "$r/positive/pilot"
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

audit() {
    rocq compile -q -Q pilot ContractPilot "pilot/$1.v" > audit.log
    cat audit.log
    awk -v count="$2" '$0 != "Closed under the global context" { bad = 1 }
        END { exit (bad || NR != count) }' audit.log
}

cat > "$r/bounds.v.in" <<'ROC'
From Stdlib Require Import List Arith NArith Lia.
From ContractPilot Require Import Fragment SameBytesBoundary SameBytesCore BytesAtSpec BytesAtCore.
Import ListNotations.

Definition s := [88; 47; 90].
Definition p := [47; 90].

Example counterexample_spec : window_bit s 1 p = true.
Proof. reflexivity. Qed.

Example counterexample_run :
  bytes_at_run 100 false bytes_at bytes_at_ensures_0 same_bytes s 1 p = RESULT.
Proof. reflexivity. Qed.
ROC

cat > "$r/matching.v.in" <<'ROC'
From Stdlib Require Import List Arith NArith Lia.
From ContractPilot Require Import Fragment SameBytesBoundary SameBytesCore BytesAtSpec BytesAtCore.
From ContractPilot Require Import SameBytesProof.
Import ListNotations.

Definition s := [47].
Definition p := [47].

Lemma matching_entry : bytes_at_wf s 0 p /\ bytes_at_requires 0 p.
Proof.
  split.
  - unfold bytes_at_wf, bytes64, s, p; repeat split;
      try (vm_compute; reflexivity); repeat constructor; lia.
  - apply Nat.le_0_l.
Qed.

Example matching_window : window_bit s 0 p = true.
Proof. reflexivity. Qed.

Definition body_run_at fuel checks :=
  bytes_at_run fuel checks bytes_at bytes_at_ensures_0 same_bytes s 0 p.
Definition helper_run_at fuel checks r :=
  bytes_at_predicate_run fuel checks bytes_at_ensures_0 same_bytes s 0 p r.

(* Keep the unary nat representation of usize.MAX symbolic when checking
   the concrete parent's inline precondition. *)
Lemma matching_sub : checked_sub (N.to_nat usize_max) 1 =
                     Some (N.to_nat usize_max - 1).
Proof.
  apply sub_fits.
  - pose proof (N2Nat.id usize_max).
    assert (Hmax : (1 <= usize_max)%N) by (vm_compute; discriminate). lia.
  - unfold usize64. rewrite N2Nat.id. reflexivity.
Qed.

Lemma parent_step fuel pc slots values :
  run_block (S fuel) true [(bytes_at_ensures_0, false); (same_bytes, true)]
    false bytes_at pc slots values =
  step_block true (run_linked fuel true same_bytes bytes_at_ensures_0) AtSelfCall
    (run_block fuel true [(bytes_at_ensures_0, false); (same_bytes, true)] false bytes_at)
    bytes_at pc slots values.
Proof. reflexivity. Qed.

Ltac reduce_parent :=
  cbn [body_run_at bytes_at_run start step_block bytes_at parameters slot_count
       value_count entry blocks length forallb andb bind put empty nth_error exec option_map Nat.eqb
       Nat.ltb Nat.leb negb s p].

Ltac run_checked_parent :=
  (* Expose only the entry and inline requires blocks before rewriting. *)
  reduce_parent; change 100 with (S 99); rewrite parent_step; reduce_parent;
  change 99 with (S 98); rewrite parent_step; reduce_parent;
  change 18446744073709551615%N with usize_max;
  rewrite matching_sub; reduce_parent; reflexivity.
ROC

export ANDLANG_CACHE_DIR="$r/positive-cache"
"$compiler" core --error-format=short compiler > "$r/positive.core"
python3 -B formal/pilot/export_bytes_at.py "$compiler" > "$r/positive/pilot/BytesAtCore.v"
cmp "$r/positive/pilot/BytesAtCore.v" formal/pilot/BytesAtCore.v
for name in byte_is:ByteIsCore same_bytes:SameBytesCore; do
    python3 -B "formal/pilot/export_${name%:*}.py" "$compiler" --check "formal/pilot/${name#*:}.v"
done
for m in Fragment SameBytesBoundary SameBytesSpec SameBytesCore SameBytesProof SameBytesFullProof \
    BytesAtSpec BytesAtProof BytesAtAssumptions; do
    cp "formal/pilot/$m.v" "$r/positive/pilot/"
done
sed 's/= RESULT\./= Returned true./' "$r/bounds.v.in" > "$r/positive/pilot/BoundsControl.v"
cp "$r/matching.v.in" "$r/positive/pilot/MatchingControl.v"
cat >> "$r/positive/pilot/MatchingControl.v" <<'ROC'

Example positive_match : body_run_at 100 true = Returned true.
Proof. run_checked_parent. Qed.
Example positive_accepts_true : helper_run_at 32 true true = Returned true.
Proof. reflexivity. Qed.
Example positive_rejects_false : helper_run_at 32 true false = Returned false.
Proof. reflexivity. Qed.
ROC
(
    cd "$r/positive"
    compile_modules Fragment SameBytesBoundary SameBytesSpec SameBytesCore SameBytesProof \
        SameBytesFullProof BytesAtSpec BytesAtCore BytesAtProof
    audit BytesAtAssumptions 5
    compile_modules BoundsControl MatchingControl
    rocq check -silent -Q pilot ContractPilot ContractPilot.BytesAtProof \
        ContractPilot.BoundsControl ContractPilot.MatchingControl
    printf '%s\n' 'Positive freshness, assumptions and independent kernel replay passed'
)

sed '/^Definition u0_lexer_Lexer_bytes_at_body/,$d' formal/pilot/BytesAtCore.v > "$r/stale.v"
expect_stale python3 -B formal/pilot/export_bytes_at.py "$compiler" --check "$r/stale.v"
python3 -B formal/pilot/test_export_bytes_at.py "$r/positive.core"

# Lower source edits with known-good stage1 and separately cached packages.
# No mutant compiler is built or executed.
lower_mutant() {
    kind=$1
    dir="$r/$kind"
    mkdir -p "$dir/pilot" "$dir/stage0"
    cp -R compiler "$dir/compiler"
    cp -R stage0/std "$dir/stage0/std"
    python3 - "$dir/compiler/src/lexer.and" "$kind" <<'PY'
from pathlib import Path
import sys

path = Path(sys.argv[1])
source = path.read_text()
match = "i + p.len() <= self.src.len() && same_bytes(self.src, i, p, 0)"
ensures = f"ensures result == ({match})"
old, new = {
    "bounds": ("if i + p.len() > self.src.len() {", "if i + p.len() >= self.src.len() {"),
    "weak": (ensures, f"ensures (result == false) || ({match})"),
    "strict": (ensures, ensures.replace(" <= ", " < ")),
}[sys.argv[2]]
assert source.count(old) == 1
path.write_text(source.replace(old, new))
PY
    export ANDLANG_CACHE_DIR="$r/$kind-cache"
    "$compiler" core --error-format=short "$dir/compiler" > "$r/$kind.core"
    # Extraction itself verifies the predicate row and both linked targets.
    python3 -B formal/pilot/export_bytes_at.py "$compiler" --package "$dir/compiler" \
        > "$dir/pilot/BytesAtCore.v"
    python3 -B formal/pilot/export_same_bytes.py "$compiler" --package "$dir/compiler" \
        --check formal/pilot/SameBytesCore.v
    expect_stale diff -u "$r/positive/pilot/BytesAtCore.v" "$dir/pilot/BytesAtCore.v" > "$r/$kind.diff"
    expect_stale python3 -B formal/pilot/export_bytes_at.py "$compiler" --package "$dir/compiler" \
        --check formal/pilot/BytesAtCore.v
    for m in Fragment SameBytesBoundary SameBytesSpec SameBytesCore SameBytesProof BytesAtSpec; do
        cp "$r/positive/pilot/$m.v" "$dir/pilot/"
    done
}

replay_mutant() (
    cd "$r/$1"
    compile_modules Fragment SameBytesBoundary SameBytesSpec SameBytesCore SameBytesProof BytesAtSpec BytesAtCore
    audit "$2" "$3"
    rocq check -silent -Q pilot ContractPilot "ContractPilot.$2"
    printf '%s\n' "$1 mutant refutation independently kernel checked"
)

lower_mutant bounds
sed 's/= RESULT\./= Returned false./' "$r/bounds.v.in" > "$r/bounds/pilot/BoundsControl.v"
cat >> "$r/bounds/pilot/BoundsControl.v" <<'ROC'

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
replay_mutant bounds BoundsControl 1

lower_mutant weak
# Only the helper's executable code changes. The parent's printed provenance
# may change (for example, the span of its ensures failure).
PYTHONPATH=formal/pilot python3 -B - "$r/positive.core" "$r/weak.core" <<'PY'
from pathlib import Path
import sys
from export_bytes_at import extract

original, weak = (extract(Path(path).read_text()) for path in sys.argv[1:])
assert original[0] == weak[0], "weakened clause unexpectedly changed parent code"
assert original[1] != weak[1], "weakened clause did not change linked helper code"
print("Weakened ensures extracted to a linked helper; parent code unchanged")
PY
cp "$r/matching.v.in" "$r/weak/pilot/WeakControl.v"
cat >> "$r/weak/pilot/WeakControl.v" <<'ROC'

Example weak_accepts_true : helper_run_at 32 true true = Returned true.
Proof. reflexivity. Qed.
Example weak_accepts_false : helper_run_at 32 true false = Returned true.
Proof. reflexivity. Qed.

Theorem weak_mutant_not_determined : ~ u0_lexer_Lexer_bytes_at_ensures_0_determined.
Proof.
  destruct matching_entry as [Hwf Hreq]. intro H.
  discriminate (H s 0 p true false true true 32 32 Hwf Hreq weak_accepts_true weak_accepts_false).
Qed.

Theorem weak_mutant_accepts_actual_return :
  body_run_at 100 true = Returned true /\
  helper_run_at (bytes_at_predicate_fuel p) true true = Returned true.
Proof. split; [run_checked_parent | reflexivity]. Qed.
Print Assumptions weak_mutant_not_determined.
Print Assumptions weak_mutant_accepts_actual_return.
ROC
replay_mutant weak WeakControl 2

lower_mutant strict
cp "$r/matching.v.in" "$r/strict/pilot/StrictControl.v"
cat >> "$r/strict/pilot/StrictControl.v" <<'ROC'

Example strict_rejects_true : helper_run_at 32 true true = Returned false.
Proof. reflexivity. Qed.
Example strict_accepts_false : helper_run_at 32 true false = Returned true.
Proof. reflexivity. Qed.
Example strict_body_fails : body_run_at 100 true = Stopped FailedEnsures.
Proof. run_checked_parent. Qed.

Theorem strict_mutant_not_exact : ~ u0_lexer_Lexer_bytes_at_ensures_0.
Proof.
  destruct matching_entry as [Hwf Hreq]. intro H.
  pose proof strict_rejects_true as Hrun. unfold helper_run_at in Hrun.
  destruct (proj1 (H true s 0 p true Hwf Hreq) 32) as [Hstop | Hbit].
  - now rewrite Hrun in Hstop.
  - now rewrite Hrun, matching_window in Hbit.
Qed.
Print Assumptions strict_mutant_not_exact.
ROC
replay_mutant strict StrictControl 1
