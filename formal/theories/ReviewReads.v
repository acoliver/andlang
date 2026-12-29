From Stdlib Require Import List ZArith.
From Core0 Require Import Syntax Memory Typing Effects CallGraph CallCases LastCases.
From Core0 Require Core1 Core2 Exit Destruction Panics Captures.
Import ListNotations Core1 Core2 Effects CallGraph CallCases LastCases.

(* Regression cases supplied by the compiler lead in the review of #72. *)
Example a_named_read_keeps_the_view :
  run (graph [Perform watch 1; ReadNamed 0 (Ignore 2); Perform (Touch 0) 3; ret]) never initial
  = Some (Done (int_val 7) initial []).
Proof. reflexivity. Qed.
Example and_keeps_its_protection :
  run (graph [Perform watch 1; ReadNamed 0 (Ignore 2); Perform clear 3; ret]) never initial = Some Wrong.
Proof. reflexivity. Qed.
