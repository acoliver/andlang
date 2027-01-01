import Pilot.BackfillGraphCheckInference
import Pilot.BackfillModular
import Pilot.BackfillCallCases

set_option autoImplicit false

namespace Core0.GraphCheck
open Pilot.Memory Pilot.Ownership CallGraph Modular
open Core2 (Scope Definition calleeLayout calleeScope inputsOk emptyScope)
open CapturePrefix (shapeEqSpec)

def factEqB : Fact → Fact → Bool
  | .int x, .int y | .unit x, .unit y => x == y
  | .record l r, .record a b => factEqB l a && factEqB r b
  | _, _ => false

theorem factEqBSpec (a b : Fact) (h : factEqB a b = true) : a = b := by
  induction a generalizing b with
  | int | unit => cases b <;> simp_all [factEqB]
  | record l r il ir =>
    cases b <;> simp only [factEqB, Bool.and_eq_true] at h <;> try contradiction
    rw [il _ h.1, ir _ h.2]

def factsEqB : Facts → Facts → Bool
  | [], [] => true
  | a :: F, b :: G => factEqB a b && factsEqB F G
  | _, _ => false

theorem factsEqBSpec (F G : Facts) (h : factsEqB F G = true) : F = G := by
  induction F generalizing G with
  | nil => cases G <;> first | rfl | contradiction
  | cons a F ih =>
    cases G <;> simp only [factsEqB, Bool.and_eq_true] at h <;> try contradiction
    rw [factEqBSpec _ _ h.1, ih _ h.2]

abbrev Row := Nat × Facts

def present (rows : List Row) (q : Nat) (G : Facts) : Bool :=
  rows.any fun r => r.1 == q && factsEqB r.2 G

theorem presentIn (rows : List Row) (q : Nat) (G : Facts) (h : present rows q G = true) :
    (q,G) ∈ rows := by
  simp only [present, List.any_eq_true, Bool.and_eq_true, beq_iff_eq] at h
  obtain ⟨⟨p,F⟩, mem, eq, fs⟩ := h
  rw [← eq, ← factsEqBSpec _ _ fs]
  exact mem

def sinkOk (d : Definition) (rows : List Row) (k : Sink) (t : Ty) (G : Facts) : Bool :=
  match k with
  | .ignore q => present rows q G
  | .store a q => match symWrite d G a t with
    | some H => present rows q H
    | none => false
  | .test y n => shapeEq t intTy && present rows y G && present rows n G
  | .give => match d.returns with
    | .owned u => shapeEq t u
    | _ => false
  | _ => false

def nodeOk (g : Program) (d : Definition) (rows : List Row) (r : Row) : Bool :=
  match g.code r.1 with
  | some (.eval (.atom e) k) => match symAtom d r.2 e with
    | some (t,H) => sinkOk d rows k t H
    | none => false
  | _ => false

def validateFn (g : Program) (d : Definition) (pc : Nat) (rows : List Row) : Bool :=
  present rows pc (Core2.entryFacts d) && rows.all (nodeOk g d rows)

theorem sinkPublic (d : Definition) (rows : List Row) (k : Sink) (t : Ty) (G : Facts)
    (h : sinkOk d rows k t G = true) : publicSink k = true := by
  cases k <;> first | rfl | contradiction

section Function
variable (g : Program) (d : Definition) (rows : List Row) (P : Facts) (c : Scope)
  (gs : List (Option Core1.Grant)) (s : Saved) (tail : List Saved)

def frame : Activation := ⟨calleeLayout P.length d, calleeScope c gs, [], Live.empty⟩

def atFrame (ph : Phase) : Control := ⟨frame d P c gs, s :: tail, ph⟩

inductive LocalInv : Control → Facts → Prop where
  | lAt (pc G) : (pc,G) ∈ rows → LocalInv (atFrame d P c gs s tail (.atPc pc)) (P ++ G)
  | lCompute (e k G t H) : symAtom d G e = some (t,H) → sinkOk d rows k t H = true →
      LocalInv (atFrame d P c gs s tail (.compute (.atom e) k)) (P ++ G)
  | lDeliver (v k G) : sinkOk d rows k (shape v) G = true →
      LocalInv (atFrame d P c gs s tail (.deliver v k)) (P ++ G)
  | lReturn (v t G) : d.returns = .owned t → shape v = t →
      LocalInv (atFrame d P c gs s tail (.unwind (.ret v) [])) (P ++ G)

theorem localStable (inputs : inputsOk P c d gs) (sig : s.signature = d)
    (nodes : rows.all (nodeOk g d rows) = true) (D : Domain) :
    stable g D impossible (ResultAt P s tail) (LocalInv d rows P c gs s tail) := by
  intro k F inv
  unfold obligation
  cases inv with
  | lAt pc G mem =>
    have ok := List.all_eq_true.mp nodes _ mem
    simp only [nodeOk] at ok
    split at ok <;> try contradiction
    rename_i e dst code
    split at ok <;> try contradiction
    rename_i t H checked
    simp only [decode, atFrame, code, dispatchNode, nodeStep, sinkPublic _ _ _ _ _ ok, if_true,
      route, Effects.checks]
    exact .lCompute e dst G t H checked ok
  | lCompute e k G t H checked sink =>
    refine ⟨P, G, t, H, rfl, rfl, symAtomSound P c d gs G e t H inputs checked, ?_⟩
    intro v sh _
    exact LocalInv.lDeliver v k H (by rw [sh]; exact sink)
  | lDeliver v k G sink =>
    cases k <;> simp only [sinkOk] at sink <;> try contradiction
    case ignore q => exact LocalInv.lAt q G (presentIn _ _ _ sink)
    case store a q =>
      split at sink <;> try contradiction
      rename_i H w
      exact ⟨P, G, H, rfl, rfl, symWriteSound P c d gs G a _ H inputs w,
        LocalInv.lAt q H (presentIn _ _ _ sink)⟩
    case test y n =>
      simp only [Bool.and_eq_true, shapeEqSpec] at sink
      obtain ⟨⟨sh, yes⟩, no⟩ := sink
      cases v with
      | int z =>
        apply LocalInv.lAt _ G
        split
        · exact presentIn _ _ _ no
        · exact presentIn _ _ _ yes
      | unit | record => cases sh
    case give =>
      split at sink <;> try contradiction
      exact LocalInv.lReturn v _ G (by assumption) ((shapeEqSpec _ _).mp sink)
  | lReturn v t G ret sh =>
    change Effects.checks _ (route _ _ _ _ (returnStep (frame d P c gs) (s :: tail) (.ret v)) _)
      (returnStep (frame d P c gs) (s :: tail) (.ret v)) (P ++ G)
    simp only [returnStep, sig, ret, sh, shapeEqRefl, if_true, route, Effects.checks, frame, calleeLayout]
    refine ⟨by rw [List.length_append]; exact Nat.le_add_right _ _, ?_⟩
    rw [List.take_left]
    exact .byValue t v (by rw [sig, ret]) sh

end Function

theorem validatedFunction (g : Program) (d : Definition) (pc : Nat) (rows : List Row) (D : Domain)
    (valid : validateFn g d pc rows = true) : functionOk g D d pc := by
  intro P c gs s tail _ inputs sig _ _
  rw [validateFn, Bool.and_eq_true] at valid
  exact ⟨LocalInv d rows P c gs s tail, .lAt pc _ (presentIn _ _ _ valid.1),
    localStable g d rows P c gs s tail inputs sig valid.2 D⟩

end Core0.GraphCheck
