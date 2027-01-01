import Pilot.Witness

namespace OriginOrder
open Origins
open Pilot.Ownership

/- `e` is below `a` when every write permitted by `a` is permitted by `o`. -/
def covers (o a : Origin) : Prop := ∀ p, excludes p a = true → excludes p o = true

inductive Below : Env → Env → Prop
  | empty : Below [] []
  | slot {n o a e f} : covers o a → Below e f → Below ((n,o)::e) ((n,a)::f)

theorem reflexive (e : Env) : Below e e := by
  induction e with
  | nil => exact .empty
  | cons x xs ih =>
    obtain ⟨n,o⟩ := x
    exact .slot (by intro p h; exact h) ih

theorem transitive {e a b : Env} (h₁ : Below e a) (h₂ : Below a b) : Below e b := by
  induction h₁ generalizing b with
  | empty => cases h₂; exact .empty
  | @slot n o x e a cov _ ih =>
    cases h₂ with
    | slot cov₂ sub₂ =>
      exact .slot (fun p hp => cov p (cov₂ p hp)) (ih sub₂)

theorem forgetBelow (n : Nat) {e a : Env} (h : Below e a) :
    Below (forget n e) (forget n a) := by
  induction h with
  | empty => exact .empty
  | @slot k o x e a cov _ ih =>
    by_cases eq : n = k
    · subst k
      simp only [forget, List.filter_cons, beq_self_eq_true, Bool.not_true, ↓reduceIte]
      exact ih
    · have headE : forget n ((k,o)::e) = (k,o)::forget n e := by
        simp [forget, beq_iff_eq, eq]
      have headA : forget n ((k,x)::a) = (k,x)::forget n a := by
        simp [forget, beq_iff_eq, eq]
      rw [headE, headA]
      exact .slot cov ih

theorem insertBelow (n : Nat) (o a : Origin) {e f : Env}
    (cov : covers o a) (h : Below e f) :
    Below (Origins.insert n o e) (Origins.insert n a f) := by
  induction h with
  | empty => simp [Origins.insert]; exact .slot cov .empty
  | @slot k x y e f xy sub ih =>
    simp only [Origins.insert]
    by_cases less : n < k
    · simp [less]; exact .slot cov (.slot xy sub)
    · simp [less]
      exact .slot xy ih

theorem bindBelow (n : Nat) (o a : Origin) {e f : Env}
    (cov : covers o a) (h : Below e f) : Below (Origins.bind n o e) (Origins.bind n a f) := by
  exact insertBelow n o a cov (forgetBelow n h)

theorem lookupBelow (n : Nat) {e a : Env} (h : Below e a) {x : Origin}
    (found : lookup n a = some x) : ∃ o, lookup n e = some o ∧ covers o x := by
  induction h with
  | empty => simp [lookup] at found
  | @slot k o y e a cov _ ih =>
    simp only [lookup] at found
    by_cases eq : n = k
    · subst n
      simp at found
      subst y
      exact ⟨o, by simp [lookup], cov⟩
    · simp [eq] at found
      obtain ⟨z,ez,cz⟩ := ih found
      exact ⟨z, by simp [lookup,eq,ez],cz⟩

theorem writeBelow (p : place) {e a : Env} (h : Below e a)
    (clear : (a.all fun kv => excludes p kv.2) = true) :
    (e.all fun kv => excludes p kv.2) = true := by
  induction h with
  | empty => rfl
  | @slot n o x e a cov _ ih =>
    simp only [List.all_cons, Bool.and_eq_true] at clear ⊢
    exact ⟨cov p clear.1, ih clear.2⟩

theorem monotone {e a : Env} (h : Below e a) (op : Op) {b : Env}
    (step : transfer a op = some b) :
    ∃ f, transfer e op = some f ∧ Below f b := by
  cases op with
  | bind n o =>
    cases step
    exact ⟨Origins.bind n o e, rfl, bindBelow n o o (by intro p q; exact q) h⟩
  | assignView n k =>
    simp only [transfer] at step
    cases found : lookup k a with
    | none => simp [found] at step
    | some x =>
      simp only [found, Option.map] at step
      cases step
      obtain ⟨o,src,cov⟩ := lookupBelow k h found
      exact ⟨bind n o e, by simp [transfer,src], bindBelow n o x cov h⟩
  | last n =>
    cases step
    exact ⟨forget n e, rfl, forgetBelow n h⟩
  | use n =>
    simp only [transfer] at step
    cases found : lookup n a with
    | none => simp [found] at step
    | some x =>
      simp only [found, Option.map] at step
      cases step
      obtain ⟨o,src,_⟩ := lookupBelow n h found
      exact ⟨e, by simp [transfer,src], h⟩
  | write p =>
    simp only [transfer] at step
    cases clear : a.all (fun kv => excludes p kv.2) <;> simp [clear] at step
    cases step
    exact ⟨e, by simp [transfer,writeBelow p h clear],h⟩
  | pass => cases step; exact ⟨e,rfl,h⟩
  | unknown => simp [transfer] at step

def represented (I : Invariant) : Invariant := fun p e => ∃ a, I p a ∧ Below e a

theorem compressed (g : Graph) (entry : Nat) (post : Env → Prop) (I : Invariant)
    (start : represented I entry [])
    (edges : ∀ p a, I p a → ∃ es, g p = some es ∧
      (es = [] → ∀ e, Below e a → post e) ∧
      ∀ op q, (op,q) ∈ es → ∃ b, transfer a op = some b ∧ represented I q b) :
    Certificate g entry post (represented I) := by
  refine ⟨start, ?_⟩
  intro p e ⟨a,ok,sub⟩
  obtain ⟨es,graph,exit,next⟩ := edges p a ok
  refine ⟨es,graph,?_,?_⟩
  · intro empty
    exact exit empty e sub
  · intro op q member
    obtain ⟨b,step,inv⟩ := next op q member
    obtain ⟨f,actual,order⟩ := monotone sub op step
    obtain ⟨u,hu,below⟩ := inv
    exact ⟨f,actual,⟨u,hu,transitive order below⟩⟩

end OriginOrder

namespace OriginOrder.Cases
open OriginOrder Origins Pilot.Ownership

def x : place := (0,[])
def y : place := (1,[])
def slot (o : Origin) : Env := [(0,o)]

theorem scalarIntoLoan : Below (slot .scalar) (slot (.loan x)) := by
  apply Below.slot
  · intro _ _; rfl
  · exact Below.empty

theorem reverseFails :
    transfer (slot .scalar) (.write x) = some (slot .scalar) ∧
    transfer (slot (.loan x)) (.write x) = none := by decide

theorem protectsRoot (n : Nat) (a : Origin) (h : covers (.loan (n,[])) a) :
    ∃ fs, a = .loan (n,fs) := by
  cases a with
  | scalar =>
    have bad := h (n,[])
    simp [excludes, overlaps, path_overlap] at bad
  | loan p =>
    obtain ⟨k,fs⟩ := p
    by_cases eq : n = k
    · subst k; exact ⟨fs,rfl⟩
    · have bad := h (n,[])
      simp [excludes, overlaps, path_overlap, eq] at bad

theorem noCommonState (a : Env) :
    Below (slot (.loan x)) a → Below (slot (.loan y)) a → False := by
  intro hx hy
  cases hx with
  | slot cx _ =>
    cases hy with
    | slot cy _ =>
      obtain ⟨fs, eqx⟩ := protectsRoot 0 _ cx
      obtain ⟨gs, eqy⟩ := protectsRoot 1 _ cy
      cases eqx
      cases eqy


theorem droppingIsUnsafe :
    transfer [] (.write x) = some [] ∧ transfer (slot (.loan x)) (.write x) = none := by
  decide

theorem inventingIsUnsafe :
    transfer (slot .scalar) (.use 0) = some (slot .scalar) ∧ transfer [] (.use 0) = none := by
  decide
end OriginOrder.Cases
