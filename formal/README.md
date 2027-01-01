# Ownership soundness in Rocq

Core0, Core1, Core2 and the extensions below are kernel-checked slices of the v0.2 ownership model
(D023). They do **not** discharge the full v0.2 release gate or establish
that any Andlang implementation accepts exactly these programs.

The independent [contract adequacy corpus](cases/adequacy/README.md)
checks finite diagnostics, a transaction law and small protocol histories.
It is separate from the ownership gate. The Andlang replay is opt-in.

## Core0: intraprocedural ownership

### Model

- A program starts with a fixed list of local slots, of fixed shape. Values
  are mathematical integers, unit, or nested binary owned records. A place
  is a local slot number followed by a path of statically selected fields.
  Field selection is not collection indexing.
- Expressions are owned literals, integer copies and explicit owner moves.
  A move clears just the selected subtree; a sibling field can still be used,
  but using the aggregate requires every leaf to be initialized. Assignment
  evaluates the RHS first and fills the destination of the same shape, even
  if it was moved from. Uninitialized leaves are `None` in the runtime store.
- Statements sequence, branch on an integer (zero is false), and loop. Both
  branches are checked with the same ambient loans; the postcondition must
  hold on both paths. The `while` header uses a definite-initialization
  invariant that the back edge must re-establish; the guard's postcondition
  describes the false edge, including when the body runs zero times.
- `Borrow Shared` and `Borrow Exclusive` bind a second-class name for the
  body. `Via` names a loan by lexical depth and can select its subfields.
  Either mode permits integer copies; only an exclusive loan permits writes
  through it. Owner moves and writes cannot overlap any live loan. Owner
  reads cannot overlap an exclusive loan. Two overlapping shared loans are
  allowed; an overlapping exclusive acquisition is rejected. There is no
  move through a loan, and loans cannot occur in owned values. Scope exit
  pops the loan, even when the body is itself a branch or a loop.

`advance` is a deterministic small-step machine. It returns `More` with a
successor, `Done` with the final local store, or `Wrong`. A moved or
uninitialized read, a missing or uninitialized borrow anchor, a conflicting
write, or an invalid projection gives `Wrong` on attempted access. Dynamic
checks give meaning to untyped input; this is not a proposal for runtime
borrow checking in Andlang. Static facts track leaf types and definite
initialization independently of runtime values: `matches` requires the
same shape and that every `true` leaf is present. `false` means “not known
initialized”, not necessarily empty at runtime. `cont_type` checks pending
statements and lexical loan exits against the machine's loan stack.

### Exact theorem

[`theories/Soundness.v`](theories/Soundness.v):

```coq
Theorem core0_safety : forall initial reachable,
    well_typed initial -> reaches initial reachable ->
    well_typed reachable /\
    ((exists M, advance reachable = Done M) \/ (exists next, step reachable next)).
```

`step c c'` means `advance c = More c'`, and `reaches` is its reflexive,
transitive closure. Every finite reachable configuration is well typed and
can take a step or finish, so none returns `Wrong` or gets stuck. The
separate `progress` and `preservation` theorems give the one-step results.
For a program `start M s`, it suffices to give `matches F M` and
`stmt_type [] F s G`; `TyStop` types the empty continuation. This is a
safety statement, not a termination theorem, an inference algorithm, or a
proof about elaboration from surface Andlang. Typing an arbitrary machine
configuration protects its accesses; it is not a characterization of all
configurations reachable from `start`.

### Spec correspondence

| Spec label | Core0 definition or rule |
| --- | --- |
| `own.move` | `TyMove` and the `Move` case of `eval` clear the selected subtree. `TyAssign` restores it. `TyIf`, `TyWhile` and `forgets` handle possibly moved paths. |
| `own.excl` | `overlaps` (proved equivalent to the same-local prefix rule by `overlaps_prefix`), `clear_of`, `resolve`, `may_use` and `TyBorrow`. Loans last for the lexical body, conservatively longer than last-use liveness in the spec. |
| `own.ref` | `Borrow`, `Via` and `resolve` separate owner and borrowed access. A loan's original target must be initialized when acquired and when accessed through the loan. |
| `own.ref.where` | `value` has no reference case. `TyBorrow` extends the loan stack only inside the body, with `TyEndLoan` typing its removal. `ViewAsValue` represents rejected value-position syntax, not a storable or returnable reference. |
| `own.drop` | `eval` clears a moved source; `Eval` discards its result and `write` replaces old cells only after the RHS succeeds. These are discards of pure data, not destructor calls. `EndLoan` ends a loan, not the lifetime of a local owner. |

[`theories/Examples.v`](theories/Examples.v) proves that the #16 reassignment
has no typing derivation, and that even its lexical-loan variant cannot
mutate the owner before reading the view. The #15-style branch case proves
that an enclosing loan is not lost across a branch. These are direct Core0
models: replacing a record stands for mutating the buffer, and copying an
integer via the loan stands for observing the view. Accepted counterparts
store an owned snapshot (#16) or perform the branch and view use before
leaving the borrow scope and then mutating (#15).

## Core1: calls, parameter modes, and returned views

[`Core1.v`](theories/Core1.v) defines a finite table of function definitions
and a main statement. Function IDs and parameter names are elaborated to
positions. An owned call is an expression; `Eval1` discards its result in
statement position. `RefCall` binds a view in a lexical body instead.
Calls are small steps that push a frame; recursive calls use the same rule
as nonrecursive ones. Returns occur at the end of a function, including a
choice between tail returns with `ReturnIf`. There is no depth bound or
termination premise.

- **`take`:** a literal or explicit move from a caller owner place provides
  an initialized callee slot. A move clears the selected caller subtree.
  Take parameters are immutable bindings but may be read or moved. An
  owned return can move from a callee slot, or use another owned expression
  (including a literal, integer copy, or call). Returning pops the callee
  segment and discards any remaining locals.
- **`borrow` and `mut`:** a shared or exclusive grant targets the original
  caller place, not a copy. A shared grant permits reads only; an exclusive
  grant permits writes in place. A callee can pass on an appropriate grant
  or a field of it. Owners, moves, and owned values cannot contain grants.
  Argument checking compares physical field paths, not syntactic names;
  an exclusive argument cannot overlap another argument place. An operation
  through a grant can use its delegated permissions but still checks all
  other live grants, including those in suspended frames.
- **Returned views:** origins are a nonempty subset of the borrowed
  parameters. `Default true` denotes the receiver at position zero;
  `Default false` denotes all borrowed inputs. `Named` explicitly lists
  the positions of the allowed parameters. Every origin for an exclusive
  view must be a `mut` parameter. `ReturnView` selects a field path of a
  declared origin parameter, never a callee local or a `take` parameter.
  The caller checks the lexical body for every selector admitted by the
  signature. On return the call grants are replaced by a grant for the
  selected path whose footprint covers **all** declared origin argument
  places, at the view's mode, until lexical exit. The non-origin arguments
  are no longer held by the call.

[`Core1Typing.v`](theories/Core1Typing.v) states the rules in physical
coordinates after instantiation: function bodies are typed for every
caller prefix and grant table satisfying their entry contract. A call
checks the signature, argument effects and entry contract, not the proof
of the callee body; the table checks each body separately. This is a
relational specification, not a checker algorithm. The entry contract
keeps caller locks below the fresh callee segment. Stack typing keeps the
suspended caller's facts as a prefix; a write through a grant preserves
those facts. At a view return the result is checked against the saved
argument layout, and `return_live_sound` shows that the selected field is
initialized, has the result shape, and can be loaded **after** the callee
segment is popped. In addition, `authorized_change_disjoint` and
`moving_owner_disjoint` connect the access checks to physical disjointness
from conflicting grant footprints. The dynamic checks give meaning to
untyped configurations; they are not proposed Andlang runtime checks.

### Exact theorem

[`theories/Core1Soundness.v`](theories/Core1Soundness.v):

```coq
Theorem core1_safety : forall initial reachable,
    well_typed initial -> reaches initial reachable ->
    well_typed reachable /\
    ((exists M, advance reachable = Done M) \/ (exists next, step reachable next)).
```

Here `advance`, `step` (`advance c = More c'`), and `reaches` (reflexive,
transitive closure) are Core1's. `program_start` supplies `well_typed
(start p M)` from `program_type p F` and `matches F M`. Thus no finite
execution from such a program reaches `Wrong` or gets stuck. This does not
prove termination or checker correspondence.

### Spec correspondence

| Spec label | Core1 definition or rule |
| --- | --- |
| `own.param` | `OwnParam_take_literal`, `OwnParam_take_move`, `OwnParam_lend`, `OwnParam_call_owned` and `inputs_ok` specify argument transfer and the callee entry contract. `callee_scope` makes only parameter grant names visible at entry. |
| `own.excl` | `authorize`, `permit`, `owner_move_ok` and the `seen` checks of `OwnParam_lend`/`OwnParam_take_move` enforce physical overlap rules. |
| `own.move`, `own.init`, `own.copy` | `OwnMove_owner` clears an owner subtree; `OwnInit_assign_owner` restores it; `OwnCopy_read` requires an initialized integer. Branches and loops use definite-initialization facts as in Core0. |
| `own.ref`, `own.ref.where` | `OwnRefWhere_borrow` and `KScope` delimit a lexical loan. `OwnRef_assign_mut` requires exclusive permission. Owned values remain reference-free. |
| `own.ref.return`, `own.origin` | `valid_origin`, `selector` and `OwnRefReturn_origin` check the declaration and return path; `OwnRefReturn_ref_call` and `return_scope` enforce lexical binding and retain exactly the call's origin footprint. |
| `own.drop` | `OwnMove_return`, `SaveValue` and `SaveView` separate the returned result from storage popped at exit. This is pure data discard, not destructor execution. |

[`Core1Examples.v`](theories/Core1Examples.v) checks that a callee-local
view cannot escape, `lookup` with origin `{table}` permits writing `key`
but not `table` while the view is live, an aliased `mut`/`borrow` call is
rejected, and reading after a `take` is rejected. It also checks an owned
move-and-return, execution of the accepted lookup, and a recursive typing
derivation.

## Core2: receiver-only two-phase calls

[`Core2.v`](theories/Core2.v) adds `TakeExpr`: a by-value argument can be
any owned expression, including a call. The `Arguments` state and
`ToArgument` continuation evaluate these operands left to right, saving
owned results outside the caller store until the callee is entered. An
inner call may take arbitrarily many steps; its grants end on return, and
its owned result cannot contain a borrow.

A call first resolves and checks the places named by its `Lend` arguments,
without granting any callee access. **Receiver-only** means exactly a `ByMut`
formal at position zero in this calculus; there is no separate method
syntax. Its reservation permits overlapping reads during argument
computation, either by `CopyInt` or by a nested owned call that borrows the
place shared. The reservation is a protection on the physical place, not
a named shared grant. It cannot be bypassed through a delegated name and
survives nested calls. Every other `mut` argument excludes overlapping
reads as well as changes throughout argument evaluation, including during
earlier arguments. Shared argument places are protected against changes.
The model plans those protections before evaluating the owned arguments.

The outer call's loans are checked against each other at their **activation
modes**, so neither a shared nor an exclusive later lend overlapping the
receiver may be passed to the same callee. No overlapping move, write, or
nested exclusive acquisition is permitted while the receiver is reserved.
After argument evaluation, the machine rechecks initialization and shape,
drops just this call's pending protections, and installs the callee's
grants, including the exclusive receiver. Ordinary live grants and any
outer reservations still apply. This is a new typed reservation/activation
rule, not a Core1 elaboration; hoisting owned operands alone would lose the
restrictions during their evaluation.

| Spec label | Core2 definition or rule |
| --- | --- |
| `own.excl` | `OwnExcl_reserve` checks the `reserve` plan; `OwnExcl_activate` types the pending call through activation. `authorize` checks pending protections independently of the Core1 grant chain. |
| `own.param` | `OwnParam_take_expr` checks an owned operand under those protections; `OwnParam_take_result` accounts for the result before resuming argument evaluation. |
| `own.init`, `own.excl` | `inputs_ok` is required both at reservation and in the post-argument facts. `live_inputs_sound` proves that the corresponding runtime checks succeed. |

### Exact theorem

[`theories/Core2Soundness.v`](theories/Core2Soundness.v):

```coq
Theorem core2_safety : forall initial reachable,
    well_typed initial -> reaches initial reachable ->
    well_typed reachable /\
    ((exists M, advance reachable = Done M) \/ (exists next, step reachable next)).
```

These are Core2's `well_typed`, `advance`, `step` (`advance c = More c'`)
and `reaches` (reflexive, transitive closure). `program_start` supplies the
initial typing from `program_type p F` and `matches F M`. The theorem
covers pending calls and all finite reachable configurations, not
termination or correspondence with the surface checker.

### Kernel-checked examples

[`theories/Core2Examples.v`](theories/Core2Examples.v) uses a pair of integers
as `xs`; `len` reads its first field and `push`/`set` update its second.

| Call | Verdict |
| --- | --- |
| `push(mut xs, len(xs))` | Typable; the inner shared borrow ends before the outer exclusive grant is installed. Replays to `Done` with the updated pair. |
| `set(mut xs, CopyInt(xs.first))` | Typable; also replays to `Done` with the updated pair. |
| `push(mut xs, lend xs.first)` | Untypable for both shared and exclusive lends: the conflict would persist into the callee. |
| `push(mut xs, take xs.first)` | Untypable: a move is a change, not a copy-out. |
| `f(a, mut xs, len(xs))` | Untypable: the second formal is not the receiver, so its exclusive protection already excludes the inner shared borrow. |
| `push(mut xs, writer(mut xs))` | Untypable: the nested writer cannot acquire its exclusive grant while the outer receiver is reserved. |

### Shared arguments and copies ([#99](https://github.com/acoliver/andlang/issues/99))

[ArgumentLoan.v](theories/ArgumentLoan.v) connects a successful Core2
reservation to two checks during argument evaluation. For every grant
in the plan, `argument_protected` proves that an authorized change and
a typed move in the protected scope must each be disjoint from the
grant's physical target. This includes a nested call requesting a
mutable receiver, even when the outer argument is shared.

The examples check reservation and argument typing separately from the
outer function body. A shared lend of a pair allows a nested reader and
rules out a nested writer on that pair. Moving that pair as the second
argument also fails, while moving a second pair succeeds. Copying the
first integer into an owned slot allows the writer. A separate execution
lemma, `copy_result`, starts with any pair `(a,b)`. The nested writer
sets it to `(10,11)`. Returning the saved integer into the second field
leaves `(10,a)`.

Core2 plans lends before evaluating owned operands. These proofs cover
that evaluation phase. They do not establish when a surface loan begins,
how the compiler chooses a lend or a copy, or correspondence to the
nested consuming call and closure cases in the [corpus](cases/ownership/README.md).

### Extra arguments and nested writes

[ArgumentArity.v](theories/ArgumentArity.v) addresses the
[third-argument case](https://github.com/acoliver/andlang/issues/99#issuecomment-7670635062).
For any well-typed operand list under an outer reservation,
`nested_mut_disjoint` proves that each mutable lend of a directly
nested call must resolve to a place disjoint from every planned outer
grant. Both lists can have arbitrary length. The proof pairs each inner
lend with its own formal and follows the typing derivation to the call,
allowing earlier operands to change the caller's initialization facts.

`shared_writer_any_arity` rules out the writer on the first shared
pair anywhere in the remaining arguments, for all incoming and outgoing
facts. With a pair literal in the third slot, changing just the nested
callee from the writer to the reader makes the operands typable.
The literal stands for an unrelated owned value. `middle_conflict` and
`middle_disjoint` put the inner mutable lend **between** two owned
integers. Lending the outer shared pair mutably is impossible for any
incoming and outgoing facts. Lending a second initialized pair instead
makes the operands typable. The nested function need not actually write:
its signature requests exclusive access.

These are operand judgments. Core2 does not model the string conversion
intrinsic, the source checker's argument scan, or the mapping of source
types to passing modes.

### A consuming call inside a later argument

[NestedTake.v](theories/NestedTake.v) models the call structure of
[`argument_take`](cases/ownership/argument_take.bad.and) and its
[legal neighbor](cases/ownership/argument_take.good.and). The outer
call borrows the first pair. Its second argument calls a function
that takes a whole pair and returns the first integer in it.

- `same_root_rejected` rules out a Core2 program typing for **any**
  initial facts when the inner call consumes the borrowed pair. The
  proof follows both calls to the move and applies `argument_protected`
  there, before the outer call rechecks its inputs.
- `different_root_typed` types the complete program when the inner call
  consumes the second pair. This includes both function bodies and an
  assignment to the first pair after the call returns.
- `different_root_result` checks the exact final store for all integer
  inputs. Starting with `(a,b)` and `(c,d)`, the second slot is empty.
  The first pair becomes `(a,0)` if `a` is zero and `(a,c)` otherwise.
  This makes the result depend on both the borrowed and consumed values.

The pairs stand in for owned records. The conditional makes both reads
observable in Core2, which has no string length or addition in its
expression syntax. This checks the modeled ownership choices only.
Translation of the Andlang fixtures, general argument timing and closure
capture remain separate obligations.

### An unrelated third operand cannot hide a conflicting writer

[ArgumentThird.v](theories/ArgumentThird.v) specializes `nested_mut_disjoint`
to a mutable first parameter (`nested_change_disjoint`) and checks whole
programs. The nested call may occur anywhere in the outer argument list.

The example borrows a pair, takes the result of a nested writer and takes
an independent pair literal. The outer reservation succeeds for either
writer target. `third_same_root_rejected` excludes a whole-program typing
for any initial facts when the writer targets the borrowed pair. Two legal
programs have complete typings and exact final stores, starting with
`(a,b)` and `(u,v)` and passing `(c,d)` as the third argument:

- Writing the second root leaves `(a,0)` if `a` is zero or `(a,c)` otherwise,
  and `(10,11)` at the second root.
- Writing the first root **before** the call and saving the writer's result
  in the second root's first field leaves `(10,c)` and `(0,v)`.

This models the ownership choices in the [three-argument case](cases/ownership/README.md#coverage-beyond-the-22-pairs).
It does not translate `String` operations, infer the lend or prove the
compiler selects this plan.

### Nested calls and validator evidence

[NestedLoans.v](theories/NestedLoans.v) checks the same conflict in
[GraphNested.validate4](theories/GraphNested.v). For an expression
accepted under pending loans, `descendant_compatible` proves that
each grant planned for a call anywhere inside its expression arguments
is compatible with every original pending loan. The proof follows
argument evaluation through any number of nested calls. It does not
descend into function bodies.

In `ThreeSlots`, the graph evaluates `read(&x, e, 9)` with two initialized
integer slots. If `e` contains `change(mut x)` anywhere along that path,
`no_table` rules out acceptance for every choice of function tables,
entry rows, result shape and final facts. This includes wrapping the
writer in any number of identity calls, even zero. Changing the target
to `y` admits the same fixed tables at every wrapper depth and yields
a graph certificate. With one wrapper, replay from any `(a,b)` returns
`a` and leaves `(a,8)`.

The graph, entry point and initial facts are fixed independently of
the evidence. This checks symbolic loans in the validator. It assumes
the frontend supplied the right calls and passing modes. The integer
literal stands for an unrelated owned operand, with no string conversion
or source-checker claim.

## Indexed loans ([#38](https://github.com/acoliver/andlang/issues/38))

[Core for indexing](theories/Index.v) separates the address used to load
an element from the place protected by [own.excl]. For `s.xs[i]` the
runtime keeps the evaluated offset. The static loan ends at `s.xs`.
Even known unequal indices do not split that loan. The sibling `s.ys`
remains available.

This is a straight-line fragment with a fixed ambient Core2 scope. Its
inputs are resolved collection leaves (absolute local and field path),
integer lists at those leaves, and already evaluated natural indices.
The surrounding layout must provide pairwise nonoverlapping collection paths
with distinct storage. `leaves` is that resolved layout, supplied by the
caller. Bind and Replace reject undeclared paths. The fragment does not
validate the layout itself.
Bind and End delimit a view. Copy and Store use a view by depth. Replace
can clear, shrink or grow a collection. Reads accumulate newest first.
No checker consults the runtime length or index to decide exclusivity.

The fragment uses Core2 authorization on entry, including active grants
and pending receiver reservations. In the other direction, `protected`
adds the live collection footprints to Core2's pending masks. The two
bridge lemmas quantify over arbitrary scopes, including access through
older names. The indexed view itself can address only its selected
element. Giving it an ordinary grant to the entire collection would let
it change the backing store.

### Exact claim

[`index_guarantees`](theories/IndexSoundness.v) also checks the Store frame.

- A successful Store writes the requested value at its selected offset.
  Every other offset and every other collection is unchanged.

- With an empty initial view stack, accepted code finishes within one
  step per instruction plus the final step, either normally or at a
  defined bounds panic. It cannot get stuck or run out of that fuel.
- At every reachable configuration the remaining code checks, the
  stack respects exclusivity and every saved offset is in bounds.
  A bounds outcome reports the actual length and an index at least
  that large. A missing element through an existing view is Wrong.
- A step preserves the entire contents of each live shared collection.
- With the masks installed, Core2 cannot authorize conflicting access
  or type an overlapping owner move.

[Examples](theories/IndexExamples.v) include the clear-while-borrowed
shape of #16. The checker rejects it. Running it without checking reaches
Wrong. Ending the loan before clearing is accepted. Other examples cover
shared reads, exclusive stores, sibling fields, a pending receiver,
expired names, an empty list and the first index past the end.

This proves the indexing rules and their permission interface separately.
Core2's record store and call machine still lack collection values.
A combined model must carry the masks and exact addresses through calls,
returns, cleanup and control-flow joins, and connect layout and index
evaluation to real programs. This slice excludes element moves, nested
indices, slice aliasing, index expression effects and heap allocation.
Bounds is an abort with no successor. General panic handling remains open.

## route early exits through the scopes they leave

[Model and examples](theories/Exit.v). The assumptions audit checks `exit_safety`.
It also checks the following property. `exits_exact`, `no_iteration` and `route_exact` independently check nearest iteration, fall, return and the precise loans during and after cleanup.

Model fallthrough, return, break with a value and continue on a stack
of lexical and iteration regions. Prove the executable split agrees
with nearest-handler rules, partitions the stack, schedules each exited
action in order and retains outer and saved-result loans throughout.
An iteration header reopens its region. A return cannot stop at a loop.
A stray loop jump has no route.

This is the control edge after operand evaluation. The payload is
already saved. Action execution, the origin of saved loans, and the
connection to Core2 caller frames need separate evidence. Scheduling
does not imply that cleanup finishes.

## execute reached defers on the exit edge

[Model and examples](theories/Deferred.v). The assumptions audit checks `defer_safety`.

Register only reached bodies. Prove reverse registration order with
source order inside each body. The same exit route executes the resulting
jobs against current storage and exposes its saved target only at the
end. Core0 expression and write soundness give a matching final store for
every typed cleanup sequence. The returned-view mask can reject a write
that would otherwise type. The examples also distinguish a read before
a move from a read after it.

Bodies here use owner reads, moves and integer writes. Calls, nested
control inside a defer, divergence and inferring the exact result loans
remain integration work. Registration and loan origins are inputs from
the surrounding elaboration.

This rule is lexical. A loan held by this or an enclosing region still
blocks a registered write when the region drains. With no loan it runs.
The language permits shortening to last use under [own.excl]. For example,
a final read before a deferred push can be legal in both compilers and the
interpreter while this fragment rejects it. Shortening needs checked
evidence on every path.

## prove destruction order and skip moved fields

[Model and examples](theories/Destruction.v). The assumptions audit checks `destruction_order`.
It also checks the following property. `legal_trace` accounts for every event and requires every leaf beneath a hook to be present and destroyed in order.

A work queue consumes partial binary owners. Its exact trace agrees
with a separate recursive specification. Locals retire in reverse
declaration order, each immediately after its own destruction. A user
hook precedes children, visited in field order. Absent parts contribute
nothing. The region adapter reads flags after deferred actions. Assignment
takes the post-RHS destination, so a move by the RHS cannot cause that
old value to be scheduled again.

The proof concerns ordering given the post-evaluation state and layout
projection. Hooks are events here. Executing arbitrary hook bodies,
rereading children modified by a hook, proving the projection, and joining
the full call and allocation machines remain open.

## lower borrowed local closures to checked loan scopes

[Model and examples](theories/Captures.v). The assumptions audit checks `capture_safety`.
It also checks the following property. `footprint` confines all lowered body accesses to capture indices.

Capture a fixed vector of places by shared or exclusive borrow.
Check capture readiness, conflicts and body names. Caller operations
use owners, so they cannot borrow a private capture's authority.
Repeated calls use the same live places. Prove that typed uses exclude
saving the closure and elaborate to a Core0 statement that preserves
typing and makes progress under any matching continuation.

This is a direct-call, lexical fragment with integer reads and writes.
It checks the body even if unused. It does not infer last use, model
escaping or higher-order calls, or establish correspondence to the
interpreter's environment representation.

## distinguish terminal panic from stuck execution

[Model and examples](theories/Panics.v). The assumptions audit checks `abort_safety`.
It also checks the following property. `panic_exact` fixes the reason and trace of every abort and requires normal resumption otherwise.

Model explicit panic, failed assertions, index bounds and a panicking
destructor hook. Prove that typed paths preserve initialization on normal
return or have a defined panic, and that appending any cleanup suffix to
an aborted prefix leaves its reason and event trace unchanged. A bad
deferred access remains stuck. The indexed machine's checked outcome
projects to this control distinction.

The hook failure choice is an input. Its arbitrary body, arithmetic
traps and propagation through a combined call stack remain open. There
is no unwinding or guarantee of resource release after abort.

## compose Core0 operations with exits, deferred cleanup and terminal panic

[Proof and examples](theories/Composed.v)

This first composition uses one control graph, store, loan stack and
initialization judgment across ordinary operations, early exits, reached
defers and terminal panic. It reuses Core0 evaluation, writes, guards,
borrow checks and weakening. Sequence is a successor edge. Branches
must justify both successors and loops must reestablish an entry state.
A lexical loan gets its own frame. An iteration header opens a fresh
iteration frame. Only reached registrations prepend work to a frame.

A jump evaluates its operand once. Static checking uses Exit.exits and
execution uses Exit.split_exit. The machine drains one job per step under
the loans of the remaining scopes, including the current one. The next
job sees the changed store. The target receives control only after the
queue empties. A break installs its saved value under surviving loans.
A return must leave no frames. A panic ends execution immediately.

For any closed invariant, matching entry store and hook failure function,
`composed_safety` covers every reachable ordinary or cleanup step. It
either preserves typing, returns the declared shape and a store matching
the required final facts, or aborts. Wrong is excluded. `abort_exact`
independently pins the instruction, reason, unchanged faulting store and
trace for aborts. Divergence remains possible. A normal postcondition
alone does not promise that a normal return exists.

The checked example loops through a shared loan, deferred read, outer
write and break. Return moves the result before a deferred hook and
restoration. A failing hook leaves the slot empty. A conflicting deferred
write and a deferred read of the moved slot each have **no** certifying
invariant for the example entry. A contradictory normal postcondition
also fails for the returning example.

This is a first intraprocedural graph calculus beside Core2. It assumes
resolved graph edges and owned results. There is no source translation
proof. Deferred bodies are lists of owner operations, checks and hook
events. Checks take evaluated operands. Hooks have supplied outcomes.
Automatic destruction, last use, full closures, indexed and pattern
origins, calls, returned views, receiver reservations and an executable
validator for the combined judgment remain open. The graph invariant is
a proposition. This does not discharge gate 1.

## track pattern and reassigned view origins through writes

[Model and examples](theories/Origins.v). The assumptions audit checks `origin_safety`.
It also checks the following property. `invalidation_exact` fixes exactly which generations advance.

Distinguish copy payloads from borrowing bindings. Protect the
scrutinee at a variant test, the collection at an index and only the
projected path for disjoint fields. A failed match binds nothing.
Track reassignment, aliases, saved results and explicit last uses.
Prove the path checker equivalent to its derivation judgment. Independently
advance a generation on each overlapping runtime write. Every derived
path executes without reading a stale generation, even with last-use
annotations erased.

The examples prove no derivation and give accepted counterparts for
the lowered shapes of #15, #16 and #35. They are claims about origin
edges. Type resolution, projection validity, CFG extraction, all-path
coverage, full value semantics and production diagnostics still need
evidence. Pass denotes only a proved origin-neutral edge. Unknown fails.

## specify checker evidence and prove origin safety across CFG joins and loops

[Model and examples](theories/Witness.v). The assumptions audit checks `witness_safety`.

For a fixed graph, entry and exit requirement, the prover supplies an
invariant per program point. Every reachable state must justify **every**
outgoing edge, including back edges. Every terminal must satisfy the
supplied postcondition. A missing node fails. The theorem gives a successful
generation-checked origin execution for every finite prefix. Examples
accept a loop and rule out *any* certificate for a join that writes through
a live loan on just one predecessor. This proves neither termination nor
that the chosen postcondition captures intent.

### prove when origin states can share a conservative successor

[Proof and examples](theories/OriginOrder.v)

Use alternatives by default. Transfer is monotone in a useful but
limited sense. Align names in list order and let the conservative
state prohibit at least the writes prohibited by each concrete origin.
If its transfer succeeds, every represented state steps and the results
remain ordered. Failure can be spurious. A scalar and a loan can share
the loan state if the next obligations still hold. The reverse can hide
an illegal write.

There is no single upper bound in this order for a name borrowing two
different locals. Dropping names at joins can lose protection. Adding
names can invent a usable binding. Keep alternatives in these cases.
This proof does not rule out a richer domain such as sets of origins.

`compressed` derives a Witness certificate by closing an invariant
downward. It checks the fixed exit obligation on every represented
state, since an arbitrary exit test need not be monotone. The exact
table validator still requires exact successors. Using compression in
an executable validator would require checking subsumption and the exit
condition. No bound on the number of alternatives follows.

### Proposed checker correspondence (plan (a)6)

Use one independently elaborated CFG for initialization and loans. Bind
evidence to the resolved program, dependency interfaces, graph, rule
version and exit obligations. Reconstruct successors from the program.
A certificate cannot choose its own graph, weaken exits, or mark unknown
effects neutral. Invalidate stale evidence. Use persistent node and successor identities
as in the contract pilot. Resolve spans only for diagnostics. Keep the IDs, rule label (qualified model judgment and constructor), input
facts, premises and output facts for each transfer. Check the premises
again. Merely printing a label proves nothing.

| Site | Required evidence |
| --- | --- |
| Ordinary operations and calls | Core0 place validity, initialization, move and exclusion premises. Carry Core1 modes and returned origins, Core2 receiver reservation and activation through argument evaluation. |
| Index and match | Index collection protection and bounds alternatives. Reconstruct Origins.matched from type, projection and success arm. Preserve aliases through assignment, saved results and later uses. |
| Jump and cleanup | Exit.exits target, saved value, frames left and retained. Expand reached defers in stack order under still-live loans (Deferred.checked). Use updated flags in Destruction, including RHS completion before old-value destruction. |
| Closure and panic | Captures.installs and uses_type with scope and escape checks. Panics.path needs a defined abort cause. No normal cleanup successor after abort. |
| Join, loop and exit | Cover entry and every predecessor, including cleanup. Keep alternatives or prove a conservative merge (definitely initialized on every path, protect every possible loan). Recheck back edges to an inductive invariant. Validate outgoing views and remaining cleanup against the function interface. |

For #15, #16 and #35, pair rejection with acceptance of the legal neighbor.
Report the first failing premise and incoming path. Distinguish a concrete
counterexample from missing evidence, an unsupported rule or a conservative
merge. Preserve those distinctions in tests.

Only the Origins component has the graph theorem here. Its entry is empty,
its invariant is a proposition, and its postcondition is a parameter.
Production still needs parameter seeding, faithful lowering (including
exceptional edges), a combined state and simulation, and correspondence
between emitted evidence and those judgments. Keep the claim at “rules
proved, checker tested” where applicable until that link is proved.

### validate finite origin certificates and prove exact agreement

[Proof and examples](theories/Validator.v)

The executable `validate` checks a finite adjacency list, an entry,
an executable exit predicate and a table of (node, environment) pairs.
Only the table comes from the prover. Every listed row must justify
every edge, including back edges. An empty adjacency list requires the
exit predicate. A missing node fails. Tests cover a two-origin join with
a loop and forged tables.

`validate_exact` proves both directions for that table and exit test.
`validated_safety` connects acceptance to generation safety on every
finite walk. This includes cycles without unrolling them. It does not
prove that the supplied graph faithfully represents source, that the
exit test captures intent, or that there is a terminating search for a
table. This reference implementation uses linear membership and exact
list equality. Keep alternative states distinct. A production index can
accelerate lookup if it preserves the same answer. No compiler integration
or combined ownership certificate is claimed.

### Automatic origin certificate generation

[Proof and examples](theories/Generate.v)

Starting with the empty environment at entry, add one missing successor
row per round. Stop at closure and hand the table to the independent
validator. A failed transfer contributes no row, but the validator still
checks the original edge. Cycles need no unrolling limit.

- Accepted gives a replayable table contained in every certifying invariant.
- Rejected rules out **any** invariant for this graph and exit test.
  This can mean an unsupported edge or impossible abstract path. It does
  not identify an executable source bug.
- Exhausted only means the caller's discovery budget ran out.

The completeness proof uses a finite superset. Only graph destinations
can become bound names, each at most once per environment. Origins come
from literal bindings or copies. Node IDs come from entry and edge targets.
Every discovery strictly grows a duplicate-free table within this set.
At the proved bound exhaustion is impossible and acceptance is equivalent
to existence of a certificate, including arbitrary propositional ones.

Use a practical budget with `generate`. The proof bound enumerates a
potentially enormous superset and is unsuitable as an execution default.
The reference search rescans rows and uses linear membership. This result
is specific to the finite Origins language, with exact alternatives,
fixed graph and executable exit test. It says nothing about termination
of the modeled program or certificate search for the composed calculus.

## Canonicalize origin bindings by name

[Model and proofs](theories/Canonical.v)

Bind now inserts in ascending name order after removing the old binding.
Transfer respects permutation on environments with distinct names, including
failure. Repeated names would invalidate that argument because lookup takes
the first match. Every generated row is ordered. Two ordered permutations
are equal, so ordinary exact membership shares equivalent histories.
The old origin, conservative order and finite search proofs still apply.

Four successive diamonds binding pairs in opposite orders now take 17 rows
(the regression checks 5, 9, 13 and 17 for one through four). Different
origins still require alternatives. This removes order duplication only.

The representation of reachable environments changes. Invalidate prior
tables. Exit predicates should observe bindings by name. A predicate that
intentionally inspects list order can change its answer. No equivalence
for arbitrary order-sensitive exit predicates is claimed.

## Compare Core2 and graph call entry

[CallEntry.v](theories/CallEntry.v) compares individual steps from a Core2
call and a graph already at `Compute (Call ...)`. The source table is the
graph table with entry PCs erased. The caller has no live graph names.
Older stacks, regions, the failure oracle and the existing trace are arbitrary.

- `reserve_pair` checks lookup and reservation. The relation keeps the exact
  indexed entry even if two descriptors are identical.
- `gather_pair` requires matching owned or view channels. Both machines reject
  together or agree on the next argument state, suspension for the same
  expression, or entry with the same extended store, layout and scope.
- `resume_pair` assumes the argument delivered the same value and store.
  `failure_iff` extracts rejection equivalence from any paired step.

The stale-grant test injects an empty cell at activation to exercise the
second liveness check. It makes no reachability claim. The proof stops at
the entry PC, which may even lack code. Translating bodies, evaluating
nested arguments between suspension and delivery, and relating saved
continuations through return remain separate obligations.

## Carry cleanup across Core2 calls, returned views and receiver reservations

[Model and proofs](theories/CallCases.v)

[CallGraph](theories/CallGraph.v) replaces the single-function control
of Composed with graph PCs and an explicit stack. It reuses Core2
reservation, grant installation, argument evaluation order, activation
checks and return selection. The descriptor supplies the signature and
locals. Graph code replaces its structured body and tail. This is a
successor model alongside the earlier proofs. No translation theorem
from structured Core2 or source is assumed.

[OwnedReturn](theories/OwnedReturn.v) compares the two machines at an
owned return after cleanup. A callee that promises an integer and returns
unit reaches completion in Core2 when its caller discards the value.
The corresponding graph fails at the pop. Changing only the declared
result to unit makes the graph complete. This malformed example rules
out extending exact agreement to arbitrary calls with this lowering.

The graph resumes exactly when its shape check succeeds. Given the same
saved signature, typed_delivery derives that check from Core2 control
typing and proves that both pops retain the same store prefix satisfying
the caller facts. typed_tail_pop derives this for an atomic return from
the tail judgment, including the effects of evaluating the atom.
A full simulation still has to relate the stacks and destinations, reach
these states with matching stores, and account for any intervening
cleanup. The examples use hand-written graphs.

Return saves the result before draining reached jobs in each exited
region. A returned view locks the advertised origins during cleanup,
then checks the selected path in the surviving prefix. Break and
continue stop at the nearest iteration. Panic is terminal across the
whole stack. The tests include a callee panic with registered jobs
in both frames, a saved view, nested receiver arguments and a loop trace.

[Effects](theories/Effects.v) checks individual decoded operations
against initialization facts, Core2 permissions and an invariant on
control states. The decoder alone constructs internal continuations.
The proof covers every reachable step, including cleanup. Wrong is
excluded, normal returns satisfy the supplied postcondition and an
abort must come from a panic or a failing hook. The invariant can
describe unbounded stacks. The finite proof helper is only sufficient.
[ViewReturn](theories/ViewReturn.v) compares a Core2 returned selector
with the graph instruction through any number of nested regions with
empty job lists. The graph checks all advertised origins before leaving
those regions. Core2 checks the same requirement when constructing the
caller scope. Even for malformed inputs, both reject or both resume with
the same surviving store and scope. A typed source configuration rules
out rejection and preserves source typing at the caller.

The fixtures exercise a surviving view, a target lost when the callee
frame is popped, and a missing second origin. Adding a deferred panic
shows why the empty-job premise matters. These are return-point states.
The proof assumes matching frame data and empty graph name tables, and
stops before the caller executes. It does not establish reachability,
relate the remaining continuations or certify a whole translation.

The loop trace is an execution example. Nested call, returned-view
and receiver examples also have certificates.

This is a propositional judgment, not yet a finite checker. The graph,
signatures, outcome law and source correspondence still need independent
justification. Lexical scopes, event-only hooks and fixed store trees
remain limitations of this step. No release gate is claimed.

## Translate structured Core2 statements into the graph

[Translation](theories/LowerCore.v), [simulation](theories/CoreBridge.v) and [examples](theories/BridgeCases.v)

LowerCore.build translates a call-free fragment of the actual Core2 statement syntax into a finite CallGraph. It handles atomic evaluation and assignment, sequencing, conditionals, while loops and lexical borrows. Calls and returned views explicitly fail translation, even in dead branches. The layout proof checks every emitted successor against the structured statement and its continuation.

CoreBridge.simulate compares Core2.advance and Effects.observe. A finite source failure reaches graph Wrong. A finite source completion reaches graph Done with the same store, a unit result and an empty trace. The proof allows different step counts. It has no loop trip bound. CoreBridge.source_safety transfers a graph certificate back to every reachable source configuration from matching entry facts, including prefixes of nonterminating runs.

BridgeCases certifies a generated loop by restoring its header invariant after a mutable borrow. The theorem rules out source failure for every matching initial store. A second loop writes under a shared borrow. Its source failure excludes every graph certificate for those entry facts.

[ReflectCore](theories/ReflectCore.v) proves the converse. For every successfully translated statement and initial store, exact_outcomes equates finite graph observations with reachable source outcomes. This excludes extra failures, stores and traces. The proof inducts on graph fuel. When sequencing or resuming a continuation takes zero graph steps, a second measure counts pending sequence work and strictly decreases.

The no_terminal corollary equates exhaustion of **every** graph budget with absence of a reachable source result or failure. Exhausting one budget proves no such thing. The spin_forever example proves this for a constant true loop whose body sequences two skips. These results compare terminal behavior only. They do not decide termination, equate intermediate states or construct certificates from safe executions.

Calls, argument evaluation across frames, returned selectors, translation of Core2 typing derivations, destruction traces and the surface compiler remain open.

## Check last use across calls, aliases and deferred reads

[Model and proofs](theories/LastCases.v)

[Live](theories/Live.v) gives shared local views stable identities.
Watch protects an anchor and selects a projection. Alias copies both.
Last is an instruction of the graph. The model checks a claimed last use and
does not infer one. A premature Last fails at the later use. Omitting a
needed Last retains protection and can reject more programs. Soundness
therefore does not depend on the liveness analysis, provided lowering
preserves each use and its identity. Last removes just that binding. Touch and ReadNamed require a remaining
binding. The graph carries these names across region exits without
restoring an obsolete snapshot. A deferred use is checked when drained.
A saved view needs a distinct live identity through cleanup.

Core2 pending masks protect all live anchors during writes, moves,
reservation and descendant calls. The audited bridges relate permission
checks and named reads to Origins transfers. For a local transfer history
the generation semantics can erase Last and still read the right stamps.
There is no runtime clock in the graph. A full extraction of per-frame
histories from arbitrary source runs remains open.

The formerly lexical example now checks with an explicit last-use edge
before the deferred write. A forged end followed by a deferred read has
no certificate. Other graph cases cover reassignment, a bad incoming
arm, saved exits, discriminant protection and disjoint projections.
Typed neighbors show a loan may actually end. These are lowered shapes.
No source checker or inference of Last is supplied. Existing lexical
grants remain available for exclusive authority, reborrows and returned
selectors. Shortening those grants in general needs further work.

## Lower an optional pattern with a borrowed or copied payload

[Source semantics, lowering and proofs](theories/PatternLowering.v)

PatternLowering gives a small source semantics and an executable lowering for the common successful arm of an optional pattern in #35. A tag test selects the arm. A numeric binding takes a snapshot. A non-copy binding borrows the entire matched place and selects the payload. The generated graph releases that loan after the read. The other arm skips the binding.

For every input, replacement and scratch value, agrees checks the observed value, final slots or conflict against the source semantics. exact_acceptance proves that a certificate exists exactly for legal arms in this fragment. Even replacing a borrowed value with identical bits invalidates the old generation. The general live_root and live_move lemmas exclude overlapping changes while the root remains in the origin table. A separate example rejects a mutable call even when its body does nothing.

Two counterexamples matter for the eventual frontend proof. Inventing a copy yields a certifiable graph for a source conflict. Protecting only the payload allows a tag write. The checker therefore needs evidence for both the payload type and the matched root.

The fragment has one optional binding, one observation and one replacement in either order. It models owned content as an opaque integer token and pads the inactive field. It assumes the source type classification and normalization of the two surface forms. Nested patterns, heap representation, arbitrary arm bodies and production lowering remain open.

## Schedule destruction from live slots in the call machine

[Model and proofs](theories/DropCases.v)

Declarations retire in reverse order after reached defers. Replacement inspects the old value after RHS evaluation. Frame exits use the remaining flags. A failed hook stops the schedule before installation. The prefix theorem requires layout permission at each reachable step, including restrictions on partial moves. Plain layouts inherit graph safety. The block example has a certificate. Hook examples replay concrete traces. Hooks have supplied outcomes and stable absolute-place layouts. Terminal snapshots are diagnostic. Temporary ownership, arbitrary hook bodies and compiler correspondence remain open.

## Evaluate unsigned indices and protect the collection through last use

[Model and proofs](theories/Selection.v)

IndexInto receives an evaluated integer through the ordinary expression and return path. ShapeOf reads the actual root shape. Integer leaves in field order represent a fixed collection, with unit contributing zero elements. Selection proves either a defined bounds panic or the exact integer path passed to Watch. The loan protects the whole root. A moved index stays moved on a bounds panic and deferred work stops. The single-element deferred replacement has a certificate and the sibling conflict admits none. Dynamic resizing, general element types and source lowering remain open.

## Check private closure captures alongside indexed loans and cleanup

[Model and proofs](theories/ClosureCases.v)

WithClosure installs checked grants for a fixed, nonescaping local closure. Captures.body can inspect or change integer projections. Validation checks access even for unused bodies. Invocation uses ordinary graph jobs. Caller operations in this region are restricted to Captures.use. Saving the closure fails. Restoring grants preserves named loans. The combined certificate keeps an indexed view live across a shared closure, reads it, ends it and permits deferred replacement. A separate trace checks destruction order.

The #61 baseline maps to these graph obligations.

| Source cases | Graph evidence | Remaining translation obligation |
| --- | --- | --- |
| closure_gap | closure_gap and closure_lie | Preserve uses across unrelated closure syntax |
| reassign, join, stored | reassignment_bad, one_arm_bad, stored_bad | Track assignment and stable element identities across all paths |
| saved, break_value | saved_fall_bad and saved_break_bad | Keep a separate result identity through cleanup |
| pattern, match_arm, copy_payload | discriminant, shared by all three | Select the protected root on successful non-copy matches |
| index | indexed_bad | Preserve collection granularity |

Each negative excludes every certificate for its specified graph and entry facts. This relies on faithful lowering. The graph cannot detect an omitted source use, an invented copy or an incorrect anchor by itself. No general heap, escape analysis, arbitrary closure bodies or frontend agreement theorem is supplied. Keep the source pairs as an independent acceptance test.

## Require positive ownership examples alongside the rejected graphs

[Model and proofs](theories/Neighbors.v)

Neighbors pairs the #61 graph obligations with constructive entry certificates. Pattern and match-arm share a successful borrowing path. The scalar copy case carries a value across replacement. Other examples end a loan before a sibling write, kill an origin on both incoming paths, or preserve an owned result across deferred cleanup on fall and break. Concrete replays distinguish the saved value from the overwritten one.

These are small graph witnesses. Strings, variants, heap collections and source-to-graph correspondence still require separate work. Keep running both sides of the source pairs.

## Link independently certified functions through their signatures

Modular.function_ok quantifies over every admitted entry prefix, grant environment and opaque caller continuation. A domain is an explicit precondition at every call. Push checks entry facts and requires a continuation for every permitted result. Pop and Project must establish that result relation, preserving the prefix and checking returned selectors. Function proofs cannot finish the root. Modular.link constructs the original CallGraph certificate by linking local invariants along finite runtime stacks. Recursive calls use the same signature rule, with no depth bound or termination claim.

One unary proof serves two root sites and a recursive call with a reachable base case. A separate linked example returns a shared selector after cleanup. The examples restrict their domains explicitly. The theorem is propositional and still parameterized over arbitrary stack tails. An executable finite validator, isolation of unchanged code for incremental reuse and source correspondence remain open. For destruction with a shared store refinement, see [FlagLink](theories/FlagLink.v) below.

[Proofs](theories/Modules.v)

Both root sites call the same recursive entry. This example does not exercise mutual recursion between distinct bodies.

[MissingBody](theories/MissingBody.v) removes the callee entry instruction while preserving its signature and both caller sites. The root proof still holds, but the missing entry makes the library premise false. The graph reaches Wrong, and graph safety rules out every whole-graph certificate for those entry facts.

## Track correlated drop flags across whole moves and joins

Flags.closed strengthens the store information available to destruction with a separately checked refinement. It retains the original graph obligations. The refinement must hold on entry, permit each schedule and survive every successful ordinary transfer. Flags.prefixes proves safety for the existing Lifetime.observe including hook failure. The old Lifetime.closed remains sufficient when ordinary initialization facts alone suffice.

For a hooked pair, one flag admits either both fields present or both absent at a join. The actual cells determine which schedule runs. Half-empty records are excluded by proof of preservation. Both a whole move into the result and a conditional move have certificates for arbitrary input integers and hook outcomes. Traces distinguish skip, destruction and abort. This is a semantic refinement obligation. Automatic flag inference and arbitrary temporary lifetimes remain open. [FlagTransfer](theories/FlagTransfer.v) links a caller and callee using one such refinement.

[Proofs](theories/FlagCases.v)

[HookBoundary](theories/HookBoundary.v) links two separately proved entries
with the same signature. Both consume a record and return seven. One moves
the whole parameter and the other moves its second field. Ordinary graph
execution gives the same final store and result for both. Without a user
hook, field destruction also completes.

With a record hook, the field move rejects immediately. No closed drop
refinement can admit that initial state. Independently, ordinary execution
reaches pop with one live field, where the hook lacks permission. The hooked
machine never reaches that pop. These are graph results for a fixed layout.

## Certify the deferred loop by induction at its header

The invariant at PC 6 retains the initialized slot, outer defer and opaque return continuation. Both outcomes of the integer test are checked. Continue drains the iteration cleanup and must re-establish exactly that header. Break installs its saved result after cleanup and proves the signature result. Modular.link yields CallGraph.certified for CallCases.loops. The proof bounds only straight-line distances to the next cut or exit. It assumes no trip bound and proves safety without termination.

[Proofs](theories/Loops.v)

## Use one bounds panic for unsigned indices

The graph receives an already converted usize represented by a nonnegative integer. A raw negative is a malformed graph input. Width and conversion are frontend obligations. Selection and the panic payload use binary naturals. Only an in-range offset is converted to unary for list lookup. The converted 64-bit maximum now produces the same ordinary bounds panic as the language, without constructing a unary integer of that size. Older natural-index machines inject their offsets losslessly into the same reason.

[Proofs](theories/Usize.v)

## Pin the ownership review cases and executor checks

ReviewSuite collects 58 examples by review file, including the compiler lead's cases from #67 through #72, with the duplicate block examples shared. Reservation is observed before activation can mask the fault. Projection returns a nonexistent field to a caller that never reads it. Both have live neighbors. Out-of-range probes require rejection of an exclusively borrowed or missing root before a bounds panic can bypass Watch. Authorized roots produce the exact bounds payload. Further cases exercise a nonzero frame base, name isolation, repeated Last and invalid projections. ReviewDrops retains the counterexample for the original weak initialization facts. The README now explains the checked Last boundary. These are model regressions, with no production changes or mutation score claim.

[Proofs](theories/ReviewSuite.v)

## Checked last use for exclusive local views

[Proofs and examples](theories/ExclusiveLast.v)

WatchMut acquires a private writer for a frame-local owner. IndexMut uses the same evaluated unsigned selection and bounds proof as IndexInto. A projected writer protects its whole anchor. Ordinary owner access, moves, borrowing, cleanup and descendant calls see the exclusive mask. SetMut and ReadMut remove only their own token for one permission check. LastMut releases it without changing lexical scope. Shared and exclusive names occupy separate namespaces.

ExclusiveLast proves exclusion for ordinary authorization and for every other writer during private access. It certifies an indexed update and a later mutable call on the same owner after release. Omitting release before reservation, ending before a write and ending before a deferred use each rule out every certificate for their example. Disjoint writers can end out of order.

These are explicit graph identities. Lowering must preserve each use and distinguish successive bindings. This covers local owner roots, scalar reads and writes of supplied values. General exclusive reborrows through grants, transferring writer identities, full expression destinations, inference and source correspondence remain open.

## Passing a borrowed callback to a function

[Capture and receiver checks](theories/Callbacks.v) and [modular comparator](theories/CallbackLink.v)

PassCallback supplies a lifted function index and borrowed captures to a receiver. The immediate return edge carries the target and capture count. ApplyCallback forwards the leading grants in order, then the explicit arguments. Each invocation uses normal reservation, activation, cleanup and return checks. Both functions must return owned values. A closure cannot be stored as a value in this fragment.

[CapturePrefix](theories/CapturePrefix.v) characterizes the signature
check for any capture count `n`. `capture_prefix_spec` proves that it
succeeds exactly when both signatures have a formal at each index below
`n`, with identical shape and the same passing mode (`ByBorrow` or
`ByMut`). Even two matching `ByTake` formals fail in a capture slot.
Once both lists contain at least `n` formals, `prefix_suffixes` shows
that appending unrelated parameters to either list changes neither
success nor failure.

`forwarded_slots` connects each such index `i` to `Lend (Via i [])` in
the generated call, regardless of the explicit arguments that follow.
`passage_iff` keeps the separate lookup, destination, owned-return and
receiver checks. Prefix agreement alone does not type the explicit
arguments, authorize a loan or establish that the bodies are safe.

[CaptureGrants](theories/CaptureGrants.v) tracks each capture through
both reservations. `forwarded_grant` assumes prefix agreement, successful
receiver and callback reservations, and the receiver's installed grant
namespace at invocation. At each capture index `i`, both plans grant the
same mode and absolute place. The callback prepends `base + i` to the
original ancestor chain, where `base` counts the caller's active grants.
The capture prefix contains no owned slots, so installation skips no
positions there. The two explicit argument lists need not be alike.

The mixed-mode control starts with one enclosing grant. The receiver's
second capture reborrows it, and the callback's ancestor chain for that
slot is `[2;0]`. Adding a pending shared loan on that place leaves the
namespace and signatures unchanged but blocks the exclusive reservation.
This is a result about successful plans, not about inferring grants or
proving that every compatible signature leads to a successful call.

[CaptureReady](theories/CaptureReady.v) adds the receiver's checked input
facts to those reservation and namespace hypotheses. `forwarded_ready`
shows that each capture target is initialized with the required shape in
any extension of the same caller facts. The receiver's local facts can
change without changing that prefix.

`recheck_inputs` assumes the callback inputs passed their initial check.
With the same grants, scope and caller facts, replacing the receiver's
local facts by a list of the same length preserves `inputs_ok` exactly
when every borrowed explicit argument still has a ready target. Moving
an owned slot needs no such check for that slot. If instead the callback
borrows it, the control requires its initialization bit to remain set.
These are comparisons of fact vectors, not a claim that a move from a
borrowed slot is reachable or that argument evaluation is well typed.

[OperandFrame](theories/OperandFrame.v) proves a stronger result for
**typed Core2 operands**. Their derivation preserves the number of local
slots. When the layout base equals the length of the caller prefix, it
also preserves the initialization facts at every pending place. Nested
calls add protections without losing the enclosing ones. A move can
clear a sibling field, but not the protected field itself.

`activation_inputs` derives the final `inputs_ok` from that alignment,
a successful `call_plan` (including the initial input check) and operand
typing under the plan's protections. `typed_owned_call` uses this proof
to discharge the existing rule's final premise. Neither the rule nor the
checker changes. This preserves static facts, not runtime values.

[CaptureTyped](theories/CaptureTyped.v) checks the generated `forward 1`
operands with an owned move and a shared lend. Only the move can clear
the explicit slot. In a separate nested-call pair, the outer reservation
succeeds in both cases. Moving the sibling field typechecks; moving the
reserved field fails operand typing for every output frame. These are
expression and operand judgments, not proofs of the descriptor bodies.

[CaptureSuffix](theories/CaptureSuffix.v) separates the generated lends
from the explicit operands for any capture count. Given an aligned frame,
a target lookup and matching capture prefixes, `forwarded_call_iff`
characterizes Core2 typing of the generated call. The target must return
the requested owned type, the **whole** call must have a checked plan,
and the explicit operands must type against the remaining formals under
that plan's protections. Only the operand judgment skips the prefix.

With a shared and a mutable capture, an integer literal typechecks. A
unit literal gets the same plan but fails operand typing for every output
frame. This does not replace callback visibility checks, prove the target
body safe or establish source lowering.

[CallbackBridge](theories/CallbackBridge.v) connects this typing rule to
`ApplyCallback`. After successful passage and both descriptor lookups,
`passed_invocation` considers a listed invocation with a matching saved
`Carry` destination and an aligned frame. It recovers the argument and
destination checks and the exact generated call. The plan that protects
the explicit operands also determines the decoded `Reserve` effect.
On a matching store, reservation enters `Gather` with the store and trace
unchanged. Listing a PC does not by itself make that PC reachable.

The two-capture control starts with one enclosing grant and reaches the
invocation and `Gather` for any literal. On that same graph, the generated
call types exactly for an integer-shaped literal with unchanged local
facts. Removing the saved edge blocks dispatch. Adding a conflicting
pending loan instead blocks reservation after dispatch. These last two
controls compare states, not paths from the sender. The general result
does not prove argument execution, target-body safety or source lowering.

The caller supplies a finite list of receiver PCs. The graph checks membership, both branch successors, argument visibility and allowed destinations. The receiver can invoke repeatedly, branch on a result, return it or return a literal. It cannot directly name the private capture prefix. The lifted body can use the grants. The list is proof evidence checked by the model. No runtime check in Andlang is proposed.

Modular domains can constrain the incoming target and capture count. Each call site proves that precondition. Earlier domains ignore the added argument. CallbackLink links separate proofs for a receiver and a two-argument truth-value comparator. It also proves the concrete comparison result for all integer inputs interpreted as booleans. Callbacks certifies repeated mutation of a borrowed capture in a whole graph, checks two possible targets and rejects conflicting loans, capture upgrades and forged continuations.

This covers a restricted nonescaping callback protocol. It does not implement sorting, arbitrary receiver instructions, forwarded closures, stored closures or source conversion. Capture compatibility is checked at passage. Explicit operands are checked at reachable invocations. A full source checker must also type unused bodies. The comparator example fixes the callback target and has no captures.

### One receiver for different callback targets

[CallbackInterface](theories/CallbackInterface.v) proves `callback_receiver`
for any graph whose instruction at PC 1 invokes its incoming callback once
and returns the result. The `accepts` precondition requires one shared
integer capture, a separate target entry and an exact descriptor lookup.
The receiver proof forwards the grant and accepts any integer result. It
uses neither the target body nor a list of possible target numbers.

`target_library` supplies the separate body proofs needed by `Modular.link`.
`both_sites` certifies two entry points in the same graph. For every initial
integer `z`, `results` checks that the first returns the captured `z` and
the second returns 9. Both leave `z` in the caller's slot. Changing only
the first target's parameter from shared to exclusive makes dispatch fail:
`upgrade_rejected` rules out a certificate at the first site for any entry
facts and postcondition.

That shared interface has no explicit callback arguments.
[CallbackMutable](theories/CallbackMutable.v) gives a second reusable
receiver proof for one exclusive integer capture and one owned integer
argument. The receiver forwards the grant and moves its own slot into
the callback. `target_inputs` checks the capture both before and after
that move. The receiver needs the target descriptor and a separate entry,
not the target body. The two bodies are checked separately before linking.

Both root sites copy the captured integer before activation. Both targets
replace that integer. For any initial and replacement values, the first
site returns the saved copy and the second returns the replacement. Both
leave the replacement in the caller's slot. Giving the receiver only a
shared grant or moving from its hidden capture slot instead of its owned
argument rules out every certificate at the first site.

Both interfaces fix the capture place, caller prefix and grant chain.
Neither proves capture inference, source lowering or multiple captures.

[CallbackCopy](theories/CallbackCopy.v) checks the closure call `g(d)` in
[the copy-argument fixture](../tests/run/own/borrowed_copy_argument.and)
using one integer for the observed field. The receiver reserves the
exclusive capture, copies that same place into an owned argument, then
moves its copy into the callback. The callback writes the capture before
reading the copy.

- `snapshot_certified` checks the graph through both returns.
- `snapshot_result` pins the value and store separately. For any initial
  and replacement integers, the result is the initial value and the
  caller keeps the replacement. With the fixture’s inputs, the model
  returns 7 and leaves 5. The fixture prints the return value but does
  not read the captured field again.
- `move_rejected` changes only the initial copy to a move of the original.
  The pending capture blocks the move during argument evaluation for
  every choice of entry facts and postcondition.

This assumes the copy decision and the graph. It leaves source lowering,
aggregate representation and the calling convention open.

[CaptureOrder](theories/CaptureOrder.v) checks two exclusive captures of
the same type through two invocations with an explicit owned argument.
Both orders certify. The first capture receives the argument and the
second supplies the result. The execution theorems fix both the value
and the surviving caller store for all integer contents and either order.
The checked behavior is for this graph and its fixed lifted body.

### When a closure argument aliases its capture

[ArgumentClosure.v](theories/ArgumentClosure.v) models the
[conflicting call](cases/ownership/argument_closure.bad.and) and
[separate clone](cases/ownership/argument_closure.good.and) with an
exclusive capture and a shared argument. Given individual authorization
for both accesses, `capture_compatibility` proves that reservation of
this two-operand list succeeds exactly when the physical places are
disjoint. It applies to projections and accesses through grant names.

Both graphs pass callback dispatch. The receiver takes the capture and
the explicit argument together, so the alias fails at receiver reservation,
before either body runs. `alias_rejected` excludes every certificate for
that graph at entry, regardless of initial facts or postcondition.
With distinct slots the receiver forwards both grants and the graph
certifies. For all starting integers `a,b`, the callback writes 6 through
its capture, reads and returns `b`, and leaves the caller with `6,b`.
Equal starting contents are allowed.

The integers stand for lengths. The graph assumes separate storage for
the clone and a shared argument. It does not prove cloning, string
semantics, capture inference, source loan timing or compiler lowering.

## Link drop flags across a take

[FlagLink.v](theories/FlagLink.v) uses the signature and continuation
obligations of Modular with a shared store refinement. Each local proof
also establishes Flags.valid at its own states. This checks destruction
permission and preservation across every ordinary successor, including
push and pop. Linking yields Flags.closed, so the existing prefix theorem
applies to execution with hooks. Ordinary certification alone is insufficient.

[FlagTransfer.v](theories/FlagTransfer.v) proves the two sides separately.
The caller moves its record into a take argument and accepts any integer
result. The callee leaves the record live at return. While suspended, the
caller slot is vacant and the callee slot is whole. The examples distinguish
one hook followed by ordered destruction from a hook panic before pop.
Allowing a half-live callee record at that pop contradicts permission.

The example fixes the caller prefix, one call depth and a resolved hook
layout. The prefix theorem excludes Wrong for arbitrary integer fields,
fuel and hook failures. The exact traces are concrete tests. This supplies
neither automatic flag inference nor a general source destruction theorem.

## Resume a receiver after a child reborrow

[ChildLast](theories/ChildLast.v) checks a mutable receiver passed through
a real call. The child writes first. The receiver writes next. If the last
read still needs the child, the receiver write conflicts. Otherwise the
graph ends the child before that write, without leaving the block.

`EndChild` handles one fresh grant in the innermost block with no queued
jobs. It checks the newest grant index against the saved depth and current
length. As with unwind, it relies on the saved outer scope installed by
graph execution. It restores that scope with a vacant child name. Region
and private view state stay installed. The dead name rejects every access.
Each older name has exactly its original permissions, including enclosing
restrictions. Repeated release and release with queued cleanup reject.

For this fixed statement family, the final read determines the lifetime.
Core2 expresses it by lexical nesting. The graph keeps the region open.
For arbitrary integer inputs and writes, both executions reach the stated
outcomes within 80 steps. Source completion is equivalent to existence of
a graph certificate. A separate projected-field pair exercises overlapping
writes. The retirement pair checks the writer mask during declared cleanup.

[ChildBranch](theories/ChildBranch.v) tests the initial integer through
an exclusive child of a mutable receiver. Each arm writes through that
child and either ends it or takes a no-op edge. Both arms join at a
single write through the parent. `join_write` proves the selected child
value is still in the store there and the parent has write permission
exactly when the taken edge ended the child. Thus the final write cannot
hide a wrong child value, nor can a later read explain the conflict.

`certificate_iff_both` proves that a graph certificate exists for the
initialized integer entry facts exactly when **both** edges release the
child. Zero and one witness the two paths. With both releases, the graph
and the lexical Core2 program leave the same final store for arbitrary
initial and written integers. This compares concrete executions of one
family, not a translation theorem.

[ChildLoop](theories/ChildLoop.v) checks a cyclic graph with a mutable
integer receiver. A zero input returns immediately. Each nonzero trip
opens an iteration, writes through a fresh exclusive child, ends the
child, writes through the receiver and continues. The proof uses
`induction_at_cut` at the receiver test. It bounds the distance to the
next test or exit, not the number of iterations. `loop_certificate_iff`
requires the release even though a zero input never visits it: without
it a nonzero input reaches a conflicting receiver write.

`one_back_edge` restores the complete header frame in 17 graph steps,
including the original grant and name tables and the empty region stack.
A zero parent write makes the next test exit. For nonzero input and a
nonzero parent write, `repeat_header` proves the exact control, store
and empty trace after any positive number of trips. No child names or
regions accumulate. The proof fixes one initialized caller integer and
one receiver grant; it does not require termination.

[ChildCleanup](theories/ChildCleanup.v) checks a different way to resume
the receiver: leave the child block with `FallTo`. Its deferred jobs
write through the child and then run hooks 7 and 8. `release_boundary`
shows that even when hook 8 has left the queue to execute, the child
still has the write grant and the parent is blocked. Only after both
hooks succeed does unwind restore the saved receiver frame. `Via 0`
then names the parent again, which writes and returns its own value.

For any initial integer, both writes and any hook failure policy,
`child_cleanup_outcomes` gives the final store and event trace. A failing
hook ends execution with the child write and callee slot still present.
Hook 7 failing skips hook 8. Replacing `FallTo` with `EndChild` fails at
the release instruction itself, before any queued job. No postcondition
can certify that graph for the initialized integer entry facts.

These examples do not infer lifetimes across general control flow or
cleanup, translate dynamic receiver indexing, or establish frontend
behavior for `FnBuilder.here`. The record examples are graph observations.

## Evidence-table validator

[GraphCheck](theories/GraphCheck.v) is a decidable checker for evidence
tables over `CallGraph`. `validated_certified` proves that acceptance
implies `certified`. With `graph_safety`, a run from a store matching the
entry facts never reaches `Wrong`; no termination is claimed. Gate 1
required this theorem for the whole graph language; this module covered
its first slice, and `validated10_certified` completes it (see the end of
this section).

Each table row is a PC paired with the facts for the function's own
locals and parameters. The caller prefix, scope and grants are never
named. `sym_atom_sound` and `sym_write_sound` show that the symbolic
checks imply Core2 typing in every caller context satisfying
`inputs_ok`. `validated_function` then gives `function_ok` for any
domain, and `Modular.link` composes the functions with a separate entry
table whose `Give` must match a declared result shape and final facts.

The slice accepts only `Eval` of atoms (literals, integer copies through
locals or borrowed parameters at any declared field path, moves of
locals) with `Ignore`, `Store`, `Test` and `Give` destinations. A row
whose node is outside this slice is rejected, never accepted. Code that
no row lists is not scanned. In the controls, the entry body stores,
tests and moves a local and runs to its declared result. The table for
an uncalled function that writes through its exclusive parameter is
checked too. Reading before initialization, writing through a shared
parameter, a missing function table, wrong final facts and a wrong
result shape are each rejected by computation. Calls, regions and borrows, cleanup and early exits,
indexing, private names and callbacks remain to be added.

[GraphCall](theories/GraphCall.v) adds calls whose arguments lend the
caller's own locals or pass owned literals and moved locals.
`validated2_certified` replaces the first theorem for this larger
fragment. `reserve_shift` shows that the symbolic plan, computed with
places relative to the frame, is the actual reservation in every caller
context satisfying `inputs_ok`. `sym_inputs_sound` derives the callee's
`inputs_ok` from a decidable check that each lend is initialized, has
the formal's mode and shape, and is compatible with every other lend.
Owned arguments are checked while the planned lends are pending. One
invariant covers the reservation, each argument, the callee activation
and the resumed caller. Lending a borrowed parameter onward, nested
calls as arguments and view results are not yet accepted.

In the controls, the entry body lends a local exclusively with a literal
argument, and the callee moves that argument through its parameter. The
run finishes with the result shape and initialization facts the table
declares. Moving a lent local, lending an uninitialized local, lending
one local exclusively twice and a callee writing through a shared
parameter are each rejected. With identical tables, lending two
distinct locals exclusively is accepted while lending one local twice
is not, and moving another local during the call is accepted while
moving the lent one is not.

[GraphForward](theories/GraphForward.v) also accepts lending a borrowed
parameter, or a field of it, onward. `validated3_certified` covers this
fragment. Its functions are certified under the added assumption that
their incoming grants are pairwise compatible. `reserve_disjoint` shows
that every successful reservation establishes this, so each call
discharges it for its callee. With that assumption, two lends of
different parameters cannot conflict, and two lends of one parameter
conflict exactly when their paths overlap and at least one is exclusive. A forwarded lend cannot ask for
more than its parameter holds, so a shared parameter cannot be lent
exclusively. `reserve_real` shows that the symbolic plan equals the
actual reservation in every valid caller context. Nested calls as
arguments and view results are still not accepted.

In the controls, a function lends its two exclusive parameters to a
second function that writes through both; the run ends with those
writes. With identical tables, lending one exclusive parameter twice is
rejected while lending it twice as shared is accepted, and a shared
parameter can be lent onward as shared but not exclusively.

[GraphNested](theories/GraphNested.v) also accepts calls as owned
arguments of other calls, nested to any depth. `validated4_certified`
covers this fragment. While a call's arguments run, its own lends are
pending. A lend in the first argument slot is pending as shared, and
every other lend at its own mode. The validator checks
each nested call's lends, and the owned arguments it evaluates, against
every pending layer. The proof keeps the layers apart, so each nested
frame is exactly the protected frame of the call around it.
`reserve_protect` and `inputs_protect` show that pending loans can only
deny a reservation or an input authorization, never change their
results.

In the controls, `put(mut y, mut x, get(&y))` runs and stores `y`'s
value into `x`. With identical tables, `get(&x)` is rejected, because
`x` is pending as exclusive. The slice-2b validator rejects the same
graph. View results are still not accepted.

[GraphScope](theories/GraphScope.v) and
[GraphRegion](theories/GraphRegion.v) add lexical regions and borrows
inside a function: `Open` of a block, `Borrow`, `EndChild` and `FallTo`.
A table row now also lists the open regions, innermost first: a plain
region, a live child borrow, or a child that was ended early. Each child
records its resolved source, a caller local or a borrowed parameter, and
the chain of children it was borrowed through. `sauth_sound` shows that
when the decidable symbolic authorization over that list succeeds, the
machine's `authorize` on the realized scope succeeds with the same place
and delegation chain: names resolve through the regions, and each live
child's footprint is checked except along the chain. The
atom, write, reservation and argument checks of the earlier slices are
restated over it, so calls, nested calls and stores work inside regions
and can lend a live child onward. `validated5_certified` states that an
accepted table implies `certified`.

In the controls, main borrows `x` mutably inside a block, passes the
child to a call that stores through it, ends the child and leaves both
regions; the run returns the stored value. With identical tables,
lending `x` through its owner while the child is live is rejected. A
table that drops the child at the call, or keeps it after `EndChild`,
is rejected. The slice-2c validator rejects the same graph. `Iter`
regions, `Continue`, `Leave` (break), deferred jobs and view results are
still not accepted.

[GraphView](theories/GraphView.v) adds view results: a callee ending in
`ReturnView` and a caller binding the call with `BindView`. On the
callee side the validator checks that the selected origin and path are
allowed by the declared signature and that every advertised origin is a
borrowed parameter; given the callee's checked call inputs, the
machine's origin locks and return scope then exist. On the caller side the view becomes one more child level whose
footprint is the advertised origins. The callee may select any allowed
origin and path, so the caller's table must have a successor row for
each of them, not only for the one a particular callee makes; the
validator enumerates them from the declared types. View calls are
accepted as statements bound by `BindView`, not as arguments of other
calls. `validated6_certified` states that an accepted table implies
`certified`.

In the controls, `pick(mut x)` returns a mutable view of `x.Snd`; main
writes 7 through it, leaves the view's region and returns `x.Snd`, and
the run ends with `x = (3,7)`. With identical tables, writing `x.Snd`
through its owner while the view is live is rejected. Dropping the rows
for the `Fst` selection, which this callee never makes, is rejected, as
is a callee that selects the whole pair. The slice-3a validator rejects
the same graph.

[ReturnedOrigin](theories/ReturnedOrigin.v) tests the shared result case
with `validate7`. Both callees select the first integer of the same pair.
One receives the pair and the other receives only its first field.
Before the caller reads the returned view, it tries to store 7 through
the owner. For the whole argument, `no_table` rules out either field
write for **every** function table, caller table, result shape and final
facts. For the projected argument it rules out the first-field write.
The second-field write has a table, a certificate and a replay returning
the original first integer for arbitrary initial integers. Both writes
validate after reading the whole-argument view and leaving its region.

The [source cases](cases/ownership/README.md#check-a-candidate-against-the-remaining-failures)
also exercise reassignment. The graph starts at the call with initialized
fields and binds the result directly. It abstracts away string storage,
reassignment, last-use inference and source lowering. Rejection by this
validator alone does not prove absence of every semantic certificate.

[GraphJobs](theories/GraphJobs.v) and [GraphLoop](theories/GraphLoop.v)
add deferred jobs and loops. Each table level now also lists the jobs
pending in its region: `Defer` prepends ordinary jobs, `Declare` adds the
retirement of a local, and `Perform` runs one job at once. Leaving a
region by any route (`FallTo`, `Continue`, a returned value, a `Leave`
break or a view result) runs its pending jobs, until one of them panics,
and is checked level by level. `Iter` regions are accepted: `Continue` goes back to the loop
header and a `Leave` break writes its value through the loop's break
receiver before continuing. Jobs follow the same borrow rules as other
reads and writes. While a view result is unwinding, under the origin
locks, only jobs that touch no memory (hooks, assertions and panics) are
accepted. A retired local's facts are cleared, so reads of it are
rejected until it is written again. `validated7_certified` states that an accepted table implies
`certified`.

The controls include a two-iteration loop with a deferred hook,
`Continue` and a `Leave` break whose value 9 is received into `y`; it
runs to 9 with both hooks emitted in order. The table must list the
deferred job, and the slice-3b validator rejects the graph. With
identical tables, reading a local after its declaring block retires it
is rejected while reading another local is accepted, and an assignment
job performed while `x` is lent exclusively is accepted through the loan
and rejected through the owner.

[GraphNames](theories/GraphNames.v), [GraphIndex](theories/GraphIndex.v),
[GraphPrivate](theories/GraphPrivate.v) and
[GraphSelect](theories/GraphSelect.v) add a frame's private names and
literal indexing. Each table row also records the frame's names: shared
named views over its own locals with their selected paths, and exclusive
writers. Places are local to the frame, so rows still do not depend on
the caller, and a callee starts with no names. `Watch`, `WatchMut`,
`Alias`, `Last`, `LastMut`, `Touch` and `SetMut` jobs and the `ReadNamed`
and `ReadMut` nodes are checked. A shared name protects its whole anchor,
and a writer protects its root from every access except through that
writer. Every other read, write, borrow and call argument is checked
clear of these protections. `IndexInto` and `IndexMut` are accepted only
for a nonnegative literal index into a place addressed through a local
owner (the whole local or one of its fields). An index past the end
panics, which is a defined outcome; the facts carry no integer values,
so a computed index is still rejected. While a view result is
unwinding, the validator conservatively accepts only hooks, assertions,
panics and the name-only jobs `Alias`, `Last` and `LastMut`, even where
the machine could run a disjoint memory job. `validated8_certified` states that an accepted
table implies `certified`.

The controls bind element 1 of a pair to a shared name, read it, release
it and then write the pair; the run returns 4. With an identical table,
writing the pair before the release is rejected, and that graph goes
wrong at run time, so no certificate exists for it. A second pair
differs at one program point only: reading the live name is accepted,
writing `x.Fst` in its place is rejected and goes wrong. A private writer
obtained by `IndexMut` is written and read through and then released;
reading the other field while it is live is rejected with the same
table and also goes wrong. Index 2 into the pair is accepted and panics
with `BadIndex 2 2`; index -1 is rejected. The slice-3c validator
rejects that indexing graph. Closures (`WithClosure`) and callbacks remain.

[GraphClosure](theories/GraphClosure.v) and
[GraphCapture](theories/GraphCapture.v) add nonescaping closures
(`WithClosure`). A closure row is checked in three stages: capture
installation, body validation and execution of the generated jobs. Each
capture, in the machine's order, is authorized clear of the frame's
names and of earlier captures and becomes a fresh child grant in the
table's scope, without opening a region. The body's accesses are then
validated through those grants, and the jobs generated by the closure's
uses (calls of the body and reads or writes by owner) are checked under
the captures. After them the scope returns to the one before the closure.
A closure that is saved (`SaveClosure`) or whose body names a capture
that does not exist is rejected, as the machine rejects it. Every row the
slice-4a validator accepts is still accepted with the same obligations,
which carry over because a larger invariant preserves them
(`obligation_mono`). `validated9_certified` states that an accepted
table implies `certified`.

The controls capture `x` exclusively for a body that sets it to 5, call
it and then read `y`; the graph is certified and returns 5. With the
same table, reading `x` by its owner instead of `y` is rejected, and so
is capturing `x` shared for the writing body; both graphs go wrong. With
two captures, `x` exclusive and `y` shared, writing name 0 sets `x` to 5,
while writing name 1 is rejected and goes wrong, so the capture order is
observable. The slice-4a validator rejects the closure. Callbacks (`PassCallback` and
`ApplyCallback`) and computed indices remain.

[GraphCallback](theories/GraphCallback.v) and
[GraphApply](theories/GraphApply.v) add callbacks. The evidence adds an
interface for each receiver entry: the capture count and the target's
parameters and owned result. The link domain `D10` requires that a
receiver is entered only with an incoming target of that interface which
is not itself a receiver, so `ApplyCallback` never runs without a
callback. The rows are checked against an instantiated graph in which
`PassCallback` is an ordinary call of the receiver and each
`ApplyCallback` is an ordinary call of a stand-in function, named by the
evidence, with the target's signature. The unchanged slice-4b function
and row checks validate the original functions and main against this
instantiated graph; appended stand-ins need no body evidence, since only
their signatures are used. Separate per-row checks keep the machine's
`PassCallback` guards, require the declared interface at both ends and
reject an ordinary call of a receiver. A simulation (`lift`) transfers
local checking obligations from the instantiated graph to the real one.
Related states have the same current activation, caller stack and facts;
pending calls may differ in their callee descriptors and entry PCs, and
the real receiver's return carries a `Carry` wrapper. At a push, the
proof uses the real callee's entry and the shared signature. It is not an
execution equivalence: a stand-in's body need not behave like the target.
`validated10_certified` states that an accepted
table implies `certified` for the real graph, whatever interface and
stand-ins the evidence names.

The controls pass `x` exclusively to a receiver that applies the callback
with an owned 7. The target writes 7 through the capture and returns 9;
the graph is certified, returns 9 and leaves `x` at 7. With the same
table, passing the receiver as its own target, or entering the receiver
by an ordinary call, is rejected, and both graphs go wrong. The slice-4b
validator rejects the callback graph.

With this slice the validator covers every `CallGraph` node constructor, and
`validated10_certified` closes gate 1 of the v0.2 plan. The validator is
sound for every graph but not complete. It rejects an index computed at
run time and accepts only a nonnegative literal index. The facts carry
no integer values, and a raw negative index is a malformed graph input
on which the machine is stuck ([unsigned
indices](#use-one-bounds-panic-for-unsigned-indices)), so accepting a
computed index needs a nonnegativity fact that the tables cannot yet
state.

[GraphJoin](theories/GraphJoin.v) gives the [gate 3 worklist](../docs/design/ownership-migration.md)
a case where keeping one row per program point loses a cleanup. Two
branches defer different hooks and meet at PC 4. `both_required` proves
that every table accepted by `validate10` for this graph contains the
row for each branch, even with arbitrary callback evidence. The rows
differ only in their pending jobs. Either row order works. Dropping
one, duplicating the other in its place or combining the hooks into one
list fails. The two runs each execute just their own hook. When both
branches defer the same hook, one row suffices. These results concern
the Rocq graph and validator. They do not establish that the compiler
lowers a source branch correctly or that the Andlang port agrees.

## Names for joined and stored views

[OgJoinGraphs](theories/OgJoinGraphs.v) replays 75 small graphs through
`validate11`. They were written by hand for the stored-view proposal in
[#346](https://github.com/acoliver/andlang/issues/346). The compiler does not
lower any source program to them yet.

When two branches bind one name to different sources, the validator keeps a
row for each branch and protects both sources. A store into a list adds a
source without ending the earlier ones, so each store needs its own name. A
call result that may view either of two arguments needs a name for each.

Six graphs carry a comment because their verdict is wrong for the program
they stand for. In five of them the graph has too few names and the validator
accepts a write to a source that is still viewed. In the sixth,
`joined_push_all_moved`, every source is named on both branches and the
validator refuses a legal program that moved one of them. The validator checks
the names it is given. Choosing enough of them is an obligation of the builder.

## Not modeled yet

CallGraph and Lifetime compose restricted forms of several features below.
Their safety theorems apply to the decoded graph. A faithful translation
of the full language into that graph remains open.
Still outside Core2 itself: collection index paths; general local declarations
and `var`/`const` distinctions; early exits (`break`, `continue`, or a
return in the middle of a body); `defer`; closures; destructors and drop
order; panics; heap allocation and actual strings/slices; scoped
aggregates and static borrows; last-use loan shortening; and checker or
elaboration correspondence. There are no raw pointers, unsafe code, FFI,
generics, or concurrency.

## Replay

From the repository root, with Rocq 9.3.0 and its standard library:

```sh
make -C formal check
```

`check` scans the Rocq sources for forbidden declarations and tactics,
rebuilds all modules in `_CoqProject`, requires the exact output
`Closed under the global context` for each registered assumptions audit,
and runs `rocq check`
on every compiled project module. No Andlang checker or compiler is needed.
