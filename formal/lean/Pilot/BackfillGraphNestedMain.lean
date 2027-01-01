import Pilot.BackfillGraphNestedFrame

set_option autoImplicit false

namespace Core0.GraphNested
open Pilot.Memory Pilot.Ownership CallGraph Modular GraphCheck GraphForward
open Core2 (Definition emptyScope calleeLayout)
open CapturePrefix (shapeEqSpec)

def validate4Fn (g : Program) (d : Definition) (pc : Nat) (rows : List Row) : Bool :=
  GraphCheck.present rows pc (Core2.entryFacts d) && rows.all (node4Ok g d rows (give3Fn d))

theorem validated4Fn (g : Program) (d : Definition) (pc : Nat) (rows : List Row)
    (checked : validate4Fn g d pc rows = true) : functionOk g disj d pc := by
  intro P c gs s tail dg inputs sig _ _
  rw [validate4Fn,Bool.and_eq_true] at checked
  refine ⟨Inv4 g d rows P c gs (s :: tail) (give3Fn d), .qAt pc _ (presentIn _ _ _ checked.1),
    frame4Stable g d rows P c gs (s :: tail) (give3Fn d) _ _ inputs dg checked.2 ?_⟩
  intro v G X give
  unfold give3Fn at give
  split at give <;> try contradiction
  rename_i t ret
  have sh := (shapeEqSpec _ _).mp give
  simp only [returnStep,sig,ret,sh,shapeEqRefl,if_true,route,Effects.checks,frameL,I4,calleeLayout]
  refine ⟨by rw [List.length_append]; exact Nat.le_add_right _ _, ?_⟩
  rw [List.take_left]
  exact .byValue t v (by rw [sig,ret]) sh

def validate4 (g : Program) (evidence : List (List Row)) (pc : Nat) (F0 : Facts)
    (mainRows : List Row) (t0 : Ty) (G0 : Facts) : Bool :=
  evidence.length == g.functions.length &&
    (g.functions.zip evidence).all (fun ((d,q),rows) => validate4Fn g d q rows) &&
    GraphCheck.present mainRows pc F0 && mainRows.all (node4Ok g (mainD t0) mainRows (give3Main t0 G0))

theorem validated4Certified (g : Program) (evidence : List (List Row)) (pc : Nat) (F0 : Facts)
    (mainRows : List Row) (t0 : Ty) (G0 : Facts)
    (checked : validate4 g evidence pc F0 mainRows t0 G0 = true) : certified g (specOf t0 G0) pc F0 := by
  simp only [validate4,Bool.and_eq_true,beq_iff_eq] at checked
  obtain ⟨⟨⟨len,fns⟩,here⟩,nodes⟩ := checked
  apply Modular.link g disj
  · intro d q mem
    obtain ⟨rows,hr⟩ := inCombineLeft _ _ _ mem len.symm
    exact validated4Fn g d q rows (List.all_eq_true.mp fns _ hr)
  · have dg : disjointGrants [] := by simp [disjointGrants]
    refine ⟨Inv4 g (mainD t0) mainRows [] emptyScope [] [] (give3Main t0 G0),
      .qAt pc F0 (presentIn _ _ _ here),
      frame4Stable g (mainD t0) mainRows [] emptyScope [] [] (give3Main t0 G0) _ _ (mainInputs t0) dg nodes ?_⟩
    intro v G _ give
    simp only [give3Main,Bool.and_eq_true,shapeEqSpec] at give
    exact ⟨give.1,factsEqBSpec _ _ give.2⟩

namespace Controls

def put := CallCases.descriptor [(.byMut,intTy),(.byMut,intTy),(.byTake,intTy)] (.owned intTy)
def get := CallCases.descriptor [(.byBorrow,intTy)] (.owned intTy)
def x : place := (0,[])
def y : place := (1,[])
def z : place := (2,[])
def body (w : place) : List Node := [
  .eval (.atom (.lit (.int 5))) (.store (.Owner x) 1),
  .eval (.atom (.lit (.int 6))) (.store (.Owner y) 2),
  .eval (.call 0 [.lend (.Owner y),.lend (.Owner x),.takeExpr (.call 1 [.lend (.Owner w)])]) (.store (.Owner z) 3),
  .eval (.atom (.copyInt (.Owner x))) .give,
  .eval (.atom (.copyInt (.Owner (2,[])))) (.store (.Via 1 []) 5),
  .eval (.atom (.copyInt (.Via 0 []))) .give,
  .eval (.atom (.copyInt (.Via 0 []))) .give]
def graphWith (w : place) : Program := ⟨[(put,4),(get,6)], (body w).get?, fun _ => none⟩
def graph := graphWith y
def evidence : List (List Row) := [[(4,Core2.entryFacts put),(5,Core2.entryFacts put)],[(6,Core2.entryFacts get)]]
def mainRows : List Row := [
  (0,[.int false,.int false,.int false]),(1,[.int true,.int false,.int false]),
  (2,[.int true,.int true,.int false]),(3,[.int true,.int true,.int true])]
def check (g : Program) :=
  validate4 g evidence 0 [.int false,.int false,.int false] mainRows intTy [.int true,.int true,.int true]

theorem accepted : check graph = true := by rfl

theorem certifiedGraph : certified graph (specOf intTy [.int true,.int true,.int true])
    0 [.int false,.int false,.int false] := validated4Certified _ _ _ _ _ _ _ accepted

theorem runs : CallCases.run graph CallCases.never [emptyCells intTy,emptyCells intTy,emptyCells intTy] =
    some (.done (.int 6) [occupied (.int 6),occupied (.int 6),occupied (.int 6)] []) := rfl

theorem pendingBoundary : check (graphWith y) = true ∧ check (graphWith x) = false := ⟨accepted,by rfl⟩

theorem needsNesting : validate3 graph evidence 0 [.int false,.int false,.int false] mainRows intTy
    [.int true,.int true,.int true] = false := rfl
end Controls
end Core0.GraphNested
