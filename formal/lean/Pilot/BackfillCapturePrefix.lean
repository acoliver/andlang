import Pilot.BackfillCallGraphDecoder

set_option autoImplicit false

namespace Core0.CapturePrefix
open Pilot.Memory Pilot.Ownership CallGraph
open Core1 (Formals loanMode)

-- CapturePrefix.v supplies the shape comparison used by GraphCheck.
theorem shapeEqSpec (t u : Ty) : shapeEq t u = true ↔ t = u := by
  induction t generalizing u with
  | int | unit => cases u <;> simp [shapeEq]
  | record l r il ir => cases u <;> simp [shapeEq, il, ir]

def agreesAt (ps qs : Formals) (i : Nat) : Prop :=
  ∃ p t m, ps[i]? = some (p,t) ∧ qs[i]? = some (p,t) ∧ loanMode p = some m

theorem capturePrefixSpec (n : Nat) (ps qs : Formals) :
    capturePrefix n ps qs = true ↔ ∀ i, i < n → agreesAt ps qs i := by
  induction n generalizing ps qs with
  | zero => simp [capturePrefix, Nat.not_lt_zero]
  | succ n ih =>
    constructor
    · intro h
      cases ps with
      | nil => contradiction
      | cons a ps =>
        cases qs with
        | nil => cases a with | mk p t => cases p <;> contradiction
        | cons b qs =>
          obtain ⟨p,t⟩ := a
          obtain ⟨q,u⟩ := b
          cases p <;> cases q <;> simp only [capturePrefix, Bool.and_eq_true, shapeEqSpec] at h <;>
            try contradiction
          all_goals
            obtain ⟨rfl, tail⟩ := h
            intro i bound
            cases i with
            | zero => simp [agreesAt, loanMode]
            | succ i => simpa [agreesAt] using (ih ps qs).mp tail i (Nat.lt_of_succ_lt_succ bound)
    · intro slots
      obtain ⟨p,t,m,a,b,loan⟩ := slots 0 (Nat.zero_lt_succ n)
      cases ps with
      | nil => contradiction
      | cons x ps =>
        cases qs with
        | nil => contradiction
        | cons y qs =>
          simp at a b
          subst x y
          have tail := (ih ps qs).mpr fun i bound => by
            simpa [agreesAt] using slots (i+1) (Nat.succ_lt_succ bound)
          cases p <;> first | contradiction | simp [capturePrefix, shapeEqRefl, tail]

theorem prefixLengths (n : Nat) (ps qs : Formals) (h : capturePrefix n ps qs = true) :
    n ≤ ps.length ∧ n ≤ qs.length := by
  cases n with
  | zero => exact ⟨Nat.zero_le _, Nat.zero_le _⟩
  | succ n =>
    obtain ⟨_, _, _, a, b, _⟩ := (capturePrefixSpec _ _ _).mp h n (Nat.lt_succ_self n)
    exact ⟨(List.getElem?_eq_some.mp a).1, (List.getElem?_eq_some.mp b).1⟩

theorem prefixSuffixes (n : Nat) (ps qs xs ys : Formals) (p : n ≤ ps.length) (q : n ≤ qs.length) :
    capturePrefix n (ps ++ xs) (qs ++ ys) = capturePrefix n ps qs := by
  rw [Bool.eq_iff_iff, capturePrefixSpec, capturePrefixSpec]
  constructor <;> intro slots i bound <;> specialize slots i bound <;>
    simp only [agreesAt, List.getElem?_append (Nat.lt_of_lt_of_le bound p),
      List.getElem?_append (Nat.lt_of_lt_of_le bound q)] at slots ⊢ <;> exact slots

theorem forwardedSlots (n : Nat) (ps qs : Formals) (args : List Core2.Argument) :
    capturePrefix n ps qs = true ↔ ∀ i, i < n →
      (forward n ++ args)[i]? = some (.lend (.Via i [])) ∧ agreesAt ps qs i := by
  rw [capturePrefixSpec]
  refine ⟨fun slots i bound => ⟨?_, slots i bound⟩, fun slots i bound => (slots i bound).2⟩
  -- range.loop prepends the indices below k, leaving the accumulator after them.
  have range : ∀ k acc, (List.range.loop k acc)[i]? =
      if i < k then some i else acc[i-k]? := by
    intro k
    induction k with
    | zero => intro acc; simp [List.range.loop, Nat.not_lt_zero]
    | succ k ih =>
      intro acc
      rw [List.range.loop, ih]
      split
      · rw [if_pos (by omega : i < k+1)]
      · split
        · have : i = k := by omega
          subst i
          simp
        · rw [show i - k = (i - (k+1)) + 1 by omega]
          simp
  have found : (List.range n)[i]? = some i := by rw [List.range, range, if_pos bound]
  have mapped : (forward n)[i]? = some (.lend (.Via i [])) := by
    rw [forward, List.getElem?_map, found]; rfl
  rw [List.getElem?_append (List.getElem?_eq_some.mp mapped).1, mapped]

theorem passageIff (g : Program) (f : Activation) (stack : List Saved) (body : List Nat)
    (recv fn : Nat) (caps : List access) (args : List Core2.Argument) (dst : Sink)
    (d : Core2.Definition) (entry : Nat) (lifted : Core2.Definition) (target : Nat)
    (receiver : g.functions[recv]? = some (d,entry)) (callee : g.functions[fn]? = some (lifted,target)) :
    dispatchNode g f stack (.passCallback body recv fn caps args dst) =
      .next ⟨f, stack, .compute (.call recv (caps.map Core2.Argument.lend ++ args)) (.carry fn caps.length dst)⟩ ↔
    publicSink dst = true ∧ ownedSignature d = true ∧ ownedSignature lifted = true ∧
    (∀ i, i < caps.length → agreesAt d.parameters lifted.parameters i) ∧
    receiverOk g caps.length body entry = true := by
  simp only [dispatchNode, receiver, callee]
  split <;> rename_i guard <;>
    simp only [Bool.and_eq_true, capturePrefixSpec, and_assoc] at guard
  · exact iff_of_true rfl guard
  · exact iff_of_false (fun h => h) guard

def mixed : Formals := [(.byBorrow,intTy), (.byMut,.record intTy (.record (.unit ()) intTy))]

theorem mixedSuffixes : capturePrefix 2 (mixed ++ [(.byTake,intTy)])
    (mixed ++ [(.byBorrow,.unit ()), (.byTake,intTy)]) = true := rfl

theorem boundaryCases : capturePrefix 0 [] mixed = true ∧
    capturePrefix 2 [(.byBorrow,intTy)] mixed = false ∧ capturePrefix 2 mixed [(.byBorrow,intTy)] = false ∧
    capturePrefix 3 mixed mixed = false ∧
    capturePrefix 3 (mixed ++ [(.byTake,intTy)]) (mixed ++ [(.byTake,intTy)]) = false :=
  ⟨rfl,rfl,rfl,rfl,rfl⟩

theorem laterMismatch : let shared : Formals := [(.byBorrow,intTy), (.byBorrow,.record intTy (.record (.unit ()) intTy))]
    capturePrefix 2 mixed shared = false ∧ capturePrefix 2 shared mixed = false ∧
    capturePrefix 2 mixed [(.byBorrow,intTy), (.byMut,.record intTy (.record intTy intTy))] = false :=
  ⟨rfl,rfl,rfl⟩

end Core0.CapturePrefix
