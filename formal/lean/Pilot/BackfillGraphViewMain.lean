import Pilot.BackfillGraphViewFrame

set_option autoImplicit false
namespace Core0.GraphView
open Pilot.Memory Pilot.Ownership CallGraph Modular GraphCheck GraphForward GraphScope GraphRegion
open Core2 (Definition emptyScope calleeLayout)
open CapturePrefix (shapeEqSpec)

def validate6Fn (g : Program) (d : Definition) (entry : Nat) (rows : List Row5) : Bool :=
  present5 rows entry (Core2.entryFacts d) [] && rows.all (node6Ok g d rows (give3Fn d))

theorem validated6Fn (g : Program) (d : Definition) (entry : Nat) (rows : List Row5)
    (checked : validate6Fn g d entry rows = true) : functionOk g disj d entry := by
  intro P c gs s tail dg inputs sig gr compat
  rw [validate6Fn,Bool.and_eq_true] at checked
  refine ⟨Inv6 g d rows P c gs (s :: tail) (give3Fn d), .sAt entry _ [] (present5In _ _ _ _ checked.1),
    frame6Stable g d rows P c gs (s :: tail) (give3Fn d) _ _ inputs dg checked.2 ?_ ?_ ?_⟩
  · intro v G X give
    unfold give3Fn at give
    split at give <;> try contradiction
    rename_i t ret
    have sh := (shapeEqSpec _ _).mp give
    simp only [returnStep,sig,ret,sh,shapeEqRefl,if_true,route,Effects.checks,frame5,I5,calleeLayout]
    refine ⟨by rw [List.length_append]; exact Nat.le_add_right _ _, ?_⟩
    rw [List.take_left]
    exact .byValue t v (by rw [sig,ret]) sh
  · intro n fs G X ok
    have h := ok
    unfold viewOk at h
    split at h <;> try contradiction
    rename_i m t o ret
    simp only [compatible,sig,ret,gr] at compat
    obtain ⟨⟨q,dst⟩,caller⟩ := compat
    obtain ⟨sel,_,_,scopes⟩ := calleeView P c d gs n fs m t o inputs ret ok
    obtain ⟨D,scope⟩ := scopes s.caller.current
    simp only [returnStep,dst,sig,ret,gr,route,Effects.checks,frame5,I5,calleeLayout,Core1.handed,List.take_left]
    refine ⟨by rw [List.length_append]; exact Nat.le_add_right _ _,caller,sel,D,scope,?_⟩
    exact .byView m t o n fs q D (by rw [sig,ret]) dst (by rw [sig]; exact sel)
      (by rw [sig,gr]; exact scope)
  · intro ls n fs ok
    have h := ok
    unfold viewOk at h
    split at h <;> try contradiction
    rename_i m t o ret
    obtain ⟨_,_,⟨L,locks⟩,_⟩ := calleeView P c d gs n fs m t o inputs ret ok
    exact ⟨L,by simp only [nodeStep,sig,ret,gr,locks]⟩

def validate6 (g : Program) (evidence : List (List Row5)) (pc : Nat) (F0 : Facts)
    (mainRows : List Row5) (t0 : Ty) (G0 : Facts) : Bool :=
  evidence.length == g.functions.length &&
    (g.functions.zip evidence).all (fun ((d,q),rows) => validate6Fn g d q rows) &&
    present5 mainRows pc F0 [] && mainRows.all (node6Ok g (mainD t0) mainRows (give3Main t0 G0))

theorem validated6Certified (g : Program) (evidence : List (List Row5)) (pc : Nat) (F0 : Facts)
    (mainRows : List Row5) (t0 : Ty) (G0 : Facts)
    (checked : validate6 g evidence pc F0 mainRows t0 G0 = true) : certified g (specOf t0 G0) pc F0 := by
  simp only [validate6,Bool.and_eq_true,beq_iff_eq] at checked
  obtain ⟨⟨⟨len,fns⟩,here⟩,nodes⟩ := checked
  apply Modular.link g disj
  · intro d q mem
    obtain ⟨rows,hr⟩ := inCombineLeft _ _ _ mem len.symm
    exact validated6Fn g d q rows (List.all_eq_true.mp fns _ hr)
  · have dg : disjointGrants [] := by simp [disjointGrants]
    refine ⟨Inv6 g (mainD t0) mainRows [] emptyScope [] [] (give3Main t0 G0),
      .sAt pc F0 [] (present5In _ _ _ _ here),
      frame6Stable g (mainD t0) mainRows [] emptyScope [] [] (give3Main t0 G0) _ _ (mainInputs t0) dg nodes ?_ ?_ ?_⟩
    · intro v G _ give
      simp only [give3Main,Bool.and_eq_true,shapeEqSpec] at give
      exact ⟨give.1,factsEqBSpec _ _ give.2⟩
    · intro n fs G X ok
      contradiction
    · intro ls n fs ok
      contradiction

namespace Controls

def pairTy : Ty := .record intTy intTy
def pick := CallCases.descriptor [(.byMut,pairTy)] (.view .Exclusive intTy (.default false))
def x : place := (0,[])
def body (dst : access) (sel : path) : List Node := [
  .eval (.atom (.lit (.record (.int 3) (.int 4)))) (.store (.Owner x) 1),
  .eval (.call 0 [.lend (.Owner x)]) (.bindView 2),
  .eval (.atom (.lit (.int 7))) (.store dst 3),
  .fallTo 4,
  .eval (.atom (.copyInt (.Owner (0,[.Snd])))) .give,
  .returnView 0 sel]
def graphWith (dst : access) (sel : path) : Program := ⟨[(pick,5)],(body dst sel).get?,fun _ => none⟩
def graph := graphWith (.Via 0 []) [.Snd]
def view (f : field) := Level.lChild .Exclusive (.loc (0,[f])) ⟨[],.loc x⟩ [(.Exclusive,.loc x)]
def evidence : List (List Row5) := [[((5,Core2.entryFacts pick),[])]]
def init : Facts := [.record (.int true) (.int true)]
def mainRows : List Row5 := [
  ((0,[.record (.int false) (.int false)]),[]),((1,init),[]),
  ((2,init),[view .Fst]),((2,init),[view .Snd]),
  ((3,init),[view .Fst]),((3,init),[view .Snd]),((4,init),[])]
def check (g : Program) (rows : List Row5) :=
  validate6 g evidence 0 [.record (.int false) (.int false)] rows intTy init

theorem accepted : check graph mainRows = true := by rfl

theorem certifiedGraph : certified graph (specOf intTy init) 0 [.record (.int false) (.int false)] :=
  validated6Certified _ _ _ _ _ _ _ accepted

theorem runs : CallCases.run graph CallCases.never [emptyCells pairTy] =
    some (.done (.int 7) [.record (.int (some 3)) (.int (some 7))] []) := rfl

theorem viewBoundary : check (graphWith (.Via 0 []) [.Snd]) mainRows = true ∧
    check (graphWith (.Owner (0,[.Snd])) [.Snd]) mainRows = false := ⟨accepted,by rfl⟩

theorem everySelection : check graph (mainRows.filter fun r => !(listEqb levelEqb r.2 [view .Fst])) = false ∧
    check (graphWith (.Via 0 []) []) mainRows = false := ⟨by rfl,by rfl⟩

theorem needsViews : validate5 graph evidence 0 [.record (.int false) (.int false)] mainRows intTy init = false := by rfl

end Controls
end Core0.GraphView
