# Generated Core: `Lexer.bytes_at` implementation and adequacy (D030 I and A)

`BytesAtCore.v` reflects the 24 blocks of `u0:lexer:Lexer.bytes_at` and
all three blocks of its linked `ensures.0` helper in the self-hosted
`andlang core compiler` dump. The parent takes `(receiver, i, p)`. With
`contracts_on.2`, it checks `requires.0` inline, and after the body calls the
helper with `(result, i, p, src)` and fails the clause if it returns false.
The helper checks `i + length p <= length src` before making its only call,
`same_bytes(src, i, p, 0)`, then compares that match bit with `result`.

## Statements and premises

The generated `Definition`s of type `Prop` are inhabited in `BytesAtProof.v`.
A well-formed entry has byte lists `src` and `p` (every element `< 256`),
with unsigned 64-bit lengths and index `i`. The modeled shared receiver
exposes immutable `src` at field 0; there is no UTF-8 alignment premise.
Unless specified otherwise, the goals assume
`bytes_at_requires i p`, i.e. `i <= (2^64 - 1) - length p`, and quantify over
both contract settings. `window_bit src i p` is true iff the window fits and
`firstn (length p) (skipn i src) = p`.

| Theorem | Statement |
| --- | --- |
| `bytes_at_body` (I) | At every fuel the parent times out or returns `window_bit`, and never faults. At any fuel at least `24 + 4 * length p + 15 * (1 + length p)` it returns that bit. Every returned bit is true exactly for a matching window. |
| `bytes_at_predicate` (defined and exact) | For any proposed result `r` and every fuel the helper times out or returns `Bool.eqb r (window_bit src i p)`, never faulting, including the linked callee's precondition. At any fuel at least `2 + 15 * (1 + length p)` it returns that equality bit. |
| `bytes_at_ensures` (on return) | Any result the parent returns, even with checks off, is accepted by the helper under the same setting at fuel `2 + 15 * (1 + length p)`. |
| `bytes_at_adequate` (A) | If the helper returns true for `r1` and `r2` at the same entry, at any fuels and any (possibly different) settings, `r1 = r2`. This goal does not mention the body. |
| `bytes_at_rejects_requires` | For a well-formed entry violating `bytes_at_requires`, the parent with checks on times out below fuel 3 and stops with `FailedRequires` at every fuel at least 3. Together with body safety on valid entries this ties the premise to the actual inline check; there is no requires helper. |

The requires is needed for the helper itself, not just for the parent:
`i + length p` is computed before the bounds test and can overflow without
it (e.g. at `i = 2^64 - 1` with a one-byte pattern). The parent also computes
this sum before the loop. On the helper's in-bounds arm, the bounds test
establishes the recursive callee's requires at offset zero. Fuel measures
block/call depth, not instructions or machine steps. Each call binds the
actual operands in fresh slots with an empty value bank, then propagates a
stop or writes a returned boolean to the caller's destination. The proof
uses the [existing recursive `same_bytes` proof](SameBytes.md) about that
execution; the list spec does not implement any call.

The loop invariant is a **source gap**: it is stated in Rocq because the
language has no loop invariants. At the comparison block the parameters are
unchanged, the counter is below the pattern length, the window fits,
preceding bytes match, and the remaining suffix has the initial window's
match bit. The proof preserves this over the actual increment and back edge
by induction on `length p - k`.

## Reflection and limits

The translator checks the parent and helper headers and parameter slots,
clause identities, predicate linkage, guarded failure paths, both call
targets, instruction/operand grammar, typed and representable literals and
check sites of both functions. Definite initialization and operand types are
checked to a fixed point across all predecessors, including the back edge.
The validators for the prior slices still reject cycles; `ByteIsCore.v` and
`SameBytesCore.v` are unchanged. The compiler test checks all three generated
artifacts against one fresh stage1 build.

Trusted interfaces are the compiler dump and its textual reflection
(including the ABI types and receiver layout, which the dump does not
annotate), and the fragment's interpretation of the exported operations.
Clause text is provenance, not executed logic. These results do not prove
source-to-Core translation, interpreter or C backend correspondence, or
receiver ownership and liveness. The interpreter's observed weak witness
for `bytes_at` (decision 5) is separate evidence about single calls,
described in [observed calls](../../docs/design/observed-calls.md); it is
not part of these proofs. The [report rows](Report.md) bind these goals
to the compiler's identities.
There is no general `core --rocq` CLI.

## Reproduce and run controls

From the repository root with Rocq 9.3, Python 3, Cargo and the C toolchain:

```sh
cargo test --test contract_pilot
make -C formal check
r=$(mktemp -d)
export ANDLANG_STD_DIR="$PWD/stage0/std"
export ANDLANG_RUNTIME_DIR="$PWD/stage0/runtime"
cargo build --bin andlang
ANDLANG_CACHE_DIR="$r/build-cache" target/debug/andlang build --release \
  --error-format=short compiler -o "$r/andlang"
sh formal/pilot/check_bytes_at.sh "$r/andlang" "$r/controls"
```

The script first replays the fresh positive artifact, then rejects stale
output and malformed reflection inputs (wrong targets, helper link or ABI,
swapped failure clauses, literal types, broken CFG or missing check sites).
The same known-good stage1 lowers each source edit in scratch; no mutant
compiler is built or run. The script retains dumps, generated diffs, proofs
and their assumption audits.

- **Body `>` → `>=`:** on `src = [88;47;90]`, `i = 1`, `p = [47;90]`,
  at fuel 100 with checks off the positive body returns true and the
  mutant returns false, refuting its generated body goal.
- **Weak ensures `(result == false) || (bound && same_bytes(...))`:** the
  dump contains a linked helper and the executable parent is unchanged.
  On `src = p = [47]`, `i = 0`, with checks on, the positive helper
  accepts true and rejects false at fuel 32. The weakened helper accepts
  both, refuting its generated determination goal. The unchanged parent
  returns true at fuel 100 and the helper accepts that actual return at
  fuel 32. This is a Rocq refutation on generated Core, **not** the
  interpreter-observed weak witness of decision 5, which the compiler's
  test suite produces separately from the same source change.
- **Helper `<=` → `<`:** on the same one-byte entry with checks on, the
  helper rejects true and accepts false at fuel 32, refuting exactness.
  The parent stops with `FailedEnsures` at fuel 100. These runs do not
  refute determination; this control does not establish it globally.
