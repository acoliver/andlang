import Pilot.BackfillGraphCallFrame
import Pilot.BackfillGraphCheckMain

set_option autoImplicit false

namespace Core0.GraphCall
open Pilot.Memory Pilot.Ownership CallGraph Modular GraphCheck
open Core2 (Definition emptyScope calleeLayout)
open CapturePrefix (shapeEqSpec)

def giveFn (d : Definition) (t : Ty) (_G : Facts) : Bool :=
  match d.returns with
  | .owned u => shapeEq t u
  | _ => false

def validateFn2 (g : Program) (d : Definition) (pc : Nat) (rows : List Row) : Bool :=
  GraphCheck.present rows pc (Core2.entryFacts d) && rows.all (node2Ok g d rows (giveFn d))

theorem validatedFn2 (g : Program) (d : Definition) (pc : Nat) (rows : List Row)
    (valid : validateFn2 g d pc rows = true) : functionOk g Modular.any d pc := by
  intro P c gs s tail _ inputs sig _ _
  rw [validateFn2, Bool.and_eq_true] at valid
  refine ⟨Inv g d rows P c gs (s :: tail) (giveFn d), .iAt pc _ (presentIn _ _ _ valid.1),
    frameStable g d rows P c gs (s :: tail) (giveFn d) _ _ inputs valid.2 ?_⟩
  intro v G X give
  unfold giveFn at give
  split at give <;> try contradiction
  rename_i t ret
  have sh := (shapeEqSpec _ _).mp give
  simp only [returnStep, sig, ret, sh, shapeEqRefl, if_true, route, Effects.checks, fr, I0, calleeLayout]
  refine ⟨by rw [List.length_append]; exact Nat.le_add_right _ _, ?_⟩
  rw [List.take_left]
  exact .byValue t v (by rw [sig,ret]) sh

def giveMain (t0 : Ty) (G0 : Facts) (t : Ty) (G : Facts) := shapeEq t t0 && factsEqB G G0

def validate2 (g : Program) (evidence : List (List Row)) (pc : Nat) (F0 : Facts)
    (mainRows : List Row) (t0 : Ty) (G0 : Facts) : Bool :=
  evidence.length == g.functions.length &&
    (g.functions.zip evidence).all (fun ((d,q),rows) => validateFn2 g d q rows) &&
    GraphCheck.present mainRows pc F0 && mainRows.all (node2Ok g (mainD t0) mainRows (giveMain t0 G0))

theorem validated2Certified (g : Program) (evidence : List (List Row)) (pc : Nat) (F0 : Facts)
    (mainRows : List Row) (t0 : Ty) (G0 : Facts)
    (valid : validate2 g evidence pc F0 mainRows t0 G0 = true) : certified g (specOf t0 G0) pc F0 := by
  simp only [validate2, Bool.and_eq_true, beq_iff_eq] at valid
  obtain ⟨⟨⟨len,fns⟩,here⟩,nodes⟩ := valid
  apply Modular.link g Modular.any
  · intro d q mem
    obtain ⟨rows,hr⟩ := inCombineLeft _ _ _ mem len.symm
    exact validatedFn2 g d q rows (List.all_eq_true.mp fns _ hr)
  · refine ⟨Inv g (mainD t0) mainRows [] emptyScope [] [] (giveMain t0 G0),
      .iAt pc F0 (presentIn _ _ _ here),
      frameStable g (mainD t0) mainRows [] emptyScope [] [] (giveMain t0 G0) _ _ (mainInputs t0) nodes ?_⟩
    intro v G _ give
    simp only [giveMain, Bool.and_eq_true, shapeEqSpec] at give
    exact ⟨give.1, factsEqBSpec _ _ give.2⟩

namespace Controls

def bump := CallCases.descriptor [(.byMut,intTy),(.byTake,intTy)] (.owned intTy)
def pair := CallCases.descriptor [(.byMut,intTy),(.byMut,intTy)] (.owned intTy)
def x : place := (0,[])
def y : place := (1,[])
def call0 : Node := .eval (.call 0 [.lend (.Owner x), .takeLiteral (.int 3)]) (.store (.Owner y) 2)
def body (at1 : Node) : List Node := [
  .eval (.atom (.lit (.int 5))) (.store (.Owner x) 1),
  at1,
  .eval (.atom (.copyInt (.Owner y))) .give,
  .eval (.atom (.move (1,[]))) (.store (.Via 0 []) 4),
  .eval (.atom (.lit (.int 7))) .give,
  .eval (.atom (.lit (.int 0))) .give]
def graphWith (functions : List (Definition × Nat)) (at1 : Node) : Program :=
  ⟨functions, (body at1).get?, fun _ => none⟩
def fns : List (Definition × Nat) := [(bump,3),(pair,5)]
def graph := graphWith fns call0
def evidence : List (List Row) :=
  [[(3,[.int false,.int true]), (4,[.int false,.int false])], [(5,[.int false,.int false])]]
def mainRows : List Row :=
  [(0,[.int false,.int false]), (1,[.int true,.int false]), (2,[.int true,.int true])]
def check (g : Program) := validate2 g evidence 0 [.int false,.int false] mainRows intTy [.int true,.int true]

theorem accepted : check graph = true := rfl

theorem certifiedGraph : certified graph (specOf intTy [.int true,.int true]) 0 [.int false,.int false] :=
  validated2Certified _ _ _ _ _ _ _ accepted

theorem runs : CallCases.run graph CallCases.never [emptyCells intTy,emptyCells intTy] =
    some (.done (.int 7) [occupied (.int 3),occupied (.int 7)] []) := rfl

theorem moveWhileLent :
    check (graphWith fns (.eval (.call 0 [.lend (.Owner x),.takeMove x]) (.store (.Owner y) 2))) = false := rfl

theorem lendUninitialized :
    check (graphWith fns (.eval (.call 0 [.lend (.Owner y),.takeLiteral (.int 3)]) (.store (.Owner y) 2))) = false := rfl

theorem aliasedExclusive :
    check (graphWith fns (.eval (.call 1 [.lend (.Owner x),.lend (.Owner x)]) (.store (.Owner y) 2))) = false := rfl

def rowsY : List Row :=
  [(0,[.int false,.int true]), (1,[.int true,.int true]), (2,[.int true,.int true])]
def checkY (g : Program) := validate2 g evidence 0 [.int false,.int true] rowsY intTy [.int true,.int true]

theorem aliasBoundary :
    checkY (graphWith fns (.eval (.call 1 [.lend (.Owner x),.lend (.Owner y)]) (.store (.Owner y) 2))) = true ∧
    checkY (graphWith fns (.eval (.call 1 [.lend (.Owner x),.lend (.Owner x)]) (.store (.Owner y) 2))) = false :=
  ⟨rfl,rfl⟩

theorem moveBoundary :
    checkY (graphWith fns (.eval (.call 0 [.lend (.Owner x),.takeMove y]) (.store (.Owner y) 2))) = true ∧
    checkY (graphWith fns (.eval (.call 0 [.lend (.Owner x),.takeMove x]) (.store (.Owner y) 2))) = false :=
  ⟨rfl,rfl⟩

theorem sharedCalleeWrite :
    check (graphWith [(CallCases.descriptor [(.byBorrow,intTy),(.byTake,intTy)] (.owned intTy),3),
      (pair,5)] call0) = false := rfl

end Controls
end Core0.GraphCall
