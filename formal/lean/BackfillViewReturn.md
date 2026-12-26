# ViewReturn correspondence

Base `613b8522a2a37f48561a5deb4823bc64ef835664`

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/ViewReturn.v` | `96ca7a1910ef6649c81a1b514cf2763860329598` | `e6c8ee299ef7e7977815149daa759bb8b69ec8972cf057f53e881871be43f024` |

The graph takes one step to check the origins, one per empty region and one to
project the view. It stops before the caller runs. Core2 checks the same origins
when it builds the return scope. Both machines check the selected place in the
store that survives the pop. They either reject or resume with the same scope,
including pending loans. Each saves the previous scope for exit from the block.
The two stacks below the caller vary independently.

`view_agreement` needs the instruction at the given PC and an empty job list in
each region. Lean writes Rocq's `Forall` as a condition on every member of the
list. Only `typed_resume` assumes that the source configuration is well typed.
`Cases.extra_cleanup` shows why the job condition matters. The source resumes,
but the graph raises an explicit panic with the original cells and empty trace.

## Declaration map

### `Core0.ViewReturn` (23)

```text
Core0.ViewReturn.drive -> Core0.ViewReturn.drive
Core0.ViewReturn.failed -> Core0.ViewReturn.failed
Core0.ViewReturn.parent -> Core0.ViewReturn.parent
Core0.ViewReturn.stack -> Core0.ViewReturn.stack
Core0.ViewReturn.original -> Core0.ViewReturn.original
Core0.ViewReturn.at_return -> Core0.ViewReturn.at_return
Core0.ViewReturn.prefix -> Core0.ViewReturn.surviving
Core0.ViewReturn.paired -> Core0.ViewReturn.Paired
  constructors: Rejected=rejected Resumed=resumed
Core0.ViewReturn.unwind_empty -> Core0.ViewReturn.unwind_empty
Core0.ViewReturn.project_pair -> Core0.ViewReturn.project_pair
Core0.ViewReturn.view_agreement -> Core0.ViewReturn.view_agreement
Core0.ViewReturn.typed_resume -> Core0.ViewReturn.typed_resume
Core0.ViewReturn.Cases.cells -> Core0.ViewReturn.Cases.cells
Core0.ViewReturn.Cases.grants0 -> Core0.ViewReturn.Cases.grants0
Core0.ViewReturn.Cases.sig0 -> Core0.ViewReturn.Cases.sig0
Core0.ViewReturn.Cases.graph -> Core0.ViewReturn.Cases.graph
Core0.ViewReturn.Cases.before -> Core0.ViewReturn.Cases.before
Core0.ViewReturn.Cases.caller -> Core0.ViewReturn.Cases.caller
Core0.ViewReturn.Cases.run -> Core0.ViewReturn.Cases.run
Core0.ViewReturn.Cases.survives -> Core0.ViewReturn.Cases.survives
Core0.ViewReturn.Cases.callee_only -> Core0.ViewReturn.Cases.callee_only
Core0.ViewReturn.Cases.missing_other_origin -> Core0.ViewReturn.Cases.missing_other_origin
Core0.ViewReturn.Cases.extra_cleanup -> Core0.ViewReturn.Cases.extra_cleanup
```

## Supporting proofs

Lean-only declarations:
- `Core0.ViewReturn.Contracts.drive_zero`
- `Core0.ViewReturn.Contracts.drive_step`
- `Core0.ViewReturn.Contracts.failed_type`
- `Core0.ViewReturn.Contracts.parent_eq`
- `Core0.ViewReturn.Contracts.stack_eq`
- `Core0.ViewReturn.Contracts.original_eq`
- `Core0.ViewReturn.Contracts.at_return_eq`
- `Core0.ViewReturn.Contracts.surviving_eq`
- `Core0.ViewReturn.Contracts.rejected_type`
- `Core0.ViewReturn.Contracts.resumed_type`
- `Core0.ViewReturn.Contracts.paired_only`
- `Core0.ViewReturn.Contracts.unwind_empty_type`
- `Core0.ViewReturn.Contracts.project_pair_type`
- `Core0.ViewReturn.Contracts.view_agreement_type`
- `Core0.ViewReturn.Contracts.typed_resume_type`
- `Core0.ViewReturn.Contracts.cells_eq`
- `Core0.ViewReturn.Contracts.grants0_eq`
- `Core0.ViewReturn.Contracts.sig0_eq`
- `Core0.ViewReturn.Contracts.graph_eq`
- `Core0.ViewReturn.Contracts.before_eq`
- `Core0.ViewReturn.Contracts.caller_eq`
- `Core0.ViewReturn.Contracts.run_eq`
- `Core0.ViewReturn.Contracts.survives_type`
- `Core0.ViewReturn.Contracts.callee_only_type`
- `Core0.ViewReturn.Contracts.missing_other_origin_type`
- `Core0.ViewReturn.Contracts.extra_cleanup_type`
