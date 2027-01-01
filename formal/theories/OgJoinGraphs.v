(* Small hand-written graphs for joined and stored views, printed by og_rocq.
   No source program lowers to them yet. Each verdict is the one the
   self-hosted validate11 gave. See "Names for joined and stored views" in
   formal/README.md. *)
From Stdlib Require Import List ZArith.
From Core0 Require Syntax Core1 Core2 Exit Captures Origins Live CallGraph GraphForward GraphScope GraphNames GraphIndex GraphCallback GraphApply GraphHandoff.
Import ListNotations.

Module two_write_other.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 19); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 20); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 19); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 20)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 11 13));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 12);
    (CallGraph.Perform (CallGraph.Assert true) 15);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (1, [])) []) 14);
    (CallGraph.Perform (CallGraph.Assert true) 15);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (2, [])))]) (CallGraph.Ignore 16));
    (CallGraph.Perform (CallGraph.TouchAt 0) 17);
    (CallGraph.Perform (CallGraph.Last 0) 18);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (19, [], [], ([], [], []))];
  [
    (20, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (19, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (20, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = true.
Proof. vm_compute. reflexivity. Qed.
End two_write_other.

Module two_write_first.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 19); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 20); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 19); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 20)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 11 13));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 12);
    (CallGraph.Perform (CallGraph.Assert true) 15);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (1, [])) []) 14);
    (CallGraph.Perform (CallGraph.Assert true) 15);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (0, [])))]) (CallGraph.Ignore 16));
    (CallGraph.Perform (CallGraph.TouchAt 0) 17);
    (CallGraph.Perform (CallGraph.Last 0) 18);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (19, [], [], ([], [], []))];
  [
    (20, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (19, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (20, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = false.
Proof. vm_compute. reflexivity. Qed.
End two_write_first.

Module two_write_second.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 19); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 20); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 19); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 20)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 11 13));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 12);
    (CallGraph.Perform (CallGraph.Assert true) 15);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (1, [])) []) 14);
    (CallGraph.Perform (CallGraph.Assert true) 15);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (1, [])))]) (CallGraph.Ignore 16));
    (CallGraph.Perform (CallGraph.TouchAt 0) 17);
    (CallGraph.Perform (CallGraph.Last 0) 18);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (19, [], [], ([], [], []))];
  [
    (20, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (19, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (20, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = false.
Proof. vm_compute. reflexivity. Qed.
End two_write_second.

Module two_write_after.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 20); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 21); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 20); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 21)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 11 13));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 12);
    (CallGraph.Perform (CallGraph.Assert true) 15);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (1, [])) []) 14);
    (CallGraph.Perform (CallGraph.Assert true) 15);
    (CallGraph.Perform (CallGraph.TouchAt 0) 16);
    (CallGraph.Perform (CallGraph.Last 0) 17);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (0, [])))]) (CallGraph.Ignore 18));
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (1, [])))]) (CallGraph.Ignore 19));
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (20, [], [], ([], [], []))];
  [
    (21, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (20, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (21, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = true.
Proof. vm_compute. reflexivity. Qed.
End two_write_after.

Module none_unbound.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 17); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 18); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 17); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 18)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 11 13));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 12);
    (CallGraph.Perform (CallGraph.Assert true) 14);
    (CallGraph.Perform (CallGraph.Assert true) 14);
    (CallGraph.Perform (CallGraph.TouchAt 0) 15);
    (CallGraph.Perform (CallGraph.Last 0) 16);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (17, [], [], ([], [], []))];
  [
    (18, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (17, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (18, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = false.
Proof. vm_compute. reflexivity. Qed.
End none_unbound.

Module none_static.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 19); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 20); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 19); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 20)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 11 13));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 12);
    (CallGraph.Perform (CallGraph.Assert true) 15);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (3, [])) []) 14);
    (CallGraph.Perform (CallGraph.Assert true) 15);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (1, [])))]) (CallGraph.Ignore 16));
    (CallGraph.Perform (CallGraph.TouchAt 0) 17);
    (CallGraph.Perform (CallGraph.Last 0) 18);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (19, [], [], ([], [], []))];
  [
    (20, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (19, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (20, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = true.
Proof. vm_compute. reflexivity. Qed.
End none_static.

Module none_static_write.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 19); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 20); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 19); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 20)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 11 13));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 12);
    (CallGraph.Perform (CallGraph.Assert true) 15);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (3, [])) []) 14);
    (CallGraph.Perform (CallGraph.Assert true) 15);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (0, [])))]) (CallGraph.Ignore 16));
    (CallGraph.Perform (CallGraph.TouchAt 0) 17);
    (CallGraph.Perform (CallGraph.Last 0) 18);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (19, [], [], ([], [], []))];
  [
    (20, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (19, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (20, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = false.
Proof. vm_compute. reflexivity. Qed.
End none_static_write.

Module moved_one_name.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 19); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 20); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 19); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 20)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 11 14));
    (CallGraph.Eval (Core2.Atom (Syntax.Move (1, []))) (CallGraph.Ignore 12));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 13);
    (CallGraph.Perform (CallGraph.Assert true) 16);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (1, [])) []) 15);
    (CallGraph.Perform (CallGraph.Assert true) 16);
    (CallGraph.Perform (CallGraph.TouchAt 0) 17);
    (CallGraph.Perform (CallGraph.Last 0) 18);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (19, [], [], ([], [], []))];
  [
    (20, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (19, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (20, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = true.
Proof. vm_compute. reflexivity. Qed.
End moved_one_name.

Module all_names_ready.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 22); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 23); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 22); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 23)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 11 14));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 12);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (1, [])) []) 13);
    (CallGraph.Perform (CallGraph.Assert true) 17);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 15);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (1, [])) []) 16);
    (CallGraph.Perform (CallGraph.Assert true) 17);
    (CallGraph.Perform (CallGraph.TouchAt 0) 18);
    (CallGraph.Perform (CallGraph.TouchAt 1) 19);
    (CallGraph.Perform (CallGraph.Last 0) 20);
    (CallGraph.Perform (CallGraph.Last 1) 21);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (22, [], [], ([], [], []))];
  [
    (23, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (22, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (23, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = true.
Proof. vm_compute. reflexivity. Qed.
End all_names_ready.

Module all_names_moved.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 23); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 24); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 23); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 24)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 11 15));
    (CallGraph.Eval (Core2.Atom (Syntax.Move (1, []))) (CallGraph.Ignore 12));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 13);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (1, [])) []) 14);
    (CallGraph.Perform (CallGraph.Assert true) 18);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 16);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (1, [])) []) 17);
    (CallGraph.Perform (CallGraph.Assert true) 18);
    (CallGraph.Perform (CallGraph.TouchAt 0) 19);
    (CallGraph.Perform (CallGraph.TouchAt 1) 20);
    (CallGraph.Perform (CallGraph.Last 0) 21);
    (CallGraph.Perform (CallGraph.Last 1) 22);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, [])], []));
    (22, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (23, [], [], ([], [], []))];
  [
    (24, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (23, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (24, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = false.
Proof. vm_compute. reflexivity. Qed.
End all_names_moved.

Module alias_other.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 21); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 22); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 21); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 22)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 11 13));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 12);
    (CallGraph.Perform (CallGraph.Assert true) 15);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (1, [])) []) 14);
    (CallGraph.Perform (CallGraph.Assert true) 15);
    (CallGraph.Perform (CallGraph.Alias 1 0) 16);
    (CallGraph.Perform (CallGraph.Last 0) 17);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (2, [])))]) (CallGraph.Ignore 18));
    (CallGraph.Perform (CallGraph.TouchAt 1) 19);
    (CallGraph.Perform (CallGraph.Last 1) 20);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(1, []); (0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(1, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(1, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(1, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (21, [], [], ([], [], []))];
  [
    (22, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (21, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (22, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = true.
Proof. vm_compute. reflexivity. Qed.
End alias_other.

Module alias_source.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 21); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 22); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 21); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 22)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 11 13));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 12);
    (CallGraph.Perform (CallGraph.Assert true) 15);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (1, [])) []) 14);
    (CallGraph.Perform (CallGraph.Assert true) 15);
    (CallGraph.Perform (CallGraph.Alias 1 0) 16);
    (CallGraph.Perform (CallGraph.Last 0) 17);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (0, [])))]) (CallGraph.Ignore 18));
    (CallGraph.Perform (CallGraph.TouchAt 1) 19);
    (CallGraph.Perform (CallGraph.Last 1) 20);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(1, []); (0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(1, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (21, [], [], ([], [], []))];
  [
    (22, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (21, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (22, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = false.
Proof. vm_compute. reflexivity. Qed.
End alias_source.

Module param_other.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 19); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 20); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 19); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 20)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 1 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 4));
    (CallGraph.Declare 2 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 6));
    (CallGraph.Declare 3 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 8));
    (CallGraph.Declare 4 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (4, [])) 10));
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 11 13));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (1, [])) []) 12);
    (CallGraph.Perform (CallGraph.Assert true) 15);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Via 0 []) []) 14);
    (CallGraph.Perform (CallGraph.Assert true) 15);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (3, [])))]) (CallGraph.Ignore 16));
    (CallGraph.Perform (CallGraph.TouchAt 0) 17);
    (CallGraph.Perform (CallGraph.Last 0) 18);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1)])], ([], [], []));
    (13, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1)])], ([], [], []));
    (12, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (14, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1)])], ([(0, (GraphNames.SLoan (GraphForward.Par 0 [])))], [(0, [])], []));
    (15, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (15, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1)])], ([(0, (GraphNames.SLoan (GraphForward.Par 0 [])))], [(0, [])], []));
    (16, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (16, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1)])], ([(0, (GraphNames.SLoan (GraphForward.Par 0 [])))], [(0, [])], []));
    (17, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (17, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1)])], ([(0, (GraphNames.SLoan (GraphForward.Par 0 [])))], [(0, [])], []));
    (18, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1)])], ([], [], []))];
  [
    (19, [], [], ([], [], []))];
  [
    (20, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (19, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (20, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = true.
Proof. vm_compute. reflexivity. Qed.
End param_other.

Module param_source.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 19); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 20); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 19); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 20)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 1 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 4));
    (CallGraph.Declare 2 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 6));
    (CallGraph.Declare 3 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 8));
    (CallGraph.Declare 4 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (4, [])) 10));
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 11 13));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (1, [])) []) 12);
    (CallGraph.Perform (CallGraph.Assert true) 15);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Via 0 []) []) 14);
    (CallGraph.Perform (CallGraph.Assert true) 15);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (1, [])))]) (CallGraph.Ignore 16));
    (CallGraph.Perform (CallGraph.TouchAt 0) 17);
    (CallGraph.Perform (CallGraph.Last 0) 18);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1)])], ([], [], []));
    (13, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1)])], ([], [], []));
    (12, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (14, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1)])], ([(0, (GraphNames.SLoan (GraphForward.Par 0 [])))], [(0, [])], []));
    (15, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (15, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1)])], ([(0, (GraphNames.SLoan (GraphForward.Par 0 [])))], [(0, [])], []));
    (16, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1)])], ([(0, (GraphNames.SLoan (GraphForward.Par 0 [])))], [(0, [])], []));
    (17, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1)])], ([(0, (GraphNames.SLoan (GraphForward.Par 0 [])))], [(0, [])], []));
    (18, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1)])], ([], [], []))];
  [
    (19, [], [], ([], [], []))];
  [
    (20, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (19, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (20, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = false.
Proof. vm_compute. reflexivity. Qed.
End param_source.

Module binding_other_part.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 22); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 23); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 22); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 23)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [Syntax.Fst])) 4));
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [Syntax.Snd])) 5));
    (CallGraph.Declare 1 6);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 7));
    (CallGraph.Declare 2 8);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 9));
    (CallGraph.Declare 3 10);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 11));
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 12 16));
    (CallGraph.Borrow Syntax.Shared (Syntax.Owner (0, [])) 13);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Via 0 [Syntax.Fst]) []) 14);
    (CallGraph.EndChild 15);
    (CallGraph.Perform (CallGraph.Assert true) 18);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (1, [])) []) 17);
    (CallGraph.Perform (CallGraph.Assert true) 18);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (0, [Syntax.Snd])))]) (CallGraph.Ignore 19));
    (CallGraph.Perform (CallGraph.TouchAt 0) 20);
    (CallGraph.Perform (CallGraph.Last 0) 21);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false)); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false)); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false)); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit false)); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (12, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (16, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (13, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LChild Syntax.Shared (GraphForward.Loc (0, [])) (GraphScope.Chain [] (GraphForward.Loc (0, []))) [(Syntax.Shared, (GraphForward.Loc (0, [])))]), []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (17, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (14, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LChild Syntax.Shared (GraphForward.Loc (0, [])) (GraphScope.Chain [] (GraphForward.Loc (0, []))) [(Syntax.Shared, (GraphForward.Loc (0, [])))]), []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [Syntax.Fst]))))], [(0, [])], []));
    (18, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (15, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [(GraphScope.LHidden, []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [Syntax.Fst]))))], [(0, [])], []));
    (19, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (18, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [(GraphScope.LHidden, []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [Syntax.Fst]))))], [(0, [])], []));
    (20, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (19, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [(GraphScope.LHidden, []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [Syntax.Fst]))))], [(0, [])], []));
    (21, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (20, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [(GraphScope.LHidden, []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [Syntax.Fst]))))], [(0, [])], []));
    (21, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [(GraphScope.LHidden, []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (22, [], [], ([], [], []))];
  [
    (23, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (22, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (23, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = true.
Proof. vm_compute. reflexivity. Qed.
End binding_other_part.

Module binding_same_part.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 22); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 23); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 22); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 23)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [Syntax.Fst])) 4));
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [Syntax.Snd])) 5));
    (CallGraph.Declare 1 6);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 7));
    (CallGraph.Declare 2 8);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 9));
    (CallGraph.Declare 3 10);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 11));
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 12 16));
    (CallGraph.Borrow Syntax.Shared (Syntax.Owner (0, [])) 13);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Via 0 [Syntax.Fst]) []) 14);
    (CallGraph.EndChild 15);
    (CallGraph.Perform (CallGraph.Assert true) 18);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (1, [])) []) 17);
    (CallGraph.Perform (CallGraph.Assert true) 18);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (0, [Syntax.Fst])))]) (CallGraph.Ignore 19));
    (CallGraph.Perform (CallGraph.TouchAt 0) 20);
    (CallGraph.Perform (CallGraph.Last 0) 21);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false)); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false)); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false)); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit false)); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (12, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (16, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (13, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LChild Syntax.Shared (GraphForward.Loc (0, [])) (GraphScope.Chain [] (GraphForward.Loc (0, []))) [(Syntax.Shared, (GraphForward.Loc (0, [])))]), []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (17, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (14, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LChild Syntax.Shared (GraphForward.Loc (0, [])) (GraphScope.Chain [] (GraphForward.Loc (0, []))) [(Syntax.Shared, (GraphForward.Loc (0, [])))]), []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [Syntax.Fst]))))], [(0, [])], []));
    (18, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (15, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [(GraphScope.LHidden, []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [Syntax.Fst]))))], [(0, [])], []));
    (19, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (18, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [(GraphScope.LHidden, []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [Syntax.Fst]))))], [(0, [])], []));
    (20, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (21, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (22, [], [], ([], [], []))];
  [
    (23, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (22, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (23, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = false.
Proof. vm_compute. reflexivity. Qed.
End binding_same_part.

Module binding_whole.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 22); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 23); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 22); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 23)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [Syntax.Fst])) 4));
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [Syntax.Snd])) 5));
    (CallGraph.Declare 1 6);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 7));
    (CallGraph.Declare 2 8);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 9));
    (CallGraph.Declare 3 10);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 11));
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 12 16));
    (CallGraph.Borrow Syntax.Shared (Syntax.Owner (0, [])) 13);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Via 0 [Syntax.Fst]) []) 14);
    (CallGraph.EndChild 15);
    (CallGraph.Perform (CallGraph.Assert true) 18);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (1, [])) []) 17);
    (CallGraph.Perform (CallGraph.Assert true) 18);
    (CallGraph.Eval (Core2.Call 4 [(Core2.Lend (Syntax.Owner (0, [])))]) (CallGraph.Ignore 19));
    (CallGraph.Perform (CallGraph.TouchAt 0) 20);
    (CallGraph.Perform (CallGraph.Last 0) 21);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false)); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false)); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false)); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit false)); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (12, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (16, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (13, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LChild Syntax.Shared (GraphForward.Loc (0, [])) (GraphScope.Chain [] (GraphForward.Loc (0, []))) [(Syntax.Shared, (GraphForward.Loc (0, [])))]), []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (17, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (14, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LChild Syntax.Shared (GraphForward.Loc (0, [])) (GraphScope.Chain [] (GraphForward.Loc (0, []))) [(Syntax.Shared, (GraphForward.Loc (0, [])))]), []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [Syntax.Fst]))))], [(0, [])], []));
    (18, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (15, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [(GraphScope.LHidden, []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [Syntax.Fst]))))], [(0, [])], []));
    (19, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (18, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [(GraphScope.LHidden, []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [Syntax.Fst]))))], [(0, [])], []));
    (20, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (21, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (22, [], [], ([], [], []))];
  [
    (23, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (22, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (23, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = false.
Proof. vm_compute. reflexivity. Qed.
End binding_whole.

Module binding_call_other.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 22); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 23); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 22); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 23)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [Syntax.Fst])) 4));
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [Syntax.Snd])) 5));
    (CallGraph.Declare 1 6);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 7));
    (CallGraph.Declare 2 8);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 9));
    (CallGraph.Declare 3 10);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 11));
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 12 16));
    (CallGraph.Borrow Syntax.Shared (Syntax.Owner (0, [])) 13);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Via 0 [Syntax.Fst]) []) 14);
    (CallGraph.EndChild 15);
    (CallGraph.Perform (CallGraph.Assert true) 18);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (1, [])) []) 17);
    (CallGraph.Perform (CallGraph.Assert true) 18);
    (CallGraph.Eval (Core2.Call 3 [(Core2.Lend (Syntax.Owner (3, []))); (Core2.Lend (Syntax.Owner (2, [])))]) (CallGraph.Ignore 19));
    (CallGraph.Perform (CallGraph.TouchAt 0) 20);
    (CallGraph.Perform (CallGraph.Last 0) 21);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false)); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false)); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false)); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit false)); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (12, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (16, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (13, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LChild Syntax.Shared (GraphForward.Loc (0, [])) (GraphScope.Chain [] (GraphForward.Loc (0, []))) [(Syntax.Shared, (GraphForward.Loc (0, [])))]), []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (17, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (14, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LChild Syntax.Shared (GraphForward.Loc (0, [])) (GraphScope.Chain [] (GraphForward.Loc (0, []))) [(Syntax.Shared, (GraphForward.Loc (0, [])))]), []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [Syntax.Fst]))))], [(0, [])], []));
    (18, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (15, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [(GraphScope.LHidden, []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [Syntax.Fst]))))], [(0, [])], []));
    (19, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (18, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [(GraphScope.LHidden, []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [Syntax.Fst]))))], [(0, [])], []));
    (20, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (19, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [(GraphScope.LHidden, []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [Syntax.Fst]))))], [(0, [])], []));
    (21, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (20, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [(GraphScope.LHidden, []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [Syntax.Fst]))))], [(0, [])], []));
    (21, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [(GraphScope.LHidden, []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (22, [], [], ([], [], []))];
  [
    (23, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (22, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (23, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = true.
Proof. vm_compute. reflexivity. Qed.
End binding_call_other.

Module binding_call_same.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 22); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 23); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 22); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 23)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [Syntax.Fst])) 4));
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [Syntax.Snd])) 5));
    (CallGraph.Declare 1 6);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 7));
    (CallGraph.Declare 2 8);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 9));
    (CallGraph.Declare 3 10);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 11));
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 12 16));
    (CallGraph.Borrow Syntax.Shared (Syntax.Owner (0, [])) 13);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Via 0 [Syntax.Fst]) []) 14);
    (CallGraph.EndChild 15);
    (CallGraph.Perform (CallGraph.Assert true) 18);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (1, [])) []) 17);
    (CallGraph.Perform (CallGraph.Assert true) 18);
    (CallGraph.Eval (Core2.Call 3 [(Core2.Lend (Syntax.Owner (3, []))); (Core2.Lend (Syntax.Owner (0, [Syntax.Fst])))]) (CallGraph.Ignore 19));
    (CallGraph.Perform (CallGraph.TouchAt 0) 20);
    (CallGraph.Perform (CallGraph.Last 0) 21);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false)); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false)); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false)); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit false)); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (12, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (16, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (13, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LChild Syntax.Shared (GraphForward.Loc (0, [])) (GraphScope.Chain [] (GraphForward.Loc (0, []))) [(Syntax.Shared, (GraphForward.Loc (0, [])))]), []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (17, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (14, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LChild Syntax.Shared (GraphForward.Loc (0, [])) (GraphScope.Chain [] (GraphForward.Loc (0, []))) [(Syntax.Shared, (GraphForward.Loc (0, [])))]), []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [Syntax.Fst]))))], [(0, [])], []));
    (18, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (15, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [(GraphScope.LHidden, []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [Syntax.Fst]))))], [(0, [])], []));
    (19, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (18, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [(GraphScope.LHidden, []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [Syntax.Fst]))))], [(0, [])], []));
    (20, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (21, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (22, [], [], ([], [], []))];
  [
    (23, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (22, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (23, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = false.
Proof. vm_compute. reflexivity. Qed.
End binding_call_same.

Module binding_call_else.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 22); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 23); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 22); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 23)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [Syntax.Fst])) 4));
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [Syntax.Snd])) 5));
    (CallGraph.Declare 1 6);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 7));
    (CallGraph.Declare 2 8);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 9));
    (CallGraph.Declare 3 10);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 11));
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 12 16));
    (CallGraph.Borrow Syntax.Shared (Syntax.Owner (0, [])) 13);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Via 0 [Syntax.Fst]) []) 14);
    (CallGraph.EndChild 15);
    (CallGraph.Perform (CallGraph.Assert true) 18);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (1, [])) []) 17);
    (CallGraph.Perform (CallGraph.Assert true) 18);
    (CallGraph.Eval (Core2.Call 3 [(Core2.Lend (Syntax.Owner (3, []))); (Core2.Lend (Syntax.Owner (1, [])))]) (CallGraph.Ignore 19));
    (CallGraph.Perform (CallGraph.TouchAt 0) 20);
    (CallGraph.Perform (CallGraph.Last 0) 21);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false)); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false)); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false)); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit false)); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (12, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (16, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (13, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LChild Syntax.Shared (GraphForward.Loc (0, [])) (GraphScope.Chain [] (GraphForward.Loc (0, []))) [(Syntax.Shared, (GraphForward.Loc (0, [])))]), []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (17, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (14, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LChild Syntax.Shared (GraphForward.Loc (0, [])) (GraphScope.Chain [] (GraphForward.Loc (0, []))) [(Syntax.Shared, (GraphForward.Loc (0, [])))]), []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [Syntax.Fst]))))], [(0, [])], []));
    (18, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (15, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [(GraphScope.LHidden, []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [Syntax.Fst]))))], [(0, [])], []));
    (18, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [(GraphScope.LHidden, []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [Syntax.Fst]))))], [(0, [])], []));
    (19, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [(GraphScope.LHidden, []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [Syntax.Fst]))))], [(0, [])], []));
    (20, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [(GraphScope.LHidden, []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [Syntax.Fst]))))], [(0, [])], []));
    (21, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [(GraphScope.LHidden, []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (22, [], [], ([], [], []))];
  [
    (23, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (22, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (23, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = false.
Proof. vm_compute. reflexivity. Qed.
End binding_call_else.

Module element_call_other.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 20); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 21); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 20); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 21)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [Syntax.Fst])) 4));
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [Syntax.Snd])) 5));
    (CallGraph.Declare 1 6);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 7));
    (CallGraph.Declare 2 8);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 9));
    (CallGraph.Declare 3 10);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 11));
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 12 14));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 13);
    (CallGraph.Perform (CallGraph.Assert true) 16);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (1, [])) []) 15);
    (CallGraph.Perform (CallGraph.Assert true) 16);
    (CallGraph.Eval (Core2.Call 3 [(Core2.Lend (Syntax.Owner (3, []))); (Core2.Lend (Syntax.Owner (2, [])))]) (CallGraph.Ignore 17));
    (CallGraph.Perform (CallGraph.TouchAt 0) 18);
    (CallGraph.Perform (CallGraph.Last 0) 19);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false)); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false)); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false)); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit false)); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (12, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (14, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (13, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (15, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (16, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (16, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (17, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (17, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (18, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (18, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (19, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (20, [], [], ([], [], []))];
  [
    (21, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (20, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (21, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = true.
Proof. vm_compute. reflexivity. Qed.
End element_call_other.

Module element_call_list.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 20); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 21); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 20); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 21)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [Syntax.Fst])) 4));
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [Syntax.Snd])) 5));
    (CallGraph.Declare 1 6);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 7));
    (CallGraph.Declare 2 8);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 9));
    (CallGraph.Declare 3 10);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 11));
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 12 14));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 13);
    (CallGraph.Perform (CallGraph.Assert true) 16);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (1, [])) []) 15);
    (CallGraph.Perform (CallGraph.Assert true) 16);
    (CallGraph.Eval (Core2.Call 3 [(Core2.Lend (Syntax.Owner (3, []))); (Core2.Lend (Syntax.Owner (0, [Syntax.Snd])))]) (CallGraph.Ignore 17));
    (CallGraph.Perform (CallGraph.TouchAt 0) 18);
    (CallGraph.Perform (CallGraph.Last 0) 19);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false)); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false)); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false)); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit false)); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (12, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (14, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (13, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (15, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (16, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (16, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (17, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (18, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (19, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit true) (@Syntax.Int Syntax.bit true)); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (20, [], [], ([], [], []))];
  [
    (21, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (20, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (21, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = false.
Proof. vm_compute. reflexivity. Qed.
End element_call_list.

Module grant_other.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 19); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 20); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 19); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 20)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 11 13));
    (CallGraph.Borrow Syntax.Shared (Syntax.Owner (0, [])) 12);
    (CallGraph.Perform (CallGraph.Assert true) 15);
    (CallGraph.Borrow Syntax.Shared (Syntax.Owner (1, [])) 14);
    (CallGraph.Perform (CallGraph.Assert true) 15);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (2, [])))]) (CallGraph.Ignore 16));
    (CallGraph.Perform (CallGraph.Inspect (Syntax.CopyInt (Syntax.Via 0 []))) 17);
    (CallGraph.EndChild 18);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LChild Syntax.Shared (GraphForward.Loc (0, [])) (GraphScope.Chain [] (GraphForward.Loc (0, []))) [(Syntax.Shared, (GraphForward.Loc (0, [])))]), []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LChild Syntax.Shared (GraphForward.Loc (1, [])) (GraphScope.Chain [] (GraphForward.Loc (1, []))) [(Syntax.Shared, (GraphForward.Loc (1, [])))]), []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LChild Syntax.Shared (GraphForward.Loc (0, [])) (GraphScope.Chain [] (GraphForward.Loc (0, []))) [(Syntax.Shared, (GraphForward.Loc (0, [])))]), []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LChild Syntax.Shared (GraphForward.Loc (1, [])) (GraphScope.Chain [] (GraphForward.Loc (1, []))) [(Syntax.Shared, (GraphForward.Loc (1, [])))]), []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LChild Syntax.Shared (GraphForward.Loc (0, [])) (GraphScope.Chain [] (GraphForward.Loc (0, []))) [(Syntax.Shared, (GraphForward.Loc (0, [])))]), []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LChild Syntax.Shared (GraphForward.Loc (1, [])) (GraphScope.Chain [] (GraphForward.Loc (1, []))) [(Syntax.Shared, (GraphForward.Loc (1, [])))]), []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LChild Syntax.Shared (GraphForward.Loc (0, [])) (GraphScope.Chain [] (GraphForward.Loc (0, []))) [(Syntax.Shared, (GraphForward.Loc (0, [])))]), []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LChild Syntax.Shared (GraphForward.Loc (1, [])) (GraphScope.Chain [] (GraphForward.Loc (1, []))) [(Syntax.Shared, (GraphForward.Loc (1, [])))]), []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [(GraphScope.LHidden, []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (19, [], [], ([], [], []))];
  [
    (20, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (19, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (20, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = true.
Proof. vm_compute. reflexivity. Qed.
End grant_other.

Module grant_source.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 19); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 20); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 19); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 20)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 11 13));
    (CallGraph.Borrow Syntax.Shared (Syntax.Owner (0, [])) 12);
    (CallGraph.Perform (CallGraph.Assert true) 15);
    (CallGraph.Borrow Syntax.Shared (Syntax.Owner (1, [])) 14);
    (CallGraph.Perform (CallGraph.Assert true) 15);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (0, [])))]) (CallGraph.Ignore 16));
    (CallGraph.Perform (CallGraph.Inspect (Syntax.CopyInt (Syntax.Via 0 []))) 17);
    (CallGraph.EndChild 18);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LChild Syntax.Shared (GraphForward.Loc (0, [])) (GraphScope.Chain [] (GraphForward.Loc (0, []))) [(Syntax.Shared, (GraphForward.Loc (0, [])))]), []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LChild Syntax.Shared (GraphForward.Loc (1, [])) (GraphScope.Chain [] (GraphForward.Loc (1, []))) [(Syntax.Shared, (GraphForward.Loc (1, [])))]), []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LChild Syntax.Shared (GraphForward.Loc (0, [])) (GraphScope.Chain [] (GraphForward.Loc (0, []))) [(Syntax.Shared, (GraphForward.Loc (0, [])))]), []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LChild Syntax.Shared (GraphForward.Loc (1, [])) (GraphScope.Chain [] (GraphForward.Loc (1, []))) [(Syntax.Shared, (GraphForward.Loc (1, [])))]), []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LChild Syntax.Shared (GraphForward.Loc (1, [])) (GraphScope.Chain [] (GraphForward.Loc (1, []))) [(Syntax.Shared, (GraphForward.Loc (1, [])))]), []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LChild Syntax.Shared (GraphForward.Loc (1, [])) (GraphScope.Chain [] (GraphForward.Loc (1, []))) [(Syntax.Shared, (GraphForward.Loc (1, [])))]), []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [(GraphScope.LHidden, []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (19, [], [], ([], [], []))];
  [
    (20, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (19, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (20, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = false.
Proof. vm_compute. reflexivity. Qed.
End grant_source.

Module loop_other.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 21); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 22); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 21); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 22)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 11);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 12 19));
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 13 15));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (1, [])) []) 14);
    (CallGraph.Perform (CallGraph.Assert true) 16);
    (CallGraph.Perform (CallGraph.Assert true) 16);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (2, [])))]) (CallGraph.Ignore 17));
    (CallGraph.Perform (CallGraph.TouchAt 0) 18);
    (CallGraph.Perform (CallGraph.Assert true) 11);
    (CallGraph.Perform (CallGraph.Last 0) 20);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []))];
  [
    (21, [], [], ([], [], []))];
  [
    (22, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (21, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (22, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = true.
Proof. vm_compute. reflexivity. Qed.
End loop_other.

Module loop_first.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 21); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 22); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 21); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 22)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 11);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 12 19));
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 13 15));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (1, [])) []) 14);
    (CallGraph.Perform (CallGraph.Assert true) 16);
    (CallGraph.Perform (CallGraph.Assert true) 16);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (0, [])))]) (CallGraph.Ignore 17));
    (CallGraph.Perform (CallGraph.TouchAt 0) 18);
    (CallGraph.Perform (CallGraph.Assert true) 11);
    (CallGraph.Perform (CallGraph.Last 0) 20);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []))];
  [
    (21, [], [], ([], [], []))];
  [
    (22, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (21, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (22, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = false.
Proof. vm_compute. reflexivity. Qed.
End loop_first.

Module loop_second.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 21); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 22); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 21); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 22)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 11);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 12 19));
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 13 15));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (1, [])) []) 14);
    (CallGraph.Perform (CallGraph.Assert true) 16);
    (CallGraph.Perform (CallGraph.Assert true) 16);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (1, [])))]) (CallGraph.Ignore 17));
    (CallGraph.Perform (CallGraph.TouchAt 0) 18);
    (CallGraph.Perform (CallGraph.Assert true) 11);
    (CallGraph.Perform (CallGraph.Last 0) 20);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []))];
  [
    (21, [], [], ([], [], []))];
  [
    (22, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (21, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (22, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = false.
Proof. vm_compute. reflexivity. Qed.
End loop_second.

Module branch_local.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 21); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 22); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 21); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 22)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 11 16));
    (CallGraph.Open Exit.Block 12);
    (CallGraph.Declare 4 13);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (4, [])) 14));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (4, [])) []) 15);
    (CallGraph.FallTo 18);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (1, [])) []) 17);
    (CallGraph.Perform (CallGraph.Assert true) 18);
    (CallGraph.Perform (CallGraph.TouchAt 0) 19);
    (CallGraph.Perform (CallGraph.Last 0) 20);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), []); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4)]); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4)]); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4)]); ((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (4, []))))], [(0, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (21, [], [], ([], [], []))];
  [
    (22, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (21, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (22, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = false.
Proof. vm_compute. reflexivity. Qed.
End branch_local.

Module second_store_same_name.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 16); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 17); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 16); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 17)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 11);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (1, [])) []) 12);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (0, [])))]) (CallGraph.Ignore 13));
    (CallGraph.Perform (CallGraph.TouchAt 0) 14);
    (CallGraph.Perform (CallGraph.Last 0) 15);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (16, [], [], ([], [], []))];
  [
    (17, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (16, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (17, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = true.
Proof. vm_compute. reflexivity. Qed.
End second_store_same_name.

Module second_store_new_name.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 18); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 19); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 18); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 19)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 11);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (1, [])) []) 12);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (0, [])))]) (CallGraph.Ignore 13));
    (CallGraph.Perform (CallGraph.TouchAt 0) 14);
    (CallGraph.Perform (CallGraph.TouchAt 1) 15);
    (CallGraph.Perform (CallGraph.Last 1) 16);
    (CallGraph.Perform (CallGraph.Last 0) 17);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []))];
  [
    (18, [], [], ([], [], []))];
  [
    (19, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (18, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (19, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = false.
Proof. vm_compute. reflexivity. Qed.
End second_store_new_name.

Module live_1.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 18); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 19); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 18); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 19)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 11 13));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 12);
    (CallGraph.Perform (CallGraph.Assert true) 15);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (1, [])) []) 14);
    (CallGraph.Perform (CallGraph.Assert true) 15);
    (CallGraph.Perform (CallGraph.TouchAt 0) 16);
    (CallGraph.Perform (CallGraph.Last 0) 17);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (18, [], [], ([], [], []))];
  [
    (19, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (18, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (19, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = true.
Proof. vm_compute. reflexivity. Qed.
End live_1.

Module live_2.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 25); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 26); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 25); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 26)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 11 13));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 12);
    (CallGraph.Perform (CallGraph.Assert true) 15);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (1, [])) []) 14);
    (CallGraph.Perform (CallGraph.Assert true) 15);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 16 18));
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (0, [])) []) 17);
    (CallGraph.Perform (CallGraph.Assert true) 20);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (1, [])) []) 19);
    (CallGraph.Perform (CallGraph.Assert true) 20);
    (CallGraph.Perform (CallGraph.TouchAt 0) 21);
    (CallGraph.Perform (CallGraph.TouchAt 1) 22);
    (CallGraph.Perform (CallGraph.Last 0) 23);
    (CallGraph.Perform (CallGraph.Last 1) 24);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(1, []); (0, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(1, []); (0, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(1, []); (0, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(1, []); (0, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(1, []); (0, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(1, []); (0, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (22, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(1, []); (0, [])], []));
    (22, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (22, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(1, []); (0, [])], []));
    (22, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (23, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(1, [])], []));
    (23, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, [])], []));
    (24, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (25, [], [], ([], [], []))];
  [
    (26, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (25, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (26, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = true.
Proof. vm_compute. reflexivity. Qed.
End live_2.

Module fill_one_name_other.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 22); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 23); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 22); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 23)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (3, [])) []) 11);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 12 18));
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 13 15));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 14);
    (CallGraph.Perform (CallGraph.Assert true) 17);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (1, [])) []) 16);
    (CallGraph.Perform (CallGraph.Assert true) 17);
    (CallGraph.Perform (CallGraph.Assert true) 11);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (2, [])))]) (CallGraph.Ignore 19));
    (CallGraph.Perform (CallGraph.TouchAt 0) 20);
    (CallGraph.Perform (CallGraph.Last 0) 21);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []))];
  [
    (22, [], [], ([], [], []))];
  [
    (23, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (22, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (23, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = true.
Proof. vm_compute. reflexivity. Qed.
End fill_one_name_other.

Module fill_one_name_first.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 22); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 23); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 22); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 23)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (3, [])) []) 11);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 12 18));
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 13 15));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 14);
    (CallGraph.Perform (CallGraph.Assert true) 17);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (1, [])) []) 16);
    (CallGraph.Perform (CallGraph.Assert true) 17);
    (CallGraph.Perform (CallGraph.Assert true) 11);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (0, [])))]) (CallGraph.Ignore 19));
    (CallGraph.Perform (CallGraph.TouchAt 0) 20);
    (CallGraph.Perform (CallGraph.Last 0) 21);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []))];
  [
    (22, [], [], ([], [], []))];
  [
    (23, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (22, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (23, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = false.
Proof. vm_compute. reflexivity. Qed.
End fill_one_name_first.

Module fill_split_other.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 25); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 26); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 25); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 26)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (3, [])) []) 11);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (3, [])) []) 12);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 13 19));
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 14 16));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 15);
    (CallGraph.Perform (CallGraph.Assert true) 18);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (1, [])) []) 17);
    (CallGraph.Perform (CallGraph.Assert true) 18);
    (CallGraph.Perform (CallGraph.Assert true) 12);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (2, [])))]) (CallGraph.Ignore 20));
    (CallGraph.Perform (CallGraph.TouchAt 0) 21);
    (CallGraph.Perform (CallGraph.TouchAt 1) 22);
    (CallGraph.Perform (CallGraph.Last 0) 23);
    (CallGraph.Perform (CallGraph.Last 1) 24);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (22, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (23, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (24, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (1, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (22, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (1, [])], []));
    (22, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (1, [])], []));
    (23, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (1, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (1, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (1, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (1, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (1, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (1, [])], []));
    (22, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (22, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (1, [])], []))];
  [
    (25, [], [], ([], [], []))];
  [
    (26, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (25, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (26, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = true.
Proof. vm_compute. reflexivity. Qed.
End fill_split_other.

Module fill_split_first.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 25); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 26); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 25); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 26)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (3, [])) []) 11);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (3, [])) []) 12);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 13 19));
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 14 16));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 15);
    (CallGraph.Perform (CallGraph.Assert true) 18);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (1, [])) []) 17);
    (CallGraph.Perform (CallGraph.Assert true) 18);
    (CallGraph.Perform (CallGraph.Assert true) 12);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (0, [])))]) (CallGraph.Ignore 20));
    (CallGraph.Perform (CallGraph.TouchAt 0) 21);
    (CallGraph.Perform (CallGraph.TouchAt 1) 22);
    (CallGraph.Perform (CallGraph.Last 0) 23);
    (CallGraph.Perform (CallGraph.Last 1) 24);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (22, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (23, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (24, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (1, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (1, [])], []));
    (22, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (1, [])], []));
    (23, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (1, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (1, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (1, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (1, [])], []))];
  [
    (25, [], [], ([], [], []))];
  [
    (26, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (25, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (26, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = false.
Proof. vm_compute. reflexivity. Qed.
End fill_split_first.

Module fill_split_second.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 25); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 26); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 25); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 26)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (3, [])) []) 11);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (3, [])) []) 12);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 13 19));
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 14 16));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 15);
    (CallGraph.Perform (CallGraph.Assert true) 18);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (1, [])) []) 17);
    (CallGraph.Perform (CallGraph.Assert true) 18);
    (CallGraph.Perform (CallGraph.Assert true) 12);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (1, [])))]) (CallGraph.Ignore 20));
    (CallGraph.Perform (CallGraph.TouchAt 0) 21);
    (CallGraph.Perform (CallGraph.TouchAt 1) 22);
    (CallGraph.Perform (CallGraph.Last 0) 23);
    (CallGraph.Perform (CallGraph.Last 1) 24);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (22, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (23, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (24, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (1, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (22, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (1, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (1, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (1, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (1, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (1, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (1, [])], []))];
  [
    (25, [], [], ([], [], []))];
  [
    (26, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (25, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (26, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = false.
Proof. vm_compute. reflexivity. Qed.
End fill_split_second.

Module fill_split_unseeded.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 23); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 24); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 23); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 24)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 11 17));
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 12 14));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 13);
    (CallGraph.Perform (CallGraph.Assert true) 16);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (1, [])) []) 15);
    (CallGraph.Perform (CallGraph.Assert true) 16);
    (CallGraph.Perform (CallGraph.Assert true) 10);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (2, [])))]) (CallGraph.Ignore 18));
    (CallGraph.Perform (CallGraph.TouchAt 0) 19);
    (CallGraph.Perform (CallGraph.TouchAt 1) 20);
    (CallGraph.Perform (CallGraph.Last 0) 21);
    (CallGraph.Perform (CallGraph.Last 1) 22);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, [])], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, [])], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (1, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (1, [])], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (1, [])], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (1, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (1, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (1, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (1, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (1, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (1, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (1, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, [])], []));
    (22, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (23, [], [], ([], [], []))];
  [
    (24, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (23, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (24, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = false.
Proof. vm_compute. reflexivity. Qed.
End fill_split_unseeded.

(* Too few names: this accepts a write to a source that is still viewed.
   The builder must not produce it. *)
Module push_one_name_first.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 17); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 18); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 17); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 18)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (3, [])) []) 11);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 12);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (1, [])) []) 13);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (0, [])))]) (CallGraph.Ignore 14));
    (CallGraph.Perform (CallGraph.TouchAt 0) 15);
    (CallGraph.Perform (CallGraph.Last 0) 16);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (17, [], [], ([], [], []))];
  [
    (18, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (17, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (18, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = true.
Proof. vm_compute. reflexivity. Qed.
End push_one_name_first.

Module push_split_first.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 20); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 21); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 20); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 21)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (3, [])) []) 11);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (3, [])) []) 12);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 13);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (1, [])) []) 14);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (0, [])))]) (CallGraph.Ignore 15));
    (CallGraph.Perform (CallGraph.TouchAt 0) 16);
    (CallGraph.Perform (CallGraph.TouchAt 1) 17);
    (CallGraph.Perform (CallGraph.Last 1) 18);
    (CallGraph.Perform (CallGraph.Last 0) 19);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []))];
  [
    (20, [], [], ([], [], []))];
  [
    (21, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (20, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (21, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = false.
Proof. vm_compute. reflexivity. Qed.
End push_split_first.

Module push_split_second.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 20); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 21); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 20); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 21)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (3, [])) []) 11);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (3, [])) []) 12);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 13);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (1, [])) []) 14);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (1, [])))]) (CallGraph.Ignore 15));
    (CallGraph.Perform (CallGraph.TouchAt 0) 16);
    (CallGraph.Perform (CallGraph.TouchAt 1) 17);
    (CallGraph.Perform (CallGraph.Last 1) 18);
    (CallGraph.Perform (CallGraph.Last 0) 19);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []))];
  [
    (20, [], [], ([], [], []))];
  [
    (21, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (20, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (21, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = false.
Proof. vm_compute. reflexivity. Qed.
End push_split_second.

Module push_split_other.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 20); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 21); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 20); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 21)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (3, [])) []) 11);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (3, [])) []) 12);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 13);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (1, [])) []) 14);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (2, [])))]) (CallGraph.Ignore 15));
    (CallGraph.Perform (CallGraph.TouchAt 0) 16);
    (CallGraph.Perform (CallGraph.TouchAt 1) 17);
    (CallGraph.Perform (CallGraph.Last 1) 18);
    (CallGraph.Perform (CallGraph.Last 0) 19);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (20, [], [], ([], [], []))];
  [
    (21, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (20, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (21, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = true.
Proof. vm_compute. reflexivity. Qed.
End push_split_other.

(* Too few names: this accepts a write to a source that is still viewed.
   The builder must not produce it. *)
Module joined_push_per_source_first.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 29); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 30); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 29); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 30)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (3, [])) []) 11);
    (CallGraph.Perform (CallGraph.WatchAt 2 (Syntax.Owner (3, [])) []) 12);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 13 15));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 14);
    (CallGraph.Perform (CallGraph.Assert true) 17);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (1, [])) []) 16);
    (CallGraph.Perform (CallGraph.Assert true) 17);
    (CallGraph.Perform (CallGraph.Alias 1 0) 18);
    (CallGraph.Perform (CallGraph.Alias 2 0) 19);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (3, [])) []) 20);
    (CallGraph.Perform (CallGraph.Alias 1 0) 21);
    (CallGraph.Perform (CallGraph.Alias 2 0) 22);
    (CallGraph.Perform (CallGraph.Last 0) 23);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (0, [])))]) (CallGraph.Ignore 24));
    (CallGraph.Perform (CallGraph.TouchAt 1) 25);
    (CallGraph.Perform (CallGraph.TouchAt 2) 26);
    (CallGraph.Perform (CallGraph.Last 1) 27);
    (CallGraph.Perform (CallGraph.Last 2) 28);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (2, []); (1, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (2, []); (1, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (2, []); (1, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (2, []); (1, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, []); (2, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, []); (2, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(2, []); (1, []); (0, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(2, []); (1, []); (0, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, []); (2, []); (1, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (2, []); (1, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(1, []); (0, []); (2, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, []); (2, [])], []));
    (22, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, []); (0, [])], []));
    (23, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (24, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (25, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (26, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (27, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, [])], []));
    (28, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (29, [], [], ([], [], []))];
  [
    (30, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (29, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (30, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = true.
Proof. vm_compute. reflexivity. Qed.
End joined_push_per_source_first.

Module joined_push_per_store_first.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 27); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 28); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 27); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 28)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (3, [])) []) 11);
    (CallGraph.Perform (CallGraph.WatchAt 2 (Syntax.Owner (3, [])) []) 12);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 13 15));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 14);
    (CallGraph.Perform (CallGraph.Assert true) 17);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (1, [])) []) 16);
    (CallGraph.Perform (CallGraph.Assert true) 17);
    (CallGraph.Perform (CallGraph.Alias 1 0) 18);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (3, [])) []) 19);
    (CallGraph.Perform (CallGraph.Alias 2 0) 20);
    (CallGraph.Perform (CallGraph.Last 0) 21);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (0, [])))]) (CallGraph.Ignore 22));
    (CallGraph.Perform (CallGraph.TouchAt 1) 23);
    (CallGraph.Perform (CallGraph.TouchAt 2) 24);
    (CallGraph.Perform (CallGraph.Last 1) 25);
    (CallGraph.Perform (CallGraph.Last 2) 26);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (2, []); (1, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (2, []); (1, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (2, []); (1, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (2, []); (1, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, []); (2, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, []); (2, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, []); (2, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, []); (2, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (0, []); (1, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (0, []); (1, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (22, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (23, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (24, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (25, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, [])], []));
    (26, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (27, [], [], ([], [], []))];
  [
    (28, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (27, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (28, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = false.
Proof. vm_compute. reflexivity. Qed.
End joined_push_per_store_first.

(* Too few names: this accepts a write to a source that is still viewed.
   The builder must not produce it. *)
Module joined_push_per_source_second.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 29); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 30); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 29); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 30)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (3, [])) []) 11);
    (CallGraph.Perform (CallGraph.WatchAt 2 (Syntax.Owner (3, [])) []) 12);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 13 15));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 14);
    (CallGraph.Perform (CallGraph.Assert true) 17);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (1, [])) []) 16);
    (CallGraph.Perform (CallGraph.Assert true) 17);
    (CallGraph.Perform (CallGraph.Alias 1 0) 18);
    (CallGraph.Perform (CallGraph.Alias 2 0) 19);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (3, [])) []) 20);
    (CallGraph.Perform (CallGraph.Alias 1 0) 21);
    (CallGraph.Perform (CallGraph.Alias 2 0) 22);
    (CallGraph.Perform (CallGraph.Last 0) 23);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (1, [])))]) (CallGraph.Ignore 24));
    (CallGraph.Perform (CallGraph.TouchAt 1) 25);
    (CallGraph.Perform (CallGraph.TouchAt 2) 26);
    (CallGraph.Perform (CallGraph.Last 1) 27);
    (CallGraph.Perform (CallGraph.Last 2) 28);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (2, []); (1, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (2, []); (1, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (2, []); (1, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (2, []); (1, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, []); (2, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, []); (2, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(2, []); (1, []); (0, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(2, []); (1, []); (0, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, []); (2, []); (1, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (2, []); (1, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(1, []); (0, []); (2, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, []); (2, [])], []));
    (22, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, []); (0, [])], []));
    (23, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (24, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (25, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (26, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (27, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, [])], []));
    (28, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (29, [], [], ([], [], []))];
  [
    (30, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (29, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (30, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = true.
Proof. vm_compute. reflexivity. Qed.
End joined_push_per_source_second.

Module joined_push_per_store_second.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 27); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 28); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 27); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 28)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (3, [])) []) 11);
    (CallGraph.Perform (CallGraph.WatchAt 2 (Syntax.Owner (3, [])) []) 12);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 13 15));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 14);
    (CallGraph.Perform (CallGraph.Assert true) 17);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (1, [])) []) 16);
    (CallGraph.Perform (CallGraph.Assert true) 17);
    (CallGraph.Perform (CallGraph.Alias 1 0) 18);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (3, [])) []) 19);
    (CallGraph.Perform (CallGraph.Alias 2 0) 20);
    (CallGraph.Perform (CallGraph.Last 0) 21);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (1, [])))]) (CallGraph.Ignore 22));
    (CallGraph.Perform (CallGraph.TouchAt 1) 23);
    (CallGraph.Perform (CallGraph.TouchAt 2) 24);
    (CallGraph.Perform (CallGraph.Last 1) 25);
    (CallGraph.Perform (CallGraph.Last 2) 26);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (2, []); (1, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (2, []); (1, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (2, []); (1, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (2, []); (1, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, []); (2, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, []); (2, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, []); (2, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, []); (2, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (0, []); (1, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (0, []); (1, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (22, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (23, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (24, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (25, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, [])], []));
    (26, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (27, [], [], ([], [], []))];
  [
    (28, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (27, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (28, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = false.
Proof. vm_compute. reflexivity. Qed.
End joined_push_per_store_second.

Module joined_push_per_source_other.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 29); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 30); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 29); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 30)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (3, [])) []) 11);
    (CallGraph.Perform (CallGraph.WatchAt 2 (Syntax.Owner (3, [])) []) 12);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 13 15));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 14);
    (CallGraph.Perform (CallGraph.Assert true) 17);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (1, [])) []) 16);
    (CallGraph.Perform (CallGraph.Assert true) 17);
    (CallGraph.Perform (CallGraph.Alias 1 0) 18);
    (CallGraph.Perform (CallGraph.Alias 2 0) 19);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (3, [])) []) 20);
    (CallGraph.Perform (CallGraph.Alias 1 0) 21);
    (CallGraph.Perform (CallGraph.Alias 2 0) 22);
    (CallGraph.Perform (CallGraph.Last 0) 23);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (2, [])))]) (CallGraph.Ignore 24));
    (CallGraph.Perform (CallGraph.TouchAt 1) 25);
    (CallGraph.Perform (CallGraph.TouchAt 2) 26);
    (CallGraph.Perform (CallGraph.Last 1) 27);
    (CallGraph.Perform (CallGraph.Last 2) 28);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (2, []); (1, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (2, []); (1, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (2, []); (1, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (2, []); (1, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, []); (2, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, []); (2, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(2, []); (1, []); (0, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(2, []); (1, []); (0, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, []); (2, []); (1, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (2, []); (1, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(1, []); (0, []); (2, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, []); (2, [])], []));
    (22, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, []); (0, [])], []));
    (23, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (24, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (25, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (26, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (27, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, [])], []));
    (28, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (29, [], [], ([], [], []))];
  [
    (30, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (29, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (30, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = true.
Proof. vm_compute. reflexivity. Qed.
End joined_push_per_source_other.

Module joined_push_per_store_other.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 27); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 28); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 27); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 28)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (3, [])) []) 11);
    (CallGraph.Perform (CallGraph.WatchAt 2 (Syntax.Owner (3, [])) []) 12);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 13 15));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 14);
    (CallGraph.Perform (CallGraph.Assert true) 17);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (1, [])) []) 16);
    (CallGraph.Perform (CallGraph.Assert true) 17);
    (CallGraph.Perform (CallGraph.Alias 1 0) 18);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (3, [])) []) 19);
    (CallGraph.Perform (CallGraph.Alias 2 0) 20);
    (CallGraph.Perform (CallGraph.Last 0) 21);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (2, [])))]) (CallGraph.Ignore 22));
    (CallGraph.Perform (CallGraph.TouchAt 1) 23);
    (CallGraph.Perform (CallGraph.TouchAt 2) 24);
    (CallGraph.Perform (CallGraph.Last 1) 25);
    (CallGraph.Perform (CallGraph.Last 2) 26);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (2, []); (1, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (2, []); (1, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (2, []); (1, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (2, []); (1, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, []); (2, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, []); (2, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, []); (2, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, []); (2, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (0, []); (1, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (0, []); (1, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (22, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (22, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (23, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (23, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (24, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (24, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (25, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, [])], []));
    (26, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (27, [], [], ([], [], []))];
  [
    (28, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (27, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (28, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = true.
Proof. vm_compute. reflexivity. Qed.
End joined_push_per_store_other.

Module joined_push_all_first.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 27); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 28); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 27); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 28)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (3, [])) []) 11);
    (CallGraph.Perform (CallGraph.WatchAt 2 (Syntax.Owner (3, [])) []) 12);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 13 15));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 14);
    (CallGraph.Perform (CallGraph.Assert true) 17);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (1, [])) []) 16);
    (CallGraph.Perform (CallGraph.Assert true) 17);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (0, [])) []) 18);
    (CallGraph.Perform (CallGraph.WatchAt 2 (Syntax.Owner (1, [])) []) 19);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (3, [])) []) 20);
    (CallGraph.Perform (CallGraph.Last 0) 21);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (0, [])))]) (CallGraph.Ignore 22));
    (CallGraph.Perform (CallGraph.TouchAt 1) 23);
    (CallGraph.Perform (CallGraph.TouchAt 2) 24);
    (CallGraph.Perform (CallGraph.Last 1) 25);
    (CallGraph.Perform (CallGraph.Last 2) 26);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (2, []); (1, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (2, []); (1, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (2, []); (1, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (2, []); (1, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, []); (2, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, []); (2, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(2, []); (1, []); (0, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(2, []); (1, []); (0, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (2, []); (1, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(2, []); (1, [])], []))];
  [
    (27, [], [], ([], [], []))];
  [
    (28, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (27, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (28, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = false.
Proof. vm_compute. reflexivity. Qed.
End joined_push_all_first.

Module joined_push_all_second.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 27); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 28); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 27); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 28)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (3, [])) []) 11);
    (CallGraph.Perform (CallGraph.WatchAt 2 (Syntax.Owner (3, [])) []) 12);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 13 15));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 14);
    (CallGraph.Perform (CallGraph.Assert true) 17);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (1, [])) []) 16);
    (CallGraph.Perform (CallGraph.Assert true) 17);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (0, [])) []) 18);
    (CallGraph.Perform (CallGraph.WatchAt 2 (Syntax.Owner (1, [])) []) 19);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (3, [])) []) 20);
    (CallGraph.Perform (CallGraph.Last 0) 21);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (1, [])))]) (CallGraph.Ignore 22));
    (CallGraph.Perform (CallGraph.TouchAt 1) 23);
    (CallGraph.Perform (CallGraph.TouchAt 2) 24);
    (CallGraph.Perform (CallGraph.Last 1) 25);
    (CallGraph.Perform (CallGraph.Last 2) 26);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (2, []); (1, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (2, []); (1, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (2, []); (1, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (2, []); (1, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, []); (2, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, []); (2, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(2, []); (1, []); (0, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(2, []); (1, []); (0, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (2, []); (1, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(2, []); (1, [])], []))];
  [
    (27, [], [], ([], [], []))];
  [
    (28, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (27, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (28, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = false.
Proof. vm_compute. reflexivity. Qed.
End joined_push_all_second.

Module joined_push_all_other.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 27); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 28); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 27); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 28)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (3, [])) []) 11);
    (CallGraph.Perform (CallGraph.WatchAt 2 (Syntax.Owner (3, [])) []) 12);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 13 15));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 14);
    (CallGraph.Perform (CallGraph.Assert true) 17);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (1, [])) []) 16);
    (CallGraph.Perform (CallGraph.Assert true) 17);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (0, [])) []) 18);
    (CallGraph.Perform (CallGraph.WatchAt 2 (Syntax.Owner (1, [])) []) 19);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (3, [])) []) 20);
    (CallGraph.Perform (CallGraph.Last 0) 21);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (2, [])))]) (CallGraph.Ignore 22));
    (CallGraph.Perform (CallGraph.TouchAt 1) 23);
    (CallGraph.Perform (CallGraph.TouchAt 2) 24);
    (CallGraph.Perform (CallGraph.Last 1) 25);
    (CallGraph.Perform (CallGraph.Last 2) 26);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (2, []); (1, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (2, []); (1, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (2, []); (1, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (2, []); (1, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, []); (2, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, []); (2, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(2, []); (1, []); (0, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(2, []); (1, []); (0, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (2, []); (1, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(2, []); (1, [])], []));
    (22, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(2, []); (1, [])], []));
    (23, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(2, []); (1, [])], []));
    (24, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(2, []); (1, [])], []));
    (25, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(2, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(2, [])], []));
    (26, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (27, [], [], ([], [], []))];
  [
    (28, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (27, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (28, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = true.
Proof. vm_compute. reflexivity. Qed.
End joined_push_all_other.

(* Every source is named on both branches, so this refuses a legal program
   that moved one of them. *)
Module joined_push_all_moved.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 28); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 29); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 28); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 29)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (3, [])) []) 11);
    (CallGraph.Perform (CallGraph.WatchAt 2 (Syntax.Owner (3, [])) []) 12);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 13 16));
    (CallGraph.Eval (Core2.Atom (Syntax.Move (1, []))) (CallGraph.Ignore 14));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 15);
    (CallGraph.Perform (CallGraph.Assert true) 18);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (1, [])) []) 17);
    (CallGraph.Perform (CallGraph.Assert true) 18);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (0, [])) []) 19);
    (CallGraph.Perform (CallGraph.WatchAt 2 (Syntax.Owner (1, [])) []) 20);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (3, [])) []) 21);
    (CallGraph.Perform (CallGraph.Last 0) 22);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (2, [])))]) (CallGraph.Ignore 23));
    (CallGraph.Perform (CallGraph.TouchAt 1) 24);
    (CallGraph.Perform (CallGraph.TouchAt 2) 25);
    (CallGraph.Perform (CallGraph.Last 1) 26);
    (CallGraph.Perform (CallGraph.Last 2) 27);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (2, []); (1, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (2, []); (1, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (2, []); (1, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (2, []); (1, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, []); (2, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, []); (2, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(2, []); (1, []); (0, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (2, []); (1, [])], []));
    (22, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(2, []); (1, [])], []));
    (23, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(2, []); (1, [])], []));
    (24, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(2, []); (1, [])], []));
    (25, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(2, []); (1, [])], []));
    (26, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(2, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(2, [])], []));
    (27, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (28, [], [], ([], [], []))];
  [
    (29, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (28, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (29, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = false.
Proof. vm_compute. reflexivity. Qed.
End joined_push_all_moved.

Module site_loop_after_first.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 21); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 22); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 21); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 22)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (3, [])) []) 11);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 12);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 13 16));
    (CallGraph.Perform (CallGraph.Alias 1 0) 14);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (1, [])) []) 15);
    (CallGraph.Perform (CallGraph.Assert true) 12);
    (CallGraph.Perform (CallGraph.Last 0) 17);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (0, [])))]) (CallGraph.Ignore 18));
    (CallGraph.Perform (CallGraph.TouchAt 1) 19);
    (CallGraph.Perform (CallGraph.Last 1) 20);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(1, []); (0, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, []); (1, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, []); (1, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, []); (1, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, []); (1, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(1, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (1, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (1, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (1, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (1, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, [])], []))];
  [
    (21, [], [], ([], [], []))];
  [
    (22, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (21, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (22, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = false.
Proof. vm_compute. reflexivity. Qed.
End site_loop_after_first.

Module site_loop_inside_first.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 21); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 22); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 21); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 22)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (3, [])) []) 11);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 12);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 13 17));
    (CallGraph.Perform (CallGraph.Alias 1 0) 14);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (1, [])) []) 15);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (0, [])))]) (CallGraph.Ignore 16));
    (CallGraph.Perform (CallGraph.Assert true) 12);
    (CallGraph.Perform (CallGraph.Last 0) 18);
    (CallGraph.Perform (CallGraph.TouchAt 1) 19);
    (CallGraph.Perform (CallGraph.Last 1) 20);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(1, []); (0, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, []); (1, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (21, [], [], ([], [], []))];
  [
    (22, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (21, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (22, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = false.
Proof. vm_compute. reflexivity. Qed.
End site_loop_inside_first.

Module site_loop_other.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 21); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 22); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 21); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 22)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (3, [])) []) 11);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 12);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 13 16));
    (CallGraph.Perform (CallGraph.Alias 1 0) 14);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (1, [])) []) 15);
    (CallGraph.Perform (CallGraph.Assert true) 12);
    (CallGraph.Perform (CallGraph.Last 0) 17);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (2, [])))]) (CallGraph.Ignore 18));
    (CallGraph.Perform (CallGraph.TouchAt 1) 19);
    (CallGraph.Perform (CallGraph.Last 1) 20);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(1, []); (0, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, []); (1, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, []); (1, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, []); (1, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, []); (1, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(1, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (1, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(1, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (1, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(1, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (1, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (1, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, [])], []))];
  [
    (21, [], [], ([], [], []))];
  [
    (22, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (21, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (22, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = true.
Proof. vm_compute. reflexivity. Qed.
End site_loop_other.

(* Too few names: this accepts a write to a source that is still viewed.
   The builder must not produce it. *)
Module result_one_name_first.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 16); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 17); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 16); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 17)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 11);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (1, [])) []) 12);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (0, [])))]) (CallGraph.Ignore 13));
    (CallGraph.Perform (CallGraph.TouchAt 0) 14);
    (CallGraph.Perform (CallGraph.Last 0) 15);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (16, [], [], ([], [], []))];
  [
    (17, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (16, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (17, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = true.
Proof. vm_compute. reflexivity. Qed.
End result_one_name_first.

Module result_two_names_first.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 18); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 19); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 18); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 19)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 11);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (1, [])) []) 12);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (0, [])))]) (CallGraph.Ignore 13));
    (CallGraph.Perform (CallGraph.TouchAt 0) 14);
    (CallGraph.Perform (CallGraph.TouchAt 1) 15);
    (CallGraph.Perform (CallGraph.Last 0) 16);
    (CallGraph.Perform (CallGraph.Last 1) 17);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []))];
  [
    (18, [], [], ([], [], []))];
  [
    (19, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (18, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (19, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = false.
Proof. vm_compute. reflexivity. Qed.
End result_two_names_first.

Module result_two_names_second.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 18); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 19); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 18); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 19)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 11);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (1, [])) []) 12);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (1, [])))]) (CallGraph.Ignore 13));
    (CallGraph.Perform (CallGraph.TouchAt 0) 14);
    (CallGraph.Perform (CallGraph.TouchAt 1) 15);
    (CallGraph.Perform (CallGraph.Last 0) 16);
    (CallGraph.Perform (CallGraph.Last 1) 17);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []))];
  [
    (18, [], [], ([], [], []))];
  [
    (19, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (18, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (19, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = false.
Proof. vm_compute. reflexivity. Qed.
End result_two_names_second.

Module result_two_names_other.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 18); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 19); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 18); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 19)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 11);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (1, [])) []) 12);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (2, [])))]) (CallGraph.Ignore 13));
    (CallGraph.Perform (CallGraph.TouchAt 0) 14);
    (CallGraph.Perform (CallGraph.TouchAt 1) 15);
    (CallGraph.Perform (CallGraph.Last 0) 16);
    (CallGraph.Perform (CallGraph.Last 1) 17);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (18, [], [], ([], [], []))];
  [
    (19, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (18, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (19, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = true.
Proof. vm_compute. reflexivity. Qed.
End result_two_names_other.

Module per_store_moved_other.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 24); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 25); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 24); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 25)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (3, [])) []) 11);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 12 15));
    (CallGraph.Eval (Core2.Atom (Syntax.Move (1, []))) (CallGraph.Ignore 13));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 14);
    (CallGraph.Perform (CallGraph.Assert true) 17);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (1, [])) []) 16);
    (CallGraph.Perform (CallGraph.Assert true) 17);
    (CallGraph.Perform (CallGraph.Alias 1 0) 18);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (3, [])) []) 19);
    (CallGraph.Perform (CallGraph.Last 0) 20);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (2, [])))]) (CallGraph.Ignore 21));
    (CallGraph.Perform (CallGraph.TouchAt 1) 22);
    (CallGraph.Perform (CallGraph.Last 1) 23);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(1, []); (0, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (1, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, []); (1, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(1, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(1, [])], []));
    (22, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, [])], []));
    (22, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(1, [])], []));
    (23, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (23, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (24, [], [], ([], [], []))];
  [
    (25, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (24, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (25, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = true.
Proof. vm_compute. reflexivity. Qed.
End per_store_moved_other.

Module per_store_moved_first.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 24); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 25); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 24); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 25)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (3, [])) []) 11);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 12 15));
    (CallGraph.Eval (Core2.Atom (Syntax.Move (1, []))) (CallGraph.Ignore 13));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 14);
    (CallGraph.Perform (CallGraph.Assert true) 17);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (1, [])) []) 16);
    (CallGraph.Perform (CallGraph.Assert true) 17);
    (CallGraph.Perform (CallGraph.Alias 1 0) 18);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (3, [])) []) 19);
    (CallGraph.Perform (CallGraph.Last 0) 20);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (0, [])))]) (CallGraph.Ignore 21));
    (CallGraph.Perform (CallGraph.TouchAt 1) 22);
    (CallGraph.Perform (CallGraph.Last 1) 23);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (1, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(1, []); (0, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (1, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, []); (1, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(1, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, [])], []));
    (22, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, [])], []));
    (23, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (24, [], [], ([], [], []))];
  [
    (25, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (24, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (25, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = false.
Proof. vm_compute. reflexivity. Qed.
End per_store_moved_first.

Module mixed_first.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 23); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 24); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 23); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 24)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 11 14));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 12);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (1, [])) []) 13);
    (CallGraph.Perform (CallGraph.Assert true) 17);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (2, [])) []) 15);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (3, [])) []) 16);
    (CallGraph.Perform (CallGraph.Assert true) 17);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (0, [])))]) (CallGraph.Ignore 18));
    (CallGraph.Perform (CallGraph.TouchAt 0) 19);
    (CallGraph.Perform (CallGraph.TouchAt 1) 20);
    (CallGraph.Perform (CallGraph.Last 0) 21);
    (CallGraph.Perform (CallGraph.Last 1) 22);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (2, []))))], [(0, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, [])], []));
    (22, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (23, [], [], ([], [], []))];
  [
    (24, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (23, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (24, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = false.
Proof. vm_compute. reflexivity. Qed.
End mixed_first.

Module mixed_second.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 23); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 24); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 23); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 24)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 11 14));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 12);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (1, [])) []) 13);
    (CallGraph.Perform (CallGraph.Assert true) 17);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (2, [])) []) 15);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (3, [])) []) 16);
    (CallGraph.Perform (CallGraph.Assert true) 17);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (1, [])))]) (CallGraph.Ignore 18));
    (CallGraph.Perform (CallGraph.TouchAt 0) 19);
    (CallGraph.Perform (CallGraph.TouchAt 1) 20);
    (CallGraph.Perform (CallGraph.Last 0) 21);
    (CallGraph.Perform (CallGraph.Last 1) 22);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (2, []))))], [(0, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, [])], []));
    (22, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (23, [], [], ([], [], []))];
  [
    (24, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (23, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (24, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = false.
Proof. vm_compute. reflexivity. Qed.
End mixed_second.

Module mixed_else.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 23); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 24); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 23); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 24)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 11 14));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 12);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (1, [])) []) 13);
    (CallGraph.Perform (CallGraph.Assert true) 17);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (2, [])) []) 15);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (3, [])) []) 16);
    (CallGraph.Perform (CallGraph.Assert true) 17);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (2, [])))]) (CallGraph.Ignore 18));
    (CallGraph.Perform (CallGraph.TouchAt 0) 19);
    (CallGraph.Perform (CallGraph.TouchAt 1) 20);
    (CallGraph.Perform (CallGraph.Last 0) 21);
    (CallGraph.Perform (CallGraph.Last 1) 22);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (2, []))))], [(0, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, [])], []));
    (22, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (23, [], [], ([], [], []))];
  [
    (24, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (23, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (24, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = false.
Proof. vm_compute. reflexivity. Qed.
End mixed_else.

Module mixed_unbound.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 22); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 23); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 22); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 23)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 11 14));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 12);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (1, [])) []) 13);
    (CallGraph.Perform (CallGraph.Assert true) 16);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (2, [])) []) 15);
    (CallGraph.Perform (CallGraph.Assert true) 16);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (3, [])))]) (CallGraph.Ignore 17));
    (CallGraph.Perform (CallGraph.TouchAt 0) 18);
    (CallGraph.Perform (CallGraph.TouchAt 1) 19);
    (CallGraph.Perform (CallGraph.Last 0) 20);
    (CallGraph.Perform (CallGraph.Last 1) 21);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (2, []))))], [(0, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (2, []))))], [(0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (2, []))))], [(0, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (2, []))))], [(0, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (22, [], [], ([], [], []))];
  [
    (23, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (22, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (23, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = false.
Proof. vm_compute. reflexivity. Qed.
End mixed_unbound.

Module mixed_store_first.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 33); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 34); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 33); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 34)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Declare 4 11);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (4, [])) 12));
    (CallGraph.Perform (CallGraph.WatchAt 2 (Syntax.Owner (3, [])) []) 13);
    (CallGraph.Perform (CallGraph.WatchAt 3 (Syntax.Owner (3, [])) []) 14);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 15 18));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 16);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (1, [])) []) 17);
    (CallGraph.Perform (CallGraph.Assert true) 21);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (2, [])) []) 19);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (3, [])) []) 20);
    (CallGraph.Perform (CallGraph.Assert true) 21);
    (CallGraph.Perform (CallGraph.Alias 2 0) 22);
    (CallGraph.Perform (CallGraph.Alias 3 1) 23);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (3, [])) []) 24);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (3, [])) []) 25);
    (CallGraph.Perform (CallGraph.Last 0) 26);
    (CallGraph.Perform (CallGraph.Last 1) 27);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (0, [])))]) (CallGraph.Ignore 28));
    (CallGraph.Perform (CallGraph.TouchAt 2) 29);
    (CallGraph.Perform (CallGraph.TouchAt 3) 30);
    (CallGraph.Perform (CallGraph.Last 2) 31);
    (CallGraph.Perform (CallGraph.Last 3) 32);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(2, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(3, []); (2, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(2, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(3, []); (2, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(2, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(3, []); (2, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (3, []); (2, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (3, []); (2, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, []); (3, []); (2, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, []); (3, []); (2, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, []); (3, []); (2, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, []); (3, []); (2, [])], []));
    (22, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, []); (0, []); (3, [])], []));
    (22, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, []); (0, []); (3, [])], []));
    (23, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(3, []); (2, []); (1, []); (0, [])], []));
    (23, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(3, []); (2, []); (1, []); (0, [])], []));
    (24, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (3, []); (2, []); (1, [])], []));
    (24, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (3, []); (2, []); (1, [])], []));
    (25, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, []); (3, []); (2, [])], []));
    (25, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, []); (3, []); (2, [])], []));
    (26, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (3, []); (2, [])], []));
    (26, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (3, []); (2, [])], []));
    (27, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(2, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(3, []); (2, [])], []));
    (27, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(2, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(3, []); (2, [])], []));
    (28, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(2, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(3, []); (2, [])], []));
    (29, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(2, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(3, []); (2, [])], []));
    (30, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(2, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(3, []); (2, [])], []));
    (31, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(3, [])], []));
    (32, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (33, [], [], ([], [], []))];
  [
    (34, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (33, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (34, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = false.
Proof. vm_compute. reflexivity. Qed.
End mixed_store_first.

Module mixed_store_second.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 33); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 34); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 33); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 34)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Declare 4 11);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (4, [])) 12));
    (CallGraph.Perform (CallGraph.WatchAt 2 (Syntax.Owner (3, [])) []) 13);
    (CallGraph.Perform (CallGraph.WatchAt 3 (Syntax.Owner (3, [])) []) 14);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 15 18));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 16);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (1, [])) []) 17);
    (CallGraph.Perform (CallGraph.Assert true) 21);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (2, [])) []) 19);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (3, [])) []) 20);
    (CallGraph.Perform (CallGraph.Assert true) 21);
    (CallGraph.Perform (CallGraph.Alias 2 0) 22);
    (CallGraph.Perform (CallGraph.Alias 3 1) 23);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (3, [])) []) 24);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (3, [])) []) 25);
    (CallGraph.Perform (CallGraph.Last 0) 26);
    (CallGraph.Perform (CallGraph.Last 1) 27);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (1, [])))]) (CallGraph.Ignore 28));
    (CallGraph.Perform (CallGraph.TouchAt 2) 29);
    (CallGraph.Perform (CallGraph.TouchAt 3) 30);
    (CallGraph.Perform (CallGraph.Last 2) 31);
    (CallGraph.Perform (CallGraph.Last 3) 32);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(2, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(3, []); (2, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(2, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(3, []); (2, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(2, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(3, []); (2, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (3, []); (2, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (3, []); (2, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, []); (3, []); (2, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, []); (3, []); (2, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, []); (3, []); (2, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, []); (3, []); (2, [])], []));
    (22, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, []); (0, []); (3, [])], []));
    (22, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, []); (0, []); (3, [])], []));
    (23, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(3, []); (2, []); (1, []); (0, [])], []));
    (23, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(3, []); (2, []); (1, []); (0, [])], []));
    (24, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (3, []); (2, []); (1, [])], []));
    (24, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (3, []); (2, []); (1, [])], []));
    (25, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, []); (3, []); (2, [])], []));
    (25, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, []); (3, []); (2, [])], []));
    (26, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (3, []); (2, [])], []));
    (26, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (3, []); (2, [])], []));
    (27, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(2, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(3, []); (2, [])], []));
    (27, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(2, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(3, []); (2, [])], []));
    (28, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(2, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(3, []); (2, [])], []));
    (29, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(2, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(3, []); (2, [])], []));
    (30, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(2, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(3, []); (2, [])], []));
    (31, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(3, [])], []));
    (32, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (33, [], [], ([], [], []))];
  [
    (34, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (33, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (34, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = false.
Proof. vm_compute. reflexivity. Qed.
End mixed_store_second.

Module mixed_store_else.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 33); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 34); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 33); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 34)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Declare 4 11);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (4, [])) 12));
    (CallGraph.Perform (CallGraph.WatchAt 2 (Syntax.Owner (3, [])) []) 13);
    (CallGraph.Perform (CallGraph.WatchAt 3 (Syntax.Owner (3, [])) []) 14);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 15 18));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 16);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (1, [])) []) 17);
    (CallGraph.Perform (CallGraph.Assert true) 21);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (2, [])) []) 19);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (3, [])) []) 20);
    (CallGraph.Perform (CallGraph.Assert true) 21);
    (CallGraph.Perform (CallGraph.Alias 2 0) 22);
    (CallGraph.Perform (CallGraph.Alias 3 1) 23);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (3, [])) []) 24);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (3, [])) []) 25);
    (CallGraph.Perform (CallGraph.Last 0) 26);
    (CallGraph.Perform (CallGraph.Last 1) 27);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (2, [])))]) (CallGraph.Ignore 28));
    (CallGraph.Perform (CallGraph.TouchAt 2) 29);
    (CallGraph.Perform (CallGraph.TouchAt 3) 30);
    (CallGraph.Perform (CallGraph.Last 2) 31);
    (CallGraph.Perform (CallGraph.Last 3) 32);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(2, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(3, []); (2, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(2, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(3, []); (2, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(2, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(3, []); (2, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (3, []); (2, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (3, []); (2, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, []); (3, []); (2, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, []); (3, []); (2, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, []); (3, []); (2, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, []); (3, []); (2, [])], []));
    (22, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, []); (0, []); (3, [])], []));
    (22, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, []); (0, []); (3, [])], []));
    (23, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(3, []); (2, []); (1, []); (0, [])], []));
    (23, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(3, []); (2, []); (1, []); (0, [])], []));
    (24, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (3, []); (2, []); (1, [])], []));
    (24, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (3, []); (2, []); (1, [])], []));
    (25, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, []); (3, []); (2, [])], []));
    (25, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, []); (3, []); (2, [])], []));
    (26, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (3, []); (2, [])], []));
    (26, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (3, []); (2, [])], []));
    (27, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(2, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(3, []); (2, [])], []));
    (27, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(2, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(3, []); (2, [])], []));
    (28, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(2, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(3, []); (2, [])], []));
    (29, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(2, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(3, []); (2, [])], []));
    (30, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(2, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(3, []); (2, [])], []));
    (31, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(3, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(3, [])], []));
    (32, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (33, [], [], ([], [], []))];
  [
    (34, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (33, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (34, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = false.
Proof. vm_compute. reflexivity. Qed.
End mixed_store_else.

Module mixed_store_other.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 33); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 34); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 33); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 34)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Declare 4 11);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (4, [])) 12));
    (CallGraph.Perform (CallGraph.WatchAt 2 (Syntax.Owner (3, [])) []) 13);
    (CallGraph.Perform (CallGraph.WatchAt 3 (Syntax.Owner (3, [])) []) 14);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Test 15 18));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (0, [])) []) 16);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (1, [])) []) 17);
    (CallGraph.Perform (CallGraph.Assert true) 21);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (2, [])) []) 19);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (3, [])) []) 20);
    (CallGraph.Perform (CallGraph.Assert true) 21);
    (CallGraph.Perform (CallGraph.Alias 2 0) 22);
    (CallGraph.Perform (CallGraph.Alias 3 1) 23);
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (3, [])) []) 24);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (3, [])) []) 25);
    (CallGraph.Perform (CallGraph.Last 0) 26);
    (CallGraph.Perform (CallGraph.Last 1) 27);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (4, [])))]) (CallGraph.Ignore 28));
    (CallGraph.Perform (CallGraph.TouchAt 2) 29);
    (CallGraph.Perform (CallGraph.TouchAt 3) 30);
    (CallGraph.Perform (CallGraph.Last 2) 31);
    (CallGraph.Perform (CallGraph.Last 3) 32);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(2, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(3, []); (2, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(2, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(3, []); (2, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(2, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(3, []); (2, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (3, []); (2, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (3, []); (2, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, []); (3, []); (2, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, []); (3, []); (2, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, []); (3, []); (2, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, []); (3, []); (2, [])], []));
    (22, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, []); (0, []); (3, [])], []));
    (22, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, []); (0, []); (3, [])], []));
    (23, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(3, []); (2, []); (1, []); (0, [])], []));
    (23, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(3, []); (2, []); (1, []); (0, [])], []));
    (24, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(0, []); (3, []); (2, []); (1, [])], []));
    (24, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, []); (3, []); (2, []); (1, [])], []));
    (25, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, []); (3, []); (2, [])], []));
    (25, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, []); (3, []); (2, [])], []));
    (26, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (3, []); (2, [])], []));
    (26, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (3, []); (2, [])], []));
    (27, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(2, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(3, []); (2, [])], []));
    (27, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(2, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(3, []); (2, [])], []));
    (28, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(2, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(3, []); (2, [])], []));
    (28, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(2, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(3, []); (2, [])], []));
    (29, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(2, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(3, []); (2, [])], []));
    (29, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(2, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(3, []); (2, [])], []));
    (30, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(2, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(3, []); (2, [])], []));
    (30, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(2, (GraphNames.SLoan (GraphForward.Loc (2, [])))); (3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(3, []); (2, [])], []));
    (31, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(3, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(3, [])], []));
    (31, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(3, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(3, [])], []));
    (32, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 4); (CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (33, [], [], ([], [], []))];
  [
    (34, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (33, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (34, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = true.
Proof. vm_compute. reflexivity. Qed.
End mixed_store_other.

(* Too few names: this accepts a write to a source that is still viewed.
   The builder must not produce it. *)
Module fed_back_2_names_first.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 23); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 24); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 23); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 24)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (3, [])) []) 11);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (3, [])) []) 12);
    (CallGraph.Perform (CallGraph.WatchAt 9 (Syntax.Owner (0, [])) []) 13);
    (CallGraph.Perform (CallGraph.Alias 1 9) 14);
    (CallGraph.Perform (CallGraph.WatchAt 9 (Syntax.Owner (1, [])) []) 15);
    (CallGraph.Perform (CallGraph.Alias 1 9) 16);
    (CallGraph.Perform (CallGraph.Last 9) 17);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (0, [])))]) (CallGraph.Ignore 18));
    (CallGraph.Perform (CallGraph.TouchAt 0) 19);
    (CallGraph.Perform (CallGraph.TouchAt 1) 20);
    (CallGraph.Perform (CallGraph.Last 0) 21);
    (CallGraph.Perform (CallGraph.Last 1) 22);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (9, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(9, []); (1, []); (0, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (9, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(1, []); (9, []); (0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (9, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(9, []); (1, []); (0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (9, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (9, []); (0, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, [])], []));
    (22, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (23, [], [], ([], [], []))];
  [
    (24, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (23, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (24, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = true.
Proof. vm_compute. reflexivity. Qed.
End fed_back_2_names_first.

Module fed_back_2_names_second.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 23); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 24); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 23); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 24)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (3, [])) []) 11);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (3, [])) []) 12);
    (CallGraph.Perform (CallGraph.WatchAt 9 (Syntax.Owner (0, [])) []) 13);
    (CallGraph.Perform (CallGraph.Alias 1 9) 14);
    (CallGraph.Perform (CallGraph.WatchAt 9 (Syntax.Owner (1, [])) []) 15);
    (CallGraph.Perform (CallGraph.Alias 1 9) 16);
    (CallGraph.Perform (CallGraph.Last 9) 17);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (1, [])))]) (CallGraph.Ignore 18));
    (CallGraph.Perform (CallGraph.TouchAt 0) 19);
    (CallGraph.Perform (CallGraph.TouchAt 1) 20);
    (CallGraph.Perform (CallGraph.Last 0) 21);
    (CallGraph.Perform (CallGraph.Last 1) 22);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (9, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(9, []); (1, []); (0, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (9, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(1, []); (9, []); (0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (9, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(9, []); (1, []); (0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (9, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (9, []); (0, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []))];
  [
    (23, [], [], ([], [], []))];
  [
    (24, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (23, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (24, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = false.
Proof. vm_compute. reflexivity. Qed.
End fed_back_2_names_second.

Module fed_back_2_names_other.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 23); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 24); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 23); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 24)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (3, [])) []) 11);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (3, [])) []) 12);
    (CallGraph.Perform (CallGraph.WatchAt 9 (Syntax.Owner (0, [])) []) 13);
    (CallGraph.Perform (CallGraph.Alias 1 9) 14);
    (CallGraph.Perform (CallGraph.WatchAt 9 (Syntax.Owner (1, [])) []) 15);
    (CallGraph.Perform (CallGraph.Alias 1 9) 16);
    (CallGraph.Perform (CallGraph.Last 9) 17);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (2, [])))]) (CallGraph.Ignore 18));
    (CallGraph.Perform (CallGraph.TouchAt 0) 19);
    (CallGraph.Perform (CallGraph.TouchAt 1) 20);
    (CallGraph.Perform (CallGraph.Last 0) 21);
    (CallGraph.Perform (CallGraph.Last 1) 22);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (9, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(9, []); (1, []); (0, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (9, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(1, []); (9, []); (0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (9, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(9, []); (1, []); (0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (9, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (9, []); (0, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, []); (0, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(1, [])], []));
    (22, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (23, [], [], ([], [], []))];
  [
    (24, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (23, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (24, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = true.
Proof. vm_compute. reflexivity. Qed.
End fed_back_2_names_other.

Module fed_back_3_names_first.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 26); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 27); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 26); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 27)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (3, [])) []) 11);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (3, [])) []) 12);
    (CallGraph.Perform (CallGraph.WatchAt 2 (Syntax.Owner (3, [])) []) 13);
    (CallGraph.Perform (CallGraph.WatchAt 9 (Syntax.Owner (0, [])) []) 14);
    (CallGraph.Perform (CallGraph.Alias 1 9) 15);
    (CallGraph.Perform (CallGraph.WatchAt 9 (Syntax.Owner (1, [])) []) 16);
    (CallGraph.Perform (CallGraph.Alias 2 9) 17);
    (CallGraph.Perform (CallGraph.Last 9) 18);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (0, [])))]) (CallGraph.Ignore 19));
    (CallGraph.Perform (CallGraph.TouchAt 0) 20);
    (CallGraph.Perform (CallGraph.TouchAt 1) 21);
    (CallGraph.Perform (CallGraph.TouchAt 2) 22);
    (CallGraph.Perform (CallGraph.Last 0) 23);
    (CallGraph.Perform (CallGraph.Last 1) 24);
    (CallGraph.Perform (CallGraph.Last 2) 25);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, []); (0, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (9, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(9, []); (2, []); (1, []); (0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (9, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(1, []); (9, []); (2, []); (0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (9, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(9, []); (1, []); (2, []); (0, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (9, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(2, []); (9, []); (1, []); (0, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(2, []); (1, []); (0, [])], []))];
  [
    (26, [], [], ([], [], []))];
  [
    (27, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (26, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (27, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = false.
Proof. vm_compute. reflexivity. Qed.
End fed_back_3_names_first.

Module fed_back_3_names_second.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 26); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 27); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 26); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 27)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (3, [])) []) 11);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (3, [])) []) 12);
    (CallGraph.Perform (CallGraph.WatchAt 2 (Syntax.Owner (3, [])) []) 13);
    (CallGraph.Perform (CallGraph.WatchAt 9 (Syntax.Owner (0, [])) []) 14);
    (CallGraph.Perform (CallGraph.Alias 1 9) 15);
    (CallGraph.Perform (CallGraph.WatchAt 9 (Syntax.Owner (1, [])) []) 16);
    (CallGraph.Perform (CallGraph.Alias 2 9) 17);
    (CallGraph.Perform (CallGraph.Last 9) 18);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (1, [])))]) (CallGraph.Ignore 19));
    (CallGraph.Perform (CallGraph.TouchAt 0) 20);
    (CallGraph.Perform (CallGraph.TouchAt 1) 21);
    (CallGraph.Perform (CallGraph.TouchAt 2) 22);
    (CallGraph.Perform (CallGraph.Last 0) 23);
    (CallGraph.Perform (CallGraph.Last 1) 24);
    (CallGraph.Perform (CallGraph.Last 2) 25);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, []); (0, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (9, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(9, []); (2, []); (1, []); (0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (9, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(1, []); (9, []); (2, []); (0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (9, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(9, []); (1, []); (2, []); (0, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (9, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(2, []); (9, []); (1, []); (0, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(2, []); (1, []); (0, [])], []))];
  [
    (26, [], [], ([], [], []))];
  [
    (27, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (26, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (27, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = false.
Proof. vm_compute. reflexivity. Qed.
End fed_back_3_names_second.

Module fed_back_3_names_other.
Definition g : CallGraph.program :=
  (CallGraph.Program [((Core2.Def [] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [(@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt); (@Syntax.Int Syntax.erased tt)] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 1); ((Core2.Def [] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 26); ((Core2.Def [(Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 27); ((Core2.Def [(Core1.ByBorrow, (@Syntax.Int Syntax.erased tt)); (Core1.ByMut, (@Syntax.Int Syntax.erased tt))] (Core1.Owned (@Syntax.Int Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 26); ((Core2.Def [(Core1.ByMut, (@Syntax.Record Syntax.erased (@Syntax.Int Syntax.erased tt) (@Syntax.Int Syntax.erased tt)))] (Core1.Owned (@Syntax.Unit Syntax.erased tt)) [] Core2.Skip1 (Core2.ReturnOwned (Core2.Atom (Syntax.Lit Syntax.unit_val)))), 27)]
  (fun pc => List.nth_error [
    (CallGraph.Eval (Core2.Call 0 []) CallGraph.Give);
    (CallGraph.Open Exit.Block 2);
    (CallGraph.Declare 0 3);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (0, [])) 4));
    (CallGraph.Declare 1 5);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (1, [])) 6));
    (CallGraph.Declare 2 7);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (2, [])) 8));
    (CallGraph.Declare 3 9);
    (CallGraph.Eval (Core2.Call 1 []) (CallGraph.Store (Syntax.Owner (3, [])) 10));
    (CallGraph.Perform (CallGraph.WatchAt 0 (Syntax.Owner (3, [])) []) 11);
    (CallGraph.Perform (CallGraph.WatchAt 1 (Syntax.Owner (3, [])) []) 12);
    (CallGraph.Perform (CallGraph.WatchAt 2 (Syntax.Owner (3, [])) []) 13);
    (CallGraph.Perform (CallGraph.WatchAt 9 (Syntax.Owner (0, [])) []) 14);
    (CallGraph.Perform (CallGraph.Alias 1 9) 15);
    (CallGraph.Perform (CallGraph.WatchAt 9 (Syntax.Owner (1, [])) []) 16);
    (CallGraph.Perform (CallGraph.Alias 2 9) 17);
    (CallGraph.Perform (CallGraph.Last 9) 18);
    (CallGraph.Eval (Core2.Call 2 [(Core2.Lend (Syntax.Owner (2, [])))]) (CallGraph.Ignore 19));
    (CallGraph.Perform (CallGraph.TouchAt 0) 20);
    (CallGraph.Perform (CallGraph.TouchAt 1) 21);
    (CallGraph.Perform (CallGraph.TouchAt 2) 22);
    (CallGraph.Perform (CallGraph.Last 0) 23);
    (CallGraph.Perform (CallGraph.Last 1) 24);
    (CallGraph.Perform (CallGraph.Last 2) 25);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Int Syntax.carrier (0)%Z))) CallGraph.Give);
    (CallGraph.Eval (Core2.Atom (Syntax.Lit (@Syntax.Unit Syntax.carrier tt))) CallGraph.Give)] pc)
  (fun pc => match List.nth_error [None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None; None] pc with Some r => r | None => None end)).
Definition ifc : GraphCallback.iface := fun pc =>
  None.
Definition own (pc : nat) : option (nat * nat) :=
  None.
Definition ph : list (Core2.definition * nat) := [].
Definition evidence : list (list GraphIndex.row8) := [
  [
    (1, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []));
    (2, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [])], ([], [], []));
    (3, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (4, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 0)])], ([], [], []));
    (5, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (6, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (7, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (8, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (9, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit false)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (10, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []));
    (11, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(0, [])], []));
    (12, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(1, []); (0, [])], []));
    (13, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, []))))], [(2, []); (1, []); (0, [])], []));
    (14, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (9, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(9, []); (2, []); (1, []); (0, [])], []));
    (15, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (9, (GraphNames.SLoan (GraphForward.Loc (0, []))))], [(1, []); (9, []); (2, []); (0, [])], []));
    (16, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (9, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(9, []); (1, []); (2, []); (0, [])], []));
    (17, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (1, [])))); (9, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(2, []); (9, []); (1, []); (0, [])], []));
    (18, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(2, []); (1, []); (0, [])], []));
    (19, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(2, []); (1, []); (0, [])], []));
    (20, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(2, []); (1, []); (0, [])], []));
    (21, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(2, []); (1, []); (0, [])], []));
    (22, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(0, (GraphNames.SLoan (GraphForward.Loc (3, [])))); (1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(2, []); (1, []); (0, [])], []));
    (23, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(1, (GraphNames.SLoan (GraphForward.Loc (0, [])))); (2, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(2, []); (1, [])], []));
    (24, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([(2, (GraphNames.SLoan (GraphForward.Loc (1, []))))], [(2, [])], []));
    (25, [(@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true); (@Syntax.Int Syntax.bit true)], [((GraphScope.LOpen Exit.Block), [(CallGraph.RetireLocal 3); (CallGraph.RetireLocal 2); (CallGraph.RetireLocal 1); (CallGraph.RetireLocal 0)])], ([], [], []))];
  [
    (26, [], [], ([], [], []))];
  [
    (27, [(@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (26, [(@Syntax.Int Syntax.bit false); (@Syntax.Int Syntax.bit false)], [], ([], [], []))];
  [
    (27, [(@Syntax.Record Syntax.bit (@Syntax.Int Syntax.bit false) (@Syntax.Int Syntax.bit false))], [], ([], [], []))]].
Definition main_rows : list GraphIndex.row8 := [
    (0, [], [], ([], [], []))].
Definition start : Syntax.facts := [].
Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).
Definition after : Syntax.facts := [].

Example verdict :
  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = true.
Proof. vm_compute. reflexivity. Qed.
End fed_back_3_names_other.
