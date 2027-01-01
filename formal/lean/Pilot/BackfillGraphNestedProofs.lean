import Pilot.BackfillGraphNested

set_option autoImplicit false
namespace Core0.GraphNested
open Pilot.Memory Pilot.Ownership GraphForward GraphCheck
open GraphCall (somes clearApp)
open Core1 (Grant Formals Layout loanMode lendGrant)
open Core2 (Scope Definition Argument authorize reserve protect inputsOk calleeLayout calleeScope)

theorem authorizeProtect (I : Layout) (C : Scope) (X : loans) (i : intent) (a : access)
    (p : place) (via : List Nat) (auth : authorize I C i a = some (p,via))
    (cl : clear_of i p X = true) : authorize I (protect C X) i a = some (p,via) := by
  obtain ⟨raw,pend⟩ := Core2.authorizeParts auth
  simp only [authorize, protect, raw, clearApp, cl, pend, Bool.and_self, if_true]

theorem reserveProtect (I : Layout) (C : Scope) (X : loans) (first : Bool) (seen : loans)
    (ps : Formals) (args : List Argument) (L : loans) (gs : List (Option Grant))
    (plan : reserve I C first seen ps args = some (L,gs))
    (cl : ∀ g, some g ∈ gs → clear_of (borrow_intent g.grantMode) g.target X = true) :
    reserve I (protect C X) first seen ps args = some (L,gs) := by
  induction ps generalizing first seen args L gs with
  | nil => cases args <;> exact plan
  | cons pt ps ih =>
    obtain ⟨pm,t⟩ := pt
    cases args with
    | nil => contradiction
    | cons a args =>
      cases lm : loanMode pm <;> cases a <;> simp only [reserve, lm] at plan ⊢ <;> try contradiction
      case some.lend m acc =>
        split at plan <;> try contradiction
        rename_i p via auth
        split at plan <;> try contradiction
        rename_i seenOk
        split at plan <;> try contradiction
        rename_i locks rest tail
        cases plan
        have auth' := authorizeProtect I C X _ _ _ _ auth (cl (lendGrant m p via) (by simp))
        have tail' := ih _ _ _ _ _ tail (fun g h => cl g (List.mem_cons_of_mem _ h))
        simp only [auth',seenOk,if_true,tail']
      all_goals
        split at plan <;> try contradiction
        rename_i locks rest tail
        cases plan
        rw [ih _ _ _ _ _ tail (fun g h => cl g (List.mem_cons_of_mem _ h))]

theorem inputsProtect (F : Facts) (C : Scope) (d : Definition) (gs : List (Option Grant)) (X : loans)
    (inputs : inputsOk F C d gs) (b : ∀ guard ∈ X, guard.2.1 < F.length)
    (cl : ∀ (n : Nat) pm t m g, d.parameters[n]? = some (pm,t) → loanMode pm = some m →
      gs[n]? = some (some g) → clear_of (borrow_intent m) g.target X = true) :
    inputsOk F (protect C X) d gs := by
  refine ⟨inputs.1,List.forall_mem_append.mpr ⟨b,inputs.2.1⟩,?_⟩
  intro n pm t m formal lm
  obtain ⟨g,via,gn,gm,auth,r⟩ := inputs.2.2 n pm t m formal lm
  exact ⟨g,via,gn,gm,authorizeProtect _ _ X _ _ _ _ auth (cl n pm t m g formal lm gn),r⟩

theorem reservePlain (I : Layout) (C : Scope) (first : Bool) (seen : loans) (ps : Formals)
    (args : List Argument) : reserve I C first seen ps (args.map plain) = reserve I C first seen ps args := by
  induction ps generalizing first seen args with
  | nil => cases args <;> rfl
  | cons pt ps ih =>
    obtain ⟨pm,t⟩ := pt
    cases args with
    | nil => rfl
    | cons a args => cases lm : loanMode pm <;> cases a <;> simp only [List.map,plain,reserve,lm,ih]

theorem scopeExt (A B : Scope) : A.granted = B.granted → A.pending = B.pending → A = B := by
  cases A; cases B; simp; exact And.intro

theorem scopeLLayers (I : Layout) (C : Scope) (Ss : Layers) :
    scopeL C (layers I C Ss) = protect C (realL I C Ss.join) := by
  refine scopeExt _ _ rfl ?_
  change pend C (layers I C Ss) = realL I C Ss.join ++ C.pending
  induction Ss with
  | nil => rfl
  | cons L Ss ih =>
    change realL I C L ++ pend C (layers I C Ss) = realL I C (L ++ Ss.join) ++ C.pending
    rw [ih]
    simp only [realL, realLoans, List.map_append, List.append_assoc]

universe u in
theorem inSomes {A : Type u} (l : List (Option A)) (x : A) (mem : some x ∈ l) : x ∈ somes l := by
  induction l with
  | nil => contradiction
  | cons y l ih =>
    cases y <;> simp [somes] at mem ⊢
    · exact ih mem
    · exact mem.imp_right ih

theorem realGEntry (I : Layout) (C : Scope) (gs : Symbols) (g : Grant)
    (mem : some g ∈ realG I C gs) : ∃ x, some x ∈ gs ∧ g = rgrant I C x := by
  obtain ⟨x,h,eq⟩ := List.mem_map.mp mem
  cases x with
  | none => contradiction
  | some x => exact ⟨x,h,(Option.some.inj eq).symm⟩

section Nested
variable (P : Facts) (c : Scope) (d0 : Definition) (gs0 : List (Option Grant))
local notation "IL" => calleeLayout P.length d0
local notation "CS" => calleeScope c gs0

theorem pendClear (inputs : inputsOk P c d0 gs0) (dis : disjointGrants gs0)
    (Ss : Layers) (gsym : Symbols) (x : mode × Source)
    (vs : ∀ y ∈ Ss.join, valid d0 y = true) (vx : valid d0 x = true)
    (mem : x ∈ somes gsym) (ok : pendOk Ss gsym = true) :
    clear_of (borrow_intent x.1) (rplace IL CS x.2) (realL IL CS Ss.join) = true := by
  apply clearEach
  intro guard h
  obtain ⟨y,hy,rfl⟩ := List.mem_map.mp h
  exact compatReal P c d0 gs0 inputs dis x y vx (vs y hy)
    (List.all_eq_true.mp (List.all_eq_true.mp ok x mem) y hy)

theorem boundedReal (inputs : inputsOk P c d0 gs0) (G : Facts) (Ss : Layers)
    (vs : ∀ y ∈ Ss.join, valid d0 y = true) (b : bounded G Ss = true) :
    ∀ guard ∈ realL IL CS Ss.join, guard.2.1 < (P ++ G).length := by
  intro guard h
  obtain ⟨⟨m,s⟩,hy,rfl⟩ := List.mem_map.mp h
  change (rplace IL CS s).1 < (P ++ G).length
  rw [List.length_append]
  cases s with
  | loc q =>
    have lt : q.1 < G.length := of_decide_eq_true (List.all_eq_true.mp b _ hy)
    exact Nat.add_lt_add_left lt P.length
  | param n fs =>
    obtain ⟨g,_,pl,_,below,_⟩ := parPlace P c d0 gs0 inputs m n fs (vs _ hy)
    rw [pl]
    exact Nat.lt_of_lt_of_le below (Nat.le_add_right _ _)

theorem nestedReserve (inputs : inputsOk P c d0 gs0) (dis : disjointGrants gs0)
    (Ss : Layers) (d : Definition) (args : List Argument) (L : List (mode × Source)) (gsym : Symbols)
    (G : Facts) (vs : ∀ y ∈ Ss.join, valid d0 y = true)
    (plan : symReserve2 d0 true [] d.parameters (args.map plain) = some (L,gsym))
    (rd : ready d0 Ss d gsym G = true) :
    reserve IL (scopeL CS (layers IL CS Ss)) true [] d.parameters args = some (realL IL CS L, realG IL CS gsym) ∧
    ∀ y ∈ L, valid d0 y = true := by
  simp only [ready,Bool.and_eq_true] at rd
  obtain ⟨r,lv⟩ := reserveReal P c d0 gs0 inputs dis true [] _ _ _ _ (by simp) plan
  rw [reservePlain] at r
  rw [scopeLLayers]
  refine ⟨reserveProtect _ _ _ _ _ _ _ _ _ r ?_,lv⟩
  intro g h
  obtain ⟨⟨m,s⟩,mem,rfl⟩ := realGEntry _ _ _ _ h
  exact pendClear P c d0 gs0 inputs dis Ss gsym (m,s) vs
    (aligned2In _ _ _ _ _ _ rd.1.1 mem).1 (inSomes _ _ mem) rd.1.2

theorem nestedInputs (inputs : inputsOk P c d0 gs0) (dis : disjointGrants gs0)
    (Ss : Layers) (d : Definition) (gsym : Symbols) (G : Facts)
    (vs : ∀ y ∈ Ss.join, valid d0 y = true) (rd : ready d0 Ss d gsym G = true)
    (dg : disjointGrants (realG IL CS gsym)) :
    inputsOk (P ++ G) (scopeL CS (layers IL CS Ss)) d (realG IL CS gsym) := by
  simp only [ready,Bool.and_eq_true] at rd
  rw [scopeLLayers]
  refine inputsProtect _ _ _ _ _ (symInputs2Sound P c d0 gs0 inputs d G gsym dg rd.1.1)
    (boundedReal P c d0 gs0 inputs G Ss vs rd.2) ?_
  intro n pm t m g formal lm gn
  obtain ⟨s,sn,v,_⟩ := aligned2Spec _ _ _ _ _ _ _ _ rd.1.1 formal lm
  simp only [realG,realGrants,List.getElem?_map,sn] at gn
  change some (some (rgrant IL CS (m,s))) = some (some g) at gn
  simp only [Option.some.injEq] at gn
  subst g
  exact pendClear P c d0 gs0 inputs dis Ss gsym (m,s) vs v
    (inSomes _ _ (List.mem_iff_getElem?.mpr ⟨n,sn⟩)) rd.1.2

theorem nestedAtom (inputs : inputsOk P c d0 gs0) (Ss : Layers) (G : Facts) (a : Expr) (t : Ty) (H : Facts)
    (vs : ∀ y ∈ Ss.join, valid d0 y = true) (atom : atomIn d0 Ss G a = some (t,H)) :
    Core2.atomType IL (scopeL CS (layers IL CS Ss)) P G a t H := by
  cases Ss with
  | nil => exact symAtomSound P c d0 gs0 G a t H inputs atom
  | cons L Ss =>
    rw [scopeLLayers]
    exact argAtom2Sound P c d0 gs0 inputs _ G a t H vs atom
end Nested

theorem validApp (d0 : Definition) (A B : List (mode × Source)) :
    (∀ y ∈ A ++ B, valid d0 y = true) ↔ (∀ y ∈ A, valid d0 y = true) ∧
    (∀ y ∈ B, valid d0 y = true) := List.forall_mem_append
end Core0.GraphNested
