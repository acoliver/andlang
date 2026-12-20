#!/usr/bin/env bash
# Run at the research branch root with the pinned commit available. The source tree stays untouched.
set -euo pipefail
lab="$(cd "$(dirname "$0")" && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf -- "$tmp"' EXIT
ccflags=(-std=c11 -w -fno-strict-aliasing -fwrapv -ffp-contract=off)
export ANDLANG_STD_DIR="$PWD/stage0/std"
export ANDLANG_RUNTIME_DIR="$PWD/stage0/runtime"
base=eec3118458c87c2b53bb1294ca446cb07a59037b
test "$(git hash-object compiler/src/oc_live.and)" = e19c137bd46fbbf9e0c4203e668ed15daa847455
test "$(git hash-object bootstrap/andlang.c)" = 20989b06e397e42a1237517ce6a11945c415bbc5
mkdir -p "$tmp/baseline"
cp -R compiler/src compiler/andlang.toml "$tmp/baseline/"
git show "$base:compiler/src/oc_live.and" > "$tmp/baseline/src/oc_live.and"
test "$(git hash-object "$tmp/baseline/src/oc_live.and")" = c859b2b927970461436d1a8eb9b09f2dc30c1df9
mkdir -p "$tmp/candidate"
cp -R compiler/src compiler/andlang.toml "$tmp/candidate/"
cc "${ccflags[@]}" -O1 bootstrap/andlang.c -lm -o "$tmp/seed"
"$tmp/seed" emit-c "$tmp/baseline" -o "$tmp/base.c"
"$tmp/seed" emit-c "$tmp/candidate" -o "$tmp/after.c"
for v in base after; do
    cc "${ccflags[@]}" -O0 "$tmp/$v.c" -lm -o "$tmp/$v"
    "$tmp/$v" check "$tmp/baseline"
    python3 "$lab/probe.py" "$tmp/$v" > "$tmp/$v.probe"
done
"$tmp/after" check "$tmp/candidate"
cmp "$tmp/base.probe" "$tmp/after.probe"
cat "$tmp/base.probe"
python3 "$lab/check_edges.py"
python3 "$lab/compare.py" "$tmp/base" "$tmp/after"
python3 "$lab/time_mir.py" "$tmp/base" "$tmp/after"
if [[ "${1:-}" == --profile || "${1:-}" == --sample ]]; then
    for v in base after; do
        python3 "$lab/profile_c.py" "$tmp/$v.c" "$tmp/p$v.c"
        cc "${ccflags[@]}" -O0 "$tmp/p$v.c" -lm -o "$tmp/p$v"
        if [[ "$1" == --sample ]]; then
            ANDLANG_ROW_DETAIL=1 "$tmp/p$v" oc-census --function end_names,analyse,build_fn,pattern,guard,graph,expr,resolve,validate11,view_part,lower_expr,parse_type,parse_stmt,parse_expr,check_expr,eval,main,field,lower,op_text,emit_op,show,read,finish,lex,dump,loan,top_write,block,call,find,emit_fn,do_call,condition,match_expr,op,emit_method,slice_access,live_in,release_dead,arm "$tmp/baseline" > "$tmp/$v.tsv"
            grep '^OC-FUNCTION' "$tmp/$v.tsv" | cut -f2,4
        else
            time "$tmp/p$v" oc-census --blockers "$tmp/baseline" > "$tmp/$v.tsv"
            grep '^oc-census:' "$tmp/$v.tsv"
        fi
    done
    cmp "$tmp/base.tsv" "$tmp/after.tsv"
fi
