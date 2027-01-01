# Moving the self-hosted compiler to the proved ownership rules

Proposed implementation sequence for [v0.2 (a)6–7 and gate 3](../roadmap/v0.2-plan.md).
Start the replacement checker after the gate 1 validator proof replays
for the agreed graph. The existing live-borrow pass remains in force
until cutover. Leave Rust stage0 on its bootstrap rules.

## Keep one admission point

In [check_main.and](../../compiler/src/check_main.and), `owned` calls
`flowed` and then `borrow_checked`. Put the new decision in `owned`,
after elaboration and before any live-function pruning. Keep its result
contract so every consumer sees the same main function or the same failure.

| Consumer | Path to exercise |
|---|---|
| Source and tooling | `check_command`, including `--test` and `--fix`, and [facts_command](../../compiler/src/facts.and). Recheck rewritten sources from scratch. |
| Native output | `compile_c` for single-unit emission and `build_c` for builds, split emission, run and native tests. Include library builds. |
| Core and interpretation | [interp_command](../../compiler/src/interp_main.and) for both commands. Include the test listing and each interpreter test worker. |

The `ir` and `flow` dumps expose earlier stages. Keep those useful for
debugging. No consumer may treat a dump as ownership approval. The
interpreter currently lowers its executable Core **after** admission.
Calling the interpreter from `owned` would introduce a cycle. Factor out
the elaborated operations and their source mapping needed before
admission. Keep execution and emission downstream.

## First implementation change after gate 1

1. Separate body elaboration from the loop calling `flow_fn` in `flowed`.
   Keep old move annotations and drop information available to the
   backends. Run the candidate from the same elaborated bodies, with
   independent analysis state. A failed old move check must not prevent
   measuring the candidate on a well-typed input. Compare separate builds
   if the old pass mutates shared bodies.
2. Build one graph per function and link descriptors before validating
   calls. Preserve expression order, projection paths, moves, capture
   layouts, cleanup on every exit and loop back edges. Carry
   [check-site identities](contract-pilot.md) and spans through expansion.
   Account for templates, instances, closures, tests and library bodies.
   The current [borrow_fn](../../compiler/src/borrow.and) skips instances.
   Reuse a template result only when it covers those instantiations.
3. Compute initialization and loans together. Derive move and destruction
   flags from those facts and compare them with the backend inputs before
   retiring old annotations. Preserve the return-origin and escape checks
   that precede `check_live_borrows`. The acyclic
   [borrow plan](../../compiler/src/borrow_cfg.and) summarizes loops.
   [Use notes](../../compiler/src/borrow_evidence.and) help diagnostics.
   Neither supplies the required invariant.
4. Submit the graph, independently determined entry and postcondition,
   and the proposed rows to the gate 1 validator. Replaying the theorem
   on examples alone does not check a compiler run. Use the proved
   computation or establish correspondence of its executable realization.
   Keep the first conflicting source operation, related site and spec rule
   for diagnostics. Do not label missing evidence as a user loan error.

A useful first end-to-end test is the call in
[the argument pair](../../formal/cases/ownership/argument.bad.and).
Verify that the earlier loan is still present at the nested write and
that the sequenced neighbor passes. Then add an unrelated trailing owned
argument. It cannot erase the earlier loan. Inspect the graph as well as
the result. A missing write can make even a correct validator accept.
[CoreBridge.source_safety](../../formal/theories/CoreBridge.v) applies
only where its lowering succeeds. Track any remaining source-to-graph
assumptions explicitly.

## One ownership MIR (2026-12-15)

The first lowering (`og_*`) went from the typed bodies straight to the
graph. It rediscovered evaluation order, temporary lifetime and cleanup
separately in each construct, and growth stalled
([#233](https://github.com/acoliver/andlang/issues/233)). It is replaced
by one internal ownership MIR. The MIR is compile-time only and built per
function, so its analysis can later be incremental. A small emitter takes
it to the existing graph and `validate10`.

- **Built once, before information is lost.** The MIR is built from the
  elaborated bodies, before flow annotations and before executable Core.
  Core models values and erases loans: a borrowed argument is a load, a
  field write goes through a scratch copy, and a `ref` binding emits
  nothing.
- **A control-flow graph of explicit operations.** Each operand is
  evaluated once, left to right, into a value, a place or a loan, with the
  loan's mode and parent grant. Temporaries end at their full expression,
  guard, arm or extended binding. Reached `defer` blocks become cleanup
  blocks on every exit, last in first out. Patterns test, then commit
  moves and loans. Branches and joins stay in the graph. Grants are
  resolved against the lexical stack when emitted, so nothing renumbers
  them afterwards.
- **Two-phase receivers are reservations.** The receiver is held as a
  shared reservation while the remaining arguments are evaluated. Reads
  are allowed; writes, moves and anything that invalidates it are not. It
  becomes exclusive at the call. The model already provides this:
  `Core2.reserve` holds the first lend in `pending_mode` and checks every
  later lend against its activation mode. The model applies it to
  position 0 of any call, but only an actual receiver gets it. A `mut`
  first argument of an ordinary function is borrowed exclusively before
  the other arguments, so `put(mut v, v.len())` stays E0601.
- **Copies are values.** A copy-type argument to a borrow parameter is
  copied when it is evaluated ([own.param]: borrow and `take` are
  observably the same for copy types). It holds no loan across later
  arguments. `f(x, g(mut x))` for an `i64` or a `copy struct` is legal and
  passes the old value. A non-copy argument is still lent at the call, so
  the same shape is a conflict for an ordinary struct (the argument pair).
  A fixed array is passed by address and stays borrowed for the call even
  when its elements are copies, as the existing checker requires.
  `f(mut x, x)` stays E0601 for every type.
- **Views are names whose ends come from liveness.** A `str` binding is a
  name, never stored. `s.as_str()` of an owned place makes the name watch
  that place, so the place cannot be written, moved or lent exclusively
  while the name lives. Each name ends where it stops being live in the
  MIR's control-flow graph, and ending it later only rejects more. A
  conditional origin is a different watch on each path. A view is lent by
  its origin, which needs the name's one definition to fix every place it
  may view, so only names that cannot be reassigned are lent.
- **A box's fields are separate.** A box owns its contents alone, so the
  candidate gives a box of a struct or tuple, or a box of such a box, the
  shape of its contents and one more leaf for the box itself (`og_box`).
  Two fields of it are then as separate as without the box, and a use of
  the whole box still conflicts with a loan of any part. A move of a part
  out of a box is refused. A box of any other type is one leaf, and so is
  a box of a type that contains itself, whose shape would not end: a legal
  use of two fields of a recursive box is still rejected. The older
  lowering keeps every box one leaf.
- **An element is its list.** The graph keeps a list, an array or a box
  that is one leaf the same way. An element, a part of one and a `for`
  or pattern binding of one are the whole list. Lent to a function, the list is lent to a
  stand-in with the function's signature and the leaf at that parameter;
  the function itself is checked with its own parameters. Once an element
  has been found, its list may not change while the element is still to
  be used where it was found: across a match guard, or while a later
  index of the same place computes.
- **A shared parameter already protects its owned storage.** Where a
  returned `ref` derives only from such storage, the MIR represents the
  referent by a read-only slot. For example, `arena.get(id)` needs no
  additional loan across control flow when `arena` is lent shared.
  The slot belongs to the binding's block: a view of it may not outlive
  that block, even if never used. This rule does not cover storage
  reached through a raw pointer or an independent `mut ref` in a scoped
  value. Where the origin may change, the pilot still requires a loan.
- **One representation.** At cutover the MIR is the only ownership
  analysis. The `og_*` expression lowering and the old planner (`borrow_*`)
  are removed with the old admission path. Executable Core stays the
  execution IR for v0.2. Lowering Core from the MIR is a later
  [roadmap item](../roadmap/post-0.1.md#v03-build-model-and-tier-1-shared-libraries).
- **The model is extended only where the language exceeds it.** The
  graph has no owned value carrying a loan, which `Option[str]`, `(str,
  str)` and iterators need. A model slice is planned from a written proof
  sketch of every affected transition, and adopted only if the pilot
  needs it.

The pilot runs in shadow, with production admission unchanged. It must
decide the hard pairs (returned views, two-phase receivers, scoped
aggregates, conditional origins, deferred cleanup) and every function of
[`lexer.and`](../../compiler/src/lexer.and). It must also keep every
oracle verdict and the 22 pairs, matched by conflict site. If the emitter
starts growing expression-shape planners again, the vocabulary is the
problem, and the model slice comes next.

`andlang oc-census` measures the pilot on a whole program, one line for
each function. Every function is built on its own, and one the builder
refuses keeps its place as a stub with its true signature, so its callers
are still checked. A frame's check reads only its own code and the
signatures of what it calls, so a function's verdict there is the one it
would get in the whole program. A function is counted as decided only
when everything it reaches is valid too. The census is never a verdict.
`--function NAME[,NAME...]` builds only the named functions, the rest
standing in by their signatures, and prints the graph nodes of each,
marking the node a rejection is at: a question about one function takes
seconds, not a census. `--blockers` adds a `BLOCKED` line for each
function not decided, naming the (at most three) functions it reaches
that are not valid. Work is chosen by that payoff: fixing a function
decides every function it alone blocks.

### Scoped result handoff

`first(xs) -> Option[str]` needs protection **before** the caller matches
`Some(s)`. Otherwise `xs.clear()` between the call and the match could
invalidate the text. `Owned` describes storage without a loan; `View`
selects one borrowed place without returning owned storage. Adding a
watch in the emitter would leave the connection between the result and
its loan unchecked. The pilot therefore needs a model extension.

[GraphScoped](../../formal/theories/GraphScoped.v) proves the caller's
part of the handoff for one immutable result and one declared shared
origin. Given a checked reservation, a matching caller store after
cleanup and a value of the declared shape, `scoped_back_frame` shows
that if `scoped_cont` accepts, the corresponding `bind_scoped` succeeds.
One successor row must contain both the initialized slot and its
association with the source. The saved grant identifies the whole
argument lent, even if it is a projection. Pending protections keep
that argument and the new slot from being moved or changed, including
through another grant. They do not replace the caller's existing
protections.

[GraphHandoff](../../formal/theories/GraphHandoff.v) adds the rule
itself, with `validated11_certified` and `validate11_conservative`
(every table `validate10` accepts, `validate11` accepts).
[GraphHandoffAssumptions](../../formal/theories/GraphHandoffAssumptions.v)
prints both closed under the global context.

- A function may return `Scoped t o`: an owned tree whose shared loans on
  its declared origins pass to the caller.
- The callee gives it with the `Hand` sink. `Hand` freezes every declared
  origin during the callee's cleanup, as `ReturnView` does. A plain
  `Give` from a scoped callee goes wrong in the semantics.
- The caller binds it with `BindScoped`, only into a vacant local. The
  call projects one shared grant through the first origin and opens a
  block whose queue retires that local. The grant's footprint locks
  every declared origin and pins the local shared.
- The caller ends the binding with `EndChild`. That ends the grant and
  then retires the local, so the value cannot be used after its loan,
  moved or overwritten while it is live, or escape through `Give`. The
  controls in `GraphHandoff.Controls` check each of these.

Two obligations stay with the MIR builder as translation premises, and
`og_check` must mirror the rule before the pilot emits it:

- **Callee:** the handed value's views come from its declared origins.
- **Caller:** the view parts of a scoped value are read only through the
  binding's grant and never stored as leaves of the bound local.

The pilot's callee side (`oc_hand`) declares a scoped result with a unit
placeholder for each view part (`og_types.scoped_shape`) and hands only
values built of literals, whose view parts are static text, so the callee
premise holds without tracking where views come from. Any other scoped
value, one handed past a `defer` or under a held loan, and every caller of
a scoped function are refused until the caller side is built.

Current limits are conservative:

- The binding's grant goes through the first origin only.
- A `defer` inside the binding's block needs a nested block.
- A scoped callee cannot `Hand` while a binding of its own is live.

Scoped enums and independent mutable capabilities stay restricted. In
particular, the immutable slot does not model updating a lexer's
position or taking its token list.

## Decisions for the candidate (2026-12-14)

Gate 1 closed on [`validated10_certified`](../../formal/theories/GraphApply.v).
These choices fix the shape of the candidate.

- **One transfer, two uses.** Release points are graph nodes (`Borrow`,
  `EndChild`, region exits) chosen by lowering, so last-use inference
  happens when the graph is built. The row check of `validate11` is
  closure of the table under a symbolic transfer. Port that transfer to
  Andlang once, following the Rocq slices and names. A worklist over it
  from the requested entry rows yields the table, keeping states that
  differ as alternatives. The same boolean row check then rechecks the
  finished table, and only that check admits. Grants, view plans,
  private names and callback interfaces are the inputs the transfer cannot
  derive. The builder supplies them, and the check verifies them.
- **Tie to Rocq by oracle.** The port is a hand translation and not a
  proof. A command exports a graph, request and table as a Rocq file whose
  `Example` asserts `validate11 ... = true`. CI compiles those files for
  the ownership pairs, the challenge cases and a fixed sample of compiler
  functions, and for altered tables that must be rejected. Disagreement
  in either direction is a defect. The release claim is "rules proved,
  checker tested" until the port itself is mechanically related.
- **Computed indices.** First try to lower a collection projection to a
  child loan through `Via`, which the validator already checks, keeping
  the index expression's effects and the bounds exit. `FnBuilder.here`
  is the deciding case. If that cannot express it, add an explicit
  conversion to an unsigned index with the existing bounds panic and its
  own acceptance-implies-`certified` proof. Raw negative input stays
  malformed either way.

  *Status (2026-12-19): settled by the first option, with no new proof
  obligation.* The pilot (`oc_index`) never puts an index value in the
  graph. A list or array is one leaf, so an element is a loan of the
  whole list, which the validator checks. Each index expression is
  evaluated into a temporary where the source evaluates it, with its
  reads and effects. The bounds failure is not a path of its own: it
  stops the run with a defined panic (CallGraph `Aborted`,
  `Panics.defined`) after a prefix of a certified path, so nothing
  follows it to check. That the lowering matches the program is tested,
  not proved, like the rest of the port. `FnBuilder.here` is decided
  (valid, census at 2d6c0903).
- **Evidence layout.** Rows are `row8`: PC, slot facts, levels with
  pending jobs, and private names. Callback evidence is the receiver
  interface, the application-site map and the stand-in descriptors
  (`ifc`, `own`, `ph`). [ownership-evidence.md](ownership-evidence.md)
  still describes the `validate3` prototype and is superseded on layout.
- **Lowering abstractions.** `andlang og` gives the graph's verdict
  only. Move checking still runs separately, and parent initialisation
  (E0505, E0510) stays there. An operator, a built-in, or a call of a
  concrete library function becomes a stand-in with the operation's
  signature. An operator's text operands are lent: a `str` as a view of
  what it views (a literal's slot, the `String` of `as_str`, a
  parameter, or a name's source, touched), and a `String`, `char` or
  float place itself; a computed one is refused. A `str` place lent to a
  built-in (`what.to_string()`, `n.starts_with(..)`) is lent the same
  way. A copy read of a field of the `ref` a library function returns
  (`nodes.get(id).span`) reads the view only while the field is read:
  the call stands in lending its arguments as its signature says and
  returns the copy itself, owned by the reader (`og_frozen.view_read`).
  A view a function of the program returns, or a part that is not a
  copy, is refused there. Such a read runs code, so it is neither a
  plain operand of `&&` or `||` nor a place a `return` reads after its
  names end: it is computed while they are live, like any call. An
  instance of a generic function of the program is lowered like a
  concrete function, with its type arguments substituted (its body is
  the template's, checked for those types). A template is checked by its
  instance with `String` for every type parameter, since a parameter is
  never a copy type and `String` is an owned type of one opaque leaf.
  Where the program has no such instance, the candidate makes it
  (`oc_string`), with the instances it calls; the program's own code does
  not change. A template that holds no value of a type parameter is
  checked by any instance of it. Where `String` does not meet a bound,
  such as a trait of the program's own, the instance is at opaque types
  made for that template (`check_bounds.instance_at_opaque`), one for
  each type parameter, associated types included. Each is an owned
  struct of one leaf that implements the parameter's bounds and nothing
  else. A type of the program would not do, since its associated types
  may be copy types, which hide a second use. A call of a bound's method
  is checked by the trait's signature, which every impl has. Refused: a
  template whose bounds name a type it does not give, and one that calls
  itself at ever larger types, whose instances have no end.
  This trusts the library to keep its
  signatures, and the library is checked separately. A stand-in must run
  no code of the program, which the graph leaves out (`og_trust`): every
  function a library body calls is trusted in turn, no value it may
  destroy holds a borrow and has a destructor of the program, and it
  applies no operator, formatting or indexing to a value that is not
  built in. An instance's calls are resolved, so a trait method of the
  program that it reaches is such a call. For the same reason a program that implements a trait,
  or `Drop`, for a library type is refused. A destructor's body is checked
  as any function's. The graph has no node for the call: a destructor
  reaches only its own value, and a scoped type with one is refused. A
  value with a destructor is moved whole or not at all (E0532), so the
  candidate writes a move of a part as a move of the whole and then of
  the part, which is rejected (`oc_whole`). A rejection by `oc-check`
  ends with the code of the rule it breaks (`oc_rule`), which is named
  after the verdict and changes none. `String` is an opaque
  integer leaf, and so are floats and characters. A `List` is one too,
  and so is a `Box` the candidate does not open (above): indexing, or
  reaching into the box, collapses to the whole value, so a borrow of an element protects the list and writing an
  element writes the list, whichever element it is. A copy or test of an
  element (or of a part of one) reads that leaf: the stand-in it is lent
  to takes the leaf, not the element's shape (`og_frozen.collapses`).
  Assigning to an element computes the value into a temporary, then
  reads the list, which must hold a value after the value is computed,
  then stores the value to it, through a stand-in consuming it and
  yielding the leaf unless the element is an integer leaf
  (`og_lower.element_assign`, `og_match.leaf_value`); a deferred one
  reads the list when it runs (`og_defer`). A copy element whose shape
  is not the integer leaf it stands for, lent to a borrowed parameter,
  is copied into a temporary under a child loan holding its list (and
  the earlier lends) to the end of the call, and the temporary is lent
  (`og_views.element_lend`); after a `mut`, moved or nested owned
  argument, or inside an expression, it is refused. An `is`, `match` or
  binding `&&` test on an element of a copy enum type matches a copy of
  it, read into a temporary like a value (`og_match.copied_scrutinee`);
  a guard on such a match is refused, as the copy is not the place it
  must leave unchanged. The graph does not evaluate the index, so it
  must be inert (below); other computed indices and moves out of
  elements or boxes are refused, as is a call where an index of one
  argument reads a local another argument lends `mut` or moves (E0601,
  which the source checker misses there, #198). An element type only has
  to have a shape, so a list whose elements contain it is accepted. A
  `str` local is a private name: `s.as_str()` watches `s`, a literal
  watches a slot of its own that is never written, a copy aliases, and a
  read touches. A `str` parameter is a borrowed parameter of an opaque
  leaf. A caller lends the place the argument views: the literal slot,
  `s` for `s.as_str()`, a `str` parameter itself, a field (whose type is
  `ref(static) str`, so lending it is stricter than needed), or the
  place a `const` name views when all its bindings view the same one;
  the name is touched first. Since a name ends at its last use, the
  graph does not see that a stored borrow may not outlive what it
  borrows (E0614), so assigning to a name, or adding to a list of views,
  a view of a local, name or list not declared in an enclosing block is
  refused (`og_scopes`). A function returning `str` returns a view of a
  parameter, like `ref T`. A `str` field or payload of a type that is
  not scoped is a `ref(static) str`, an opaque leaf (a `str` field of a
  scoped parameter is not static, below, but never changes). A fixed array is an
  opaque leaf like a list. A slice parameter is a borrowed parameter of
  an opaque leaf, like `str`; the caller lends the list or array a slice
  with literal bounds is of. A `const` array of `str` views is one name
  for what all its elements view, so a slice of it lends that view whole
  (`oc_slice.texts_lent`), or the literal slot if every element is static.
- A pattern binding parts of an element of a type that is not copy,
  which cannot be copied whole: the element is read in place as its
  list's leaf, which has no parts, so each bound local, a copy holding
  no view, is given a read of that leaf of the local's shape, as the
  source copies the part out of the element (`og_match.leaf_binds`). A
  binding of a part that is not a copy is refused.
- A pattern binding (of an `is`, an `if` chain or a `match` arm) that
  the code it is in scope for never uses: its names end where that code
  starts, as the source's liveness ends a borrow at its last use
  (`og_match.end_unused`). A binding the code uses keeps its names to
  the end of its region, as before; ending them again there is harmless.
- An element of a struct, enum or other non-copy type lent, shared or
  `mut`, to a function taking it: the graph lends the list, the leaf the
  element stands for, so the call is of a stand-in whose parameter there
  is that leaf, with the callee's other parameters and result
  (`og_adapt.adapted`). The callee is checked with its own parameters;
  the caller lends it the whole list, more than the element. Not for a
  call whose result is scoped, whose view would be of the element, nor
  for an element whose type is not the parameter's. Any call whose
  arguments are not of the kinds of its resolved function's parameter
  modes is refused (`og_adapt.matched`): an implementation whose
  receiver is shared where its trait's is `mut` would otherwise be lent
  by the implementation's mode.
- An element read in place and lent, shared or `mut`, to a built-in such
  as `std.mem.replace` or `std.mem.swap`: the built-in's stand-in takes
  the leaf the element stands for there, as its parameters follow its
  arguments (`og_views.lend_arg`). The element's own type must still
  have a shape. A built-in result admitted by this stand-in path is
  never a view (a `str`, slice or `ref` result is refused by its shape).
- `*&p`, as a method returning a view of a part of its receiver
  (`Box.get`) is elaborated, is the place `p` itself: lent as that place
  (`og_frozen.deref_addr`), and read as it when its value is a copy; a
  move out of it is refused (`og_views.read_target`). A box's contents
  so lent are the leaf the box stands for, as an element is.
- A `match` or `if` value (such as `x?`) that an expression evaluates
  before anything else, through the first argument of a call or the left
  operand of an operator other than `&&` and `||` (which compute their
  left operand themselves, og_logic): it is computed into a temporary
  first, with every name the expression uses kept live, and the
  expression then moves that temporary (`og_hoist`, `og_flow.hoist`).
  Nothing the source evaluates comes before it, so the order is the
  source's. The temporary stands for the `match` only while that
  expression is lowered; another lowering of it computes the `match`
  again.
- A struct, tuple or variant built from computed values and lent to a
  call's borrowed parameter: built into a fresh temporary just before
  the call, as one passed to a `take` parameter is, under the same
  conditions as any computed lent value (earlier shared lends held as
  child loans around it), and the temporary lent
  (`og_views.built_lend`). The source destroys the temporary at the end
  of the statement and the graph at the end of the block, so a call
  whose result borrows is refused, as for a literal temporary.
- A test (an `if` or `while` condition, a conjunct of an `is` chain, an
  integer `match` scrutinee) whose work holds child loans for a computed
  lent argument: a test cannot end loans after it, so the integer value
  is stored to a fresh temporary declared outside the loans, the loans
  end, and the test reads the temporary (`og_flow.settle`). The loans
  are earlier arguments of the call the value comes from, whose borrows
  the source ends when that call returns, and an integer holds none of
  them.
- A computed value lent after a `mut self` receiver and only shared
  arguments that reads the receiver, as in `v.push(v.len())` or
  `self.report(src, p, self.span_of(e))`: the receiver's exclusive
  borrow begins after the arguments are evaluated (two-phase,
  [own.excl]), so the value is computed before the call, as the source
  does, with the shared arguments before it held as child loans
  meanwhile (`og_apart.receiver_first`). Only reads of the receiver are
  allowed: a value that lends the receiver `mut`, moves it, takes its
  address `mut` or runs a closure is refused, as is one after a `mut` or
  owned argument other than the receiver, and the call's result must not
  borrow. Effects on other places are checked against the held loans as
  usual.
- A shared `ref T` parameter is a borrowed `T` parameter: the caller
  lends the `T` for the call ([own.param]) and the parameter's grant
  names it, so a place `*p.f` is reached through the grant as `p.f`
  would be (`og_types.ref_param`, `ref_lead`; `og_frozen.elem_key`,
  `collapses` and `og_viewret.view_of` skip the leading dereference
  too). An argument `&x` to it lends `x` (`og_views.lent_place`;
  `sibling_index` and `arg_root` see `x`). A `mut ref` parameter, or a
  `ref` parameter passed `mut` or `take`, is refused. A `ref` value in a
  local other than such a parameter follows the frozen and watched `ref`
  local rules (`og_frozen`, `og_refs`), and is refused where they do not
  apply.
- A call's owned result passed to a `take` parameter before a lent
  argument, as in `self.zonk(src, clone_pat(p), ft)`: the machine
  reserves every lend of a node before it evaluates the node's owned
  arguments, so the call is computed first into a fresh temporary under
  holds of the shared arguments before it, as the source computes it,
  and the node moves the temporary (`og_hoist.owned_first`). Only where
  work before the node keeps source order (at a node's top, or in a call
  the expression evaluates first), and not after a `mut` lend or a move
  of a place in the same call, whose loan or move would then come after
  the computed call (literals and calls already computed first are
  allowed).
- A shared or `mut` parameter of a scoped struct whose scoped fields are
  all `str`, such as the lexer's `mut self: Lexer`, of a function of the
  graph (`og_scoped`): each `str` field is a borrowed leaf, as a `str`
  parameter is, viewing text outside the call. That holds only while the
  function never replaces the parameter whole or replaces or lends `mut`
  one of its `str` fields, so such a function is refused. A slice of
  such a `str` field, even of a `mut` parameter, therefore views
  frozen text. It is a name with no loan (`oc_view.frozen_slice`) that
  is never returned through a `mut` grant. Lending the
  parameter whole `mut` to another function of the graph is allowed, as
  that function is under the same rule; a library stand-in never takes
  such a parameter. No other value of a scoped type has a shape, so a
  field's view cannot be stored anywhere else, and a value of a scoped
  type held by a local, built or returned stays refused. The one
  exception is a fixed value (`oc_fixed`, Gate 3 pilot only). That is a
  tuple or enum, such as `(str, str)` or `[Arg]?`, whose every view is
  static text or a view of a shared parameter. A shared parameter of
  such a type has the same borrowed `str` and slice leaves, and a
  temporary built from such a value holds no loan, because nothing in
  the function can end what it views. The temporary reads every
  condition and non-scoped part it is built from. Its views leave it
  only as the scoped values above already do. A local of such a `str`
  struct is fixed in the same way (`oc_fixlocal`) when the call that
  sets it is given only fixed views. It is then held as the parameter
  above is held, under the same refusals. It is also never moved,
  returned or stored whole, and is lent whole only to functions of the
  graph. A program function returning such a tuple or enum of `str` and
  slice views, none of whose parameters can lend storage or holds a view,
  returns static text only (`og_static`). Its result is owned in the
  fixed shape and holds no loan, and every value it returns is checked to
  be static where it is returned. A `ref` part is excluded, since it can
  view a scalar parameter. A trusted library function that takes such a
  value (`unwrap`, `unwrap_or`, `expect`) is given it in the fixed shape,
  and returns static text, only if every view in every argument is static
  text (`oc_taken.static_take`). Any other view, a fallback's included,
  could be the result, so the call is refused. `andlang
  og-census` lowers each function it can on its own, standing in for the
  rest, to measure coverage; it is never a verdict.
- Raw pointers and host bindings: a raw pointer is a copy scalar
  (`og_types.shape_in`), and a foreign declaration of one of the
  runtime's functions, by its symbol and number of parameters in the
  runtime's table (`core.host_fn`), is a stand-in with its signature, as
  a trusted library function is (`og_trust.host_binding`); unlike the
  interpreter, which runs only the library's declarations, any
  declaration counts, since the native backend links the runtime's
  definitions whoever declares them. Taking a pointer
  (`std.ptr.addr_of_mut(mut x)`) lends its place for that call only;
  what is later read or written through the pointer, in `unsafe` code,
  is not checked, as in the source ([own.excl]). Copies are read and
  written through one (`oc_raw`); an owned value is refused, and so is a
  borrow of a place that dereferences a pointer
  (`og_frozen.through_pointer` for a frozen `ref`). Trusting a host binding, that it runs no code of the
  program, including that no function it calls is interposed by an
  export of the program, and what it does with the pointers it is given,
  is the runtime's row of the trusted base (#211, formal-plan section
  2.5), not a checked fact. Any other foreign function, in the program
  or the library, which might call an exported function of the program,
  is outside the graph, and a call of it is refused.
- An index computed from a query of the place it indexes, as in
  `xs[xs.len() - 1]`: an integer from a built-in, or from a trusted
  library function (which runs no code of the program, og_trust), given
  only the indexed container (the place's fields and boxes before the
  index), lent shared, combined by arithmetic with inert values
  (`og_frozen.inert_index`). The graph does not evaluate the index. For
  an ordinary place, the query reads only the container, or a part of
  the leaf, that the place's own use reads or writes, the element
  collapsing to the container, and the graph sees that use. For a place
  the graph reads from a frozen or element slot (a shared parameter's,
  or a watched `ref` local's), the query reads storage that the caller's
  grant or the held loans keep unchanged and readable through that use.
  A query of any other place, or of another field of the same local, is
  refused as before. Every built-in of one shared argument with an
  integer result runs no code of the program and changes nothing; a new
  one must keep that.
- `for` over text (`s.chars()`, `s.bytes()`, `s.char_indices()`): the
  element is a copy scalar stored at each head by a stand-in lent the
  text, whose value the graph does not follow, and the index, if any, is
  a counter stepped at the back edge (`og_foreach.over_text`). The text
  is lent once (`og_views.str_lend`), and what it views is protected
  around the whole loop as a list's is: watched by a shared name touched
  at every head and ended after the loop or before a return, or, for a
  parameter's text, lent shared to a child loan. The source's iterator
  keeps that view, so nothing may write, lend `mut` or move it in the
  body. A local's text is watched rather than lent so that no node in
  the body is renumbered: a grant a view call adds inside the loop
  (`BindView`) keeps its name. Text computed by an expression other than
  a place, its `as_str()` or a literal-bounded slice (which lends the
  whole base) is refused, as are `lines` and `split`, whose elements are
  views, and `break` out of these loops. A `char` or float literal
  operand of an operator is a copy scalar like an integer one.
- Static text parts: a `str` field or payload of a value that has a
  shape is `ref(static) str` (a non-static one is E0611 unless the type
  is `scoped`, which the graph refuses but for some parameters, below),
  an integer leaf
  (`og_types.part_shape`). A text literal set into such a part, in a
  value built from literals or part by part (`og_values.literal_part`,
  `og_views.build`, `og_views.partwise`), is that leaf's literal: it
  lends nothing and the graph does not follow its value. A text literal
  anywhere else is lowered as before. The source counts an instance of a
  generic enum with a payload of a scoped type, `ref(static) str`
  included, as a borrow (`borrow.bw_scoped`), so the graph refuses its
  shape too.
- Slices with computed bounds (`og_slice`): `xs[lo..hi]` of a place lent
  to a call lends its whole base, as a literal-bounded slice does, and
  each computed bound is computed into an integer temporary before the
  call, under the earlier arguments' loans like any computed lend
  (`og_lower.call`, with the same refusals inside an expression or after
  a `mut` or owned argument). A bound may only read: literals, places,
  operators, conversions and calls whose arguments are all lent shared.
  Whether the source takes the base's loan before or after evaluating
  the bounds then does not matter, since a read conflicts with neither.
  A `mut` or inclusive (`..=`) slice, or a bound that writes, moves or
  lends `mut`, is refused; an index in a bound or the base is checked as
  any place's is (it must be inert).
- A call's view lent to a call (`og_slice`), as in
  `walk(b.pats.get(id))`: `*c(args)` where `c` is a function of the
  graph or a trusted library function (`og_trust`), resolved with the
  arguments' modes (`og_adapt.matched`) and returning a shared `ref T`,
  every borrowed argument is a place or a scalar and every other
  argument a scalar computed by reads only. The view derives from the
  call's borrowed arguments ([own.ref.return]), so each place among them
  is lent shared through the outer call, the first as the argument and
  the rest held as child loans, and each scalar is computed into a fresh
  temporary first (a view of it has no other alias). The outer call is
  of a stand-in whose parameter there has the shape of that first place
  (`og_adapt.adapted`), as for a list element lent as its list, and is
  refused if its result may borrow, since the view's other origins are
  held only through the call. The inner call does not run in the graph:
  a library call is trusted to return a view of its borrowed arguments,
  and a function of the program is checked to return one (`ReturnView`).
- A function's value or `return` value that is not a literal or a place
  is delivered to a temporary of its own (an `if`, `match`, block,
  `loop` or closure call as a `let` of it would be), then moved out and
  returned. Before the return every shared name is ended: the value is
  computed by then, and nothing after reads a name. Otherwise a name used only on a branch not taken
  would still watch a local the return retires. A name a `defer` uses,
  and an exclusive closure name, are left to end as before.
- A `match` on a `str` place or name: the scrutinee is lent as a view
  of what it views (`str_lend`), read once before the arms whether or
  not one compares it, and lent again by each arm's test, which takes
  the pattern's text as a literal (static text, owning nothing). A
  guard in such a match is refused, so nothing runs between the tests.
  Alternatives of literals (`"a" | "b"`, `0 | 1`) are one test: the
  graph checks both outcomes of a test whatever the values compared.
- A `match` or `is` scrutinee that is not a place (a call's result, a
  `take`, another `match`) is stored to a fresh temporary of its type
  first, which the tests read; names the arms or branches use stay live
  while it is computed. The source moves a plain binding out of such a
  temporary ([pat.bind]): a `match` arm does so (below), while an `is`
  binding borrows the part instead, which is stricter, as the binding is
  then only read and no `str` view of it may be stored. An `is` test
  that binds nothing and whose value is used inside an expression
  (`find(xs, k) is Some(_)` returned or under `&&`) takes the call's
  value into a stand-in. The source keeps the temporary to the end of its
  statement; as nothing reads it and its shape excludes views and user
  destructors, consuming it at the test changes no ownership fact. A
  value with views is refused by its shape. A scrutinee
  that is a view returned by a call is refused.
- `a && b` and `a || b` whose operands have effects, as an `if`
  condition or a value sent to a local, a `const` or a return
  (`og_logic`): `b` runs only when `a` does not decide the result, so the
  operator is a branch. `a` is stored to a fresh temporary, a test of it
  skips or runs `b` in a region of its own storing over it, and the
  paths join. A name `a` uses last ends before `b` runs; one used by `b`
  or by the `if`'s blocks stays. As a `while` condition it is lowered
  the same way at the loop's head, each iteration, keeping live every
  name the condition or the body uses, since the next iteration tests
  the condition again. The condition is inside the loop's region but
  not its body, so a `break` or `continue` in it (naming an enclosing
  loop, which the graph's jumps cannot reach) is refused, as is a view
  it adds to a list that outlives the loop; a `while` condition chain
  binding names (`x is Some(s) && ..`) is refused. Names declared inside
  the condition are kept with the rest, which can reject a view of a
  local the condition declares. Inside other expressions such an
  operator is still refused.
- A struct, tuple or variant built from values that are not all
  literals and passed to a `take` parameter: a fresh temporary, declared
  with each variant's tag and every other part a default, then each
  field's value stored in source order just before the call, and moved
  into it. Since it is computed before the call's lends, it is refused
  inside another expression, after a nested call, and after a lent or
  owned argument, unless it only reads or moves plain owned locals no
  other argument names, or the earlier arguments are lends of places,
  at least one `mut`, none owned, and nothing it runs names any of their
  locals or any view, name, reference, closure or borrowing pattern
  binding, or holds a block (`og_apart.hoist_ok`; an earlier lend that
  does not name its place, such as `s.as_str()` or a slice, stops it).
  Three kinds of view are exempt: a borrowing pattern binding or `str`
  name whose recorded place is a part of another local, of a temporary
  or of another parameter (disjoint from the `mut` argument's exclusive
  grant); a shared parameter's view is of the caller's place,
  disjoint from every local and from any exclusive parameter grant, and a
  frozen local (`og_frozen`, the element of a `for`) stands for a value
  that cannot change during the call or that its loop's name protects
  through the body, so reading it early reads the same value. A call with a
  built argument is also refused if any argument moves with `take` or
  lends `mut` a local another argument reads or moves anywhere in it,
  index included, as the graph does not see index reads.
- A scalar place (an integer, `bool`, `char` or float) lent after a
  `mut` argument, to a call whose result is not scoped, is copied into a
  fresh temporary just before the call, and the copy is lent: such a
  copy is passed by value ([own.param]). It is refused unless every
  earlier argument is a lend of a place or a literal, and each earlier
  `mut` one is a `mut self` receiver, whose exclusive borrow begins
  after the arguments are evaluated (two-phase, [own.excl]), or apart
  from the place as above (`og_apart.copy_hoist`, `og_views.copy_lend`).
  An array, or an argument of a call whose result holds a borrow, is
  lent by address, so its storage matters and it is lent in place; a
  call with any scoped result (also `str` or a closure) is refused,
  which is stricter.
- A struct, tuple or variant built from literals only, passed to a
  `take` parameter, is a literal the callee takes (`TakeLiteral`); it
  owns nothing. An integer or `bool` computed by an operator or a
  conversion and passed to a `take` parameter is the operator's result,
  evaluated where the argument stands (`TakeExpr`), as a call's result
  is.
- A place of a copy struct, enum or tuple type passed to a `take`
  parameter, or a part of a value built partwise, is copied leaf by leaf
  into a fresh temporary just before the node, under the rules for built
  values above; a list element or box content reads its list or box, and
  a value with a part that has no integer leaf (an empty struct) is
  copied whole by the copy stand-in, which lends every part. A
  copy stored to a part of a built value uses the copy stand-in
  (og_match.copy_into).
- A format string as a value (a new `String`): the reads `println` would
  perform, as work just before the node that uses the value, with each
  computed integer, `bool` or `String` part in a temporary of its own
  (a printed `String` part too), then a literal for the new string. It
  is refused inside a nested call, and, passed to a `take` parameter, it
  follows the rules for built values above. Lent as `str` with
  `as_str`, it is a computed lent value: a temporary `String` computed
  under the earlier lends. The source destroys it at the end of the
  statement and the graph at the end of the block, so it is refused when
  the call's result borrows. A format string, printed or as a value, is
  refused if one part moves with `take` a local another part reads.
  Its `String` places are taken as read when the string is built, after
  every part is computed, while an Inspect reads a place at its own
  position: before a later computed part, each `String` or `str` place
  read so far is held as a shared child loan until the string is built
  or printed (`og_format.hold_text`), so nothing the part runs can
  change it. A printed view of a call's result ends where it is printed
  (`og_viewret.view_print`), so a computed part after it, or a closure
  call after a `String` place, stays refused.
- A pattern or `ref` binding of a part of an owned local keeps its
  names, which protect the part until the binding's last use, counted
  over every use of the binding including iterating it. A shared use
  of the binding (a shared lend, a copy, a read) is a use of that part
  through its owner. A write, `mut` lend or move through the binding is
  refused, and so is a stored `str` view of a binding of a temporary's
  part, whose storage the source ends with the arm or statement, sooner
  than the graph's slot.
- A pattern or `ref` binding of a part of a shared (borrowed, not `mut`)
  parameter: nothing changes that part while the function runs, so the
  binding stands for it, with no names, and every use of the binding
  (reads, lends, copies, printing) is a use of the part through the
  parameter's grant, which the validator authorises as shared, so no
  write or `mut` lend through it can be accepted. (A `ref` local of a
  parameter place written directly is a frozen view, below; this covers
  pattern bindings and `ref` bindings of them.) A binding of a part of a
  `mut` parameter, which the function itself may change, is refused.
- An `if` condition that branches as it is computed, a `match` (such as
  `step(x)?`), an `if`, a block, or an expression that computes one
  first (`og_hoist`), is computed into a fresh `bool` temporary before
  the test, as the source evaluates it, with every name the `if`'s
  blocks use kept live meanwhile (`og_flow.cond_temp`); the test then
  reads the temporary.
- An `if` condition that chains conjuncts by `&&`, some of them `is`
  tests that bind (`og_chain`): each conjunct is tested in turn, only if
  the earlier ones held. After a binding test a region of its own opens
  and the pattern binds there, so the binding is in scope in the later
  conjuncts and the block. A later failing conjunct ends the bindings
  and leaves each region before the `else` block, as the end of the
  block does before the join. Every name the condition or either block
  uses stays live until the chain is decided. A conjunct that never
  completes (every path returns or breaks) is refused. A binding `is`
  test or such a chain used as a `bool` value is lowered as `if c
  { true } else { false }`, each outcome a region of its own storing the
  literal to the destination.
  In the ownership MIR (`oc_cond.chain_condition`) the value a chain or a
  guard tests, and the parts of it no pattern binds, last until the
  condition is decided, or until the right operand of `&&` or `||` that
  tests it is, and are destroyed before the code that leads to runs
  ([own.drop]). The bindings are declared outside that region and set
  where their test succeeds. This needs every binding to be a copy or a
  part moved out of a fresh value. A chain in which some operand's
  binding borrows a place still ends each tested value with its own
  operand, which can be earlier than the core destroys it; `oc-drops`
  reports the difference.
- A destructuring statement (`const (a, b) = e`, `const S { x, y } =
  e`), which the IR keeps as a moving `is` statement whose tuple or
  struct pattern cannot fail (`og_let`): the value is a place or a fresh
  temporary; each binding is a local of its own, its part moved into it
  or, for a copy value, copied. In the ownership MIR a place the function
  owns is taken apart where it is (`oc_cond.split_scrutinee`), as is that
  of a `const ... else`: the parts the pattern does not bind stay usable
  and lent as they were. A discarded `is` test that does not move
  reads the whole value and is refused.
- A `match` that moves its bindings out of its scrutinee: one the IR
  marks moving (the `match` that `?` becomes), or one of a temporary,
  from which a plain binding takes its part ([pat.bind]). Each arm moves
  or copies its bound parts into locals of its own (`og_let`), which the
  arm's region retires, so a view of one cannot outlive the arm. A
  moving `match` of a place that is not copy consumes the whole value
  into a temporary first, as the source does; the place must be one a
  value can be moved out of (not a list element, a box, a frozen view or
  a binding). A binding with a subpattern (`a @ p`) is refused.
- `for x in xs` over the shared elements of a list, array or slice
  place (`og_foreach`): `x` is frozen (below), a slot of its own. `xs`
  is kept from changing in one of three ways. Reached through a shared
  parameter or a frozen local, it cannot change at all. A place of the
  function's own is watched by a shared name from before the loop,
  touched at each head and ended when the loop ends (or before a return
  inside it), so any write, `mut` lend or move of it in the body is a
  conflict. No name can watch a place of a `mut` parameter, so such an
  `xs` is lent shared to a child loan (`Borrow`) taken after the index
  is declared and held around the whole loop, with the same effect for
  it, its parts and the places containing it; the nodes under it are
  renumbered past it (`og_shift`), and `EndChild` ends it after the loop
  (a return leaves it as it unwinds). Each head lends `xs` to a stand-in
  deciding whether there is another element; an enumerated index is a
  counter. Text iteration is above. A loop over a temporary list or
  array (a call's result) iterates the hidden `const` local the compiler
  stores it to by a `let` before the loop (check_for), so it is a place
  of the function's own, watched as above; a temporary slice stays
  refused, as no local of a slice type has a shape. Loops over `mut`
  elements and other iterators are refused, as is
  `break` in them, and a `defer` inside a loop over a
  list or text of the function's own (a return would end the loop's name
  before the deferred jobs run).
- Frozen views (`og_frozen`). A shared parameter cannot change during
  its call, so a `const` of type `ref T` returned by a call whose
  origin arguments are all shared parameters or frozen locals, and a
  `ref` binding of such a place, are frozen: each reads and lends a slot
  of its own, declared with a default value at the function's start and
  never written, standing for what it views. So is an element of a
  shared parameter's list, array or box, one slot per parameter and
  element type, whatever the index, as long as each index of such a
  place is inert: an integer literal, an integer local that is not a
  `ref` binding, that the function never moves with `take` and never
  declares without a value, in a
  function with no closure, an integer field or inert-indexed element
  of a shared or `mut` parameter that is not a view (a `str`, or a
  slice other than a shared parameter), or arithmetic and integer
  conversions (`as`, `as!`) of them, since the graph does not evaluate
  it. Such a read needs no name: nothing but a closure holds a
  parameter lent `mut` across statements, and a function cannot move
  out of its shared or `mut` parameters. An owned local's part (or a
  `take` parameter's) is refused: the local could be moved without
  `take` (a `take self` receiver) on a path the move checker does not
  follow (a failed match guard), where only the graph's read would find
  it unready. An index may also query the indexed container itself
  (`og_frozen.inert_index`, above). A program callee's result view is
  bound and ended at once; a library callee stands in returning nothing.
  Any write, `mut` lend or move through a frozen local is refused. A
  `const` of type `ref T` returned by a call whose origin arguments are
  other places (a `mut` parameter's parts, owned locals) is watched
  (`og_refs`): it reads its own slot as a frozen local does, and its
  declaration holds a shared loan (`Borrow`) of each origin argument,
  as a whole, as the borrow keeps it (7.6.2), until the end of the first
  statement of its block after which neither it nor any pattern, `ref`
  or scoped local declared in that block is live; the rest end after the
  block's value, and a returning path leaves them as it unwinds. A
  loan's region must have no jobs when it ends, so the plain `let`
  locals of the rest of the block are declared before the loans (once,
  however many watched locals precede them), and
  any other local or temporary declared under them in a region of its
  own that the loans' end leaves first; the loans are also kept while
  a local declared under them is live. A block
  with a `defer` is refused, as the defer runs after the loans end, as
  is a printed view under the loans (its `BindView` grant would be
  renumbered) and a `str` name as an origin; no frozen local may be
  rooted at a watched one. Unlike a name's `Last`, ending these loans
  too early could admit a program: the slot still reads after them, so
  every local that may hold a view of it must be counted live (a
  premise of the lowering, not checked by the graph). Other `ref`
  locals are refused. A view returned of a list element is refused unless the
  element is an integer leaf.
  For names, liveness only decides where each name ends. A misplaced
  end can reject a program but never admit one, except for a pattern or
  `ref` binding of an owned local's part, read through its owner after
  its name ends: its liveness must count every later use, including the
  later parts of a struct, tuple or variant being built. A literal lent to a borrowed parameter,
  or a struct, tuple or variant built only from literals, gets a
  temporary slot stored before the node, also after a `mut` or moved
  argument and inside an expression (a lend after a nested call is
  refused unless that call is computed first, below): it reads nothing, so storing it early changes no ownership
  fact. The
  source destroys it at the end of the statement and the graph at the
  end of the block, so it is refused when the call's result borrows. A
  computed value lent to a borrowed parameter,
  or a call followed by a lent operand, keeps source order. Its earlier
  shared lends are held as child loans (`Borrow`). The value is computed
  into a temporary under them, and the loans end after the node (a result
  stored to a place goes to a fresh temporary first, as the source ends
  the loans when the call returns, before the store). This is
  done only at a node's top, or in a call the node's expression
  evaluates before anything else (through first arguments, left
  operands and conversions, as in `!above(count(p, lim(p)), 3)`,
  `og_hoist.heads`), whose work before the node then comes first as
  in the source (as the lowering refuses a lend after a nested call
  unless it computes that call first, and computes an operator's call
  before its later lent operands; a relaxation of either must revisit
  this), after no `mut`, moved or
  computed owned
  argument (literals are allowed), except after `mut` arguments that
  nothing the value runs could reach, and no owned one
  (`og_apart.hoist_ok`; a built value passed to a `take` parameter
  must also not reach any earlier shared argument, as it holds none; a
  lent one holds them, `og_views.built_lend`): a pattern binding or
  `str` name
  the value reads must view a part of another local, of a temporary or
  of another parameter (an exclusive parameter grant is disjoint from
  every other parameter), never of a `mut` argument's local or of a
  frozen slot. A value that
  is not a place lent to a built-in (`out.push_str(f().as_str())`, where
  `f()`'s `String` is computed, or a `char` or other literal) follows
  the same rules, unless the built-in's result borrows. A child loan
  comes first among the grant names, shifting
  each earlier grant's index by one (`CallGraph` `extend`): every node
  emitted under child loans is renumbered by the loans opened before it
  (`og_shift`), and a node whose grant names cannot be renumbered is
  refused. `match`
  on integers and `bool`s tests each literal arm in turn, and its last
  arm stands on the checked match's exhaustiveness. An arm with a guard
  binds in a region of its own, then tests the guard (keeping the names
  the body uses live, and the names any guard uses live through the
  scrutinee's computation); if it fails, its names end and the region is
  left for the next arm. A guard may not change the scrutinee: later arms
  test the same place, which the source does not look up again (an index
  is not checked again) and whose contents the graph does not keep, so a
  shared name watches the scrutinee's place until the guard's outcome.
  A guard on a place of a `mut` parameter, which no name can watch, on
  the last arm, with effects inside `&&` or `||`, or on an arm that
  moves its bound parts (which the source moves only once the guard
  holds) is refused. A tuple is shaped
  like a struct. An enum is its tag together with every variant's
  payload: a sum kept as a product, so writing the whole value meets a
  loan of any payload. A variant pattern of a place is tested by a
  stand-in that reads the place, as are alternatives of variants that
  bind nothing, in a `match` arm or an `is` test. That read covers the
  whole scrutinee and comes before every arm (an exhaustive last arm
  follows an earlier arm's read), so a nested variant, literal or
  alternative binding nothing inside the pattern needs no test of its
  own; only its bindings, each a part of the product, are made.
  Alternatives that bind
  copies (no view, no `ref`) are decided the same way; as the graph keeps
  no tags, each bound local is declared once and given a copy from every
  alternative in turn, reading every part any alternative binds, which
  asks more than the source (the value left is the last alternative's,
  which matters to nothing as the graph checks both outcomes of every
  test). Alternatives of variants that bind anything else (a part that
  is not a copy, or a view) in a `match` arm without a guard are lowered
  as arms of their own (`og_flow.alt_arms`), each with its own variant
  test, its own bindings and its own lowering of the arm's body, so
  each binding is a view of the part its own alternative binds. The
  source runs the body once, for the alternative that matched; the
  graph checks it with every alternative's bindings. Such alternatives
  with a guard, in a moving `match` or in an `is` test are refused. A
  `break` or `continue` out of such an arm leaves its alternative's
  names watching, as any arm's do on those exits: protection kept
  longer, never ended early.
  A plain binding of a copy value copies
  it into a slot of its own ([pat.bind]), as does a `const`, `var` or
  assignment from a copy place: a single leaf by a read, a value with
  parts by lending the whole of it to a stand-in that returns a copy, so
  every part, including parts with no integer, is read and must be ready
  before anything is stored. A value read of such a place (a returned
  copy, or one whose value is discarded) copies it the same way, as does
  a copy passed `take` (built values); a scoped copy type is refused, as
  the copy would lose what it views. A struct, tuple or
  variant built from computed values and assigned to a place that
  already holds a value is built part by part in a fresh temporary, in
  source order, and then moved in, which retires the old value only
  after every part is computed. A part that branches (an `if`, a
  `match`, `?`, or a block) is delivered to its place on each path, as an
  assignment would be, while the names later parts use stay live; a
  block every path through which leaves is refused. Otherwise a binding borrows: one
  shared name per leaf of the bound part, read by printing its fields,
  and ended after its last use or at the end of the arm. A `defer` block
  becomes the jobs of a Defer node, run when its region ends, later
  defers first. Its body may print places and names, assign a literal,
  or call a built-in or library function (as above) with a unit result
  on one integer, `bool`, `String` or `List` place (a `mut` place is
  read, then written).
  A name a defer reads stays live to the end of the region. Unless it is
  live after the region, it ends after the whole body of the earliest
  such defer, which runs last. A block or `loop` delivers its value
  before its defers run, so one with defers may only deliver to a local
  the statement declares, which the defers cannot reach and whose
  protection merely starts earlier.
  A closure borrows its captures from its definition to its last use, so
  each capture is a name anchored at the captured local: shared for a
  read capture, a writer for a `mut` one. A call is lowered inline in
  the caller's frame. Each argument is lent by a shared child loan of its
  place while the closure still holds its captures. A parameter holds a
  copy of the leaf. A `str` parameter takes only static text, which it is
  a name for: the body could change the source of any other text.
  The writers are released for the body and taken
  again after it. A call's value may only go to a fresh local or be
  dropped, since the caller's write would run while the writers are
  released. A closure used other than by calling it, a `return` in its
  body, a parameter that is not a borrowed leaf, and a call in a function
  whose parameters are borrowed are refused. The copied parameter and
  the released writers rely on the separate move checker for moves. A
  shared capture is not read through its name, so its end placement
  must not come early (og_live keeps a closure live to its last call).
  A `ref` binding is a view, one name anchored at its place, and is
  only read (below). A closure capturing it gets its own name, anchored
  at the same place, until the closure's last call. A list of `str` views is never stored: its local holds a
  name for each view added to it (by a library call that changes it, or
  by assigning an element at a literal index), and reading it, or a
  library call changing it, touches them all. Nothing
  removes a name before the list's last use, which is stricter than the
  source. A name stands for one addition, so adding to a list inside a
  loop it outlives is refused, and a defer reading the list touches the
  names it holds when the defer is registered (later views are kept
  live by the defer, not touched). Any other use of the list is refused.
  A function returning `ref T` has a shared view result whose origins
  are `self` for a method and otherwise all its borrowed parameters (at
  least as strict as the declared ones). Its tail, a place under a borrowed parameter, becomes
  `ReturnView`, so the frame unwinds with the origins frozen: a defer,
  or a local's retirement, that touches a value is rejected (the second
  is stricter than the source). A tail that is a `match`, an `if` or a
  block returns from each branch, as does a `return` inside it; static
  text in the program, which a `str` result may be, is returned as a
  view of the first part of an origin parameter of the result's shape,
  which callers protect anyway (a function with no such parameter is
  refused). Should the lowering not know that every branch returned, the
  join after them gives a value, which a function returning a view may
  not, so a path reaching it would be rejected. A function whose view
  result no part of an origin parameter can hold is refused, as a
  caller's binding of it would have no successor. The source checks code
  no path reaches, and the graph would not see it, so it is refused:
  code after a statement that leaves (a `return`, an `if` or `match`
  whose every branch leaves, a `loop` no lowered `break` leaves), an arm
  after a wildcard arm, a `match` with no arms, a logical operator whose
  left operand or a `break` whose value never completes, a closure that
  is never called (its body is lowered where it is called) and one whose
  body never completes. Code checked only by the separate move and
  initialization checks is not this rule's concern: a deferred read of a
  local not yet set, on a path that panics, is theirs. A caller prints
  such a call: it binds the view, reads it through the new child grant
  and ends it at once, in a function without borrowed parameters, with
  no part computed after it; a frozen `ref` local and a lent call view
  are described with those. A `loop` is an iteration region. A `break` delivers its
  value, then leaves, which runs the defers of the regions it unwinds.
  A `break` that would cross a `while` or `for` is refused. `continue`
  to the innermost loop steps its counter, for a range or an enumerated
  `for`, and leaves to the loop's head, unwinding the regions inside
  it; `continue` to an outer loop is refused. The step comes before the
  regions' defers, where the source steps after them: it only writes an
  integer counter earlier, so a defer reading it may be rejected, never
  admitted. Unwinding keeps the private names, so a view held at a
  `continue` still protects its place at the next iteration. `panic` reads its message
  and raises (`Raise`), so its path ends there. So does a call of a
  function that never returns (type `Never`): the call is checked, then
  the path raises. The callee's own signature must return `Never`, and
  the graph itself shows such a function never returns: its descriptor
  returns a unit, but a path through it that returns is refused. An
  implementation returns `Never` exactly where its trait's method does
  (E0716), so a trait method's call is lowered the same way. A stored
  value of type `Never` (a parameter, a temporary) is refused; a local of
  one is never initialized and has an empty slot. An operand that never
  finishes ends the path of the expression it is in (`oc_dead`): the
  operands before it are evaluated and held while it runs, and nothing
  after it is reached. So does a condition, a scrutinee, an initializer
  or a guard. The source also checks the code no path reaches, which the
  graph has no node for. Such code is left out only where it does
  nothing but read, which the source accepts in any state; a write, a
  move, a `mut` loan or a definition there is refused. A `while` whose
  condition never finishes, a `&&` or `||` value whose right side does
  not, and an arm after a guard that cannot fail are refused.
  The graph rejects a change of an owner followed by a read of its view
  inside an operand that never finishes, which `check` accepts today
  ([#15](https://github.com/acoliver/andlang/issues/15)). `std.process.exit(code)`
  (`ExprKind.Exit`) ends its path in the MIR pilot since d697a4a8: the
  code is evaluated and discarded, then the path stops like a panic
  (`Op.Stop`), with no deferred block and no destination on that edge.
  No other library function lowers to a call that ends a path: a
  library stand-in's result shape refuses `Never`.
  Comparing tables needs equality
  on the shared-name jobs, which `GraphJobs.job_eqb` now decides. `for` over a range
  keeps its bound in a temporary. Unsupported forms exit 3 with their
  name.

## Compare without granting permission

Build two executables from the same revision, one with each decision
path. Keep the candidate internal to the comparison until ready. Use the
same sources, feature choices and target with separate build caches.
Run both on **check-only** inputs first. Report the rule and primary
location alongside each decision. Compare positive behavior only on
known legal programs.

| Old | Candidate | Disposition |
|---|---|---|
| Accept | Accept with validated evidence | Check the legal result. Shared acceptance of a known negative is a defect. |
| Accept | Ownership conflict | Minimize and classify the newly rejected case. Fix a real violation or document the conservative rejection and its justification. |
| Reject | Accept with validated evidence | Check the disputed operation, the lowering and the spec before allowing any relaxation. Keep a regression for the decision. |
| Reject | Ownership conflict | Compare the actual rule and site. Rejection for an unrelated error fails the test. |
| Either | Unsupported, missing rows, validator failure, exhausted analysis or crash | Record separately and block admission by the candidate. No retry with weaker rules. |

## Cutover and rollback

From the repository root run these commands against each build, using
`candidate` for the path to that executable. The paired runner executes
only legal neighbors. Retain the versioned ownership fixtures too.

```sh
"$candidate" check --error-format=short compiler
"$candidate" check --test --error-format=short compiler
python3 formal/cases/ownership/check.py "$candidate" --positive interp
python3 formal/cases/ownership/check.py "$candidate" --positive run
```

Require the [known failures outside the 22 pairs](../../formal/cases/ownership/README.md#coverage-beyond-the-22-pairs)
to be caught with their legal neighbors accepted. Exercise the milestone's
branch, loop, pattern, capture, defer, partial move and receiver cases.
Run compiler and standard library conformance and the existing
[bootstrap comparison](../../.github/workflows/stage0.yml) through the
candidate. Fix violations in those sources without exemptions. Confirm
the compiler it builds performs the same checks on itself.

Switch `owned` once, across all consumers. Remove the old admission path
and any comparison switch. Preserve existing diagnostic and unsupported
statuses, and stop before execution or output on failure. Invalidate
cached decisions across checker changes. If a regression forces a
rollback, revert the cutover as a unit and reopen gate 3. Never ship a
per-program escape to the old checker.

Report the claim at the level actually supported. With tested
correspondence alone the [roadmap](../roadmap/v0.2-plan.md) calls it
“rules proved, checker tested.” The [graph theorem](../../formal/theories/CallGraph.v)
alone does not verify the compiler.
