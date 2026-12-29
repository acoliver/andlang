# Observed calls

This implements the call evidence of [D030 decision 5](contract-pilot.md#5-a-witness-is-an-observed-call). In the self-hosted compiler, from the repository root:

```sh
scratch=$(mktemp -d)
andc interp --error-format=short --observe charged --alternative 70 -o "$scratch/calls.json" \
  formal/cases/adequacy/withdraw.and
cat "$scratch/calls.json"
```

The guest still prints its ordinary output. Evidence is a JSON object with
`schema: "andlang-observed-calls-v1"`, `function` (the selected IR name),
`owner` (its core declaration identity), and `calls` (in return order).
For this invocation its one call is:

```json
{
  "args": [100, 30, 2],
  "requires_passed": true,
  "result": 68,
  "alternative": 70,
  "ensures": [{"index": 0, "actual": true, "alternative": true}],
  "weak": true
}
```

Arguments are in ABI order. Integers are JSON numbers; consumers must
preserve all signed 64 bits. Each `index` is the source ordinal of the
`ensures` in the named declaration. `requires_passed` follows from checked
execution returning normally, not from a separate evaluation. `actual`
is the boolean returned by the guest's real predicate call. Alternate
checks use the very same specialized core functions, in scratch frames,
with the values loaded for the real checks. Only the predicate argument
mapped from the checker's result slot is replaced, if the clause reads it.
Omit `--alternative` for actual-only records (`alternative: null` at both
levels, `weak: false`). With an alternative, `weak` requires a different
result and every check passing on both values. `weak: false` is not a
proof of determination.

The target must be a unique non-generic free function with by-value `i64`
or `bool` shared parameters and return, at least one `ensures`, and no inline
fallback checks. Ensures replay permits only the local `i64`/`bool` core
fragment (scalar literals, local copies, comparisons, boolean branching,
and checked `i64` arithmetic). Alternatives are decimal `i64` values
(optional leading minus) or `true`/`false`. All contracts must be enabled;
pass `--contracts=all` explicitly if using `--release`. Methods and aggregate values are outside scalar v1. `old`, inherited
clauses and calls within a scalar ensures are not admitted.

Publication requires a normal successful return from `main` and complete
checks for at least one target call. Guest failures and refusals retain their
usual status and diagnostics; even a guest `exit(0)` does not publish. If
an alternate check encounters a checked-arithmetic or text bounds failure,
or a callee precondition fails, the guest has already
finished, and the entire observation is refused. Observer-specific errors
use status 4 and an `observation error:` diagnostic; malformed command lines
use the ordinary usage diagnostic. Evidence is buffered in memory and
published whole, without replacement, to a new path in an existing
directory on a filesystem that supports POSIX hard links. The caller
should choose a fresh path per invocation and require both status 0 and
its evidence file. The file is not a source hash or a proof artifact.

Run `python3 tools/test_observed_calls.py /path/to/andc` for the focused
controls. They compare normal and observed guest output and include the
weak withdrawal, an exact contract returning 68 that rejects 70, and an
inline `old` fallback that runs normally without observation but cannot
produce evidence.

## Projected method calls

Projected observation uses the same CLI with a unique method IR name. It admits
only a non-generic shared receiver passed by value, one direct `str` field
read by its linked ensures, and shared by-value `bool`, `i64`, `u8`, `usize`, or `str`
parameters. `mut`, `take`, and by-address parameters are refused. The result is still `bool` or `i64`. Checked place descriptors,
not owner spelling or source text, identify the field and the parameter
captures. `Lexer.bytes_at` is supported. In its target `requires`, inline
call-free scalar and text operations on parameters are allowed in addition
to already extracted scalar checks. Target `requires` are checked by the
real run, never replayed with the alternative.

A projected ensures may directly call a non-generic `pure` free function
returning `bool` with shared by-value parameters of these same types. The
observer checks all of its specialized Core blocks and follows direct call
edges transitively, visiting each function once. The fragment adds scalar
`u8`/`usize` operations and `str` length and byte access to the scalar
fragment, and permits a callee's `contracts_on` and failure of its own
inline precondition. Execution uses the original call and control flow,
including recursive calls. Guest and replay both recurse on the native
interpreter stack; there is no interpreter depth limit or fuel budget and
no termination guarantee. Generic, impure, method and indirect calls,
integer-returning callees, calls to extracted clause helpers, `old`, dynamic
places, and operations outside the isolated fragment are not admitted.

Projected reports without text parameters use
`andlang-observed-projected-calls-v1`. `arguments`
lists ABI positions and types, identifying the receiver entry as a field
projection (not a full receiver). In each call, `args` follows that layout:
the projection is a text-table index, `u8` and `usize` use decimal strings,
and the original scalar encodings are unchanged. `texts` holds exact bytes
as lowercase hex, once per distinct captured text. Entry metadata describes
entry values; actual predicate outcomes and alternate replay use the values
loaded at check time. Replay substitutes only the descriptor for `result`.
A projected report with a `str` parameter uses
`andlang-observed-projected-calls-v2`: each such parameter adds an entry
`{"abi": 2, "kind": "text_parameter", "type": "str"}` (with its own ABI
position). Its `args` value is a numeric index into the same `texts` table
as the receiver projection, never an address. The two v1 formats,
publication rules, and exit statuses do not change.

The compiler's `lex` and `parse` commands return normally on success;
nonzero statuses still exit explicitly. This allows an interpreted `lex`
run to publish without treating an arbitrary guest `exit(0)` as a return.

```sh
printf '/**/ /' > "$scratch/lex.and"
andc interp --error-format=short --observe Lexer.byte_is --alternative false -o "$scratch/lex.json" \
  compiler -- lex "$scratch/lex.and"
```

For `Lexer.bytes_at`, use `printf '%s' 'r#"a"#' > "$scratch/raw.and"` and
observe `Lexer.bytes_at` instead. The raw-string lexer tries the closing
text `"#` at offsets 3 (no match) and 4 (match). With either boolean
alternative, the real postcondition rejects a different result. The test
copies the compiler package to scratch and changes only this postcondition
to require a match when the result is true. At offset 4, that change admits
both results and the interpreter reports `weak: true` with alternative
`false`. The nonmatch at offset 3 still rejects alternative `true`.

`tools/test_observed_calls.py` checks the published JSON for both contracts.
Pass a Rust stage0 binary as its second argument to also check token-output
parity with stage0. `--only-bytes-at` and `--skip-bytes-at` select or omit
this replay, which interprets the whole compiler several times; the test
suite runs the two parts in different test binaries.
