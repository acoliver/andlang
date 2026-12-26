import Pilot.BackfillGraphLoopControls

set_option autoImplicit false

namespace Core0.GraphLoop.ControlStatements
open Pilot.Memory Pilot.Ownership CallGraph GraphView GraphJobs
open Core0.GraphLoop Core0.GraphLoop.Controls
open Core0.CallCases (run never)

/-- The function validator checks entry facts and every supplied row. -/
theorem validate7Fn_statement (g : Program) (d : Core2.Definition) (entry : Nat)
    (rows : List Row7) :
    validate7Fn g d entry rows =
      (present7 rows entry (Core2.entryFacts d) [] &&
        rows.all (node7Ok g d rows (fun t G => GraphForward.give3Fn d t G))) := by
  rfl

/-- Program evidence length is checked before function evidence, followed by
    the main entry row and all main rows. -/
theorem validate7_statement (g : Program) (evidence : List (List Row7)) (pc : Nat)
    (F0 : Facts) (mainRows : List Row7) (t0 : Ty) (G0 : Facts) :
    validate7 g evidence pc F0 mainRows t0 G0 =
      (evidence.length == g.functions.length &&
        (List.zip g.functions evidence).all (fun (entry, rows) =>
          validate7Fn g entry.1 entry.2 rows) &&
        present7 mainRows pc F0 [] &&
        mainRows.all (node7Ok g (GraphCheck.mainD t0) mainRows
          (GraphForward.give3Main t0 G0))) := by
  rfl

theorem unequal_evidence_length_rejected :
    validate7 loop [[]] 0 F0 (loopRows [.hook 42]) intTy B = false := by
  rfl

theorem loop_accepted_statement :
    validate7 loop [] 0 F0 (loopRows [.hook 42]) intTy B = true :=
  Controls.loop_accepted

theorem loop_run_full_state_and_hook_trace :
    run loop never [.int none, .int none] =
      some (.done (intVal 9) [.int (some 0), .int (some 9)] [.user 42, .user 42]) :=
  Controls.loop_runs

theorem loop_requires_job_and_region_evidence :
    validate7 loop [] 0 F0 (loopRows []) intTy B = false /\
      GraphView.validate6 loop [] 0 F0
        ((loopRows [.hook 42]).map (fun r => (r.1, r.2.map Prod.fst))) intTy B = false :=
  Controls.loop_needs_jobs

theorem retire_boundary_statement :
    validate7 (decl (.Owner y)) [] 0 F0 declRows intTy C0 = true /\
      validate7 (decl (.Owner x)) [] 0 F0 declRows intTy C0 = false :=
  Controls.retire_boundary

theorem retire_run_full_state :
    run (decl (.Owner y)) never [.int none, .int none] =
      some (.done (intVal 2) [.int none, .int (some 2)] []) :=
  Controls.retire_runs

theorem perform_boundary_statement :
    validate7 (perform (.Via 0 [])) [] 0 F0 performRows intTy A = true /\
      validate7 (perform (.Owner x)) [] 0 F0 performRows intTy A = false :=
  Controls.job_boundary

theorem perform_run_full_state :
    run (perform (.Via 0 [])) never [.int none, .int none] =
      some (.done (intVal 5) [.int (some 5), .int none] []) :=
  Controls.perform_runs

end Core0.GraphLoop.ControlStatements
