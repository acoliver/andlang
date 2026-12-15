#!/bin/sh
# Emit two self-contained pairs with immutable statements and no solutions
# to their own target. The reference proofs act as positive controls.
set -eu
case "${1:-}" in /*) dest=$1 ;; *) echo "Supply a new absolute directory" >&2; exit 2;; esac
cd "$(dirname "$0")"
mkdir "$dest"
cp lean-toolchain "$dest/"
for task in path_overlap_prefix overlaps_prefix; do
  # Stop at the end of the named statement, including any earlier lemmas.
  awk -v target="$task" '
    $1=="Lemma" && $2==target { found=1 }
    found && /^Proof\./ { exit }
    {print}
  ' ../theories/Syntax.v > "$dest/$task.v.in"
  awk -v target="$task" '
    $1=="Lemma" && $2==target { found=1 }
    {print}
    found && /^Qed\./ {exit}
  ' ../theories/Syntax.v > "$dest/$task.v"
  for ext in lean.in lean; do
    sed '/^end Pilot.Ownership/d' Pilot/Loans.lean > "$dest/$task.$ext"
    awk -v target="$task" -v ext="$ext" '
      /^def isPart / { start=1 }
      $1=="theorem" && $2==target { found=1 }
      found && /^$/ {exit}
      start {print}
      found && ext=="lean.in" && /:= by$/ {exit}
    ' Pilot/Ownership.lean >> "$dest/$task.$ext"
    if [ "$ext" = lean ]; then echo 'end Pilot.Ownership' >> "$dest/$task.$ext"; fi
  done
  grep -q "^Lemma $task " "$dest/$task.v.in"
  grep -q "^theorem $task " "$dest/$task.lean.in"
  (cd "$dest"; rocq compile -q "$task.v"; lean -DwarningAsError=true "$task.lean")
done
echo 'Reference solutions passed. Give only one .in file per isolated trial.'
