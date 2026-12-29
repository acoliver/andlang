From Stdlib Require Import List Bool Arith Lia.
From ContractPilot Require Import Fragment ByteIsCore.

Ltac reduce_core :=
  cbn [body_run predicate_run run start run_block step_block byte_is byte_is_ensures_0
       parameters slot_count value_count entry blocks length forallb andb
       bind put empty nth_error exec eq_value option_map Nat.eqb Nat.ltb Nat.leb Nat.add negb].

(* The only symbolic control-flow test before the byte read. Both cases
   connect the checked read to its guard; the miss never needs a byte. *)
Ltac split_index text i :=
  let Hnth := fresh "Hnth" in let Hlt := fresh "Hlt" in
  destruct (nth_error text i) as [x|] eqn:Hnth;
  [ assert (Hlt : (i <? length text) = true) by
      (apply Nat.ltb_lt, nth_error_Some; congruence)
  | assert (Hlt : (i <? length text) = false) by
      (apply Nat.ltb_ge, nth_error_None; exact Hnth) ];
  fold int_lt in Hlt;
  unfold byte_match; rewrite Hnth.

Ltac execute Hlt Hnth :=
  reduce_core;
  repeat (first [progress rewrite Hlt | progress rewrite Hnth | progress rewrite Bool.eqb_reflx]; reduce_core).

Theorem byte_is_predicate : u0_lexer_Lexer_byte_is_ensures_0.
Proof.
  unfold u0_lexer_Lexer_byte_is_ensures_0, predicate_exact.
  intros checks text i b result _.
  split_index text i.
  all: split;
    [ intros fuel; do 3 (destruct fuel as [|fuel];
                  [execute Hlt Hnth; first [now left | now right] |]);
            execute Hlt Hnth; now right
    | cbn [blocks byte_is_ensures_0 length]; intros fuel Hfuel;
       replace fuel with (S (S (S (fuel - 3)))) by lia;
       execute Hlt Hnth; reflexivity ].
Qed.

Theorem byte_is_body : u0_lexer_Lexer_byte_is_body.
Proof.
  unfold u0_lexer_Lexer_byte_is_body, body_correct.
  intros checks text i b _.
  split_index text i; destruct checks.
  all: split;
    [ intros fuel; do 9 (destruct fuel as [|fuel];
                  [execute Hlt Hnth; first [now left | now right] |]);
            execute Hlt Hnth; now right
    | cbn [blocks byte_is byte_is_ensures_0 length]; intros fuel Hfuel;
       replace fuel with (9 + (fuel - 9)) by lia;
       execute Hlt Hnth; reflexivity ].
Qed.

Theorem byte_is_adequate : u0_lexer_Lexer_byte_is_ensures_0_determined.
Proof.
  unfold u0_lexer_Lexer_byte_is_ensures_0_determined, predicate_determined.
  intros text i b r1 r2 c1 c2 f1 f2 Hwf H1 H2.
  destruct (proj1 (byte_is_predicate c1 text i b r1 Hwf) f1) as [H|H];
    rewrite H in H1; [discriminate|injection H1 as H1].
  destruct (proj1 (byte_is_predicate c2 text i b r2 Hwf) f2) as [H'|H'];
    rewrite H' in H2; [discriminate|injection H2 as H2].
  apply (proj1 (Bool.eqb_true_iff _ _)) in H1, H2. now rewrite H1, H2.
Qed.

Theorem byte_is_ensures : u0_lexer_Lexer_byte_is_ensures_0_on_return.
Proof.
  unfold u0_lexer_Lexer_byte_is_ensures_0_on_return, ensures_on_return.
  intros checks text i b fuel result Hwf Hret.
  destruct (proj1 (byte_is_body checks text i b Hwf) fuel) as [H|H];
    rewrite H in Hret; [discriminate | injection Hret as <-].
  rewrite (proj2 (byte_is_predicate checks text i b _ Hwf)) by reflexivity.
  now rewrite Bool.eqb_reflx.
Qed.

Theorem byte_is_evidence :
  u0_lexer_Lexer_byte_is_body /\
  u0_lexer_Lexer_byte_is_ensures_0 /\
  u0_lexer_Lexer_byte_is_ensures_0_determined /\
  u0_lexer_Lexer_byte_is_ensures_0_on_return.
Proof.
  exact (conj byte_is_body (conj byte_is_predicate (conj byte_is_adequate byte_is_ensures))).
Qed.
