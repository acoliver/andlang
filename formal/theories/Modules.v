From Stdlib Require Import List ZArith Lia.
From Core0 Require Import Syntax Memory Typing Effects CallGraph CallCases Modular.
From Core0 Require Core1 Core1Typing Core1Soundness Core2 Core2Typing.
Import ListNotations Core1 Core2 Effects CallGraph CallCases Modular.

Ltac part := match goal with
| |- segment ?g ?D ?Q ?E ?C (S ?n) ?k ?F =>
  let op := eval cbv in (decode g k) in
  change (checks Q (route g D E (segment g D Q E C n) op F) op F);
  cbv beta iota zeta delta [checks route]
end.
Ltac parts := repeat part.
Ltac straight n :=
  eapply segments with (cut:=root); [intros ? ? H; contradiction|exists n].
Definition unary := descriptor [(ByTake,int_ty)] (Owned int_ty).
Definition invoke z dst := CallGraph.Eval (Call 0 [TakeLiteral (int_val z)]) dst.
Definition recursive := Program [(unary,2)] (nth_error
  [invoke 0 (Ignore 1);invoke 1 Give;
   Eval (Atom (CopyInt (Owner x))) (Test 3 4);
   invoke 0 Give;Eval (Atom (Lit (int_val 7))) Give]) (fun _ => None).
(* This example needs no ambient grants. The linkage theorem allows
   a different admissible input domain per signature. *)
Definition simple : domain := fun _ _ _ c gs _ =>
  active (granted c) = [] /\ pending c = [] /\ gs = [None].
Lemma inputs : forall P ns, Core2Typing.inputs_ok P (Scope (Core1.Scope [] ns) []) unary [None].
Proof.
  intros. split; [constructor|]. split; [constructor|].
  intros [|[|n]] pm t m H J; try discriminate. inversion H; subst. discriminate.
Qed.
Lemma entry_shape : Core2Typing.entry_facts unary = full.
Proof. reflexivity. Qed.
Lemma prefix : forall P : facts, length P <= length (P++full) /\ firstn (length P) (P++full) = P.
Proof. intros. rewrite length_app,firstn_app,Nat.sub_diag,firstn_all,app_nil_r. split; auto; lia. Qed.
Lemma int_form : forall v, shape v = int_ty -> exists z, v = int_val z.
Proof. intros [z| |] H; try discriminate. now exists z. Qed.
Ltac lit P A :=
  exists P,A,int_ty,A; split; [reflexivity|]; split; [reflexivity|];
  split; [split; [reflexivity|constructor]|]; intros ? _ ->.
Ltac enter :=
  split; [apply inputs|]; parts.
Lemma slot_ok : forall z, matches (map Core1Typing.param_fact (parameters unary)) [occupied (int_val z)].
Proof. intro. constructor; [apply RelInt; intros _; eauto|constructor]. Qed.
Ltac push :=
  split; [apply inputs|]; split; [exact Logic.I|];
  split; [apply slot_ok|];
  exists 2; eexists; eexists;
  split; [now left|]; split; [repeat split; reflexivity|]; split; [apply inputs|];
  split; [shelve|]; split; [shelve|]; split; [reflexivity|];
  split; [reflexivity|]; split; [exact Logic.I|]; unfold sub.
Ltac resume :=
  let H := fresh in intros ? ? H; inversion H; subst; clear H;
  cbn [signature returns unary descriptor caller destination] in *;
  try discriminate;
  match goal with
  | E : Owned _ = Owned (shape ?v) |- _ =>
    let eq := fresh in injection E as eq; symmetry in eq; destruct (int_form v eq) as [? ->]
  end.
Ltac pop P :=
  split; [apply (proj1 (prefix P))|];
  match goal with | |- result_at _ ?s ?r ?k _ => change (result_at P s r k (firstn (length P) (P++full))) end; rewrite (proj2 (prefix P)); eapply ByValue; reflexivity.
Lemma one_body : function_ok recursive simple unary 2.
Proof.
  intros P [[gr ns] locks] gs [f d gs' dst] tail [A [B C]] _ S G _.
  simpl in A,B,S,G. subst. straight 22. parts.
  exists P,full,int_ty,full. split; [reflexivity|]. split; [reflexivity|].
  split.
  - split; [reflexivity|]. eapply Core1Typing.OwnCopy_read with
      (p:=Core1.local (callee_layout (length P) unary) x) (via:=[]); [reflexivity|].
    rewrite Core1Soundness.get_local_base; reflexivity.
  - intros v H _. destruct (int_form v H) as [z ->].
    destruct z.
    + parts. lit P full. parts. pop P.
    + parts. enter. lit P full. parts. push. resume. parts. pop P.
    + parts. enter. lit P full. parts. push. resume. parts. pop P.
Unshelve. all: reflexivity.
Qed.
Definition output (v : value) (F : facts) := shape v = int_ty /\ F = [].
Theorem two_sites_and_recursion : certified recursive output 0 [].
Proof.
  apply link with (D:=simple).
  - intros d pc [E|[]]. inversion E; subst. apply one_body.
  - straight 30. parts. enter. lit (@nil (tree bit)) (@nil (tree bit)). parts. push. resume.
    parts. enter. lit (@nil (tree bit)) (@nil (tree bit)). parts. push. resume.
    parts. split; reflexivity.
Unshelve. all: reflexivity.
Qed.
Example recursive_returns : run recursive never [] = Some (Done (int_val 7) [] []).
Proof. reflexivity. Qed.


Definition view_domain : domain := fun _ _ P _ G _ => P = full /\ G = gs.
Lemma pick : Core1Typing.selector (parameters view) Shared int_ty (Named [0]) 0 [].
Proof. split; [now left|]. exists ByMut,int_ty,Exclusive. repeat split. Qed.
Lemma view_body : function_ok (returning [Hook 4]) view_domain view 3.
Proof.
  intros P c G [f d gs' dst] tail [-> ->] _ S T C.
  simpl in S,T. subst. destruct C as [[q E] I]. simpl in E. subst.
  straight 18. parts. split; [simpl; auto|]. split; [exact I|]. split; [exact pick|].
  eexists. split; [reflexivity|]. eapply ByView with (n:=0) (fs:=[]) (q:=q);
    try reflexivity. exact pick.
Qed.
Lemma only_path : forall n fs,
  Core1Typing.selector (parameters view) Shared int_ty (Named [0]) n fs ->
  n = 0 /\ fs = [].
Proof.
  intros n fs [[<-|[]] [pm [t [m [H [_ [_ R]]]]]]]. inversion H; subst.
  destruct fs as [|[] rest]; try discriminate. auto.
Qed.
Example link_view : certified (returning [Hook 4]) int_result 0 full.
Proof.
  apply link with (D:=view_domain).
  - intros d p [E|[]]. inversion E; subst. exact view_body.
  - straight 24. parts. split; [exact view_inputs|]. parts.
    split; [exact view_inputs|]. split.
    + split; [discriminate|]. split; [repeat constructor; simpl; tauto|].
      constructor; [exists ByMut,int_ty,Exclusive; repeat split|constructor].
    + split; [repeat constructor; discriminate|].
      exists 3,(Saved (here (start 0)) view gs (BindView 1)),[].
      split; [now left|]. split; [split; reflexivity|]. split; [exact view_inputs|].
      split; [reflexivity|]. split; [reflexivity|]. split; [reflexivity|].
      split; [reflexivity|]. split; [split; [now exists 1|exact view_inputs]|].
      intros k F R. destruct R as [t v H|m t o n fs q c H B S T|t3 o3 n3 ns3 u3 v3 x3 q3 c3 H]; try discriminate.
      inversion H; inversion B; subst. destruct (only_path _ _ S) as [-> ->].
      inversion T; subst. parts.
      exists [],full,int_ty,full. split; [reflexivity|]. split; [reflexivity|].
      split; [split; [reflexivity|eapply Core1Typing.OwnCopy_read; reflexivity]|].
      intros v V _. parts. split; auto.
Qed.
