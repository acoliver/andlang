#!/bin/sh
set -eu
cd "$(dirname "$0")/../.."
: "${ANDC:?set ANDC to the absolute self-hosted compiler path}"
tmp=$(mktemp -d "${TMPDIR:-/tmp}/andlang-formal.XXXXXXXX")
trap 'rm -rf "$tmp"' EXIT
trap 'exit 1' HUP INT TERM
z3 -version
# Keep solver failure, extra diagnostics, unknown and timeouts visible.
z3 -T:10 formal/z3/bounds.smt2 > "$tmp/bounds"
printf 'sat\nunsat\nsat\nunsat\nsat\n' > "$tmp/expected"
diff -u "$tmp/expected" "$tmp/bounds"
z3 -T:10 formal/z3/withdraw.smt2 > "$tmp/model"
awk 'NR == 1 || NR == 3 || NR == 5 {if ($0 != "sat") exit 1; next}
     NR == 2 {if ($0 != "unsat") exit 1; next}
     NR == 4 || NR == 6 {
        if ($0 !~ /^[(][(]alternative [0-9]+[)][)]$/) exit 1
        gsub(/[)]/, "", $2)
        if ($2 + 0 >= 100 || $2 + 0 == 68 || (NR == 6 && $2 != 70)) exit 1
        print $2
     }
     END {if (NR != 6) exit 1}' "$tmp/model" > "$tmp/alternatives"
src=formal/cases/adequacy/withdraw.and
# Only change the first (charged) clause. Leave the waived implementation alone.
awk '!done && /^    ensures result >= 0 && result < balance$/ {
  print "    ensures result == balance - withdrawal - fee"; done=1; next
} {print} END {if (!done) exit 1}' "$src" > "$tmp/strict.and"
replay() {
  "$ANDC" interp --contracts=all --error-format=short --observe charged \
    --alternative "$alt" -o "$tmp/$2-$trial.json" "$1" > "$tmp/$2.out"
  # Pin the full v1 observation including the function, inputs and both outcomes.
  printf '%s\n' "{\"schema\":\"andlang-observed-calls-v1\",\"function\":\"charged\",\"owner\":\"u0:$2:charged\",\"calls\":[{\"args\":[100,30,2],\"requires_passed\":true,\"result\":68,\"alternative\":$alt,\"ensures\":[{\"index\":0,\"actual\":true,\"alternative\":$3}],\"weak\":$3}]}" > "$tmp/expected"
  diff -u "$tmp/expected" "$tmp/$2-$trial.json"
}
trial=0
while read -r alt; do
  trial=$((trial+1))
  replay "$src" withdraw true
  replay "$tmp/strict.and" strict false
  echo "Replayed 68 and $alt. Only the weak postcondition accepted both."
done < "$tmp/alternatives"
