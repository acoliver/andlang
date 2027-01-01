import Pilot.BackfillGraphForwardReal

set_option autoImplicit false

namespace Core0.GraphForward
open Pilot.Memory Pilot.Ownership GraphCall GraphCheck
open Core1 (Grant Formals loanMode localUsable)
open Core2 (Scope Definition Argument calleeLayout calleeScope inputsOk authorize reserve pendingMode)

def lendOk (d : Definition) (m : mode) : access → Bool
  | .Owner q => localUsable (calleeLayout 0 d) (borrow_intent m) q
  | .Via _ _ => true

-- Unlike concrete reserve, symbolic reservation excludes TakeExpr.
def symReserve2 (d : Definition) : Bool → List (mode × Source) → Formals → List Argument →
    Option (List (mode × Source) × List (Option (mode × Source)))
  | _, _, [], [] => some ([],[])
  | first, seen, (pm,_) :: ps, a :: args =>
    match loanMode pm, a with
    | some m, .lend acc =>
      if lendOk d m acc && valid d (m,sourceOf acc) && seen.all (compatSource (m,sourceOf acc)) then
        match symReserve2 d false ((m,sourceOf acc) :: seen) ps args with
        | some (L,gs) => some ((pendingMode first m,sourceOf acc) :: L, some (m,sourceOf acc) :: gs)
        | none => none
      else none
    | none, .takeMove _ | none, .takeLiteral _ =>
      match symReserve2 d false seen ps args with
      | some (L,gs) => some (L,none :: gs)
      | none => none
    | _, _ => none
  | _, _, _, _ => none

theorem clearEach (i : intent) (p : place) (L : loans)
    (h : ∀ y ∈ L, clear_of i p [y] = true) : clear_of i p L = true := by
  apply List.all_eq_true.mpr
  intro y mem
  exact List.all_eq_true.mp (h y mem) y (by simp)

theorem validPending (d : Definition) (first : Bool) (m : mode) (s : Source)
    (v : valid d (m,s) = true) : valid d (pendingMode first m,s) = true := by
  cases first with
  | false => exact v
  | true =>
    cases s with
    | loc => rfl
    | param n fs =>
      obtain ⟨pn,tn,mn,f,lm,_⟩ := validPar _ _ _ _ v
      simp [valid,validSource,f,lm,pendingMode,may_use,borrow_intent]

section Reserve
variable (P : Facts) (c : Scope) (d : Definition) (gs : List (Option Grant))
local notation "IL" => calleeLayout P.length d
local notation "CS" => calleeScope c gs

theorem lendReal (inputs : inputsOk P c d gs) (m : mode) (a : access)
    (ok : lendOk d m a = true) (v : valid d (m,sourceOf a) = true) :
    authorize IL CS (borrow_intent m) a = some (rplace IL CS (sourceOf a),rvia CS (sourceOf a)) := by
  cases a with
  | Owner q => exact localAccess P c d gs _ q inputs ok
  | Via n fs =>
    obtain ⟨g,_,pl,_,_,_,auth⟩ := parPlace P c d gs inputs m n fs v
    rw [sourceOf,pl]
    exact auth

theorem reserveReal (inputs : inputsOk P c d gs) (dis : disjointGrants gs) (first : Bool)
    (seen : List (mode × Source)) (ps : Formals) (args : List Argument)
    (L : List (mode × Source)) (sym : List (Option (mode × Source)))
    (vs : ∀ x ∈ seen, valid d x = true) (plan : symReserve2 d first seen ps args = some (L,sym)) :
    reserve IL CS first (realL IL CS seen) ps args = some (realL IL CS L,realG IL CS sym) ∧
    ∀ x ∈ L, valid d x = true := by
  induction ps generalizing first seen args L sym with
  | nil =>
    cases args <;> simp [symReserve2] at plan
    obtain ⟨rfl,rfl⟩ := plan
    exact ⟨rfl,by simp⟩
  | cons pt ps ih =>
    obtain ⟨pm,t⟩ := pt
    cases args with
    | nil => contradiction
    | cons a args =>
      cases lm : loanMode pm <;> cases a <;> simp only [symReserve2,lm] at plan <;> try contradiction
      case some.lend m acc =>
        split at plan <;> try contradiction
        rename_i ok
        simp only [Bool.and_eq_true,List.all_eq_true] at ok
        obtain ⟨⟨lend,v⟩,cs⟩ := ok
        split at plan <;> try contradiction
        rename_i L' sym' rest
        simp only [Option.some.injEq,Prod.mk.injEq] at plan
        obtain ⟨rfl,rfl⟩ := plan
        obtain ⟨r,vl⟩ := ih false ((m,sourceOf acc)::seen) args L' sym'
          (by simp only [List.forall_mem_cons]; exact ⟨v,vs⟩) rest
        refine ⟨?_,by simp only [List.forall_mem_cons]; exact ⟨validPending _ _ _ _ v,vl⟩⟩
        have clear : clear_of (borrow_intent m) (rplace IL CS (sourceOf acc)) (realL IL CS seen) = true := by
          apply clearEach
          intro y mem
          obtain ⟨x,hx,rfl⟩ := List.mem_map.mp mem
          exact compatReal P c d gs inputs dis _ x v (vs x hx) (cs x hx)
        simp only [reserve,lm,lendReal P c d gs inputs m acc lend v,clear,if_true]
        change reserve IL CS false ((m,rplace IL CS (sourceOf acc)) :: realL IL CS seen) ps args = _ at r
        rw [r]
        rfl
      all_goals
        split at plan <;> try contradiction
        rename_i L' sym' rest
        simp only [Option.some.injEq,Prod.mk.injEq] at plan
        obtain ⟨rfl,rfl⟩ := plan
        obtain ⟨r,vl⟩ := ih false seen args L' sym' vs rest
        refine ⟨?_,vl⟩
        simp only [reserve,lm,r]
        rfl
end Reserve
end Core0.GraphForward
