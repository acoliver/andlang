import Pilot.BackfillGraphNamesRelations
import Pilot.BackfillGraphJobs

set_option autoImplicit false
namespace Core0.GraphNames
open Pilot.Memory Pilot.Ownership Suffix CallGraph GraphForward GraphNested GraphScope
open Core1 (Layout Grant Formals localPlace subplace)
open Core2 (Definition Scope protect authorize atomType writeType inputsOk reserve calleeScope)

-- GraphNames.v:228-295. Selection includes grants; the symbolic CopyInt does not.
def snamed (nm : snm) (n : Nat) : Option Expr :=
  match slookup n (sact nm) with
  | some (.loan (.loc q)) => some (.copyInt (.Owner (q.1, q.2 ++ sfx (ssx nm) n)))
  | _ => none

theorem selected_rel (d : Definition) (I : Layout) (C : Scope) (nm : snm) (ns : Live.Names)
    (n : Nat) (s : Source) (r : nrel d I C nm ns) (h : slookup n (sact nm) = some (.loan s)) :
    Live.selected ns n = some (subplace (rplace I C s) (sfx (ssx nm) n)) := by
  simp only [Live.selected, r.1, renv_lookup, h, Option.map, rorigin, r.2.2.1 n s h]
  cases rplace I C s
  rfl

theorem named_rel (d : Definition) (I : Layout) (C X : Scope) (regs : List Region)
    (nm : snm) (ns : Live.Names) (n : Nat) (e : Expr) (r : nrel d I C nm ns)
    (h : snamed nm n = some e) : named ⟨I,X,regs,ns⟩ n = some e := by
  unfold snamed at h
  split at h <;> try contradiction
  rename_i q found
  cases h
  simp only [named, selected_rel d I C nm ns n _ r found, subplace, rplace, resolvePlace,
    localPlace, Nat.le_add_right, if_true, Nat.add_sub_cancel_left]

theorem valid_sext (d : Definition) (m : mode) (s : Source) (fs : path) :
    valid d (m, sext s fs) = valid d (m,s) := by cases s <;> rfl

theorem nrel_source (d : Definition) (I : Layout) (C : Scope) (nm : snm) (ns : Live.Names)
    (n : Nat) (s : Source) (r : nrel d I C nm ns) (h : slookup n (sact nm) = some (.loan s)) :
    valid d (.Shared,s) = true :=
  nlocks_loan d (sact nm) (sws nm) n s r.2.2.2 (slookup_in n _ _ h)

theorem locks_real (I : Layout) (C : Scope) (E : senv) : Live.locks (renv I C E) =
    realL I C (E.bind fun b => match b.2 with | .loan s => [(.Shared,s)] | .scalar => []) := by
  induction E with
  | nil => rfl
  | cons b E ih =>
    obtain ⟨k,o⟩ := b
    cases o with
    | scalar => exact ih
    | loan s => exact congrArg (List.cons (.Shared,rplace I C s)) ih

theorem realL_app (I : Layout) (C : Scope) (A B : List (mode × Source)) :
    realL I C (A ++ B) = realL I C A ++ realL I C B := List.map_append ..

theorem names_locks (I : Layout) (C : Scope) (E : senv) (ws : List Live.Writer) :
    Live.locks (renv I C E) ++ writerLocks I ws = realL I C (nlocks E ws) := by
  rw [nlocks, realL_app, locks_real]
  unfold realL realLoans writerLocks
  rw [List.map_map]
  rfl

theorem guarding_rel (d : Definition) (I : Layout) (C X0 X : Scope) (regs : List Region)
    (nm : snm) (ns : Live.Names) (others : List Live.Writer) (r : nrel d I C nm ns) :
    guarding ⟨I,X0,regs,ns⟩ X others = protect X (realL I C (nlocks (sact nm) others)) := by
  simp only [guarding, protect, r.1, ← names_locks, List.append_assoc]

theorem guarded_rel (d : Definition) (I : Layout) (C X0 Y : Scope) (regs : List Region)
    (nm : snm) (ns : Live.Names) (r : nrel d I C nm ns) :
    guarded ⟨I,X0,regs,ns⟩ Y = protect Y (realL I C (nl nm)) := by
  simp only [guarded, r.2.1]
  exact guarding_rel d I C X0 Y regs nm ns _ r

theorem effective_rel (d : Definition) (I : Layout) (C X : Scope) (regs : List Region)
    (nm : snm) (ns : Live.Names) (r : nrel d I C nm ns) :
    effective ⟨I,X,regs,ns⟩ = protect X (realL I C (nl nm)) :=
  guarded_rel d I C X X regs nm ns r

-- GraphNames.v:299-387. The pending layer is ordered in the relation above.
-- Only the checks below may ignore order and multiplicity.
theorem atom_protect (I : Layout) (X : Scope) (L : loans) (P F : Facts) (e : Expr) (t : Ty)
    (G : Facts) : atomType I X P F e t G →
    (match e with
      | .copyInt a => ∀ p via, authorize I X .Read a = some (p,via) → clear_of .Read p L = true
      | .move q => clear_of .Change (localPlace I q) L = true
      | _ => True) → atomType I (protect X L) P F e t G := by
  intro typed cl
  obtain ⟨allowed,ty⟩ := typed
  refine ⟨?_,ty⟩
  cases e <;> try rfl
  case copyInt a =>
    simp only [Core2.atomAllowed, Core2.copyAllowed] at allowed ⊢
    cases h : authorize I X .Read a with
    | none => simp [h] at allowed
    | some pair =>
      obtain ⟨p,via⟩ := pair
      rw [authorizeProtect I X L _ _ _ _ h (cl p via h)]
  case move q =>
    change clear_of .Change (localPlace I q) L = true at cl
    simpa only [Core2.atomAllowed, protect, GraphCall.clearApp, cl, Bool.true_and] using allowed

theorem write_protect (I : Layout) (X : Scope) (L : loans) (P F : Facts) (a : access) (t : Ty)
    (G : Facts) (typed : writeType I X P F a t G)
    (cl : ∀ p via, authorize I X .Change a = some (p,via) → clear_of .Change p L = true) :
    writeType I (protect X L) P F a t G := by
  obtain ⟨⟨p,via,h⟩,ty⟩ := typed
  exact ⟨⟨p,via,authorizeProtect I X L _ _ _ _ h (cl p via h)⟩,ty⟩

def same (X Y : Scope) := X.granted = Y.granted ∧ ∀ x, x ∈ X.pending ↔ x ∈ Y.pending

theorem clear_same (i : intent) (p : place) (A B : loans) (h : ∀ x, x ∈ A ↔ x ∈ B) :
    clear_of i p A = clear_of i p B := by
  apply Bool.eq_iff_iff.mpr
  simp only [clear_of, List.all_eq_true, h]

theorem authorize_same (I : Layout) (X Y : Scope) (i : intent) (a : access) (h : same X Y) :
    authorize I X i a = authorize I Y i a := by
  unfold authorize
  rw [h.1]
  split <;> first | rfl | rw [clear_same _ _ _ _ h.2]

theorem reserve_same (I : Layout) (X Y : Scope) (first : Bool) (seen : loans) (ps : Formals)
    (args : List Core2.Argument) (h : same X Y) :
    reserve I X first seen ps args = reserve I Y first seen ps args := by
  induction ps generalizing first seen args with
  | nil => cases args <;> rfl
  | cons pt ps ih =>
    obtain ⟨pm,t⟩ := pt
    cases args with
    | nil => rfl
    | cons a args =>
      cases lm : Core1.loanMode pm <;> cases a <;>
        simp only [reserve, lm, authorize_same I X Y _ _ h, ih]

theorem atom_same (I : Layout) (X Y : Scope) (P F : Facts) (e : Expr) (t : Ty) (G : Facts)
    (h : same X Y) (ty : atomType I X P F e t G) : atomType I Y P F e t G := by
  obtain ⟨ok,ty⟩ := ty
  rw [h.1] at ty
  refine ⟨?_,ty⟩
  cases e <;> try rfl
  · simpa only [Core2.atomAllowed, Core2.copyAllowed, authorize_same I X Y _ _ h] using ok
  · simpa only [Core2.atomAllowed, clear_same _ _ _ _ h.2] using ok

theorem write_same (I : Layout) (X Y : Scope) (P F : Facts) (a : access) (t : Ty) (G : Facts)
    (h : same X Y) (ty : writeType I X P F a t G) : writeType I Y P F a t G := by
  simpa only [writeType, h.1, authorize_same I X Y _ _ h] using ty

theorem callee_same (X Y : Scope) (gs : List (Option Grant)) (h : same X Y) :
    same (calleeScope X gs) (calleeScope Y gs) :=
  ⟨congrArg (fun g => Core1.calleeScope g gs) h.1,h.2⟩

theorem inputs_same (F : Facts) (X Y : Scope) (d : Definition) (gs : List (Option Grant))
    (h : same X Y) (ok : inputsOk F X d gs) : inputsOk F Y d gs := by
  have c := callee_same X Y gs h
  obtain ⟨b,p,params⟩ := ok
  rw [c.1] at b
  refine ⟨b,fun x hx => p x ((h.2 x).mpr hx),?_⟩
  intro n pm t m formal lm
  obtain ⟨g,via,gn,gm,auth,rd⟩ := params n pm t m formal lm
  rw [authorize_same _ _ _ _ _ c] at auth
  exact ⟨g,via,gn,gm,auth,rd⟩

theorem same_sym (X Y : Scope) (h : same X Y) : same Y X := ⟨h.1.symm,fun x => (h.2 x).symm⟩

theorem eff_same (I : Layout) (C : Scope) (ls : List Level) (Ss : Layers) (N : List (mode × Source)) :
    same (protect (cur I C ls Ss) (realL I C N)) (cur I C ls (Ss ++ [N])) := by
  rw [curFlat, curFlat]
  refine ⟨rfl,?_⟩
  intro x
  have flat : (Ss ++ [N]).join = Ss.join ++ N := by
    induction Ss with
    | nil => simp
    | cons a l ih => simp [ih]
  simp only [protect, flat, realL_app, List.mem_append, or_assoc, or_left_comm]

end Core0.GraphNames
