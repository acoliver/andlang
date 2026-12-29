From Stdlib Require Import List ZArith.
From Core0 Require Import Syntax Index IndexSoundness.
From Core0 Require Core1 Core2.
Import ListNotations.

Definition root : place := (0, []).
Definition xs : place := (0, [Fst]).
Definition ys : place := (0, [Snd]).
Definition D := Context [xs; ys] Core2.empty_scope.
Definition initial : heap := fun _ => [7%Z; 9%Z].
Definition execute args ops := run (S (length ops)) args (Run initial [] ops []).

(* The stack is indexed from the innermost loan. The trace is newest first. *)
Definition two_reads :=
  [Bind Shared xs 0; Bind Shared xs 1; Copy 1; Copy 0; End; End].
Example both_shared : check D [] two_reads = true.
Proof. reflexivity. Qed.
Example exact_offsets :
  match execute (fun i => i) two_reads with
  | Done _ [9%Z; 7%Z] => True
  | _ => False
  end.
Proof. exact I. Qed.

(* Same accepted code, different input. The second bind reaches len. *)
Example at_length :
  execute (fun i => 2 * i) two_reads = Bounds xs 2 2 [].
Proof. reflexivity. Qed.
Example empty_collection :
  check D [] [Replace xs []; Bind Shared xs 0; End] = true /\
  execute (fun _ => 0) [Replace xs []; Bind Shared xs 0; End] = Bounds xs 0 0 [].
Proof. split; reflexivity. Qed.

(* Even distinct slots and distinct runtime indices cannot justify
   disjointness. Test both orders and two writers. *)
Example shared_then_writer :
  check D [] [Bind Shared xs 0; Bind Exclusive xs 1; End; Copy 0; End] = false.
Proof. reflexivity. Qed.
Example writer_then_reader :
  check D [] [Bind Exclusive xs 0; Bind Shared xs 1; End; Store 0 4%Z; End] = false.
Proof. reflexivity. Qed.
Example two_writers :
  check D [] [Bind Exclusive xs 0; Bind Exclusive xs 1; End; Store 0 4%Z; End] = false.
Proof. reflexivity. Qed.
Example shared_is_read_only :
  check D [] [Bind Shared xs 0; Store 0 4%Z; End] = false.
Proof. reflexivity. Qed.

(* #16: clearing the backing list invalidates a saved reference.
   Bypassing the checker really does get stuck, unlike a fresh bad index. *)
Definition stale := [Bind Shared xs 0; Replace xs []; Copy 0; End].
Example reject_stale : check D [] stale = false.
Proof. reflexivity. Qed.
Example stale_is_wrong : execute (fun _ => 0) stale = Wrong.
Proof. reflexivity. Qed.
Example after_end :
  check D [] [Bind Shared xs 0; Copy 0; End; Replace xs []] = true.
Proof. reflexivity. Qed.
Example expired_name :
  check D [] [Bind Shared xs 0; End; Copy 0] = false.
Proof. reflexivity. Qed.

Definition siblings :=
  [Bind Shared ys 0; Bind Exclusive xs 1; Store 0 42%Z; Copy 0; End;
   Bind Shared xs 0; Copy 0; End; Replace xs []; Copy 0; End].
Example sibling_allowed : check D [] siblings = true.
Proof. reflexivity. Qed.
Example only_selected_element_changes :
  match execute (fun i => i) siblings with
  | Done _ [7%Z; 7%Z; 42%Z] => True
  | _ => False
  end.
Proof. exact I. Qed.

(* Cross the Core2 boundary in both directions. *)
Definition old := Core2.extend Core2.empty_scope (Core1.lend_grant Exclusive root []).
Example ambient_parent_blocks_index :
  check (Context [xs] old) [] [Bind Shared xs 0; End] = false.
Proof. reflexivity. Qed.
Example pending_reader_blocks_index_write :
  check (Context [xs] (Core2.protect Core2.empty_scope [(Shared,root)]))
        [] [Bind Exclusive xs 0; End] = false.
Proof. reflexivity. Qed.
Definition held := protected Core2.empty_scope [(Shared,xs,1)].
Example indexed_blocks_parent :
  Core2.authorize Core1.main_layout held Change (Owner root) = None.
Proof. reflexivity. Qed.
Example indexed_allows_sibling :
  Core2.authorize Core1.main_layout held Change (Owner ys) = Some (ys,[]).
Proof. reflexivity. Qed.
Example older_name_cannot_bypass_mask :
  Core2.authorize Core1.main_layout (protected old [(Shared,xs,1)])
                  Change (Via 0 [Fst]) = None.
Proof. reflexivity. Qed.
Example receiver_cannot_activate_over_index :
  Core2.reserve Core1.main_layout held true [] [(Core1.ByMut,int_ty)]
                [Core2.Lend (Owner root)] = None.
Proof. reflexivity. Qed.

Example undeclared_bind : check D [] [Bind Shared root 0; End] = false.
Proof. reflexivity. Qed.
Example undeclared_replace : check D [] [Replace root []] = false.
Proof. reflexivity. Qed.
