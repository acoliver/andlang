From Stdlib Require Import List ZArith.
From Core0 Require Import Syntax Memory Typing Effects CallGraph CallCases LastCases.
From Core0 Require Core1 Core2 Exit Destruction Panics Captures.
Import ListNotations Core1 Core2 Effects CallGraph CallCases LastCases.

(* Regression cases supplied by the compiler lead in the review of #67. *)
Definition lit z := Atom (Lit (int_val z)).
Definition only (c : nat -> option node) := Program [] c (fun _ => None).
Example borrow_then_read :
  run (only (fun p => match p with
    | 0 => Some (Borrow Shared (Owner x) 1) | 1 => Some (Eval (Atom (CopyInt via)) Give)
    | _ => None end)) never initial = Some (Done (int_val 4) initial []).
Proof. reflexivity. Qed.
Example borrow_blocks_owner_write :
  run (only (fun p => match p with
    | 0 => Some (Borrow Shared (Owner x) 1) | 1 => Some (Eval (lit 9) (Store (Owner x) 2))
    | 2 => Some (Eval (lit 1) Give) | _ => None end)) never initial = Some Wrong.
Proof. reflexivity. Qed.
Example borrow_of_an_empty_place :
  run (only (fun p => match p with
    | 0 => Some (Borrow Shared (Owner x) 1) | 1 => Some (Eval (lit 7) Give)
    | _ => None end)) never [empty_cells int_ty] = Some Wrong.
Proof. reflexivity. Qed.
Example later_defers_run_first :
  run (only (fun p => match p with
    | 0 => Some (Open Exit.Block 1) | 1 => Some (Defer [Hook 1] 2) | 2 => Some (Defer [Hook 2] 3)
    | 3 => Some (Eval (lit 7) Give) | _ => None end)) never initial
  = Some (Done (int_val 7) initial (map Destruction.User [2;1])).
Proof. reflexivity. Qed.
Example raise_aborts :
  run (only (fun p => match p with
    | 0 => Some (Perform Raise 1) | 1 => Some (Eval (lit 7) Give) | _ => None end)) never initial
  = Some (Aborted Panics.Explicit initial []).
Proof. reflexivity. Qed.
Example failed_assertion_aborts :
  run (only (fun p => match p with
    | 0 => Some (Perform (Assert false) 1) | 1 => Some (Eval (lit 7) Give) | _ => None end)) never initial
  = Some (Aborted Panics.Assertion initial []).
Proof. reflexivity. Qed.
Example wrong_result_shape :
  run (Program [(plain,2)] (fun p => match p with
    | 0 => Some (Eval (Call 0 []) Give) | 2 => Some (Eval (Atom unit) Give) | _ => None end)
    (fun _ => None)) never initial = Some Wrong.
Proof. reflexivity. Qed.
Example argument_sink_in_a_node :
  run (Program [(plain,2)] (fun p => match p with
    | 0 => Some (Eval (lit 7) (Argument plain 2 [] [] [] [] empty_scope Give))
    | 2 => Some (Eval (lit 7) Give) | _ => None end) (fun _ => None)) never initial = Some Wrong.
Proof. reflexivity. Qed.
Example defer_outside_any_region :
  run (only (fun p => match p with
    | 0 => Some (Defer [Hook 1] 1) | 1 => Some (Eval (lit 7) Give) | _ => None end)) never initial
  = Some Wrong.
Proof. reflexivity. Qed.
Example no_code_at_entry :
  run (only (fun p => match p with 1 => Some (Eval (lit 7) Give) | _ => None end)) never initial
  = Some Wrong.
Proof. reflexivity. Qed.


(* Stop at reservation. Checking only the final outcome could let
   activation reject the same empty input and mask a missing check. *)
Example reserve_checks_live :
  Effects.observe never (decode (returning [])) 3 (start 0) [Int None] [] = Some Wrong.
Proof. reflexivity. Qed.
Example reserve_live_neighbor :
  Effects.observe never (decode (returning [])) 3 (start 0) initial [] = None.
Proof. reflexivity. Qed.

(* The formal is a live integer. A field of it is not live. The caller
   ignores the returned view so no later read could explain rejection. *)
Definition projection fs := Program [(view,2)] (nth_error
  [Eval (Call 0 [lend]) (BindView 1);ret;ReturnView 0 fs]) (fun _ => None).
Example project_checks_live : run (projection [Fst]) never initial = Some Wrong.
Proof. reflexivity. Qed.
Example project_live_neighbor : run (projection []) never initial =
  Some (Done (int_val 7) initial []).
Proof. reflexivity. Qed.
Example scope_alone_accepts_path :
  exists c, return_scope empty_scope gs (parameters view) Shared (Named [0]) 0 [Fst] = Some c.
Proof. eexists. reflexivity. Qed.
