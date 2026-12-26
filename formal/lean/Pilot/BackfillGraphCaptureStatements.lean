import Pilot.BackfillGraphCaptureControls

set_option autoImplicit false
namespace Core0.GraphCapture.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphForward GraphNames GraphIndex GraphClosure
open Core0.GraphCapture.Controls

theorem validate9_fn_eq (g : Program) (d : Core2.Definition) (q : Nat) (rs : List Row8) :
    validate9_fn g d q rs = (present8 rs q (Core2.entryFacts d) [] no_names &&
      List.all rs (node9_ok g d rs (give3Fn d))) := rfl

theorem validated9_fn_type : ∀ (g : Program) (d : Core2.Definition) (q : Nat) (rs : List Row8),
    validate9_fn g d q rs = true → Modular.functionOk g disj d q := validated9_fn

theorem arbitrary_caller (g : Program) (d : Core2.Definition) (q : Nat) (rs : List Row8) :
    validate9_fn g d q rs = true → ∀ (P : Facts) (c : Core2.Scope) (gs : List (Option Core1.Grant))
      (s : Saved) (tail : List Saved), disjointGrants gs → Core2.inputsOk P c d gs →
      s.signature = d → s.grants = gs → Modular.compatible P s →
      ∃ L : Modular.Pred, L (Modular.entry d q P c gs s tail) (P ++ Core2.entryFacts d) ∧
        ∀ k F, L k F → Modular.obligation g disj Modular.impossible (Modular.ResultAt P s tail)
          L (decode g k) F := validated9_fn g d q rs

theorem validate9_eq (g : Program) (es : List (List Row8)) (pc : Nat) (F : Facts)
    (rs : List Row8) (t : Ty) (G : Facts) : validate9 g es pc F rs t G =
    ((es.length == g.functions.length) &&
      (List.zip g.functions es).all (fun p => validate9_fn g p.1.1 p.1.2 p.2) &&
      present8 rs pc F [] no_names && List.all rs (node9_ok g (mainD t) rs (give3Main t G))) := by
  unfold validate9
  congr 4
  all_goals funext p; cases p; rfl

theorem validated9_certified_type : ∀ (g : Program) (es : List (List Row8)) (pc : Nat) (F : Facts)
    (rs : List Row8) (t : Ty) (G : Facts), validate9 g es pc F rs t G = true →
    CallGraph.certified g (specOf t G) pc F := validated9_certified

theorem decoder_closed (g : Program) (es : List (List Row8)) (pc : Nat) (F : Facts)
    (rs : List Row8) (t : Ty) (G : Facts) : validate9 g es pc F rs t G = true →
    ∃ inv : Control → Facts → Prop, inv (CallGraph.start pc) F ∧
      ∀ k H, inv k H → Effects.checks (fun v B => shape v = t ∧ B = G) inv (decode g k) H :=
  validated9_certified g es pc F rs t G

theorem x_eq : x = (0,[]) := rfl
theorem y_eq : y = (1,[]) := rfl
theorem F0_eq : F0 = [.int true,.int true] := rfl
theorem store0_eq : store0 = [occupied (.int 4),occupied (.int 6)] := rfl
theorem graph_eq (ns : List Node) : graph ns = ⟨[],ns.get?,fun _ => none⟩ := rfl
theorem rows_eq : rows = [(((0,F0),[]),no_names),(((1,F0),[]),no_names)] := rfl
theorem closure_eq (m : mode) (z : place) : closure m z = graph [
    .withClosure [(m,x)] (some (.changeTo 0 [] 5)) [.call,.readOwner z] 1,
    .eval (.atom (.copyInt (.Owner x))) .give] := rfl

theorem closure_accepted_type : validate9 (closure .Exclusive y) [] 0 F0 rows intTy F0 = true :=
  closure_accepted
theorem closure_certified_type : certified (closure .Exclusive y) (specOf intTy F0) 0 F0 :=
  closure_certified
theorem closure_runs_type : Effects.observe (fun _ => false) (decode (closure .Exclusive y)) 80
    (CallGraph.start 0) store0 [] = some (.done (.int 5) [occupied (.int 5),occupied (.int 6)] []) :=
  closure_runs
theorem closure_boundaries_type :
    validate9 (closure .Exclusive x) [] 0 F0 rows intTy F0 = false ∧
    CallCases.run (closure .Exclusive x) CallCases.never store0 = some .wrong ∧
    validate9 (closure .Shared y) [] 0 F0 rows intTy F0 = false ∧
    CallCases.run (closure .Shared y) CallCases.never store0 = some .wrong := closure_boundaries

theorem pair_closure_eq (n : Nat) : pair_closure n = graph [
    .withClosure [(.Exclusive,x),(.Shared,y)] (some (.changeTo n [] 5)) [.call] 1,
    .eval (.atom (.copyInt (.Owner x))) .give] := rfl
theorem capture_order_type :
    validate9 (pair_closure 0) [] 0 F0 rows intTy F0 = true ∧
    CallCases.run (pair_closure 0) CallCases.never store0 =
      some (.done (.int 5) [occupied (.int 5),occupied (.int 6)] []) ∧
    validate9 (pair_closure 1) [] 0 F0 rows intTy F0 = false ∧
    CallCases.run (pair_closure 1) CallCases.never store0 = some .wrong := capture_order

theorem closure_needs_slice4b_type :
    GraphSelect.validate8 (closure .Exclusive y) [] 0 F0 rows intTy F0 = false := closure_needs_slice4b

end Core0.GraphCapture.Contracts
