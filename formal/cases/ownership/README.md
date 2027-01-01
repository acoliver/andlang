# Paired ownership cases for the v0.2 checker

Run from the repository root with a compiler executable. Only the legal
neighbor may be executed. Stage0 accepts negatives that would
read invalid or overwritten storage. Never run the negative programs.

```sh
python3 formal/cases/ownership/check.py target/debug/andlang --positive run --baseline
python3 formal/cases/ownership/check.py ./andlang --positive interp
python3 formal/cases/ownership/check.py ./andlang --positive run
```

Omit `--positive` for checking alone. Omit `--baseline` for the target
gate. The default fails every accepted negative. Baseline mode reports
an accepted negative as PENDING, with its issue, if it is a named gap, and
fails on any other. A named gap that is rejected correctly is reported as
CLOSED and passes. Remove its name then, so that accepting it again
fails. A crash, an unsupported diagnostic, or rejection at the wrong line
never counts as a successful rejection. The conflict marker names the
disputed operation.
The allowed E0601–E0603 family follows [ownership](../../../docs/spec/full/07-ownership.md).
Adjust the location expectation explicitly if a future diagnostic anchors
the conflict at its related use.

[Manifest](cases.json) gives the distinguishing condition, accepted
diagnostic family and exact legal stdout for each pair. A conservative
checker that rejects both sides fails. These are target cases outside the
versioned fixture census so known unsound acceptances do not become
required language behavior. Promote pairs into the normal suites as
the checker lands. CI's proof replay does not run this separate command.
The compiler's test suite does, in `stage0/tests/formal_cases.rs`. Stage0 keeps its
historical baseline. The self-hosted compiler runs the strict gate for
both execution modes. All 22 negatives must be rejected at the marked
operation, including the 13 reported as CLOSED relative to stage0.
These checks cover specific cases of the existing live-borrow pass.
They do not establish soundness of the planned replacement checker.

## Baseline at eb9327b

Both compilers accepted all 19 legal neighbors. Their output matched
under both compiled paths and the self-hosted interpreter. Both compilers
rejected seven negatives at the marked operation and accepted twelve.
The last two pairs, `returned` and `capture_view`, were added at 651c7ee
from the reviews of #67 and #71. The compilers' sources there are those
of eb9327b apart from a move of stage0's manifest tests. The three
`argument` pairs were added at 4a197910 for #99, where both compilers
accept all three negatives: 22 pairs, 15 accepted negatives.

| Accepted negative | Why it must fail |
| --- | --- |
| closure_gap | An unrelated closure cannot end the earlier loan (#15). |
| reassign, join, stored | A view survives assignment, one incoming arm or storage in a collection (#16). |
| saved, break_value | A saved view still needs its backing list while deferred cleanup runs (#16). |
| pattern, match_arm, copy_payload | Replacing the discriminant invalidates a borrowed non-copy payload (#35). |
| index | The current rule protects the whole collection, including an assignment at another index. |
| returned | A function's deferred cleanup cannot write the origin of the view it returns (#16). |
| capture_view | No view of a place can be taken while a closure that writes the place can still be called (#16). |
| argument, argument_take, argument_closure | A borrowed argument of non-copy type keeps its place loaned until the call returns: a later `mut` or `take` argument, or a closure called with it, cannot write or move the place (#99). |

The index case tests the specified conservative granularity. It makes
no claim that this particular disjoint write reallocates storage.
The other pairs guard against regressions in alias tracking, branch
and loop liveness, disjoint fields, closure capture, cleanup order and
receiver activation. These observations cover this snapshot only.

## Coverage beyond the 22 pairs

The v0.2 milestone fixtures in `tests/check/loan_*.and` and
`tests/compile_fail/own/loan_*.and` also check ordinary argument reads
and reads through `as_str()` and subviews during an exclusive borrow,
views stored in a list inside a tuple,
and writes to a pattern field or its sibling, including a reborrow.

The `loan_owned_result` pair checks [#99](https://github.com/acoliver/andlang/issues/99)
when the outer call returns an owned `String`. The first argument still
borrows its place while later arguments run. The pair covers direct and
indirect calls, a generic `take` of a nested call result and a temporary
used by `println`. It also checks that a read of an array conflicts with
a live exclusive loan, but not after its last use.

Two gaps were found outside the pairs. **Check only; do not run.**

- In the [three-argument case](https://github.com/acoliver/andlang/issues/99#issuecomment-7670635062),
  adding an unrelated `take other: String` parameter and passing
  `"extra".to_string()` as the last argument can hide the conflict in
  `read(a, change(mut a), "extra".to_string())`. At `6c7fa828` both
  checkers accept it for `x: Named` and `x: ref Named`. The self-hosted
  checker rejects both two-argument forms with E0601. Evaluating
  `const n = change(mut a)` before `read(a, n, "extra".to_string())` is
  legal. Both checkers now reject the three-argument forms (#351).
  [ArgumentThird.v](../../theories/ArgumentThird.v) covers the
  modeled conflict, not the source checker.
- The checker can accept a write within the origin of a returned view
  before its last use. The cases below distinguish a call borrowing a
  pair from one borrowing a field.

Passing these tests does not establish the replacement checker's
correspondence to the ownership model or discharge its proof obligations.

### Check a candidate against the remaining failures

From the repository root, pass the executable built with the checker you
want to test. Run the ordinary gate above as well.

```sh
python3 formal/cases/ownership/check.py ./andlang --challenges
```

The [extra pairs](challenges/cases.json) are strict and check-only.
This mode refuses both `--baseline` and `--positive`. Any accepted
negative, rejected neighbor or misplaced error makes it exit nonzero.
The original 22 pairs and their CI expectations stay unchanged.

For each of the implicit and explicit borrows, compare the direct call
with the same call plus a trailing owned temporary. Each legal neighbor
moves the mutation ahead of the call.

For a returned view, [own.ref.return](../../../docs/spec/full/07-ownership.md#762-returning-borrows-ownrefreturn-core)
keeps the borrowed **argument** live. The function body selecting `p.a`
does not narrow a call that lent all of `p`. The
[graph proof](../../theories/ReturnedOrigin.v) checks this distinction
for two integer fields. It makes no claim about source lowering.

| Pair | Argument | Write before last use to reject | Legal neighbor |
| --- | --- | --- | --- |
| `assigned_field` | `p` | Clear `p.a` | Clear it after last use |
| `assigned_sibling` | `p` | Clear `p.b` | Clear it after last use |
| `assigned_projection` | `p.a` | Clear `p.a` | Clear `p.b` before last use |

At `090d1f96` the self-hosted compiler accepts all seven legal neighbors
and rejects both direct conflicts. It misses both trailing-argument
conflicts and all three returned-view conflicts, which is five failures.
Since the borrow check follows `var` views (#217), it rejects the three
returned-view conflicts too. Since it holds each argument until the call
returns (#351), it rejects the trailing-argument conflicts, and the runner
reports no failures.
