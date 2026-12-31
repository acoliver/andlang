# Core0, Adequacy and Determination (compiler-3, #268)

Base `200a79c0a1bf89d30ada032baa6808b7ae6ac68f`. Lean `4.10.0`, Rocq `9.3.1`.

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/Syntax.v` | `d860356856a7469f0fc5b5bb482b05a324662e75` | `8e1fedd2f5ec96cb39974e2c0f6cce4a63e5a4e87b306bc1a9c9c694ec7f6947` |
| `formal/theories/Memory.v` | `2d8b2d1c31c30f73ffa2bb4e49609d239703343c` | `3fd812ca996713a6a2f6957e1351d0b5243f29cc6f15aef7beb7e7f048bbe37c` |
| `formal/theories/Semantics.v` | `d137dea334c96aec27bcebf084b924d98ad22d7e` | `a552ae2a4f4258922ea69eeb0bce57d9931f287fb36d92197ab6e5a222d3e456` |
| `formal/theories/Typing.v` | `cc2aaa96eb3853e1eb897df44056feab70b47fef` | `115147abc41690c8037a36d94e68c07fdc5a7d59e0cb9f9d4343d73276410347` |
| `formal/theories/Soundness.v` | `a251e3710ee8b9c3e16406a2b53d01f00efd59c4` | `e4f6c38ce83267e29aa1fc0476bb5a9ace94f6f20b64ef065ee4bfc6f64a5add` |
| `formal/theories/Examples.v` | `1ab441602cfcf8dc6a33b1c65b9946d1415635e5` | `1e9bb74d3ffecc00c51fe127e01fad27a20996f2f4b38b13e624db59af35e44e` |
| `formal/theories/Adequacy.v` | `f1e7919f6b48f6369dd7b04130062c02994aba97` | `f7465bcb54ba701d54811e6841485be7065032813685f0c3cdb7e1eefea9d57c` |
| `formal/theories/Determination.v` | `f1f08f2fd013fb804ef8999a0d6d5d9cad055b82` | `ebd96d73a018f22b49236e37e7d4e68f8e6c8d35ac237b29ddae1684d3f865c4` |

The eight sources contain 151 definitions and types and 108 statements.
Each statement has one required theorem in `Replay.lean`. The three
assumption files audit 29 of those statements through `port.py`. Neither
an audit tuple nor a `Fail Definition` counts as another proof.

## Modules and dependencies

| Source | Pilot modules | Statements |
|---|---|---:|
| Syntax | Loans, Ownership, Memory, Core, BackfillCore0 | 2 |
| Memory | Memory | 8 |
| Semantics, Typing | Core | 0 |
| Soundness | Core, Safety | 15 |
| Examples | Examples | 19 |
| Adequacy | Adequacy, BackfillAdequacy | 48 |
| Determination | Determination, BackfillDetermination | 16 |

`Memory` imports `Loans`. `Core`, `Safety` and `Examples` build on it in
that order. `Ownership` proves the prefix criterion over `Loans`.
`Determination` imports `Adequacy`. Each D028 backfill imports its
corresponding pilot. `Pilot.lean` also imports `BackfillStatements` and
`BackfillUniverses` to check statement types and universe instances.

## Translation and limits

The pairs below record a manual comparison, not a proof of equivalence.
`[emitLoans]` marks the 14 declarations that `Port.lean` rewrites from
`Syntax.v`. The inventory reads the checked-in output. `check.sh` runs the
rewrite and fails if the text differs, even when the names still match.
This checks reproducibility, not the meaning of the rewrite.

`getFields` takes the path first. List lookup and optional results use
`xs[n]?` and `Option.bind`. `All₂` plays the role of the library's
`Forall2`. `StmtType` indexes loans rather than taking a uniform parameter;
its borrow rule still types the body under the extended list. The safety
claim includes both preservation of typing and the final-or-step disjunction
for every reachable configuration. `negative.sh` tests dropping the latter.

The three wrappers differ from the source in their universes:

| Name | Rocq 9.3.1 | Lean |
|---|---|---|
| `carrier` | `Type@{carrier.u0} -> Type@{carrier.u0}` | `Sort u → Sort u` |
| `erased` | `Type@{erased.u0} -> Set` | `Sort u → Type` |
| `bit` | `Type@{bit.u0} -> Set` | `Sort u → Type` |

None of the Rocq three is universe polymorphic, but each accepts
`Type` below its global level and, by cumulativity, a proposition
such as `True`. Lean needs `Sort u` for both. One difference
remains: Rocq rejects `(carrier True : Prop)`, while in Lean
`Core0.carrier True` is a `Prop`.

[`Typing.v:81–83`](../theories/Typing.v#L81-L83) requires a witness only
when the bit is true. Lean's `Option` needs a type. For any `A : Sort u`,
[`Core0.presentLifted`](Pilot/BackfillUniverses.lean#L94-L104) proves

```lean
Core0.present (PLift A) b v ↔ (b = true → ∃ x : A, v = some (PLift.up x))
```

The witness still belongs to `A`. For `A = True`, `some (PLift.up True.intro)`
satisfies a true bit. `none` fails a true bit and satisfies a false bit.
`Core0.presentMap` proves that lifting an ordinary option preserves and
reflects `present`. `Matches` still uses the original store and predicate.
Neither correspondence adds a historical claim.

`Pilot/BackfillUniverses.lean` also checks a higher payload universe and
checks that `Tree` over the three wrappers gives `Value`, `Ty` and `Fact`.
The domain of a tree's `F` is still `Type`; see [universe levels](BackfillCore1.md#universe-levels).

`Memory` allows independent payload levels for the two sides of a relation.
For finite checks and bounded search, [the lifted contracts](Pilot/BackfillBoundedSort.lean)
use lists of `PLift X` and `PLift Y` for independent `X : Sort u` and
`Y : Sort v`. The requirement, admission, law and observation take the
original elements. The existing checker still runs on the supplied lists.

`adequateIff` restates [finite coverage](../theories/Adequacy.v#L22-L29).
`searchSome` recovers the input and both permitted outputs of a disagreement.
`searchNone` and `acceptIff` distinguish [determination from acceptance](../theories/Determination.v#L26-L42).
A single proof input with two permitted Boolean results passes the permissive
check and fails the strict check when the observation distinguishes them.
A single proof output passes the strict check. An empty output list fails
because there is no permitted result.

Rocq 9.3.1 retains a `law` argument between `admitted` and `rules` in
`@Bounded.search_sound`. Neither the search nor the witness mentions that
argument. Lean's `searchSome` omits it.

[The diagnostic proofs](Pilot/BackfillDiagnosticSort.lean) use the same
lifted lists for [the three diagnostic contracts](../theories/Adequacy.v#L54-L117).
`forbiddenIff` characterizes when a report names a particular output.
`cleanAtIff` gives the conditions for an empty report at one input. Both
quantify over the original sorts. `cleanIff` also requires a witness that
some listed input is required. If no input is required, every report can
be empty while `adequate` returns `false`.

With a proof input, a rule permitting both Booleans and a law requiring
`true`, the outputs `[false, true, false]` give two findings for `false`.
A separate case uses a proof as the forbidden output. These correspondences
and the search proofs add no historical claims.

The D028 examples concern explicit models. In particular, the money law
uses mathematical naturals, the driver theorem needs the release premise,
and determination quantifies only over the supplied lists and observation.
Lean triples associate to the right. The debit input and interleaving state
associate to the left in Rocq, so the corresponding projections change.
The search candidate is right-nested on both sides. The debit search uses
one transaction and both paid outputs even for the exact and wrong rules.
`required` and `admitted` are separate arguments even though both return
true. Admission also guards the rule.

## Grouped claims

`BackfillAdequacy` assembles `unreachableOverlap`, `omittedFee`, `feeOnly`
and `callerOwes` from the two, four, two and two conjuncts respectively.
The other branch and trace examples use individual proofs, not the larger
`controls` conjunctions. In particular `gap9` covers only the range and
non-primality of 9. The top-level rejection of 1 has its own theorem.
`tagOnly` unfolds `tagAgrees`; `successOnly` unfolds `restricted`.
Neither proves `Goal` at that type.

`Determination` already proves each complete conjunction in `forgetAmount`,
`positive`, `deterministicWrong`, `intentional` and `noVacuity`. Their
4, 2, 2, 3 and 7 separate checks in `BackfillDetermination` remain replay
roots but do not stand for whole Rocq examples. `BackfillStatements`
restates these five claims and the four assembled Adequacy claims.

Lean-only declarations for store and typing notation and an inline fixture:
`Pilot.Memory.Fact`, `Pilot.Memory.All₂`, `Core0.weaker`, `Core0.Examples.missing`.

Lean-only declarations for additional loan properties:
`Pilot.Ownership.overlapSymm`, `Pilot.Ownership.conflict`,
`Pilot.Ownership.sharedRead`, `Pilot.Ownership.sharedCannotWrite`,
`Pilot.Ownership.viaExclusive`, `Pilot.Ownership.sibling`,
`Pilot.Ownership.selectedRemoved`.

Lean-only declarations for pilot shorthand and groups across examples:
`D028.Finite.Boundary.valid`, `D028.Finite.Boundary.controls`,
`D028.Debit.controls`, `D028.Lease.controls`, `D028.Caller.gap`,
`D028.Interleaving.controls`, `D028.DebitControls.allInputs`.

Lean-only declarations for the Adequacy conjuncts:
`D028.Finite.Boundary.unreachableOverlapAdequate`,
`D028.Finite.Boundary.unreachableOverlapDead`,
`D028.Debit.omittedFeeWeak68`, `D028.Debit.omittedFeeWeak70`,
`D028.Debit.omittedFeeRequirement68`, `D028.Debit.omittedFeeNotRequirement70`,
`D028.Debit.feeOnlyBound`, `D028.Debit.feeOnlyNotRequirement`,
`D028.Lease.callerOwesState`, `D028.Lease.callerOwesNotSettled`.

Lean-only declarations for the Determination conjuncts:
`D028.DebitControls.forgettingAmountSearch`,
`D028.DebitControls.forgettingAmountSuccessAmount`,
`D028.DebitControls.forgettingAmountSuccessTagOnly`,
`D028.DebitControls.forgettingAmountExactTagOnly`,
`D028.DebitControls.positiveExactSearch`, `D028.DebitControls.positiveExactAccept`,
`D028.DebitControls.deterministicWrongSearch`, `D028.DebitControls.deterministicWrongAccept`,
`D028.Choice.intentionalChoiceSearch`, `D028.Choice.intentionalChoiceAcceptFalse`,
`D028.Choice.intentionalChoiceAcceptTrue`, `D028.Choice.noVacuousEmptyDomain`,
`D028.Choice.noVacuousRequiredNone`, `D028.Choice.noVacuousAdmittedNone`,
`D028.Choice.noVacuousNoClauses`, `D028.Choice.noVacuousEmptyOutputs`,
`D028.Choice.noVacuousOverlappingWrong`, `D028.Choice.noVacuousPartition`.

## Rejected statements

`negative.sh` carries the four `Fail Definition` checks from
`Adequacy.v`. Each term checks at its own type, then must fail at
`Debit.Goal` with the expected type mismatch as the only output.

| Rocq | Term checked in Lean | Its type |
|---|---|---|
| `Debit.unrelated` | `@Eq.refl Nat 1` | `1 = 1` |
| `Debit.swapped` | `Debit.goodBodyWeakSummary` | weak summary, under `0 < w` |
| `Debit.changed_observer` | `onlyTag`, `Debit.tagOnly` restated with `tagAgrees` | tag agreement |
| `Debit.dropped_nsf` | `restrictedSuccess`, `Debit.successOnly` at `Debit.restricted` | requirement, under `w + f ≤ b` |

Limits: each control rejects one term at one type. It does not show
that the other proposition is unprovable or that no other proof of
`Goal` could be built from the term. `Goal` itself holds by
`Debit.direct`. The probe files are temporary, so `Replay.lean`
does not list their declarations and they get no independent replay.
The Lean kernel checks the accepted ones when `negative.sh` runs.
The expected error text is tied to Lean 4.10.0.

## Reproduce

```sh
cd formal/lean
sh check.sh
sh negative.sh
```

`check.sh` without `ANDC` uses the checked-in compiler exports.
Replay must report only `propext`, `Quot.sound` and
`Classical.choice`.

## Declaration map

### `Core0.Syntax` (30)

```text
Core0.Syntax.tree -> Pilot.Memory.Tree
    constructors: Int=int Unit=unit Record=record
Core0.Syntax.carrier -> Core0.carrier
Core0.Syntax.erased -> Core0.erased
Core0.Syntax.bit -> Core0.bit
Core0.Syntax.value -> Pilot.Memory.Value
Core0.Syntax.ty -> Pilot.Memory.Ty
Core0.Syntax.facts -> Core0.Facts
Core0.Syntax.store -> Pilot.Memory.Store
Core0.Syntax.int_ty -> Core0.intTy
Core0.Syntax.int_val -> Core0.intVal
Core0.Syntax.unit_val -> Core0.unitVal
Core0.Syntax.field -> Pilot.Ownership.field [emitLoans]
    constructors: Fst=Fst Snd=Snd
Core0.Syntax.path -> Pilot.Ownership.path [emitLoans]
Core0.Syntax.place -> Pilot.Ownership.place [emitLoans]
Core0.Syntax.path_overlap -> Pilot.Ownership.path_overlap [emitLoans]
Core0.Syntax.overlaps -> Pilot.Ownership.overlaps [emitLoans]
Core0.Syntax.prefix -> Pilot.Ownership.isPart
Core0.Syntax.path_overlap_prefix -> Pilot.Ownership.path_overlap_prefix
Core0.Syntax.overlaps_prefix -> Pilot.Ownership.overlaps_prefix
Core0.Syntax.mode -> Pilot.Ownership.mode [emitLoans]
    constructors: Shared=Shared Exclusive=Exclusive
Core0.Syntax.loans -> Pilot.Ownership.loans [emitLoans]
Core0.Syntax.access -> Pilot.Ownership.access [emitLoans]
    constructors: Owner=Owner Via=Via
Core0.Syntax.intent -> Pilot.Ownership.intent [emitLoans]
    constructors: Read=Read Change=Change
Core0.Syntax.clear_of -> Pilot.Ownership.clear_of [emitLoans]
Core0.Syntax.select_loan -> Pilot.Ownership.select_loan [emitLoans]
Core0.Syntax.may_use -> Pilot.Ownership.may_use [emitLoans]
Core0.Syntax.resolve -> Pilot.Ownership.resolve [emitLoans]
Core0.Syntax.borrow_intent -> Pilot.Ownership.borrow_intent [emitLoans]
Core0.Syntax.expr -> Core0.Expr
    constructors: Lit=lit CopyInt=copyInt Move=move ViewAsValue=viewAsValue
Core0.Syntax.stmt -> Core0.Stmt
    constructors: Skip=skip Eval=eval Assign=assign Seq=seq If=branch While=loop Borrow=borrow
```

### `Core0.Memory` (21)

```text
Core0.Memory.tree_map -> Pilot.Memory.treeMap
Core0.Memory.shape -> Pilot.Memory.shape
Core0.Memory.mark -> Pilot.Memory.mark
Core0.Memory.empty_cells -> Pilot.Memory.emptyCells
Core0.Memory.occupied -> Pilot.Memory.occupied
Core0.Memory.shape_eqb -> Pilot.Memory.shapeEq
Core0.Memory.get_fields -> Pilot.Memory.getFields
Core0.Memory.set_fields -> Pilot.Memory.setFields
Core0.Memory.replace_local -> Pilot.Memory.replaceLocal
Core0.Memory.get -> Pilot.Memory.get
Core0.Memory.put -> Pilot.Memory.put
Core0.Memory.tree_rel -> Pilot.Memory.TreeRel
    constructors: RelInt=int RelUnit=unit RelRecord=record
Core0.Memory.mem_rel -> Pilot.Memory.MemRel
Core0.Memory.shape_eqb_refl -> Pilot.Memory.shapeEqRefl
Core0.Memory.related_shape -> Pilot.Memory.relatedShape
Core0.Memory.related_nth -> Pilot.Memory.relatedNth
Core0.Memory.related_get_fields -> Pilot.Memory.relatedGetFields
Core0.Memory.related_get -> Pilot.Memory.relatedGet
Core0.Memory.related_set_fields -> Pilot.Memory.relatedSetFields
Core0.Memory.related_replace_local -> Pilot.Memory.relatedReplaceLocal
Core0.Memory.related_put -> Pilot.Memory.relatedPut
```

### `Core0.Semantics` (14)

```text
Core0.Semantics.load_tree -> Core0.loadTree
Core0.Semantics.load -> Core0.load
Core0.Semantics.anchor_live -> Core0.live
Core0.Semantics.eval -> Core0.eval
Core0.Semantics.write -> Core0.write
Core0.Semantics.frame -> Core0.Frame
    constructors: Next=next EndLoan=endLoan
Core0.Semantics.config -> Core0.Config
    constructors: Run=run
Core0.Semantics.outcome -> Core0.Outcome
    constructors: More=more Done=done Wrong=wrong
Core0.Semantics.start -> Core0.start
Core0.Semantics.resume -> Core0.resume
Core0.Semantics.choose -> Core0.choose
Core0.Semantics.advance -> Core0.advance
Core0.Semantics.step -> Core0.step
Core0.Semantics.reaches -> Core0.Reaches
    constructors: ReachesRefl=refl ReachesStep=trans
```

### `Core0.Typing` (10)

```text
Core0.Typing.ready_tree -> Core0.ready
Core0.Typing.place_ready -> Core0.available
Core0.Typing.anchor_ready -> Core0.anchor
Core0.Typing.forgets -> Core0.forgets
Core0.Typing.expr_type -> Core0.ExprType
    constructors: TyLiteral=literal TyCopyInt=copy TyMove=move
Core0.Typing.stmt_type -> Core0.StmtType
    constructors: TySkip=skip TyEval=eval TyAssign=assign TySeq=seq TyIf=branch TyWhile=loop TyBorrow=borrow
Core0.Typing.cont_type -> Core0.Cont
    constructors: TyStop=stop TyNext=next TyEndLoan=endLoan TyForget=forget
Core0.Typing.present -> Core0.present
Core0.Typing.matches -> Core0.Matches
Core0.Typing.well_typed -> Core0.wellTyped
```

### `Core0.Soundness` (16)

```text
Core0.Soundness.ready_load_tree -> Core0.readyLoadTree
Core0.Soundness.ready_load -> Core0.readyLoad
Core0.Soundness.ready_anchor -> Core0.readyAnchor
Core0.Soundness.blank_matches -> Core0.blank
Core0.Soundness.filled_matches -> Core0.filled
Core0.Soundness.weakened_tree_matches -> Core0.weakenTree
Core0.Soundness.weakened_matches -> Core0.weaken
Core0.Soundness.eval_sound -> Core0.evalSound
Core0.Soundness.write_sound -> Core0.writeSound
Core0.Soundness.guard_sound -> Core0.guardSound
Core0.Soundness.safe_outcome -> Core0.safe
Core0.Soundness.resume_sound -> Core0.resumeSound
Core0.Soundness.advance_sound -> Core0.advanceSound
Core0.Soundness.progress -> Core0.progress
Core0.Soundness.preservation -> Core0.preservation
Core0.Soundness.core0_safety -> Core0.core0_safety
```

### `Core0.Examples` (34)

```text
Core0.Examples.s -> Core0.Examples.s
Core0.Examples.w -> Core0.Examples.w
Core0.Examples.head_field -> Core0.Examples.headField
Core0.Examples.tail_field -> Core0.Examples.tailField
Core0.Examples.buffer -> Core0.Examples.buffer
Core0.Examples.clear_s -> Core0.Examples.clearS
Core0.Examples.view_read -> Core0.Examples.viewRead
Core0.Examples.entry -> Core0.Examples.entry
Core0.Examples.entry_store -> Core0.Examples.entryStore
Core0.Examples.issue16_reassign -> Core0.Examples.reassign
Core0.Examples.issue16_reassign_not_typable -> Core0.Examples.rejectReassign
Core0.Examples.conflicting_owner_assignment -> Core0.Examples.rejectWrite
Core0.Examples.issue16_lexical -> Core0.Examples.lexical
Core0.Examples.issue16_lexical_not_typable -> Core0.Examples.rejectLexical
Core0.Examples.issue15_branch -> Core0.Examples.branch
Core0.Examples.issue15_branch_not_typable -> Core0.Examples.rejectBranch
Core0.Examples.owner_ready -> Core0.Examples.ownerReady
Core0.Examples.read_view_type -> Core0.Examples.readView
Core0.Examples.clear_type -> Core0.Examples.clearType
Core0.Examples.forgets_refl -> Core0.Examples.forgetSelf
Core0.Examples.issue16_snapshot -> Core0.Examples.snapshot
Core0.Examples.issue16_snapshot_typable -> Core0.Examples.snapshotType
Core0.Examples.issue15_scoped -> Core0.Examples.scopedLoan
Core0.Examples.issue15_scoped_typable -> Core0.Examples.scopedType
Core0.Examples.issue16_snapshot_starts_well_typed -> Core0.Examples.snapshotStarts
Core0.Examples.hole -> Core0.Examples.hole
Core0.Examples.partial_move_repair_typable -> Core0.Examples.repair
Core0.Examples.partial_move_read_is_wrong -> Core0.Examples.partialMove
Core0.Examples.expired_loan_is_wrong -> Core0.Examples.expired
Core0.Examples.uninitialized_anchor_is_wrong -> Core0.Examples.deadAnchor
Core0.Examples.conflicting_write_is_wrong -> Core0.Examples.conflict
Core0.Examples.write_through_disjoint_exclusive_loans -> Core0.Examples.exclusive
Core0.Examples.overlapping_shared_loans_coexist -> Core0.Examples.shared
Core0.Examples.while_rechecks_guard -> Core0.Examples.whileGuard
```

### `Core0.Adequacy` (91)

```text
Core0.Adequacy.Finite.clause -> D028.Finite.Clause
    constructors: Rule=mk
    fields: guard=guard permits=permits
Core0.Adequacy.Finite.active -> D028.Finite.active
Core0.Adequacy.Finite.allows -> D028.Finite.allows
Core0.Adequacy.Finite.inhabited -> D028.Finite.inhabited
Core0.Adequacy.Finite.dead -> D028.Finite.dead
Core0.Adequacy.Finite.sound_at -> D028.Finite.soundAt
Core0.Adequacy.Finite.adequate -> D028.Finite.adequate
Core0.Adequacy.Finite.meaning -> D028.Finite.meaning
Core0.Adequacy.Finite.implication -> D028.Finite.implication
Core0.Adequacy.Finite.exact -> D028.Finite.exactCheck
Core0.Adequacy.Finite.finding -> D028.Finite.Finding
    constructors: Excluded=excluded MissingCase=missingCase NoOutcome=noOutcome Forbidden=forbidden
Core0.Adequacy.Finite.diagnose -> D028.Finite.diagnose
Core0.Adequacy.Finite.forbidden_exact -> D028.Finite.forbiddenExact
Core0.Adequacy.Finite.clean_at -> D028.Finite.cleanAt
Core0.Adequacy.Finite.clean_exact -> D028.Finite.cleanExact
Core0.Adequacy.Finite.Boundary.both -> D028.Finite.Boundary.both
Core0.Adequacy.Finite.Boundary.all -> D028.Finite.Boundary.allB
Core0.Adequacy.Finite.Boundary.none -> D028.Finite.Boundary.noneB
Core0.Adequacy.Finite.Boundary.right -> D028.Finite.Boundary.right
Core0.Adequacy.Finite.Boundary.yes -> D028.Finite.Boundary.yes
Core0.Adequacy.Finite.Boundary.no -> D028.Finite.Boundary.no
Core0.Adequacy.Finite.Boundary.wrong -> D028.Finite.Boundary.wrong
Core0.Adequacy.Finite.Boundary.loose -> D028.Finite.Boundary.loose
Core0.Adequacy.Finite.Boundary.report -> D028.Finite.Boundary.report
Core0.Adequacy.Finite.Boundary.compatible_partition -> D028.Finite.Boundary.compatiblePartition
Core0.Adequacy.Finite.Boundary.incompatible_overlap -> D028.Finite.Boundary.incompatibleOverlap
Core0.Adequacy.Finite.Boundary.overlapping_agreement -> D028.Finite.Boundary.overlappingAgreement
Core0.Adequacy.Finite.Boundary.unreachable_overlap -> D028.Finite.Boundary.unreachableOverlap
Core0.Adequacy.Finite.Boundary.missing_error -> D028.Finite.Boundary.missingError
Core0.Adequacy.Finite.Boundary.narrowed_domain -> D028.Finite.Boundary.narrowedDomain
Core0.Adequacy.Finite.Boundary.empty_domain -> D028.Finite.Boundary.emptyDomain
Core0.Adequacy.Finite.Boundary.vacuous_success -> D028.Finite.Boundary.vacuousSuccess
Core0.Adequacy.Finite.Boundary.tautology -> D028.Finite.Boundary.tautology
Core0.Adequacy.Finite.Boundary.deterministic_but_wrong -> D028.Finite.Boundary.deterministicButWrong
Core0.Adequacy.Finite.Boundary.none_allowed -> D028.Finite.Boundary.noneAllowed
Core0.Adequacy.Finite.Boundary.intended_choice -> D028.Finite.Boundary.intendedChoice
Core0.Adequacy.Debit.outcome -> D028.Debit.Outcome
    constructors: Paid=paid NSF=nsf
Core0.Adequacy.Debit.requirement -> D028.Debit.requirement
Core0.Adequacy.Debit.body -> D028.Debit.body
Core0.Adequacy.Debit.weak -> D028.Debit.weak
Core0.Adequacy.Debit.exact_contract -> D028.Debit.contract
Core0.Adequacy.Debit.implementation -> D028.Debit.implementation
Core0.Adequacy.Debit.refinement -> D028.Debit.refinement
Core0.Adequacy.Debit.good_body_weak_summary -> D028.Debit.goodBodyWeakSummary
Core0.Adequacy.Debit.omitted_fee -> D028.Debit.omittedFee
Core0.Adequacy.Debit.nsf_must_preserve -> D028.Debit.nsfMustPreserve
Core0.Adequacy.Debit.fee_only -> D028.Debit.feeOnly
Core0.Adequacy.Debit.unique -> D028.Debit.unique
Core0.Adequacy.Debit.goal -> D028.Debit.Goal
Core0.Adequacy.Debit.tag -> D028.Debit.tag
Core0.Adequacy.Debit.tag_agrees -> D028.Debit.tagAgrees
Core0.Adequacy.Debit.observer_gap -> D028.Debit.observerGap
Core0.Adequacy.Debit.only_tag -> D028.Debit.tagOnly
Core0.Adequacy.Debit.direct -> D028.Debit.direct
Core0.Adequacy.Debit.restricted -> D028.Debit.restricted
Core0.Adequacy.Debit.success_only -> D028.Debit.successOnly
Core0.Adequacy.Debit.alternate -> D028.Debit.alternate
Core0.Adequacy.Lease.state -> D028.Lease.State
    constructors: Idle=idle Held=held Exported=exported
Core0.Adequacy.Lease.event -> D028.Lease.Event
    constructors: Acquire=acquire AcquireError=acquireError Read=read CloseError=closeError Close=close Transfer=transfer Receive=receive
Core0.Adequacy.Lease.step -> D028.Lease.step
Core0.Adequacy.Lease.replay -> D028.Lease.replay
Core0.Adequacy.Lease.settled -> D028.Lease.settled
Core0.Adequacy.Lease.leaks -> D028.Lease.leaks
Core0.Adequacy.Lease.handoff -> D028.Lease.handoff
Core0.Adequacy.Lease.no_acquisition -> D028.Lease.noAcquisition
Core0.Adequacy.Lease.cleanup_failure -> D028.Lease.cleanupFailure
Core0.Adequacy.Lease.caller_owes -> D028.Lease.callerOwes
Core0.Adequacy.Lease.caller_settles -> D028.Lease.callerSettles
Core0.Adequacy.Lease.wrong_identity -> D028.Lease.wrongIdentity
Core0.Adequacy.Lease.double_close -> D028.Lease.doubleClose
Core0.Adequacy.Lease.stale_after_reuse -> D028.Lease.staleAfterReuse
Core0.Adequacy.Lease.legal_reuse -> D028.Lease.legalReuse
Core0.Adequacy.Lease.same_result -> D028.Lease.sameResult
Core0.Adequacy.Lease.driver -> D028.Lease.Driver
Core0.Adequacy.Lease.releases -> D028.Lease.releases
Core0.Adequacy.Lease.after_success -> D028.Lease.afterSuccess
Core0.Adequacy.Lease.conditional -> D028.Lease.conditional
Core0.Adequacy.Lease.lying_driver -> D028.Lease.lyingDriver
Core0.Adequacy.Caller.prime -> D028.Caller.prime
Core0.Adequacy.Caller.range -> D028.Caller.inRange
Core0.Adequacy.Caller.gap -> D028.Caller.gap9
Core0.Adequacy.Caller.filtered -> D028.Caller.filtered
Core0.Adequacy.Interleaving.op -> D028.Interleaving.Op
    constructors: ReadA=readA ReadB=readB WriteA=writeA WriteB=writeB
Core0.Adequacy.Interleaving.step -> D028.Interleaving.step
Core0.Adequacy.Interleaving.final -> D028.Interleaving.final
Core0.Adequacy.Interleaving.lost_update -> D028.Interleaving.lostUpdate
Core0.Adequacy.Interleaving.serial_ab -> D028.Interleaving.serialAb
Core0.Adequacy.Interleaving.serial_ba -> D028.Interleaving.serialBa
Core0.Adequacy.Interleaving.cyclic_order -> D028.Interleaving.cyclicOrder
Core0.Adequacy.one_is_not_prime -> D028.Caller.oneIsNotPrime
Core0.Adequacy.close_needs_the_epoch -> D028.Lease.closeNeedsTheEpoch
```

### `Core0.Determination` (43)

```text
Core0.Determination.Bounded.candidate -> D028.Bounded.Candidate
Core0.Determination.Bounded.output_pairs -> D028.Bounded.outputPairs
Core0.Determination.Bounded.candidates -> D028.Bounded.candidates
Core0.Determination.Bounded.candidate_ok -> D028.Bounded.candidateOk
Core0.Determination.Bounded.search -> D028.Bounded.search
Core0.Determination.Bounded.real_witness -> D028.Bounded.realWitness
Core0.Determination.Bounded.universally_determined -> D028.Bounded.universal
Core0.Determination.Bounded.no_witness -> D028.Bounded.noWitness
Core0.Determination.Bounded.accept -> D028.Bounded.accept
Core0.Determination.Bounded.output_pairs_iff -> D028.Bounded.outputPairsIff
Core0.Determination.Bounded.candidates_iff -> D028.Bounded.candidatesIff
Core0.Determination.Bounded.candidate_ok_iff -> D028.Bounded.candidateOkIff
Core0.Determination.Bounded.search_sound -> D028.Bounded.searchSound
Core0.Determination.Bounded.no_witness_iff_universal -> D028.Bounded.noWitnessUniversal
Core0.Determination.Bounded.no_witness_iff_none -> D028.Bounded.noWitnessNone
Core0.Determination.Bounded.strict_acceptance -> D028.Bounded.strictAcceptance
Core0.Determination.DebitControls.input -> D028.DebitControls.Input
Core0.Determination.DebitControls.transaction -> D028.DebitControls.tx
Core0.Determination.DebitControls.input_universe -> D028.DebitControls.inputUniverse
Core0.Determination.DebitControls.outputs -> D028.DebitControls.outputs
Core0.Determination.DebitControls.required -> D028.DebitControls.required
Core0.Determination.DebitControls.admitted -> D028.DebitControls.admitted
Core0.Determination.DebitControls.weakb -> D028.DebitControls.weakB
Core0.Determination.DebitControls.exact_money -> D028.DebitControls.exactMoney
Core0.Determination.DebitControls.weakb_spec -> D028.DebitControls.weakSpec
Core0.Determination.DebitControls.exact_money_spec -> D028.DebitControls.moneySpec
Core0.Determination.DebitControls.amount -> D028.DebitControls.amount
Core0.Determination.DebitControls.tag_only -> D028.DebitControls.tagOnly
Core0.Determination.DebitControls.success -> D028.DebitControls.success
Core0.Determination.DebitControls.wrong -> D028.DebitControls.wrong
Core0.Determination.DebitControls.rules -> D028.DebitControls.rules
Core0.Determination.DebitControls.search -> D028.DebitControls.search
Core0.Determination.DebitControls.accept -> D028.DebitControls.accept
Core0.Determination.DebitControls.fee_pair_pinned -> D028.DebitControls.feePair
Core0.Determination.DebitControls.fee_law_rejects_even_without_determination -> D028.DebitControls.rejectWeak
Core0.Determination.DebitControls.forgetting_amount_hides_pair -> D028.DebitControls.forgetAmount
Core0.Determination.DebitControls.positive_exact_contract -> D028.DebitControls.positive
Core0.Determination.DebitControls.deterministic_but_wrong -> D028.DebitControls.deterministicWrong
Core0.Determination.ChoiceControl.observe -> D028.Choice.obs
Core0.Determination.ChoiceControl.accept -> D028.Choice.accept
Core0.Determination.ChoiceControl.intentional_choice -> D028.Choice.intentional
Core0.Determination.ChoiceControl.strict -> D028.Choice.strict
Core0.Determination.ChoiceControl.no_vacuous_acceptance -> D028.Choice.noVacuity
```
