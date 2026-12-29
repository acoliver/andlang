(* The ownership graph `andlang og` lowers from formal/oracle/og_sample1.and
   (OgSample1.v, generated) runs to its normal end on the graph machine,
   within 400 steps; None would mean the fuel ran out. OgSample1.verdict
   shows validate10 accepts its evidence, so validated10_certified applies. *)
From Stdlib Require Import List.
From Core0 Require Syntax CallGraph CallCases Effects OgSample1.
Import ListNotations.

Example sample1_runs :
  Effects.observe CallCases.never (CallGraph.decode OgSample1.g) 400 (CallGraph.start 0) [] [] =
  Some (Effects.Done Syntax.unit_val [] []).
Proof. vm_compute. reflexivity. Qed.
