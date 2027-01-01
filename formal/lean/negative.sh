#!/bin/sh
# Exercise failure paths in a scratch copy. Run after check.sh.
set -eu
cd "$(dirname "$0")"
tmp=$(mktemp -d "${TMPDIR:-/tmp}/andlang-formal.XXXXXXXX")
trap 'rm -rf "$tmp"' EXIT
trap 'exit 1' HUP INT TERM
mkdir -p "$tmp/lean/Pilot" "$tmp/pilot" "$tmp/theories"
cp Pilot/Loans.lean "$tmp/lean/Pilot/"
cp Port.lean lean-toolchain "$tmp/lean/"
cp ../pilot/*Core.v ../pilot/ObservedCalls.v "$tmp/pilot/"
cp ../theories/Syntax.v "$tmp/theories/"
(
  cd "$tmp/lean"
  lean --run Port.lean
  cp Pilot/Loans.lean loans
  sed 's/Change, Shared => false/Change, Shared => true/' loans > Pilot/Loans.lean
  if lean --run Port.lean > log 2>&1; then exit 1; fi
  grep 'stale Pilot/Loans.lean' log
  mv loans Pilot/Loans.lean
  cp ../pilot/ByteIsCore.v backup
  sed 's/(Lt 3 0 2)/(Unsupported 3 0 2)/' backup > ../pilot/ByteIsCore.v
  if lean --run Port.lean > log 2>&1; then exit 1; fi
  grep 'unsupported token Unsupported' log
  cp backup ../pilot/ByteIsCore.v
  sed '/^Example byte_is_false_0_body :/,/^Proof/d' ../pilot/ObservedCalls.v > reduced
  mv reduced ../pilot/ObservedCalls.v
  if lean --run Port.lean > log 2>&1; then exit 1; fi
  grep 'observation inventory changed' log
)
# A sorry in a safe standalone definition must be found even when no theorem
# in the required-root list depends on it.
hole="$tmp/sorry-hole"
mkdir -p "$hole/lean"
cp -R . "$hole/lean/"
cp -R ../theories ../pilot "$hole/"
awk '
  /^\/-- `Syntax.v` `unit_val`/ {
    print "set_option warningAsError false"
    print
    next
  }
  /^def unitVal : Value := \.unit \(\)$/ {
    print "def unitVal : Value := by sorry"
    next
  }
  { print }
' "$hole/lean/Pilot/BackfillCore0.lean" > "$hole/unitVal.lean"
mv "$hole/unitVal.lean" "$hole/lean/Pilot/BackfillCore0.lean"
(
  cd "$hole/lean"
  lake build Pilot
  if lake env lean --run Replay.lean > "$tmp/log" 2>&1; then exit 1; fi
  grep 'unexpected assumption sorryAx' "$tmp/log"
)
echo 'Standalone safe-definition sorry rejected.'
# Unsafe and partial definitions must not be skipped before their axioms are audited.
for kind in unsafe partial; do
  hole="$tmp/$kind-hole"
  mkdir -p "$hole/lean"
  cp -R . "$hole/lean/"
  cp -R ../theories ../pilot "$hole/"
  if [ "$kind" = unsafe ]; then
    printf '%s\n' 'set_option warningAsError false in' 'unsafe def reviewHole : Nat := by sorry' \
      >> "$hole/lean/Pilot/BackfillCore0.lean"
  else
    printf '%s\n' 'set_option warningAsError false in' 'partial def partialHole : Nat := by sorry' \
      >> "$hole/lean/Pilot/BackfillCore0.lean"
  fi
  (
    cd "$hole/lean"
    lake build Pilot
    if lake env lean --run Replay.lean > "$tmp/log" 2>&1; then exit 1; fi
    grep 'unexpected assumption sorryAx' "$tmp/log"
  )
done
echo 'Standalone unsafe and partial definition sorries rejected.'
# Change an expected result in an independent temporary proof file. The
# actual imported program stays identical and must fail to prove the change.
sed -n '1,5p' Pilot/Observed.lean | sed '5s/returned false/returned true/' > "$tmp/Wrong.lean"
echo 'end Pilot' >> "$tmp/Wrong.lean"
if lake env lean "$tmp/Wrong.lean" > "$tmp/log" 2>&1; then exit 1; fi
grep 'rfl.*failed' "$tmp/log"
# An unrelated postulate should also fail, even when no root uses it.
# The probe has its own search path entry. On a case-insensitive volume the
# scratch `lean/` directory above would otherwise shadow the `Lean` package.
mkdir "$tmp/probe"
printf '%s\n' 'import Pilot' 'axiom unrelatedLeak : False' > "$tmp/probe/Probe.lean"
lake env lean -R "$tmp/probe" -o "$tmp/probe/Probe.olean" "$tmp/probe/Probe.lean"
sed 's/module := `Pilot /module := `Probe /' Replay.lean > "$tmp/probe/ProbeReplay.lean"
if lake env sh -c 'LEAN_PATH="$1:$LEAN_PATH" lean --run "$1/ProbeReplay.lean"' sh "$tmp/probe" > "$tmp/log" 2>&1; then exit 1; fi
grep 'local axiom inventory differs' "$tmp/log"
mkdir "$tmp/unsafe-probe"
printf '%s\n' 'import Pilot' 'unsafe axiom unsafeLeak : False' > "$tmp/unsafe-probe/UnsafeProbe.lean"
lake env lean -R "$tmp/unsafe-probe" -o "$tmp/unsafe-probe/UnsafeProbe.olean" "$tmp/unsafe-probe/UnsafeProbe.lean"
sed 's/module := `Pilot /module := `UnsafeProbe /' Replay.lean > "$tmp/unsafe-probe/UnsafeReplay.lean"
if lake env sh -c 'LEAN_PATH="$1:$LEAN_PATH" lean --run "$1/UnsafeReplay.lean"' sh "$tmp/unsafe-probe" > "$tmp/log" 2>&1; then exit 1; fi
grep 'local axiom inventory differs' "$tmp/log"
# A real owner definition must not grant provenance to a forged generated-looking axiom.
owner="$tmp/owner-probe"
mkdir "$owner"
printf '%s\n' 'import Pilot' 'def Review.owner : Nat := 0' 'unsafe axiom Review.owner._spec_1 : False' > "$owner/Probe.lean"
lake env lean -R "$owner" -o "$owner/Probe.olean" "$owner/Probe.lean"
sed 's/module := `Pilot /module := `Probe /' Replay.lean > "$owner/ProbeReplay.lean"
if lake env sh -c 'LEAN_PATH="$1:$LEAN_PATH" lean --run "$1/ProbeReplay.lean"' sh "$owner" > "$tmp/log" 2>&1; then exit 1; fi
grep 'local axiom inventory differs' "$tmp/log"
# The generated-looking name is also rejected when its apparent owner is absent.
orphan="$tmp/orphan-probe"
mkdir "$orphan"
printf '%s\n' 'import Pilot' 'unsafe axiom Review.owner._spec_1 : False' > "$orphan/Probe.lean"
lake env lean -R "$orphan" -o "$orphan/Probe.olean" "$orphan/Probe.lean"
sed 's/module := `Pilot /module := `Probe /' Replay.lean > "$orphan/ProbeReplay.lean"
if lake env sh -c 'LEAN_PATH="$1:$LEAN_PATH" lean --run "$1/ProbeReplay.lean"' sh "$orphan" > "$tmp/log" 2>&1; then exit 1; fi
grep 'local axiom inventory differs' "$tmp/log"
for axiom in 'Review._spec_1' 'Forbidden'; do
  probe="$tmp/unsafe-${axiom##*.}"
  mkdir "$probe"
  printf '%s\n' 'import Pilot' "unsafe axiom $axiom : False" > "$probe/Probe.lean"
  lake env lean -R "$probe" -o "$probe/Probe.olean" "$probe/Probe.lean"
  sed 's/module := `Pilot /module := `Probe /' Replay.lean > "$probe/ProbeReplay.lean"
  if lake env sh -c 'LEAN_PATH="$1:$LEAN_PATH" lean --run "$1/ProbeReplay.lean"' sh "$probe" > "$tmp/log" 2>&1; then exit 1; fi
  grep 'local axiom inventory differs' "$tmp/log"
done
# Exercise genuine compiler output too. Origins.forget has a single specialization.
# Moving its module leaves the declaration name and entire type unchanged. Renaming
# its captured binder changes the Expr but neither the printed type nor the IR type.
for change in owner binder missing; do
  cp -R . "$tmp/change-$change"
  (
    cd "$tmp/change-$change"
    case "$change" in
      owner)
        mv Pilot/Origins.lean Pilot/MovedOrigins.lean
        echo 'import Pilot.MovedOrigins' > Pilot/Origins.lean ;;
      binder)
        sed '/^def forget /{ s/(n : Nat)/(key : Nat)/; s/!(n ==/!(key ==/; }' Pilot/Origins.lean > renamed
        mv renamed Pilot/Origins.lean ;;
      missing)
        # Suppress both lifted lambdas without removing the kernel definition.
        sed 's/^def recursive :/noncomputable def recursive :/' Pilot/BackfillModulesProofs.lean > changed
        mv changed Pilot/BackfillModulesProofs.lean
        # This definition runs recursive, so it must lose its code too.
        sed 's/^def missing_body :/noncomputable def missing_body :/' Pilot/BackfillMissingBody.lean > changed
        mv changed Pilot/BackfillMissingBody.lean ;;
    esac
    lake build Pilot
    if lake env lean --run Replay.lean > "$tmp/log" 2>&1; then exit 1; fi
    grep 'local axiom inventory differs at record' "$tmp/log"
  )
done
# Reject the two false acceptance claims on the actual newly extracted
# WatchAt/TouchAt graphs. Change only the expected Boolean, not the graph.
for claim in late_rejected stale_rejected; do
  {
    printf '%s\n' 'import Pilot.Extracted' 'open Machine' 'set_option maxRecDepth 12000' 'set_option maxHeartbeats 4000000'
    awk -v name="test_GraphWatch_Controls_${claim}_0" '
      $0 == "theorem " name " :" {
        print
        getline
        if (sub(/ = false := by rfl$/, " = true := by rfl") != 1) exit 2
        print
        seen = 1
      }
      END { if (!seen) exit 2 }
    ' Pilot/Equations.lean
  } > "$tmp/WrongWatch.lean"
  if lake env lean "$tmp/WrongWatch.lean" > "$tmp/log" 2>&1; then exit 1; fi
  grep 'rfl.*failed' "$tmp/log"
done
echo 'All replay, hole, axiom, and watch negative controls rejected.'
# The four `Fail Definition` checks in theories/Adequacy.v. Each term must
# check at its own type, then fail at `Goal` with that mismatch as the only
# output, so a broken import or preamble cannot count as a rejection.
printf '%s\n' \
  'import Pilot.BackfillAdequacy' \
  'open D028.Debit' \
  'theorem onlyTag : ∀ b w f, tagAgrees b w f (body b w f) := tagOnly' \
  'theorem restrictedSuccess : restricted := successOnly' \
  'theorem goalHolds : Goal := direct' > "$tmp/Debit.lean"
# Arguments: own type, term, term as Lean prints it, inferred type.
reject_goal() {
  cp "$tmp/Debit.lean" "$tmp/Claim.lean"
  printf '%s\n' "theorem claim : $1 := $2" >> "$tmp/Claim.lean"
  lake env lean "$tmp/Claim.lean"
  cp "$tmp/Debit.lean" "$tmp/Claim.lean"
  printf '%s\n' "theorem claim : Goal := $2" >> "$tmp/Claim.lean"
  if lake env lean "$tmp/Claim.lean" > "$tmp/log" 2>&1; then exit 1; fi
  printf '%s\n' 'error: type mismatch' "  $3" 'has type' "  $4 : Prop" \
    'but is expected to have type' '  Goal : Prop' > "$tmp/expected"
  sed '1s/^.*: error:/error:/' "$tmp/log" | diff "$tmp/expected" -
}
# unrelated
reject_goal '(1 : Nat) = 1' '@Eq.refl Nat 1' 'Eq.refl 1' '1 = 1'
# swapped
reject_goal '∀ b w f, 0 < w → weak b (body b w f)' \
  goodBodyWeakSummary goodBodyWeakSummary \
  '∀ (b w f : Nat), 0 < w → weak b (body b w f)'
# changed_observer
reject_goal '∀ b w f, tagAgrees b w f (body b w f)' \
  onlyTag onlyTag '∀ (b w f : Nat), tagAgrees b w f (body b w f)'
# dropped_nsf
reject_goal '∀ b w f, w + f ≤ b → requirement b w f (body b w f)' \
  restrictedSuccess restrictedSuccess restricted
echo 'All four Adequacy.v statement controls rejected.'
# Equal fields must be accepted by the unchanged region equality contracts.
# The mutated definition builds; only the statements module should reject it.
equality="$tmp/weak-region-field-equality"
mkdir -p "$equality/lean"
cp -R . "$equality/lean/"
(
  cd "$equality/lean"
  python3 -B - <<'PYTHON'
from pathlib import Path
p = Path('Pilot/BackfillGraphRegion.lean')
s = p.read_text()
branch = '| .Fst, .Fst | .Snd, .Snd => true'
assert s.count(branch) == 1
p.write_text(s.replace(branch, '| .Fst, .Fst => false\n  | .Snd, .Snd => true'))
PYTHON
  lake build Pilot.BackfillGraphRegionMain
  if lake build Pilot.BackfillGraphRegionStatements > "$tmp/log" 2>&1; then exit 1; fi
  grep 'BackfillGraphRegionStatements.lean:' "$tmp/log"
  grep -F 'fieldEqb' "$tmp/log"
)
echo 'False equal-Fst mutation compiles and is rejected by the unchanged region contracts.'
# Keep a safety theorem's name but state less. The weakened module still
# checks, so only the statement contract can stop check.sh before replay.
for core in 0 1 2; do
  weak="$tmp/weak$core"
  mkdir "$weak"
  cp -R . "$weak/lean"
  # check.sh verifies the hash of port.py before it builds anything.
  cp -R ../theories ../pilot ../port.py "$weak/"
  module="Pilot.BackfillCore${core}Soundness"
  if [ "$core" = 0 ]; then module=Pilot.Safety; fi
  proof="$weak/lean/Pilot/${module#Pilot.}.lean"
  sed "s/^theorem core${core}_safety /theorem core${core}_safetyFull /" "$proof" > "$weak/proof"
  cat >> "$weak/proof" <<LEAN

namespace Core$core
theorem core${core}_safety {initial reachable : Config}
    (typed : wellTyped initial) (run : Reaches initial reachable) : wellTyped reachable :=
  (core${core}_safetyFull typed run).1
end Core$core
LEAN
  mv "$weak/proof" "$proof"
  (cd "$weak/lean" && lake build "$module")
  if ANDC= sh "$weak/lean/check.sh" > "$tmp/log" 2>&1; then exit 1; fi
  grep "BackfillStatements.lean:.*type mismatch" "$tmp/log"
  grep "@Core$core.core${core}_safety" "$tmp/log"
  if grep 'Kernel replay' "$tmp/log"; then exit 1; fi
done
echo 'All three same-name statement weakenings rejected before replay.'
# Weakening the operational store effect to True must break its independent
# statement contract, rather than pass by weakening both sides together.
weak="$tmp/weak-store-effect"
mkdir -p "$weak/lean"
cp -R . "$weak/lean/"
cp -R ../theories ../pilot "$weak/"
awk '
  /^def storeEffect :=/ { print "def storeEffect := True"; skip = 1; next }
  skip == 1 && /^theorem storeFrame/ {
    print "theorem storeFrame : storeEffect := True.intro"
    skip = 2
    next
  }
  skip == 2 && /^theorem indexGuarantees/ { skip = 0 }
  !skip { print }
' "$weak/lean/Pilot/BackfillIndexSoundness.lean" > "$weak/weak.lean"
mv "$weak/weak.lean" "$weak/lean/Pilot/BackfillIndexSoundness.lean"
if (cd "$weak/lean" && lake build Pilot.BackfillIndexStatements) > "$tmp/log" 2>&1; then exit 1; fi
grep 'BackfillIndexStatements.lean:.*type mismatch' "$tmp/log"
echo 'Weakened storeEffect negative control rejected.'
# Weaken the actual historical determination predicate. The implementation
# builds with the weaker conclusion, but the unchanged source contract fails.
weak="$tmp/weak-lexer-contract"
mkdir -p "$weak/lean"
cp -R . "$weak/lean/"
cp -R ../theories ../pilot "$weak/"
sed 's/→ r = t/→ r = r/' \
  "$weak/lean/Pilot/BackfillByteIs.lean" > "$weak/weakened.lean"
mv "$weak/weakened.lean" "$weak/lean/Pilot/BackfillByteIs.lean"
awk '
  /fun s i b r t c d m n _ => determination s i b r t c d m n/ {
    print "by"
    print "  intro s i b r t c d m n _ _ _"
    print "  rfl"
    next
  }
  { print }
' "$weak/lean/Pilot/BackfillByteIs.lean" > "$weak/weakened.lean"
mv "$weak/weakened.lean" "$weak/lean/Pilot/BackfillByteIs.lean"
(cd "$weak/lean" && lake build Pilot.BackfillByteIs) > "$tmp/log" 2>&1
if (cd "$weak/lean" && lake build Pilot.LexerContracts) > "$tmp/log" 2>&1; then exit 1; fi
grep 'LexerContracts.lean:.*type mismatch' "$tmp/log"
grep 'byteIsAdequate' "$tmp/log"
grep 'r = t : Prop' "$tmp/log"
echo 'Weakened lexer determination contract rejected.'
# The capture and footprint contracts must reject weakened source theorems.
for claim in captureSafety footprint; do
  weak="$tmp/weak-$claim"
  mkdir -p "$weak/lean"
  cp -R . "$weak/lean/"
  if [ "$claim" = captureSafety ]; then
    awk '
      /^theorem captureSafety / {
        print "theorem captureSafety {outer f caps b uses h}"
        print "    (ok : closureType outer f caps b uses h) : Use.saveClosure ∉ uses := by"
        print "  obtain ⟨_, _, _, typed⟩ := ok"
        print "  exact noEscape typed"
        skip = 1
        next
      }
      skip && /^inductive Confined / { skip = 0 }
      !skip { print }
    ' "$weak/lean/Pilot/Captures.lean" > "$weak/captures.lean"
  else
    awk '
      /^theorem footprint / {
        print "theorem footprint (caps : loans) (b : Body)"
        print "    (_ : bound caps.length b) : True := True.intro"
        skip = 1
        next
      }
      skip && /^namespace Examples/ { skip = 0 }
      !skip { print }
    ' "$weak/lean/Pilot/Captures.lean" > "$weak/captures.lean"
  fi
  mv "$weak/captures.lean" "$weak/lean/Pilot/Captures.lean"
  (
    cd "$weak/lean"
    lake build Pilot.Captures
    if lake build Pilot.BackfillCapturesStatements > "$tmp/log" 2>&1; then exit 1; fi
    grep 'BackfillCapturesStatements.lean:' "$tmp/log"
  )
  echo "Weakened $claim theorem rejected by its unchanged contract."
done
# The unit branch must accept equal unit facts. This mutation remains valid
# for the one-way soundness theorem and implementation module, but the
# unchanged independent completeness contract must reject it.
unit="$tmp/weak-unit-equality"
mkdir -p "$unit/lean"
cp -R . "$unit/lean/"
sed 's/| .int x, .int y | .unit x, .unit y => x == y/| .int x, .int y => x == y\n  | .unit _, .unit _ => false/' \
  "$unit/lean/Pilot/BackfillGraphCheckProofs.lean" > "$unit/proofs.lean"
mv "$unit/proofs.lean" "$unit/lean/Pilot/BackfillGraphCheckProofs.lean"
(
  cd "$unit/lean"
  lake build Pilot.BackfillGraphCheckMain
  if lake build Pilot.BackfillGraphCheckStatements > "$tmp/log" 2>&1; then exit 1; fi
  grep 'BackfillGraphCheckStatements.lean:.*type mismatch' "$tmp/log"
)
echo 'False-rejection unit-equality mutation rejected by the independent contract.'

# A break crosses its loop before writing the receiving caller owner. The
# implementation builds after dropping that surviving level, but the source
# contract for a child-protected owner must fail.
weak="$tmp/weak-graph-jobs-surviving-level"
mkdir -p "$weak/lean"
cp -R . "$weak/lean/"
sed "s/symWrite3 d0 (r.map Prod.fst) G' a t/symWrite3 d0 [] G' a t/" \
  "$weak/lean/Pilot/BackfillGraphJobs.lean" > "$weak/jobs.lean"
mv "$weak/jobs.lean" "$weak/lean/Pilot/BackfillGraphJobs.lean"
(
  cd "$weak/lean"
  lake build Pilot.BackfillGraphJobs
  if lake build Pilot.BackfillGraphJobsStatements > "$tmp/log" 2>&1; then exit 1; fi
  contract_line=$(grep -nF 'example : unw prog d0 [((3,full),[(child,[])])]' Pilot/BackfillGraphJobsStatements.lean | cut -d: -f1)
  grep "BackfillGraphJobsStatements.lean:$contract_line:" "$tmp/log"
)
echo 'Surviving child-protected owner mutation builds and is rejected by the new break contract.'
