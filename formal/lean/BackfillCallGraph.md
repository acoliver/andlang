# CallGraph backfill (#268)

Base `651f78937756ae98d1a56e7e1a6d632ed6378909`. Lean `4.10.0`.

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/CallGraph.v` | `96f7ccbc4319a56432c5fee13a52285220689e75` | `29211aee061d879aaae45b757759b728179e0e1cdaf47e1814f84646ff49aadf` |

## Declaration map

### `Core0.CallGraph` (57)

```text
Core0.CallGraph.job -> Core0.CallGraph.Job
  constructors: WatchMut=watchMut SetMut=setMut LastMut=lastMut Watch=watch WatchAt=watchAt TouchAt=touchAt Alias=alias Last=last Touch=touch Inspect=inspect Assign=assign RetireLocal=retireLocal Raise=raise Assert=assert Hook=hook
Core0.CallGraph.exit -> Core0.CallGraph.Exit
  constructors: Fall=fall Again=again Break=brk Return=ret ViewResult=viewResult
Core0.CallGraph.sink -> Core0.CallGraph.Sink
  constructors: Carry=carry IndexMut=indexMut IndexInto=indexInto Ignore=ignore Store=store Test=test Give=give Leave=leave BindView=bindView BindScoped=bindScoped Argument=argument Hand=hand
Core0.CallGraph.node -> Core0.CallGraph.Node
  constructors: PassCallback=passCallback ApplyCallback=applyCallback WithClosure=withClosure ReadMut=readMut ReadNamed=readNamed Eval=eval Open=openRegion Borrow=borrow EndChild=endChild Declare=declare Defer=defer Perform=perform FallTo=fallTo Continue=continueLoop ReturnView=returnView
Core0.CallGraph.program -> Core0.CallGraph.Program
  constructors: Program=mk
  fields: functions=functions code=code receive=receive
Core0.CallGraph.region -> Core0.CallGraph.Region
  constructors: Region=mk
  fields: boundary=boundary outside=outside jobs=jobs
Core0.CallGraph.activation -> Core0.CallGraph.Activation
  constructors: Frame=mk
  fields: layout_of=layoutOf current=current regions=regions names_of=namesOf
Core0.CallGraph.open_region -> Core0.CallGraph.openRegion
Core0.CallGraph.rescope -> Core0.CallGraph.rescope
Core0.CallGraph.rename -> Core0.CallGraph.rename
Core0.CallGraph.writer_locks -> Core0.CallGraph.writerLocks
Core0.CallGraph.guarding -> Core0.CallGraph.guarding
Core0.CallGraph.guarded -> Core0.CallGraph.guarded
Core0.CallGraph.private_access -> Core0.CallGraph.privateAccess
Core0.CallGraph.effective -> Core0.CallGraph.effective
Core0.CallGraph.named -> Core0.CallGraph.named
Core0.CallGraph.saved -> Core0.CallGraph.Saved
  constructors: Saved=mk
  fields: caller=caller signature=signature grants=grants destination=destination
Core0.CallGraph.phase -> Core0.CallGraph.Phase
  constructors: At=atPc Compute=compute Deliver=deliver Gather=gather Unwind=unwind Capture=capture Validate=validate Restore=restore SelectingMut=selectingMut Selecting=selecting CheckPath=checkPath Breaking=breaking Jobs=jobs Install=install
Core0.CallGraph.control -> Core0.CallGraph.Control
  constructors: State=mk
  fields: here=here callers=callers doing=doing
Core0.CallGraph.start -> Core0.CallGraph.start
Core0.CallGraph.public_sink -> Core0.CallGraph.publicSink
Core0.CallGraph.declare -> Core0.CallGraph.declare
Core0.CallGraph.ordinary -> Core0.CallGraph.ordinary
Core0.CallGraph.boundb -> Core0.CallGraph.boundb
Core0.CallGraph.accesses -> Core0.CallGraph.accesses
Core0.CallGraph.invoke -> Core0.CallGraph.invoke
Core0.CallGraph.uses_of -> Core0.CallGraph.usesOf
Core0.CallGraph.closure_step -> Core0.CallGraph.closureStep
Core0.CallGraph.hide_child -> Core0.CallGraph.hideChild
Core0.CallGraph.end_child -> Core0.CallGraph.endChild
Core0.CallGraph.end_block -> Core0.CallGraph.endBlock
Core0.CallGraph.bind_block -> Core0.CallGraph.bindBlock
Core0.CallGraph.seal_last -> Core0.CallGraph.sealLast
Core0.CallGraph.seal -> Core0.CallGraph.sealScope
Core0.CallGraph.node_step -> Core0.CallGraph.nodeStep
Core0.CallGraph.compute_step -> Core0.CallGraph.computeStep
Core0.CallGraph.gather_step -> Core0.CallGraph.gatherStep
Core0.CallGraph.elements -> Core0.CallGraph.elements
Core0.CallGraph.select_with -> Core0.CallGraph.selectWith
Core0.CallGraph.select -> Core0.CallGraph.select
Core0.CallGraph.deliver_step -> Core0.CallGraph.deliverStep
Core0.CallGraph.return_step -> Core0.CallGraph.returnStep
Core0.CallGraph.hand_step -> Core0.CallGraph.handStep
Core0.CallGraph.unwind_step -> Core0.CallGraph.unwindStep
Core0.CallGraph.capture_prefix -> Core0.CallGraph.capturePrefix
Core0.CallGraph.owned_signature -> Core0.CallGraph.ownedSignature
Core0.CallGraph.callback_arg -> Core0.CallGraph.callbackArg
Core0.CallGraph.listed -> Core0.CallGraph.listed
Core0.CallGraph.callback_sink -> Core0.CallGraph.callbackSink
Core0.CallGraph.receiver_node -> Core0.CallGraph.receiverNode
Core0.CallGraph.receiver_ok -> Core0.CallGraph.receiverOk
Core0.CallGraph.forward -> Core0.CallGraph.forward
Core0.CallGraph.incoming -> Core0.CallGraph.incoming
Core0.CallGraph.dispatch_node -> Core0.CallGraph.dispatchNode
Core0.CallGraph.decode -> Core0.CallGraph.decode
Core0.CallGraph.certified -> Core0.CallGraph.certified
Core0.CallGraph.graph_safety -> Core0.CallGraph.graphSafety
```

## Semantics and limits

The Rocq definitions are in `formal/theories/CallGraph.v` (SHA-256 `29211aee061d879aaae45b757759b728179e0e1cdaf47e1814f84646ff49aadf`). Graph PCs are global; `program.functions` pairs each Core2 signature with an entry PC, while executable bodies come from `code`. The decoder's externally visible contract is the Rocq `effect control` result, including `Bad`, `Panic`, `Ready`, reservation, write, and return behaviors, not merely the transition relation. Its proof uses the imported `Effects.closed`/`all_prefixes` safety machinery, and `graph_safety` has no additional explicit premises beyond `certified` and the execution hypotheses shown in its statement. The Lean port replaces Rocq `N` selecting indices with `Nat` after rejecting negative `Int` values; a check-path invariant is still bounded by the same element list. Names and constructors are mapped explicitly above.

`CallCasesAssumptions.v` maps `CallGraph.graph_safety` to `Core0.CallGraph.graphSafety`.
[CallCases](BackfillCallCases.md) and [Effects](BackfillEffects.md) account for the other eight members.
`certified` is translated but not a `Print Assumptions` member. No equivalence or Rocq-premise translation proof is claimed. The source `graph_safety` proof applies `Effects.all_prefixes`; Lean `graphSafety` applies its `Effects.allPrefixes`. Both rely on their respective inherited effect-safety definitions. `boundbExact` and `usesOfExact`, and all `Statements` examples, are Lean-only replay checks, not Rocq audit mappings.


Lean-only declarations: `Core0.CallGraph.boundbExact` and `Core0.CallGraph.usesOfExact`.
