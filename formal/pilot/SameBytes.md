# Generated Core: `same_bytes` first edge and full recursion

`SameBytesCore.v` is generated from the **full** `u0:lexer:same_bytes` in the
self-hosted `andlang core compiler` dump: all 15 blocks, including the inline
`requires.0`, its failure block, and the continuation after the recursive
call. The fresh export at `bee36b39` adds a goal, not a change to the reflected
body used by the first-edge proof. `ByteIsCore.v` and its goals are unchanged.

## Statements and scope

Both theorems quantify over `checks` (both values of `contracts_on.2`) and
`(s, i, p, k)` satisfying:

- `entry_wf`: immutable byte lists `s` and `p` (each element `< 256`), with
  their lengths and both indices representable as unsigned 64-bit integers;
- `requires`: `k <= length p`, `i <= length s`, and
  `length p <= length s - i`.

`same_bytes_boundary : u0_lexer_same_bytes_boundary` is unchanged. For every
fuel it times out, returns `true` at the end of the pattern, returns `false`
on a mismatch, or cuts at the first self-call on an equal byte. Fuel of at
least 15 rules out timeout. At the edge the actual operands are `s, i, p, S k`;
the new entry is well formed, satisfies requires, and strictly decreases
`length p - k`. The cut does not enter the callee or write its result.

`same_bytes_full : u0_lexer_same_bytes_full` (`SameBytesFullProof.v`) proves:

1. At **every** fuel, `full_run` either returns `Stopped Timeout` or returns
   `Returned (suffix_bit s i p k)`. No fault or cut outcome is possible.
2. At **every** fuel `>= 15 * (1 + (length p - k))`, it returns that bit.
3. For any returned bit `b`, `b = true` iff
   `firstn (length p - k) (skipn (i + k) s) = skipn k p`.

This compares exactly the remaining bytes in the source window against the
remaining pattern. It includes the empty pattern, an empty remainder at
`k = length p`, nonzero `i` and `k`, and mismatches at any remaining position.
Bytes are not decoded; no UTF-8 alignment premise is used.

`Fragment.v` uses one block/operation evaluator for `byte_is`, the first-edge
cut, and full execution. In full mode the call reads the actual Core operand
values, binds the callee parameter slots in a fresh frame with an empty value
bank, and executes the same code at its entry. A stop propagates without
writing; a boolean return is written to the actual destination in the caller's
value bank. Execution resumes at the next operation and then takes the actual
terminator and successor blocks. The full proof reduces those generated
operations, including the post-call stores, loads and return, and uses
induction on `length p - k` for the callee result. The suffix spec is a list
equality test, not an evaluator or a call implementation.

Fuel is modeled evaluation depth, not dynamic instruction count. Each block
consumes one unit; a call and the caller's successor each have access to the
remaining depth, with no claim about runtime stack size, machine steps, or a
tight bound. The sufficient bound allows up to one 15-block allowance per
frame, including the final empty suffix. Arithmetic is on naturals with
representability checked against binary `N` limit `2^64`; addition checks
its result, and subtraction also checks unsigned underflow. No claim is made
for invalid inputs, other target widths, `bytes_at`, or any source-to-Core,
interpreter, or backend correctness relation.

## Reflection and verification

The exporter checks the owner, header, selected clause and absence of a
predicate link; instruction and terminator syntax; frame bounds and definite
initialization/types on both arms and at joins; block targets and acyclic
connected CFG; and check-site owner, location and rule. It resolves the actual
self-call target and each literal's unique `usize` table row and range. It does
not fix the literal payload, the operand wiring, or the return continuation.
The dump omits ABI types and the failure side, so the selected signature and
requires identity, textual reflection, and interpretation of fragment steps
are trusted interfaces. The printed clause text is provenance, not proof;
the evaluator runs the emitted check blocks. No compiler CLI or observer
changed.

The normal compiler test regenerates and checks both entire artifacts using
one stage1 build; checking `SameBytesCore.v` now checks **both generated
goals** as well as the body. `make -C formal check` replays the previous and
new proofs, checks that their assumptions are closed under the global context,
and runs independent `rocq check`.

From the repository root (Rocq 9.3, Python 3, Cargo/C toolchain):

```sh
cargo test --test contract_pilot
cargo test --test interpreter scalar_clauses::compiler_byte_is_links_its_own_postcondition -- --exact
make -C formal check
cargo fmt --check
cargo clippy --all-targets -- -D warnings
cargo test --test size_limits
git diff --check
```

For the standalone controls, run with compiler sources matching local `HEAD`
(`bee36b39` for this evidence):

```sh
set -eu
r=$(mktemp -d)
printf 'receipts: %s\n' "$r"
cargo build --bin andlang > "$r/build.log" 2>&1
ANDLANG_CACHE_DIR="$r/build-cache" target/debug/andlang build --release \
  --error-format=short compiler -o "$r/andlang" >> "$r/build.log" 2>&1
sh -n formal/pilot/check_same_bytes.sh
sh formal/pilot/check_same_bytes.sh "$r/andlang" "$r/continuation" > "$r/continuation.log" 2>&1
cat "$r/continuation.log"
cat "$r/continuation/continuation.diff"
```

The script first checks the fresh positive artifact, rejects a stale copy
missing the new goal, and runs the dump controls. These reject wrong targets,
extra or ill-typed operands, missing, wrong-type or nonrepresentable literals,
and missing sites; a changed well-typed literal is reflected. It replays the
positive proofs and witnesses in scratch before lowering a source mutant with
the same stage1 but a separate package and fresh cache. The mutant negates the
recursive call's **returned bool**. Fresh reflection inserts a `Not` after
`CallSelf`, and the subsequent store uses that result. The mutant fails
freshness against the positive artifact. `--check` returns 1 for stale bytes,
2 for an unsupported shape or export error.

With `s = [88;33;47;90;93]`, `p = [89;47;91]`, `i = k = 1`, both exports
first compare `47` with `47` and expose exactly `AtSelfCall s 1 p 2` at the
cut. The deeper call returns `false` (`90` vs `91`) in both; the original
returns `false` and the mutant returns `true` at fuel 60, for both check
settings. The kernel checks the witness and `continuation_mutant_not_full`,
a refutation of the mutant's generated full goal, not just a tactic failure.
The universal `same_bytes_boundary` theorem also replays on the mutant.
Neither Core body is hand-transcribed and the mutant is lowered, not run as
a native program. The scratch directory retains the dumps, generated Rocq
files, diff, witness sources and compiled proofs.

The [earlier first-edge control](https://github.com/acoliver/andlang/blob/bee36b39/formal/pilot/SameBytes.md)
instead passes `k` rather than `k + 1`: it refutes strict decrease before
there is any callee return to examine.
