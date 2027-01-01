import Pilot.BackfillGraphSelectControls

set_option autoImplicit false
namespace Core0.GraphSelect.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphForward GraphNames GraphIndex
open Core0.GraphSelect.Controls

theorem validate8_fn_eq (g : Program) (d : Core2.Definition) (entry : Nat) (rows : List Row8) :
    validate8_fn g d entry rows = (present8 rows entry (Core2.entryFacts d) [] no_names &&
      List.all rows (node8Ok g d rows (give3Fn d))) := rfl

theorem validated8_fn_type : ∀ (g : Program) (d : Core2.Definition) (entry : Nat) (rows : List Row8),
    validate8_fn g d entry rows = true → Modular.functionOk g disj d entry := validated8_fn

theorem validate8_eq (g : Program) (es : List (List Row8)) (q : Nat) (F : Facts)
    (rs : List Row8) (t : Ty) (G : Facts) : validate8 g es q F rs t G =
    ((es.length == g.functions.length) &&
      (List.zip g.functions es).all (fun p => validate8_fn g p.1.1 p.1.2 p.2) &&
      present8 rs q F [] no_names && List.all rs (node8Ok g (mainD t) rs (give3Main t G))) := by
  unfold validate8
  congr 4
  all_goals funext p; cases p; rfl

theorem validated8_certified_type : ∀ (g : Program) (es : List (List Row8)) (q : Nat) (F : Facts)
    (rs : List Row8) (t : Ty) (G : Facts),
    validate8 g es q F rs t G = true → CallGraph.certified g (specOf t G) q F := validated8_certified

theorem x_eq : x = ((0,[]) : place) := rfl
theorem fld_eq : ∀ f : field, fld f = ((0,[f]) : place) := fun _ => rfl
theorem pair_eq : pair = (Tree.record intTy intTy : Ty) := rfl
theorem F0_eq : F0 = [mark true (.record intTy intTy)] := rfl
theorem store0_eq : store0 = [occupied (.record (.int 3) (.int 4))] := rfl
theorem lit_eq (z : Int) : lit z = Core2.Expression.atom (.lit (.int z)) := rfl
theorem graph_eq (ns : List Node) : graph ns = (⟨[],fun i => ns.get? i,fun _ => none⟩ : Program) := rfl
theorem named0_eq : named0 = sbind no_names 0 (.loc (0,[])) [.Snd] := rfl

theorem shared_eq (b : Bool) : shared b = graph [
    .eval (lit 1) (.indexInto 0 x 1), .perform (.touch 0) 2,
    if b then .perform (.assign (.Owner (0,[.Fst])) (.lit (.int 9))) 3 else .perform (.last 0) 3,
    if b then .perform (.last 0) 4 else .perform (.assign (.Owner (0,[.Fst])) (.lit (.int 9))) 4,
    .eval (.atom (.copyInt (.Owner (0,[.Snd])))) .give] := by cases b <;> rfl

theorem shared_rows_eq : shared_rows = ([(((0,F0),[]),no_names), (((1,F0),[]),named0),
    (((2,F0),[]),named0), (((3,F0),[]),no_names), (((4,F0),[]),no_names)] : List Row8) := rfl

theorem shared_accepted_type : validate8 (shared false) [] 0 F0 shared_rows intTy F0 = true := shared_accepted
theorem shared_certified_type : certified (shared false) (specOf intTy F0) 0 F0 := shared_certified
theorem shared_runs_type : CallCases.run (shared false) CallCases.never store0 =
    some (.done (.int 4) [occupied (.record (.int 9) (.int 4))] []) := shared_runs
theorem shared_late_rejected_type : validate8 (shared true) [] 0 F0 shared_rows intTy F0 = false := shared_late_rejected
theorem shared_late_runs_type : CallCases.run (shared true) CallCases.never store0 = some .wrong := shared_late_runs
theorem shared_late_uncertified_type : ∀ post : Value → Facts → Prop,
    ¬ certified (shared true) post 0 F0 := shared_late_uncertified
theorem shared_needs_names_type : GraphLoop.validate7 (shared false) [] 0 F0
    (List.map (fun r : Row8 => ((r.1.1.1,r.1.1.2),r.1.2)) shared_rows) intTy F0 = false := shared_needs_names

theorem shared_at_eq (b : Bool) : shared_at b = graph [
    .eval (lit 1) (.indexInto 0 x 1),
    if b then .perform (.assign (.Owner (0,[.Fst])) (.lit (.int 9))) 2 else .perform (.touch 0) 2,
    .perform (.last 0) 3, .eval (.atom (.copyInt (.Owner (0,[.Snd])))) .give] := by cases b <;> rfl
theorem shared_at_rows_eq : shared_at_rows = ([(((0,F0),[]),no_names), (((1,F0),[]),named0),
    (((2,F0),[]),named0), (((3,F0),[]),no_names)] : List Row8) := rfl
theorem shared_protects_type : validate8 (shared_at false) [] 0 F0 shared_at_rows intTy F0 = true ∧
    validate8 (shared_at true) [] 0 F0 shared_at_rows intTy F0 = false ∧
    CallCases.run (shared_at true) CallCases.never store0 = some .wrong := shared_protects

theorem writer0_eq : writer0 = swriters no_names [⟨0,(0,[]),[.Fst]⟩] := rfl
theorem private_eq (b : Bool) : privateGraph b = graph [
    .eval (lit 0) (.indexMut 0 x 1), .perform (.setMut 0 (.int 5)) 2,
    if b then .eval (.atom (.copyInt (.Owner (0,[.Snd])))) (.ignore 3) else .readMut 0 (.ignore 3),
    .perform (.lastMut 0) 4, .eval (.atom (.copyInt (.Owner (0,[.Fst])))) .give] := by cases b <;> rfl
theorem private_rows_eq : private_rows = ([(((0,F0),[]),no_names), (((1,F0),[]),writer0),
    (((2,F0),[]),writer0), (((3,F0),[]),writer0), (((4,F0),[]),no_names)] : List Row8) := rfl

theorem private_accepted_type : validate8 (privateGraph false) [] 0 F0 private_rows intTy F0 = true := private_accepted
theorem private_certified_type : certified (privateGraph false) (specOf intTy F0) 0 F0 := private_certified
theorem private_runs_type : CallCases.run (privateGraph false) CallCases.never store0 =
    some (.done (.int 5) [occupied (.record (.int 5) (.int 4))] []) := private_runs
theorem private_direct_rejected_type : validate8 (privateGraph true) [] 0 F0 private_rows intTy F0 = false := private_direct_rejected
theorem private_direct_runs_type : CallCases.run (privateGraph true) CallCases.never store0 = some .wrong := private_direct_runs

theorem at_index_eq (z : Int) : at_index z = graph [.eval (lit z) (.indexInto 0 (0,[]) 1), .eval (lit 7) .give] := rfl
theorem index_bounds_type :
    validate8 (at_index 2) [] 0 F0 [(((0,F0),[]),no_names)] intTy F0 = true ∧
    CallCases.run (at_index 2) CallCases.never store0 = some (.aborted (.badIndex 2 2) store0 []) ∧
    validate8 (at_index (-1)) [] 0 F0 [(((0,F0),[]),no_names)] intTy F0 = false ∧
    CallCases.run (at_index (-1)) CallCases.never store0 = some .wrong := index_bounds
theorem index_needs_slice4_type : GraphLoop.validate7 (at_index 2) [] 0 F0 [((0,F0),[])] intTy F0 = false :=
  index_needs_slice4

end Core0.GraphSelect.Contracts
