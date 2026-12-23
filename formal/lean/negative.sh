#!/bin/sh
# Exercise failure paths in a scratch copy. Run after check.sh.
set -eu
cd "$(dirname "$0")"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 1' HUP INT TERM
mkdir -p "$tmp/lean/Pilot" "$tmp/pilot" "$tmp/theories"
cp Port.lean lean-toolchain "$tmp/lean/"
cp ../pilot/*Core.v ../pilot/ObservedCalls.v "$tmp/pilot/"
cp ../theories/Syntax.v "$tmp/theories/"
(
  cd "$tmp/lean"
  lean --run Port.lean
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
grep 'local axiom unrelatedLeak' "$tmp/log"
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
echo 'All six negative controls rejected.'
# Keep a safety theorem's name but state less. The weakened module still
# checks, so only the statement contract can stop check.sh before replay.
for core in 1 2; do
  weak="$tmp/weak$core"
  mkdir "$weak"
  cp -R . "$weak/lean"
  cp -R ../theories ../pilot "$weak/"
  proof="$weak/lean/Pilot/BackfillCore${core}Soundness.lean"
  sed "s/^theorem core${core}_safety /theorem core${core}_safetyFull /" "$proof" > "$weak/proof"
  cat >> "$weak/proof" <<LEAN

namespace Core$core
theorem core${core}_safety {initial reachable : Config}
    (typed : wellTyped initial) (run : Reaches initial reachable) : wellTyped reachable :=
  (core${core}_safetyFull typed run).1
end Core$core
LEAN
  mv "$weak/proof" "$proof"
  (cd "$weak/lean" && lake build "Pilot.BackfillCore${core}Soundness")
  if ANDC= sh "$weak/lean/check.sh" > "$tmp/log" 2>&1; then exit 1; fi
  grep "BackfillStatements.lean:.*type mismatch" "$tmp/log"
  grep "@Core$core.core${core}_safety" "$tmp/log"
  if grep 'Kernel replay' "$tmp/log"; then exit 1; fi
done
echo 'Both same-name statement weakenings rejected before replay.'
