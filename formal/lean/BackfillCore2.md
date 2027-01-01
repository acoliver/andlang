# Core2 backfill (compiler-3, #268)

Base `61a9b10470dc3842175d9856a4e27f0c0ae70f35`. The five sources below
have the same blobs at main `7454445e3151b590c0cdc0de87cd08564b36e027`.
Lean `4.10.0`, Rocq `9.3.1`.

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/Core2.v` | `5b2bfc30939ff2ad3a7d13f6e60af628e3973e85` | `5f88b8ab2bd5f5486e0c160ca6d3b8af2245c74b76b3713e34f5ae17552f24ad` |
| `formal/theories/Core2Typing.v` | `2afc0f593a040eb9ce0553500651b2dc099943d9` | `0024145b06e410c7d999a98f1ec897ca40e15f4af1a84d46aa11c738d606f9ca` |
| `formal/theories/Core2Soundness.v` | `e6f4bd0eaa429f2d8818f1fc90623243498f67ef` | `d3c0474794ba51a16853c0c7ea21235d5f711d664c35a4ea22cf53d7b8721db3` |
| `formal/theories/Core2Examples.v` | `e730724b6eef98a2cf14c697753da29357ba8680` | `9a0212857487e2b6df7f33502abdb288ed5055159db63b1912361dc1db89ec42` |
| `formal/theories/Core2Assumptions.v` | `15bd75ab6eacce1ab922f74c613a2d52a5637d8b` | `2b052ec72d05f3c9a298bf8442a83962c100420d70149a71f2228d9d6de8b121` |

Status: all 130 named declarations in the first four files have a Lean
counterpart. The fifth holds `Print Assumptions core2_safety`. The modules
are part of the `Pilot` build and Lean kernel replay.

## Modules and dependencies

`Pilot.BackfillCore2` (machine), `Pilot.BackfillCore2Typing`,
`Pilot.BackfillCore2Soundness`, `Pilot.BackfillCore2Examples`.

They depend on the four `Pilot.BackfillCore1*` modules except
`BackfillCore1Examples`, and through those on `Pilot.Safety`, `Pilot.Core`,
`Pilot.Memory` and `Pilot.Loans`. `Pilot.BackfillCore0` is not needed.

`Core2.v` imports `Core1.v`, so the Lean modules reuse `Core1.Passing`,
`Formals`, `Result`, `Origins`, `Grant`, `Layout`, the Core1 scope (as
`Core2.Scope.granted`) and the Core1 typing relations for atoms and writes.
`atom_type` and `write_type` wrap `Core1.AtomType` and `Core1.WriteType`, as
in the source.

## Correspondence limits and divergences

The correspondence was checked by reading both sources. A script compared
declaration names with the Rocq probe and constructor lists with what Rocq
and Lean print. No tool proves that the statements mean the same.

1. `StmtType.refCall` splits the source premise
   `forall n fs, selector .. -> exists D, return_scope .. = Some D /\ stmt_type2 ..`
   into a presence premise and a typing premise, because Lean 4.10 rejects
   the nested `Exists`. `Core1.refCallPremise` proves the two forms
   equivalent, and `Core2.StmtType.refCallSource` introduces the rule from the
   source form. The Lean induction principle differs to match.
2. `expr_type2` and `arguments_type` take `C` and `P` as parameters in Rocq.
   In Lean they are indices, because `callOwned` recurses at `protect C L`.
3. `Forall P l` is written `forall x in l, P x`, and `In` is membership.
   `int_val` and `unit_val` are written `.int` and `.unit ()`. `Z.eqb` is
   `Int` `BEq`, and `nth_error xs n` is `xs[n]?`.
4. In `activate`, Lean's `++` associates to the left. `activateSound` rewrites
   it with `List.append_assoc`.
5. Constructor variables of the typing relations are implicit.
6. Proof scripts are new. The `core2` hint database and the tactics
   `invert_eval_call`, `invert_reservation` and `invert_argument` are not
   ported. The six rejection theorems use direct case analysis.
7. The Core1 divergences in `BackfillCore1.md` carry over to reused names.
8. Universe levels: in the four Core2 sources, `Check` on the named
   declarations shows no statement that quantifies over `Type`, and the Lean
   modules declare no type-generic helper. `activateSound` and the lemmas
   before it reuse `Core1.relatedApp`, which takes `A : Type u` and
   `B : Type v`. They apply it to lists of trees with small payloads. See
   "Universe levels" in `BackfillCore1.md`.

The only Lean-only declaration is `Core2.StmtType.refCallSource`.

`core2_safety` covers this Rocq model and its Lean counterpart. It says
nothing about the compiler, the interpreter or `.and` source.

## Declaration map

### `Core0.Core2` (38)

```text
Core0.Core2.expression -> Core2.Expression
    constructors: Atom=atom Call=call
Core0.Core2.argument -> Core2.Argument
    constructors: Lend=lend TakeMove=takeMove TakeLiteral=takeLiteral TakeExpr=takeExpr
Core0.Core2.statement -> Core2.Statement
    constructors: Skip1=skip Eval1=eval Assign1=assign Seq1=seq If1=branch While1=loop Borrow1=borrow RefCall=refCall
Core0.Core2.tail -> Core2.Tail
    constructors: ReturnOwned=returnOwned ReturnView=returnView ReturnIf=returnIf
Core0.Core2.definition -> Core2.Definition
    constructors: Def=mk
    fields: parameters=parameters returns=returns locals=locals body=body final=final
Core0.Core2.table -> Core2.Table
Core0.Core2.program -> Core2.Program
    constructors: Program=mk
    fields: functions=functions main=main
Core0.Core2.scope -> Core2.Scope
    constructors: Scope=mk
    fields: granted=granted pending=pending
Core0.Core2.empty_scope -> Core2.emptyScope
Core0.Core2.protect -> Core2.protect
Core0.Core2.extend -> Core2.extend
Core0.Core2.callee_scope -> Core2.calleeScope
Core0.Core2.callee_layout -> Core2.calleeLayout
Core0.Core2.return_scope -> Core2.returnScope
Core0.Core2.authorize -> Core2.authorize
Core0.Core2.copy_allowed -> Core2.copyAllowed
Core0.Core2.atom_allowed -> Core2.atomAllowed
Core0.Core2.atom_eval -> Core2.atomEval
Core0.Core2.assign_value -> Core2.assignValue
Core0.Core2.pending_mode -> Core2.pendingMode
Core0.Core2.reserve -> Core2.reserve
Core0.Core2.live_inputs -> Core2.liveInputs
Core0.Core2.owned_argument -> Core2.ownedArgument
Core0.Core2.kont -> Core2.Kont
    constructors: Stop=stop Next=next EndScope=endScope EndBody=endBody
Core0.Core2.consumer -> Core2.Consumer
    constructors: Discard=discard ToPlace=toPlace Choose=choose Repeat=repeatLoop ToCaller=toCaller ChooseReturn=chooseReturn ToArgument=toArgument
Core0.Core2.request -> Core2.Request
    constructors: WantValue=wantValue WantView=wantView
Core0.Core2.control -> Core2.Control
    constructors: Run=run Compute=compute Deliver=deliver Finish=finish Arguments=arguments
Core0.Core2.destination -> Core2.Destination
    constructors: ValueDest=value ViewDest=view
Core0.Core2.frame -> Core2.Frame
    constructors: Frame=mk
    fields: caller_layout=callerLayout caller_scope=callerScope dest=dest
Core0.Core2.config -> Core2.Config
    constructors: Running=running
Core0.Core2.outcome -> Core2.Outcome
    constructors: More=more Done=done Wrong=wrong
Core0.Core2.start -> Core2.start
Core0.Core2.begin_call -> Core2.beginCall
Core0.Core2.call_destination -> Core2.callDestination
Core0.Core2.activate -> Core2.activate
Core0.Core2.advance -> Core2.advance
Core0.Core2.step -> Core2.step
Core0.Core2.reaches -> Core2.Reaches
    constructors: Refl2=refl Step2=step
```

### `Core0.Core2Typing` (20)

```text
Core0.Core2Typing.entry_facts -> Core2.entryFacts
Core0.Core2Typing.atom_type -> Core2.atomType
Core0.Core2Typing.write_type -> Core2.writeType
Core0.Core2Typing.inputs_ok -> Core2.inputsOk
Core0.Core2Typing.call_plan -> Core2.CallPlan
    constructors: OwnExcl_reserve=reserved
Core0.Core2Typing.expr_type2 -> Core2.ExprType
    constructors: OwnMove_atom=atom OwnParam_call_owned=callOwned
Core0.Core2Typing.arguments_type -> Core2.ArgumentsType
    constructors: OwnParam_nil=nil OwnParam_lend=lend OwnParam_take_expr=takeExpr
Core0.Core2Typing.stmt_type2 -> Core2.StmtType
    constructors: OwnInit_skip=skip OwnMove_eval=eval OwnInit_assign=assign OwnInit_seq=seq OwnInit_if=branch OwnInit_while=loop OwnRefWhere_borrow=borrow OwnRefReturn_ref_call=refCall
Core0.Core2Typing.tail_type -> Core2.TailType
    constructors: OwnMove_return=returnOwned OwnRefReturn_origin=origin OwnInit_tail_if=tailIf
Core0.Core2Typing.base_ok -> Core2.baseOk
Core0.Core2Typing.function_type -> Core2.functionType
Core0.Core2Typing.table_type -> Core2.tableType
Core0.Core2Typing.kont_type -> Core2.KontType
    constructors: KStop=stop KNext=next KScope=scope KBody=body KForget=forget
Core0.Core2Typing.assembled -> Core2.assembled
Core0.Core2Typing.consumer_type -> Core2.ConsumerType
    constructors: UDiscard=discard UPlace=place UChoose=choose URepeat=repeatLoop UReturn=toCaller UChooseReturn=chooseReturn OwnParam_take_result=takeResult
Core0.Core2Typing.request_type -> Core2.RequestType
    constructors: OwnParam_owned_destination=ownedDestination OwnRefReturn_view_destination=viewDestination
Core0.Core2Typing.control_type -> Core2.ControlType
    constructors: CRun=run CCompute=compute CDeliver=deliver CFinish=finish OwnExcl_activate=activate
Core0.Core2Typing.stack_type -> Core2.StackType
    constructors: Bottom=bottom SaveValue=saveValue SaveView=saveView
Core0.Core2Typing.well_typed -> Core2.wellTyped
Core0.Core2Typing.program_type -> Core2.programType
```

### `Core0.Core2Soundness` (32)

```text
Core0.Core2Soundness.authorize_parts -> Core2.authorizeParts
Core0.Core2Soundness.guarded_atom_sound -> Core2.guardedAtomSound
Core0.Core2Soundness.guarded_write_sound -> Core2.guardedWriteSound
Core0.Core2Soundness.live_selector_sound -> Core2.liveSelectorSound
Core0.Core2Soundness.live_inputs_sound -> Core2.liveInputsSound
Core0.Core2Soundness.assemble_one -> Core2.assembleOne
Core0.Core2Soundness.program_start -> Core2.programStart
Core0.Core2Soundness.safe -> Core2.safe
Core0.Core2Soundness.run_well_typed -> Core2.runWellTyped
Core0.Core2Soundness.config_well_typed -> Core2.configWellTyped
Core0.Core2Soundness.begin_call_sound -> Core2.beginCallSound
Core0.Core2Soundness.activate_sound -> Core2.activateSound
Core0.Core2Soundness.arguments_sound -> Core2.argumentsSound
Core0.Core2Soundness.resume_sound -> Core2.resumeSound
Core0.Core2Soundness.run_sound -> Core2.runSound
Core0.Core2Soundness.compute_sound -> Core2.computeSound
Core0.Core2Soundness.deliver_sound -> Core2.deliverSound
Core0.Core2Soundness.finish_sound -> Core2.finishSound
Core0.Core2Soundness.advance_sound -> Core2.advanceSound
Core0.Core2Soundness.progress -> Core2.progress
Core0.Core2Soundness.preservation -> Core2.preservation
Core0.Core2Soundness.core2_safety -> Core2.core2_safety
Core0.Core2Soundness.pending_change_disjoint -> Core2.pendingChangeDisjoint
Core0.Core2Soundness.authorized_pending_disjoint -> Core2.authorizedPendingDisjoint
Core0.Core2Soundness.moving_pending_disjoint -> Core2.movingPendingDisjoint
Core0.Core2Soundness.reserve_footprints -> Core2.reserveFootprints
Core0.Core2Soundness.reserve_receiver -> Core2.reserveReceiver
Core0.Core2Soundness.overlap_subplace -> Core2.overlapSubplace
Core0.Core2Soundness.clear_subplace -> Core2.clearSubplace
Core0.Core2Soundness.authorized_via_field -> Core2.authorizedViaField
Core0.Core2Soundness.ready_at_append -> Core2.readyAtAppend
Core0.Core2Soundness.fresh_pending -> Core2.freshPending
```

### `Core0.Core2Examples` (40)

```text
Core0.Core2Examples.xs -> Core2.Examples.xs
Core0.Core2Examples.xs_first -> Core2.Examples.xsFirst
Core0.Core2Examples.pair_ty -> Core2.Examples.pairTy
Core0.Core2Examples.pair_val -> Core2.Examples.pairVal
Core0.Core2Examples.initial_facts -> Core2.Examples.initialFacts
Core0.Core2Examples.initial_store -> Core2.Examples.initialStore
Core0.Core2Examples.xs_grant -> Core2.Examples.xsGrant
Core0.Core2Examples.receiver_mask -> Core2.Examples.receiverMask
Core0.Core2Examples.strict_mask -> Core2.Examples.strictMask
Core0.Core2Examples.name_xs -> Core2.Examples.nameXs
Core0.Core2Examples.push -> Core2.Examples.push
Core0.Core2Examples.len -> Core2.Examples.len
Core0.Core2Examples.writer -> Core2.Examples.writer
Core0.Core2Examples.late_mut -> Core2.Examples.lateMut
Core0.Core2Examples.push_lend -> Core2.Examples.pushLend
Core0.Core2Examples.defs -> Core2.Examples.defs
Core0.Core2Examples.copy_owned -> Core2.Examples.copyOwned
Core0.Core2Examples.int_ready_get -> Core2.Examples.intReadyGet
Core0.Core2Examples.push_typed -> Core2.Examples.pushTyped
Core0.Core2Examples.len_typed -> Core2.Examples.lenTyped
Core0.Core2Examples.writer_typed -> Core2.Examples.writerTyped
Core0.Core2Examples.defs_typed -> Core2.Examples.defsTyped
Core0.Core2Examples.push_inputs -> Core2.Examples.pushInputs
Core0.Core2Examples.len_inputs -> Core2.Examples.lenInputs
Core0.Core2Examples.len_xs -> Core2.Examples.lenXs
Core0.Core2Examples.push_arg -> Core2.Examples.pushArg
Core0.Core2Examples.push_owned_typed -> Core2.Examples.pushOwnedTyped
Core0.Core2Examples.push_len_typable -> Core2.Examples.pushLenTypable
Core0.Core2Examples.set_copy -> Core2.Examples.setCopy
Core0.Core2Examples.set_copy_typable -> Core2.Examples.setCopyTypable
Core0.Core2Examples.replay -> Core2.Examples.replay
Core0.Core2Examples.push_len_executes -> Core2.Examples.pushLenExecutes
Core0.Core2Examples.set_copy_executes -> Core2.Examples.setCopyExecutes
Core0.Core2Examples.push_lends -> Core2.Examples.pushLends
Core0.Core2Examples.later_shared_lend_rejected -> Core2.Examples.laterSharedLendRejected
Core0.Core2Examples.later_exclusive_lend_rejected -> Core2.Examples.laterExclusiveLendRejected
Core0.Core2Examples.receiver_field_move_rejected -> Core2.Examples.receiverFieldMoveRejected
Core0.Core2Examples.late_mut_with_len -> Core2.Examples.lateMutWithLen
Core0.Core2Examples.nonreceiver_mut_rejects_copyout -> Core2.Examples.nonreceiverMutRejectsCopyout
Core0.Core2Examples.nested_receiver_writer_rejected -> Core2.Examples.nestedReceiverWriterRejected
```

## Wiring

`Pilot.lean` imports the four modules and `Replay.lean` requires their 50
theorems by name. They depend on the Core1 modules, whose 63 roots are
listed once, under Core1. `port.py` maps `theories/Core2Assumptions.v`
member `core2_safety` to `Core2.core2_safety`, and `inputs.sha256` pins the
five sources above.

`Pilot.BackfillStatements` restates the proposition of `core2_safety` in an
`example`, which adds no constant, so `lake build` fails on a same-name
weakening. `negative.sh` checks that rejection. The other 49 roots,
including `progress` and `preservation`, have no statement contract.

`sh formal/verify-conversion.sh inventory` checks the declaration pairs,
input hashes and replay names against the coverage baseline.

## Checks

Run on the wired Core1 and Core2 tree with Lean 4.10.0, before the argument
loan and universe follow-up. Current counts are in
[CONVERSION.md](../CONVERSION.md#follow-up-on-4d858d67).

- `check.sh` with `ANDC` built from this checkout: input hashes, compiler
  export comparison, build and replay pass. Replay reports 9234
  declarations, 3272 theorem constants and the assumptions `propext`,
  `Quot.sound`, `Classical.choice`.
- `negative.sh`: the six earlier controls reject, and so do the same-name
  weakenings of `core1_safety` and `core2_safety`, before replay.

From the porting run in a scratch copy, not repeated after wiring:

- `#print axioms` on the 113 Core1 and Core2 roots: only `propext`,
  `Quot.sound`, or nothing. `Core2.core2_safety` uses the first two.
- Core2 mutations reject: exclusive receiver mask, `authorize` or `move`
  ignoring pending loans, lends not added to `seen`, a wrong execution
  result, `sorry`, a removed root and an unused axiom.
- Rocq: sources compile, `Print Assumptions` on all 130 names reports closed,
  and `rocqchk` reports no axioms.

Not run: `cross.sh`, the transfer comparisons and the solver checks.
