import Pilot.BackfillGraphCheckMain

set_option autoImplicit false

namespace Core0.GraphCheck.Statements
open Pilot.Memory Pilot.Ownership CallGraph Modular
open Core1 (Layout Grant localPlace permit loanMode)
open Core2 (Definition Scope calleeLayout calleeScope inputsOk authorize)

example : ∀ a : Pilot.Memory.Fact, readyTreeB a = true ↔ ready a := readyTreeBSpec
example : ∀ (I : Layout) (C : Scope) (P F : Facts) (e : Expr) (t : Ty) (G : Facts),
    atomInfer I C P F e = some (t,G) → Core2.atomType I C P F e t G := atomInferSound
example : ∀ (I : Layout) (C : Scope) (P F : Facts) (a : access) (t : Ty) (G : Facts),
    writeInfer I C P F a t = some G → Core2.writeType I C P F a t G := writeInferSound
universe u in
example : ∀ {F : Type → Type u} (t : Tree F) xs ys,
    getFields (xs ++ ys) t =
      (match getFields xs t with | some b => getFields ys b | none => none) := getFieldsApp
example : ∀ a fs u, ready a → getFields fs (shape a) = some u →
    ∃ b, getFields fs a = some b ∧ ready b ∧ shape b = u := readyField
example : ∀ (L : List Grant) skip n b,
    (∀ g ∈ L, ∀ guard ∈ g.footprint, guard.2.1 < b) →
    ∀ guard ∈ Core1.exclusions L skip n, guard.2.1 < b := exclusionsBounded
example : ∀ (P : Facts) c d gs i q, inputsOk P c d gs →
    permit (calleeScope c gs).granted i (localPlace (calleeLayout P.length d) q) [] = true ∧
    clear_of i (localPlace (calleeLayout P.length d) q) (calleeScope c gs).pending = true := localPermit
example : ∀ (P : Facts) c d gs i q, inputsOk P c d gs →
    Core1.localUsable (calleeLayout P.length d) i q = true →
    authorize (calleeLayout P.length d) (calleeScope c gs) i (.Owner q) =
      some (localPlace (calleeLayout P.length d) q, []) := localAccess
example : ∀ p L, clear_of .Change p L = true → clear_of .Read p L = true := clearRead
example : ∀ I C a r, authorize I C .Change a = some r → authorize I C .Read a = some r := readFromChange
example : ∀ (P : Facts) c (d : Definition) gs n fs pm t m u,
    inputsOk P c d gs → d.parameters[n]? = some (pm,t) → loanMode pm = some m →
    getFields fs t = some u → ∃ p via b,
    authorize (calleeLayout P.length d) (calleeScope c gs) (borrow_intent m) (.Via n fs) = some (p,via) ∧
    ∀ G, get (P ++ G) p = some b ∧ ready b ∧ shape b = u := paramAccess
example : ∀ (P : Facts) c d gs G e t H, inputsOk P c d gs → symAtom d G e = some (t,H) →
    Core2.atomType (calleeLayout P.length d) (calleeScope c gs) P G e t H := symAtomSound
example : ∀ (P : Facts) c d gs G a t H, inputsOk P c d gs → symWrite d G a t = some H →
    Core2.writeType (calleeLayout P.length d) (calleeScope c gs) P G a t H := symWriteSound

example : ∀ a b, factEqB a b = true → a = b := factEqBSpec
example : ∀ F G, factsEqB F G = true → F = G := factsEqBSpec
theorem factEqBReflexive (a : Fact) : factEqB a a = true := by
  induction a <;> simp_all [factEqB]
example : ∀ a b, factEqB a b = true ↔ a = b := by
  intro a b
  constructor
  · exact factEqBSpec a b
  · intro h
    cases h
    exact factEqBReflexive a
example : ∀ F G, factsEqB F G = true ↔ F = G := by
  intro F G
  constructor
  · exact factsEqBSpec F G
  · intro h
    cases h
    induction F with
    | nil => rfl
    | cons a F ih => simp [factsEqB, factEqBReflexive, ih]
example : factEqB (.record (.unit true) (.record (.int true) (.unit false)))
    (.record (.unit true) (.record (.int true) (.unit false))) = true := rfl
example : factEqB (.record (.unit true) (.int true)) (.record (.unit true) (.int false)) = false := rfl
example : factsEqB [.record (.unit true) (.int true), .unit false]
    [.record (.unit true) (.int true), .unit false] = true := rfl
example : factsEqB [.record (.unit true) (.int true)]
    [.record (.unit true) (.int false)] = false := rfl
example : factsEqB [.unit true] [] = false := rfl
example : present [(7,[.record (.unit true) (.int true)]), (8,[.unit false])]
    7 [.record (.unit true) (.int true)] = true := rfl
example : present [(7,[.record (.unit true) (.int true)]), (8,[.unit false])]
    7 [.record (.unit true) (.int false)] = false := rfl
example : sinkOk (mainD intTy) [] (.store (.Via 0 []) 1) intTy [] = false := rfl
example : sinkOk (mainD intTy) [] .leave intTy [] = false := rfl
example : sinkOk (mainD intTy) [] (.bindView 1) intTy [] = false := rfl
example : nodeOk ⟨[], fun _ => some (.eval (.call 0 []) .give), fun _ => none⟩
    (mainD intTy) [] (0,[]) = false := rfl
example : ∀ rows q G, present rows q G = true → (q,G) ∈ rows := presentIn
example : ∀ d rows k t G, sinkOk d rows k t G = true → publicSink k = true := sinkPublic
example : ∀ (g : Program) d rows (P : Facts) c gs (s : Saved) tail,
    inputsOk P c d gs → s.signature = d → rows.all (nodeOk g d rows) = true →
    ∀ D, stable g D impossible (ResultAt P s tail) (LocalInv d rows P c gs s tail) := localStable
example : ∀ g d pc rows D, validateFn g d pc rows = true → functionOk g D d pc := validatedFunction
example : ∀ t, inputsOk [] Core2.emptyScope (mainD t) [] := mainInputs
example : ∀ g t G (rows : List Row), rows.all (mainNodeOk g t G rows) = true →
    ∀ D, stable g D (fun v F => shape v = t ∧ F = G) root (MainInv t G rows) := mainStable
universe u v in
example : ∀ {A : Type u} {B : Type v} (xs : List A) (ys : List B) x, x ∈ xs → xs.length = ys.length →
    ∃ y, (x,y) ∈ xs.zip ys := inCombineLeft
example : ∀ g evidence pc F rows t G, validate g evidence pc F rows t G = true →
    certified g (fun v H => shape v = t ∧ H = G) pc F := validatedCertified

-- Check the executable boundary as well as the implications above.
example (g : Program) (ev : List (List Row)) (pc : Nat) (F : Facts) (rs : List Row) (t : Ty) (G : Facts) :
    validate g ev pc F rs t G = (ev.length == g.functions.length &&
      (g.functions.zip ev).all (fun p => validateFn g p.1.1 p.1.2 p.2) &&
      present rs pc F && rs.all (mainNodeOk g t G rs)) := rfl
example (g : Program) (d : Definition) (pc : Nat) (rs : List Row) :
    validateFn g d pc rs = (present rs pc (Core2.entryFacts d) && rs.all (nodeOk g d rs)) := rfl
example (t : Ty) (G : Facts) (rs : List Row) (u : Ty) (H : Facts) :
    mainSinkOk t G rs .give u H = (shapeEq u t && factsEqB H G) := rfl
example (d : Definition) (rs : List Row) (y n : Nat) (u : Ty) (H : Facts) :
    sinkOk d rs (.test y n) u H = (shapeEq u intTy && present rs y H && present rs n H) := rfl
example : atomInfer Core1.mainLayout Core2.emptyScope [] [.int true] (.move (0,[])) =
    some (intTy,[.int false]) := rfl
example : writeInfer Core1.mainLayout Core2.emptyScope [] [.int false] (.Owner (0,[])) intTy =
    some [.int true] := rfl
example : atomInfer Core1.mainLayout (Core2.protect Core2.emptyScope [(.Shared,(0,[]))])
    [] [.int true] (.move (0,[])) = none := rfl
example : symAtom (CallCases.descriptor [(.byBorrow,.record (.unit ()) intTy)] (.owned intTy)) []
    (.copyInt (.Via 0 [.Snd])) = some (intTy,[]) := rfl

open Controls
example : validate graph [fnRows] 0 [.int false] mainRows intTy [.int false] = true := accepted
example : certified graph (fun v F => shape v = intTy ∧ F = [.int false]) 0 [.int false] := certifiedGraph
example : CallCases.run graph CallCases.never [emptyCells intTy] =
    some (.done (.int 5) [emptyCells intTy] []) := runs
example : validate ⟨[(bump,4)], fun pc =>
    (Node.eval (.atom (.copyInt (.Owner x))) (.store (.Owner x) 1) :: nodes.drop 1)[pc]?,
    fun _ => none⟩ [fnRows] 0 [.int false] mainRows intTy [.int false] = false := readBeforeWrite
example : validate ⟨[(CallCases.descriptor [(.byBorrow,intTy)] (.owned intTy),4)],
    fun pc => nodes[pc]?, fun _ => none⟩ [fnRows] 0 [.int false] mainRows intTy [.int false] = false := sharedWrite
example : validate graph [fnRows,fnRows] 0 [.int false] mainRows intTy [.int false] = false := rfl
example : validate graph [] 0 [.int false] mainRows intTy [.int false] = false := missingTable
example : validate graph [fnRows] 0 [.int false] mainRows intTy [.int true] = false := wrongFinalFacts
example : validate graph [fnRows] 0 [.int false] mainRows (.unit ()) [.int false] = false := wrongResultShape

end Core0.GraphCheck.Statements
