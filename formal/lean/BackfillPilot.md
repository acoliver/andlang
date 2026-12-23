# Contract pilot (#268)

Base `a8975bf79a3a300b960ae67e142b5640afc2c364`. Lean 4.10.0.

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/pilot/Fragment.v` | `56dc1865798197ccde1e7f28170cc4d109ab34ec` | `9df47dc25bccaaf1a05291c698135198efedfb44ee6c84ce1089406a34d574c7` |
| `formal/pilot/ByteIsCore.v` | `96064c8e18f770e6ac8dc88fda91fbe3ec1e7004` | `14a61a04790449ee3677cb18995fcd6da917cb3335ffb81c8bda03d4c4c613a6` |
| `formal/pilot/ByteIsProof.v` | `08fc057539426a32472024456c617a4aebf81468` | `7db1cd995de5ab20461ad378d5ffa13b37eb02f5b4adccebfc257e6d80de77e4` |
| `formal/pilot/SameBytesBoundary.v` | `f214ec0837a4b9f1fd1783ae6e8f9be200da330b` | `2dbdaeaf14c770d462be3be729636d6271eecaf2ec9139ab6323837aa8f6c9e3` |
| `formal/pilot/SameBytesSpec.v` | `447e4e39fd05879c0505ebbb208f49ccb12049f6` | `61d34076b95888b83c09472fee89a8be8f02a9757b0f841627192fe51b5fa83f` |
| `formal/pilot/SameBytesCore.v` | `43ea27b0ba5cd8551081369db1b03f7993c721f4` | `891b74f86a1b94b359522812a2bd50fccaffde3e80a2c877b396b0c03206e018` |
| `formal/pilot/SameBytesProof.v` | `c3b05fd71c471aeb032e046360f6673cc0f8e39a` | `66ce76ecf3b1ef74375c6a3476b80e42f532860d384710e5104f2333c0a44d29` |
| `formal/pilot/SameBytesFullProof.v` | `92b39b4c81a75924f2808202325d5df1e07e7998` | `e07c19d66df9e80afef959d26f4aa5f2a08e413526cab722e45114c0477da491` |
| `formal/pilot/SameBytesRequiresProof.v` | `520b662451b4f152092f5fa76323507e4fbc0962` | `3394e62eab84f2a93104d4790cd70568f532e58822d3db5f43dfb63973f18d85` |
| `formal/pilot/BytesAtSpec.v` | `26c7f33b7d3b7317ba9e726bb111381fdc3c568b` | `5273b68164a358bdd0bd4b879c68b732f8803aac2a8eb48a58d7c22d7156ce75` |
| `formal/pilot/BytesAtCore.v` | `b16631dd79953f8ed1834129d35ba7e6d4b2b055` | `2049975e5d8b7ba44c3c800d0e570cfcba008706140f3a3e228c81b66744ebd5` |
| `formal/pilot/BytesAtProof.v` | `f6ba5c7e501b14267d7f3b800bc0eb6478153e91` | `faeb9587e095531b074f04790ad5dc07d1dced6ed642eec5cc0f91eb91ce7e97` |
| `formal/pilot/ObservedCalls.v` | `d2caba759bddfcc3e45f834c0c6654e19d425349` | `3a0f2298d99c28ffdfc7a7351feb38c920fa3a3313a226ae161ab048a026ed75` |
| `formal/pilot/ReportAssumptions.v` | `2074194fa8b944608d2257c9c0fbbb6464e9e3b2` | `4ae755feda81a6cb922d43171b22028792c7fef70347251e2d3fd9ca4dd35057` |

## What is checked

The four ByteIs proofs restore the well-formed input premise, quantifier order and block-count bounds. The body has 11 blocks and its predicate has 3. The proof uses the stronger 9-step result at every depth of at least 14. The predicate needs 3. The aggregate conjoins the four wrappers in source order. Only that root belongs to the aggregate audit. The six original theorems remain required, with no separate audit credit. Report aliases are typed definitions. Their audits resolve to the underlying theorem, never the alias.

SameBytes restores entry conditions and the recursive call's full invariant. Its rejection lemma uses the tighter seven-block cutoff. BytesAt resolves slots and block numbers from the exported code and checks for missing and ambiguous matches. The original window proofs use a stronger arithmetic bound derived here from the entry hypotheses. All fuel bounds refer to evaluation depth.

The five code bindings abbreviate the generated programs. The observed wrappers check 60 concrete statements against generated proofs, plus six entry conjunctions by reduction. Repeated concrete inputs are not independent test cases. Run `check.sh` before extracting references. The generator and interpreter snapshot are trusted inputs. This table records manual comparisons, not an equivalence proof or a compiler correctness claim.

The machine uses naturals for binary integers, separate banks and list-valued self-call arguments. It reorders arguments to execution and uses a structure for blocks and flat outcomes. The source-shaped blocks and outcomes have round-trip proofs. `Code` stores the machine representation. The arithmetic helpers express the inlined checks. Neither the adapters nor the replay prove that the two machines coincide.

## Supporting declarations

Lean-only declarations in BackfillFragment: `Pilot.Historical.toBlock`, `Pilot.Historical.fromBlock`, `Pilot.Historical.blockRoundTrip`, `Pilot.Historical.flatten`, `Pilot.Historical.expand`, `Pilot.Historical.outcomeRoundTrip`, `Pilot.Historical.byteRuns`.

Lean-only declarations in BackfillSameBytes: `Pilot.Historical.cut`.

Lean-only declarations in Lexer: `Pilot.exactClause`, `Pilot.bodyExact`, `Pilot.clauseAll`, `Pilot.uniqueResult`, `Pilot.determination`, `Pilot.bodyAll`, `Pilot.ensuresOnReturn`.

Lean-only declarations in Machine: `Pilot.Block`, `Pilot.Outcome`, `Pilot.Call`, `Pilot.Jump`.

Lean-only declarations in Window: `Pilot.Window.pred`, `Pilot.Window.settles`, `Pilot.Window.predicate`, `Pilot.Window.unique`, `Pilot.Window.determined`.

Lean-only declarations in Body: `Pilot.Window.go`, `Pilot.Window.Frame`, `Pilot.Window.finish`, `Pilot.Window.settles.relax`, `Pilot.Window.jump`, `Pilot.Window.loopPC`, `Pilot.Window.loop`.

Lean-only declarations in Entry: `Pilot.Window.choose`, `Pilot.Window.body`, `Pilot.Window.enters`, `Pilot.Window.rejects`, `Pilot.Window.correct`, `Pilot.Window.ensures`.

Lean-only declarations in Boundary: `Pilot.Boundary.run`, `Pilot.Boundary.step`, `Pilot.Boundary.correct`.

Lean-only declarations in Recursive: `Pilot.sameRun`, `Pilot.agrees`, `Pilot.sameBaseAll`, `Pilot.shortRun`, `Pilot.sameStepAll`, `Pilot.sameBase`, `Pilot.sameStep`, `Pilot.suffixStep`, `Pilot.sameExact`, `Pilot.sameAll`, `Pilot.sameFull`, `Pilot.sameRejectSteps`, `Pilot.sameRejects`, `Pilot.skippedByte`, `Pilot.skipMutation`.

## Declaration map

### `ContractPilot.Fragment` (34)

```text
ContractPilot.Fragment.value -> Pilot.Value
    constructors: VBool=bit VInt=num VText=text VLexer=lexer
ContractPilot.Fragment.op -> Pilot.Op
    constructors: Load=Load GetSrc=GetSrc Store=Store Len=Len ByteAt=ByteAt Gt=Gt Ge=Ge Lt=Lt Eq=Eq Ne=Ne Not=Not ContractsOn=ContractsOn CallEnsures=CallEnsures CallTextEnsures=CallTextEnsures Le=Le AddUsize=AddUsize SubUsize=SubUsize ConstUsize=ConstUsize ConstBool=ConstBool CallLinked=CallLinked CallSelf=CallSelf
ContractPilot.Fragment.term -> Pilot.Term
    constructors: Goto=Goto Branch=Branch Ret=Ret ContractFail=ContractFail RequiresFail=RequiresFail
ContractPilot.Fragment.block -> Pilot.Historical.SourceBlock
    constructors: Block=block
ContractPilot.Fragment.code -> Pilot.Code
    constructors: Code=mk
    fields: parameters=params slot_count=slots value_count=vals entry=entry blocks=blocks
ContractPilot.Fragment.stop -> Pilot.Historical.Stop
    constructors: Timeout=timeout InvalidCore=invalidCore OutOfBounds=outOfBounds FailedEnsures=failedEnsures Overflow=overflow FailedRequires=failedRequires
ContractPilot.Fragment.outcome -> Pilot.Historical.SourceOutcome
    constructors: Returned=returned Stopped=stopped AtSelfCall=atSelfCall
ContractPilot.Fragment.bank -> Pilot.Bank
ContractPilot.Fragment.empty -> Pilot.emptyBank
ContractPilot.Fragment.put -> Pilot.put
ContractPilot.Fragment.bind -> Pilot.bindArgs
ContractPilot.Fragment.invalid -> Pilot.Historical.invalidCore
ContractPilot.Fragment.int_lt -> Pilot.Historical.intLt
ContractPilot.Fragment.usize_limit -> Pilot.limit
ContractPilot.Fragment.usize64 -> Pilot.Historical.usize64
ContractPilot.Fragment.fits_usize -> Pilot.Historical.fitsUsize
ContractPilot.Fragment.checked_add -> Pilot.Historical.checkedAdd
ContractPilot.Fragment.checked_sub -> Pilot.Historical.checkedSub
ContractPilot.Fragment.eq_value -> Pilot.eqValue
ContractPilot.Fragment.exec -> Pilot.exec
ContractPilot.Fragment.start -> Pilot.init
ContractPilot.Fragment.step_block -> Pilot.Historical.stepBlock
ContractPilot.Fragment.run_block -> Pilot.runBlock
ContractPilot.Fragment.run -> Pilot.Historical.run
ContractPilot.Fragment.run_linked -> Pilot.Historical.runLinked
ContractPilot.Fragment.run_recursive -> Pilot.Historical.runRecursive
ContractPilot.Fragment.well_formed -> Pilot.Historical.wellFormed
ContractPilot.Fragment.byte_match -> Pilot.matchesByte
ContractPilot.Fragment.body_run -> Pilot.body_run
ContractPilot.Fragment.predicate_run -> Pilot.predicate_run
ContractPilot.Fragment.body_correct -> Pilot.Historical.bodyCorrect
ContractPilot.Fragment.predicate_exact -> Pilot.Historical.predicateExact
ContractPilot.Fragment.predicate_determined -> Pilot.Historical.predicateDetermined
ContractPilot.Fragment.ensures_on_return -> Pilot.Historical.ensuresOnReturn
```

### `ContractPilot.ByteIsCore` (6)

```text
ContractPilot.ByteIsCore.byte_is -> Pilot.Historical.byteIs
ContractPilot.ByteIsCore.byte_is_ensures_0 -> Pilot.Historical.byteClause
ContractPilot.ByteIsCore.u0_lexer_Lexer_byte_is_body -> Pilot.Historical.byteBodyGoal
ContractPilot.ByteIsCore.u0_lexer_Lexer_byte_is_ensures_0 -> Pilot.Historical.bytePredicateGoal
ContractPilot.ByteIsCore.u0_lexer_Lexer_byte_is_ensures_0_determined -> Pilot.Historical.byteAdequacyGoal
ContractPilot.ByteIsCore.u0_lexer_Lexer_byte_is_ensures_0_on_return -> Pilot.Historical.byteEnsuresGoal
```

### `ContractPilot.ByteIsProof` (5)

```text
ContractPilot.ByteIsProof.byte_is_predicate -> Pilot.Historical.byteIsPredicate
ContractPilot.ByteIsProof.byte_is_body -> Pilot.Historical.byteIsBody
ContractPilot.ByteIsProof.byte_is_adequate -> Pilot.Historical.byteIsAdequate
ContractPilot.ByteIsProof.byte_is_ensures -> Pilot.Historical.byteIsEnsures
ContractPilot.ByteIsProof.byte_is_evidence -> Pilot.Historical.byteIsEvidence
```

### `ContractPilot.SameBytesBoundary` (6)

```text
ContractPilot.SameBytesBoundary.bytes64 -> Pilot.Historical.bytes64
ContractPilot.SameBytesBoundary.entry_wf -> Pilot.Historical.entryWf
ContractPilot.SameBytesBoundary.requires -> Pilot.Historical.requires
ContractPilot.SameBytesBoundary.boundary_run -> Pilot.Historical.boundaryRun
ContractPilot.SameBytesBoundary.boundary_case -> Pilot.Boundary.Case
    constructors: Base=base Mismatch=miss EqualByte=next
ContractPilot.SameBytesBoundary.boundary_correct -> Pilot.Historical.boundaryCorrect
```

### `ContractPilot.SameBytesSpec` (4)

```text
ContractPilot.SameBytesSpec.full_run -> Pilot.Historical.fullRun
ContractPilot.SameBytesSpec.source_suffix -> Pilot.Historical.sourceSuffix
ContractPilot.SameBytesSpec.suffix_bit -> Pilot.suffixBit
ContractPilot.SameBytesSpec.full_correct -> Pilot.Historical.fullCorrect
```

### `ContractPilot.SameBytesCore` (4)

```text
ContractPilot.SameBytesCore.same_bytes -> Pilot.Historical.sameBytes
ContractPilot.SameBytesCore.u0_lexer_same_bytes_boundary -> Pilot.Historical.boundaryGoal
ContractPilot.SameBytesCore.u0_lexer_same_bytes_full -> Pilot.Historical.fullGoal
ContractPilot.SameBytesCore.u0_lexer_same_bytes_requires_0_rejects -> Pilot.Historical.rejectGoal
```

### `ContractPilot.SameBytesProof` (7)

```text
ContractPilot.SameBytesProof.usize64_down -> Pilot.Historical.usize64Down
ContractPilot.SameBytesProof.add_fits -> Pilot.Historical.addFits
ContractPilot.SameBytesProof.sub_fits -> Pilot.Historical.subFits
ContractPilot.SameBytesProof.cut_step -> Pilot.Historical.cutStep
ContractPilot.SameBytesProof.cut_timeout -> Pilot.Historical.cutTimeout
ContractPilot.SameBytesProof.same_bytes_steps -> Pilot.Historical.sameBytesSteps
ContractPilot.SameBytesProof.same_bytes_boundary -> Pilot.Historical.sameBytesBoundary
```

### `ContractPilot.SameBytesFullProof` (9)

```text
ContractPilot.SameBytesFullProof.suffix_bit_true -> Pilot.Historical.suffixBitTrue
ContractPilot.SameBytesFullProof.suffix_bit_base -> Pilot.Historical.suffixBitBase
ContractPilot.SameBytesFullProof.skipn_read -> Pilot.Historical.skipnRead
ContractPilot.SameBytesFullProof.suffix_cons -> Pilot.Historical.suffixCons
ContractPilot.SameBytesFullProof.suffix_bit_step -> Pilot.Historical.suffixBitStep
ContractPilot.SameBytesFullProof.recursive_step -> Pilot.Historical.recursiveStep
ContractPilot.SameBytesFullProof.recursive_timeout -> Pilot.Historical.recursiveTimeout
ContractPilot.SameBytesFullProof.same_bytes_full_steps -> Pilot.Historical.sameBytesFullSteps
ContractPilot.SameBytesFullProof.same_bytes_full -> Pilot.Historical.sameBytesFull
```

### `ContractPilot.SameBytesRequiresProof` (2)

```text
ContractPilot.SameBytesRequiresProof.same_bytes_reject_steps -> Pilot.Historical.sameBytesRejectSteps
ContractPilot.SameBytesRequiresProof.same_bytes_rejects_requires -> Pilot.Historical.sameBytesRejectsRequires
```

### `ContractPilot.BytesAtSpec` (14)

```text
ContractPilot.BytesAtSpec.usize_max -> Pilot.Historical.usizeMax
ContractPilot.BytesAtSpec.bytes_at_wf -> Pilot.Historical.bytesAtWf
ContractPilot.BytesAtSpec.bytes_at_requires -> Pilot.Historical.bytesAtRequires
ContractPilot.BytesAtSpec.window -> Pilot.Historical.window
ContractPilot.BytesAtSpec.window_bit -> Pilot.Window.bitAt
ContractPilot.BytesAtSpec.bytes_at_run -> Pilot.bytes_at_run
ContractPilot.BytesAtSpec.bytes_at_predicate_run -> Pilot.bytes_at_predicate_run
ContractPilot.BytesAtSpec.bytes_at_predicate_fuel -> Pilot.Window.budget
ContractPilot.BytesAtSpec.bytes_at_fuel -> Pilot.Window.cost
ContractPilot.BytesAtSpec.bytes_at_correct -> Pilot.Historical.bytesAtCorrect
ContractPilot.BytesAtSpec.bytes_at_predicate_exact -> Pilot.Historical.bytesAtPredicateExact
ContractPilot.BytesAtSpec.bytes_at_ensures_on_return -> Pilot.Historical.bytesAtEnsuresOnReturn
ContractPilot.BytesAtSpec.bytes_at_determined -> Pilot.Historical.bytesAtDetermined
ContractPilot.BytesAtSpec.bytes_at_requires_rejects -> Pilot.Historical.bytesAtRequiresRejects
```

### `ContractPilot.BytesAtCore` (7)

```text
ContractPilot.BytesAtCore.bytes_at -> Pilot.Historical.bytesAt
ContractPilot.BytesAtCore.bytes_at_ensures_0 -> Pilot.Historical.bytesClause
ContractPilot.BytesAtCore.u0_lexer_Lexer_bytes_at_body -> Pilot.Historical.bytesBodyGoal
ContractPilot.BytesAtCore.u0_lexer_Lexer_bytes_at_ensures_0 -> Pilot.Historical.bytesPredicateGoal
ContractPilot.BytesAtCore.u0_lexer_Lexer_bytes_at_ensures_0_on_return -> Pilot.Historical.bytesEnsuresGoal
ContractPilot.BytesAtCore.u0_lexer_Lexer_bytes_at_ensures_0_determined -> Pilot.Historical.bytesAdequacyGoal
ContractPilot.BytesAtCore.u0_lexer_Lexer_bytes_at_requires_0_rejects -> Pilot.Historical.bytesRejectGoal
```

### `ContractPilot.BytesAtProof` (42)

```text
ContractPilot.BytesAtProof.window_bit_true -> Pilot.Historical.windowBitTrue
ContractPilot.BytesAtProof.window_bit_suffix -> Pilot.Historical.windowBitSuffix
ContractPilot.BytesAtProof.max_facts -> Pilot.Historical.maxFacts
ContractPilot.BytesAtProof.max_fit -> Pilot.Historical.maxFit
ContractPilot.BytesAtProof.entry_arithmetic -> Pilot.Historical.entryArithmetic
ContractPilot.BytesAtProof.at_block -> Pilot.Historical.atBlock
ContractPilot.BytesAtProof.linked_step -> Pilot.Historical.linkedStep
ContractPilot.BytesAtProof.linked_timeout -> Pilot.Historical.linkedTimeout
ContractPilot.BytesAtProof.pred_block -> Pilot.Historical.predBlock
ContractPilot.BytesAtProof.predicate_step -> Pilot.Historical.predicateStep
ContractPilot.BytesAtProof.predicate_timeout -> Pilot.Historical.predicateTimeout
ContractPilot.BytesAtProof.completes -> Pilot.Historical.completes
ContractPilot.BytesAtProof.completes_weaken -> Pilot.Historical.completesWeaken
ContractPilot.BytesAtProof.candidates -> Pilot.Historical.candidates
ContractPilot.BytesAtProof.unique_binding -> Pilot.Historical.uniqueBinding
ContractPilot.BytesAtProof.loop_binding -> Pilot.Historical.loopBinding
ContractPilot.BytesAtProof.return_binding -> Pilot.Historical.returnBinding
ContractPilot.BytesAtProof.arguments_at -> Pilot.Historical.argumentsAt
ContractPilot.BytesAtProof.receiver_slot -> Pilot.Historical.receiverSlot
ContractPilot.BytesAtProof.index_slot -> Pilot.Historical.indexSlot
ContractPilot.BytesAtProof.pattern_slot -> Pilot.Historical.patternSlot
ContractPilot.BytesAtProof.loop_sites -> Pilot.Historical.loopSites
ContractPilot.BytesAtProof.return_site -> Pilot.Historical.returnSite
ContractPilot.BytesAtProof.init_pc -> Pilot.Historical.initPc
ContractPilot.BytesAtProof.body_pc -> Pilot.Historical.bodyPc
ContractPilot.BytesAtProof.offset_slot -> Pilot.Historical.offsetSlot
ContractPilot.BytesAtProof.limit_slot -> Pilot.Historical.limitSlot
ContractPilot.BytesAtProof.return_pc -> Pilot.Historical.returnPc
ContractPilot.BytesAtProof.result_slot -> Pilot.Historical.resultSlot
ContractPilot.BytesAtProof.binding_controls -> Pilot.Historical.bindingControls
ContractPilot.BytesAtProof.receiver_frame -> Pilot.Historical.receiverFrame
ContractPilot.BytesAtProof.bytes_at_predicate_steps -> Pilot.Historical.bytesAtPredicateSteps
ContractPilot.BytesAtProof.bytes_at_return -> Pilot.Historical.bytesAtReturn
ContractPilot.BytesAtProof.loop_invariant -> Pilot.Historical.loopInvariant
ContractPilot.BytesAtProof.bytes_at_loop -> Pilot.Historical.bytesAtLoop
ContractPilot.BytesAtProof.bytes_at_init -> Pilot.Historical.bytesAtInit
ContractPilot.BytesAtProof.bytes_at_body_steps -> Pilot.Historical.bytesAtBodySteps
ContractPilot.BytesAtProof.bytes_at_body -> Pilot.Historical.bytesAtBody
ContractPilot.BytesAtProof.bytes_at_predicate -> Pilot.Historical.bytesAtPredicate
ContractPilot.BytesAtProof.bytes_at_ensures -> Pilot.Historical.bytesAtEnsures
ContractPilot.BytesAtProof.bytes_at_adequate -> Pilot.Historical.bytesAtAdequate
ContractPilot.BytesAtProof.bytes_at_rejects_requires -> Pilot.Historical.bytesAtRejectsRequires
```

### `ContractPilot.ObservedCalls` (66)

```text
ContractPilot.ObservedCalls.byte_is_false_0_body -> Pilot.Historical.byte_is_false_0_body
ContractPilot.ObservedCalls.byte_is_false_0_actual -> Pilot.Historical.byte_is_false_0_actual
ContractPilot.ObservedCalls.byte_is_false_0_alternative -> Pilot.Historical.byte_is_false_0_alternative
ContractPilot.ObservedCalls.byte_is_false_1_body -> Pilot.Historical.byte_is_false_1_body
ContractPilot.ObservedCalls.byte_is_false_1_actual -> Pilot.Historical.byte_is_false_1_actual
ContractPilot.ObservedCalls.byte_is_false_1_alternative -> Pilot.Historical.byte_is_false_1_alternative
ContractPilot.ObservedCalls.byte_is_false_2_body -> Pilot.Historical.byte_is_false_2_body
ContractPilot.ObservedCalls.byte_is_false_2_actual -> Pilot.Historical.byte_is_false_2_actual
ContractPilot.ObservedCalls.byte_is_false_2_alternative -> Pilot.Historical.byte_is_false_2_alternative
ContractPilot.ObservedCalls.byte_is_false_3_body -> Pilot.Historical.byte_is_false_3_body
ContractPilot.ObservedCalls.byte_is_false_3_actual -> Pilot.Historical.byte_is_false_3_actual
ContractPilot.ObservedCalls.byte_is_false_3_alternative -> Pilot.Historical.byte_is_false_3_alternative
ContractPilot.ObservedCalls.byte_is_false_4_body -> Pilot.Historical.byte_is_false_4_body
ContractPilot.ObservedCalls.byte_is_false_4_actual -> Pilot.Historical.byte_is_false_4_actual
ContractPilot.ObservedCalls.byte_is_false_4_alternative -> Pilot.Historical.byte_is_false_4_alternative
ContractPilot.ObservedCalls.byte_is_false_entries -> Pilot.Historical.byte_is_false_entries
ContractPilot.ObservedCalls.byte_is_true_0_body -> Pilot.Historical.byte_is_true_0_body
ContractPilot.ObservedCalls.byte_is_true_0_actual -> Pilot.Historical.byte_is_true_0_actual
ContractPilot.ObservedCalls.byte_is_true_0_alternative -> Pilot.Historical.byte_is_true_0_alternative
ContractPilot.ObservedCalls.byte_is_true_1_body -> Pilot.Historical.byte_is_true_1_body
ContractPilot.ObservedCalls.byte_is_true_1_actual -> Pilot.Historical.byte_is_true_1_actual
ContractPilot.ObservedCalls.byte_is_true_1_alternative -> Pilot.Historical.byte_is_true_1_alternative
ContractPilot.ObservedCalls.byte_is_true_2_body -> Pilot.Historical.byte_is_true_2_body
ContractPilot.ObservedCalls.byte_is_true_2_actual -> Pilot.Historical.byte_is_true_2_actual
ContractPilot.ObservedCalls.byte_is_true_2_alternative -> Pilot.Historical.byte_is_true_2_alternative
ContractPilot.ObservedCalls.byte_is_true_3_body -> Pilot.Historical.byte_is_true_3_body
ContractPilot.ObservedCalls.byte_is_true_3_actual -> Pilot.Historical.byte_is_true_3_actual
ContractPilot.ObservedCalls.byte_is_true_3_alternative -> Pilot.Historical.byte_is_true_3_alternative
ContractPilot.ObservedCalls.byte_is_true_4_body -> Pilot.Historical.byte_is_true_4_body
ContractPilot.ObservedCalls.byte_is_true_4_actual -> Pilot.Historical.byte_is_true_4_actual
ContractPilot.ObservedCalls.byte_is_true_4_alternative -> Pilot.Historical.byte_is_true_4_alternative
ContractPilot.ObservedCalls.byte_is_true_entries -> Pilot.Historical.byte_is_true_entries
ContractPilot.ObservedCalls.bytes_at_false_0_body -> Pilot.Historical.bytes_at_false_0_body
ContractPilot.ObservedCalls.bytes_at_false_0_actual -> Pilot.Historical.bytes_at_false_0_actual
ContractPilot.ObservedCalls.bytes_at_false_0_alternative -> Pilot.Historical.bytes_at_false_0_alternative
ContractPilot.ObservedCalls.bytes_at_false_1_body -> Pilot.Historical.bytes_at_false_1_body
ContractPilot.ObservedCalls.bytes_at_false_1_actual -> Pilot.Historical.bytes_at_false_1_actual
ContractPilot.ObservedCalls.bytes_at_false_1_alternative -> Pilot.Historical.bytes_at_false_1_alternative
ContractPilot.ObservedCalls.bytes_at_false_entries -> Pilot.Historical.bytes_at_false_entries
ContractPilot.ObservedCalls.bytes_at_true_0_body -> Pilot.Historical.bytes_at_true_0_body
ContractPilot.ObservedCalls.bytes_at_true_0_actual -> Pilot.Historical.bytes_at_true_0_actual
ContractPilot.ObservedCalls.bytes_at_true_0_alternative -> Pilot.Historical.bytes_at_true_0_alternative
ContractPilot.ObservedCalls.bytes_at_true_1_body -> Pilot.Historical.bytes_at_true_1_body
ContractPilot.ObservedCalls.bytes_at_true_1_actual -> Pilot.Historical.bytes_at_true_1_actual
ContractPilot.ObservedCalls.bytes_at_true_1_alternative -> Pilot.Historical.bytes_at_true_1_alternative
ContractPilot.ObservedCalls.bytes_at_true_entries -> Pilot.Historical.bytes_at_true_entries
ContractPilot.ObservedCalls.bytes_at_prefix_false_0_body -> Pilot.Historical.bytes_at_prefix_false_0_body
ContractPilot.ObservedCalls.bytes_at_prefix_false_0_actual -> Pilot.Historical.bytes_at_prefix_false_0_actual
ContractPilot.ObservedCalls.bytes_at_prefix_false_0_alternative -> Pilot.Historical.bytes_at_prefix_false_0_alternative
ContractPilot.ObservedCalls.bytes_at_prefix_false_1_body -> Pilot.Historical.bytes_at_prefix_false_1_body
ContractPilot.ObservedCalls.bytes_at_prefix_false_1_actual -> Pilot.Historical.bytes_at_prefix_false_1_actual
ContractPilot.ObservedCalls.bytes_at_prefix_false_1_alternative -> Pilot.Historical.bytes_at_prefix_false_1_alternative
ContractPilot.ObservedCalls.bytes_at_prefix_false_2_body -> Pilot.Historical.bytes_at_prefix_false_2_body
ContractPilot.ObservedCalls.bytes_at_prefix_false_2_actual -> Pilot.Historical.bytes_at_prefix_false_2_actual
ContractPilot.ObservedCalls.bytes_at_prefix_false_2_alternative -> Pilot.Historical.bytes_at_prefix_false_2_alternative
ContractPilot.ObservedCalls.bytes_at_prefix_false_entries -> Pilot.Historical.bytes_at_prefix_false_entries
ContractPilot.ObservedCalls.bytes_at_prefix_true_0_body -> Pilot.Historical.bytes_at_prefix_true_0_body
ContractPilot.ObservedCalls.bytes_at_prefix_true_0_actual -> Pilot.Historical.bytes_at_prefix_true_0_actual
ContractPilot.ObservedCalls.bytes_at_prefix_true_0_alternative -> Pilot.Historical.bytes_at_prefix_true_0_alternative
ContractPilot.ObservedCalls.bytes_at_prefix_true_1_body -> Pilot.Historical.bytes_at_prefix_true_1_body
ContractPilot.ObservedCalls.bytes_at_prefix_true_1_actual -> Pilot.Historical.bytes_at_prefix_true_1_actual
ContractPilot.ObservedCalls.bytes_at_prefix_true_1_alternative -> Pilot.Historical.bytes_at_prefix_true_1_alternative
ContractPilot.ObservedCalls.bytes_at_prefix_true_2_body -> Pilot.Historical.bytes_at_prefix_true_2_body
ContractPilot.ObservedCalls.bytes_at_prefix_true_2_actual -> Pilot.Historical.bytes_at_prefix_true_2_actual
ContractPilot.ObservedCalls.bytes_at_prefix_true_2_alternative -> Pilot.Historical.bytes_at_prefix_true_2_alternative
ContractPilot.ObservedCalls.bytes_at_prefix_true_entries -> Pilot.Historical.bytes_at_prefix_true_entries
```

### `ContractPilot.ReportAssumptions` (12)

```text
ContractPilot.ReportAssumptions.report_evidence_1 -> Pilot.Historical.reportEvidence1
ContractPilot.ReportAssumptions.report_evidence_2 -> Pilot.Historical.reportEvidence2
ContractPilot.ReportAssumptions.report_evidence_3 -> Pilot.Historical.reportEvidence3
ContractPilot.ReportAssumptions.report_evidence_4 -> Pilot.Historical.reportEvidence4
ContractPilot.ReportAssumptions.report_evidence_5 -> Pilot.Historical.reportEvidence5
ContractPilot.ReportAssumptions.report_evidence_6 -> Pilot.Historical.reportEvidence6
ContractPilot.ReportAssumptions.report_evidence_7 -> Pilot.Historical.reportEvidence7
ContractPilot.ReportAssumptions.report_evidence_8 -> Pilot.Historical.reportEvidence8
ContractPilot.ReportAssumptions.report_evidence_9 -> Pilot.Historical.reportEvidence9
ContractPilot.ReportAssumptions.report_evidence_10 -> Pilot.Historical.reportEvidence10
ContractPilot.ReportAssumptions.report_evidence_11 -> Pilot.Historical.reportEvidence11
ContractPilot.ReportAssumptions.report_evidence_12 -> Pilot.Historical.reportEvidence12
```
