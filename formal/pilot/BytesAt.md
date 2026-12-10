# Generated Core: `Lexer.bytes_at` body (D030 I)

`BytesAtCore.v` reflects all 26 blocks of `u0:lexer:Lexer.bytes_at` from a
fresh self-hosted `andlang core compiler` dump at `9816e138`. Entry is
`(receiver, i, p)`. The `contracts_on.2` gates select the inline
`requires.0` and `ensures.0` checks. The body has an early length rejection,
two `text.ByteAt` operations and a back edge (block 13 to block 12). The
inline ensures checks the length again and short-circuits the call to
`u0:lexer:same_bytes(src, i, p, 0)` if the window does not fit. There is no
extracted predicate helper for `bytes_at`.

## Statement and premises

`bytes_at_body : u0_lexer_Lexer_bytes_at_body` instantiates
`bytes_at_correct bytes_at same_bytes` with the two generated functions.
For either `checks` setting, let `R(fuel)` be the shared fragment evaluator
on that linked program and `[VLexer src; VInt i; VText p]`. The premises
are that the shared receiver exposes immutable `src` at field 0; `src` and
`p` are byte lists with all elements `< 256`; their lengths and `i` fit
unsigned 64-bit; and `i <= (2^64 - 1) - length p`. The proof establishes:

1. At **every** fuel, `R(fuel) = Stopped Timeout` or
   `R(fuel) = Returned (window_bit src i p)`. This excludes invalid Core,
   requires/ensures failure, overflow/underflow, out-of-bounds reads, and a
   failed callee precondition. With checks enabled, the actual inline
   ensures cannot fail; with checks disabled the returned bit still agrees
   with the list specification.
2. At every fuel `>= 24 + 4 * length p + 15 * (1 + length p)`,
   `R(fuel) = Returned (window_bit src i p)`. Fuel is block/call evaluation
   depth, not dynamic instruction count or machine steps.
3. For any `R(fuel) = Returned b`, `b = true` iff
   `i + length p <= length src` and `firstn (length p) (skipn i src) = p`.
   `window_bit` computes this list specification independently of execution.
   `window_bit_suffix` equates it with `suffix_bit src i p 0` under the
   window bound. No UTF-8 alignment premise is needed.

The loop invariant is stated in `BytesAtProof.v`, not in the source: the
language has no loop invariants. This is a **source gap**. At the comparison
block the parameter slots are unchanged, the counter is below the pattern
length, the whole window fits, and the preceding bytes match. The remaining
suffix has the initial window's match bit. The proof preserves this across
the actual increment and back edge using induction on `length p - k`.
The linked call binds the actual operands in fresh slots with an empty value
bank and recursion enabled inside the callee. Stops propagate; a boolean
result is written to the caller's actual destination. The proof applies the
[existing recursive `same_bytes` correctness proof](SameBytes.md) to this
run; neither the theorem nor the suffix bit implements the call.

## Reflection and limits

The translator checks the selected owner/header, both inline clause
identities and their failure paths, operations, operands, arities, literal
table types/ranges, check sites, and the call target. Definite initialization
and types are checked to a fixed point: incoming facts must agree on all
predecessors, including the back edge. Unknown shapes, invalid edges and
disconnected blocks are rejected. The two prior validators still reject
cycles, and their generated files are unchanged. The normal compiler test
checks all three artifacts with one stage1 build; the `same_bytes` artifact
is checked separately against the same compiler package that supplies the
`bytes_at` link.

Trusted interfaces are the compiler's dump and its textual reflection
(including the selected ABI and receiver layout, which the dump does not
type), and the fragment's interpretation of the exported operations. Clause
text is provenance, not executed logic. There is no proof of the
source-to-Core translation, ownership or liveness of an actual receiver,
interpreter or C backend correspondence, or behavior when requires is
false. The determined/adequacy goal (there is no `bytes_at` clause function),
the weakened-contract witness, and report rows are out of scope.

## Reproduce

From the repository root with Rocq 9.3, Python 3, Cargo and the C toolchain:

```sh
cargo test --test contract_pilot
make -C formal check
r=$(mktemp -d)
cargo build --bin andlang > "$r/build.log" 2>&1
ANDLANG_CACHE_DIR="$r/build-cache" target/debug/andlang build --release \
  --error-format=short compiler -o "$r/andlang" >> "$r/build.log" 2>&1
sh formal/pilot/check_bytes_at.sh "$r/andlang" "$r/controls" > "$r/controls.log" 2>&1
cat "$r/controls.log" "$r/controls/bounds.diff"
```

The controls first replay the fresh positive artifact, then reject stale
output, wrong call and failure identities, a bool in a `usize` operand,
and broken CFG/check sites. The source mutant changes the initial length
comparison from `>` to `>=`; the known-good stage1 lowers it in scratch.
For `src = [88;47;90]`, `i = 1`, `p = [47;90]`, with checks disabled and
fuel 100, the original returns `true` and the mutant returns `false`;
the list spec is `true`. Rocq checks those runs and independently replays
`bounds_mutant_not_body`, a closed refutation of the mutant's generated
body goal. This is not a weakened-contract witness. The scratch directory
retains both dumps, reflected files, the diff and the compiled witnesses.
