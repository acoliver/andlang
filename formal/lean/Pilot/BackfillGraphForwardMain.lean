import Pilot.BackfillGraphForwardFrame

set_option autoImplicit false

namespace Core0.GraphForward
open Pilot.Memory Pilot.Ownership CallGraph Modular GraphCheck
open Core2 (Definition emptyScope calleeLayout)
open CapturePrefix (shapeEqSpec)

def give3Fn (d : Definition) (t : Ty) (_G : Facts) : Bool :=
  match d.returns with
  | .owned u => shapeEq t u
  | _ => false

def validate3Fn (g : Program) (d : Definition) (pc : Nat) (rows : List Row) : Bool :=
  GraphCheck.present rows pc (Core2.entryFacts d) && rows.all (node3Ok g d rows (give3Fn d))

theorem validated3Fn (g : Program) (d : Definition) (pc : Nat) (rows : List Row)
    (checked : validate3Fn g d pc rows = true) : functionOk g disj d pc := by
  intro P c gs s tail dg inputs sig _ _
  rw [validate3Fn,Bool.and_eq_true] at checked
  refine ⟨Inv3 g d rows P c gs (s :: tail) (give3Fn d), .jAt pc _ (presentIn _ _ _ checked.1),
    frame3Stable g d rows P c gs (s :: tail) (give3Fn d) _ _ inputs dg checked.2 ?_⟩
  intro v G X give
  unfold give3Fn at give
  split at give <;> try contradiction
  rename_i t ret
  have sh := (shapeEqSpec _ _).mp give
  simp only [returnStep,sig,ret,sh,shapeEqRefl,if_true,route,Effects.checks,fr3,I3,calleeLayout]
  refine ⟨by rw [List.length_append]; exact Nat.le_add_right _ _, ?_⟩
  rw [List.take_left]
  exact .byValue t v (by rw [sig,ret]) sh

def give3Main (t0 : Ty) (G0 : Facts) (t : Ty) (G : Facts) := shapeEq t t0 && factsEqB G G0

def validate3 (g : Program) (evidence : List (List Row)) (pc : Nat) (F0 : Facts)
    (mainRows : List Row) (t0 : Ty) (G0 : Facts) : Bool :=
  evidence.length == g.functions.length &&
    (g.functions.zip evidence).all (fun ((d,q),rows) => validate3Fn g d q rows) &&
    GraphCheck.present mainRows pc F0 && mainRows.all (node3Ok g (mainD t0) mainRows (give3Main t0 G0))

theorem validated3Certified (g : Program) (evidence : List (List Row)) (pc : Nat) (F0 : Facts)
    (mainRows : List Row) (t0 : Ty) (G0 : Facts)
    (checked : validate3 g evidence pc F0 mainRows t0 G0 = true) : certified g (specOf t0 G0) pc F0 := by
  simp only [validate3,Bool.and_eq_true,beq_iff_eq] at checked
  obtain ⟨⟨⟨len,fns⟩,here⟩,nodes⟩ := checked
  apply Modular.link g disj
  · intro d q mem
    obtain ⟨rows,hr⟩ := inCombineLeft _ _ _ mem len.symm
    exact validated3Fn g d q rows (List.all_eq_true.mp fns _ hr)
  · have dg : disjointGrants [] := by simp [disjointGrants]
    refine ⟨Inv3 g (mainD t0) mainRows [] emptyScope [] [] (give3Main t0 G0),
      .jAt pc F0 (presentIn _ _ _ here),
      frame3Stable g (mainD t0) mainRows [] emptyScope [] [] (give3Main t0 G0) _ _ (mainInputs t0) dg nodes ?_⟩
    intro v G _ give
    simp only [give3Main,Bool.and_eq_true,shapeEqSpec] at give
    exact ⟨give.1,factsEqBSpec _ _ give.2⟩

namespace Controls

def two (m : Core1.Passing) := CallCases.descriptor [(m,intTy),(m,intTy)] (.owned intTy)
def x : place := (0,[])
def y : place := (1,[])
def z : place := (2,[])
def body (at4 : Node) : List Node := [
  .eval (.atom (.lit (.int 5))) (.store (.Owner x) 1),
  .eval (.atom (.lit (.int 6))) (.store (.Owner y) 2),
  .eval (.call 0 [.lend (.Owner x),.lend (.Owner y)]) (.store (.Owner z) 3),
  .eval (.atom (.copyInt (.Owner x))) .give,
  at4,
  .eval (.atom (.lit (.int 7))) (.store (.Via 0 []) 6),
  .eval (.atom (.lit (.int 8))) (.store (.Via 1 []) 7),
  .eval (.atom (.lit (.int 1))) .give,
  .eval (.atom (.copyInt (.Via 0 []))) .give]
def graphWith (outer : Core1.Passing) (at4 : Node) : Program :=
  ⟨[(two outer,4),(two .byMut,5),(two .byBorrow,8)], (body at4).get?, fun _ => none⟩
def forwardTo (fn : Nat) (a b : access) : Node := .eval (.call fn [.lend a,.lend b]) .give
def graph := graphWith .byMut (forwardTo 1 (.Via 0 []) (.Via 1 []))
def twoRows (pc : Nat) : List Row := [(pc,[.int false,.int false])]
def evidence : List (List Row) := [twoRows 4,twoRows 5 ++ twoRows 6 ++ twoRows 7,twoRows 8]
def mainRows : List Row := [
  (0,[.int false,.int false,.int false]),(1,[.int true,.int false,.int false]),
  (2,[.int true,.int true,.int false]),(3,[.int true,.int true,.int true])]
def check (g : Program) :=
  validate3 g evidence 0 [.int false,.int false,.int false] mainRows intTy [.int true,.int true,.int true]

theorem accepted : check graph = true := rfl

theorem certifiedGraph : certified graph (specOf intTy [.int true,.int true,.int true])
    0 [.int false,.int false,.int false] := validated3Certified _ _ _ _ _ _ _ accepted

theorem runs : CallCases.run graph CallCases.never [emptyCells intTy,emptyCells intTy,emptyCells intTy] =
    some (.done (.int 7) [occupied (.int 7),occupied (.int 8),occupied (.int 1)] []) := rfl

theorem aliasBoundary :
    check (graphWith .byMut (forwardTo 1 (.Via 0 []) (.Via 0 []))) = false ∧
    check (graphWith .byMut (forwardTo 2 (.Via 0 []) (.Via 0 []))) = true := ⟨rfl,rfl⟩

theorem upgradeBoundary :
    check (graphWith .byBorrow (forwardTo 1 (.Via 0 []) (.Via 1 []))) = false ∧
    check (graphWith .byBorrow (forwardTo 2 (.Via 0 []) (.Via 1 []))) = true := ⟨rfl,rfl⟩

theorem callerAlias :
    check ⟨[(two .byMut,4),(two .byMut,5),(two .byBorrow,8)],
      ((body (forwardTo 1 (.Via 0 []) (.Via 1 []))).take 2 ++
        [Node.eval (.call 0 [.lend (.Owner x),.lend (.Owner x)]) (.store (.Owner z) 3)] ++
        (body (forwardTo 1 (.Via 0 []) (.Via 1 []))).drop 3).get?,fun _ => none⟩ = false := rfl

end Controls
end Core0.GraphForward
