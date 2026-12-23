import Pilot.BackfillCore1

/- `formal/theories/Core1Typing.v`. -/

set_option autoImplicit false

namespace Core1
open Pilot.Ownership Pilot.Memory
open Core0 (Expr Facts ready forgets intTy Matches)

def readyAt (F : Facts) (p : place) (t : Ty) : Prop :=
  ∃ a, get F p = some a ∧ ready a ∧ shape a = t

def baseOk (I : Layout) (P : Facts) : Prop := I.bottom = P.length

def paramFact : Passing × Ty → Fact
  | (p,t) => mark (match p with | .byTake => true | _ => false) t

def entryFacts (d : Definition) : Facts :=
  d.parameters.map paramFact ++ d.locals.map (mark false)

inductive AtomType (I : Layout) (C : Scope) (P : Facts) :
    Facts → Expr → Ty → Facts → Prop
  | literal {F v} : AtomType I C P F (.lit v) (shape v) F
  | copy {F a p via} :
      authorize I C .Read a = some (p,via) → get (P++F) p = some (.int true) →
      AtomType I C P F (.copyInt a) intTy F
  | move {F p old G} :
      ownerMoveOk I C p = true → get F p = some old → ready old →
      put F p (mark false (shape old)) = some G →
      AtomType I C P F (.move p) (shape old) G

inductive WriteType (I : Layout) (C : Scope) (P : Facts) :
    Facts → access → Ty → Facts → Prop
  | owner {F q p via old t G} :
      authorize I C .Change (.Owner q) = some (p,via) →
      get F q = some old → shape old = t → put F q (mark true t) = some G →
      WriteType I C P F (.Owner q) t G
  | via {F n fs p via t} :
      authorize I C .Change (.Via n fs) = some (p,via) → readyAt (P++F) p t →
      WriteType I C P F (.Via n fs) t F

inductive ArgumentType (I : Layout) (C : Scope) (P : Facts) :
    loans → Facts → Passing × Ty → Argument → loans → Facts → Option Grant → Prop
  | takeLiteral {seen F v} :
      ArgumentType I C P seen F (.byTake, shape v) (.takeLiteral v) seen F none
  | takeMove {seen F p t G} :
      clear_of .Change (localPlace I p) seen = true → AtomType I C P F (.move p) t G →
      ArgumentType I C P seen F (.byTake, t) (.takeMove p)
        ((.Exclusive, localPlace I p) :: seen) G none
  | lend {seen F pm t a m p via} :
      loanMode pm = some m → authorize I C (borrow_intent m) a = some (p,via) →
      clear_of (borrow_intent m) p seen = true → readyAt (P++F) p t →
      ArgumentType I C P seen F (pm,t) (.lend a) ((m,p) :: seen) F (some (lendGrant m p via))

inductive ArgumentsType (I : Layout) (C : Scope) (P : Facts) :
    loans → Facts → Formals → List Argument → Facts → List (Option Grant) → Prop
  | nil {seen F} : ArgumentsType I C P seen F [] [] F []
  | cons {seen F p a seen' G g ps args H gs} :
      ArgumentType I C P seen F p a seen' G g →
      ArgumentsType I C P seen' G ps args H gs →
      ArgumentsType I C P seen F (p :: ps) (a :: args) H (g :: gs)

/- Interface of a function body: instantiated entry addresses and their
   shapes/permissions. The caller checks this on the final argument state.
   All entry locks are below the fresh callee segment. No premise about
   evaluating a call or about its eventual return. -/
def scopeBounded (bound : Nat) (C : Scope) : Prop :=
  ∀ g ∈ C.active, ∀ guard ∈ g.footprint, guard.2.1 < bound

def inputsOk (P : Facts) (C : Scope) (d : Definition) (gs : List (Option Grant)) : Prop :=
  scopeBounded P.length (calleeScope C gs) ∧
  ∀ n pm t m, d.parameters[n]? = some (pm,t) → loanMode pm = some m →
    ∃ g via, gs[n]? = some (some g) ∧ g.grantMode = m ∧
      authorize (calleeLayout P.length d) (calleeScope C gs)
        (borrow_intent m) (.Via n []) = some (g.target,via) ∧ readyAt P g.target t

def selector (ps : Formals) (m : mode) (t : Ty) (o : Origins) (n : Nat) (fs : path) : Prop :=
  n ∈ originIndices ps o ∧
  ∃ pm input source, ps[n]? = some (pm,input) ∧ loanMode pm = some source ∧
    viewMode m source ∧ getFields fs input = some t

inductive ExprType (T : Table) (I : Layout) (C : Scope) (P : Facts) :
    Facts → Expression → Ty → Facts → Prop
  | atom {F e t G} : AtomType I C P F e t G → ExprType T I C P F (.atom e) t G
  | callOwned {F f args d t G gs} :
      T[f]? = some d → d.returns = .owned t →
      ArgumentsType I C P [] F d.parameters args G gs → inputsOk (P++G) C d gs →
      ExprType T I C P F (.call f args) t G

/- The source premise of `OwnRefReturn_ref_call` is
   `∀ n fs, selector .. → ∃ D, returnScope .. = some D ∧ StmtType .. D ..`.
   Lean rejects that nesting, so `refCall` states the same premise in two
   parts. `refCallPremise` proves the two forms equivalent. -/
inductive StmtType (T : Table) (I : Layout) :
    Scope → Facts → Facts → Statement → Facts → Prop
  | skip {C P F} : StmtType T I C P F .skip F
  | eval {C P F e t G} :
      ExprType T I C P F e t G → StmtType T I C P F (.eval e) G
  | assign {C P F a e t G H} :
      ExprType T I C P F e t G → WriteType I C P G a t H →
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
  | refCall {C P F f args s d m t o G gs H} :
      T[f]? = some d → d.returns = .view m t o →
      ArgumentsType I C P [] F d.parameters args G gs → inputsOk (P++G) C d gs →
      (∀ n fs, selector d.parameters m t o n fs →
        (returnScope C gs d.parameters m o n fs).isSome = true) →
      (∀ n fs D, selector d.parameters m t o n fs →
        returnScope C gs d.parameters m o n fs = some D → StmtType T I D P G s H) →
      StmtType T I C P F (.refCall f args s) H

universe u in
theorem refCallPremise {α : Type u} (S : Nat → path → Prop) (scope : Nat → path → Option α)
    (Q : α → Prop) :
    (∀ n fs, S n fs → ∃ D, scope n fs = some D ∧ Q D) ↔
    (∀ n fs, S n fs → (scope n fs).isSome = true) ∧
      (∀ n fs D, S n fs → scope n fs = some D → Q D) := by
  constructor
  · intro source
    constructor
    · intro n fs sel
      obtain ⟨D, found, _⟩ := source n fs sel
      simp [found]
    · intro n fs D sel found
      obtain ⟨D', found', typed⟩ := source n fs sel
      rw [found] at found'
      cases found'
      exact typed
  · intro ⟨present, typed⟩ n fs sel
    cases found : scope n fs with
    | none => have := present n fs sel; simp [found] at this
    | some D => exact ⟨D, rfl, typed n fs D sel found⟩

/-- `OwnRefReturn_ref_call` with its premise exactly as stated in the source. -/
theorem StmtType.refCallSource {T : Table} {I : Layout} {C P F f args s d m t o G gs H}
    (found : T[f]? = some d) (sig : d.returns = .view m t o)
    (arguments : ArgumentsType I C P [] F d.parameters args G gs)
    (inputs : inputsOk (P++G) C d gs)
    (bodies : ∀ n fs, selector d.parameters m t o n fs →
      ∃ D, returnScope C gs d.parameters m o n fs = some D ∧ StmtType T I D P G s H) :
    StmtType T I C P F (.refCall f args s) H :=
  have split := (refCallPremise (selector d.parameters m t o)
    (fun n fs => returnScope C gs d.parameters m o n fs)
    (fun D => StmtType T I D P G s H)).mp bodies
  .refCall found sig arguments inputs split.1 split.2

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

inductive ConsumerType (T : Table) (I : Layout) (C : Scope) (P : Facts) :
    Facts → Ty → Consumer → Option Definition → Prop
  | discard {F t k r} : KontType T I P C F k r → ConsumerType T I C P F t (.discard k) r
  | place {F a t G k r} :
      WriteType I C P F a t G → KontType T I P C G k r →
      ConsumerType T I C P F t (.toPlace a k) r
  | choose {F y n Y N H k r} :
      StmtType T I C P F y Y → StmtType T I C P F n N → forgets Y H → forgets N H →
      KontType T I P C H k r → ConsumerType T I C P F intTy (.choose y n k) r
  | repeatLoop {F e G b B k r} :
      ExprType T I C P F e intTy G → StmtType T I C P G b B → forgets B F →
      KontType T I P C G k r → ConsumerType T I C P G intTy (.repeatLoop e b k) r
  | toCaller {F d t} : d.returns = .owned t → ConsumerType T I C P F t .toCaller (some d)
  | chooseReturn {F d y n} :
      TailType T I C P F d y → TailType T I C P F d n →
      ConsumerType T I C P F intTy (.chooseReturn y n) (some d)

inductive ControlType (T : Table) (I : Layout) (C : Scope) (P F : Facts) :
    Control → Option Definition → Prop
  | run {s G k r} :
      StmtType T I C P F s G → KontType T I P C G k r → ControlType T I C P F (.run s k) r
  | compute {e u t G r} :
      ExprType T I C P F e t G → ConsumerType T I C P G t u r →
      ControlType T I C P F (.compute e u) r
  | deliver {v u r} :
      ConsumerType T I C P F (shape v) u r → ControlType T I C P F (.deliver v u) r
  | finish {d z} : TailType T I C P F d z → ControlType T I C P F (.finish z) (some d)

/- Suspended facts remain a prefix. Only full, shape-preserving writes
   through mut grants affect that prefix while the callee runs. -/
inductive StackType (T : Table) : Facts → Option Definition → List Frame → Prop
  | bottom : StackType T [] none []
  | saveValue {I C P F d t u r stack} :
      baseOk I P → StackType T P r stack → d.returns = .owned t →
      ConsumerType T I C P F t u r →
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

end Core1
