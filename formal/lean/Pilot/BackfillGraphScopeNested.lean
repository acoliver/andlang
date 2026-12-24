import Pilot.BackfillGraphScopeInputs

set_option autoImplicit false
namespace Core0.GraphScope
open Pilot.Memory Pilot.Ownership CallGraph GraphForward GraphNested
open Core1 (Layout Grant)
open Core2 (Scope Definition Argument calleeLayout calleeScope inputsOk reserve protect)

theorem curFlat (I : Layout) (C : Scope) (ls : List Level) (Ss : Layers) :
    cur I C ls Ss = protect (rscope I C ls) (realL I C Ss.join) := by
  induction Ss with
  | nil => rfl
  | cons L Ss ih =>
    change protect (cur I C ls Ss) (realL I C L) = _
    rw [ih]
    simp [protect,realL,realLoans]

theorem guardedEmpty (I : Layout) (X : Scope) (rs : List Region) (Y : Scope) :
    guarded ⟨I,X,rs,Live.empty⟩ Y = Y := rfl

theorem realG3Entry (I : Layout) (C : Scope) (gs : List (Option Plan)) (g : Grant)
    (mem : some g ∈ realG3 I C gs) : ∃ x, some x ∈ gs ∧ g = rg3 I C x := by
  obtain ⟨x,hx,eq⟩ := List.mem_map.mp mem
  cases x with
  | none => contradiction
  | some x => exact ⟨x,hx,(Option.some.inj eq).symm⟩

variable (P : Facts) (c : Scope) (d0 : Definition) (gs0 : List (Option Grant))
local notation "IL" => calleeLayout P.length d0
local notation "CS" => calleeScope c gs0

theorem planClear (inputs : inputsOk P c d0 gs0) (dis : disjointGrants gs0) (Ss : Layers)
    (gs : List (Option Plan)) (x : Plan) (vs : ∀ y ∈ Ss.join, valid d0 y = true) (mem : some x ∈ gs)
    (_entry : entryOk d0 [] x ∨ True) (v : valid d0 x.1 = true) (ok : pendOk Ss (proj gs) = true) :
    clear_of (borrow_intent x.1.1) (rplace IL CS x.1.2) (realL IL CS Ss.join) = true :=
  pendClear P c d0 gs0 inputs dis Ss (proj gs) x.1 vs v (inSomes _ _ (projIn gs x.1 x.2 mem)) ok

theorem nestedReserve5 (inputs : inputsOk P c d0 gs0) (dis : disjointGrants gs0) (ls : List Level)
    (Ss : Layers) (d : Definition) (args : List Argument) (L : List (mode × Source)) (sym : List (Option Plan))
    (G : Facts) (w : wfl d0 ls) (vs : ∀ y ∈ Ss.join, valid d0 y = true)
    (plan : symReserve3 d0 ls true [] d.parameters (args.map plain) = some (L,sym))
    (rd : ready5 d0 ls Ss d sym G = true) :
    reserve IL (cur IL CS ls Ss) true [] d.parameters args = some (realL IL CS L,realG3 IL CS sym) ∧
    (∀ y ∈ L, valid d0 y = true) ∧ ∀ x, some x ∈ sym → entryOk d0 ls x := by
  simp only [ready5,Bool.and_eq_true] at rd
  obtain ⟨r,lv,ent⟩ := reserveReal3 P c d0 gs0 inputs dis ls true [] _ _ _ _ w (by simp) plan
  rw [reservePlain] at r
  rw [curFlat]
  refine ⟨reserveProtect _ _ _ _ _ _ _ _ _ r ?_,lv,ent⟩
  intro g h
  obtain ⟨x,mem,rfl⟩ := realG3Entry _ _ _ _ h
  exact planClear P c d0 gs0 inputs dis Ss sym x vs mem (.inr trivial) (ent x mem).1 rd.1.1.2

theorem nestedInputs5 (inputs : inputsOk P c d0 gs0) (dis : disjointGrants gs0) (ls : List Level)
    (Ss : Layers) (d : Definition) (sym : List (Option Plan)) (G : Facts) (w : wfl d0 ls)
    (vs : ∀ y ∈ Ss.join, valid d0 y = true) (ent : ∀ x, some x ∈ sym → entryOk d0 ls x)
    (rd : ready5 d0 ls Ss d sym G = true) (dg : disjointGrants (realG3 IL CS sym)) :
    inputsOk (P ++ G) (cur IL CS ls Ss) d (realG3 IL CS sym) := by
  simp only [ready5,Bool.and_eq_true] at rd
  obtain ⟨⟨⟨al,ok⟩,b⟩,bk⟩ := rd
  rw [curFlat]
  refine inputsProtect _ _ _ _ _ (symInputs3Sound P c d0 gs0 inputs dis ls d G sym w dg al ent bk)
    (boundedReal P c d0 gs0 inputs G Ss vs b) ?_
  intro n pm t m g formal lm gn
  obtain ⟨s,sn,v,_⟩ := aligned2Spec _ _ _ _ _ _ _ _ al formal lm
  obtain ⟨ch,atPlan⟩ := projNth sym n _ sn
  rw [realG3,List.getElem?_map,atPlan] at gn
  change some (some (rg3 IL CS ((m,s),ch))) = some (some g) at gn
  cases Option.some.inj (Option.some.inj gn)
  exact planClear P c d0 gs0 inputs dis Ss sym ((m,s),ch) vs (List.mem_iff_getElem?.mpr ⟨n,atPlan⟩)
    (.inr trivial) v ok

theorem nestedAtom5 (inputs : inputsOk P c d0 gs0) (dis : disjointGrants gs0) (ls : List Level)
    (Ss : Layers) (G : Facts) (a : Expr) (t : Ty) (H : Facts) (w : wfl d0 ls)
    (vs : ∀ y ∈ Ss.join, valid d0 y = true)
    (atom : (match (generalizing := false) Ss with | [] => symAtom3 d0 ls G a | _ :: _ => argAtom3 d0 ls Ss.join G a) = some (t,H)) :
    Core2.atomType IL (cur IL CS ls Ss) P G a t H := by
  cases Ss with
  | nil => exact symAtom3Sound P c d0 gs0 inputs dis ls G a t H w atom
  | cons L Ss =>
    rw [curFlat]
    exact argAtom3Sound P c d0 gs0 inputs dis ls _ G a t H w vs atom

end Core0.GraphScope
