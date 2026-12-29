From Stdlib Require Import List ZArith.
From Core0 Require Import Syntax Memory Typing Effects CallGraph CallCases LastCases.
From Core0 Require Core1 Core2 Exit Destruction Panics Captures.
Import ListNotations Core1 Core2 Effects CallGraph CallCases LastCases.

(* Regression cases supplied by the compiler lead in the review of #71. *)
Definition look := Some (Captures.Inspect 0 []).
Definition two_captures := [(Exclusive,field Fst);(Shared,field Snd)].
Example captures_are_numbered_in_order :
  run (graph [WithClosure two_captures (Some (Captures.ChangeTo 0 [] 9)) [Captures.Call] 1; ret])
    never pair_store
  = Some (Done (int_val 7) [occupied (Record (int_val 9) (int_val 4))] []).
Proof. reflexivity. Qed.
Example a_shared_capture_cannot_be_written :
  run (graph [WithClosure two_captures (Some (Captures.ChangeTo 1 [] 9)) [Captures.Call] 1; ret])
    never pair_store = Some Wrong.
Proof. reflexivity. Qed.
Example no_exclusive_capture_under_a_live_view :
  run (graph [Perform watch 1; WithClosure [(Exclusive,x)] None [] 2; Perform (Touch 0) 3; ret])
    never initial = Some Wrong.
Proof. reflexivity. Qed.
Example an_exclusive_capture_after_the_view_has_ended :
  run (graph [Perform watch 1; Perform (Touch 0) 2; Perform (Last 0) 3;
              WithClosure [(Exclusive,x)] None [] 4; ret]) never initial
  = Some (Done (int_val 7) initial []).
Proof. reflexivity. Qed.
(* The pair `capture` of formal/cases/ownership. *)
Example capture_bad :
  run (graph [WithClosure [(Shared,x)] look [Captures.WriteOwner x 5; Captures.Call] 1; ret])
    never initial = Some Wrong.
Proof. reflexivity. Qed.
Example capture_good :
  run (graph [WithClosure [(Shared,x)] look [Captures.Call] 1; Perform clear 2; ret]) never initial
  = Some (Done (int_val 7) [occupied (int_val 0)] []).
Proof. reflexivity. Qed.
Example an_owner_read_beside_a_shared_capture :
  run (graph [WithClosure [(Shared,x)] look [Captures.ReadOwner x; Captures.Call] 1; ret]) never initial
  = Some (Done (int_val 7) initial []).
Proof. reflexivity. Qed.
