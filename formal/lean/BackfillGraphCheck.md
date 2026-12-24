# GraphCheck and CapturePrefix (#268)

Base `110b57f2760f278610dd6b93ab4e5e05b228bb92`. Lean `4.10.0`.

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/CapturePrefix.v` | `1f87722cff965f074e7babee0d7fe25f2b84c28c` | `f5c171725364ea861884baaa90efc4b8f984e21a80991c47cc55214c8347d56b` |
| `formal/theories/GraphCheck.v` | `cf58489ce7d1e12ad3e96d0d3661846b2ef8de87` | `c0cfec568c865900b58cb56caccda1b7c8959757e78ffe62845064e84df35656` |

## Declaration map

### `Core0.CapturePrefix` (11)

```text
Core0.CapturePrefix.shape_eqb_spec -> Core0.CapturePrefix.shapeEqSpec
Core0.CapturePrefix.agrees_at -> Core0.CapturePrefix.agreesAt
Core0.CapturePrefix.capture_prefix_spec -> Core0.CapturePrefix.capturePrefixSpec
Core0.CapturePrefix.prefix_lengths -> Core0.CapturePrefix.prefixLengths
Core0.CapturePrefix.prefix_suffixes -> Core0.CapturePrefix.prefixSuffixes
Core0.CapturePrefix.forwarded_slots -> Core0.CapturePrefix.forwardedSlots
Core0.CapturePrefix.passage_iff -> Core0.CapturePrefix.passageIff
Core0.CapturePrefix.mixed -> Core0.CapturePrefix.mixed
Core0.CapturePrefix.mixed_suffixes -> Core0.CapturePrefix.mixedSuffixes
Core0.CapturePrefix.boundary_cases -> Core0.CapturePrefix.boundaryCases
Core0.CapturePrefix.later_mismatch -> Core0.CapturePrefix.laterMismatch
```

### `Core0.GraphCheck` (59)

```text
Core0.GraphCheck.ready_treeb -> Core0.GraphCheck.readyTreeB
Core0.GraphCheck.ready_treeb_spec -> Core0.GraphCheck.readyTreeBSpec
Core0.GraphCheck.atom_infer -> Core0.GraphCheck.atomInfer
Core0.GraphCheck.atom_infer_sound -> Core0.GraphCheck.atomInferSound
Core0.GraphCheck.write_infer -> Core0.GraphCheck.writeInfer
Core0.GraphCheck.write_infer_sound -> Core0.GraphCheck.writeInferSound
Core0.GraphCheck.exclusions_bounded -> Core0.GraphCheck.exclusionsBounded
Core0.GraphCheck.local_access -> Core0.GraphCheck.localAccess
Core0.GraphCheck.clear_read -> Core0.GraphCheck.clearRead
Core0.GraphCheck.read_from_change -> Core0.GraphCheck.readFromChange
Core0.GraphCheck.get_fields_app -> Core0.GraphCheck.getFieldsApp
Core0.GraphCheck.ready_field -> Core0.GraphCheck.readyField
Core0.GraphCheck.param_access -> Core0.GraphCheck.paramAccess
Core0.GraphCheck.local_permit -> Core0.GraphCheck.localPermit
Core0.GraphCheck.sym_atom -> Core0.GraphCheck.symAtom
Core0.GraphCheck.sym_atom_sound -> Core0.GraphCheck.symAtomSound
Core0.GraphCheck.sym_write -> Core0.GraphCheck.symWrite
Core0.GraphCheck.sym_write_sound -> Core0.GraphCheck.symWriteSound
Core0.GraphCheck.fact_eqb -> Core0.GraphCheck.factEqB
Core0.GraphCheck.fact_eqb_spec -> Core0.GraphCheck.factEqBSpec
Core0.GraphCheck.facts_eqb -> Core0.GraphCheck.factsEqB
Core0.GraphCheck.facts_eqb_spec -> Core0.GraphCheck.factsEqBSpec
Core0.GraphCheck.row -> Core0.GraphCheck.Row
Core0.GraphCheck.present -> Core0.GraphCheck.present
Core0.GraphCheck.present_in -> Core0.GraphCheck.presentIn
Core0.GraphCheck.sink_ok -> Core0.GraphCheck.sinkOk
Core0.GraphCheck.node_ok -> Core0.GraphCheck.nodeOk
Core0.GraphCheck.validate_fn -> Core0.GraphCheck.validateFn
Core0.GraphCheck.sink_public -> Core0.GraphCheck.sinkPublic
Core0.GraphCheck.frame -> Core0.GraphCheck.frame
Core0.GraphCheck.at_frame -> Core0.GraphCheck.atFrame
Core0.GraphCheck.local_inv -> Core0.GraphCheck.LocalInv
  constructors: LAt=lAt LCompute=lCompute LDeliver=lDeliver LReturn=lReturn
Core0.GraphCheck.local_stable -> Core0.GraphCheck.localStable
Core0.GraphCheck.validated_function -> Core0.GraphCheck.validatedFunction
Core0.GraphCheck.spec_of -> Core0.GraphCheck.specOf
Core0.GraphCheck.main_d -> Core0.GraphCheck.mainD
Core0.GraphCheck.main_sink_ok -> Core0.GraphCheck.mainSinkOk
Core0.GraphCheck.main_node_ok -> Core0.GraphCheck.mainNodeOk
Core0.GraphCheck.main_inputs -> Core0.GraphCheck.mainInputs
Core0.GraphCheck.top -> Core0.GraphCheck.top
Core0.GraphCheck.main_inv -> Core0.GraphCheck.MainInv
  constructors: MAt=mAt MCompute=mCompute MDeliver=mDeliver MReturn=mReturn
Core0.GraphCheck.main_stable -> Core0.GraphCheck.mainStable
Core0.GraphCheck.validate -> Core0.GraphCheck.validate
Core0.GraphCheck.in_combine_left -> Core0.GraphCheck.inCombineLeft
Core0.GraphCheck.validated_certified -> Core0.GraphCheck.validatedCertified
Core0.GraphCheck.Controls.bump -> Core0.GraphCheck.Controls.bump
Core0.GraphCheck.Controls.x -> Core0.GraphCheck.Controls.x
Core0.GraphCheck.Controls.nodes -> Core0.GraphCheck.Controls.nodes
Core0.GraphCheck.Controls.graph -> Core0.GraphCheck.Controls.graph
Core0.GraphCheck.Controls.fn_rows -> Core0.GraphCheck.Controls.fnRows
Core0.GraphCheck.Controls.main_rows -> Core0.GraphCheck.Controls.mainRows
Core0.GraphCheck.Controls.accepted -> Core0.GraphCheck.Controls.accepted
Core0.GraphCheck.Controls.certified_graph -> Core0.GraphCheck.Controls.certifiedGraph
Core0.GraphCheck.Controls.runs -> Core0.GraphCheck.Controls.runs
Core0.GraphCheck.Controls.read_before_write -> Core0.GraphCheck.Controls.readBeforeWrite
Core0.GraphCheck.Controls.shared_write -> Core0.GraphCheck.Controls.sharedWrite
Core0.GraphCheck.Controls.missing_table -> Core0.GraphCheck.Controls.missingTable
Core0.GraphCheck.Controls.wrong_final_facts -> Core0.GraphCheck.Controls.wrongFinalFacts
Core0.GraphCheck.Controls.wrong_result_shape -> Core0.GraphCheck.Controls.wrongResultShape
```

## Scope

`BackfillGraphCheckInference` uses Core2's judgments over `Pilot.Memory.Fact`.
`paramAccess` chooses the place, delegation chain and fact before quantifying over
callee suffixes. The `getFieldsApp` and `readyField` wrappers expose the translated
statements in the GraphCheck namespace while reusing the corresponding Core1
proofs. These wrappers have separate replay roots and do not add duplicate
Core1 audit mappings. `getFieldsApp` retains Core1’s restriction to `F : Type → Type u`.

`BackfillGraphCheckProofs` checks each function under an arbitrary `Modular.Domain`.
`BackfillGraphCheckMain` links those proofs to the empty-stack entry with
`Modular.link`. The only premise of `validatedCertified` is acceptance. The
postcondition fixes both the result shape and the final facts. `List.zip` plays
the role of `combine` on lists in independent `Type` universes. Lean lists do
not take propositions as element types.

`BackfillGraphCheckStatements` checks the theorem types and executable cases.
`BackfillCapturePrefixStatements` checks both directions of the prefix and
dispatch results. `forwardedSlots` proves the positional lookup directly on
`CallGraph.forward`. The audits map all 18 `GraphCheckAssumptions` members and
all nine `CapturePrefixAssumptions` members. Replay checks Lean proofs. It does
not check equivalence to Rocq.
