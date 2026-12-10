# Observed scalar calls

This is the first slice of [D030 decision 5](contract-pilot.md#5-a-witness-is-an-observed-call). In the self-hosted compiler, from the repository root:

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
or `bool` parameters and return, at least one `ensures`, and no inline
fallback checks. Ensures replay permits only the local `i64`/`bool` core
fragment (scalar literals, local copies, comparisons, boolean branching,
and checked `i64` arithmetic). Alternatives are decimal `i64` values
(optional leading minus) or `true`/`false`. All contracts must be enabled;
pass `--contracts=all` explicitly if using `--release`. Methods and aggregate values are outside scalar v1. `old`, inherited
clauses and calls within ensures are not admitted.

Publication requires a normal successful return from `main` and complete
checks for at least one target call. Guest failures and refusals retain their
usual status and diagnostics; even a guest `exit(0)` does not publish. If
an alternate check encounters an arithmetic panic, the guest has already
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

This second slice uses the same CLI with a unique method IR name. It admits
only a non-generic shared receiver passed by value, one direct `str` field
read by its linked ensures, and by-value `bool`, `i64`, `u8`, or `usize`
arguments. The result is still `bool` or `i64`. Checked place descriptors,
not owner spelling or source text, identify the field and the scalar
captures. Calls, `old`, arbitrary aggregate and heap reads, and `bytes_at`
are not part of this fragment. `ByteAt` stays in the original guarded control
flow, and a panic in alternate evaluation refuses the whole report.

Projected reports use `andlang-observed-projected-calls-v1`. `arguments`
lists ABI positions and types, identifying the receiver entry as a field
projection (not a full receiver). In each call, `args` follows that layout:
the projection is a text-table index, `u8` and `usize` use decimal strings,
and the original scalar encodings are unchanged. `texts` holds exact bytes
as lowercase hex, once per distinct captured text. Entry metadata describes
entry values; actual predicate outcomes and alternate replay use the values
loaded at check time. Replay substitutes only the descriptor for `result`.
The scalar v1 schema, publication rules, and exit statuses do not change.

The compiler's `lex` and `parse` commands return normally on success;
nonzero statuses still exit explicitly. This allows an interpreted `lex`
run to publish without treating an arbitrary guest `exit(0)` as a return.

```sh
printf '/**/ /' > "$scratch/lex.and"
andc interp --error-format=short --observe Lexer.byte_is --alternative false -o "$scratch/lex.json" \
  compiler -- lex "$scratch/lex.and"
```

Pass a Rust stage0 binary as the second argument to `tools/test_observed_calls.py`
to check real compiler lex output and projected evidence against stage0.
