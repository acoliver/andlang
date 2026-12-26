# GraphCallback: simulation through callback instantiation

Base `613b8522a2a37f48561a5deb4823bc64ef835664`.

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/GraphCallback.v` | `35038a458ba705bc306d60a9c242615adc4d95d5` | `b64f81dd7411d14b7951e74d16c097fb1347d9fd2df548745ea18bdd4ca86cfb` |

Audit source (tuple only): `formal/theories/GraphCallbackAssumptions.v`, `5edf3864534c48791503a99fa534db29f2dbfec5`, `8762f37f292229d989b941f93ca10cc1b69ca99c224d5288e6fd022d60c50368`.

The source and target use the inherited CallGraph decoder. The relation permits a bad target step and one extra source step to strip Carry. It transports the target obligation to the source. It does not assert equality of all runs. Push relates fresh frames for every base, keeps the entire suspended tail, and handles all three return forms. The phase relation keeps the current activation and caller stack equal. The controls check trace order and the store still present at a hook panic.

Sim retains Hrec only for free_same and Hfun only for plain_top and gather_rel. Inst appends stand-ins and keeps receive unchanged. Lean represents interface triples as right nested products. The mutual argument traversal agrees with List.all by plainCall. The existing passing and owned comparisons are reused.

The audited tuple, in source order, is `(formals_eqb_spec, owned_eqb_spec, free_same, free_conts, deliver_rel, plain_top, compute_rel, gather_rel, inputs_sig, lift_push, lift, inst_fun, node_conts, at_rel)`. It reuses the pairs below.

Lean-only declarations (structural traversal and comparison proof): `Core0.GraphCallback.plainArgs`, `Core0.GraphCallback.passingEqbSpec`.

Lean-only declarations (independent type checks): `Core0.GraphCallback.Contracts.formals_type`, `Core0.GraphCallback.Contracts.owned_type`, `Core0.GraphCallback.Contracts.carry_type`, `Core0.GraphCallback.Contracts.argument_type`, `Core0.GraphCallback.Contracts.public_type`, `Core0.GraphCallback.Contracts.compute_type`, `Core0.GraphCallback.Contracts.deliver_type`, `Core0.GraphCallback.Contracts.gather_type`, `Core0.GraphCallback.Contracts.free_type`, `Core0.GraphCallback.Contracts.r_free_type`, `Core0.GraphCallback.Contracts.refl_type`, `Core0.GraphCallback.Contracts.same_type`, `Core0.GraphCallback.Contracts.conts_type`, `Core0.GraphCallback.Contracts.deliver_rel_type`, `Core0.GraphCallback.Contracts.call_type`, `Core0.GraphCallback.Contracts.lookup_type`, `Core0.GraphCallback.Contracts.top_type`, `Core0.GraphCallback.Contracts.compute_rel_type`, `Core0.GraphCallback.Contracts.gather_rel_type`, `Core0.GraphCallback.Contracts.inputs_type`, `Core0.GraphCallback.Contracts.push_type`, `Core0.GraphCallback.Contracts.lift_type`, `Core0.GraphCallback.Contracts.fun_type`, `Core0.GraphCallback.Contracts.rec_type`, `Core0.GraphCallback.Contracts.lends_type`, `Core0.GraphCallback.Contracts.forward_type`, `Core0.GraphCallback.Contracts.node_type`, `Core0.GraphCallback.Contracts.at_type`.

Lean-only declarations (mutation and recovery): `Core0.GraphCallback.Controls.rowRecovery`, `Core0.GraphCallback.Controls.incomingRecovery`, `Core0.GraphCallback.Controls.nestedRecovery`, `Core0.GraphCallback.Controls.captureRecovery`, `Core0.GraphCallback.Controls.traceRecovery`, `Core0.GraphCallback.Controls.invocationRecovery`.

## Section identities

The names are unique. The following entries give each section and the UTF-8 byte offset of each name. The local notation for the instantiated graph and proof tactics introduce no declaration.

File: iface@447, cbdom@638, D10@992, incoming_of@1091, sig_eq@1194, callfree@1290, conts@1525, passing_eqb@1831, formals_eqb@1971, formals_eqb_spec@2122, owned_eqb@2649, owned_eqb_spec@2741, inst_node@3192, inst@3573.

Sim: plain_fn@4160, plain_e@4331, plain_arg@4538, callee_ok@4619, rsink@4826, rtop@5213, rphase@5645, R@6115, push_rel@6226, eff_rel@6725, R_free@7807, eff_refl@7968, free_same@8278, free_conts@8598, deliver_rel@9251, plain_call@10132, plain_lookup@10249, plain_top@10621, compute_rel@11259, gather_rel@12689, inputs_sig@13887, lifted@14058, lift_push@14135, lift@17300.

Inst: inst_fun@19113, inst_rec@19361, cbrow@19570, fcb@20858, lends_plain@21198, forward_plain@21303, node_conts@21574, at_rel@22570.

## Declaration map

### `Core0.GraphCallback` (46)

```text
Core0.GraphCallback.iface -> Core0.GraphCallback.Iface
Core0.GraphCallback.cbdom -> Core0.GraphCallback.cbdom
Core0.GraphCallback.D10 -> Core0.GraphCallback.D10
Core0.GraphCallback.incoming_of -> Core0.GraphCallback.incomingOf
Core0.GraphCallback.sig_eq -> Core0.GraphCallback.sigEq
Core0.GraphCallback.callfree -> Core0.GraphCallback.callfree
Core0.GraphCallback.conts -> Core0.GraphCallback.conts
Core0.GraphCallback.passing_eqb -> Core0.GraphCallback.passingEqb
Core0.GraphCallback.formals_eqb -> Core0.GraphCallback.formalsEqb
Core0.GraphCallback.formals_eqb_spec -> Core0.GraphCallback.formalsEqbSpec
Core0.GraphCallback.owned_eqb -> Core0.GraphCallback.ownedEqb
Core0.GraphCallback.owned_eqb_spec -> Core0.GraphCallback.ownedEqbSpec
Core0.GraphCallback.inst_node -> Core0.GraphCallback.instNode
Core0.GraphCallback.inst -> Core0.GraphCallback.inst
Core0.GraphCallback.plain_fn -> Core0.GraphCallback.plainFn
Core0.GraphCallback.plain_e -> Core0.GraphCallback.plainE
Core0.GraphCallback.plain_arg -> Core0.GraphCallback.plainArg
Core0.GraphCallback.callee_ok -> Core0.GraphCallback.calleeOk
Core0.GraphCallback.rsink -> Core0.GraphCallback.RSink
  constructors: SCarry=sCarry SArg=sArg SPub=sPub
Core0.GraphCallback.rtop -> Core0.GraphCallback.rtop
Core0.GraphCallback.rphase -> Core0.GraphCallback.RPhase
  constructors: PCompute=pCompute PDeliver=pDeliver PGather=pGather PFree=pFree
Core0.GraphCallback.R -> Core0.GraphCallback.R
Core0.GraphCallback.push_rel -> Core0.GraphCallback.pushRel
Core0.GraphCallback.eff_rel -> Core0.GraphCallback.effRel
Core0.GraphCallback.R_free -> Core0.GraphCallback.rFree
Core0.GraphCallback.eff_refl -> Core0.GraphCallback.effRefl
Core0.GraphCallback.free_same -> Core0.GraphCallback.freeSame
Core0.GraphCallback.free_conts -> Core0.GraphCallback.freeConts
Core0.GraphCallback.deliver_rel -> Core0.GraphCallback.deliverRel
Core0.GraphCallback.plain_call -> Core0.GraphCallback.plainCall
Core0.GraphCallback.plain_lookup -> Core0.GraphCallback.plainLookup
Core0.GraphCallback.plain_top -> Core0.GraphCallback.plainTop
Core0.GraphCallback.compute_rel -> Core0.GraphCallback.computeRel
Core0.GraphCallback.gather_rel -> Core0.GraphCallback.gatherRel
Core0.GraphCallback.inputs_sig -> Core0.GraphCallback.inputsSig
Core0.GraphCallback.lifted -> Core0.GraphCallback.lifted
Core0.GraphCallback.lift_push -> Core0.GraphCallback.liftPush
Core0.GraphCallback.lift -> Core0.GraphCallback.lift
Core0.GraphCallback.inst_fun -> Core0.GraphCallback.instFun
Core0.GraphCallback.inst_rec -> Core0.GraphCallback.instRec
Core0.GraphCallback.cbrow -> Core0.GraphCallback.cbrow
Core0.GraphCallback.fcb -> Core0.GraphCallback.fcb
Core0.GraphCallback.lends_plain -> Core0.GraphCallback.lendsPlain
Core0.GraphCallback.forward_plain -> Core0.GraphCallback.forwardPlain
Core0.GraphCallback.node_conts -> Core0.GraphCallback.nodeConts
Core0.GraphCallback.at_rel -> Core0.GraphCallback.atRel
```
