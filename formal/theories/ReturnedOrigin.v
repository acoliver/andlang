From Stdlib Require Import List Bool ZArith.
From Core0 Require Import Syntax Memory Typing Core2 Core2Typing CallGraph
  GraphCheck GraphForward GraphScope GraphRegion GraphView GraphJobs GraphLoop.
From Core0 Require Core1 Effects CallCases.
Import ListNotations Core1 Core2.

(* Both callees return the first integer. Only the place lent at the
   boundary differs: the entire pair, or its first field. *)
Inductive input := Whole | Projected.
Definition arg (i : input) : place :=
  match i with Whole => (0,[]) | Projected => (0,[Fst]) end.
Definition reader (i : input) := CallCases.descriptor
  [(ByBorrow,match i with Whole => Record int_ty int_ty | Projected => int_ty end)]
  (View Shared int_ty (Default false)).
Definition graph i (dst : field) := CallGraph.Program [(reader i,3)]
  (nth_error [
    CallGraph.Eval (Call 0 [Lend (Owner (arg i))]) (BindView 1);
    CallGraph.Eval (Atom (Lit (int_val 7))) (Store (Owner (0,[dst])) 2);
    CallGraph.Eval (Atom (CopyInt (Via 0 []))) Give;
    CallGraph.ReturnView 0 (match i with Whole => [Fst] | Projected => [] end)])
  (fun _ => None).
Definition live : facts := [Record (Int true) (Int true)].
Definition bound i f : list lj :=
  [(LChild Shared (Loc (0,[f])) (Chain [] (Loc (arg i))) [(Shared,Loc (arg i))],[])].

(* No alternative row or postcondition can bypass the first successor.
   In the whole-pair case this holds even for a write to the other field. *)
Theorem no_table i dst evidence rows t G :
  (i = Whole \/ dst = Fst) ->
  validate7 (graph i dst) evidence 0 live rows t G = false.
Proof.
  intro Conflict. destruct (validate7 _ _ _ _ _ _ _) eqn:Ok; [|reflexivity].
  unfold validate7 in Ok. apply andb_true_iff in Ok as [Before Nodes].
  apply andb_true_iff in Before as [_ Entry].
  rewrite forallb_forall in Nodes.
  pose proof (Nodes _ (present7_in _ _ _ _ Entry)) as CallOK.
  assert (First : present7 rows 1 live (bound i Fst) = true).
  { destruct i.
    - change (present7 rows 1 live (bound Whole Fst) &&
              (present7 rows 1 live (bound Whole Snd) && true) && true = true) in CallOK.
      rewrite !andb_true_iff in CallOK; tauto.
    - change (present7 rows 1 live (bound Projected Fst) && true && true = true) in CallOK.
      rewrite !andb_true_iff in CallOK; tauto. }
  pose proof (Nodes _ (present7_in _ _ _ _ First)) as StoreOK.
  destruct i, dst; try discriminate; intuition discriminate.
Qed.

Definition tables : list (list row7) := [[(3,entry_facts (reader Projected),[])]].
Definition witness : list row7 :=
  [(0,live,[]);(1,live,bound Projected Fst);(2,live,bound Projected Fst)].
Example accepted : validate7 (graph Projected Snd) tables 0 live witness int_ty live = true.
Proof. reflexivity. Qed.
Theorem safe : certified (graph Projected Snd) (spec_of int_ty live) 0 live.
Proof. exact (validated7_certified _ _ _ _ _ _ _ accepted). Qed.
Example result a b :
  CallCases.run (graph Projected Snd) CallCases.never
    [Record (occupied (int_val a)) (occupied (int_val b))] =
  Some (Effects.Done (int_val a) [Record (occupied (int_val a)) (occupied (int_val 7))] []).
Proof. reflexivity. Qed.

(* The whole-pair call itself is admissible. Read the view and leave
   its region before the owner writes. Cover both possible selectors. *)
Definition released (dst : field) := CallGraph.Program [(reader Whole,5)]
  (nth_error [
    CallGraph.Eval (Call 0 [Lend (Owner (arg Whole))]) (BindView 1);
    CallGraph.Eval (Atom (CopyInt (Via 0 []))) (Ignore 2);
    CallGraph.FallTo 3;
    CallGraph.Eval (Atom (Lit (int_val 7))) (Store (Owner (0,[dst])) 4);
    CallGraph.Eval (Atom (CopyInt (Owner (0,[dst])))) Give;
    CallGraph.ReturnView 0 [Fst]])
  (fun _ => None).
Definition later : list row7 :=
  [(0,live,[]);(1,live,bound Whole Fst);(1,live,bound Whole Snd);
   (2,live,bound Whole Fst);(2,live,bound Whole Snd);(3,live,[]);(4,live,[])].
Example after_release dst :
  validate7 (released dst) [[(5,entry_facts (reader Whole),[])]] 0 live later int_ty live = true.
Proof. destruct dst; reflexivity. Qed.
