import Pilot.BackfillCore2
import Pilot.BackfillCore1Typing

/- `formal/theories/Core2Typing.v`. -/

set_option autoImplicit false

namespace Core2
open Pilot.Ownership Pilot.Memory
open Core0 (Expr Facts forgets intTy Matches)
open Core1 (Passing Formals Grant Layout loanMode validOrigin mainLayout localPlace lendGrant
  readyAt paramFact scopeBounded selector)

def entryFacts (d : Definition) : Facts :=
  d.parameters.map paramFact ++ d.locals.map (mark false)

def atomType (I : Layout) (C : Scope) (P F : Facts) (e : Expr) (t : Ty) (G : Facts) : Prop :=
  atomAllowed I C e = true ∧ Core1.AtomType I C.granted P F e t G

def writeType (I : Layout) (C : Scope) (P F : Facts) (a : access) (t : Ty) (G : Facts) : Prop :=
  (∃ p via, authorize I C .Change a = some (p,via)) ∧ Core1.WriteType I C.granted P F a t G

/- The caller proves this at reservation and again at activation. The
   callee sees its new grants but all enclosing pending protections remain. -/
def inputsOk (P : Facts) (C : Scope) (d : Definition) (gs : List (Option Grant)) : Prop :=
  scopeBounded P.length (calleeScope C gs).granted ∧
  (∀ guard ∈ C.pending, guard.2.1 < P.length) ∧
  ∀ n pm t m, d.parameters[n]? = some (pm,t) → loanMode pm = some m →
    ∃ g via, gs[n]? = some (some g) ∧ g.grantMode = m ∧
      authorize (calleeLayout P.length d) (calleeScope C gs)
        (borrow_intent m) (.Via n []) = some (g.target,via) ∧ readyAt P g.target t

inductive CallPlan (I : Layout) (C : Scope) (P F : Facts) (d : Definition)
    (args : List Argument) : loans → List (Option Grant) → Prop
  | reserved {L gs} :
      reserve I C true [] d.parameters args = some (L,gs) → inputsOk (P++F) C d gs →
      CallPlan I C P F d args L gs

/- The source has `C` and `P` as parameters and recurses at `protect C L`.
   Lean parameters are uniform, so they are indices here. -/
mutual
  inductive ExprType (T : Table) (I : Layout) :
      Scope → Facts → Facts → Expression → Ty → Facts → Prop
    | atom {C P F e t G} : atomType I C P F e t G → ExprType T I C P F (.atom e) t G
    | callOwned {C P F f args d t G L gs} :
        T[f]? = some d → d.returns = .owned t →
        CallPlan I C P F d args L gs →
        ArgumentsType T I (protect C L) P F d.parameters args G →
        inputsOk (P++G) C d gs → ExprType T I C P F (.call f args) t G

  inductive ArgumentsType (T : Table) (I : Layout) :
      Scope → Facts → Facts → Formals → List Argument → Facts → Prop
    | nil {C P F} : ArgumentsType T I C P F [] [] F
    | lend {C P F pm t a m ps args G} :
        loanMode pm = some m → ArgumentsType T I C P F ps args G →
        ArgumentsType T I C P F ((pm,t) :: ps) (.lend a :: args) G
    | takeExpr {C P F t a e ps args G H} :
        ownedArgument a = some e → ExprType T I C P F e t G →
        ArgumentsType T I C P G ps args H →
        ArgumentsType T I C P F ((.byTake,t) :: ps) (a :: args) H
end

/- The source premise of `OwnRefReturn_ref_call` is
   `∀ n fs, selector .. → ∃ D, returnScope .. = some D ∧ StmtType .. D ..`.
   Lean rejects that nesting, so `refCall` states the same premise in two
   parts. `Core1.refCallPremise` proves the two forms equivalent. -/
inductive StmtType (T : Table) (I : Layout) :
    Scope → Facts → Facts → Statement → Facts → Prop
  | skip {C P F} : StmtType T I C P F .skip F
  | eval {C P F e t G} :
      ExprType T I C P F e t G → StmtType T I C P F (.eval e) G
  | assign {C P F a e t G H} :
      ExprType T I C P F e t G → writeType I C P G a t H →
      StmtType T I C P F (.assign a e) H
  | seq {C P F a G b H} :
      StmtType T I C P F a G → StmtType T I C P G b H → StmtType T I C P F (.seq a b) H
  | branch {C P F e G y n Y N H} :
      ExprType T I C P F e intTy G →
      StmtType T I C P G y Y → StmtType T I C P G n N →
      forgets Y H → forgets N H → StmtType T I C P F (.branch e y n) H
  | loop {C P F e G b B} :
      ExprType T I C P F e intTy G → StmtType T I C P G b B → forgets B F →
      StmtType T I C P F (.loop e b) G
  | borrow {C P F m a s p via G} :
      authorize I C (borrow_intent m) a = some (p,via) → Core0.available (P++F) p →
      StmtType T I (extend C (lendGrant m p via)) P F s G →
      StmtType T I C P F (.borrow m a s) G
  | refCall {C P F f args s d m t o G L gs H} :
      T[f]? = some d → d.returns = .view m t o →
      CallPlan I C P F d args L gs →
      ArgumentsType T I (protect C L) P F d.parameters args G →
      inputsOk (P++G) C d gs →
      (∀ n fs, selector d.parameters m t o n fs →
        (returnScope C gs d.parameters m o n fs).isSome = true) →
      (∀ n fs D, selector d.parameters m t o n fs →
        returnScope C gs d.parameters m o n fs = some D → StmtType T I D P G s H) →
      StmtType T I C P F (.refCall f args s) H

/-- `OwnRefReturn_ref_call` with its premise exactly as stated in the source. -/
theorem StmtType.refCallSource {T : Table} {I : Layout} {C P F f args s d m t o G L gs H}
    (found : T[f]? = some d) (sig : d.returns = .view m t o)
    (plan : CallPlan I C P F d args L gs)
    (arguments : ArgumentsType T I (protect C L) P F d.parameters args G)
    (inputs : inputsOk (P++G) C d gs)
    (bodies : ∀ n fs, selector d.parameters m t o n fs →
      ∃ D, returnScope C gs d.parameters m o n fs = some D ∧ StmtType T I D P G s H) :
    StmtType T I C P F (.refCall f args s) H :=
  have split := (Core1.refCallPremise (selector d.parameters m t o)
    (fun n fs => returnScope C gs d.parameters m o n fs)
    (fun D => StmtType T I D P G s H)).mp bodies
  .refCall found sig plan arguments inputs split.1 split.2

/- Tail positions only. A returned selector uses the parameter namespace,
   not a lexical local; the result shape is checked at its selected path. -/
inductive TailType (T : Table) (I : Layout) (C : Scope) (P : Facts) :
    Facts → Definition → Tail → Prop
  | returnOwned {F d e t G} :
      d.returns = .owned t → ExprType T I C P F e t G →
      TailType T I C P F d (.returnOwned e)
  | origin {F d m t o n fs} :
      d.returns = .view m t o → selector d.parameters m t o n fs →
      TailType T I C P F d (.returnView (.Via n fs))
  | tailIf {F d e G y n} :
      ExprType T I C P F e intTy G → TailType T I C P G d y → TailType T I C P G d n →
      TailType T I C P F d (.returnIf e y n)

def baseOk : Layout → Facts → Prop := Core1.baseOk

def functionType (T : Table) (d : Definition) : Prop :=
  validOrigin d.parameters d.returns ∧
  ∀ P C gs, inputsOk P C d gs →
    let I := calleeLayout P.length d
    let D := calleeScope C gs
    ∃ H, StmtType T I D P (entryFacts d) d.body H ∧ TailType T I D P H d d.final

def tableType (T : Table) : Prop := ∀ d ∈ T, functionType T d

inductive KontType (T : Table) (I : Layout) (P : Facts) :
    Scope → Facts → Kont → Option Definition → Prop
  | stop {F} : KontType T I P emptyScope F .stop none
  | next {C F s G k r} :
      StmtType T I C P F s G → KontType T I P C G k r → KontType T I P C F (.next s k) r
  | scope {C D F k r} :
      KontType T I P C F k r → KontType T I P D F (.endScope C k) r
  | body {C F d z} :
      TailType T I C P F d z → KontType T I P C F (.endBody z) (some d)
  | forget {C F G k r} :
      forgets F G → KontType T I P C G k r → KontType T I P C F k r

/- Collected values match precisely the prefix of completed parameters. -/
def assembled (d : Definition) (slots : Store) (remaining : Formals) : Prop :=
  ∃ done, d.parameters = done ++ remaining ∧ Matches (done.map paramFact) slots

mutual
  inductive ConsumerType (T : Table) (I : Layout) (P : Facts) :
      Scope → Facts → Ty → Consumer → Option Definition → Prop
    | discard {C F t k r} : KontType T I P C F k r → ConsumerType T I P C F t (.discard k) r
    | place {C F a t G k r} :
        writeType I C P F a t G → KontType T I P C G k r →
        ConsumerType T I P C F t (.toPlace a k) r
    | choose {C F y n Y N H k r} :
        StmtType T I C P F y Y → StmtType T I C P F n N → forgets Y H → forgets N H →
        KontType T I P C H k r → ConsumerType T I P C F intTy (.choose y n k) r
    | repeatLoop {C F e G b B k r} :
        ExprType T I C P F e intTy G → StmtType T I C P G b B → forgets B F →
        KontType T I P C G k r → ConsumerType T I P C G intTy (.repeatLoop e b k) r
    | toCaller {C F d t} : d.returns = .owned t → ConsumerType T I P C F t .toCaller (some d)
    | chooseReturn {C F d y n} :
        TailType T I C P F d y → TailType T I C P F d n →
        ConsumerType T I P C F intTy (.chooseReturn y n) (some d)
    | takeResult {C F t d ps args slots gs outer dst G r} :
        d ∈ T → assembled d slots ((.byTake,t) :: ps) →
        ArgumentsType T I C P F ps args G → inputsOk (P++G) outer d gs →
        RequestType T I P outer G d gs dst r →
        ConsumerType T I P C F t (.toArgument d ps args slots gs outer dst) r

  inductive RequestType (T : Table) (I : Layout) (P : Facts) :
      Scope → Facts → Definition → List (Option Grant) → Request → Option Definition → Prop
    | ownedDestination {C F d gs u t r} :
        d.returns = .owned t → ConsumerType T I P C F t u r →
        RequestType T I P C F d gs (.wantValue u) r
    | viewDestination {C F d gs s k m t o G r} :
        d.returns = .view m t o →
        (∀ n fs, selector d.parameters m t o n fs → ∃ D,
          returnScope C gs d.parameters m o n fs = some D ∧ StmtType T I D P F s G) →
        KontType T I P C G k r → RequestType T I P C F d gs (.wantView s k) r
end

inductive ControlType (T : Table) (I : Layout) (C : Scope) (P F : Facts) :
    Control → Option Definition → Prop
  | run {s G k r} :
      StmtType T I C P F s G → KontType T I P C G k r → ControlType T I C P F (.run s k) r
  | compute {e u t G r} :
      ExprType T I C P F e t G → ConsumerType T I P C G t u r →
      ControlType T I C P F (.compute e u) r
  | deliver {v u r} :
      ConsumerType T I P C F (shape v) u r → ControlType T I C P F (.deliver v u) r
  | finish {d z} : TailType T I C P F d z → ControlType T I C P F (.finish z) (some d)
  | activate {d slots ps args gs outer dst G r} :
      d ∈ T → assembled d slots ps →
      ArgumentsType T I C P F ps args G → inputsOk (P++G) outer d gs →
      RequestType T I P outer G d gs dst r →
      ControlType T I C P F (.arguments d ps args slots gs outer dst) r

/- Suspended facts remain a prefix. Only full, shape-preserving writes
   through mut grants affect that prefix while the callee runs. -/
inductive StackType (T : Table) : Facts → Option Definition → List Frame → Prop
  | bottom : StackType T [] none []
  | saveValue {I C P F d t u r stack} :
      baseOk I P → StackType T P r stack → d.returns = .owned t →
      ConsumerType T I P C F t u r →
      StackType T (P++F) (some d) (⟨I, C, .value u⟩ :: stack)
  | saveView {I C P F d m t o gs s G k r stack} :
      baseOk I P → StackType T P r stack → d.returns = .view m t o →
      inputsOk (P++F) C d gs →
      (∀ n fs, selector d.parameters m t o n fs →
        ∃ D, returnScope C gs d.parameters m o n fs = some D ∧ StmtType T I D P F s G) →
      KontType T I P C G k r →
      StackType T (P++F) (some d) (⟨I, C, .view d gs s k⟩ :: stack)

def wellTyped : Config → Prop
  | .running T M J C c stack =>
    tableType T ∧ ∃ P F r,
      baseOk J P ∧ Matches (P++F) M ∧ ControlType T J C P F c r ∧ StackType T P r stack

def programType (p : Program) (F : Facts) : Prop :=
  tableType p.functions ∧
  ∃ G, StmtType p.functions mainLayout emptyScope [] F p.main G

end Core2
