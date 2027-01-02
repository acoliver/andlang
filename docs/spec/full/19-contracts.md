# 19. Contracts [contract]

A contract states what callers must supply, what a function guarantees
and what properties a type maintains. Andlang checks contract expressions
as part of the program. Developers can run these checks today. See
[Verifying your programs](../../verification.md) for an example.

D023 and D028 use these same clauses as specifications for static proofs
of user programs. The verification design below describes the intended
semantics. General proof search and replay for user functions are planned.

## 19.1 Syntax [contract.syntax] [core]

```andlang
pub fn binary_search(xs: [i64], key: i64) -> usize?
    requires is_sorted(xs)
    ensures match result {
        Some(i) => i < xs.len() && xs[i] == key,
        None => !xs.contains(key),
    }
{
    ...
}

pub fn push(mut self, take value: T)
    ensures self.len() == old(self.len()) + 1
{ ... }

pub struct Range {
    lo: i64,
    hi: i64,
}
    invariant lo <= hi

pub unsafe fn get_unchecked[T](xs: [T], i: usize) -> ref T
    requires(safety) i < xs.len()
{ ... }
```

- Clauses come after the return type (and after `where`) and before the
  body: any number of `requires`, `requires(safety)` and `ensures` clauses,
  each one boolean expression. Several clauses are combined with `&&` in
  order.
- In `ensures`, `result` names the return value and `old(expr)` evaluates
  `expr` on entry to the function (a copy or `clone` of the value, taken
  only when the contract is checked).
- `invariant` follows a struct or enum declaration. It may refer to the
  type's fields by name.
- `requires`, `ensures`, `invariant`, `pure`, `result` and `old` are
  **contextual keywords**: they are keywords only in these positions.

## 19.2 Purity [contract.pure] [core]

Contract expressions must be free of observable effects, so that checking
them never changes what the program does.

- A contract may call only `pure fn`s, operators on `copy` types, field
  access, indexing, and methods of `std` marked `pure`.
- `pure fn` is checked by the compiler (E1101): no `mut` or `take`
  parameters, no `var` captured from outside, no I/O, no `unsafe`, no
  mutation of anything except its own locals, and only calls to other `pure
  fn`s. It may allocate (allocation is not observable) and may panic.
- `pure fn` is an ordinary function otherwise and may be called anywhere.
  Many `std` query methods (`len`, `contains`, `is_sorted`, comparisons) are
  `pure`.
- Both compilers check the signature of a `std` `pure fn` but trust its body,
  which may use `unsafe` internally. The declaration alone is no evidence for
  the proposed `helper-function` goal (§19.10).

## 19.3 Meaning [contract.meaning] [core]

- `requires P`: the **caller** must make `P` true at the call. A violation
  is the caller's bug.
- `ensures Q`: the **function** guarantees `Q` when it returns normally
  (it says nothing if the function panics or does not return). A violation
  is the function's bug.
- `invariant I`: `I` holds for every value of the type whenever it is
  observable outside the type's own module: after construction, and on
  entry to and exit from every `pub` method. Code inside the module may
  break it temporarily.
- `requires(safety) S` on an `unsafe fn` states the conditions under which
  calling it does not cause undefined behavior. It is the machine-readable
  form of the `# Safety` documentation.

## 19.4 Safety contracts [contract.safety] [core]

- Every `pub unsafe fn` must have at least one `requires(safety)` clause,
  or `@safety_doc_only("reason")` when the condition cannot be written as an
  expression (for example "the pointer was returned by this allocator").
  Missing both is a warning in user code (W1102) and an error in `std`
  (E1102).
- `requires(safety)` may only appear on `unsafe fn` (E1103). The tokens
  `(safety)` directly after `requires` always mark a safety clause, even
  if a parameter is named `safety`. Write `requires ((safety) - x > 0)`
  for an ordinary condition that starts that way.
- An `unsafe { }` block that calls an `unsafe fn` is where the caller takes
  responsibility for its safety contract; tools check exactly these call
  sites (tier 2).

## 19.5 Checking modes [contract.check] [core]

| Mode | Checks | Default for |
|---|---|---|
| `--contracts=all` | every `requires`, `ensures`, `invariant` and safety clause | debug and test builds |
| `--contracts=safety` | only `requires(safety)` | release builds |
| `--contracts=none` | no contract clauses | explicit opt-out |

The current compilers implement a subset. `old` accepts only integers,
floats and `bool` (E0200). A struct's invariants are checked only by its
`pub` and `pkg` methods that are not `pure`: on `self` at entry, on
`mut self` at exit and on a returned value of that struct. Constructing a
value elsewhere checks nothing.

- `assert`, `assert_eq` and `assert_ne` run in every mode, including
  `--contracts=none`. `debug_assert` runs only in `all` mode. Overflow
  and bounds checks are independent of the contract mode.
- The mode is chosen when the **final program** is built, so contracts in
  dependencies (including `std`) follow the program's setting; libraries
  are not compiled with a fixed choice.
- A failed check panics (exit 101) with the contract text, the function,
  and which side failed:

  ```
  panic: precondition failed: is_sorted(xs)
    in binary_search, called at src/main.and:12:9
  ```

- If evaluating a clause panics, the program panics with that panic,
  reported where it happened, as any other panic is (exit 101). It is not
  reported as the contract failing: a clause fails only by evaluating to
  `false`. That a clause cannot panic where it is evaluated is a property
  of its own, which a tool may prove; it is not part of the clause's
  meaning.
- An unchecked contract has no effect on code generation: the optimizer
  does not assume contracts hold unless they are proved (tier 3) or
  `@assume_contracts` is set on a function ([full]; unsound if the contract
  is false, so it requires `unsafe`).

## 19.6 Contracts in interfaces [contract.interface] [core]

The following are interface requirements. The separately hashed `.andi`
format and proof projections belong to the [v0.3 build model](../../design/build-architecture.md).

- Contracts are part of a function's signature in the package interface
  (`.andi`). Changing a contract changes the interface hash.
- Trait methods may declare contracts. An `impl` may weaken `requires` and
  strengthen `ensures`, never the reverse. An `impl` `requires` clause whose
  source text is not among the trait method's preconditions is E1104. An
  `impl` may add `ensures` clauses. The trait's clauses are checked as well.
- Under the `@stable` ABI, contracts are part of the ABI contract
  ([abi.stable]).

### Proposed application interface [contract.summary] [experimental]

This subsection and §§19.7, 19.8 and 19.10 propose the `app1` profile.
The proposal is inactive. Its rules would govern conformance on adoption.
They add no current obligations to [contract.check].
See the [payment cases](../../verification.md#prove-the-debit-in-another-package-proposal)
and [review decisions](../../design/application-verification.md).

Here public means `pub`. Treat `pkg` and unmarked declarations as private:
they owe no A rows, cannot be the target of a requirement and are not
default roots. Calls to them follow the same rules as any other call.

Parameter modes bound what a function may write. Each `mut` parameter
permits writes anywhere in its borrowed root. Every other borrowed root is
read-only, and `take` transfers or copies its argument. A function without
`mut` parameters may write nothing its caller can see. `app1` permits no
ambient service, allocation, escape, callback, wait or I/O. A local
assignment is private unless it writes through a borrow. The bound says
nothing about panic or termination, which have their own goals.

An optional `effects(...)` before the contract clauses narrows this bound.
List zero or more distinct `mut` parameters of the function. With `mut a`
and `mut b`, `effects(a)` permits writes to `a` and promises none to `b`.
`effects()` permits none. Any other name, or a repeated one, is a source
error (exit 2), so the clause can never widen the bound. Without it the
bound is every `mut` root, for public and private functions alike. Its
absence leaves nothing `uncovered`.

Publish the bound in the interface as part of the function's effect
summary. Every call uses it, even when the current body writes less. Use
only declared clauses, even locally. Absent preconditions admit every
well-formed input. Without guarantees, callers know only the types,
invariants and frame. Predicate helpers need a functional summary (§19.8).

Check each body against its bound. On every reachable path each write, each
callee bound mapped to actual roots and each cleanup write must fall inside
it. An observed write outside the bound makes `frame` `refuted`, even if a
later write restores the old value. A callee bound outside it gives
`uncovered:incompatible-effects` when no such write was observed, unless a
replayed proof shows that no admitted entry reaches the call. For example,
a function with `mut x` and `effects()` cannot pass `mut x` to a function
whose own bound includes that parameter, even if that body writes nothing.
The bound covers what a caller can see. A loop needs its own, wider write
set (§19.7).

Include cleanup, trait targets, callbacks and foreign edges even when
verification will reject them. An unresolved edge contributes all
effects (`unsupported:unknown-effect`, with call chain).

This follows [formal plan §6, rule 1](../../roadmap/formal-plan.md#6-the-v09-specification-subset),
where ownership bounds what a call can touch and clauses need no frames.
The optional clause only narrows that bound.

Keep the [D022 projections](../../design/build-architecture.md#2-andi-a-public-surface-not-an-object-or-an-ast-dump)
separately hashed. The semantic record carries types, modes, origins,
purity and public effects. Keep layout and calling conventions in ABI,
exposed executable bodies in code, and normalized clauses with their
identities, observers, outcome and effect references in contract/proof.
The latter must also index exported lemma statements, required claims,
model definitions and the resolved dependencies needed to interpret
them. Reference shared facts by digest. A consumer of executable checks
must record its reads of executable clauses too.

Keep fulfillment separate: bind each promised summary to the selected
package instance, symbol, ABI, checked body and build inputs, evidence
roots and transitive premises. A client may reason from a declaration
alone. Mark that derivation `conditional` on the exact provider goal
until composition discharges it. A missing or failing provider goal
stays required. Approval of external premises cannot waive that goal.
Neither private bodies nor derivations are part of the public promise.

## 19.7 Loop invariants and assertions [contract.loop] [full]

Loop clauses remain planned. In `app1` an annotated `while` has one or
more boolean `invariant` clauses, then optionally one integer `decreases`
expression. It may also have the measure alone, with the invariant taken as
`true`. Both see the bindings in scope just before the loop.
A body local cannot appear there. `invariant ghost` permits proof-only
values. The measure is proof-only. Ordinary invariants use executable
expressions. On activation, check them in `all` mode in declaration
order before every guard, including the last. Assertions retain
[contract.check] in every mode.

With no clauses, a `while` parses. Inventory one missing annotation at
the `while` token: `I/OWNER/annotation/loop.N.root`. Even `while false {}`
under `--aorte --contract-mode=none` gives `uncovered:missing-annotation`
on verification (exit 1). Keep independent body checks and mark dependent
goals `uncovered`. Do not invent clauses for it. The `annotation` row also
stands for its missing measure.

When an annotated loop has no measure, report
`I/OWNER/descent/loop.N.root` as `uncovered:missing-measure` (exit 1)
wherever descent is required: at `--total`, and at any level that requires
the function to terminate as a helper used in logic (§19.8). Elsewhere the
absence owes no row. An invariant taken as `true` owes no `init` or
`preserve` row.

For each annotated loop generate the following I obligations over the
checked control-flow graph. Record the loop site and edge for each goal.

1. Establish each invariant on entry without assuming it. Check its
   definedness before its truth. Earlier established clauses may guard
   later ones.
2. Forget the values of all places the loop may write. Include locals
   declared outside it, callee bounds and cleanup, even when the
   function's own bound is empty. From the invariants and unchanged facts,
   prove guard definedness. Check that a measure, if present, is defined
   and nonnegative at the header, and retain its value on the true edge.
   Prove every body check.
3. After cleanup on **each** back edge, including `continue`, reprove
   the invariants. Prove a measure, if present, defined, nonnegative and
   strictly smaller than the saved value. Compare in mathematical
   integers after checking machine operations.
4. Prove the continuation under the invariants and false guard. On
   `break` use the actual outgoing facts after cleanup, without adding
   the false guard. Send early returns through the function exit rules.

Assign each edge to the loop it targets after cleanup, not the loop that
contains the statement. A labeled `continue` from an inner loop is a
back edge of the outer loop and owes the outer invariants and descent.
A labeled `break` owes the outer continuation. Omit an edge only when
the checked control flow cannot reach it.

A `while` guard must not write storage that is live at the loop header,
since the code after the loop may use both the invariants and the false
guard. A guard writes when it contains a store that covers such storage, or
when the declared bound of a callee or cleanup there covers it. A callee
whose `effects(...)` excludes that storage is allowed. The rule applies to
every `while`, annotated or not, even if the write can never run. Report a
guard that writes as `unsupported:writing-guard` on the function's
`I/OWNER/coverage/root` row, and point the diagnostic at the write or call.
Suggest moving the call into the body. For example, let `take_one` decrement
a positive `n` and return whether it did:

```andlang-fragment
while take_one(mut n)      // unsupported:writing-guard
    invariant n >= 0
{}

while true                 // the suggested repair
    invariant n >= 0
{
    if !take_one(mut n) { break }
}
```

The entry value of a checked measure bounds the number of back edges.
Prove termination of the guard, body, callees and cleanup separately.
Prove safety on every finite prefix and postconditions on every normal
return without assuming descent. A search budget cannot establish
descent.

## 19.8 Ghost code and proofs [contract.ghost] [reserved]

`ghost` and `proof` stay reserved. The [inactive grammar](02-grammar.md#215-proposed-extensions-for-170-inactive)
uses the ordinary frontend and module rules. After activation ordinary
builds must check syntax, names, types, purity, ownership and separation
before erasing proof material. Retain proof source locations. Only explicit
verification checks derivations. Ordinary builds need no solver or replay.

**Clause environments.** `requires` reads entry parameters. `ensures`
reads parameters in the return state and binds `result` at the declared
return type. Moved places are unavailable except through entry snapshots.
`old(e)` is legal only in a function or requirement postcondition.
Resolve `e` in entry scope without `result`, nested `old` or later
binders. Capture eagerly in source order before the body, once per
occurrence, even under a return-time guard.

* For an enabled executable postcondition, capture after the executable
  preconditions pass. Admit only allocation-free evaluation and a fixed
  `copy` result containing no loans or views, even in fields. Model copy
  work and traps. Reject cloning or retaining a slice as `unsupported`.
  Disabled checks make no capture at runtime.
* Proof-only `old` freezes a logical value after **all** preconditions,
  including ghost clauses. Use `old(snapshot(xs))` for the entry sequence.
  No runtime copy or alias survives. When reasoning about a disabled
  executable clause use its original entry expression and safety domain.

For example, `requires ghost i < xs.len()` cannot justify executable
`old(xs[i])`. At `i == xs.len()` capture would panic before any return
condition could protect it. Use an executable bound or move the entire
postcondition into proof code.

In a function signature `requires ghost` and `ensures ghost` mark
proof-only clauses. Only a `while` accepts `invariant ghost`. Struct and
enum invariants remain executable. Preserve declaration order within
each kind. Skip ghost clauses at runtime and prove executable definedness
under executable guards alone. The verified body may use all admitted
preconditions. Every verified caller must establish even the erased
ones. Only admitted calls get the normal return guarantees.

For example, a function taking `mut used: usize`, `capacity: usize` and
`count: usize` may declare the following clauses. As in the [append
example](../../design/albite.md#how-a-proof-survives-an-edit), prove
subtraction safe from the first guard. Prove addition safe from both. Only
`used` is `mut`, so nothing else may change. A caller retains unrelated
state and learns the exact new length. Preserving buffer contents would need
another guarantee.

```andlang-fragment
requires used <= capacity
requires count <= capacity - used
ensures used == old(used) + count
```

All predicates must be boolean and satisfy [contract.pure]. Generate
separate definedness goals for partial operations in clauses, snapshots
and helper calls. Respect source order, short circuiting and selected
`match` arms. Check `requires` from every well-formed entry reaching it,
even one it rejects. A panic retains its own site and cause.

**Helpers in logic.** A `pure` function may panic. Before using a call in a
predicate or proof, prove its preconditions and require a checked total
function on the helper's admitted inputs. Its declared clauses must be
defined and specify exactly one result per input. Check the body for
termination, absence of panic and effects, and agreement with that result.
Apply this rule transitively, even to private helpers. Reject circular
justification, including a type invariant that calls a helper whose proof
assumes that invariant. Use the same function at every occurrence. The rule
covers every proof position: measures, ghost initializers, snapshot operands
and lemma arguments as well as predicates. These hold expressions only.
Reject blocks with statements, loops, assignment, `?`, `return`, `break`,
`continue` and explicit panic there (exit 2), as in
`decreases { while true {} 0 }`.

For example, `pure fn allowed(x: i64) -> bool { false }` has no `ensures`.
Its summary permits either boolean. If a public function declares
`requires allowed(x)`, report `uncovered:insufficient-summary` on the
helper at every level and, from `--contracts` up, `uncovered` on
`inhabited` (exit 1). Choosing `true` cannot
witness admission. With `ensures result == false` checked against the
body, Rocq can prove admission empty, giving `vacuous` (exit 1).

**Bounded expressions.** `forall i in lo..hi => p` and `exists` require
`usize` endpoints evaluated once from left to right. Bind a fresh
immutable `usize` only in the boolean body. Evaluate in increasing
order, stopping at the first false or true respectively. For `hi <= lo`
the answers are true and false. Prove the endpoints defined, then the body
at each index reached. For `forall` an index is reached when the body is
true at every earlier index, for `exists` when it is false at every
earlier one. Thus `exists i in 0..2 => i == 0 || xs[i] > 0` is defined
even on an empty slice, since it stops at zero.
These forms may execute in ordinary clauses. Symbolic proofs quantify
over the guarded interval. No unbounded source quantifier is admitted.

In proof contexts `int` denotes a mathematical integer. `math(x)`
embeds a machine integer exactly. In the reverse direction,
`narrow(T, e)` requires an `int` expression `e`, a machine integer
type `T` and a proof of `T.MIN <= e <= T.MAX` in
mathematical integers. It has type `T` only in proof code. No implicit
conversion or truncation is allowed. Literals take the integer type of
their context and must fit it. `math(a + b)` still owes the machine
addition check. `math(a) + math(b)` does not.

`ghost const x = e` freezes an immutable logical value at that statement for
the rest of the lexical scope. Check reads there, even if `x` is unused. Use
`snapshot(xs)` for a slice, initially `[i64]` only. The result is a `seq` of
the current elements. Later writes to the slice do not change it. Reject a
slice or any value containing a loan as the initializer without `snapshot`
(exit 2): `ghost const s = xs` is an error. A frozen value brings no fact
about its type invariant. If code has temporarily set `p.n = 0` in a
`Positive`, `ghost const g = p` does not give `g.n > 0`. Length and indices
use `usize`. Indexing returns `i64` with the usual bound. `sum(s,k): int`
requires `k <= s.len()`. Define `sum(s,0) = 0` and
`sum(s,k+1) = sum(s,k) + math(s[k])` for `k < s.len()`. These equations
require a checked finite fold in the model.

**Requirements.** A module-level `ghost requirement name(...) for path` names
one direct public operation. Its immutable input binders must match parameter
types by position. Interpret them in the same entry and return states as the
target parameters. Its own `requires` define the required domain; its
`ensures` define an independent law. Both are proof-only. Resolve the target
once. No access to its body, private names or assumed truth of its clauses is
allowed in the law. Neither its `requires` nor its `ensures` may reach the
target operation, directly or through the bodies and clauses of helpers.
Reject such a requirement (exit 2): for a `pure` target `f`, `result == f(x)`
would only compare `f` with itself. Helpers that do not reach the target may
be shared. Check this on the resolved call graph of bodies and clauses,
including private calls. If a body it needs is absent, as when a dependency
supplies only its interface, report `R/OWNER/coverage/root` as
`uncovered:independence-unchecked` (exit 1) and do not credit the law. Check
again when a provider is replaced, even if its public promises match. Observe
the entire return (tag and payload included) and each final `mut` root by
structural value. Require normal service on the domain. For a law spanning
calls, name a client function with a summary and prove its body using the
imported summaries. The law remains a separate R goal.

**Lemmas.** A module-level `proof fn` has immutable logical parameters,
zero or more preconditions and at least one postcondition. All are
proof-only. No result, `old`, mutation or recursive proof dependency is
allowed. Check definedness and prove each conclusion for arbitrary typed
arguments satisfying the premises. Use declaration order for goals.
At `proof path(args)` check the actuals, instantiate by position, prove
each premise here and import the checked conclusions on this path only.
Instantiate with the argument **values** at this point. A later write to
an argument's place leaves the fact about the old value and says nothing
about the new one. At a join keep only facts established on every
incoming path. At a loop header keep only those about values the loop
cannot change. Record the lemma dependency. The statement yields no
runtime value.

For the first profile `compute` reduces a goal by the checked definitions
(including one successor of a symbolic sum), then closes by equality or
boolean truth. `omega` proves linear integer consequences with checked
range facts. `apply path(args)` matches an instantiated single conclusion
to the first goal and replaces it with the premises in order. Never drop
actual-argument checks. Steps address conclusions and their subgoals. Generate
definedness, bounds and overflow as separate I goals for automatic
search, including inside `compute`. A step may use those results only
after discharge. `app1` has no syntax for directing that search inside a
lemma. If it fails, report the goal `unknown` with its formula. The author
must restate or split the lemma. Match `apply` by typed structural
equality after substitution and renaming bound variables. No search for
arguments or implicit rewrites is allowed.

Check a script in two phases after activation:

1. The ordinary frontend rejects an empty proof block, a missing
   conclusion, an unknown step name or malformed step, unresolved names,
   bad argument types or arity and illegal erasure. Verification commands
   also reject such source (exit 2). Parse recognized #170 steps and
   resolve their names even when the profile has no rule for them.
2. Only explicit verification runs the selected scripts. Stop at the first
   failure. A step with no pending goal gives `uncovered:extra-step`,
   whatever its tactic.
   With a goal, a deferred tactic gives `unsupported:tactic`, a mismatched
   or multi-conclusion `apply` gives `uncovered:no-match` and a `compute`
   that does not close gives `unknown:compute` (`unknown:omega` likewise).
   At the closing brace any pending goal gives `unknown:remaining`.
   Steps and applications after the failing step keep their rows as
   `uncovered:blocked-step`, naming that step. Still check the lemma's
   clauses for definedness.
   Show the first remaining formula and context when present. Each of
   these failures leaves the lemma unavailable and gives exit 1. Only a
   complete, replayed script with checked side conditions supplies a lemma.
   A rejected proof object claiming success is a tool error (exit 3).

**Erasure.** Before erasure, check each proof read at its evaluation
point, including `old` at entry, snapshots, lemma arguments and each
loop edge. The place must be definitely initialized, still available
and readable under the active loans on every incoming path. Reject
`var x: i64; ghost const g = x; x = 0` at the read of `x` as a source
error (exit 2). The later assignment cannot supply the missing value.

Reject proof-dependent executable control, layout, results or effects.
Proof expressions cannot move a runtime value, extend a loan, trigger a
drop or perform I/O. Recheck executable ownership after erasure. Preserve
Core transitions, including failures and cleanup. No erased assertion or
lemma authorizes removing a safety check.

## 19.9 Array operation checks (proposed) [contract.array_ops] [full]

Proposed for [std.array_ops]. Domain branches that return false or None
and specified panics are executable semantics in every [contract.check]
mode. A safe split must validate its cut before constructing children.
Never rely on an optional precondition for safety. Express recoverable
failure as an outcome over the entire input domain. Do not exclude it
with a precondition. A check can disappear only when its outcome and
observable behavior are preserved.

A normal postcondition cannot establish callback count from a return
flag alone. Account for visitor arguments, order, effects, exits and
outstanding duties separately. [The comparison example](../../design/array-pipelines.md)
separates implementation, adequacy and client requirements.

## 19.10 Static verification of programs [contract.verify] [full]

This proposal uses [contract.summary], [contract.loop] and
[contract.ghost]. General application verification remains planned.
The [guide](../../verification.md#what-works-and-what-is-planned)
distinguishes executable checks from the proposed workflow.

### First profile

`app1` covers safe, sequential, abort-only checked Core. Fix the target
record, widths and contract mode for each run. Admit direct acyclic
calls, local bindings and assignment, branches, exhaustive matches,
returns and bounded `while` loops with `break` and `continue`. Admit
unit `()` (also the result of an omitted return type), booleans,
signed and unsigned integers of 8, 16, 32 or 64 bits, `usize`,
fixed arrays, slice parameters, copy records, `Option` and `Result`
over admitted values. A unit return has one possible value. Determination
still compares the final mutable roots. Limit calls to free functions,
including block-local functions without captures [items.scope].
Methods, `self` parameters and trait dispatch are `unsupported`. Treat
built-in `.len()` on arrays, slices and proof sequences as an intrinsic.
Allow construction, projection, length, indexing, equality on scalars,
integer ordering, boolean connectives, checked `+`, `-`, `*`, signed
negation, `/` and `%`. Admit built-in assertions, explicit panic and
cleanup with known admitted effects. Proof expressions additionally
have §19.8 values and operations. Mathematical arithmetic here is
limited to addition, subtraction, negation and multiplication.

Compound assignment follows its operator. Admit `?` on `Option`, and on
`Result` when both error types are the same. It then follows its branch and
early return. Any other `?` calls a `From` implementation [expr.try] and is
`unsupported`. Slicing by a range, generic functions and types with a `Drop`
implementation are `unsupported`. The targets are the three of
[D023](../../design/decisions.md). For any other, `verify` and `proof replay`
emit a command diagnostic `unsupported:target`, no rows and exit 1.

For any other resolved operation emit `unsupported` with feature, span,
target and dependency path. Select declarations before testing for support.
Give each selected declaration that uses an unsupported feature a `coverage`
row at `root`, at every level, even if the result is unused. Its judgment is
R for a requirement and I for a function, method, type or lemma. Mark the
goals that depend on it `uncovered`. For example, a shift in a law's
`ensures` gives that law an R `coverage` row, and a public method gives an I
row although nothing calls it. Unsupported operations include recursion,
indirect calls, returned loans, interior mutation, unsafe or foreign calls
(including wrappers that reach them), unwind, floats, heap collections,
concurrency, unbounded quantifiers and `while` guards that write
([contract.loop]). An unresolved name is a source error
(exit 2). A declaration or safety annotation supplies no evidence for a
foreign body. Maps and general sequences remain in the [0.9
plan](../../roadmap/formal-plan.md#6-the-v09-specification-subset) under
[#102](https://github.com/acoliver/andlang/issues/102). Floats remain
outside it. [Protocol histories](../../design/protocols.md#1-semantic-core),
obligation transfers, progress under interference and recovery require
separate rules. An invariant over one sequential traversal cannot prove an
eventual response across requests.

### What a call establishes

Evaluate actuals in order. Check initialization, ownership, separation and
every precondition in the resulting state. Map borrowed places to their
actual roots. An ordinary borrow grants read access. Forget prior facts
about allowed `mut` writes unless the summary restores them. Treat an
indexed loan as borrowing the collection; preserve a disjoint field only
with a checked separation fact. `take` moves a value that is not `copy` and
copies one that is. Do not revive a moved value on return. A copied source
keeps its value and stays usable. Prove preservation of initialized places
outside the write and transfer sets, including during cleanup.

The callee assumes the preconditions and visible type invariants. It
must justify every check and effect and establish each postcondition on
every normal return. Prove type invariants at construction and every
observable boundary in [contract.meaning]. Only exclusive, unobservable
internal changes may temporarily break one. In `app1` every call is such
a boundary, including a call to a private function: prove the invariants
of each value the callee can reach before the call, and assume them again
only after it returns. The callee proves them for its result and final
`mut` roots on every normal return. Because each side's proofs assume
these facts, their goals are required at every level and in every contract
mode, even for a callee without preconditions. Turning off a runtime check
removes no goal.

For example, let `Positive` have the invariant `n > 0`. A function sets
`p.n = 0` and passes `p` to a private function that returns `1 / p.n`.
The division is safe under the callee's entry assumption. Under
`--aorte --contract-mode=none` the invariant's `clause-holds` row at that
call is still required and `refuted` (exit 1).

Process startup calls the executable's `main` with no arguments and no
assumed facts. When the selection includes that `main`, each of its
preconditions, ghost ones included, owes the row
`I/OWNER/call-permitted/startup.requires.N` from `--aorte` in every contract
mode. With `requires false` the row is `refuted` (exit 1), although the goals
of the body still assume the clause. A library function named `main` owes no
such row.

Use these exit rules on both sides of the call:

| Edge | Required reasoning |
|---|---|
| Normal, including `Err`, `None` and early return | Follow ordered cleanup. Import only the summary guarantees instantiated with entry snapshots, return value and final places. Handle, propagate, translate or prove impossible every alternative. A discarded result still has all its alternatives: prove the caller's guarantees, frame and attached laws on each, including `Err` after a permitted write. Those goals have no separate discard row, and W1001 is unchanged [err.result]. Values that carry a duty (D028) are `unsupported` in `app1`. |
| Panic or contract failure | Distinguish a false clause from a panic evaluating it. No normal guarantee applies. Abort skips remaining cleanup and proves neither rollback nor release. Prove absence separately for `no-panic`. |
| Cleanup | Check each scheduled action on each edge where it runs. Account for writes, calls and failure. A cleanup panic takes the panic edge. |
| Divergence or process exit | No return fact. Prove termination separately. Explicit process exit is outside `app1`. An omitted outcome is unconstrained. |

A declaration alone promises nothing about panic or divergence. A caller's
`no-panic` or `termination` proof may import the goal of the same kind from
each selected callee, for entries that satisfy its preconditions. Record an
edge to that exact goal under the same target, mode and premises. The
caller's row is `conditional` on it until composition discharges it. These
facts belong to the fulfillment record of §19.6. They are not part of the
public promise, so a new provider must discharge them again.

### Generate the obligations

Build the inventory from the selected source graph and checked Core,
independently of any evidence supplied. Keep the three judgments of
[D028](../../roadmap/formal-plan.md#21-three-judgments-never-merged)
separate. Include each dependency needed to use an imported fact.

**I, implementation.** Under admitted entry conditions, prove absence of
failure at each check site on every finite prefix. Include index bounds,
machine range after each arithmetic operation, nonzero divisors and
exclusion of signed `MIN` with `-1` for both `/` and `%`. Use the target
quotient and remainder rules. Generate distinct goals for clause
definedness, truth on return, call permission, frames and loop edges.
Include the broader entry check for precondition definedness in §19.8. Check
the definedness of executable clauses and `old` captures under the
executable guards alone, including at an entry that only a ghost clause
rejects. Every check made while evaluating a clause or capture belongs to
its definedness, whatever the row's kind. That includes the `call-permitted`
and argument invariant rows of a helper call. Use only facts available at
that point, never the clause being evaluated or a later one. For example,
`requires ghost x != 0` cannot justify the call in a following
`requires ok(x)` when `ok` itself requires `x != 0`. The remaining I goals,
such as postcondition truth, body safety and `no-panic`, assume all
preconditions. A postcondition that is false at an entry a ghost clause
rejects therefore refutes nothing. Generate separate `no-panic` (including
intentional panic) and `termination` goals. `termination` means that every
admitted run reaches a normal return or a panic in finitely many steps. A
body that always panics satisfies it and fails `no-panic`. Neither follows
from an implication about normal return. Report out-of-model causes such as
hardware faults and stack exhaustion.

**A, adequacy.** Check public operations from the public relation alone.
Fix the checked helper functions of §19.8 before forming admission `P`,
required domains `D` or the postconditions and frame `S(e,o)` for entry
`e` and normal observation `o`. Neither an entry nor an outcome witness
may choose helper results. Without a checked definition leave dependent
A and R goals `uncovered`. Check definedness wherever a clause runs,
including on alternative results. Require inhabited `P`, a witness for
each required domain `D` and `D => P`.
For every `P` entry show an `S` outcome exists.

Prove that any two such outcomes are structurally equal observations only
where determination is required: for an operation with an attached
requirement, and for an operation the policy names. Elsewhere a contract
such as `ensures result >= 0` may leave the result open. It is not `weak`
for that and owes no `determined` row.

Quantify entries and outcomes over the following universe in A and R,
in witness replay and when substituting an alternative.

* A well-formed entry has valid tags, initialized parameters, true type
  invariants and loans that [§7](07-ownership.md) permits together.
* A possible observation at `e` has a well-formed result and well-formed
  final values for the same borrowed storage. Slice and array lengths stay
  fixed. Inside a writable root an `Option` or `Result` tag may change, so
  `None` at entry may be `Some(1)` at return. Check a payload and its type
  invariants only under the final active tag. All other type invariants
  hold. Every place outside the write bound equals its entry value.
* `S(e,o)` holds when `o` is possible at `e` and every `ensures`
  evaluates to true in declaration order. Each clause must be defined
  at every possible observation that satisfies the clauses before it.

A type invariant that is false at a construction or helper argument inside a
clause makes the clause undefined at that point, as a trap does. Stop the
evaluation there. Do not call the helper, and do not count the clause as
false. The [design note](../../design/application-verification.md#a-false-type-invariant-inside-a-clause)
has an example.

Thus `ensures xs.len() == 0` on a `mut` slice is infeasible at a nonempty
entry, although an empty slice has the right type. Equal final values do
not prove that no write occurred. The I `frame` goal covers writes on
the run, including one that later restores the old value.

Defer declared partitions, guard coverage, disjointness and a way to declare
intended choice in an operation that owes `determined`. Generate no case rows
from branches inside expressions. Flag unused inputs as advice only.

**R, requirements.** Prove the `law` row of each `ensures.N` for every entry
in `D` and `P` and **every** normal observation allowed by `S` on which the
requirement's earlier `ensures` clauses are true. Use coverage and
feasibility above. The same condition applies to the clause's definedness at
return and to `weak` evidence against it, so one observation makes only the
first clause it falsifies `weak`. The condition concerns that observation,
not the status of the earlier rows. Check `old` captures at entry. A `law`
goal speaks only of normal returns. Replacing the body with a panic leaves
it true. Give each requirement a separate `service` goal: from every `D`
entry the selected provider returns normally with an observation `S` allows.
Derive it from `inclusion` and the provider's `termination`, `no-panic`,
`frame` and `clause-holds` goals, including type invariants and everything
those goals depend on. It cannot close while one of them is open or refuted.
The contract mode changes none of this.

A success law must distinguish the required tag: an always-`Err` contract
cannot meet a required `Ok`. A summary implication may stand when a
provider fails. The composed application cannot pass then.
Never infer a law from a body. See the [coverage and adequacy tests](../../design/contract-adequacy.md#2-direct-adequacy-obligations-a2a6-b1b3).

### From a clause to evidence

Use `judgment/owner/kind/identity`. A module declaration, including a lemma or
law, has owner `package:module:name`. A type, including an alias, has owner
`package:module:type@name`, so an owner shows whether it names a type.
Evidence, bindings and digests store the resolved package instance ID. A
report may show the package name when it is unique there, so adding a
second instance changes the display and never what an ID refers to. Name a
method `Type.name`, or `Type.name (impl Trait)` in a trait implementation, as
the [pilot](../../design/contract-pilot.md#2-identities) does. For a
block-local function append `@B.name` to its enclosing function's owner, and
for a block-local type `@B.type@name`, recursively. These `@` are separators.
Number blocks in lexical preorder within each function, starting with its body
at zero. Skip nested function bodies and restart inside each. Thus
`p:lib:f@0.helper`, `p:lib:g@0.helper` and `p:lib:f@1.helper` have distinct
goals. Use the resolved owner for calls and `--root` too.

The separators are `/` between the four parts and `:` within an owner.
Percent-encode either byte, `%`, `@`, `#` and a space inside a component
as UTF-8. The Core position `+3:5/22` is written `+3%3A5%2F22`. Write a Core
site as `RULE@POSITION`, then `#K` for a repeat counter above zero, then any
suffix. Omit `@POSITION` for a site without one. The second precondition of
a call is thus `sem.desugar.call@+3%3A5%2F22.requires.1`. An owner used as
an identity, as in `inclusion/shop:laws:debit`, keeps its own colons.
Use `root` for a whole declaration. Spans locate source. Neither spans nor
IDs establish unchanged meaning. Report these spans:

| Row | Span |
|---|---|
| Declaration `root` | The declared name. |
| `domain` and `inclusion` | The operation's declared name. |
| Clause, including `init`, `preserve` and `descent` at a clause | The clause keyword, or `ghost` before it, through the last expression token. |
| Partial operation in logic | That operation's expression. |
| Core site, with any premise or argument invariant there | The site's expression, such as the whole call. |
| Invariant at `return.N` | The `return` statement or the tail expression, or the function's name if the body has neither. |
| Invariant at `return.all` | The function's name. |
| `startup.requires.N` | The clause, as above. |
| `binding` and `step` | The whole statement. |
| `application` and its `premise` rows | The lemma call, without `proof` or `apply`. |
| `loop.N.root` and `exit` at `false` | The loop keyword. |
| `exit` at `break.N` | The `break` statement. |

Count from zero in lexical order within the owner, excluding nested
owners, separately per kind, before erasure or optimization. Count ghost
and executable clauses together (`requires.N`, `ensures.N`). Number
loops `loop.N` in preorder, then invariants within each loop. Use
`entry`, `header`, `back.N` (fallthrough first if present, then each
`continue`), `false` and `break.N` as edges. Count a labeled `continue`
or `break` under the loop it targets, in lexical order with that loop's
own. Qualify other inner sites by their own loop, even in nested loops.

Give each invariant one `init` row and one `preserve` row per back edge. An
`exit` row establishes the facts that the code after the loop may use: the
invariants and the false guard at `false`, or the path facts after cleanup at
`break.N`. It is required at every level. At `--aorte` it exports only the
invariants enabled in the selected mode. Any other invariant it uses needs its
`init` and `preserve` rows as support. Checks after the loop keep their own
rows and cite it. For example, take a loop whose body has one `continue`, one
`break` and a reachable end, with these clauses:

```andlang-fragment
invariant i <= xs.len()
invariant i == 0 || xs[i - 1] > 0
decreases xs.len() - i
```

Its complete loop rows are as follows, where braces list alternatives and
`EDGE` is `entry`, `back.0` (the end of the body) or `back.1` (the
`continue`):

```text
init/loop.0.entry.invariant.{0,1}
preserve/loop.0.{back.0,back.1}.invariant.{0,1}
clause-defined/loop.0.EDGE.invariant.1.expr.5.bounds.0
clause-defined/loop.0.EDGE.invariant.1.expr.7.range.0
descent/loop.0.{header,back.0,back.1}.decreases.0
clause-defined/loop.0.{header,back.0,back.1}.decreases.0.expr.0.range.0
exit/loop.0.{false,break.0}.root
```

Checks in the guard and body are ordinary `site-safe` rows. Replay must
rebuild exactly this list.

| Judgment | Kind and identity |
|---|---|
| I | `site-safe` at each body check and `call-permitted` at each call with preconditions. Use the [Core site](../../design/contract-pilot.md#2-identities) (rule, relative position, repeat counter). Append `.requires.N` for each callee premise. For process startup the identity is `startup.requires.N`. |
| I | `clause-defined` at each partial operation below. `clause-holds` at each `ensures.N`, including lemma conclusions, and at each type invariant qualified by its boundary: the Core site of the construction or call, or `return.N` for each normal return in lexical order (`return.all` for a [provider without a body](#roots-and-laws)). Then append the value's place, the declaring type and `invariant.K`. The place is `constructed`, `arg.N`, `result` or, for a final `mut` parameter, `mut.N`. `N` is the zero-based parameter position. Append `.field.NAME` for a record field, `.each` for the elements of an array or slice and `.variant.TAG.payload.P` for a variant's payload at position `P`, repeating as needed. A path with `.each` is one goal over every index in bounds. A variant path applies while that tag is active. A witness gives the actual indices and tags. The invariant's definedness rows use the same prefix. Two arguments of one type therefore have separate rows. |
| I | `frame`, `termination` and `no-panic` at each executable function's `root`. `coverage` at `root` only for a function, method, type or lemma that uses an unsupported feature. |
| I | `helper-function` at `root` for each helper used in logic (§19.8). Require the functional summary and its implementation proofs. A missing or demonstrably insufficient summary gives `uncovered:insufficient-summary`. Keep inconclusive searches `unknown`. |
| I | `annotation` at `loop.N.root` for each unannotated `while`. For annotated loops use `init` and `preserve` at `loop.N.EDGE.invariant.M`, `exit` at `loop.N.EDGE.root` for each continuation, `descent` at `loop.N.EDGE.decreases.0` for the header and each back edge, or at `loop.N.root` for a missing measure where descent is required. |
| I | `binding` at `ghost.N` for the frozen value equation. `step` at `step.N` for the proof state transition. `application` at `call.N` for each lemma statement or `apply.N` for each backward application. `premise` at that application plus `.requires.M` for each instantiated premise. |
| A | `inhabited` and `feasible` at `root`. `determined` at `root` only for an operation with an attached requirement or one the policy names. `domain` (nonempty required domain) and `inclusion` at the attached law's full owner under the operation. `defined` at each partial operation in the public relation, and at each type invariant of a value that a clause there constructs or passes to a helper. |
| R | `defined` at the same places in a law, `law` at each `ensures.N` and `service` at the requirement's `root`. `coverage` at that `root` only if the requirement uses an unsupported feature or its independence check lacks a body. |

Classify the Core check sites as follows. Machine checks and built-in
assertions owe `site-safe`. When one site makes two checks, as signed
division does, append `.nonzero` and `.range` for separate rows. A call owes
`call-permitted` if its callee has preconditions. A failure inside the
callee belongs to the callee's own rows and to the caller's `no-panic`. An
explicit panic has no `site-safe` row. `no-panic` covers it. A postcondition
or invariant check is the `clause-holds` row of its clause.

A lemma's `clause-holds` row has no body run. It quantifies over all typed
arguments that satisfy the lemma's premises. Only a requirement's
`ensures` gives an R `law` row.

For definedness start with the clause, ghost binding, step or lemma call ID
suffix. Qualify loop expressions by loop and evaluation edge. For each partial
expression append `.expr.N.RULE.K`, numbering expression nodes in preorder
from the outer expression. For calls visit a receiver and then the arguments
in order. Count literals and names. Do not count parentheses, the callee's
name, a binder or nodes the compiler inserts. Count repeated checks of the
same rule there with `K`. Thus one signed division at node 3 needs both
`expr.3.nonzero.0` and `expr.3.range.0`. Use `bounds` for indexing, `range`
for overflow and narrowing, `prefix` for sum length and `capture` for copying.
Record the linked Core sites where present. An erased call has no Core site:
use the clause's prefix with `.expr.N.call.0`, and `.expr.N.construct.0` for
an erased construction. Append `.requires.M` to the call's site for each I
`call-permitted` row, and the boundary path to either site for a type
invariant. In A and R the `defined` row for premise `M` of a helper call is
`.expr.N.requires.M`, with no `K`. For a type invariant at a construction or
helper argument it is `.expr.N`, then the boundary path, as in
`ensures.0.expr.6.constructed.p:lib:type@Positive.invariant.0`. Partial
operations inside that invariant get `defined` rows with the same prefix, as
they get `clause-defined` rows in I. Thus in `ensures ghost ok(result)` the I
row for the first premise of `ok` ends in
`ensures.0.expr.0.call.0.requires.0`, and the A row in
`ensures.0.expr.0.requires.0`. In `proof` and `apply` the lemma call is node
zero and its arguments follow in order. A check in an argument of `apply`
takes its prefix from the application, never from the step. Link each `apply`
to its step. For example, after `compute`, the first `apply` is `step.1` and
creates `apply.0.requires.0` for its first premise. A later step records which
goal it consumes. Attach leftovers to the open conclusion or premise. Never merge
checks because they share a span or a proof term.

For example, lower the second `ensures` of `pay.charged` once to a Core
boolean function `Q1(entry,r)` with two checked subtractions. Link the
return check to that function. Generate
`I/pay:lib:charged/clause-holds/ensures.1` as a Rocq `Prop`: for each
well-formed entry satisfying both preconditions, every normal body
completion with `r` that makes `ensures.0` true evaluates `Q1(entry,r)` to
true. Generate definedness goals for both subtraction sites under the same
condition. For `A/pay:lib:charged/determined/root`
apply both clause functions to two arbitrary results at the same entry.
The A statement contains no body. Lower logical clauses to typed terms
in the same semantics. Never replace executable arithmetic with unchecked
logical arithmetic.

In general an I goal for an executable clause assumes only the earlier
executable clauses of its kind, since a check stops at the first false one.
Count them even when the mode disables them. A ghost clause may assume every
earlier clause. Earlier postconditions guard only the evaluation at return,
never an `old` capture at entry. The relation `S` reads all clauses in
declaration order. Take a body that returns 0 with these guarantees:

```andlang-fragment
ensures result != 0
ensures 1 / result == 1
```

Here `ensures.0` is `refuted` and the second clause is never evaluated. Mark
the first clause `ghost` and the division runs at 0. Then
`clause-defined/ensures.1.expr.1.nonzero.0` is `refuted` and the second
clause's `clause-holds` row is `uncovered`. The separate
`clause-defined/ensures.1.expr.1.range.0` still closes, because the
numerator 1 is not the signed minimum.

Generate path conditions between loop headers and exits. Try bounded
computation, case splits, range propagation and linear arithmetic, then
proof-producing cvc5 search on the typed conditions. Instantiate bounded
facts at relevant indices. Permit replayed prefix bounds from element bounds
and `sum(s,0) = 0`. Default search treats other symbolic sums as opaque and
does not enumerate a bounded index to unfold them. A replayed proof found
another way is still accepted. Use Z3 for candidate diagnosis. Neither
`unsat` nor agreement establishes a goal. If search stops, report the
remaining formula and in-scope facts. Edit an invariant, `proof fn` or
`proof` call in `.and` and rerun `verify`. The [batch
example](../../verification.md#check-every-prefix-of-a-batch) uses this
path. Regeneration replaces only generated terms and evidence, never user
source. No edited generated statement can redirect a proof.

The proposed `app1-v1` bundle must contain a manifest indexed by claim
ID, generated Rocq definitions of the checked program and propositions,
proof terms, witness inputs, run records and the report. Record budget
use and unfinished goals separately. Bind each definition to the
resolved source and Core digests it reads, judgment, exact proposition,
profile, target, modes, tools, dependencies and named typed premises.
Separate summary derivations from provider bindings. Bind each local
function to its full lexical owner and resolved Core definition. Replay
must reconstruct the block numbering and call targets. Reject duplicate
IDs. Include the complete selected program in the composition manifest.
Hash versioned, length-delimited bytes with SHA-256. Compare
reconstructed terms and bindings as well as digests.

The manifest is UTF-8 JSON with `schema` equal to `app1-bundle-v1`. Reject
an unknown version or field with exit 3. Its fields have three roles:

| Role | Fields | Replay |
|---|---|---|
| Request | seed roots, law package paths, target, contract mode, level | Read, then resolve again on current sources. |
| Evidence | proof terms, witness inputs, run records, unfinished attempts | Read, then check or rerun. |
| Derived | statuses, spans, dependency paths, attachments, premises, next actions | Recompute. A stored value is only a diagnostic. |

Never store policy or approvals in the bundle. For a digest, encode the
schema version and then each field in schema order, each preceded by its
byte length as an unsigned 64-bit little-endian integer. Sort sets by their
encoded bytes first. A premise has `id`, `kind`, `proposition` and `scope`.
Its `kind` is `external` (elaboration, export, model or tool correspondence)
or `provider` (an exact goal of another selected function, in the same
package or a different one). An approval names the premise digest, the claim
and the approving policy.

This section fixes what the manifest means. Its bytes freeze with D022,
together with a closed schema that gives field order and nested encodings,
test vectors and malformed examples. Claim no exchange between independent
producers and checkers before then.

Independent replay must reconstruct the inventory and goals from the
selected sources under pinned tools. Check proof terms at those exact
types in Rocq, including the argument connecting path conditions to Core
runs. Audit the transitive assumptions of every root. Encode open
premises as explicit hypotheses with identities and propositions. Reject
holes, unauthorized axioms, circular dependencies, ambiguous bindings
and substituted goals. Expose any unproved elaboration, export or model
correspondence as a premise. This claim ends at checked Core. Transfer
to an artifact needs the [§20 evidence](20-semantics.md).

Reconstruct **every** row, including its status, span, dependency path,
premises and next action. Never accept a stored report as evidence. Recheck
coverage and policy. For an unfinished script check the recorded steps and
rebuild its pending goals, but run no tactic to supply a missing step. Only
`verify` searches. Rerun submitted witnesses, including candidates, without
searching for new ones. Bind a run to the entry, typed arguments, harness,
mode, program and ordered trace through calls, branches, cleanup and the
claimed site. Compare values and outcomes, including all alternative clause
evaluations. Classify the result by what was submitted and what replay did:

| Submitted | Replay | Result |
|---|---|---|
| Proposed entry or trace | Confirms the failure | Confirmed [negative evidence](#negative-evidence) |
| Proposed entry or trace | Completes without that failure, or differs from the trace | `candidate`. Show the mismatch. |
| Any witness | Refused, skipped or out of budget | `candidate`. Record the refusal or limit. |
| Claimed confirmation | Completes with a different result under identical inputs | `tool-error` |
| Any witness | A replayed proof closes the goal and no run confirms the failure | `proved` or `conditional`. Keep the candidate as a secondary record. |
| Confirmed failure | A replayed proof closes the goal under the same premises | `tool-error` |
| Unfinished proof attempt only | None | `unknown` |
| Nothing | None | `uncovered` |

A run record that does not match its digest is also a `tool-error`. Replay
cannot tell an edited record with a recomputed digest from a wrong proposal,
so it treats that record as submitted. Retain both records of any
contradiction. A row with status `candidate` gives exit 1 and a `tool-error`
exit 3. A candidate kept only as a secondary record changes neither.

### Negative evidence

Run executable code and clauses with `andlang interp` under the selected
semantics. Use a checked harness for library calls. Evaluate disabled
clauses separately on recorded states and label those checks. Evaluate
proof-only clauses in Rocq. For mixed runs replay the interpreter trace
in Rocq, compare executable states and reconstruct snapshots, ghost
bindings and loop visits where they occur. Never accept a supplied ghost
state.

For abstract A or R observations invoke the clause functions directly.
Keep the entry and snapshots fixed, substitute only the observation and
recheck the frame and all applicable clauses with the same evaluators.

For A `determined`, require one actual normal return and one distinct
alternative if **any** `requires` or `ensures` is executable. This includes
executable admission with only ghost guarantees, even with runtime checks
off. Check admission once and both observations against the full relation.
Only when all clauses are proof-only may Rocq check two abstract
observations without a body run. A missing required return or either
evaluator's refusal leaves the proposed pair a `candidate` (exit 1).
The proof of determination still quantifies over all allowed observations.

| Claim | Required negative evidence and status |
|---|---|
| I | `refuted` for a reproduced failure on a path in the goal's domain, including a false ghost invariant on the corresponding visit. A finite timeout cannot refute termination. |
| A `inhabited` or `domain` | `vacuous` only after Rocq proves no well-formed entry satisfies `P` or the named `D`, respectively. An unsuccessful search proves neither. |
| A or R `defined` | `refuted` for a reproduced trap, undefined operation or false type invariant at the precise site under the guards that apply where it is evaluated, even on an abstract result. Only entry guards apply to an `old` capture. |
| A `inclusion` | `uncovered:narrowed-domain` for one well-formed entry with `D` true and `P` defined and false, as in the [adequacy model](../../../formal/cases/adequacy/README.md#what-a-diagnostic-must-distinguish). Show the entry and the rejecting clause. |
| A `feasible` | `refuted` only for a checked admitted entry and a replayed proof that every possible observation makes some `ensures` evaluate to false. A clause that is undefined there belongs to `defined` and does not count as false. One rejected result cannot exclude all others. |
| A `determined` | `weak` for two distinct observations confirmed as above at one admitted entry. |
| R `law` | `weak` for one checked `D` and `P` entry and one `S` observation that satisfies the law's earlier `ensures` and falsifies this one. Even the unique allowed result can be wrong. No second result or body failure is required. |
| R `service` | `refuted` for a reproduced run of the provider from an entry satisfying `D` and `P` that fails before returning, or that returns an observation outside `S`. Evaluate ghost clauses on that observation in Rocq. A timeout cannot refute it. Without such a run, an open or refuted provider goal leaves it `uncovered`. A `D` entry that `P` rejects is a gap in `inclusion`, whether or not runtime checks stop the call. |

These rules follow [D028 §2.3](../../roadmap/formal-plan.md#23-what-counts-as-evidence)
as amended for #267. Do not infer any I failure from an A or R result. A
confirmed run is evidence about the checked Core that ran. While a premise
such as source elaboration is open, it says nothing further about the source.

An empty or inconsistent domain makes implications true without showing
anything useful. Credit a goal only when each prerequisite below is `proved`
or `conditional`. Every goal also needs the definedness rows of the clauses
it reads.

| Goal | Prerequisites |
|---|---|
| A `feasible` | `inhabited` |
| A `determined` | `inhabited`, `feasible` |
| A `inclusion` | `inhabited`, the requirement's `domain` |
| R `law` | `feasible`, the requirement's `domain` and `inclusion` |
| R `service` | the requirement's `domain` and `inclusion`, the provider goals above |

If a prerequisite has any other status, including `unknown`, report the goal
`uncovered` and name the prerequisite. Keep a replayed proof of the bare
implication as a secondary record. With `ensures false`, for example,
`determined` and every `law` have such proofs, yet both stay `uncovered`.
Confirmed negative evidence about the goal itself still counts.

Take a witness entry from a run that a real caller reached, or build it in the
checked harness. A harness is an ordinary caller. It uses public constructors
and operations under the normal visibility, ownership and invariant rules,
with the selected target, mode and provider. Replay the whole construction.
The harness is setup outside the selected graph, so it may also borrow a whole
initialized array as a slice with `a[..]`. Check and replay that borrow like
the rest. This does not admit slicing in a selected declaration. Never
fabricate a state or assume what a constructor returns. Label the entry as
built by a harness: it refutes a claim about every admitted entry, and does
not show that the application reaches that state. If neither source can
produce the entry, as with some private callees, keep a `candidate`.

### Commands and reports

These invocations describe the proposed driver interface. Use the
current package and resolved dependency graph. `claims` enumerates
without search. `verify` searches and replays. `proof replay` only
checks the named bundle against the current selection and sources.

```sh
andlang claims --baseline=/ci/shop.base --format=json
andlang verify --contracts --root=shop:lib:receipt --budget-ms=5000
andlang verify --total --strict --baseline=/ci/shop.base --bundle=debit.av --format=json
andlang proof replay debit.av --strict --baseline=/ci/shop.base
```

Both development and strict runs use `app1`. The table lists
all options. A dash means reject the option. Only `--root` and
`--law-package` may repeat.
Reject conflicting levels, extra operands and unknown options (exit 2).

| Option | `claims` | `verify` | `proof replay FILE` |
|---|---|---|---|
| `--format=text` or `--format=json` | text by default | same | same |
| `--baseline=FILE` | compare | compare | compare |
| `--root=OWNER` | union, default below | same | inherit only |
| `--law-package=DIR` | add to law index, default none | same | inherit only |
| `--target=TRIPLE` | configured target, else host | same | inherit only |
| `--contract-mode=all`, `safety` or `none` | default `all` | same | inherit only |
| `--aorte`, `--contracts` or `--total` | full inventory, no level flag | default `--aorte` | inherit only |
| `--budget-ms=N` | - | search, default 5000 | - |
| `--replay-ms=N` | - | default 30000 | default 30000 |
| `--bundle=FILE` | - | save even incomplete results | - |
| `--strict` | - | requires baseline | requires baseline |

The baseline file holds the protected `claims` inventory and the policy. The
policy may name operations that owe `determined` without a requirement.
Given that baseline, `claims` lists those rows for the operations it
selects. `verify` and `proof replay` require them from `--contracts` up, in
development too. At `--aorte` they are `not-requested` in development and
`uncovered` under `--strict` (exit 1), even if the policy's minimum level is
`--aorte`. Without a baseline only attached requirements select them.

Replay inherits the recorded root selection (default or filtered), law
package directories, target, contract mode and level, never approvals.
Resolve them again on current sources.

Budgets count wall milliseconds per goal per phase. Use nonnegative decimal
integers. Charge candidate generation to search, reruns and proof checking to
replay. Zero on a needed phase counts as exhaustion. Record an exhausted proof
phase as an unfinished attempt, even with no steps, and report
`unknown:timeout` (exit 1), even during replay. If a proposed witness was left
unchecked and nothing else decides the row, it is `candidate` and records the
timeout. `claims` runs neither phase. Reusing a goal completed in the same
session charges nothing, so it can pass with a zero budget. `proof replay` and
`--strict` never reuse one.

#### Roots and laws

From `pay`, check the law in `shop` without making `pay` depend on its
client:

```sh
andlang claims --law-package=../shop --baseline=/ci/pay.base
andlang verify --law-package=../shop --root=pay:lib:charged --total --bundle=pay.av
andlang proof replay pay.av --strict --baseline=/ci/pay.base
```

Resolve each `DIR` from the current package directory. It must name a
package with `andlang.toml`. Resolve it as a separate root alongside the
current package for the same target. Follow manifest dependencies only
(`shop` imports `pay`, never the reverse). Reject invalid command-line
paths, invalid manifests and package cycles [mod.cycles] with exit 2.
Merge identical instances.

A package names its law modules in the inactive `[verify]` table of
[pkg.manifest]:

```toml
[verify]
laws = ["laws"]            # module names under src/, as in [mod.file]
```

After target selection the driver supplies an explicit file set: the modules
reachable by import from each package root, plus the listed law modules and
their imports. Never scan a directory for laws, as the [module
rules](../../design/protocols.md#example-attachment-illustrative-syntax)
adopted by D028 require. A listed module that is missing or invalid gives
exit 2. If a module outside the file set declares a requirement, it has no
effect. Read the `laws` list only from the current package and each
`--law-package`. Index only requirements declared in those packages. A
requirement in an imported module of any other dependency is checked as
source but attaches nothing, so adding a dependency cannot add a law. To
apply it, name that package with `--law-package`. Ordinary builds ignore
the table.

`verify` reads provider sources from the resolved dependency graph and puts
their evidence in the application's bundle. Replay rechecks that evidence
against the same providers. A dependency may supply only its interface. Its
clauses are then usable, rows that rely on them are `conditional`, and each
required provider goal is `uncovered:missing-provider` (exit 1). Verifying
or replaying that package in another command does not change this result.

For a selected function supplied only by its interface, require the rows that
its declaration determines. These need the body, so each is
`uncovered:missing-provider`:

* `frame`, at every level.
* `clause-holds` and the definedness rows of each postcondition, at the level
  that selects the clause. Definedness of an `old` capture is excepted below.
* `clause-holds` and the definedness rows of each type invariant on the
  result and the final `mut` parameters, at every level and in every contract
  mode. Use `return.all` in place of `return.N`.
* `termination` and `no-panic`, at `--total`.
* For a helper used in logic, `helper-function` and its totality rows, at the
  level that uses it.

List no body sites, loops or private calls. The interface is enough to check
the definedness of preconditions and of `old` captures, and the A rows, so
check those as usual. A declaration that itself uses an unsupported feature,
such as an `f32` parameter, keeps its `coverage` row with status
`unsupported`. When the source arrives, one row per normal return replaces
`return.all`. That is a body check, so the change of ID needs no approval
([second pass](#changes-and-approval)).

Importing a separate provider bundle is deferred. `std` follows the same
rules and is never an implicit law package.

Resolve names within each module under [mod.import]. Index each law by
its exact resolved operation, including package instance. A namesake in
a different instance never matches. Adding a law package changes neither
ordinary build roots nor the default verification seeds.

Default roots are the current package's public functions and methods,
executable `main` if present and all its requirements. `--root` replaces those
seeds with named functions or requirements in the index. Under `--strict` it
can only add to the default and protected selection. Unknown or ambiguous
command-line names give exit 2. Close the selection in both cases. Follow the
calls in executable bodies, including their providers, and those helper and
lemma references whose clause or proof the [level](#levels) selects. From each
selected declaration also follow the types in its signature, bindings,
constructions and selected expressions, through aliases, fields, elements and
payloads. Include the invariants of each type reached and the helpers they
call. Give an unsupported type the `coverage` row of the declaration that
spells it, not of one that only names that declaration. For `pub copy struct
Sample { pub v: f32 }` and `pub fn consume(s: Sample) {}`, `Sample` gets the
row, and the goals of `consume` that need it are `uncovered` with the path to
it. Add each law's target and **every** law attached to each reached
operation, across packages. Repeat until unchanged. A declaration reached only
through a reference that the level defers owes no rows yet, not even
`coverage`. A baseline comparison follows the references of every level. Do
not pull unrelated dependency exports into the selection. List the actual
attachments, including an empty list for a public function without a law.

Record normalized package paths relative to the current package, resolved
instances, file sets and attachments in the inventory and bundle. Replay
rebuilds this index. A missing recorded package or changed binding makes
the bundle stale (`uncovered`, exit 1). Compare the full default inventory
against the baseline even under filters. Protect the law package set and
bindings as well as the laws. Apply approved changes before checking gaps.
A still-required law missing from the index or attached elsewhere leaves
its required rows, and a `determined` row that only it selected,
`uncovered:missing-law` (exit 1 for verification).
A protected operation that no longer exists gives `uncovered:missing-root`
(exit 1). If a listed law still names that operation, the law fails to
resolve and the command exits 2.
A present, excluded law outside a development selection is `not-requested`.
Without a baseline an empty list creates no R goal. The driver cannot
detect an omitted law package from executable imports alone.

#### Levels

Select these cumulative obligations throughout the closure. The selected
sources, target, contract mode and level fix the **required** rows before any
search. `claims` lists these rows, and the baseline compares them. A clause is
selected from the level that requires its definedness rows. From that level,
for each helper it calls, require `helper-function`, the helper's body proofs
and the call's permission rows, even if the call is erased. The helper must be
total, so at that same level also require its postconditions, `frame`,
`no-panic`, `termination`, `descent` and measure definedness, and the same for
every helper those proofs use. Otherwise a helper called only in a ghost
postcondition is first required at `--contracts`, and one called only in a
measure at `--total`. For example, if `requires ok(b)` calls a helper whose
loop has `decreases rank()`, both `ok` and `rank` are required at `--aorte`.
Check all preconditions at selected calls, even when their runtime checks are
off.

A derivation may also cite a claim outside that set, such as a lemma or
a disabled postcondition at `--aorte`. Report each cited claim and its
own prerequisites as **support** rows. Replay finds them in the checked
proof terms, never in the stored report. An open support row gives exit 1.
The row citing it is `conditional` on a provider's promise (§19.6) and
`uncovered` for anything else. A different derivation may close that row
without the citation. Support rows never replace a required row and
need no intent approval. Never assume an unselected guarantee, helper,
lemma or invariant without its proof.

| Level | Obligations added |
|---|---|
| `--aorte` | Every I and R `coverage` row in the selection. I `annotation` for every unannotated `while` in any mode, `site-safe` for machine checks and enabled assertions, `frame`, body and startup `call-permitted` including ghost premises, and `clause-defined` for all function preconditions and enabled checks. In every mode include `clause-defined` and `clause-holds` for type invariants at every boundary. Include `clause-holds` for enabled executable postconditions, `init` and `preserve` for enabled loop invariants, and one `exit` for each reachable `false` or `break.N` continuation of each annotated loop, even if no check follows. |
| `--contracts` | Remaining I `clause-defined`, `clause-holds`, `init` and `preserve` for disabled and ghost clauses, plus `binding`, `application`, `premise`, `step` and all lemma checks. Add all A goals and R `defined` and `law`. Leave measure definedness to `--total` unless a helper's totality needs it earlier. |
| `--total` | I `descent` and measure definedness, `termination` and `no-panic` (including explicit intentional panic). Add R `service`. |

Enabled means [contract.check] in the selected mode. A false enabled check
or a panic evaluating it matters even at `--aorte`. A reproduced panic on an
admitted run refutes `no-panic`. It refutes `service` only at an entry in
that requirement's `D` and `P`. A panic elsewhere leaves `service`
`uncovered`, and an unreachable one refutes neither. Rows marked
`not-requested` are informational. Only required rows, support rows and
policy failures affect the exit code. Under `--strict` every selected or
protected law also requires its `law` and `service` rows, and a policy
cannot set a minimum level that waives them:

| Level | Development | `--strict` without a law | `--strict` with a law |
|---|---|---|---|
| `--aorte` | Close the level's rows. List `law` and `service` as `not-requested`. | Close the level's rows. Exit 1 if the policy requires a higher level or names a selected operation for `determined`. | `law` and `service` are `uncovered`. Exit 1. |
| `--contracts` | Close the level's rows. List `service` as `not-requested`. | Close the level's rows, including any `determined` row the policy names. Exit 1 if the policy requires `--total`. | `service` is `uncovered`. Exit 1. |
| `--total` | Close every row. | Close every row. | Close every row. |

A development run at `--contracts` can therefore exit 0 having established
a law only for normal returns.

#### Reports and exits

Emit UTF-8 JSON as in the [guide](../../verification.md#read-a-report-without-a-bundle).
Include `schema`, `command`, `profile`, `target`, `mode`, `level`, `roots`
(seed owners), `law_packages` (normalized `path` and resolved `instance`
per supplied package), `attachments`, `inputs` (source graph and Core
digests), `budgets`, `strict`, `changes`, `diagnostics`, `trust` and
`rows`. In `trust` list each external premise with its proposition, so that
a report without a bundle still shows what remains open. Sort rows by the
bytes of their IDs, in text output too. Mark a shortened listing as an
extract.
Emit required and support rows. Omit higher levels and unrelated roots
unless a baseline comparison lists them, except the `law` and `service`
rows of each selected law. Mark permitted exclusions `not-requested`
and strict coverage gaps `uncovered`.
Use `null` for inapplicable budgets and level, arrays for lists even
when empty. For a preselection failure use null selection fields and
empty rows. `claims` rows carry ID, span, meaning digest, dependencies
and required scope instead of verdicts. Report changes with old and new
digests (null for absence), affected readers and policy disposition.

Verification rows use the [debit
fields](../../verification.md#prove-the-debit-in-another-package-proposal).
Use one-based line and byte column and byte length. Add `reason` and owner
`path` for failures, `witness` for concrete counterexamples and `remaining`
for open formulas. A row that uses summaries has `providers`: a list with
each provider goal's ID and its status in this report, for calls within a
package too. Text shows the same ID, span, status, evidence, premises and
next action. Resolve `goal`, `theorem`, `run` and premise references in the
manifest. Without `--bundle` check the same in-memory manifest and print
run-local references. Retain no replayable file. The report alone cannot
serve as a bundle.

Use the [§2.7 statuses](../../roadmap/formal-plan.md#27-one-report-vocabulary).
Apply the [prerequisites](#negative-evidence) first: a blocked goal cannot
be `proved` or `conditional`. When several statuses then apply to one goal,
report the first of these and keep the others as secondary records:

1. `tool-error`
2. `refuted`, `weak` or `vacuous` with confirmed evidence
3. `proved`, then `conditional`
4. `unsupported`
5. `uncovered`
6. `candidate`
7. `unknown`

A replayed proof and a confirmed counterexample contradict each other
only under the same premises. A `conditional` row whose premise is
refuted elsewhere is no contradiction. A failed call or inadequate
summary leaves its dependent inference `uncovered`. Preserve independent
summary proofs.

| Status | Condition and response |
|---|---|
| `proved` | Replay closed the exact goal. |
| `conditional` | Replay checked an implication. Name every open premise and provider. |
| `refuted`, `weak`, `vacuous` | Show the [negative evidence](#negative-evidence) and repair site. |
| `uncovered` | Missing guarantee, obligation or required evidence. A well-formed bundle for different inputs is stale. Regenerate it. |
| `candidate` | Proposed witness only, including interpreter refusal or failure to confirm a conjecture. Show the refusal or mismatch. |
| `unknown` | Exhausted budget, inconclusive theory or incomplete proof. Report the limit or missing step. |
| `unsupported` | Feature outside the profile. Identify the first use. |
| `tool-error` | Corruption, crash, invalid proof, a run record that fails its digest or a substituted goal under claimed current inputs. Preserve both sides of a contradiction between checked evidence and a run under identical premises. |
| `not-requested` | Outside selection only. Never use for missing required evidence. |

Exit 2 for invalid source, usage errors or an unreadable or invalid
baseline. Exit 3 for tool errors. Otherwise exit 1 for any required or
support row outside `proved` or `conditional`, missing required coverage or
strict refusal. This includes refused witnesses, stale evidence and timeouts.
A missing bundle has no selection to inherit: emit a command diagnostic
`uncovered:missing-bundle`, no rows and exit 1. Malformed evidence gives
exit 3. Otherwise exit 0. `claims` exits 0 for a successful comparison,
even with deletions. It never enforces policy.

### Changes and approval

Follow the [required edit loop](../../design/formal-verification.md#63-incrementality-operating-cost-and-coverage).
After failure retain each completed independent node. On retry resume
pending goals and redo only invalidated work. Matching completed goals
must incur zero repeat search or replay in the same development session.
A session is the life of one driver process with an unchanged checker. It
may serve many `verify` commands. A new process starts a new session and
replays any stored proof before using it. Within a session, a goal whose
sites moved but passed the remapping check below counts as unchanged.
Explicit replay always rechecks. Verify identities and premises before
reusing proof objects across worktrees. Never accept a cached verdict
in CI.

| Change | What must run again |
|---|---|
| Private body fix, identical promises | Recheck changed body, rebuild affected object and relink as needed. Renew provider proof and composition. Reuse caller search, even after the provider failed. |
| Tactic only | Check changed derivation and refresh bindings. Rebuild no executable object, unless the edit also moves an observable position. The span row then applies as well. |
| Helper body, same summary | Prove the helper again. Rerun witnesses that execute it and proofs that unfold its definition. Reuse proofs that read only its summary. The protected digest of each claim that resolves to it changes and needs review. |
| Clause, helper summary, effect, witness or ABI | Invalidate actual readers transitively. Report the call that loses admission. Rebuild executable readers only for changed executable inputs. |
| Span or local rename | Refresh locations. Rebuild the object if an observable position moved, such as a panic site. Reuse unchanged identities and terms. Check a consistent remapping of slots, successors and arguments before replay against regenerated Core. Reject unmatched bindings. |
| Solver, seed, options or budget | Invalidate affected search attempts. Retain independently checked unchanged terms. Retry timeouts with the new budget. |
| Target, mode, model, generator, checker or kernel | Regenerate affected goals and recheck evidence under the new inputs. A width-dependent proof cannot cross widths without justification. |

A Core position is a locator. When only positions move, match old and new
sites by owner, rule and order within the owner, and require equal resolved
Core at each match. Otherwise treat the site as removed and added.

Record actual reads including unsuccessful resolutions. Revalidate changes
to file sets, dependency candidates, features and policy. Compare resolved
claims against the protected merge base, using a pinned checker and policy
outside the candidate. Include roots, domains, observers, helper bodies,
outcomes, provider bindings, premises and required goals. Show affected
callers even when a clause's spelling did not change.

For example, a body edit that restores the fee invalidates the provider's
I evidence. Resume from that failure. Leave `determined` and the caller's
summary derivation alone. Changing `return x` to `return x + 0` in a helper
used by `ensures` keeps its summary. Prove the helper again and report the
contract's changed digest for review. Client proofs that read only the
summary stand. If the summary changes, recheck A and the client even when
their source files are unchanged. For a concrete [maintenance control](../../evals/proof-maintenance.md#cases),
change an index guard to accept the length. A replayed access at that
index refutes safety even if the next word is allocated.

For `--strict` the driver enforces [protected
intent](../../design/protocols.md#5-protect-intent-across-agent-edits) on the
resolved merge result. Require an externally authenticated merge-base `claims`
inventory and policy. Pin target, contract mode, minimum level, required
roots, operations that owe `determined`, law packages and attachments,
provider policy and exact premise approvals. Compare in two passes:

1. Protect public promises, required laws and their resolved meanings. Require
   independent approval of the exact difference for additions (including new
   public roots and external laws), deletions, replacements, weaker or
   re-scoped promises, new premises and uncertain changes. For a provider's
   contract, policy may allow a replayed strengthening: old admission implies
   new admission and every new behavior there meets the old guarantees,
   including effects and service. It cannot add a premise. A changed
   requirement always needs review. Renaming or moving a public operation or
   requirement counts as a deletion and an addition. An approved deletion
   retires just the named requirement and a `determined` row that only it
   selected. An approved replacement requires its successor.
2. Regenerate obligations for the entire candidate default selection
   plus surviving protected roots and replacements. Require coverage at
   the policy level or higher even with filters. A removed body check
   or proof step need not keep its old ID. A new one needs fresh coverage.
   Derivation changes alone need no intent approval.

Replay independently from clean inputs. Accept only `proved` or
`conditional` with external approval for that claim and every transitive
open premise. A missing provider proof leaves a required provider row
`uncovered`, even when the client implication checks. No premise approval
can discharge it. An open goal of the selected program is never an
external premise. Reject a selection or policy mismatch with exit 1.
Neither a development pass nor a candidate-supplied approval binds CI.
