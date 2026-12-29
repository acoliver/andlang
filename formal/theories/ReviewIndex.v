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

(* Out-of-range selection exits before Watch can reject a bad root.
   Pair each invalid root with an authorized root of the intended shape. *)
Definition index_at (z : Z) q :=
  CallGraph.Eval (Atom (Lit (int_val z))) (IndexInto 0 x q).
Definition borrowed z :=
  graph [Borrow Exclusive (Owner x) 1; index_at z 2; ret].
Definition direct z := graph [index_at z 1; ret].

Example exclusive_in_range : run (borrowed 0) never pair_store = Some Wrong.
Proof. reflexivity. Qed.
Example exclusive_before_bounds : run (borrowed 2) never pair_store = Some Wrong.
Proof. reflexivity. Qed.
Example authorized_pair_bounds : run (direct 2) never pair_store =
  Some (Aborted (Panics.BadIndex 2 2) pair_store []).
Proof. reflexivity. Qed.

Example missing_in_range : run (direct 0) never [] = Some Wrong.
Proof. reflexivity. Qed.
Example missing_before_bounds : run (direct 1) never [] = Some Wrong.
Proof. reflexivity. Qed.
Example present_integer_bounds : run (direct 1) never [occupied (int_val 7)] =
  Some (Aborted (Panics.BadIndex 1 1) [occupied (int_val 7)] []).
Proof. reflexivity. Qed.
