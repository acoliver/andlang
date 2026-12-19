From Stdlib Require Import List Bool Arith ZArith Lia.
From Core0 Require Import Syntax Memory Typing Core2 Core2Typing CallGraph
  GraphCheck GraphForward GraphScope GraphNames GraphIndex GraphSelect GraphHandoff.
From Core0 Require Core1 Live Effects CallCases.
Import ListNotations Core1 Core2.
Import Effects.
Import CallGraph.

(* Names through a grant (WatchAt, TouchAt). A name may view a part of a
   `mut` parameter, reached through the parameter's grant: while it lives,
   a write to that part is rejected and a write to a disjoint part is
   not; TouchAt witnesses each use and is rejected after the name's Last.
   The validator is validate11; the new jobs only extend its job table. *)
Module Controls.
(* f(mut p: (i64, i64)) -> i64 runs at PC 4. main lends x = (3,4). *)
Definition pair := Record int_ty int_ty.
Definition f := CallCases.descriptor [(ByMut,pair)] (Owned int_ty).
Definition x : access := Owner (0,[]).
Definition part fs : access := Via 0 fs.
Definition graphs (main callees : list node) :=
  CallGraph.Program [(f,4)] (fun pc => if pc <? 4 then nth_error main pc else nth_error callees (pc - 4))
    (fun _ => None).
Definition main := [CallGraph.Eval (Call 0 [Lend x]) Give].
Definition put fs z q := CallGraph.Perform (Assign (part fs) (Lit (int_val z))) q.

(* Name 0 views p.Snd; p.Fst is written while it lives, p.Snd after.
   The lock is on the place the access reaches, so the part belongs in
   the access, not in the suffix. [named_write] writes p.Snd instead of
   p.Fst while the name lives; [touch] uses the name after its Last. *)
Definition body (named_write touch : bool) := [
  CallGraph.Perform (WatchAt 0 (part [Snd]) []) 5;
  CallGraph.Perform (TouchAt 0) 6;
  put (if named_write then [Snd] else [Fst]) 9 7;
  CallGraph.Perform (Last 0) 8;
  if touch then CallGraph.Perform (TouchAt 0) 9 else put [Snd] 7 9;
  CallGraph.Eval (Atom (CopyInt (part [Fst]))) Give].
Definition good := graphs main (body false false).

(* The symbolic name the validator expects after the WatchAt. *)
Definition named : snm := Eval vm_compute in
  match sauth f [] Shared (part [Snd]) with Some (s,_) => sbind no_names 0 s [] | None => no_names end.
Example named_is_the_parameter_part : named = sbind no_names 0 (Par 0 [Snd]) [].
Proof. reflexivity. Qed.

Definition G4 := Core2Typing.entry_facts f.
Definition callee_rows : list row8 :=
  [(4,G4,[],no_names); (5,G4,[],named); (6,G4,[],named); (7,G4,[],named);
   (8,G4,[],no_names); (9,G4,[],no_names)].
Definition F0 : facts := [mark true pair].
Definition store0 : store := [occupied (Record (int_val 3) (int_val 4))].
Definition main_rows : list row8 := [(0,F0,[],no_names)].
Definition v11 gr ev := validate11 gr (fun _ => None) (fun _ => None) [] ev 0 F0 main_rows int_ty F0.

Example accepted : v11 good [callee_rows] = true.
Proof. vm_compute. reflexivity. Qed.
Theorem certified_good : certified good (spec_of int_ty F0) 0 F0.
Proof. exact (validated11_certified good _ _ [] [callee_rows] 0 F0 main_rows int_ty F0 accepted). Qed.
Example runs : CallCases.run good CallCases.never store0 =
  Some (Done (int_val 9) [occupied (Record (int_val 9) (int_val 7))] []).
Proof. reflexivity. Qed.

(* Writing p.Snd while the name lives, with the same table, one node
   apart: rejected, and the machine refuses the write, so no certificate
   exists for any postcondition. *)
Definition late := graphs main (body true false).
Example late_rejected : v11 late [callee_rows] = false.
Proof. vm_compute. reflexivity. Qed.
Example late_runs : CallCases.run late CallCases.never store0 = Some Wrong.
Proof. reflexivity. Qed.

(* A use after the name's Last, with the same table: rejected, and the
   machine goes wrong. *)
Definition stale := graphs main (body false true).
Example stale_rejected : v11 stale [callee_rows] = false.
Proof. vm_compute. reflexivity. Qed.
Example stale_runs : CallCases.run stale CallCases.never store0 = Some Wrong.
Proof. reflexivity. Qed.
End Controls.
