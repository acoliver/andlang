(* Generated: the ownership graph that `andlang og` lowers from
   formal/oracle/og_sample1.and (gate 3, docs/design/ownership-migration.md).
   stage0/tests/ownership_graph.rs checks that it is fresh. *)
From Stdlib Require Import List ZArith.
From Core0 Require Syntax Core1 Core2 Exit Captures CallGraph CallCases Effects.
Import ListNotations.

Definition g : CallGraph.program :=
(CallGraph.Program [((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt))); (Core1.ByTake, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 4); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 6); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))); (Core1.ByBorrow, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt))))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 8); ((Core2.Def [(Core1.ByTake, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 10); ((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt))); (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt))); (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 12)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 5 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Eval (Core2.Atom (Syntax.CopyInt (Syntax.Owner (1, [])))) (CallGraph.Store (Syntax.Via 0 [Syntax.Snd]) 3));
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (3)%Z))) CallGraph.Give);
    (CallGraph.Open Exit.Block 5);
    (CallGraph.Eval (Core2.Atom (Syntax.CopyInt (Syntax.Via 0 [Syntax.Fst]))) CallGraph.Give);
    (CallGraph.Open Exit.Block 7);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (7)%Z))) CallGraph.Give);
    (CallGraph.Open Exit.Block 9);
    (CallGraph.Eval (Core2.Atom (Syntax.CopyInt (Syntax.Via 1 [Syntax.Snd; Syntax.Snd]))) CallGraph.Give);
    (CallGraph.Open Exit.Block 11);
    (CallGraph.Eval (Core2.Atom (Syntax.CopyInt (Syntax.Owner (0, [Syntax.Snd])))) CallGraph.Give);
    (CallGraph.Open Exit.Block 13);
    (CallGraph.Declare 0 14);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Record Syntax.carrier (@Syntax.Int Syntax.carrier (1)%Z) (@Syntax.Int Syntax.carrier (2)%Z)))) (CallGraph.Store (Syntax.Owner (0, [])) 15));
    (CallGraph.Declare 1 16);
    (CallGraph.Eval (Core2.Call 0 [(Core2.Lend (Syntax.Owner (0, []))); (Core2.TakeExpr (Core2.Call 2 []))]) (CallGraph.Store (Syntax.Owner (1, [])) 17));
    (CallGraph.Eval (Core2.Atom (Syntax.CopyInt (Syntax.Owner (1, [])))) (CallGraph.Store (Syntax.Owner (0, [Syntax.Fst])) 18));
    (CallGraph.Declare 2 19);
    (CallGraph.Eval (Core2.Call 0 [(Core2.Lend (Syntax.Owner (0, []))); (Core2.TakeLiteral (@Syntax.Int Syntax.carrier (9)%Z))]) (CallGraph.Store (Syntax.Owner (2, [])) 20));
    (CallGraph.Eval (Core2.Atom (Syntax.CopyInt (Syntax.Owner (2, [])))) (CallGraph.Store (Syntax.Owner (0, [Syntax.Snd])) 21));
    (CallGraph.Declare 3 22);
    (CallGraph.Eval (Core2.Call 1 [(Core2.Lend (Syntax.Owner (0, [])))]) (CallGraph.Store (Syntax.Owner (3, [])) 23));
    (CallGraph.Eval (Core2.Atom (Syntax.CopyInt (Syntax.Owner (3, [])))) (CallGraph.Store (Syntax.Owner (0, [Syntax.Fst])) 24));
    (CallGraph.Declare 4 25);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Record Syntax.carrier (@Syntax.Int Syntax.carrier (4)%Z) (@Syntax.Record Syntax.carrier (@Syntax.Int Syntax.carrier (5)%Z) (@Syntax.Int Syntax.carrier (6)%Z))))) (CallGraph.Store (Syntax.Owner (4, [])) 26));
    (CallGraph.Declare 5 27);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Record Syntax.carrier (@Syntax.Int Syntax.carrier (7)%Z) (@Syntax.Record Syntax.carrier (@Syntax.Int Syntax.carrier (8)%Z) (@Syntax.Int Syntax.carrier (9)%Z))))) (CallGraph.Store (Syntax.Owner (5, [])) 28));
    (CallGraph.Eval (Core2.Call 3 [(Core2.Lend (Syntax.Owner (4, []))); (Core2.Lend (Syntax.Owner (5, [])))]) (CallGraph.Store (Syntax.Owner (0, [Syntax.Snd])) 29));
    (CallGraph.Declare 6 30);
    (CallGraph.Eval (Core2.Atom (Syntax.Move (0, []))) (CallGraph.Store (Syntax.Owner (6, [])) 31));
    (CallGraph.Declare 7 32);
    (CallGraph.Eval (Core2.Call 4 [(Core2.TakeMove (6, []))]) (CallGraph.Store (Syntax.Owner (7, [])) 33));
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end))
.

(* The lowered program runs to its normal end on the graph machine
   (within 400 steps; None would mean the fuel ran out). *)
Example runs :
  Effects.observe CallCases.never (CallGraph.decode g) 400 (CallGraph.start 0) [] [] =
  Some (Effects.Done Syntax.unit_val [] []).
Proof. vm_compute. reflexivity. Qed.
