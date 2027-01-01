#!/bin/sh
# Optional independent calculation over the same ownership fixtures.
set -eu
cd "$(dirname "$0")"
dir=$PWD
tmp=$(mktemp -d "${TMPDIR:-/tmp}/andlang-formal.XXXXXXXX")
trap 'rm -rf "$tmp"' EXIT
trap 'exit 1' HUP INT TERM
lake build Pilot.Move
cat > "$tmp/Projection.v" <<'ROC'
From Stdlib Require Import List.
From Core0 Require Import Syntax GraphCheck GraphIndex.
Import ListNotations.
Set Printing Width 1000000.
Set Printing Depth 1000000.
Definition ready (r : row8) := let '(pc, fs, _, _) := r in (pc, map ready_treeb fs).
ROC
set --
for file in $(grep '^theories/Og.*\.v$' ../_CoqProject); do
  case "$file" in
    theories/OgRuns.v|theories/OgNoTable.v|theories/OgNoTableAssumptions.v|theories/OgRejected.v|theories/OgViewConflict.v|theories/OgViewConflictAssumptions.v) continue ;;
  esac
  name=$(basename "$file" .v)
  printf 'From Core0 Require %s.\nEval vm_compute in map ready (List.concat %s.evidence ++ %s.main_rows).\n' "$name" "$name" "$name" >> "$tmp/Projection.v"
  set -- "$@" "../$file"
done
lake env lean --run Cross.lean "$@" > "$tmp/lean"
(cd "$tmp" && rocq compile -q -Q "$dir/../theories" Core0 Projection.v) > "$tmp/log"
sed -n 's/^ *=[ ]*//p' "$tmp/log" > "$tmp/rocq"
test "$(wc -l < "$tmp/rocq")" -eq "$#"
diff -u "$tmp/rocq" "$tmp/lean"
echo "All PC and slot readiness sequences agree."
