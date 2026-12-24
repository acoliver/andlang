import Pilot.BackfillGraphNestedMain

set_option autoImplicit false
namespace Core0.NestedLoans
open Pilot.Memory Pilot.Ownership CallGraph GraphForward GraphCheck GraphNested
open Core2 (Definition Expression Argument)
open Core1 (Formals)

-- Paths follow expression operands, never function bodies.
inductive ContainsCall (fn : Nat) (actuals : List Argument) : Expression → Prop where
  | hereCall : ContainsCall fn actuals (.call fn actuals)
  | belowCall (f args e) : Argument.takeExpr e ∈ args → ContainsCall fn actuals e →
      ContainsCall fn actuals (.call f args)

theorem atomContinuation (d0 : Definition) (Ss : Layers) (G : Facts) (a : Expr) (K : Kont)
    (ok : atomK d0 Ss G a K = true) : ∃ t H, K t H = true := by
  unfold atomK at ok
  split at ok <;> try contradiction
  exact ⟨_,_,ok⟩

private theorem argsFinish (g : Program) (d0 : Definition) (Ss : Layers) (ps : Formals)
    (args : List Argument) (G : Facts) (fin : Facts → Bool)
    (children : ∀ e, Argument.takeExpr e ∈ args → ∀ F K,
      evalOk g d0 Ss F e K = true → ∃ t H, K t H = true)
    (ok : argsWith (evalOk g d0 Ss) d0 Ss ps args G fin = true) : ∃ H, fin H = true := by
  induction args generalizing ps G with
  | nil =>
    cases ps with
    | nil => exact ⟨G,ok⟩
    | cons pt ps => obtain ⟨pm,t⟩ := pt; cases pm <;> contradiction
  | cons a args ih =>
    cases ps with
    | nil => contradiction
    | cons pt ps =>
      obtain ⟨pm,t⟩ := pt
      have tail := fun H => ih ps H (fun e h => children e (List.mem_cons_of_mem _ h))
      cases pm with
      | byBorrow | byMut => cases a <;> first | contradiction | exact tail G ok
      | byTake =>
        let next : Kont := fun u H => shapeEq u t && argsWith (evalOk g d0 Ss) d0 Ss ps args H fin
        have step : ∃ u H, next u H = true := by
          cases a with
          | lend => contradiction
          | takeMove q => exact atomContinuation d0 Ss G (.move q) next ok
          | takeLiteral v => exact atomContinuation d0 Ss G (.lit v) next ok
          | takeExpr e => exact children e (by simp) G next ok
        obtain ⟨u,H,h⟩ := step
        exact tail H ((Bool.and_eq_true _ _).mp h).2

theorem reachesContinuation (g : Program) (d0 : Definition) (Ss : Layers) (G : Facts) (e : Expression)
    (K : Kont) (check : evalOk g d0 Ss G e K = true) : ∃ t H, K t H = true := by
  cases eq : e <;> rw [eq] at check
  case atom a => rw [evalAtom] at check; exact atomContinuation d0 Ss G a K check
  case call f args =>
    rw [evalCall] at check
    split at check <;> try contradiction
    rename_i d _pc _lookup
    split at check <;> try contradiction
    rename_i t _ret
    split at check <;> try contradiction
    rename_i L _gs _plan
    rw [Bool.and_eq_true] at check
    have children := fun child (_h : Argument.takeExpr child ∈ args) F J =>
      reachesContinuation g d0 (L :: Ss) F child J
    obtain ⟨H,h⟩ := argsFinish g d0 (L :: Ss) d.parameters args G _ children check.2
    exact ⟨t,H,((Bool.and_eq_true _ _).mp h).2⟩
termination_by sizeOf e
decreasing_by
  have lt := List.sizeOf_lt_of_mem _h
  change sizeOf child < sizeOf e
  rw [eq]
  rw [Argument.takeExpr.sizeOf_spec] at lt
  rw [Expression.call.sizeOf_spec]
  omega

theorem checkedOperand (g : Program) (d0 : Definition) (Ss : Layers) (ps : Formals)
    (args : List Argument) (G : Facts) (fin : Facts → Bool) (e : Expression)
    (check : argsWith (evalOk g d0 Ss) d0 Ss ps args G fin = true)
    (member : Argument.takeExpr e ∈ args) : ∃ H K, evalOk g d0 Ss H e K = true := by
  induction args generalizing ps G with
  | nil => contradiction
  | cons a args ih =>
    cases ps with
    | nil => contradiction
    | cons pt ps =>
      obtain ⟨pm,t⟩ := pt
      rw [List.mem_cons] at member
      cases pm with
      | byBorrow | byMut =>
        cases a <;> try contradiction
        exact ih ps G check (member.resolve_left (by intro h; cases h))
      | byTake =>
        let next : Kont := fun u H => shapeEq u t && argsWith (evalOk g d0 Ss) d0 Ss ps args H fin
        rcases member with rfl | later
        · exact ⟨G,next,check⟩
        have step : ∃ u H, next u H = true := by
          cases a with
          | lend => contradiction
          | takeMove q => exact atomContinuation d0 Ss G (.move q) next check
          | takeLiteral v => exact atomContinuation d0 Ss G (.lit v) next check
          | takeExpr child => exact reachesContinuation g d0 Ss G child next check
        obtain ⟨u,H,h⟩ := step
        exact ih ps H ((Bool.and_eq_true _ _).mp h).2 later

theorem checkedDescendant (g : Program) (d0 : Definition) (fn : Nat) (actuals : List Argument)
    (e : Expression) (path : ContainsCall fn actuals e) (Ss : Layers) (G : Facts) (K : Kont)
    (check : evalOk g d0 Ss G e K = true) :
    ∃ more H J, evalOk g d0 (more ++ Ss) H (.call fn actuals) J = true := by
  induction path generalizing Ss G K with
  | hereCall => exact ⟨[],G,K,check⟩
  | belowCall f args child member _ ih =>
    rw [evalCall] at check
    split at check <;> try contradiction
    split at check <;> try contradiction
    split at check <;> try contradiction
    rename_i L _gs _plan
    rw [Bool.and_eq_true] at check
    obtain ⟨F,C,step⟩ := checkedOperand g d0 (L :: Ss) _ args G _ child check.2 member
    obtain ⟨more,H,J,h⟩ := ih _ F C step
    exact ⟨more ++ [L],H,J,by simpa using h⟩

theorem descendantCompatible (g : Program) (d0 : Definition) (Ss : Layers) (G : Facts) (e : Expression)
    (K : Kont) (fn : Nat) (actuals : List Argument) (d : Definition) (pc : Nat)
    (L : List (mode × Source)) (gs : Symbols) (x y : mode × Source)
    (check : evalOk g d0 Ss G e K = true) (path : ContainsCall fn actuals e)
    (lookup : g.functions[fn]? = some (d,pc))
    (plan : symReserve2 d0 true [] d.parameters (actuals.map plain) = some (L,gs))
    (grant : some x ∈ gs) (pending : y ∈ Ss.join) : compatSource x y = true := by
  obtain ⟨more,H,J,h⟩ := checkedDescendant g d0 fn actuals e path Ss G K check
  simp only [evalCall,lookup,plan] at h
  split at h <;> try contradiction
  simp only [GraphNested.ready,Bool.and_eq_true] at h
  have clear := List.all_eq_true.mp h.1.1.2 x (inSomes _ _ grant)
  apply List.all_eq_true.mp clear y
  clear h clear
  induction more with
  | nil => exact pending
  | cons L more ih => exact List.mem_append_right _ ih

end Core0.NestedLoans

namespace Core0.NestedLoans.ThreeSlots
open Pilot.Memory Pilot.Ownership CallGraph GraphForward GraphCheck GraphNested
open Core2 (Expression entryFacts)

def read := CallCases.descriptor [(.byBorrow,intTy),(.byTake,intTy),(.byTake,intTy)] (.owned intTy)
def changeOne := CallCases.descriptor [(.byMut,intTy)] (.owned intTy)
def pass := CallCases.descriptor [(.byTake,intTy)] (.owned intTy)
def x : place := (0,[])
def y : place := (1,[])
def write (p : place) := Expression.call 1 [.lend (.Owner p)]
def wrap (e : Expression) := Expression.call 2 [.takeExpr e]
def graph (e : Expression) : Program :=
  ⟨[(read,1),(changeOne,2),(pass,4)], [
    Node.eval (.call 0 [.lend (.Owner x),.takeExpr e,.takeLiteral (.int 9)]) .give,
    .eval (.atom (.copyInt (.Via 0 []))) .give,
    .eval (.atom (.lit (.int 8))) (.store (.Via 0 []) 3),
    .eval (.atom (.copyInt (.Via 0 []))) .give,
    .eval (.atom (.copyInt (.Owner x))) .give].get?, fun _ => none⟩
def live : Facts := [.int true,.int true]

theorem noTable (e : Expression) (evidence : List (List Row)) (rows : List Row) (t : Ty) (G : Facts)
    (path : ContainsCall 1 [.lend (.Owner x)] e) : validate4 (graph e) evidence 0 live rows t G = false := by
  cases ok : validate4 (graph e) evidence 0 live rows t G with
  | false => rfl
  | true =>
    simp only [validate4,Bool.and_eq_true] at ok
    have node := List.all_eq_true.mp ok.2 _ (presentIn _ _ _ ok.1.2)
    change (true && evalOk (graph e) (mainD t) [] live
      (.call 0 [.lend (.Owner x),.takeExpr e,.takeLiteral (.int 9)]) (give3Main t G)) = true at node
    rw [Bool.true_and,evalCall] at node
    let fin := finK (mainD t) [] read [some (.Shared,.loc x),none,none] intTy (give3Main t G)
    let ss : Layers := [[(.Shared,.loc x)]]
    change (true && argsWith (evalOk (graph e) (mainD t) ss) (mainD t) ss read.parameters
      [.lend (.Owner x),.takeExpr e,.takeLiteral (.int 9)] live fin) = true at node
    rw [Bool.true_and] at node
    obtain ⟨H,K,check⟩ := checkedOperand (graph e) (mainD t) ss read.parameters
      [.lend (.Owner x),.takeExpr e,.takeLiteral (.int 9)] live fin e node (by simp)
    have clash := descendantCompatible (graph e) (mainD t) ss H e K 1 [.lend (.Owner x)] changeOne 2
      [(.Shared,.loc x)] [some (.Exclusive,.loc x)] (.Exclusive,.loc x) (.Shared,.loc x)
      check path rfl rfl (by simp) (by simp [ss,List.join])
    contradiction

def tables : List (List Row) := [[(1,entryFacts read)],[(2,entryFacts changeOne),(3,entryFacts changeOne)],
  [(4,entryFacts pass)]]

def wrapped : Nat → place → Expression
  | 0,p => write p
  | n+1,p => wrap (wrapped n p)

theorem sameRoot (n : Nat) (evidence : List (List Row)) (rows : List Row) (t : Ty) (G : Facts) :
    validate4 (graph (wrapped n x)) evidence 0 live rows t G = false := by
  apply noTable
  induction n with
  | zero => exact .hereCall
  | succ n ih => exact .belowCall 2 [.takeExpr (wrapped n x)] _ (by simp) ih

theorem disjointOperand (n : Nat) (e : Expression) (Ss : Layers) (K : Kont)
    (stack : Ss.join = [(.Shared,.loc x)]) (finish : K intTy live = true) :
    evalOk (graph e) (mainD intTy) Ss live (wrapped n y) K = true := by
  induction n generalizing Ss K with
  | zero =>
    rw [wrapped,write,evalCall]
    let r := GraphNested.ready (mainD intTy) Ss changeOne [some (.Exclusive,.loc y)] live
    change (r && (r && K intTy live)) = true
    simp only [r,GraphNested.ready,pendOk,bounded]
    rw [stack,finish]
    rfl
  | succ n ih =>
    rw [wrapped,wrap,evalCall]
    let r := GraphNested.ready (mainD intTy) Ss pass [none] live
    have rd : r = true := by simp only [r,GraphNested.ready,pendOk,bounded]; rw [stack]; rfl
    change (r && evalOk (graph e) (mainD intTy) ([] :: Ss) live (wrapped n y)
      (fun u H => shapeEq u intTy && finK (mainD intTy) Ss pass [none] intTy K H)) = true
    rw [rd,Bool.true_and]
    apply ih ([] :: Ss) _ stack
    change (true && (r && K intTy live)) = true
    rw [rd,finish]; rfl

def good (n : Nat) := graph (wrapped n y)

theorem accepted (n : Nat) : validate4 (good n) tables 0 live [(0,live)] intTy live = true := by
  rw [validate4,Bool.and_eq_true]
  constructor
  · simp only [good,graph,tables,List.zip,List.zipWith,List.all_cons,List.all_nil,validate4Fn,
      node4Ok,List.get?,evalAtom]
    rfl
  let e := wrapped n y
  change ((true && evalOk (graph e) (mainD intTy) [] live
    (.call 0 [.lend (.Owner x),.takeExpr e,.takeLiteral (.int 9)]) (give3Main intTy live)) && true) = true
  rw [Bool.and_true,Bool.true_and,evalCall]
  let ss : Layers := [[(.Shared,.loc x)]]
  let fin := finK (mainD intTy) [] read [some (.Shared,.loc x),none,none] intTy (give3Main intTy live)
  let next : Kont := fun u H => shapeEq u intTy && argsWith (evalOk (graph e) (mainD intTy) ss)
    (mainD intTy) ss [(.byTake,intTy)] [.takeLiteral (.int 9)] H fin
  change (true && evalOk (graph e) (mainD intTy) ss live e next) = true
  rw [Bool.true_and]
  exact disjointOperand n e ss next rfl rfl

theorem safe (n : Nat) : CallGraph.certified (good n) (specOf intTy live) 0 live :=
  validated4Certified _ _ _ _ _ _ _ (accepted n)

theorem result (a b : Int) : CallCases.run (good 1) CallCases.never [occupied (.int a),occupied (.int b)] =
    some (.done (.int a) [occupied (.int a),occupied (.int 8)] []) := rfl
end Core0.NestedLoans.ThreeSlots
