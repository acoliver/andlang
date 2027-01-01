# Optional pattern lowering

Base `613b8522a2a37f48561a5deb4823bc64ef835664`

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/PatternLowering.v` | `e3d5da84d16ae2cb809ed0e7126cf8cec8b9eabd` | `881cf85225fbc5d157e6305d4c078df823910387b5df0169d2d3f565e673a620` |

A number survives replacement because the graph copies it to slot one. A token
borrows the whole pair and reads its second field. Writing the tag conflicts
with that loan. The graph releases the loan after the read, before replacement.
On a miss the graph returns minus one without reading the payload.

`agrees` compares the entire outcome, including the store and trace.
`historicalReplacement` is the transparent operand used by the historical exact-5
execution. Its separate equality pins the operand to `some 5`; the source-shaped
equality records the independent source conflict at that same input. These are
Lean-only supporting checks and add no second historical credit.
`legal_checks` builds the invariant through `CallCases.finiteEntry`.
`conflict_excludes_every_post` uses `CallGraph.graphSafety` with a matching
store. The counterexample rules out every postcondition, including one that
accepts every value and fact list.

## Declaration map

### `Core0.PatternLowering` (37)

```text
Core0.PatternLowering.payload -> Core0.PatternLowering.Payload
  constructors: Number=number OwnedToken=ownedToken
Core0.PatternLowering.order -> Core0.PatternLowering.Order
  constructors: ReadFirst=readFirst ReplaceFirst=replaceFirst
Core0.PatternLowering.arm -> Core0.PatternLowering.Arm
  constructors: Arm=mk
  fields: kind=kind sequence=sequence replacement=replacement
Core0.PatternLowering.legal -> Core0.PatternLowering.legal
Core0.PatternLowering.answer -> Core0.PatternLowering.Answer
  constructors: Miss=miss Conflict=conflict Observed=observed
Core0.PatternLowering.binding -> Core0.PatternLowering.Binding
  constructors: Snapshot=snapshot Reference=reference
Core0.PatternLowering.acquire -> Core0.PatternLowering.acquire
Core0.PatternLowering.observe_binding -> Core0.PatternLowering.observe_binding
Core0.PatternLowering.source -> Core0.PatternLowering.source
Core0.PatternLowering.encode -> Core0.PatternLowering.encode
Core0.PatternLowering.memory -> Core0.PatternLowering.memory
Core0.PatternLowering.entry_facts -> Core0.PatternLowering.entry_facts
Core0.PatternLowering.tmp -> Core0.PatternLowering.tmp
Core0.PatternLowering.result_slot -> Core0.PatternLowering.result_slot
Core0.PatternLowering.copy -> Core0.PatternLowering.copy
Core0.PatternLowering.bind -> Core0.PatternLowering.bind
Core0.PatternLowering.read_binding -> Core0.PatternLowering.read_binding
Core0.PatternLowering.replace -> Core0.PatternLowering.replace
Core0.PatternLowering.lower -> Core0.PatternLowering.lower
Core0.PatternLowering.expected -> Core0.PatternLowering.expected
Core0.PatternLowering.agrees -> Core0.PatternLowering.agrees
Core0.PatternLowering.live_root -> Core0.PatternLowering.live_root
Core0.PatternLowering.post -> Core0.PatternLowering.post
Core0.PatternLowering.legal_checks -> Core0.PatternLowering.legal_checks
Core0.PatternLowering.initial_matches -> Core0.PatternLowering.initial_matches
Core0.PatternLowering.conflict_excludes_every_post -> Core0.PatternLowering.conflict_excludes_every_post
Core0.PatternLowering.exact_acceptance -> Core0.PatternLowering.exact_acceptance
Core0.PatternLowering.wrong_kind_is_observable -> Core0.PatternLowering.wrong_kind_is_observable
Core0.PatternLowering.identical_replacement_invalidates -> Core0.PatternLowering.identical_replacement_invalidates
Core0.PatternLowering.inactive_unread -> Core0.PatternLowering.inactive_unread
Core0.PatternLowering.tag_write -> Core0.PatternLowering.tag_write
Core0.PatternLowering.tag_protected -> Core0.PatternLowering.tag_protected
Core0.PatternLowering.narrow_anchor_misses_tag -> Core0.PatternLowering.narrow_anchor_misses_tag
Core0.PatternLowering.live_move -> Core0.PatternLowering.live_move
Core0.PatternLowering.mut_call -> Core0.PatternLowering.mut_call
Core0.PatternLowering.mut_conflict -> Core0.PatternLowering.mut_conflict
Core0.PatternLowering.mut_after_last -> Core0.PatternLowering.mut_after_last
```

## Supporting proofs

Lean-only declarations:
- `Core0.PatternLowering.Contracts.historical_arm_eq`
- `Core0.PatternLowering.historicalReplacement`
- `Core0.PatternLowering.historicalReplacementArm`
- `Core0.PatternLowering.historical_replacement_is_five`
- `Core0.PatternLowering.historical_replacement_source_shape`
- `Core0.PatternLowering.Contracts.payload_cases`
- `Core0.PatternLowering.Contracts.order_cases`
- `Core0.PatternLowering.Contracts.arm_fields`
- `Core0.PatternLowering.Contracts.arm_cases`
- `Core0.PatternLowering.Contracts.legal_eq`
- `Core0.PatternLowering.Contracts.answer_cases`
- `Core0.PatternLowering.Contracts.binding_cases`
- `Core0.PatternLowering.Contracts.acquire_eq`
- `Core0.PatternLowering.Contracts.observe_binding_eq`
- `Core0.PatternLowering.Contracts.source_eq`
- `Core0.PatternLowering.Contracts.encode_eq`
- `Core0.PatternLowering.Contracts.memory_eq`
- `Core0.PatternLowering.Contracts.entry_facts_eq`
- `Core0.PatternLowering.Contracts.tmp_eq`
- `Core0.PatternLowering.Contracts.result_slot_eq`
- `Core0.PatternLowering.Contracts.copy_eq`
- `Core0.PatternLowering.Contracts.bind_eq`
- `Core0.PatternLowering.Contracts.read_binding_eq`
- `Core0.PatternLowering.Contracts.replace_eq`
- `Core0.PatternLowering.Contracts.lower_eq`
- `Core0.PatternLowering.Contracts.expected_eq`
- `Core0.PatternLowering.Contracts.agrees_type`
- `Core0.PatternLowering.Contracts.live_root_type`
- `Core0.PatternLowering.Contracts.post_eq`
- `Core0.PatternLowering.Contracts.legal_checks_type`
- `Core0.PatternLowering.Contracts.initial_matches_type`
- `Core0.PatternLowering.Contracts.conflict_excludes_every_post_type`
- `Core0.PatternLowering.Contracts.exact_acceptance_type`
- `Core0.PatternLowering.Contracts.wrong_kind_is_observable_type`
- `Core0.PatternLowering.Contracts.identical_replacement_invalidates_type`
- `Core0.PatternLowering.Contracts.historical_replacement_is_five_type`
- `Core0.PatternLowering.Contracts.historical_replacement_source_shape_type`
- `Core0.PatternLowering.Contracts.inactive_unread_type`
- `Core0.PatternLowering.Contracts.tag_write_eq`
- `Core0.PatternLowering.Contracts.tag_protected_type`
- `Core0.PatternLowering.Contracts.narrow_anchor_misses_tag_type`
- `Core0.PatternLowering.Contracts.live_move_type`
- `Core0.PatternLowering.Contracts.mut_call_eq`
- `Core0.PatternLowering.Contracts.mut_conflict_type`
- `Core0.PatternLowering.Contracts.mut_after_last_type`
