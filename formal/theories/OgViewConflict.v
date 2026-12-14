(* OgRejected checks one emitted table per graph. Here we quantify over
   every table and every callback environment. Each conflicting write is
   forced by the first function's entry and mandatory successor rows.
   This is about the generated graphs, not the correctness of lowering. *)
From Stdlib Require Import List Bool Arith.
From Core0 Require Import CallGraph GraphCheck GraphIndex GraphCallback GraphCapture GraphApply.
From Core0 Require OgPairReassignBad OgPairAliasBad OgPairFieldsBad
  OgPairCopyPayloadBad OgPairMatchArmBad OgPairPatternBad.
Import ListNotations.

Definition impossible g :=
  forall ifc own ph tables pc facts top result post,
    validate10 g ifc own ph tables pc facts top result post = false.

(* In these programs the first descriptor is main. Even a request
   starting elsewhere cannot omit that descriptor's table. *)
Lemma first_frame g d entry tail :
  CallGraph.functions g = (d,entry) :: tail ->
  (forall own ph rows, validate9_fn (inst g own ph) d entry rows = false) ->
  impossible g.
Proof.
  intros F Bad ifc own ph tables pc facts top result post.
  unfold validate10. rewrite F. destruct tables as [|rows rest].
  - reflexivity.
  - apply not_true_is_false. rewrite !andb_true_iff.
    intros [[[[ _ Fns] _] _] _].
    cbn [combine forallb] in Fns.
    apply andb_true_iff in Fns as [Head _].
    apply andb_true_iff in Head as [Check _].
    rewrite (Bad own ph rows) in Check. discriminate.
Qed.

(* Like the moved-value argument in #190, follow the first mandatory
   successor, including the first arm of a test. Demand consecutive PCs
   up to exactly the marked write. Stopping earlier fails the proof. *)
Lemma required_left (a b : bool) : (if a then b else false) = true -> a = true.
Proof. destruct a; auto. Qed.

Local Ltac follow_view Nodes H :=
  apply present8_in in H;
  apply Nodes in H;
  cbv -[present8] in H;
  repeat lazymatch type of H with
  | (if ?a then ?b else false) = true => apply (required_left a b) in H
  end.

Local Ltac conflict_path pcs :=
  let V := fresh "V" in let H := fresh "H" in let Nodes := fresh "Nodes" in
  eapply first_frame; [reflexivity|];
  intros own ph rows; apply not_true_is_false; intro V;
  apply andb_true_iff in V as [H Nodes];
  rewrite forallb_forall in Nodes;
  cbv -[present8] in H;
  let rec walk path :=
    lazymatch path with
    | [] => change (false = true) in H; discriminate H
    | ?pc :: ?rest =>
      lazymatch type of H with
      | present8 _ pc _ _ _ = true => follow_view Nodes H; walk rest
      end
    end in walk pcs.

(* Rebinding, retaining an alias after rebinding, and a field view. *)
Theorem reassign_write : impossible OgPairReassignBad.g.
Proof. conflict_path [1;2;3;4;5;6;7;8]. Qed.
Theorem alias_write : impossible OgPairAliasBad.g.
Proof. conflict_path [1;2;3;4;5;6;7;8;9;10]. Qed.
Theorem field_write : impossible OgPairFieldsBad.g.
Proof. conflict_path [1;2;3;4;5;6;7;8]. Qed.

(* The selected arm watches a payload before replacing the whole enum. *)
Theorem payload_write : impossible OgPairCopyPayloadBad.g.
Proof. conflict_path [1;2;3;4;5;6;7;8]. Qed.
Theorem arm_write : impossible OgPairMatchArmBad.g.
Proof. conflict_path [1;2;3;4;5;6;7;8;9;10]. Qed.
Theorem pattern_write : impossible OgPairPatternBad.g.
Proof. conflict_path [1;2;3;4;5;6;7;8;9;10]. Qed.
