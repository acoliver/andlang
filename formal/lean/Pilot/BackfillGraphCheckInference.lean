import Pilot.BackfillCore2Soundness
import Pilot.BackfillCapturePrefix

set_option autoImplicit false

namespace Core0.GraphCheck
open Pilot.Memory Pilot.Ownership
open Core1 (Grant Layout Passing localPlace localUsable loanMode permit exclusions ownerMoveOk)
open Core2 (Scope Definition authorize atomAllowed atomType writeType inputsOk calleeLayout calleeScope)
open CapturePrefix (shapeEqSpec)

def readyTreeB : Fact → Bool
  | .int b | .unit b => b
  | .record l r => readyTreeB l && readyTreeB r

theorem readyTreeBSpec (t : Fact) : readyTreeB t = true ↔ ready t := by
  induction t <;> simp_all [readyTreeB, ready]

def atomInfer (I : Layout) (C : Scope) (P F : Facts) (e : Expr) : Option (Ty × Facts) :=
  if atomAllowed I C e then
    match e with
    | .lit v => some (shape v,F)
    | .copyInt a =>
      match Core1.authorize I C.granted .Read a with
      | some (p,_) => match get (P ++ F) p with
        | some (.int true) => some (intTy,F)
        | _ => none
      | none => none
    | .move p =>
      match ownerMoveOk I C.granted p, get F p with
      | true, some old =>
        if readyTreeB old then
          match put F p (mark false (shape old)) with
          | some G => some (shape old,G)
          | none => none
        else none
      | _, _ => none
    | _ => none
  else none

theorem atomInferSound (I : Layout) (C : Scope) (P F : Facts) (e : Expr) (t : Ty) (G : Facts)
    (h : atomInfer I C P F e = some (t,G)) : atomType I C P F e t G := by
  unfold atomInfer at h
  split at h <;> try contradiction
  refine ⟨by assumption, ?_⟩
  cases e with
  | lit => cases h; exact .literal
  | copyInt a =>
    dsimp only at h
    split at h <;> try contradiction
    split at h <;> try contradiction
    cases h
    exact .copy (by assumption) (by assumption)
  | move p =>
    dsimp only at h
    split at h <;> try contradiction
    split at h <;> try contradiction
    split at h <;> try contradiction
    cases h
    exact .move (by assumption) (by assumption) ((readyTreeBSpec _).mp (by assumption)) (by assumption)
  | viewAsValue => contradiction

def writeInfer (I : Layout) (C : Scope) (P F : Facts) (a : access) (t : Ty) : Option Facts :=
  match authorize I C .Change a with
  | none => none
  | some _ =>
    match a with
    | .Owner q =>
      match Core1.authorize I C.granted .Change (.Owner q), get F q with
      | some _, some old => if shapeEq (shape old) t then put F q (mark true t) else none
      | _, _ => none
    | .Via n fs =>
      match Core1.authorize I C.granted .Change (.Via n fs) with
      | some (p,_) => match get (P ++ F) p with
        | some x => if readyTreeB x && shapeEq (shape x) t then some F else none
        | none => none
      | none => none

theorem writeInferSound (I : Layout) (C : Scope) (P F : Facts) (a : access) (t : Ty) (G : Facts)
    (h : writeInfer I C P F a t = some G) : writeType I C P F a t G := by
  unfold writeInfer at h
  cases outer : authorize I C .Change a with
  | none => simp [outer] at h
  | some r =>
    refine ⟨⟨r.1, r.2, outer⟩, ?_⟩
    have raw := (Core2.authorizeParts outer).1
    rw [outer] at h
    cases a with
    | Owner q =>
      simp only [raw] at h
      split at h <;> try contradiction
      split at h <;> try contradiction
      exact .owner raw (by assumption) ((shapeEqSpec _ _).mp (by assumption)) h
    | Via n fs =>
      simp only [raw] at h
      split at h <;> try contradiction
      split at h <;> try contradiction
      rename_i ok
      cases h
      simp only [Bool.and_eq_true, readyTreeBSpec, shapeEqSpec] at ok
      exact .via raw ⟨_, by assumption, ok⟩

theorem exclusionsBounded (L : List Grant) (skip : List Nat) (n b : Nat)
    (h : ∀ g ∈ L, ∀ guard ∈ g.footprint, guard.2.1 < b) :
    ∀ guard ∈ exclusions L skip n, guard.2.1 < b := by
  induction L generalizing n with
  | nil => simp [exclusions]
  | cons g L ih =>
    intro guard mem
    rw [exclusions] at mem
    rcases List.mem_append.mp mem with here | later
    · split at here
      · cases here
      · exact h g (by simp) guard here
    · exact ih _ (fun a ha => h a (List.mem_cons_of_mem _ ha)) guard later

variable (P : Facts) (c : Scope) (d : Definition) (gs : List (Option Grant))

theorem localPermit (i : intent) (q : place) (inputs : inputsOk P c d gs) :
    permit (calleeScope c gs).granted i (localPlace (calleeLayout P.length d) q) [] = true ∧
    clear_of i (localPlace (calleeLayout P.length d) q) (calleeScope c gs).pending = true := by
  have fresh : P.length ≤ (localPlace (calleeLayout P.length d) q).1 := Nat.le_add_right _ _
  exact ⟨Core2.freshPending i (exclusionsBounded _ [] 0 _ inputs.1) fresh,
    Core2.freshPending i inputs.2.1 fresh⟩

theorem localAccess (i : intent) (q : place) (inputs : inputsOk P c d gs)
    (usable : localUsable (calleeLayout P.length d) i q = true) :
    authorize (calleeLayout P.length d) (calleeScope c gs) i (.Owner q) =
      some (localPlace (calleeLayout P.length d) q, []) := by
  obtain ⟨allowed, pending⟩ := localPermit P c d gs i q inputs
  simp [authorize, Core1.authorize, usable, allowed, pending]

theorem clearRead (p : place) (L : loans) (h : clear_of .Change p L = true) :
    clear_of .Read p L = true := by
  apply List.all_eq_true.mpr
  intro ⟨m,q⟩ mem
  have ok := List.all_eq_true.mp h _ mem
  cases m
  · rfl
  · exact ok

theorem readFromChange (I : Layout) (C : Scope) (a : access) (r : place × List Nat)
    (h : authorize I C .Change a = some r) : authorize I C .Read a = some r := by
  obtain ⟨raw, pending⟩ := Core2.authorizeParts h
  have read : Core1.authorize I C.granted .Read a = some r := by
    cases a with
    | Owner q =>
      simp only [Core1.authorize] at raw ⊢
      split at raw <;> try contradiction
      rename_i ok
      rw [Bool.and_eq_true] at ok
      obtain ⟨use, allowed⟩ := ok
      have u : localUsable I .Read q = true := by
        unfold localUsable at use ⊢
        cases found : I.modes[q.1]? with
        | none => rfl
        | some pm => rw [found] at use; cases pm <;> contradiction
      rw [u, show permit _ .Read _ _ = true from clearRead _ _ allowed]
      exact raw
    | Via n fs =>
      simp only [Core1.authorize] at raw ⊢
      cases found : Core1.lookupGrant C.granted n with
      | none => simp [found] at raw
      | some pair =>
        rcases pair with ⟨k,g⟩
        simp only [found] at raw
        split at raw <;> try contradiction
        rename_i ok
        rw [Bool.and_eq_true] at ok
        have allowed := clearRead _ _ ok.2
        simp only [permit, allowed, may_use, Bool.and_true, if_true]
        exact raw
  simp [authorize, read, clearRead _ _ pending]

-- Choose one fact before quantifying over all callee suffixes.
theorem paramAccess (n : Nat) (fs : path) (pm : Passing) (t : Ty) (m : mode) (u : Ty)
    (inputs : inputsOk P c d gs) (formal : d.parameters[n]? = some (pm,t))
    (loan : loanMode pm = some m) (field : getFields fs t = some u) :
    ∃ p via b, authorize (calleeLayout P.length d) (calleeScope c gs) (borrow_intent m)
      (.Via n fs) = some (p,via) ∧ ∀ G, get (P ++ G) p = some b ∧ ready b ∧ shape b = u := by
  obtain ⟨g, via, _, _, auth, atRoot⟩ := inputs.2.2 n pm t m formal loan
  obtain ⟨b, got, rb, sb⟩ := Core1.readySubplace atRoot field
  refine ⟨_, via, b, Core2.authorizedViaField fs auth, fun G => ⟨?_, rb, sb⟩⟩
  unfold Pilot.Memory.get at got ⊢
  cases root : P[(Core1.subplace g.target fs).1]? with
  | none => simp [root] at got
  | some a => rw [List.getElem?_append (List.getElem?_eq_some.mp root).1]; exact got


universe u in
theorem getFieldsApp {F : Type → Type u} (t : Tree F) (xs ys : path) :
    getFields (xs ++ ys) t =
      match getFields xs t with
      | some b => getFields ys b
      | none => none := by
  exact Core1.getFieldsApp t xs ys

theorem readyField (a : Fact) (fs : path) (u : Ty) (isReady : ready a)
    (h : getFields fs (shape a) = some u) :
    ∃ b, getFields fs a = some b ∧ ready b ∧ shape b = u := by
  exact Core1.shapedReadyField isReady h
end Core0.GraphCheck

namespace Core0.GraphCheck
open Pilot.Memory Pilot.Ownership
open Core1 (Grant localUsable loanMode)
open Core2 (Scope Definition authorize atomType writeType inputsOk calleeLayout calleeScope)
open CapturePrefix (shapeEqSpec)

-- The symbolic checks have no caller scope or prefix as input.
def symAtom (d : Definition) (G : Facts) (e : Expr) : Option (Ty × Facts) :=
  let I := calleeLayout 0 d
  match e with
  | .lit v => some (shape v,G)
  | .copyInt (.Owner q) =>
    if localUsable I .Read q then
      match get G q with
      | some (.int true) => some (intTy,G)
      | _ => none
    else none
  | .copyInt (.Via n fs) =>
    match d.parameters[n]? with
    | some (pm,t) => match loanMode pm, getFields fs t with
      | some _, some u => if shapeEq u intTy then some (intTy,G) else none
      | _, _ => none
    | none => none
  | .move q =>
    if localUsable I .Read q then
      match get G q with
      | some old =>
        if readyTreeB old then
          match put G q (mark false (shape old)) with
          | some H => some (shape old,H)
          | none => none
        else none
      | none => none
    else none
  | _ => none

variable (P : Facts) (c : Scope) (d : Definition) (gs : List (Option Grant))

theorem symAtomSound (G : Facts) (e : Expr) (t : Ty) (H : Facts) (inputs : inputsOk P c d gs)
    (h : symAtom d G e = some (t,H)) :
    atomType (calleeLayout P.length d) (calleeScope c gs) P G e t H := by
  cases e with
  | lit v => cases h; exact ⟨rfl, .literal⟩
  | viewAsValue => contradiction
  | copyInt a =>
    cases a with
    | Owner q =>
      simp only [symAtom] at h
      split at h <;> try contradiction
      rename_i usable
      split at h <;> try contradiction
      cases h
      have auth := localAccess P c d gs .Read q inputs usable
      refine ⟨by simp [Core2.atomAllowed, Core2.copyAllowed, auth], .copy (Core2.authorizeParts auth).1 ?_⟩
      rw [Core1.getLocalBase (I := calleeLayout P.length d) (P := P) G q rfl]
      assumption
    | Via n fs =>
      simp only [symAtom] at h
      split at h <;> try contradiction
      rename_i pm u formal
      split at h <;> try contradiction
      rename_i m v loan field
      split at h <;> try contradiction
      rename_i eq
      cases h
      rw [(shapeEqSpec _ _).mp eq] at field
      obtain ⟨p, via, b, auth, reach⟩ := paramAccess P c d gs n fs pm u m intTy inputs formal loan field
      have read : authorize (calleeLayout P.length d) (calleeScope c gs) .Read (.Via n fs) =
          some (p,via) := by
        cases m
        · exact auth
        · exact readFromChange _ _ _ _ auth
      refine ⟨by simp [Core2.atomAllowed, Core2.copyAllowed, read], .copy (Core2.authorizeParts read).1 ?_⟩
      obtain ⟨got, rb, sb⟩ := reach G
      cases b with
      | int x => rw [got, show x = true from rb]
      | unit | record => cases sb
  | move q =>
    simp only [symAtom] at h
    split at h <;> try contradiction
    rename_i usable
    split at h <;> try contradiction
    split at h <;> try contradiction
    split at h <;> try contradiction
    cases h
    obtain ⟨allowed, pending⟩ := localPermit P c d gs .Change q inputs
    refine ⟨pending, .move ?_ (by assumption) ((readyTreeBSpec _).mp (by assumption)) (by assumption)⟩
    rw [Core1.ownerMoveOk, allowed, Bool.and_true]
    exact usable

def symWrite (d : Definition) (G : Facts) (a : access) (t : Ty) : Option Facts :=
  match a with
  | .Owner q =>
    if localUsable (calleeLayout 0 d) .Change q then
      match get G q with
      | some old => if shapeEq (shape old) t then put G q (mark true t) else none
      | none => none
    else none
  | .Via n fs =>
    match d.parameters[n]? with
    | some (pm,u) => match loanMode pm, getFields fs u with
      | some .Exclusive, some v => if shapeEq v t then some G else none
      | _, _ => none
    | none => none

theorem symWriteSound (G : Facts) (a : access) (t : Ty) (H : Facts) (inputs : inputsOk P c d gs)
    (h : symWrite d G a t = some H) :
    writeType (calleeLayout P.length d) (calleeScope c gs) P G a t H := by
  cases a with
  | Owner q =>
    simp only [symWrite] at h
    split at h <;> try contradiction
    rename_i usable
    split at h <;> try contradiction
    split at h <;> try contradiction
    have auth := localAccess P c d gs .Change q inputs usable
    exact ⟨⟨_, _, auth⟩, .owner (Core2.authorizeParts auth).1 (by assumption)
      ((shapeEqSpec _ _).mp (by assumption)) h⟩
  | Via n fs =>
    simp only [symWrite] at h
    split at h <;> try contradiction
    rename_i pm u formal
    split at h <;> try contradiction
    rename_i v loan field
    split at h <;> try contradiction
    rename_i eq
    cases h
    rw [(shapeEqSpec _ _).mp eq] at field
    obtain ⟨p, via, b, auth, reach⟩ := paramAccess P c d gs n fs pm u .Exclusive t inputs formal loan field
    exact ⟨⟨p, via, auth⟩, .via (Core2.authorizeParts auth).1 ⟨b, reach G⟩⟩

end Core0.GraphCheck
