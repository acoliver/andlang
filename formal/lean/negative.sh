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
printf '%s\n' 'import Pilot' 'axiom unrelatedLeak : False' > "$tmp/Probe.lean"
lake env lean -R "$tmp" -o "$tmp/Probe.olean" "$tmp/Probe.lean"
sed 's/module := `Pilot /module := `Probe /' Replay.lean > "$tmp/ProbeReplay.lean"
if lake env sh -c 'LEAN_PATH="$1:$LEAN_PATH" lean --run "$1/ProbeReplay.lean"' sh "$tmp" > "$tmp/log" 2>&1; then exit 1; fi
grep 'local axiom unrelatedLeak' "$tmp/log"
echo 'All four negative controls rejected.'
