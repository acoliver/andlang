import Pilot.BackfillGraphWatch

set_option autoImplicit false
namespace Core0.GraphWatch.Controls.Contracts
open Pilot.Memory CallGraph GraphCheck GraphScope GraphNames GraphHandoff
open CallCases (descriptor run never)

theorem pair_eq : pair = .record intTy intTy := rfl
theorem f_eq : f = descriptor [(.byMut,pair)] (.owned intTy) := rfl
theorem x_eq : x = .Owner (0,[]) := rfl
theorem part_eq (fs) : part fs = .Via 0 fs := rfl
theorem graphs_eq (a b) : graphs a b =
    ⟨[(f,4)],fun i => if i < 4 then a[i]? else b[i-4]?,fun _ => none⟩ := rfl
theorem main_eq : main = [.eval (.call 0 [.lend x]) .give] := rfl
theorem put_eq (fs z q) : put fs z q = .perform (.assign (part fs) (.lit (.int z))) q := rfl
theorem body_eq (w t) : body w t = [
    .perform (.watchAt 0 (part [.Snd]) []) 5,.perform (.touchAt 0) 6,
    put (if w then [.Snd] else [.Fst]) 9 7,.perform (.last 0) 8,
    if t then .perform (.touchAt 0) 9 else put [.Snd] 7 9,
    .eval (.atom (.copyInt (part [.Fst]))) .give] := rfl
theorem good_eq : good = graphs main (body false false) := rfl
theorem named_eq : named = match sauth f [] .Shared (part [.Snd]) with
    | some (s,_) => sbind no_names 0 s []
    | none => no_names := rfl
theorem named_is_the_parameter_part_type : named = sbind no_names 0 (.param 0 [.Snd]) [] := named_is_the_parameter_part
theorem G4_eq : G4 = Core2.entryFacts f := rfl
theorem callee_rows_eq : callee_rows = [(((4,G4),[]),no_names),(((5,G4),[]),named),
    (((6,G4),[]),named),(((7,G4),[]),named),(((8,G4),[]),no_names),(((9,G4),[]),no_names)] := rfl
theorem F0_eq : F0 = [mark true pair] := rfl
theorem store0_eq : store0 = [occupied (.record (.int 3) (.int 4))] := rfl
theorem main_rows_eq : main_rows = [(((0,F0),[]),no_names)] := rfl
theorem v11_eq (g ev) : v11 g ev =
    validate11 g (fun _ => none) (fun _ => none) [] ev 0 F0 main_rows intTy F0 := rfl
theorem accepted_type : v11 good [callee_rows] = true := accepted
theorem certified_good_type : certified good (specOf intTy F0) 0 F0 := certified_good
theorem runs_type : run good never store0 = some (.done (.int 9) [occupied (.record (.int 9) (.int 7))] []) := runs
theorem late_eq : late = graphs main (body true false) := rfl
theorem late_rejected_type : v11 late [callee_rows] = false := late_rejected
theorem late_runs_type : run late never store0 = some .wrong := late_runs
theorem stale_eq : stale = graphs main (body false true) := rfl
theorem stale_rejected_type : v11 stale [callee_rows] = false := stale_rejected
theorem stale_runs_type : run stale never store0 = some .wrong := stale_runs

end Core0.GraphWatch.Controls.Contracts
