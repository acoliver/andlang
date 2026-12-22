# Angle migration rehearsal at `67ef609d`

The [preview](angle-package-preview.md) converted all 249 compiler sources
and all 13 loaded std files in scratch. The remaining work after Gate 7
includes fixtures and documentation that cannot be checked as programs.
The [version switch](angle-brackets.md) still waits for the stage0 freeze.

## How to repeat the checks

Build a compiler from this revision in the repository root.

```sh
work=$(mktemp -d) || exit 1
cargo build --release
ANDLANG_CACHE_DIR="$work/cache" ./target/release/andlang build --release compiler -o "$work/stage1"
"$work/stage1" fmt --to-angle compiler src/main.and > "$work/main.and"
"$work/stage1" fmt --to-angle compiler std/prelude.and > "$work/prelude.and"
ANDLANG_TEST_STAGE1="$work/stage1" cargo test --test angle_package --test angle_rewrite --test std_language_version
```

Read every source from the original package. Write successful previews to a
separate directory, then set `language-version = "v0.2"` in `[package]`
in the copy. Writing back to the input mixes notations and can make the
next preview fail. Check each package and dependency in its own context.
For standalone files use `fmt --to-angle FILE`, then compare `check` and
`check --test` with and without `--language-version=v0.2` on the converted
and original files respectively.

## Coverage

| Inputs | Successful previews | Other results |
|---|---:|---:|
| Standalone files in `tests/` | 615 | 932 |
| Package sources in `tests/` | 34 | 19 |
| Compiler sources | 249 | 0 |
| Loaded standard library sources | 13 | 0 |
| Andlang sources in `tools/` | 5 | 3 |
| Prepared documentation blocks | 5 | 68 |

All 615 standalone test previews and five tool previews preserved exit
statuses and diagnostic codes in both configurations. There was no separate
`examples/` tree. The documentation count uses the fragments prepared by
`tools/check_doc_examples.py` for parsing. Even the five successful previews
do not establish that the original snippets run.

Of 29 packages under `compiler/` and `tests/`, 18 converted in full and
passed both checks. Fifteen had byte-identical `ir` output. In the other
three, only `@start:end` source offsets outside quoted strings differed:
48,661 lines in `compiler/`, 2,446 in `tests/maturity/andlang_lexer` and
3,603 in `tests/maturity/lox_interpreter`. Formatting can move tokens even
though the old and new delimiters have equal widths.

## Cases to handle separately after the freeze

* Preserve the intended diagnostics of negative fixtures. The preview
  refused 921 standalone `compile_fail` files and 18 files in ten negative
  packages. `loop/body_not_unit.and` has a `// until: v0.1` boundary.
* `tests/run/cfg/cfg_items.and`, `tests/run/test/not_in_run.and` and the
  `tests/run/test/dependency_tests/dep` package fail only in test mode.
  Keep those cases intact. Handle `tests/lib` as fragments and `tests/fmt`
  as input/output pairs. Check the documentation examples with the updated
  grammar rather than substituting wrapped fragments into the prose.
* `tools/one_crate/policy.and` is a library. `tools/test_reports/escaping.and`
  and `tools/test_reports/refusal.and` are test fixtures. None has `main`.
* Update `tools/gen_prelude.py` and regenerate `primitives.and`, `tuple_cmp.and`
  and `tuple_clone_fmt_hash.and`. Set the std marker only after the entire
  loaded library uses angles. The seed-only `arena.and` was outside the run.
