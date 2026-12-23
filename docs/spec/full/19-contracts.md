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
- `requires(safety)` may only appear on `unsafe fn` (E1103).
- An `unsafe { }` block that calls an `unsafe fn` is where the caller takes
  responsibility for its safety contract; tools check exactly these call
  sites (tier 2).

## 19.5 Checking modes [contract.check] [core]

| Mode | Checks | Default for |
|---|---|---|
| `--contracts=all` | every `requires`, `ensures`, `invariant` and safety clause | debug and test builds |
| `--contracts=safety` | only `requires(safety)` | release builds |
| `--contracts=none` | no contract clauses | explicit opt-out |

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
  strengthen `ensures`, never the reverse (E1104 when the compiler can see
  the clauses differ syntactically; otherwise checked dynamically by
  checking both).
- Under the `@stable` ABI, contracts are part of the ABI contract
  ([abi.stable]).

### Proposed application interface [contract.summary] [experimental]

This subsection and §§19.7, 19.8 and 19.10 propose the `app1` profile.
The proposal is inactive. Its rules would govern conformance on adoption.
They add no current obligations to [contract.check].
See the [payment cases](../../verification.md#prove-the-debit-in-another-package-proposal)
and [review decisions](../../design/application-verification.md).

A public function in the selected graph must declare `effects(...)`
before its clauses. List zero or more distinct `mut` parameter names.
Each permits writes anywhere in that borrowed root. `effects()` permits
none. All parameter roots may be read subject to ownership. Modes
specify transfers. No ambient service, allocation, escape, callback,
wait or I/O is permitted. A local assignment is private unless it writes
through a borrow. The list makes no promise about panic or termination.

Infer private effects from direct writes and callee allowances mapped
to actual roots. Iterate to the least fixed point for undeclared bounds.
At **every** call use the declared allowance if present, otherwise the
private inferred bound. Use only declared clauses, even locally. Absent
preconditions admit every well-formed input. Without guarantees, callers
know only the types, invariants and frame. Predicate helpers need a
functional summary (§19.8).

Check each body against its write bound, including explicit private
allowances. A write outside the bound needs a confirming run for
`refuted`. Missing public bounds leave the frame `uncovered:missing-effects`.
Assume all writable roots at such calls.

Include cleanup, trait targets, callbacks and foreign edges even when
verification will reject them. An unresolved edge contributes all
effects (`unsupported:unknown-effect`, with call chain).

[Formal plan §6, rule 1](../../roadmap/formal-plan.md#6-the-v09-specification-subset)
relies on ownership to bound what a call can touch, so clauses need no
frames. Approve one departure for `app1` beyond the effect summaries
in [#212](https://github.com/acoliver/andlang/issues/212): require a
public write declaration even when it repeats the mode bound. It may
narrow that bound, never widen it. For `mut a` and `mut b`, `effects(a)`
permits writes to `a` and promises no writes to `b`.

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
more boolean `invariant` clauses followed by one integer `decreases`
expression. Both see the bindings in scope just before the loop.
A body local cannot appear there. `invariant ghost` permits proof-only
values. The measure is proof-only. Ordinary invariants use executable
expressions. On activation, check them in `all` mode in declaration
order before every guard, including the last. Assertions retain
[contract.check] in every mode.

With no clauses, a `while` parses. Inventory one missing annotation at
the `while` token: `I/OWNER/annotation/loop.N.root`. Even `while false {}`
under `--aorte --contract-mode=none` gives `uncovered:missing-annotation`
on verification (exit 1). Keep independent body checks and mark dependent
goals `uncovered`. Do not invent invariant or measure clauses.
An invariant without a measure or a measure without an invariant is a
syntax error (exit 2, no verification rows).

For each annotated loop generate the following I obligations over the
checked control-flow graph. Record the loop site and edge for each goal.

1. Establish each invariant on entry without assuming it. Check its
   definedness before its truth. Earlier established clauses may guard
   later ones.
2. Forget the values of all places the loop may write. From the
   invariants and unchanged facts, prove guard definedness. Check that
   the measure is defined and nonnegative at the header. On the true
   edge retain its value and prove every body check.
3. After cleanup on **each** back edge, including `continue`, reprove
   the invariants and prove the new measure defined, nonnegative and
   strictly smaller than the saved value. Compare in mathematical
   integers after checking machine operations.
4. Prove the continuation under the invariants and false guard. On
   `break` use the actual outgoing facts after cleanup, without adding
   the false guard. Send early returns through the function exit rules.

Guards must not write. The entry value of a checked measure bounds the
number of back edges.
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

For example, a function taking `mut used: usize`, `capacity: usize`
and `count: usize` may declare the following clauses. As in the
[append example](../../design/albite.md#how-a-proof-survives-an-edit),
prove subtraction safe from the first guard. Prove addition safe from
both. The allowed write covers only `used`. A caller retains unrelated
state and learns the exact new length. Preserving buffer contents would
need another guarantee.

```andlang-fragment
effects(used)
requires used <= capacity
requires count <= capacity - used
ensures used == old(used) + count
```

All predicates must be boolean and satisfy [contract.pure]. Generate
separate definedness goals for partial operations in clauses, snapshots
and helper calls. Respect source order, short circuiting and selected
`match` arms. Check `requires` from every well-formed entry reaching it,
even one it rejects. A panic retains its own site and cause.

**Helpers in logic.** A `pure` function may panic. Before using a call
in a predicate or proof, prove its preconditions and require a checked
total function on the helper's admitted inputs. Its declared clauses
must be defined and specify exactly one result per input. Check the body
for termination, absence of panic and effects, and agreement with that
result. Apply this rule transitively, even to private helpers. Reject
circular justification. Use the same function at every occurrence.

For example, `pure fn allowed(x: i64) -> bool { false }` has no `ensures`.
Its summary permits either boolean. If a public function declares
`requires allowed(x)`, report `uncovered:insufficient-summary` on the
helper and `uncovered` on `inhabited` (exit 1). Choosing `true` cannot
witness admission. With `ensures result == false` checked against the
body, Rocq can prove admission empty, giving `vacuous` (exit 1).

**Bounded expressions.** `forall i in lo..hi => p` and `exists` require
`usize` endpoints evaluated once from left to right. Bind a fresh
immutable `usize` only in the boolean body. Evaluate in increasing
order, stopping at the first false or true respectively. For `hi <= lo`
the answers are true and false. Prove definedness at every index reached.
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

`ghost const x = e` freezes an immutable logical value at that statement
for the rest of the lexical scope. Check reads there, even if `x` is
unused. Use `snapshot(xs)` for a slice, initially `[i64]` only. The
result is a `seq` of the current elements. Length and indices use
`usize`. Indexing returns `i64` with the usual bound.
`sum(s,k): int` requires `k <= s.len()`. Define
`sum(s,0) = 0` and `sum(s,k+1) = sum(s,k) + math(s[k])` for `k < s.len()`.
These equations require a checked finite fold in the model.

**Requirements.** A module-level `ghost requirement name(...) for path`
names one direct public operation. Its immutable input binders must match
parameter types by position. Interpret them in the same entry and return
states as the target parameters. Its own `requires` define the required
domain; its `ensures` define an independent law. Both are proof-only.
Resolve the target once. No access to its body, private names or assumed
truth of its clauses is allowed in the law. Observe the entire return
(tag and payload included) and each final `mut` root by structural value.
Require normal service on the domain. For a law spanning calls, name a
client function with a summary and prove its body using the imported
summaries. The law remains a separate R goal.

**Lemmas.** A module-level `proof fn` has immutable logical parameters,
zero or more preconditions and at least one postcondition. All are
proof-only. No result, `old`, mutation or recursive proof dependency is
allowed. Check definedness and prove each conclusion for arbitrary typed
arguments satisfying the premises. Use declaration order for goals.
At `proof path(args)` check the actuals, instantiate by position, prove
each premise here and import the checked conclusions on this path only.
Record the lemma dependency. The statement yields no runtime value.

For the first profile `compute` reduces a goal by the checked definitions
(including one successor of a symbolic sum), then closes by equality or
boolean truth. `omega` proves linear integer consequences with checked
range facts. `apply path(args)` matches an instantiated single conclusion
to the first goal and replaces it with the premises in order. Never drop
actual-argument checks. Steps address conclusions and their subgoals. Generate
definedness, bounds and overflow as separate I goals for automatic
search, including inside `compute`. A step may use those results only
after discharge. Match `apply` by typed structural equality after
substitution and renaming bound variables. No search for arguments or
implicit rewrites is allowed.

Check a script in two phases after activation:

1. The ordinary frontend rejects an empty proof block, a missing
   conclusion, an unknown step name or malformed step, unresolved names,
   bad argument types or arity and illegal erasure. Verification commands
   also reject such source (exit 2). Parse and type-check recognized #170
   steps even when the profile has no verification rule for them.
2. Only explicit verification runs the selected scripts. Stop at the first
   failure. A step with no pending goal gives `uncovered:extra-step`.
   With a goal, a deferred tactic gives `unsupported:tactic`, a mismatched
   or multi-conclusion `apply` gives `uncovered:no-match` and a `compute`
   that does not close gives `unknown:compute` (`unknown:omega` likewise).
   At the closing brace any pending goal gives `unknown:remaining`.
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

For any other resolved operation emit `unsupported` with feature,
span, target and dependency path. Keep the affected goals in coverage.
This includes recursion, indirect calls, returned loans, interior
mutation, unsafe or foreign calls (including wrappers that reach them),
unwind, floats, heap collections, concurrency and unbounded quantifiers.
A declaration or safety annotation supplies no evidence for a foreign
body. Maps and general sequences remain in the [0.9 plan](../../roadmap/formal-plan.md#6-the-v09-specification-subset)
under [#102](https://github.com/acoliver/andlang/issues/102). Floats
remain outside it. [Protocol histories](../../design/protocols.md#1-semantic-core),
obligation transfers, progress under interference and recovery require
separate rules. An invariant over one sequential traversal cannot prove
an eventual response across requests.

### What a call establishes

Evaluate actuals in order. Check initialization, ownership, separation
and every precondition in the resulting state. Map borrowed places to
their actual roots. An ordinary borrow grants read access. Forget prior
facts about allowed `mut` writes unless the summary restores them.
Treat an indexed loan as borrowing the collection; preserve a disjoint
field only with a checked separation fact. `take` transfers ownership.
Do not revive a moved value on return. Prove preservation of initialized
places outside the write and transfer sets, including during cleanup.

The callee assumes the preconditions and visible type invariants. It
must justify every check and effect and establish each postcondition on
every normal return. Prove type invariants at construction and every
observable boundary in [contract.meaning]. Only exclusive, unobservable
internal changes may temporarily break one. Use these exit rules on
both sides of the call:

| Edge | Required reasoning |
|---|---|
| Normal, including `Err`, `None` and early return | Follow ordered cleanup. Import only the summary guarantees instantiated with entry snapshots, return value and final places. Handle, propagate, translate or prove impossible every alternative. Discard requires proof that no duty or required observation is lost. |
| Panic or contract failure | Distinguish a false clause from a panic evaluating it. No normal guarantee applies. Abort skips remaining cleanup and proves neither rollback nor release. Prove absence separately for `no-panic`. |
| Cleanup | Check each scheduled action on each edge where it runs. Account for writes, calls and failure. A cleanup panic takes the panic edge. |
| Divergence or process exit | No return fact. Prove termination separately. Explicit process exit is outside `app1`. An omitted outcome is unconstrained. |

### Generate the obligations

Build the inventory from the selected source graph and checked Core,
independently of any evidence supplied. Keep the three judgments of
[D028](../../roadmap/formal-plan.md#21-three-judgments-never-merged)
separate. Include each dependency needed to use an imported fact.

**I, implementation.** Under admitted entry conditions, prove absence
of failure at each check site on every finite prefix. Include index
bounds, machine range after each arithmetic operation, nonzero divisors
and exclusion of signed `MIN` with `-1` for both `/` and `%`. Use the
target quotient and remainder rules. Generate distinct goals for clause
definedness, truth on return, call permission, frames and loop edges.
Include the broader entry check for precondition definedness in §19.8.
Generate separate `no-panic` (including intentional panic) and termination
goals. Neither follows from an implication about normal return. Report
out-of-model causes such as hardware faults and stack exhaustion.

**A, adequacy.** Check public operations from the public relation alone.
Fix the checked helper functions of §19.8 before forming admission `P`,
required domains `D` or the postconditions and frame `S(e,o)` for entry
`e` and normal observation `o`. Neither an entry nor an outcome witness
may choose helper results. Without a checked definition leave dependent
A and R goals `uncovered`. Check definedness wherever a clause runs,
including on alternative results. Require inhabited `P`, a witness for
each required domain `D` and `D => P`.
For every `P` entry show an `S` outcome exists. For any two such outcomes
prove structural equality of observations. Defer declared partitions,
guard coverage, disjointness and intentional choice. Generate no case
rows from branches inside expressions. Flag unused inputs as advice only.

**R, requirements.** Prove each law for every `D` entry and **every**
normal observation allowed by `S`, using coverage and feasibility above.
Check the independent predicate's definedness too. Require termination
and absence of failure as separate I dependencies for actual service.
A success law must distinguish the required tag: an always-`Err`
contract cannot meet a required `Ok`. A summary implication may stand
when a provider fails. The composed application cannot pass then.
Never infer a law from a body. See the [coverage and adequacy tests](../../design/contract-adequacy.md#2-direct-adequacy-obligations-a2a6-b1b3).

### From a clause to evidence

Use `judgment/owner/kind/identity`. A module declaration, including a
lemma or law, has owner `package:module:name`. Use the resolved package
instance ID, abbreviated to its name when unique. For a block-local
function append `@B.name` to its enclosing function's owner, recursively.
Number blocks in lexical preorder within each function, starting with
its body at zero. Skip nested function bodies and restart inside each.
Thus `p:lib:f@0.helper`, `p:lib:g@0.helper` and `p:lib:f@1.helper` have
distinct goals. Use the resolved owner for calls and `--root` too.

Percent-encode separator bytes and `%` inside components as UTF-8.
Use `root` for a whole declaration. Report the name span for a declaration
and the keyword through the last expression token for a clause. Spans
locate source. Neither spans nor IDs establish unchanged meaning.

Count from zero in lexical order within the owner, excluding nested
owners, separately per kind, before erasure or optimization. Count ghost
and executable clauses together (`requires.N`, `ensures.N`). Number
loops `loop.N` in preorder, then invariants within each loop. Use
`entry`, `header`, `back.N` (fallthrough first if present, then each
`continue`), `false` and `break.N` as edges.
Qualify inner sites by their own loop, even in nested loops.

| Judgment | Kind and identity |
|---|---|
| I | `site-safe` at each body check and `call-permitted` at each call with preconditions. Use the [Core site](../../design/contract-pilot.md#2-identities) (rule, relative position, repeat counter). Append `.requires.N` for each callee premise. |
| I | `clause-defined` at each partial operation below. `clause-holds` at each `ensures.N`, including lemma conclusions, and at each type invariant qualified by its boundary site. |
| I | `frame`, `termination` and `no-panic` at each executable function's `root`. |
| I | `helper-function` at `root` for each helper used in logic (§19.8). Require the functional summary and its implementation proofs. A missing or demonstrably insufficient summary gives `uncovered:insufficient-summary`. Keep inconclusive searches `unknown`. |
| I | `annotation` at `loop.N.root` for each unannotated `while`. For annotated loops use `init` and `preserve` at `loop.N.EDGE.invariant.M`, `exit` at `loop.N.EDGE.root` for each continuation, `descent` at `loop.N.EDGE.decreases.0` for the header and each back edge. |
| I | `binding` at `ghost.N` for the frozen value equation. `step` at `step.N` for the proof state transition. `application` at `call.N` for each lemma statement or `apply.N` for each backward application. `premise` at that application plus `.requires.M` for each instantiated premise. |
| A | `inhabited`, `feasible` and `determined` at `root`. `domain` (nonempty required domain) and `inclusion` at the attached law's full owner under the operation. `defined` at each partial operation in the public relation. |
| R | `defined` at each partial operation in a law and `law` at each `ensures.N`. |

For definedness start with the clause, ghost binding, step or lemma
call ID suffix. Qualify loop expressions by loop and evaluation edge.
For each partial expression append `.expr.N.RULE.K`, numbering expression
nodes in preorder from the outer expression (for calls, visit arguments
in order). Count repeated checks of the same rule there with `K`.
Thus one signed division at node 3 needs both `expr.3.nonzero.0` and
`expr.3.range.0`. Use `bounds` for indexing, `range` for overflow and
narrowing, `prefix` for sum length and `capture` for copying. Record the
linked Core sites where present. For helper calls use `call-permitted`
in I and a `requires.M` check per premise in A and R. For erased calls
use the expression locator in place of the Core site. Link each `apply`
to its step. For example, after `compute`, the first `apply` is `step.1`
and creates `apply.0.requires.0` for its first premise. A later step
records which goal it consumes. Attach leftovers to the open conclusion
or premise. Never merge checks because they share a span or a proof term.

For example, lower the second `ensures` of `pay.charged` once to a Core
boolean function `Q1(entry,r)` with two checked subtractions. Link the
return check to that function. Generate
`I/pay:lib:charged/clause-holds/ensures.1` as a Rocq `Prop`: for each
well-formed entry satisfying both preconditions, every normal body
completion with `r` evaluates `Q1(entry,r)` to true. Generate safety
goals for both subtraction sites too. For `A/pay:lib:charged/determined/root`
apply both clause functions to two arbitrary results at the same entry.
The A statement contains no body. Lower logical clauses to typed terms
in the same semantics. Never replace executable arithmetic with unchecked
logical arithmetic.

Generate path conditions between loop headers and exits. Try bounded
computation, case splits, range propagation and linear arithmetic, then
proof-producing cvc5 search on the typed conditions. Instantiate bounded
facts at relevant indices. Permit replayed prefix bounds from element
bounds and `sum(s,0) = 0`. Default search treats other symbolic sums as
opaque. Use Z3 for candidate diagnosis. Neither `unsat` nor agreement
establishes a goal. If search stops, report the remaining formula and
in-scope facts. Edit an invariant, `proof fn` or `proof` call in `.and`
and rerun `verify`. The [batch example](../../verification.md#check-every-prefix-of-a-batch)
uses this path. Regeneration replaces only generated terms and evidence,
never user source. No edited generated statement can redirect a proof.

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
premises and next action. Never accept a stored report as evidence.
Recheck open scripts, coverage and policy. Rerun submitted witnesses,
including candidates, without searching for new ones. Bind a run to the
entry, typed arguments, harness, mode, program and ordered trace through
calls, branches, cleanup and the claimed site. Compare values and outcomes,
including all alternative clause evaluations. A refusal to run leaves a
`candidate` (exit 1). A completed rerun contradicting a claimed confirmation
under identical inputs, an altered trace or a contradiction between a run
and a replayed proof gives `tool-error` (exit 3). Retain both records.
If no evidence was submitted, distinguish a recorded unfinished attempt
(`unknown`) from missing required evidence (`uncovered`).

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
| A or R `defined` | `refuted` for a reproduced trap or undefined operation at the precise site under the preceding guards, even on an abstract result. |
| A `inclusion` | `refuted` for one well-formed entry with `D` true and `P` defined and false. Show the rejecting clause. |
| A `feasible` | `refuted` only for a checked admitted entry and a replayed proof of `∀ o, ¬S(e,o)` over all typed observations. One rejected result cannot exclude all others. |
| A `determined` | `weak` for two distinct observations confirmed as above at one admitted entry. |
| R `law` | `weak` for one checked `D` and `P` entry and one `S` observation violating the law. Even the unique allowed result can be wrong. No second result or body failure is required. |

These are proposals for [D028 §2.3](../../roadmap/formal-plan.md#23-what-counts-as-evidence).
Retain the two-result test for executable ambiguity. Approve separately
single-observation `weak` for R and abstract clause runs for `refuted`
without a body failure. Infeasibility also extends `refuted` to a checked
nonexistence proof at a witnessed entry. Do not infer any I failure from
these A or R results. Undefined clauses block dependent reasoning. Mark
blocked goals `uncovered` rather than claiming success by implication
from an empty or inconsistent domain.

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

Replay inherits the recorded root selection (default or filtered), law
package directories, target, contract mode and level, never approvals.
Resolve them again on current sources.

Budgets count wall milliseconds per goal per phase. Use nonnegative
decimal integers. Charge candidate generation to search, reruns and
proof checking to replay. Zero skips a needed phase. Exhaustion gives
`unknown:timeout` (exit 1), even during replay. `claims` runs neither phase.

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

After target selection index every `src/**/*.and` file, including
`src/*.and`, in all these packages and their dependencies. Resolve
names within each module under [mod.import]. Index each law by its exact
resolved operation, including package instance. A namesake in a different
instance never matches. Adding an index root changes neither ordinary
build roots nor the default verification seeds.

Default roots are the current package's public functions, executable
`main` if present and all its requirements. `--root` replaces those
seeds with named functions or requirements in the index. Unknown or
ambiguous command-line names give exit 2. Close the selection in both
cases: add call, helper, lemma and provider dependencies, each law's
target and **every** law attached to each reached operation, across
packages. Repeat until unchanged. Do not pull unrelated dependency
exports into the selection. List the actual attachments, including an
empty list for a public function without a law.

Record normalized package paths relative to the current package, resolved
instances, file sets and attachments in the inventory and bundle. Replay
rebuilds this index. A missing recorded package or changed binding makes
the bundle stale (`uncovered`, exit 1). Compare the full default inventory
against the baseline even under filters. Protect the law package set and
bindings as well as the laws. Apply approved changes before checking gaps.
A still-required law missing from the index or attached elsewhere leaves
its required rows `uncovered:missing-law` (exit 1 for verification).
A present, excluded law outside a development selection is `not-requested`.
Without a baseline an empty list creates no R goal. The driver cannot
detect an omitted law package from executable imports alone.

#### Levels

Select these cumulative obligations throughout the closure. Add all
prerequisites of facts actually used at any level. Never assume an
unselected guarantee, helper, lemma or invariant without its proof.
For each helper used in logic include `helper-function`, its body proofs
and call permissions, even at `--aorte`. Check all preconditions at
selected calls, even when their runtime checks are off.

| Level | Obligations added |
|---|---|
| `--aorte` | I `annotation` for every unannotated `while` in any mode, `site-safe` for machine checks and enabled assertions, `frame`, body `call-permitted` including ghost premises, and `clause-defined` for all function preconditions and enabled checks. Include `clause-holds` for enabled executable postconditions and type invariants, `init` and `preserve` for enabled loop invariants, and `exit` for the selected continuation checks. |
| `--contracts` | Remaining I `clause-defined`, `clause-holds`, `init`, `preserve` and `exit` for disabled and ghost clauses, plus `binding`, `application`, `premise`, `step` and all lemma checks. Add all A and R goals. Defer measure checks unless needed by a prerequisite. |
| `--total` | I `descent` and measure definedness, `termination` and `no-panic` (including explicit intentional panic). Require these throughout for normal service. |

Enabled means [contract.check] in the selected mode. A false enabled
check or a panic evaluating it matters even at `--aorte`. An explicit
panic statement alone fails only `no-panic`. A level below `--total`
can establish a law on normal returns without establishing service.

#### Reports and exits

Emit UTF-8 JSON as in the [guide](../../verification.md#read-a-report-without-a-bundle).
Include `schema`, `command`, `profile`, `target`, `mode`, `level`, `roots`
(seed owners), `law_packages` (normalized `path` and resolved `instance`
per supplied package), `attachments`, `inputs` (source graph and Core
digests), `budgets`, `strict`, `changes`, `diagnostics` and `rows` sorted
by ID.
Emit selected rows. Omit higher levels and unrelated roots unless a
baseline comparison lists them. Mark permitted exclusions `not-requested`
and strict coverage gaps `uncovered`.
Use `null` for inapplicable budgets and level, arrays for lists even
when empty. For a preselection failure use null selection fields and
empty rows. `claims` rows carry ID, span, meaning digest, dependencies
and required scope instead of verdicts. Report changes with old and new
digests (null for absence), affected readers and policy disposition.

Verification rows use the [debit fields](../../verification.md#prove-the-debit-in-another-package-proposal).
Use one-based line and byte column and byte length. Add `reason` and
owner `path` for failures, `witness` for concrete counterexamples and
`remaining` for open formulas. Text shows the same ID, span, status,
evidence, premises and next action. Resolve `goal`, `theorem`, `run` and
premise references in the manifest. Without `--bundle` check the same
in-memory manifest and print run-local references. Retain no replayable
file. The report alone cannot serve as a bundle.

Use the [§2.7 statuses](../../roadmap/formal-plan.md#27-one-report-vocabulary).
For each goal prefer tool errors, then confirmed negative evidence over
pending work. A failed call or inadequate summary leaves its dependent
inference `uncovered`. Preserve independent summary proofs.

| Status | Condition and response |
|---|---|
| `proved` | Replay closed the exact goal. |
| `conditional` | Replay checked an implication. Name every open premise and provider. |
| `refuted`, `weak`, `vacuous` | Show the [negative evidence](#negative-evidence) and repair site. |
| `uncovered` | Missing guarantee, obligation or required evidence. A well-formed bundle for different inputs is stale. Regenerate it. |
| `candidate` | Proposed witness only, including interpreter refusal or failure to confirm a conjecture. Show the refusal or mismatch. |
| `unknown` | Exhausted budget, inconclusive theory or incomplete proof. Report the limit or missing step. |
| `unsupported` | Feature outside the profile. Identify the first use. |
| `tool-error` | Corruption, crash, invalid proof, altered run or substituted goal under claimed current inputs. Preserve both sides of a contradiction between checked evidence and a run under identical premises. |
| `not-requested` | Outside selection only. Never use for missing required evidence. |

Exit 2 for invalid source, usage errors or an unreadable or invalid
baseline. Exit 3 for tool errors. Otherwise exit 1 for any selected row
outside `proved` or `conditional`, missing required coverage or strict
refusal. This includes refused witnesses, stale evidence and timeouts.
A missing bundle has no selection to inherit: emit a command diagnostic
`uncovered:missing-bundle`, no rows and exit 1. Malformed evidence gives
exit 3. Otherwise exit 0. `claims` exits 0 for a successful comparison,
even with deletions. It never enforces policy.

### Changes and approval

Follow the [required edit loop](../../design/formal-verification.md#63-incrementality-operating-cost-and-coverage).
After failure retain each completed independent node. On retry resume
pending goals and redo only invalidated work. Matching completed goals
must incur zero repeat search or replay in the same development session.
Explicit replay always rechecks. Verify identities and premises before
reusing proof objects across worktrees. Never accept a cached verdict
in CI.

| Change | What must run again |
|---|---|
| Private body fix, identical promises | Recheck changed body, rebuild affected object and relink as needed. Renew provider proof and composition. Reuse caller search, even after the provider failed. |
| Tactic only | Check changed derivation and refresh bindings. Rebuild no executable object. |
| Clause, resolved helper, effect, witness or ABI | Invalidate actual readers transitively. Report the call that loses admission. Rebuild executable readers only for changed executable inputs. |
| Span or local rename | Refresh locations. Reuse unchanged identities and terms. Check a consistent remapping of slots, successors and arguments before replay against regenerated Core. Reject unmatched bindings. |
| Solver, seed, options or budget | Invalidate affected search attempts. Retain independently checked unchanged terms. Retry timeouts with the new budget. |
| Target, mode, model, generator, checker or kernel | Regenerate affected goals and recheck evidence under the new inputs. A width-dependent proof cannot cross widths without justification. |

Record actual reads including unsuccessful resolutions. Revalidate changes
to file sets, dependency candidates, features and policy. Compare resolved
claims against the protected merge base, using a pinned checker and policy
outside the candidate. Include roots, domains, observers, helper bodies,
outcomes, provider bindings, premises and required goals. Show affected
callers even when a clause's spelling did not change.

For example, a body edit that restores the fee invalidates the provider's
I evidence. Resume from that failure. Leave `determined` and the caller's
summary derivation alone. A change to a helper used by `ensures` instead
changes the contract digest. Recheck A and the client even when both
source files are unchanged. For a concrete [maintenance control](../../evals/proof-maintenance.md#cases),
change an index guard to accept the length. A replayed access at that
index refutes safety even if the next word is allocated.

For `--strict` the driver enforces [protected intent](../../design/protocols.md#5-protect-intent-across-agent-edits)
on the resolved merge result. Require an externally authenticated
merge-base `claims` inventory and policy. Pin target, contract mode,
minimum level, required roots, law packages and attachments, provider
policy and exact premise approvals. Compare in two passes:

1. Protect public promises, required laws and their resolved meanings.
   Require independent approval of the exact difference for additions
   (including new public roots and external laws), deletions, replacements,
   weaker or re-scoped promises, new premises and uncertain changes.
   Policy may allow a replayed strengthening: old admission implies new
   admission and every new behavior there meets the old guarantees,
   including effects and service. An approved deletion retires just the
   named requirement. An approved replacement requires its successor.
2. Regenerate obligations for the entire candidate default selection
   plus surviving protected roots and replacements. Require coverage at
   the policy level or higher even with filters. A removed body check
   or proof step need not keep its old ID. A new one needs fresh coverage.
   Derivation changes alone need no intent approval.

Replay independently from clean inputs. Accept only `proved` or
`conditional` with external approval for that claim and every transitive
open premise. A missing provider proof leaves a required provider row
`uncovered`, even when the client implication checks. No premise approval
can discharge it. Reject a selection or policy mismatch with exit 1.
Neither a development pass nor a candidate-supplied approval binds CI.
