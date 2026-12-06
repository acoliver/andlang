# Core0 and Core1: ownership soundness in Rocq

These are the first two kernel-checked slices of the v0.2 ownership model
(D023). They do **not** discharge the full v0.2 release gate or establish
that any Andlang implementation accepts exactly these programs.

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

## Not modeled yet

**v0.2 stays strict in this model.** Item 5 (two-phase receiver reservation
and activation, including the overlapping copy-out receiver example) is
cut; Core1 does not introduce a separate argument-evaluation permission
phase. No call with an outstanding overlapping borrow argument qualifies
for an exception.

Still outside Core1: collection index paths; general local declarations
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
`Closed under the global context` for each of `Print Assumptions
core0_safety` and `Print Assumptions core1_safety`, and runs `rocq check`
on every compiled project module. No Andlang checker or compiler is
needed.
