# Maturity programs

Programs that show the language can express real work. Each lives in
`tests/maturity/<name>/` with `main.and` (whose header comments give the
expected stdout, stderr and exit code, as in the conformance suite), an
optional `expected.out`, and, where marked
**bench**, equivalent C and Rust implementations used by the performance
suite. Package programs instead put their headers in `src/main.and` and are
run by passing the package directory to `andlang run`.

✓ marks programs that pass today.

| Program | Milestone | What it exercises | Bench |
|---|---|---|---|
| `hello` ✓ | v0.01 | printing | |
| `exit_code` ✓ | v0.02 | process exit, arithmetic | |
| `arith_table` ✓ | v0.02 | integer types, interpolation | |
| `overflow_panics` ✓ | v0.02 | checked arithmetic, panic exit 101 | |
| `fib` ✓ | v0.03 | recursion, calls | yes |
| `factorial` ✓ | v0.03 | loops, overflow-checked multiply | |
| `fizzbuzz` ✓ | v0.03 | control flow, modulo | |
| `count_primes` ✓ | v0.03 | nested loops, trial division | yes |
| `collatz` ✓ | v0.03 | while loops | |
| `gcd_lcm` ✓ | v0.03 | functions | |
| `ackermann` ✓ | v0.03 | deep recursion | yes |
| `vectors` ✓ | v0.04 | copy structs, methods | |
| `bank_account` ✓ | v0.04 | move structs, `mut self`; contracts (`requires`, `ensures`, `old`, `result`) since v0.08 | |
| `nbody` ✓ | v0.04 | floats, structs | yes |
| `calculator` ✓ | v0.05 | enums, match, tokenizing | |
| `traffic_light` ✓ | v0.05 | state machines | |
| `safe_divide` ✓ | v0.05 | Option, Result, `?` | |
| `reverse_words` ✓ | v0.06 | str, String, slices | |
| `caesar_cipher` ✓ | v0.06 | chars, bytes | |
| `primes_sieve` ✓ | v0.06 | arrays, indexing | yes |
| `binary_trees` ✓ | v0.06 | Box, allocation, drop | yes |
| `mandelbrot` ✓ | v0.06 | floats, `String`, PBM output | yes |
| `fannkuch_redux` ✓ | v0.06 | arrays, permutations | yes |
| `generic_sort` ✓ | v0.07 | generics, traits, slices | yes (twins pending) |
| `word_frequency` ✓ | v0.07 | Map, String, sorting | yes (twins pending) |
| `graph_bfs` ✓ | v0.07 | arenas, handles, List | |
| `json_value` ✓ | v0.07 | recursive enums, parsing, printing | |
| `spectral_norm` ✓ | v0.07 | floats, slices, calls | yes |
| `k_nucleotide` ✓ | v0.07 | Map-heavy | yes |
| `wc` ✓ | v0.08 | fs, args, two-module package, missing-file error | |
| `grep_lite` ✓ | v0.08 | fs, args, option parsing, exit statuses 0/1/2 (matches `grep -F` on its fixtures) | |
| `brainfuck` ✓ | v0.08 | interpreter dispatch, all eight instructions, nested-loop byte-cell multiplication | yes |
| `json_parse` ✓ | v0.08 | two-module package, strict parser (UTF-8, `\u` surrogates, depth limit), byte-offset errors; output matches Python `json` and C/Rust twins | yes (the C twin allocates per node and is not tuned) |
| `call_c` ✓ | v0.08 | libm via `@link("m")`, libc `qsort`/`bsearch` with `extern "C" fn` comparators, `@repr(C)` structs by value and by pointer; output matches C and Rust twins | yes (1.08× C: time is spent in libc `qsort`) |
| `binary_search` ✓ | v0.08 | contracts: sortedness `requires`, `ensures` over `Option` results, `lower_bound`, `isqrt` | |
| `multi_module` ✓ | v0.08 | three modules, package visibility, aliased path dependency | |
| `lox_interpreter` ✓ | v0.09 | a full tree-walking interpreter (scanner, parser, resolver, classes, closures; arenas for environments and objects): passes all 239 tests of the Crafting Interpreters suite that the book runs for jlox (`stage0/tests/lox.rs`) | yes (`fib(27)`: 0.23 s; the method-call benchmarks are slow because bound methods allocate environments that are never freed) |
| `andlang_lexer` ✓ | v0.09 | the compiler's lexer in Andlang: token dump identical to `andlang lex` on all 1,388 UTF-8 sources in `tests/` and `std/` (`stage0/tests/andlang_lexer.rs`), including lexical errors | yes (0.21 s for all 1,388 files, release build) |
| `andlang_compiler` | v0.1 | the compiler itself | yes (self-build time) |

## Brainfuck benchmark criterion

`brainfuck` interprets the same nested-loop multiplication program for 256
fixed, deterministic operand pairs. Its source exercises `>`, `<`, `+`, `-`,
`.`, `,`, `[` and `]`; the nested loops use byte-cell wraparound. The
criterion is matching `expected.out` byte-for-byte across Andlang, C, Rust,
and Rust with overflow checks. `tools/bench.py brainfuck` enforces this
before timing; v0.08 records performance without a separate runtime threshold.

Rosetta Code tasks are a source of additional programs once the core is in
place; any task added must have a deterministic expected output.
