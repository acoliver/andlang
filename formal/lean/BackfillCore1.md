# Core1 backfill (compiler-3, #268)

Base `61a9b10470dc3842175d9856a4e27f0c0ae70f35`. The five sources below
have the same blobs at main `7454445e3151b590c0cdc0de87cd08564b36e027`.
Lean `4.10.0`, Rocq `9.3.1`.

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/Core1.v` | `bb009c7c2296fa89e1e65c84b9fb838b85cdf9ff` | `69b69ac1bb5214a3d1192848df435ce11cedee4ed53f1fdfa4fa74f6c27b1a87` |
| `formal/theories/Core1Typing.v` | `4b656560f0dbdfaf375928cc05682d9f6811baed` | `69d513df0932d81f225740f7aa3b26c86364ef0ecb348d7ae4e45609a476c68f` |
| `formal/theories/Core1Soundness.v` | `da4a8d555159f4bfe3ac8966fefe4272bec2a137` | `1d3e6fca68694af509bc32ee589cbd591e6950bea6d39822836647f18da1d7a7` |
| `formal/theories/Core1Examples.v` | `dbcba441f42f4627e44608f8613e9938c26c1708` | `14d69fea7bf7f5498b478a19e9299cc1a03bebe1b1d6fd5eae01f1b6c86124e6` |
| `formal/theories/Core1Assumptions.v` | `8aa957d035d8f1ee25f6b100886690ec6e6538df` | `66e968f285b0c32581e3d482df70f1aa73efe347138de0daefd95bf3681b1768` |

Status: all 161 named declarations in the first four files have a Lean
counterpart. The fifth holds `Print Assumptions core1_safety`. The
correspondence was checked by reading both sources. No tool proves it.

## Modules

`Pilot.BackfillCore1` (machine), `Pilot.BackfillCore1Typing`,
`Pilot.BackfillCore1Soundness`, `Pilot.BackfillCore1Examples`. They
depend on `Pilot.Safety`, `Pilot.Core`, `Pilot.Memory` and `Pilot.Loans`.

## Divergences

1. `StmtType.refCall` splits the source premise
   `forall n fs, selector .. -> exists D, return_scope .. = Some D /\ stmt_type1 ..`
   into a presence premise and a typing premise, because Lean 4.10
   rejects the nested `Exists`. `Core1.refCallPremise` proves the two
   forms equivalent and `Core1.StmtType.refCallSource` introduces the rule
   from the source form. The Lean induction principle differs to match.
2. `NoDup` is defined locally as `Core1.NoDup`; Lean 4.10 with `Std` has
   no `List.Nodup`. `Forall P l` is written `forall x in l, P x`.
3. Library terms: `Z`/`Z.eqb` are `Int`/`BEq`, `existsb` is `List.any`,
   `firstn` is `List.take`, `nth_error` is `xs[n]?`, `Forall2` is
   `Pilot.Memory.All₂`, records are structures.
4. `int_val z` and `unit_val` are written `.int z` and `.unit ()`.
5. Constructor variables of the typing relations are implicit. In
   `enter`, `++` associates to the left; `enterSound` rewrites it.
6. Proof scripts are new. The source `core1` hint database is not ported.
7. Universe instances differ from the source at propositions and in the
   domain of a tree's `F`. See "Universe levels".

Dependencies from earlier Core0 modules map to existing Lean names:
`ready_tree` to `Core0.ready`, `place_ready` to `Core0.available`,
`forgets`, `matches` to `Core0.Matches`, `int_ty` to `Core0.intTy`,
and `Semantics.load/eval/write` to `Core0.load/eval/write`.

Lean-only declarations: `Core1.NoDup`, `Core1.refCallPremise`,
`Core1.StmtType.refCallSource`, `Core1.weakerRefl`,
`Core1.Examples.atomMoveDeterministic`,
`Core1.Examples.argumentDeterministic`.

## Universe levels

In the four Core1 sources, `Check` on the named declarations shows seven
statements that quantify over `Type`, all helpers in `Core1Soundness.v`.
Lean `nthShift` already took `A : Type u`. The other six were fixed at level 0
because `Pilot.Memory` was. They now take any level.

| Lemma | Rocq 9.3.1 | Lean before | Lean now |
|---|---|---|---|
| `relatedApp` | `A : Type@{u0}`, `B : Type@{u1}` | `A B : Type` | `A : Type u`, `B : Type v` |
| `replaceLocalShift` | `A : Type@{u0}` | `A : Type` | `A : Type u` |
| `replaceLocalSame` | `A : Type@{u0}` | `A : Type` | `A : Type u` |
| `putGetSameFields` | `F : Type@{tree.u0} -> Type@{u0}` | `F : Type → Type` | `F : Type → Type u` |
| `putGetSame` | `F : Type@{tree.u0} -> Type@{u0}` | `F : Type → Type` | `F : Type → Type u` |
| `getFieldsApp` | `F : Type@{tree.u0} -> Type@{u0}` | `F : Type → Type` | `F : Type → Type u` |

The universe names in the Rocq column are shortened. `About` reports each of
the six lemmas as not universe polymorphic: each level is one global variable
under typical ambiguity. The Lean theorems are polymorphic.

`Pilot.Memory` changed in these declarations only: `Tree`, `getFields`,
`setFields`, `replaceLocal`, `get`, `put` and `All₂`. `Tree F` now lives in
`Type u`, matching `tree : (Type@{tree.u0} -> Type@{tree.u1}) ->
Type@{max(Set,tree.u1)}`. No definition body or theorem proof changed. The
hypotheses and conclusions of the six helpers are textually the same.

A one-time comparison of the constants that `import Pilot` adds, before and
after this change, set every new universe parameter to 0. All 17821 earlier
constants kept their names, kinds, types, definition bodies and recursor rules
(theorem proof terms were not compared), and 98 gained parameters. The
comparison is not a repeatable check in this tree. `Store`, `Ty`, `Value`,
`Fact` and all their users stay at level 0.

### Proposition payloads in related_app

Rocq accepts `True` on either side of [related_app](../theories/Core1Soundness.v#L6-L8).
Lean's `List` needs a `Type`, so [the append proofs](Pilot/BackfillCore1Sort.lean)
lift the list elements and keep `R : A → B → Prop` on the original sorts.
`pairedIff` proves that the two `Forall2` rules on those elements give exactly
`All₂ (fun x y => R (down x) (down y))`. `relatedAppLifted` uses that equivalence
on both premises and the conclusion of `relatedApp`, preserving `P ++ F`
and `Q ++ M`. These helpers add no historical claims.

`relatedAppLeft` and `relatedAppRight` leave the ordinary list unchanged.
Both provers checked equality on `True` proofs, `True` paired with a Boolean
equal to `true`, and `3` paired with a `True` proof. The Boolean relation
rejects `false`.

### What still differs from the source

- Lean still requires a representation for proofs in lists. Rocq also accepts
  `True` for `nth_error_shift`, `replace_local_shift` and `replace_local_same`,
  and `fun _ => True` for all three tree lemmas. The append proof does not
  cover those instances or `NoDup`.
- The domain of `F`. The source's `tree.u0` may sit above `Set`. Lean keeps
  `F : Type → _` and rejects `Tree (fun (_ : Type 1) => Nat)`. A tree stores
  only `F Int` and `F Unit`, and any two types in `Type u` are `F Int` and
  `F Unit` of some `F : Type → Type u`, so no tree type with `Type u` payloads
  is lost. A wider domain would need constructors over `ULift Int`, which
  changes the definition.
- [The Core0 map](Backfill.md) extends `Pilot.Memory` beyond the six
  Core1 helpers. Its `related*` lemmas and `TreeRel` and `MemRel` now
  take independent payload levels. This does not change the limits on
  propositions and the domain of `F` above. `BackfillUniverses` checks
  simulation of both lookup and update at independent payload levels.

### Checks

`Pilot.BackfillUniverses` restates each of the six helpers with universe
variables and applies each one with types as the data. Its statements are
`example`s, so they add no constant and no replay root. Restoring the earlier
`Pilot.Memory` and `BackfillCore1Soundness` fails `lake build` in that module.
Narrowing `replaceLocalSame` or `putGetSameFields` alone already fails in
`putGetSame`, which uses both. Narrowing any of the other four alone fails in
`BackfillUniverses`.

```sh
cd formal/lean
sh check.sh
```

The Rocq instances above can be repeated after `make -C formal check`. Put
these lines in a file outside the tree, then run
`rocq compile -q -Q theories Core0 FILE.v` from `formal/`:

```coq
From Stdlib Require Import List ZArith.
From Core0 Require Import Syntax Memory Core1Soundness.
Check (related_app True True eq).
Check (replace_local_shift True).
Check (replace_local_same True).
Check (put_get_same_fields (fun _ => True)).
Check (put_get_same (fun _ => True)).
Check (@get_fields_app (fun _ => True)).
```

## Declaration map

### `Core0.Core1` (59)

```text
Core0.Core1.passing -> Core1.Passing
    constructors: ByBorrow=byBorrow ByMut=byMut ByTake=byTake
Core0.Core1.formals -> Core1.Formals
Core0.Core1.loan_mode -> Core1.loanMode
Core0.Core1.origins -> Core1.Origins
    constructors: Default=default Named=named
Core0.Core1.borrowed_indices -> Core1.borrowedIndices
Core0.Core1.origin_indices -> Core1.originIndices
Core0.Core1.result -> Core1.Result
    constructors: Owned=owned View=view Scoped=scopedTree
Core0.Core1.view_mode -> Core1.viewMode
Core0.Core1.valid_origin -> Core1.validOrigin
Core0.Core1.scoped_origin -> Core1.scopedOrigin
Core0.Core1.handed -> Core1.handed
Core0.Core1.handed_view -> Core1.handedView
Core0.Core1.valid_origin_scoped -> Core1.validOriginScoped
Core0.Core1.argument -> Core1.Argument
    constructors: Lend=lend TakeMove=takeMove TakeLiteral=takeLiteral
Core0.Core1.expression -> Core1.Expression
    constructors: Atom=atom Call=call
Core0.Core1.statement -> Core1.Statement
    constructors: Skip1=skip Eval1=eval Assign1=assign Seq1=seq If1=branch While1=loop Borrow1=borrow RefCall=refCall
Core0.Core1.tail -> Core1.Tail
    constructors: ReturnOwned=returnOwned ReturnView=returnView ReturnIf=returnIf
Core0.Core1.definition -> Core1.Definition
    constructors: Def=mk
    fields: parameters=parameters returns=returns locals=locals body=body final=final
Core0.Core1.table -> Core1.Table
Core0.Core1.program -> Core1.Program
    constructors: Program=mk
    fields: functions=functions main=main
Core0.Core1.grant -> Core1.Grant
    constructors: Grant=mk
    fields: grant_mode=grantMode target=target ancestors=ancestors footprint=footprint
Core0.Core1.scope -> Core1.Scope
    constructors: Scope=mk
    fields: active=active names=names
Core0.Core1.layout -> Core1.Layout
    constructors: Layout=mk
    fields: bottom=bottom modes=modes
Core0.Core1.empty_scope -> Core1.emptyScope
Core0.Core1.main_layout -> Core1.mainLayout
Core0.Core1.local -> Core1.localPlace
Core0.Core1.local_usable -> Core1.localUsable
Core0.Core1.subplace -> Core1.subplace
Core0.Core1.exclusions -> Core1.exclusions
Core0.Core1.permit -> Core1.permit
Core0.Core1.lookup_grant -> Core1.lookupGrant
Core0.Core1.authorize -> Core1.authorize
Core0.Core1.owner_move_ok -> Core1.ownerMoveOk
Core0.Core1.lend_grant -> Core1.lendGrant
Core0.Core1.extend -> Core1.extend
Core0.Core1.install -> Core1.install
Core0.Core1.callee_scope -> Core1.calleeScope
Core0.Core1.callee_layout -> Core1.calleeLayout
Core0.Core1.origin_locks -> Core1.originLocks
Core0.Core1.return_scope -> Core1.returnScope
Core0.Core1.return_live -> Core1.returnLive
Core0.Core1.atom_eval -> Core1.atomEval
Core0.Core1.assign_value -> Core1.assignValue
Core0.Core1.next_argument -> Core1.nextArgument
Core0.Core1.prepare -> Core1.prepare
Core0.Core1.kont -> Core1.Kont
    constructors: Stop=stop Next=next EndScope=endScope EndBody=endBody
Core0.Core1.consumer -> Core1.Consumer
    constructors: Discard=discard ToPlace=toPlace Choose=choose Repeat=repeatLoop ToCaller=toCaller ChooseReturn=chooseReturn
Core0.Core1.control -> Core1.Control
    constructors: Run=run Compute=compute Deliver=deliver Finish=finish
Core0.Core1.destination -> Core1.Destination
    constructors: ValueDest=value ViewDest=view
Core0.Core1.frame -> Core1.Frame
    constructors: Frame=mk
    fields: caller_layout=callerLayout caller_scope=callerScope dest=dest
Core0.Core1.config -> Core1.Config
    constructors: Running=running
Core0.Core1.outcome -> Core1.Outcome
    constructors: More=more Done=done Wrong=wrong
Core0.Core1.start -> Core1.start
Core0.Core1.enter -> Core1.enter
Core0.Core1.do_owned_call -> Core1.doOwnedCall
Core0.Core1.do_view_call -> Core1.doViewCall
Core0.Core1.advance -> Core1.advance
Core0.Core1.step -> Core1.step
Core0.Core1.reaches -> Core1.Reaches
    constructors: Refl1=refl Step1=step
```

### `Core0.Core1Typing` (22)

```text
Core0.Core1Typing.ready_at -> Core1.readyAt
Core0.Core1Typing.base_ok -> Core1.baseOk
Core0.Core1Typing.param_fact -> Core1.paramFact
Core0.Core1Typing.entry_facts -> Core1.entryFacts
Core0.Core1Typing.atom_type -> Core1.AtomType
    constructors: OwnRefWhere_literal=literal OwnCopy_read=copy OwnMove_owner=move
Core0.Core1Typing.write_type -> Core1.WriteType
    constructors: OwnInit_assign_owner=owner OwnRef_assign_mut=via
Core0.Core1Typing.argument_type -> Core1.ArgumentType
    constructors: OwnParam_take_literal=takeLiteral OwnParam_take_move=takeMove OwnParam_lend=lend
Core0.Core1Typing.arguments_type -> Core1.ArgumentsType
    constructors: OwnParam_nil=nil OwnParam_cons=cons
Core0.Core1Typing.scope_bounded -> Core1.scopeBounded
Core0.Core1Typing.inputs_ok -> Core1.inputsOk
Core0.Core1Typing.selector -> Core1.selector
Core0.Core1Typing.expr_type1 -> Core1.ExprType
    constructors: OwnMove_atom=atom OwnParam_call_owned=callOwned
Core0.Core1Typing.stmt_type1 -> Core1.StmtType
    constructors: OwnInit_skip=skip OwnMove_eval=eval OwnInit_assign=assign OwnInit_seq=seq OwnInit_if=branch OwnInit_while=loop OwnRefWhere_borrow=borrow OwnRefReturn_ref_call=refCall
Core0.Core1Typing.tail_type -> Core1.TailType
    constructors: OwnMove_return=returnOwned OwnRefReturn_origin=origin OwnInit_tail_if=tailIf
Core0.Core1Typing.function_type -> Core1.functionType
Core0.Core1Typing.table_type -> Core1.tableType
Core0.Core1Typing.kont_type -> Core1.KontType
    constructors: KStop=stop KNext=next KScope=scope KBody=body KForget=forget
Core0.Core1Typing.consumer_type -> Core1.ConsumerType
    constructors: UDiscard=discard UPlace=place UChoose=choose URepeat=repeatLoop UReturn=toCaller UChooseReturn=chooseReturn
Core0.Core1Typing.control_type -> Core1.ControlType
    constructors: CRun=run CCompute=compute CDeliver=deliver CFinish=finish
Core0.Core1Typing.stack_type -> Core1.StackType
    constructors: Bottom=bottom SaveValue=saveValue SaveView=saveView
Core0.Core1Typing.well_typed -> Core1.wellTyped
Core0.Core1Typing.program_type -> Core1.programType
```

### `Core0.Core1Soundness` (42)

```text
Core0.Core1Soundness.related_app -> Core1.relatedApp
Core0.Core1Soundness.matches_pop -> Core1.matchesPop
Core0.Core1Soundness.matches_length -> Core1.matchesLength
Core0.Core1Soundness.forgets_prefix -> Core1.forgetsPrefix
Core0.Core1Soundness.nth_error_shift -> Core1.nthShift
Core0.Core1Soundness.get_local_base -> Core1.getLocalBase
Core0.Core1Soundness.replace_local_shift -> Core1.replaceLocalShift
Core0.Core1Soundness.put_local_base -> Core1.putLocalBase
Core0.Core1Soundness.put_get_same_fields -> Core1.putGetSameFields
Core0.Core1Soundness.replace_local_same -> Core1.replaceLocalSame
Core0.Core1Soundness.put_get_same -> Core1.putGetSame
Core0.Core1Soundness.ready_mark -> Core1.readyMark
Core0.Core1Soundness.load_shape -> Core1.loadShape
Core0.Core1Soundness.authorized_owner -> Core1.authorizedOwner
Core0.Core1Soundness.atom_sound -> Core1.atomSound
Core0.Core1Soundness.write1_sound -> Core1.write1Sound
Core0.Core1Soundness.argument_sound -> Core1.argumentSound
Core0.Core1Soundness.prepare_sound -> Core1.prepareSound
Core0.Core1Soundness.empty_locals_match -> Core1.emptyLocalsMatch
Core0.Core1Soundness.program_start -> Core1.programStart
Core0.Core1Soundness.safe -> Core1.safe
Core0.Core1Soundness.run_well_typed -> Core1.runWellTyped
Core0.Core1Soundness.config_well_typed -> Core1.configWellTyped
Core0.Core1Soundness.enter_sound -> Core1.enterSound
Core0.Core1Soundness.resume_sound -> Core1.resumeSound
Core0.Core1Soundness.run_sound -> Core1.runSound
Core0.Core1Soundness.compute_sound -> Core1.computeSound
Core0.Core1Soundness.deliver_sound -> Core1.deliverSound
Core0.Core1Soundness.get_fields_app -> Core1.getFieldsApp
Core0.Core1Soundness.shaped_ready_field -> Core1.shapedReadyField
Core0.Core1Soundness.ready_subplace -> Core1.readySubplace
Core0.Core1Soundness.return_live_sound -> Core1.returnLiveSound
Core0.Core1Soundness.finish_sound -> Core1.finishSound
Core0.Core1Soundness.advance_sound -> Core1.advanceSound
Core0.Core1Soundness.progress -> Core1.progress
Core0.Core1Soundness.preservation -> Core1.preservation
Core0.Core1Soundness.core1_safety -> Core1.core1_safety
Core0.Core1Soundness.exclusions_contains -> Core1.exclusionsContains
Core0.Core1Soundness.permitted_change_disjoint -> Core1.permittedChangeDisjoint
Core0.Core1Soundness.authorized_change_disjoint -> Core1.authorizedChangeDisjoint
Core0.Core1Soundness.moving_owner_disjoint -> Core1.movingOwnerDisjoint
Core0.Core1Soundness.fresh_permitted -> Core1.freshPermitted
```

### `Core0.Core1Examples` (38)

```text
Core0.Core1Examples.table_place -> Core1.Examples.tablePlace
Core0.Core1Examples.key_place -> Core1.Examples.keyPlace
Core0.Core1Examples.pair_ty -> Core1.Examples.pairTy
Core0.Core1Examples.lookup_params -> Core1.Examples.lookupParams
Core0.Core1Examples.lookup_result -> Core1.Examples.lookupResult
Core0.Core1Examples.lookup -> Core1.Examples.lookup
Core0.Core1Examples.local_escape -> Core1.Examples.localEscape
Core0.Core1Examples.lookup_args -> Core1.Examples.lookupArgs
Core0.Core1Examples.lookup_facts -> Core1.Examples.lookupFacts
Core0.Core1Examples.lookup_store -> Core1.Examples.lookupStore
Core0.Core1Examples.lookup_grants -> Core1.Examples.lookupGrants
Core0.Core1Examples.lookup_inputs -> Core1.Examples.lookupInputs
Core0.Core1Examples.local_view_rejected -> Core1.Examples.localViewRejected
Core0.Core1Examples.lookup_selector -> Core1.Examples.lookupSelector
Core0.Core1Examples.lookup_typed -> Core1.Examples.lookupTyped
Core0.Core1Examples.set_key -> Core1.Examples.setKey
Core0.Core1Examples.set_table -> Core1.Examples.setTable
Core0.Core1Examples.read_result -> Core1.Examples.readResult
Core0.Core1Examples.good_lookup -> Core1.Examples.goodLookup
Core0.Core1Examples.bad_lookup -> Core1.Examples.badLookup
Core0.Core1Examples.lookup_arguments -> Core1.Examples.lookupArguments
Core0.Core1Examples.lookup_key_write_typed -> Core1.Examples.lookupKeyWriteTyped
Core0.Core1Examples.arguments_deterministic -> Core1.Examples.argumentsDeterministic
Core0.Core1Examples.lookup_table_write_rejected -> Core1.Examples.lookupTableWriteRejected
Core0.Core1Examples.pair_call -> Core1.Examples.pairCall
Core0.Core1Examples.alias_call -> Core1.Examples.aliasCall
Core0.Core1Examples.same_mut_and_borrow_rejected -> Core1.Examples.sameMutAndBorrowRejected
Core0.Core1Examples.take_identity -> Core1.Examples.takeIdentity
Core0.Core1Examples.call_take -> Core1.Examples.callTake
Core0.Core1Examples.use_after_take -> Core1.Examples.useAfterTake
Core0.Core1Examples.use_after_take_rejected -> Core1.Examples.useAfterTakeRejected
Core0.Core1Examples.replay -> Core1.Examples.replay
Core0.Core1Examples.lookup_executes -> Core1.Examples.lookupExecutes
Core0.Core1Examples.take_and_return_executes -> Core1.Examples.takeAndReturnExecutes
Core0.Core1Examples.recursive -> Core1.Examples.recursive
Core0.Core1Examples.recursion_typed -> Core1.Examples.recursionTyped
Core0.Core1Examples.take_identity_typed -> Core1.Examples.takeIdentityTyped
Core0.Core1Examples.take_identity_program_typed -> Core1.Examples.takeIdentityProgramTyped
```

## Wiring

`Pilot.lean` imports the four modules and `Replay.lean` requires all 63 of
their theorems by name. A theorem name is a `theorem` line prefixed by its
namespace, `Core1` or `Core1.Examples`. `port.py` maps
`theories/Core1Assumptions.v` member `core1_safety` to `Core1.core1_safety`,
and `inputs.sha256` pins the five sources above.

A name requirement does not stop a theorem from stating less.
`Pilot.BackfillStatements` restates the proposition of `core1_safety` in an
`example`, which adds no constant, so `lake build` fails on a same-name
weakening. `negative.sh` checks that rejection. `Pilot.BackfillUniverses`
restates the six type-generic helpers in the same way. The other 56 roots have
no statement contract.

The assumption audit of those roots reports only `propext` and
`Quot.sound`, or nothing. `Core1.core1_safety` uses `propext` and
`Quot.sound`.
