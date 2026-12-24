import Pilot.BackfillGraphRegionFrame

set_option autoImplicit false
namespace Core0.GraphRegion
open Pilot.Memory Pilot.Ownership CallGraph Modular GraphCheck GraphForward GraphScope
open Core2 (Definition emptyScope calleeLayout)
open CapturePrefix (shapeEqSpec)

def validate5Fn (g : Program) (d : Definition) (entry : Nat) (rows : List Row5) : Bool :=
  present5 rows entry (Core2.entryFacts d) [] && rows.all (node5Ok g d rows (give3Fn d))

theorem validated5Fn (g : Program) (d : Definition) (entry : Nat) (rows : List Row5)
    (checked : validate5Fn g d entry rows = true) : functionOk g disj d entry := by
  intro P c gs s tail dg inputs sig _ _
  rw [validate5Fn,Bool.and_eq_true] at checked
  refine ⟨Inv5 g d rows P c gs (s :: tail) (give3Fn d), .rAt entry _ [] (present5In _ _ _ _ checked.1),
    frame5Stable g d rows P c gs (s :: tail) (give3Fn d) _ _ inputs dg checked.2 ?_⟩
  intro v G X give
  unfold give3Fn at give
  split at give <;> try contradiction
  rename_i t ret
  have sh := (shapeEqSpec _ _).mp give
  simp only [returnStep,sig,ret,sh,shapeEqRefl,if_true,route,Effects.checks,frame5,I5,calleeLayout]
  refine ⟨by rw [List.length_append]; exact Nat.le_add_right _ _, ?_⟩
  rw [List.take_left]
  exact .byValue t v (by rw [sig,ret]) sh

def validate5 (g : Program) (evidence : List (List Row5)) (pc : Nat) (F0 : Facts)
    (mainRows : List Row5) (t0 : Ty) (G0 : Facts) : Bool :=
  evidence.length == g.functions.length &&
    (g.functions.zip evidence).all (fun ((d,q),rows) => validate5Fn g d q rows) &&
    present5 mainRows pc F0 [] && mainRows.all (node5Ok g (mainD t0) mainRows (give3Main t0 G0))

theorem validated5Certified (g : Program) (evidence : List (List Row5)) (pc : Nat) (F0 : Facts)
    (mainRows : List Row5) (t0 : Ty) (G0 : Facts)
    (checked : validate5 g evidence pc F0 mainRows t0 G0 = true) : certified g (specOf t0 G0) pc F0 := by
  simp only [validate5,Bool.and_eq_true,beq_iff_eq] at checked
  obtain ⟨⟨⟨len,fns⟩,here⟩,nodes⟩ := checked
  apply Modular.link g disj
  · intro d q mem
    obtain ⟨rows,hr⟩ := inCombineLeft _ _ _ mem len.symm
    exact validated5Fn g d q rows (List.all_eq_true.mp fns _ hr)
  · have dg : disjointGrants [] := by simp [disjointGrants]
    refine ⟨Inv5 g (mainD t0) mainRows [] emptyScope [] [] (give3Main t0 G0),
      .rAt pc F0 [] (present5In _ _ _ _ here),
      frame5Stable g (mainD t0) mainRows [] emptyScope [] [] (give3Main t0 G0) _ _ (mainInputs t0) dg nodes ?_⟩
    intro v G _ give
    simp only [give3Main,Bool.and_eq_true,shapeEqSpec] at give
    exact ⟨give.1,factsEqBSpec _ _ give.2⟩

namespace Controls

def inc := CallCases.descriptor [(.byMut,intTy),(.byTake,intTy)] (.owned intTy)
def x : place := (0,[])
def y : place := (1,[])
def body (lend : access) : List Node := [
  .eval (.atom (.lit (.int 5))) (.store (.Owner x) 1),
  .openRegion .block 2,
  .borrow .Exclusive (.Owner x) 3,
  .eval (.call 0 [.lend lend,.takeLiteral (.int 4)]) (.store (.Owner y) 4),
  .endChild 5,
  .fallTo 6,
  .fallTo 7,
  .eval (.atom (.copyInt (.Owner x))) .give,
  .eval (.atom (.copyInt (.Owner (1,[])))) (.store (.Via 0 []) 9),
  .eval (.atom (.copyInt (.Via 0 []))) .give]
def graphWith (lend : access) : Program := ⟨[(inc,8)],(body lend).get?,fun _ => none⟩
def graph := graphWith (.Via 0 [])
def child := Level.lChild .Exclusive (.loc x) ⟨[],.loc x⟩ [(.Exclusive,.loc x)]
def evidence : List (List Row5) := [[((8,Core2.entryFacts inc),[]),((9,Core2.entryFacts inc),[])]]
def mainRows : List Row5 := [
  ((0,[.int false,.int false]),[]),
  ((1,[.int true,.int false]),[]),
  ((2,[.int true,.int false]),[.lOpen .block]),
  ((3,[.int true,.int false]),[child,.lOpen .block]),
  ((4,[.int true,.int true]),[child,.lOpen .block]),
  ((5,[.int true,.int true]),[.lHidden,.lOpen .block]),
  ((6,[.int true,.int true]),[.lOpen .block]),
  ((7,[.int true,.int true]),[])]
def check (g : Program) (rows : List Row5) :=
  validate5 g evidence 0 [.int false,.int false] rows intTy [.int true,.int true]

theorem accepted : check graph mainRows = true := by rfl

theorem certifiedGraph : certified graph (specOf intTy [.int true,.int true]) 0 [.int false,.int false] :=
  validated5Certified _ _ _ _ _ _ _ accepted

theorem runs : CallCases.run graph CallCases.never [emptyCells intTy,emptyCells intTy] =
    some (.done (.int 4) [occupied (.int 4),occupied (.int 4)] []) := rfl

theorem borrowBoundary : check (graphWith (.Via 0 [])) mainRows = true ∧
    check (graphWith (.Owner x)) mainRows = false := ⟨accepted,by rfl⟩

theorem levelsChecked : check graph (mainRows.map fun r => if r.1.1 == 3 then
      ((3,[.int true,.int false]),[.lOpen .block]) else r) = false ∧
    check graph (mainRows.map fun r => if r.1.1 == 5 then
      ((5,[.int true,.int true]),[child,.lOpen .block]) else r) = false := ⟨by rfl,by rfl⟩

theorem needsRegions : GraphNested.validate4 graph (evidence.map (List.map Prod.fst)) 0 [.int false,.int false]
    (mainRows.map Prod.fst) intTy [.int true,.int true] = false := by rfl

end Controls
end Core0.GraphRegion
