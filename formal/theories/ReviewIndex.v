From Stdlib Require Import List ZArith.
From Core0 Require Import Syntax Memory Typing Effects CallGraph CallCases LastCases.
From Core0 Require Core1 Core2 Exit Destruction Panics Captures.
Import ListNotations Core1 Core2 Effects CallGraph CallCases LastCases.

(* Regression cases supplied by the compiler lead in the review of #70. *)
Definition zero := Atom (Lit (int_val 0)).
Example an_index_beside_a_shared_view :
  run (graph [Perform (Watch 1 x [Snd]) 1; CallGraph.Eval zero (IndexInto 0 x 2);
              Perform (Touch 0) 3; Perform (Touch 1) 4; ret]) never pair_store
  = Some (Done (int_val 7) pair_store []).
Proof. reflexivity. Qed.
Example the_indexed_element_is_protected :
  run (graph [CallGraph.Eval zero (IndexInto 0 x 1);
              Perform (Assign (Owner (field Fst)) (Lit (int_val 9))) 2; Perform (Touch 0) 3; ret])
    never pair_store = Some Wrong.
Proof. reflexivity. Qed.
Example the_collection_is_free_after_the_last_use :
  run (graph [CallGraph.Eval zero (IndexInto 0 x 1); Perform (Touch 0) 2; Perform (Last 0) 3;
              Perform change_other 4; ret]) never pair_store
  = Some (Done (int_val 7) [occupied (Record (int_val 3) (int_val 9))] []).
Proof. reflexivity. Qed.
Example an_index_must_be_an_integer :
  run (graph [CallGraph.Eval (Atom (Lit unit_val)) (IndexInto 0 x 1); ret]) never pair_store = Some Wrong.
Proof. reflexivity. Qed.
