#!/bin/sh
# acoliver/andlang#112. Shell drives the CLI and checks the emitted C program;
# source fixtures alone cannot exercise repeatable CLI arguments.
# Usage: sh /absolute/path/to/tests/package-dir.sh /absolute/path/to/andlang
set -eu

fail() {
    printf '%s\n' "$*" >&2
    exit 1
}

[ "$#" -eq 1 ] || fail "usage: $0 /absolute/path/to/andlang"
compiler=$1
case "$compiler" in /*) ;; *) fail 'Use an absolute path to the compiler';; esac
[ -f "$compiler" ] && [ -x "$compiler" ] || fail "Not an executable file: $compiler"

repo=$(CDPATH='' cd "${0%/*}/.." && pwd -P)
work=$(mktemp -d /tmp/andlang-package-dir.XXXXXX)
printf 'Scratch directory: %s\n' "$work"
cd "$work"
export ANDLANG_STD_DIR="$repo/stage0/std"
export ANDLANG_RUNTIME_DIR="$repo/stage0/runtime"
export ANDLANG_CACHE_DIR="$work/cache"

stdout=$work/stdout
stderr=$work/stderr

expect_status() (
    expected=$1
    label=$2
    shift 2
    status=0
    "$@" > "$stdout" 2> "$stderr" || status=$?
    case "$expected" in
        ok) [ "$status" -eq 0 ] && exit 0 ;;
        rejected) [ "$status" -gt 0 ] && [ "$status" -lt 126 ] && exit 0 ;;
    esac
    tail -n 20 "$stderr" >&2
    fail "$label: expected $expected, got exit $status (output in $stdout)"
)

reject() (
    label=$1
    shift
    for cmd in check emit-c test; do
        expect_status rejected "$cmd: $label" "$compiler" "$cmd" "$@"
    done
)

reject_with() (
    label=$1
    diagnostic=$2
    shift 2
    for cmd in check emit-c test; do
        expect_status rejected "$cmd: $label" "$compiler" "$cmd" "$@"
        if ! grep -Fq -- "$diagnostic" "$stderr"; then
            tail -n 20 "$stderr" >&2
            fail "$cmd: $label: expected diagnostic containing $diagnostic"
        fi
    done
)

exercise() (
    label=$1
    shift
    expect_status ok "check: $label" "$compiler" check "$@"
    expect_status ok "emit-c: $label" "$compiler" emit-c "$@"
    mv "$stdout" "$work/probe.c"
    expect_status ok "compile emitted C: $label" cc -std=c11 -w "$work/probe.c" -o "$work/probe" -lm
    expect_status ok "run emitted C: $label" "$work/probe"
    cmp -s "$work/expected" "$stdout" || fail "emit-c: $label: unexpected program output (see $stdout)"
    expect_status ok "test: $label" "$compiler" test "$@"
    grep -Fxq 'test mapped_packages ... ok' "$stdout" || fail "test: $label: mapped_packages did not pass (see $stdout)"
)

write_manifest() {
    mkdir -p "$1/src"
    {
        printf '[package]\nname = "%s"\nversion = "0.1.0"\nedition = "2027"\n' "$2"
        shift 2
        if [ "$#" -gt 0 ]; then
            printf '\n[dependencies]\n'
            printf '%s\n' "$@"
        fi
    } > "$1/andlang.toml"
}

write_leaf() {
    write_manifest "$1" "$2"
    printf 'pub fn %s() -> i32 { %s }\n' "$3" "$4" > "$1/src/lib.and"
}

app=$work/app
tables_dir=$work/table-data
offsets_dir=$work/offset-data
tables_dep='tables = { provider = "generate", path = "gen/tables" }'
write_manifest "$app" mapped_probe "$tables_dep" 'offsets = { provider = "generate", path = "gen/offsets" }'
cat > "$app/src/main.and" <<'AND'
import tables
import offsets

fn main() {
    println("{tables.table_value()} {offsets.offset_value()}")
}

@test
fn mapped_packages() {
    assert_eq(tables.table_value(), 11)
    assert_eq(offsets.offset_value(), 31)
}
AND
printf '11 31\n' > "$work/expected"
write_leaf "$tables_dir" generated_tables table_value 11
write_leaf "$offsets_dir" generated_offsets offset_value 31

# A usable package at the generator path would let an implicit path lookup pass.
write_leaf "$app/gen/tables" generator_decoy table_value 11

exercise 'flags before package' --package-dir "tables=$tables_dir" --package-dir "offsets=$offsets_dir" "$app"
exercise 'flags after package, aliases reversed' "$app" --package-dir "offsets=$offsets_dir" --package-dir "tables=$tables_dir"
# A package-root-relative lookup would find this usable but incorrect leaf.
write_leaf "$app/table-data" wrong_tables table_value 99
exercise 'relative mappings are based on cwd' "$app" --package-dir 'tables=./table-data' --package-dir 'offsets=offset-data'
equals_dir=$work/table=data=v2
write_leaf "$equals_dir" generated_tables table_value 11
exercise 'mapping paths can contain equals signs' "$app" --package-dir 'tables=table=data=v2' --package-dir "offsets=$offsets_dir"
reject 'missing cwd-relative output must not use a package-root path' "$app" \
    --package-dir 'tables=gen/tables' --package-dir "offsets=$offsets_dir"

moved=$work/moved-table-data
mv "$tables_dir" "$moved"
exercise 'same leaf at a new path' --package-dir "tables=$moved" "$app" --package-dir "offsets=$offsets_dir"
reject 'missing mapped output must not use the generator directory' "$app" \
    --package-dir "tables=$tables_dir" --package-dir "offsets=$offsets_dir"
reject_with 'missing mapping for tables' 'mapping for generate dependency' "$app" --package-dir "offsets=$offsets_dir"
reject_with 'duplicate tables mapping' 'duplicate' "$app" --package-dir "offsets=$offsets_dir" \
    --package-dir "tables=$moved" --package-dir "tables=$moved"
reject_with 'unknown alias' 'unlisted' "$app" --package-dir "tables=$moved" --package-dir "offsets=$offsets_dir" \
    --package-dir "unlisted=$app/gen/tables"
for invalid in 'tables' '=table-data' 'tables='; do
    reject_with "invalid mapping: $invalid" 'ALIAS=DIR' "$app" --package-dir "$invalid"
done
reject_with 'missing mapping argument' 'ALIAS=DIR' "$app" --package-dir

# An otherwise usable library is not a valid generated output if it has
# dependencies, even if those dependencies are not imported by its source.
nonleaf=$work/nonleaf
write_leaf "$nonleaf" nonleaf table_value 11
write_manifest "$nonleaf" nonleaf 'extra = { path = "../moved-table-data" }'
reject_with 'non-leaf generated output' 'leaf package' "$app" \
    --package-dir "tables=$nonleaf" --package-dir "offsets=$offsets_dir"

bad_manifest=$work/bad-manifest
write_manifest "$bad_manifest" bad_manifest 'tables = { provider = "generate" }'
cp "$app/src/main.and" "$bad_manifest/src/main.and"
reject_with 'generate dependency without a path' "a generate dependency needs \`path\`" "$bad_manifest" \
    --package-dir "tables=$moved"
write_manifest "$bad_manifest" bad_manifest 'tables = { path = "gen/tables", import = [], provider = "generate" }'
reject_with 'generate dependency with an extra key' "a generate dependency takes \`provider\` and \`path\`" "$bad_manifest" \
    --package-dir "tables=$moved"

# The same probe works with ordinary paths and no mappings. Cargo still
# belongs to the build driver, even when its path contains an Andlang package.
compat=$work/compat
cargo_dep='glue = { provider = "cargo", path = "rust/glue" }'
write_manifest "$compat" compatibility_probe 'tables = { path = "../app/gen/tables" }' \
    'offsets = { path = "../offset-data" }' "$cargo_dep" \
    'search = { provider = "cargo", package = "memchr", version = "2", import = ["memchr"] }'
cp "$app/src/main.and" "$compat/src/main.and"
write_leaf "$compat/rust/glue" cargo_decoy table_value 11
exercise 'ordinary paths and Cargo providers without mappings' "$compat"
reject_with 'ordinary path dependency override' 'generate dependency' "$compat" --package-dir "tables=$moved"
reject_with 'Cargo path dependency override' 'generate dependency' "$compat" --package-dir "glue=$moved"
reject_with 'Cargo registry dependency override' 'generate dependency' "$compat" --package-dir "search=$moved"

cargo_import=$work/cargo-import
write_manifest "$cargo_import" cargo_import 'glue = { provider = "cargo", path = "../compat/rust/glue" }'
cat > "$cargo_import/src/main.and" <<'AND'
import glue

fn main() {
    println("{glue.table_value()}")
}
AND
reject 'Cargo alias remains non-importable' "$cargo_import"

# The root and bridge both spell the alias "tables". The ordinary path
# control passes; replacing only the bridge's dependency with a generate
# provider must fail even with a valid root mapping for that name.
transitive=$work/transitive
bridge=$transitive/bridge
write_manifest "$transitive" transitive_probe "$tables_dep" 'offsets = { path = "bridge" }'
cp "$app/src/main.and" "$transitive/src/main.and"
write_manifest "$bridge" bridge 'tables = { path = "gen/tables" }'
write_leaf "$bridge/gen/tables" bridge_tables table_value 11
cat > "$bridge/src/lib.and" <<'AND'
import tables

pub fn offset_value() -> i32 { tables.table_value() + 20 }
AND
exercise 'transitive ordinary path control' "$transitive" --package-dir "tables=$moved"
write_manifest "$bridge" bridge "$tables_dep"
reject_with 'transitive generate with a matching root alias' 'transitive generate dependencies' \
    "$transitive" --package-dir "tables=$moved"

# Leave fixtures and logs on failure. On success remove only this run's scratch.
cd /
rm -rf -- "$work"
printf '%s\n' 'package-dir CLI tests passed'
