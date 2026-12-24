# Loops and Modular (#268)

Base `651f78937756ae98d1a56e7e1a6d632ed6378909`. Lean `4.10.0`.

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/Loops.v` | `144ec5c30d57d9de975f021c6e088e74c6c478aa` | `e26c3723351fb16cef4b1c9a7558f951564fde9a71cd425fadc4c2038cc29630` |
| `formal/theories/Modular.v` | `78bd990a6bc2db44336ba21788d29f04eae44605` | `69991c42a928d998030496da11b7116aebb01a98894c9b8fea67bfb11999c5ce` |

## Declaration map

### `Core0.Loops` (8)

```text
Core0.Loops.leg -> Core0.Loops.leg
Core0.Loops.induction_at_cut -> Core0.Loops.inductionAtCut
Core0.Loops.d -> Core0.Loops.d
Core0.Loops.empty_call -> Core0.Loops.emptyCall
Core0.Loops.header -> Core0.Loops.header
Core0.Loops.invariant -> Core0.Loops.invariant
Core0.Loops.body -> Core0.Loops.body
Core0.Loops.loop_certificate -> Core0.Loops.loopCertificate
```

### `Core0.Modular` (23)

```text
Core0.Modular.pred -> Core0.Modular.Pred
Core0.Modular.spec -> Core0.Modular.Spec
Core0.Modular.domain -> Core0.Modular.Domain
Core0.Modular.any -> Core0.Modular.any
Core0.Modular.entry -> Core0.Modular.entry
Core0.Modular.result_at -> Core0.Modular.ResultAt
  constructors: ByValue=byValue ByView=byView ByScoped=byScoped
Core0.Modular.sub -> Core0.Modular.sub
Core0.Modular.root -> Core0.Modular.root
Core0.Modular.compatible -> Core0.Modular.compatible
Core0.Modular.route -> Core0.Modular.route
Core0.Modular.obligation -> Core0.Modular.obligation
Core0.Modular.stable -> Core0.Modular.stable
Core0.Modular.proves -> Core0.Modular.proves
Core0.Modular.impossible -> Core0.Modular.impossible
Core0.Modular.function_ok -> Core0.Modular.functionOk
Core0.Modular.library -> Core0.Modular.library
Core0.Modular.linked -> Core0.Modular.Linked
  constructors: Attach=attach
Core0.Modular.change_post -> Core0.Modular.changePost
Core0.Modular.link_closed -> Core0.Modular.linkClosed
Core0.Modular.link -> Core0.Modular.link
Core0.Modular.grow -> Core0.Modular.grow
Core0.Modular.segment -> Core0.Modular.segment
Core0.Modular.segments -> Core0.Modular.segments
```

## Proof scope

[Loops](Pilot/BackfillLoops.lean) uses [Modular](Pilot/BackfillModular.lean)
with the existing CallGraph decoder and CallCases program. The entry bound
is 16. At PC 6 the proof takes one step and allows 48 more before a cut or
exit. It splits on the integer test, so both the continue and break paths
must type check for arbitrary reads. No bound limits the number of iterations.
The caller uses a 24-step segment and accepts any integer with empty facts.
The four Rocq tactics expand into proof steps. [Contracts](Pilot/BackfillLoopsStatements.lean)
check both leg equations, induction, the fixture, the body and the certificate.

The [Modules map](BackfillModules.md) covers the shared `intForm` and `output` declarations and the recursive and view proofs.

Lean-only declarations `Core0.Loops.program`, `Core0.Loops.receivesAtLoopExit`
and `Core0.Loops.terminatingTrace` check the fixture separately from the certificate.

`port.py` maps the three members of `LoopsAssumptions.v` (blob
`4b3d79182ada6614501fe4fdbc35fb31fe239c19`, SHA-256
`d010a986bfc5394faf5da226d964492850f3c204f2c9ae933c132cea63258a2b`)
to required replay roots. The declaration pairs record a manual translation.
