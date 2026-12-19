From Stdlib Require Import List Bool Arith ZArith Lia.
From Core0 Require Import Syntax Memory Typing Core2 Core2Typing CallGraph
  GraphCheck GraphCall GraphForward GraphNested GraphScope GraphRegion GraphView GraphJobs GraphNames.
From Core0 Require Core1 Core1Typing Core1Soundness Core2Soundness Effects Modular Live Origins Soundness Exit Panics.
Import ListNotations Core1 Core2.

(* Table rows now also record the frame's private names. *)
Definition row8 := (nat * facts * list lj * snm)%type.
Definition present8 (rows : list row8) q G ls nm :=
  existsb (fun r => Nat.eqb (fst (fst (fst r))) q && facts_eqb (snd (fst (fst r))) G &&
    list_eqb lj_eqb (snd (fst r)) ls && snm_eqb (snd r) nm) rows.
Lemma present8_in rows q G ls nm : present8 rows q G ls nm = true -> In (q,G,ls,nm) rows.
Proof.
  unfold present8. rewrite existsb_exists. intros [[[[q' G'] ls'] nm'] [In Eq]].
  rewrite !andb_true_iff in Eq. destruct Eq as [[[Hq HG] Hl] Hn]. cbn in *.
  apply Nat.eqb_eq in Hq. apply facts_eqb_spec in HG. apply (list_eqb_spec _ lj_eqb_spec) in Hl.
  apply snm_eqb_spec in Hn. now subst.
Qed.

(* A node's own atom is checked against the names' protections; atoms
   inside call arguments see the names as the outermost pending layer. *)
Definition eval8 g d0 ls N (Ss : list (list (mode * src))) G (e : expression) (K : ty -> facts -> bool) :=
  match Ss, e with
  | [], Atom a => match top_atom d0 ls N G a with Some (t,G') => K t G' | None => false end
  | _, _ => eval5 g d0 ls (Ss ++ [N]) G e K
  end.

Fixpoint unw8 (g : CallGraph.program) d0 (rows : list row8) give (ls : list lj) nm G (w : swhy) {struct ls} : bool :=
  match ls with
  | [] => match w with
          | WReturn t => give t G
          | WView n fs => view_ok d0 n fs
          | _ => false
          end
  | (l,js) :: r =>
      jobs8 d0 (map fst ls) (is_view w) js nm G (fun nm' G' =>
        match w, bnd l with
        | WFall q, _ => present8 rows q G' r nm'
        | WAgain, Exit.Iter h _ => present8 rows h G' r nm'
        | WBreak t, Exit.Iter _ dest =>
            match receive g dest with
            | Some (a,q) =>
                match top_write d0 (map fst r) (nl nm') G' a t with
                | Some G'' => present8 rows q G'' r nm' | None => false end
            | None => false
            end
        | _, _ => unw8 g d0 rows give r nm' G' w
        end)
  end.

Definition sink8 g d0 rows give (ls : list lj) nm (k : sink) t G :=
  match k with
  | Ignore q => present8 rows q G ls nm
  | Store a q =>
      match top_write d0 (map fst ls) (nl nm) G a t with Some G' => present8 rows q G' ls nm | None => false end
  | Test y n => shape_eqb t int_ty && present8 rows y G ls nm && present8 rows n G ls nm
  | Give => unw8 g d0 rows give ls nm G (WReturn t)
  | Leave => unw8 g d0 rows give ls nm G (WBreak t)
  | _ => false
  end.

(* Selection of element zN of a collection of shape t, binding it to a
   shared name (Watch) or a private writer (WatchMut). An index past the
   end panics, which is a defined outcome. *)
Definition sel_check d0 rows (ls : list lj) nm G (mutb : bool) n p q zN t :=
  if N.ltb zN (N.of_nat (length (elements t))) then
    match nth_error (elements t) (N.to_nat zN) with
    | Some fs => jobs8 d0 (map fst ls) false [if mutb then WatchMut n p fs else Watch n p fs] nm G
        (fun nm' G' => present8 rows q G' ls nm')
    | None => false
    end
  else true.

(* Only literal indices: a negative index is a stuck machine state, and
   the facts carry no integer values. *)
Definition idx_check d0 rows (ls : list lj) nm G (mutb : bool) n p q (z : Z) :=
  let m := if mutb then Exclusive else Shared in
  (0 <=? z)%Z &&
  match sauth d0 (map fst ls) m (Owner p) with
  | Some _ => nclear m (Loc p) (nl nm) &&
      match get G p with
      | Some x => sel_check d0 rows ls nm G mutb n p q (Z.to_N z) (shape x)
      | None => false
      end
  | None => false
  end.

Definition view_cont8 (rows : list row8) (ls : list lj) nm (d : definition) (gsym : list (option plan)) G q :=
  match returns d with
  | View m t o =>
      let ns := origin_indices (parameters d) o in
      match vfp gsym m ns with
      | Some fp => forallb (fun n =>
          match nth_error (parameters d) n, nth_error gsym n with
          | Some (_,input), Some (Some ((_,sn),chn)) =>
              forallb (fun fs => negb (selectorb (parameters d) m t o n fs) ||
                present8 rows q G ((LChild m (sext sn fs) chn fp, []) :: ls) nm) (paths_of input)
          | _, _ => false
          end) ns
      | None => false
      end
  | Owned _ | Scoped _ _ => false
  end.

Definition finV8 d0 rows ls nm d gsym q :=
  fun G' => ready5 d0 (map fst ls) [nl nm] d gsym G' && view_cont8 rows ls nm d gsym G' q.

Definition view_call8 g d0 rows (ls : list lj) nm G fn args q :=
  match nth_error (CallGraph.functions g) fn with
  | Some (d,_) =>
      match returns d with
      | View _ _ _ => valid_originb (parameters d) (returns d) &&
          match sym_reserve3 d0 (map fst ls) true [] (parameters d) (map plain args) with
          | Some (L,gsym) => ready5 d0 (map fst ls) [nl nm] d gsym G &&
              args5 (fun G' e' K' => eval5 g d0 (map fst ls) [L; nl nm] G' e' K') d0 (map fst ls) [L; nl nm]
                (parameters d) args G (finV8 d0 rows ls nm d gsym q)
          | None => false
          end
      | Owned _ | Scoped _ _ => false
      end
  | None => false
  end.

Definition node8_ok g d0 (rows : list row8) give (r : row8) :=
  let '(pc,G,ls,nm) := r in
  let N := nl nm in
  wflb d0 (map fst ls) &&
  match code g pc with
  | Some (Eval e k) =>
      match k with
      | BindView q => match e with Call fn args => view_call8 g d0 rows ls nm G fn args q | Atom _ => false end
      | IndexInto n p q => match e with Atom (Lit (Int z)) => idx_check d0 rows ls nm G false n p q z | _ => false end
      | IndexMut n p q => match e with Atom (Lit (Int z)) => idx_check d0 rows ls nm G true n p q z | _ => false end
      | _ => public_sink k && eval8 g d0 (map fst ls) N [] G e (fun t G' => sink8 g d0 rows give ls nm k t G')
      end
  | Some (ReadNamed n k) =>
      match snamed nm n with
      | Some e => public_sink k && eval8 g d0 (map fst ls) N [] G (Atom e) (fun t G' => sink8 g d0 rows give ls nm k t G')
      | None => false
      end
  | Some (ReadMut n k) =>
      match Live.extract n (sws nm) with
      | Some (w,others) => public_sink k &&
          match top_atom d0 (map fst ls) (nlocks (sact nm) others) G
                  (CopyInt (Owner (subplace (Live.root w) (Live.fields w)))) with
          | Some (t,G') => sink8 g d0 rows give ls nm k t G'
          | None => false
          end
      | None => false
      end
  | Some (Open b q) => present8 rows q G ((LOpen b, []) :: ls) nm
  | Some (Borrow m a q) =>
      match sauth d0 (map fst ls) m a with
      | Some (s,ch) => nclear m s N && src_ready d0 G s &&
          present8 rows q G ((LChild m s ch [(m,s)], []) :: ls) nm
      | None => false
      end
  | Some (EndChild q) =>
      match ls with (LChild _ _ _ _, []) :: r => present8 rows q G ((LHidden, []) :: r) nm | _ => false end
  | Some (Declare slot q) =>
      match ls with (l,js) :: r => present8 rows q G ((l, declare slot js) :: r) nm | [] => false end
  | Some (Defer body q) =>
      forallb ordinary body &&
      match ls with (l,js) :: r => present8 rows q G ((l, body ++ js) :: r) nm | [] => false end
  | Some (Perform a q) =>
      ordinary a && jobs8 d0 (map fst ls) false [a] nm G (fun nm' G' => present8 rows q G' ls nm')
  | Some (FallTo q) => unw8 g d0 rows give ls nm G (WFall q)
  | Some Continue => unw8 g d0 rows give ls nm G WAgain
  | Some (CallGraph.ReturnView n fs) => view_ok d0 n fs && unw8 g d0 rows give ls nm G (WView n fs)
  | _ => false
  end.
