import Pilot.BackfillGraphCheckProofs

set_option autoImplicit false

namespace Core0.GraphCheck
open Pilot.Memory Pilot.Ownership CallGraph Modular
open Core2 (Definition emptyScope inputsOk)
open CapturePrefix (shapeEqSpec)

def specOf (t : Ty) (G : Facts) : Spec := fun v F => shape v = t ∧ F = G

def mainD (t : Ty) : Definition := ⟨[], .owned t, [], .skip, .returnOwned (.atom (.lit (.unit ())))⟩

def mainSinkOk (t0 : Ty) (G0 : Facts) (rows : List Row) (k : Sink) (t : Ty) (G : Facts) : Bool :=
  match k with
  | .give => shapeEq t t0 && factsEqB G G0
  | _ => sinkOk (mainD t0) rows k t G

def mainNodeOk (g : Program) (t0 : Ty) (G0 : Facts) (rows : List Row) (r : Row) : Bool :=
  match g.code r.1 with
  | some (.eval (.atom e) k) => match symAtom (mainD t0) r.2 e with
    | some (t,H) => mainSinkOk t0 G0 rows k t H
    | none => false
  | _ => false

theorem mainInputs (t0 : Ty) : inputsOk [] emptyScope (mainD t0) [] := by
  refine ⟨?_, ?_, ?_⟩
  · intro g mem; cases mem
  · intro guard mem; cases mem
  · intro n pm t m h; simp [mainD] at h

def top (ph : Phase) : Control := ⟨⟨Core1.mainLayout, emptyScope, [], Live.empty⟩, [], ph⟩

inductive MainInv (t0 : Ty) (G0 : Facts) (rows : List Row) : Control → Facts → Prop where
  | mAt (pc G) : (pc,G) ∈ rows → MainInv t0 G0 rows (top (.atPc pc)) G
  | mCompute (e k G t H) : symAtom (mainD t0) G e = some (t,H) → mainSinkOk t0 G0 rows k t H = true →
      MainInv t0 G0 rows (top (.compute (.atom e) k)) G
  | mDeliver (v k G) : mainSinkOk t0 G0 rows k (shape v) G = true →
      MainInv t0 G0 rows (top (.deliver v k)) G
  | mReturn (v) : shape v = t0 → MainInv t0 G0 rows (top (.unwind (.ret v) [])) G0

theorem mainStable (g : Program) (t0 : Ty) (G0 : Facts) (rows : List Row)
    (nodes : rows.all (mainNodeOk g t0 G0 rows) = true) (D : Domain) :
    stable g D (specOf t0 G0) root (MainInv t0 G0 rows) := by
  intro k G inv
  unfold obligation
  cases inv with
  | mAt pc G mem =>
    have ok := List.all_eq_true.mp nodes _ mem
    simp only [mainNodeOk] at ok
    split at ok <;> try contradiction
    rename_i e dst code
    split at ok <;> try contradiction
    rename_i t H checked
    have pub : publicSink dst = true := by cases dst <;> first | rfl | contradiction
    simp only [decode, top, code, dispatchNode, nodeStep, pub, if_true, route, Effects.checks]
    exact .mCompute e dst G t H checked ok
  | mCompute e k G t H checked sink =>
    refine ⟨[], G, t, H, rfl, rfl, symAtomSound _ _ _ _ G e t H (mainInputs t0) checked, ?_⟩
    intro v sh _
    exact MainInv.mDeliver v k H (by rw [sh]; exact sink)
  | mDeliver v k G sink =>
    cases k <;> simp only [mainSinkOk, sinkOk] at sink <;> try contradiction
    case ignore q => exact MainInv.mAt q G (presentIn _ _ _ sink)
    case store a q =>
      split at sink <;> try contradiction
      rename_i H w
      exact ⟨[], G, H, rfl, rfl, symWriteSound _ _ _ _ G a _ H (mainInputs t0) w,
        MainInv.mAt q H (presentIn _ _ _ sink)⟩
    case test y n =>
      simp only [Bool.and_eq_true, shapeEqSpec] at sink
      obtain ⟨⟨sh, yes⟩, no⟩ := sink
      cases v with
      | int z =>
        apply MainInv.mAt _ G
        split
        · exact presentIn _ _ _ no
        · exact presentIn _ _ _ yes
      | unit | record => cases sh
    case give =>
      rw [Bool.and_eq_true, shapeEqSpec] at sink
      have eq := factsEqBSpec _ _ sink.2
      subst G
      exact MainInv.mReturn v sink.1
  | mReturn v sh => exact ⟨sh, rfl⟩

def validate (g : Program) (evidence : List (List Row)) (pc : Nat) (F0 : Facts)
    (mainRows : List Row) (t0 : Ty) (G0 : Facts) : Bool :=
  evidence.length == g.functions.length &&
    (g.functions.zip evidence).all (fun ((d,q),rows) => validateFn g d q rows) &&
    present mainRows pc F0 && mainRows.all (mainNodeOk g t0 G0 mainRows)

universe u v in
theorem inCombineLeft {A : Type u} {B : Type v} (l : List A) (r : List B) (x : A)
    (mem : x ∈ l) (len : l.length = r.length) : ∃ y, (x,y) ∈ l.zip r := by
  induction l generalizing r with
  | nil => cases mem
  | cons a l ih =>
    cases r with
    | nil => contradiction
    | cons b r =>
      rcases List.mem_cons.mp mem with eq | rest
      · exact ⟨b, by simp [eq]⟩
      · obtain ⟨y, hy⟩ := ih r rest (Nat.succ.inj len)
        exact ⟨y, List.mem_cons_of_mem _ hy⟩

theorem validatedCertified (g : Program) (evidence : List (List Row)) (pc : Nat) (F0 : Facts)
    (mainRows : List Row) (t0 : Ty) (G0 : Facts)
    (valid : validate g evidence pc F0 mainRows t0 G0 = true) : certified g (specOf t0 G0) pc F0 := by
  simp only [validate, Bool.and_eq_true, beq_iff_eq] at valid
  obtain ⟨⟨⟨len, fns⟩, here⟩, nodes⟩ := valid
  apply Modular.link g Modular.any
  · intro d q mem
    obtain ⟨rows, hr⟩ := inCombineLeft _ _ _ mem len.symm
    exact validatedFunction g d q rows Modular.any (List.all_eq_true.mp fns _ hr)
  · exact ⟨MainInv t0 G0 mainRows, .mAt pc F0 (presentIn _ _ _ here),
      mainStable g t0 G0 mainRows nodes Modular.any⟩

namespace Controls

def bump := CallCases.descriptor [(.byMut,intTy)] (.owned intTy)
def x : place := (0,[])
def nodes : List Node := [
  .eval (.atom (.lit (.int 5))) (.store (.Owner x) 1),
  .eval (.atom (.copyInt (.Owner x))) (.test 2 3),
  .eval (.atom (.move x)) .give,
  .eval (.atom (.move x)) .give,
  .eval (.atom (.copyInt (.Via 0 []))) (.store (.Via 0 []) 5),
  .eval (.atom (.lit (.int 1))) .give]
def graph : Program := ⟨[(bump,4)], nodes.get?, Function.const Nat none⟩
def fnRows : List Row := [(4,[.int false]), (5,[.int false])]
def mainRows : List Row := [(0,[.int false]), (1,[.int true]), (2,[.int true]), (3,[.int true])]

theorem accepted : validate graph [fnRows] 0 [.int false] mainRows intTy [.int false] = true := rfl

theorem certifiedGraph : certified graph (specOf intTy [.int false]) 0 [.int false] :=
  validatedCertified _ _ _ _ _ _ _ accepted

theorem runs : CallCases.run graph CallCases.never [emptyCells intTy] =
    some (.done (.int 5) [emptyCells intTy] []) := rfl

theorem readBeforeWrite : validate ⟨[(bump,4)], fun pc =>
    (Node.eval (.atom (.copyInt (.Owner x))) (.store (.Owner x) 1) :: nodes.drop 1)[pc]?,
    fun _ => none⟩ [fnRows] 0 [.int false] mainRows intTy [.int false] = false := rfl

theorem sharedWrite : validate ⟨[(CallCases.descriptor [(.byBorrow,intTy)] (.owned intTy),4)],
    fun pc => nodes[pc]?, fun _ => none⟩ [fnRows] 0 [.int false] mainRows intTy [.int false] = false := rfl

theorem missingTable : validate graph [] 0 [.int false] mainRows intTy [.int false] = false := rfl

theorem wrongFinalFacts : validate graph [fnRows] 0 [.int false] mainRows intTy [.int true] = false := rfl

theorem wrongResultShape : validate graph [fnRows] 0 [.int false] mainRows (.unit ()) [.int false] = false := rfl

end Controls
end Core0.GraphCheck
