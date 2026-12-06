# Core0: ownership soundness in Rocq

This is the first kernel-checked slice of the v0.2 ownership model (D023).
It does **not** discharge the full v0.2 release gate or establish that any
Andlang implementation accepts exactly these programs.

## Model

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

## Exact theorem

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

## Spec correspondence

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

## Not modeled yet

`while`, partial moves, and exclusive borrows are all retained. Outside
this slice: local declarations and `var`/`const` distinctions (all slots are
fixed and writable subject to loans); function calls and parameter modes;
returned views and origins; scoped aggregates; reborrows and last-use loan
shortening; heap allocation and actual strings/slices; collection index
paths; nonlocal exits (`break`, `continue`, `return`); `defer`, closures,
destructors and drop order, panics, and two-phase receiver borrows. There
are no raw pointers, unsafe code, FFI, generics, or concurrency. The issue
examples do not claim coverage of their unmodeled surface forms.

## Replay

From the repository root, with Rocq 9.3.0 and its standard library:

```sh
make -C formal check
```

`check` scans Rocq sources for forbidden declarations and tactics, rebuilds
all modules in `_CoqProject`, requires the exact output `Closed under the
global context` from `Print Assumptions core0_safety`, and invokes
`rocq check` on the compiled examples and audit, including their transitive
dependencies. No Andlang checker, compiler, or solver is needed.
