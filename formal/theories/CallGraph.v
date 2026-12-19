From Stdlib Require Import List Bool Arith ZArith.
From Core0 Require Import Syntax Memory Typing Effects.
From Core0 Require Core1 Core2 Exit Panics Destruction Origins Live Captures.
Import ListNotations Core1 Core2 Effects.

(* PCs are global. Each entry pairs a Core2 signature and local layout
   with a graph PC. Only parameters, returns and locals are used from
   the descriptor. Its old structured body and tail are never executed. *)
Inductive job :=
| WatchMut (name : nat) (anchor : place) (fields : path)
| SetMut (name : nat) (v : value)
| LastMut (name : nat)
| Watch (name : nat) (anchor : place) (fields : path)
(* A shared name anchored through any access, a grant's too: it
   protects the place the access reaches as Watch protects a local one.
   It is read by TouchAt, which checks that the selected place is still
   ready instead of reading an integer leaf. *)
| WatchAt (name : nat) (anchor : access) (fields : path)
| TouchAt (name : nat)
| Alias (dst src : nat)
| Last (name : nat)
| Touch (name : nat)
| Inspect (e : expr)
| Assign (a : access) (e : expr)
| RetireLocal (slot : nat)
| Raise
| Assert (b : bool)
| Hook (id : nat).
Inductive exit := Fall (next : nat) | Again | Break (v : value)
                | Return (v : value) | ViewResult (n : nat) (fs : path).
Inductive sink :=
| Carry (fn count : nat) (after : sink)
| IndexMut (name : nat) (root : place) (next : nat)
| IndexInto (name : nat) (root : place) (next : nat)
| Ignore (next : nat)
| Store (a : access) (next : nat)
| Test (yes no : nat)
| Give | Leave
| BindView (next : nat)
(* Binds a scoped result. Only Store (Owner (slot,[])) next is a
   binding: the value goes into that slot for the binding's block. *)
| BindScoped (k : sink)
| Argument (d : definition) (entry : nat) (ps : formals)
    (args : list argument) (slots : store) (gs : list (option grant))
    (outer : scope) (dst : sink)
(* Gives a scoped result. Like ReturnView, it freezes every declared
   origin while the callee's cleanup runs. It is the only way a scoped
   result leaves its callee: Give from a scoped callee goes wrong. *)
| Hand.
Inductive node :=
| PassCallback (body : list nat) (receiver fn : nat) (captures : list access)
    (args : list argument) (dst : sink)
| ApplyCallback (args : list argument) (dst : sink)
| WithClosure (caps : loans) (body : option Captures.body) (uses : list Captures.use) (next : nat)
| ReadMut (name : nat) (dst : sink)
| ReadNamed (name : nat) (dst : sink)
| Eval (e : expression) (dst : sink)
| Open (b : Exit.boundary) (next : nat)
| Borrow (m : mode) (a : access) (next : nat)
| EndChild (next : nat)
| Declare (slot next : nat)
| Defer (body : list job) (next : nat)
| Perform (a : job) (next : nat)
| FallTo (next : nat) | Continue | ReturnView (n : nat) (fs : path).
Record program := Program {
  functions : list (definition * nat);
  code : nat -> option node;
  receive : nat -> option (access * nat)
}.
Record region := Region {
  boundary : Exit.boundary;
  outside : scope;
  jobs : list job
}.
Record activation := Frame {
  layout_of : layout;
  current : scope;
  regions : list region;
  names_of : Live.names
}.
Definition open_region f b c :=
  Frame (layout_of f) c (Region b (current f) [] :: regions f) (names_of f).
Definition rescope f c := Frame (layout_of f) c (regions f) (names_of f).
Definition rename f ns := Frame (layout_of f) (current f) (regions f) ns.
Definition writer_locks i ws :=
  map (fun w => (Exclusive,local i (Live.root w))) ws.
Definition guarding f c ws :=
  protect (protect c (writer_locks (layout_of f) ws)) (Live.locks (Live.active (names_of f))).
Definition guarded f c := guarding f c (Live.writers (names_of f)).
Definition private_access f n :=
  match Live.extract n (Live.writers (names_of f)) with
  | None => None
  | Some (w,others) =>
      Some (guarding f (current f) others,Owner (subplace (Live.root w) (Live.fields w)))
  end.
Definition effective f := guarded f (current f).
Definition named f n :=
  match Live.selected (names_of f) n with
  | Some (x,fs) =>
      let b := bottom (layout_of f) in
      if b <=? x then Some (CopyInt (Owner (x-b,fs))) else None
  | None => None end.
Record saved := Saved {
  caller : activation;
  signature : definition;
  grants : list (option grant);
  destination : sink
}.
Inductive phase :=
| At (pc : nat)
| Compute (e : expression) (dst : sink)
| Deliver (v : value) (dst : sink)
| Gather (d : definition) (entry : nat) (ps : formals)
    (args : list argument) (slots : store) (gs : list (option grant))
    (outer : scope) (dst : sink)
| Unwind (why : exit) (locks : loans)
| Capture (todo : loans) (after : phase)
| Validate (todo : list (access * bool)) (after : phase)
| Restore (outer : scope) (next : nat)
| SelectingMut (name : nat) (root : place) (z : N) (q : nat) (t : ty)
| Selecting (name : nat) (root : place) (z : N) (q : nat) (t : ty)
| CheckPath (p : place) (after : phase)
| Breaking (a : access) (v : value) (next : nat)
| Jobs (todo : list job) (locks : loans) (after : phase)
| Install (a : access) (v : value) (locks : loans) (after : phase).
Record control := State { here : activation; callers : list saved; doing : phase }.
Definition start pc := State (Frame main_layout empty_scope [] Live.empty) [] (At pc).

(* Internal argument continuations carry authority. Reject them in
   surface nodes, even when the graph is supplied by an untrusted tool. *)
Definition public_sink k := match k with
  | Carry _ _ _ | Argument _ _ _ _ _ _ _ _ => false
  (* A scoped value is bound only to a whole local, never given, carried,
     passed on or stored into a path. *)
  | BindScoped (Store (Owner (_,[])) _) => true
  | BindScoped _ => false
  | _ => true end.
(* Defer prepends a body. A declaration inserts its retirement after
   all defers and before older declarations in the same region. *)
Fixpoint declare slot work :=
  match work with
  | [] => [RetireLocal slot]
  | RetireLocal _ :: _ => RetireLocal slot :: work
  | a::rest => a :: declare slot rest
  end.
Definition ordinary j := match j with RetireLocal _ => false | _ => true end.
Fixpoint boundb count b :=
  match b with
  | Captures.Inspect n _ | Captures.ChangeTo n _ _ => n <? count
  | Captures.Both a b => boundb count a && boundb count b
  end.
Fixpoint accesses b :=
  match b with
  | Captures.Inspect n fs => [(Via n fs,false)]
  | Captures.ChangeTo n fs _ => [(Via n fs,true)]
  | Captures.Both a b => accesses a ++ accesses b
  end.
Fixpoint invoke b :=
  match b with
  | Captures.Inspect n fs => [Inspect (CopyInt (Via n fs))]
  | Captures.ChangeTo n fs z => [Assign (Via n fs) (Lit (int_val z))]
  | Captures.Both a b => invoke a ++ invoke b
  end.
Fixpoint uses_of (body : list job) us :=
  match us with
  | [] => Some []
  | u::rest =>
      match uses_of body rest with
      | None => None
      | Some tail =>
          match u with
          | Captures.SaveClosure => None
          | Captures.Call => Some (body ++ tail)
          | Captures.ReadOwner p => Some (Inspect (CopyInt (Owner p))::tail)
          | Captures.WriteOwner p z => Some (Assign (Owner p) (Lit (int_val z))::tail)
          end
      end
  end.
(* None denotes a constant body with no memory operations. Only the
   generated invocation jobs can address the private capture grants. *)
Definition closure_step f stack caps b us q : effect control :=
  let '(ok,tests,body) :=
    match b with
    | Some a => (boundb (length caps) a,accesses a,invoke a)
    | None => (true,[],[])
    end in
  match ok,uses_of body us with
  | true,Some js => Next (State f stack (Capture (rev caps)
      (Validate tests (Jobs js [] (Restore (current f) q)))))
  | _,_ => Bad end.
(* Only the innermost fresh grant can end here. Keep its name vacant
   so Via 0 cannot silently change meaning. Keep the region installed.
   Pending cleanup must retain its original environment until unwind. *)
Definition hide_child (outer : scope) :=
  let c := granted outer in
  Scope (Core1.Scope (active c) (None :: names c)) (pending outer).
Definition end_child f : option activation :=
  match regions f, names (granted (current f)) with
  | Region Exit.Block outer [] :: _, Some n :: _ =>
      if (n =? length (active (granted outer))) &&
         (length (active (granted (current f))) =? S n)
      then Some (rescope f (hide_child outer)) else None
  | _,_ => None
  end.
(* A block whose queue holds only retirements, such as a scoped
   binding's, ends its child first and then retires its locals under the
   parent scope. Any other queued work still blocks EndChild. *)
Definition end_block f : option (activation * list job) :=
  match regions f, names (granted (current f)) with
  | Region Exit.Block outer js :: rs, Some n :: _ =>
      if (n =? length (active (granted outer))) &&
         (length (active (granted (current f))) =? S n) &&
         forallb (fun j => negb (ordinary j)) js
      then Some (Frame (layout_of f) (hide_child outer) (Region Exit.Block outer [] :: rs) (names_of f), js)
      else None
  | _,_ => None
  end.
(* A scoped binding's block: the projected grant is the child, and the
   block retires the bound local. *)
Definition bind_block f c slot :=
  Frame (layout_of f) c (Region Exit.Block (current f) [RetireLocal slot] :: regions f) (names_of f).
(* Pin a place under the newest grant: its footprint also locks the place
   shared, so no write or move reaches it while that grant is live. *)
Definition seal_last (q : place) (gs : list grant) : list grant :=
  match rev gs with
  | [] => []
  | g :: r => rev r ++ [Grant (grant_mode g) (target g) (ancestors g) ((Shared,q) :: footprint g)]
  end.
Definition seal (q : place) (c : scope) : scope :=
  Scope (Core1.Scope (seal_last q (active (granted c))) (names (granted c))) (pending c).

Definition node_step f stack op : effect control :=
  let go := State f stack in
  match op with
  | PassCallback _ _ _ _ _ _ | ApplyCallback _ _ => Bad (* dispatched by dispatch_node *)
  | WithClosure caps b us q => closure_step f stack caps b us q
  | ReadMut n k =>
      match private_access f n with
      | Some (c,a) => if public_sink k then
          ReadAtom (layout_of f) c (CopyInt a) (fun v => go (Deliver v k)) else Bad
      | None => Bad end
  | ReadNamed n k =>
      match named f n with Some e => if public_sink k then Next (go (Compute (Atom e) k)) else Bad
      | None => Bad end
  | Eval e k => if public_sink k then Next (go (Compute e k)) else Bad
  | Open b q => Next (State (open_region f b (current f)) stack (At q))
  | Borrow m a q =>
      match authorize (layout_of f) (effective f) (borrow_intent m) a with
      | Some (p,via) =>
          Ready p (State (open_region f Exit.Block
            (extend (current f) (lend_grant m p via))) stack (At q))
      | None => Bad
      end
  | EndChild q =>
      match end_child f with
      | Some parent => Next (State parent stack (At q))
      | None =>
          match end_block f with
          | Some (parent,js) => Next (State parent stack (Jobs js [] (At q)))
          | None => Bad
          end
      end
  | Declare slot q =>
      match regions f with
      | [] => Bad
      | r::rs => Next (State (Frame (layout_of f) (current f)
          (Region (boundary r) (outside r) (declare slot (jobs r))::rs) (names_of f)) stack (At q))
      end
  | Defer body q => if forallb ordinary body then
      match regions f with
      | [] => Bad
      | r::rs => Next (State (Frame (layout_of f) (current f)
          (Region (boundary r) (outside r) (body ++ jobs r)::rs) (names_of f)) stack (At q))
      end else Bad
  | Perform a q => if ordinary a then Next (go (Jobs [a] [] (At q))) else Bad
  | FallTo q => Next (go (Unwind (Fall q) []))
  | Continue => Next (go (Unwind Again []))
  | ReturnView n fs =>
      (* Select in the formal namespace. Freeze every advertised origin
         during cleanup, including writes through the callee's own grants. *)
      match stack with
      | [] => Bad
      | s::_ =>
          let d := signature s in
          match returns d with
          | Owned _ | Scoped _ _ => Bad
          | View m _ o =>
              match origin_locks (grants s) m (origin_indices (parameters d) o) with
              | Some L => Next (go (Unwind (ViewResult n fs) L))
              | None => Bad
              end
          end
      end
  end.

Definition compute_step g f stack e k : effect control :=
  let i := layout_of f in let c := effective f in
  match e with
  | Atom a => ReadAtom i c a (fun v => State f stack (Deliver v k))
  | Call fn args =>
      match nth_error (functions g) fn with
      | None => Bad
      | Some (d,entry) =>
          match reserve i c true [] (parameters d) args with
          | None => Bad
          | Some (L,gs) =>
              Reserve c d gs (State (rescope f (protect (current f) L)) stack
                (Gather d entry (parameters d) args [] gs (current f) k))
          end
      end
  end.
Definition gather_step f stack d entry ps args slots gs outer dst : effect control :=
  match ps,args with
  | [],[] =>
      match returns d,dst with
      | View _ _ _,BindView _ | Scoped _ _,BindScoped _ | Owned _,Carry _ _ _ | Owned _,IndexMut _ _ _ | Owned _,IndexInto _ _ _ | Owned _,Ignore _ | Owned _,Store _ _
      | Owned _,Test _ _ | Owned _,Give | Owned _,Leave
      | Owned _,Argument _ _ _ _ _ _ _ _ =>
          Push (guarded f outer) d gs slots (fun base =>
            State (Frame (callee_layout base d) (callee_scope (guarded f outer) gs) [] Live.empty)
              (Saved (rescope f outer) d gs dst :: stack) (At entry))
      | _,_ => Bad
      end
  | (ByTake,_)::rest,a::more =>
      match owned_argument a with
      | Some e => Next (State f stack (Compute e (Argument d entry rest more slots gs outer dst)))
      | None => Bad
      end
  | (_,t)::rest,Lend _::more =>
      Next (State f stack (Gather d entry rest more (slots ++ [empty_cells t]) gs outer dst))
  | _,_ => Bad
  end.
Fixpoint elements (t : ty) : list path :=
  match t with
  | Int _ => [[]] | Unit _ => []
  | Record l r => map (cons Fst) (elements l) ++ map (cons Snd) (elements r)
  end.
Definition select_with (bind : nat -> place -> path -> job) (n : nat) p (i : N) q t (go : phase -> control) : effect control :=
  let ps := elements t in
  if N.ltb i (N.of_nat (length ps)) then
    match nth_error ps (N.to_nat i) with
    | None => Bad
    | Some fs => Next (go (Jobs [bind n p fs] [] (At q)))
    end
  else Panic (Panics.BadIndex i (length ps)).
Definition select := select_with Watch.
Definition deliver_step f stack v k : effect control :=
  let go := State f stack in
  match k with
  | Carry _ _ after => Next (go (Deliver v after))
  | IndexMut n p q =>
      match v, authorize (layout_of f) (effective f) Change (Owner p) with
      | Int z, Some (root,_) => if Z.ltb z 0 then Bad else
          ShapeOf root (fun t => go (SelectingMut n p (Z.to_N z) q t))
      | _,_ => Bad end
  | IndexInto n p q =>
      match v, authorize (layout_of f) (effective f) Read (Owner p) with
      | Int z, Some (root,_) => if Z.ltb z 0 then Bad else
          ShapeOf root (fun t => go (Selecting n p (Z.to_N z) q t))
      | _,_ => Bad end
  | Ignore q => Next (go (At q))
  | Store a q => Write (layout_of f) (effective f) a v (go (At q))
  | Test y n => match v with
                | Int z => Next (go (At (if Z.eqb z 0 then n else y)))
                | _ => Bad end
  | Give => Next (go (Unwind (Return v) []))
  | Leave => Next (go (Unwind (Break v) []))
  | BindView _ | BindScoped _ => Bad
  | Argument d entry ps args slots gs outer dst =>
      Next (go (Gather d entry ps args (slots ++ [occupied v]) gs outer dst))
  | Hand =>
      match stack with
      | [] => Bad
      | s::_ =>
          let d := signature s in
          match returns d with
          | Scoped _ o =>
              match origin_locks (grants s) Shared (origin_indices (parameters d) o) with
              | Some L => Next (go (Unwind (Return v) L))
              | None => Bad
              end
          | Owned _ | View _ _ _ => Bad
          end
      end
  end.

Definition return_step f stack why : effect control :=
  let b := bottom (layout_of f) in
  match why,stack with
  | Return v,[] => Finish v
  | Return v,s::rest =>
      match returns (signature s) with
      | Owned t => if shape_eqb (shape v) t
                   then Pop b (State (caller s) rest (Deliver v (destination s))) else Bad
      (* A plain Give does not freeze the origins. *)
      | Scoped _ _ | View _ _ _ => Bad
      end
  | ViewResult n fs,s::rest =>
      match destination s,returns (signature s) with
      | BindView q,View _ _ _ => Project b (current (caller s)) (signature s) (grants s) n fs
          (fun c => State (open_region (caller s) Exit.Block c) rest (At q))
      | _,_ => Bad
      end
  | _,_ => Bad
  end.

(* Leave one region at a time. Keep it installed until its last job
   finishes. A panic is terminal and cannot enter any continuation. *)
(* The scoped value leaves the callee. Its shared loans on the declared
   origins stay with the caller's binding, granted through the first
   origin, until EndChild ends that binding's block. The binding's local
   receives the value under the grant, and then the grant also pins it. *)
Definition hand_step f stack v : effect control :=
  let b := bottom (layout_of f) in
  match stack with
  | [] => Bad
  | s::rest =>
      match returns (signature s),destination s with
      | Scoped t o,BindScoped (Store (Owner (x,[])) q) =>
          match origin_indices (parameters (signature s)) o with
          | n::_ =>
              if shape_eqb (shape v) t then
                Project b (current (caller s)) (signature s) (grants s) n []
                  (fun c => State (bind_block (caller s) c x) rest
                    (Install (Owner (x,[])) v [] (Restore (seal (local (layout_of (caller s)) (x,[])) c) q)))
              else Bad
          | [] => Bad
          end
      | _,_ => Bad
      end
  end.

Definition unwind_step g f stack why locks : effect control :=
  match regions f with
  (* Only Hand unwinds a Return under locks. *)
  | [] => match why,locks with
          | Return v,_::_ => hand_step f stack v
          | _,_ => return_step f stack why
          end
  | r::rs =>
      match jobs r with
      | a::rest =>
          let r' := Region (boundary r) (outside r) rest in
          Next (State (Frame (layout_of f) (current f) (r'::rs) (names_of f)) stack
                      (Jobs [a] locks (Unwind why locks)))
      | [] =>
          let go := State (Frame (layout_of f) (outside r) rs (names_of f)) stack in
          match why,boundary r with
          | Fall q,_ => Next (go (At q))
          | Again,Exit.Iter h _ => Next (go (At h))
          | Break v,Exit.Iter _ dest =>
              match receive g dest with
              | Some (a,q) => Next (go (Breaking a v q))
              | None => Bad
              end
          | _,_ => Next (go (Unwind why locks))
          end
      end
  end.
(* A nonescaping callback travels on the receiver return edge. Its
   environment occupies the leading borrowed parameters of that frame.
   Only generated forwarding may name those grants. The restricted
   receiver has no lexical grant pushes, so formal indices stay stable. *)
Fixpoint capture_prefix count (ps qs : formals) :=
  match count with
  | 0 => true
  | S n =>
      match ps,qs with
      | (ByBorrow,t)::a,(ByBorrow,u)::b
      | (ByMut,t)::a,(ByMut,u)::b =>
          shape_eqb t u && capture_prefix n a b
      | _,_ => false end
  end.
Definition owned_signature d :=
  match returns d with Owned _ => true | _ => false end.
Definition callback_arg count (a : argument) :=
  match a with
  | TakeLiteral _ => true
  | TakeMove (i,_) | Lend (Owner (i,_)) => count <=? i
  | Lend (Via i _) => count <=? i
  | TakeExpr _ => false
  end.
Definition listed body pc := existsb (Nat.eqb pc) body.
Definition callback_sink body k :=
  match k with
  | Give => true
  | Ignore q => listed body q
  | Test y n => listed body y && listed body n
  | _ => false end.
Definition receiver_node g count body pc :=
  match code g pc with
  | Some (ApplyCallback args dst) =>
      forallb (callback_arg count) args && callback_sink body dst
  | Some (Eval (Atom (Lit _)) Give) => true
  | _ => false end.
Definition receiver_ok g count body entry :=
  listed body entry && forallb (receiver_node g count body) body.
Definition forward count :=
  map (fun n => Lend (Via n [])) (seq 0 count).
Definition incoming (stack : list saved) :=
  match stack with
  | s::_ => match destination s with Carry fn count _ => Some (fn,count) | _ => None end
  | [] => None end.
Definition dispatch_node g f stack op : effect control :=
  let go := State f stack in
  match op with
  | ApplyCallback args dst =>
      match incoming stack with
      | Some (fn,count) => Next (go (Compute (Call fn (forward count ++ args)) dst))
      | None => Bad end
  | PassCallback body receiver fn caps args dst =>
      match nth_error (functions g) receiver,nth_error (functions g) fn with
      | Some (d,entry),Some (lifted,_) =>
          if public_sink dst && owned_signature d && owned_signature lifted &&
             capture_prefix (length caps) (parameters d) (parameters lifted) &&
             receiver_ok g (length caps) body entry
          then Next (go (Compute (Call receiver (map Lend caps ++ args))
            (Carry fn (length caps) dst)))
          else Bad
      | _,_ => Bad end
  | _ => node_step f stack op
  end.
Definition decode g k : effect control :=
  let f := here k in let stack := callers k in let go := State f stack in
  let i := layout_of f in let c := effective f in
  match doing k with
  | At p => match code g p with Some op => dispatch_node g f stack op | None => Bad end
  | Compute e dst => compute_step g f stack e dst
  | Deliver v dst => deliver_step f stack v dst
  | Gather d entry ps args slots gs outer dst => gather_step f stack d entry ps args slots gs outer dst
  | Unwind why locks => unwind_step g f stack why locks
  | Capture [] after => Next (go after)
  | Capture ((m,p)::rest) after =>
      match authorize i c (borrow_intent m) (Owner p) with
      | None => Bad
      | Some (root,via) => Ready root
          (State (rescope f (extend (current f) (lend_grant m root via)))
            stack (Capture rest after))
      end
  | Validate [] after => Next (go after)
  | Validate ((a,mut)::rest) after =>
      match authorize i c (if mut then Change else Read) a with
      | None => Bad
      | Some _ => ReadAtom i c (CopyInt a) (fun _ => go (Validate rest after))
      end
  | Restore outer q => Next (State (rescope f outer) stack (At q))
  | SelectingMut n p z q t => select_with WatchMut n p z q t go
  | Selecting n p z q t => select n p z q t go
  | CheckPath p after => Ready p (go after)
  | Breaking a v q => Write i c a v (go (At q))
  | Install a v locks after => Write i (protect c locks) a v (go after)
  | Jobs [] _ after => Next (go after)
  | Jobs (a::rest) locks after =>
      let tail := Jobs rest locks after in
      match a with
      | WatchMut n p fs =>
          let ns := names_of f in
          match Live.extract n (Live.writers ns), authorize i (protect c locks) Change (Owner p) with
          | None,Some (anchor,_) =>
              let fresh := Live.replace ns (Live.Writer n p fs :: Live.writers ns) in
              Ready anchor (State (rename f fresh) stack (CheckPath (subplace anchor fs) tail))
          | _,_ => Bad end
      | SetMut n v =>
          match private_access f n with
          | Some (private,a) => Write i (protect private locks) a v (go tail)
          | None => Bad end
      | LastMut n =>
          match Live.extract n (Live.writers (names_of f)) with
          | Some (_,rest') => Next (State (rename f (Live.replace (names_of f) rest')) stack tail)
          | None => Bad end
      | Watch n p fs =>
          match authorize i (protect c locks) Read (Owner p) with
          | Some (anchor,_) =>
              Ready anchor (State (rename f (Live.bind (names_of f) n anchor fs)) stack
                (CheckPath (subplace anchor fs) tail))
          | None => Bad end
      | WatchAt n a fs =>
          match authorize i (protect c locks) Read a with
          | Some (anchor,_) =>
              Ready anchor (State (rename f (Live.bind (names_of f) n anchor fs)) stack
                (CheckPath (subplace anchor fs) tail))
          | None => Bad end
      | TouchAt n =>
          match Live.selected (names_of f) n with
          | Some p => Ready p (go tail)
          | None => Bad end
      | Alias dst src =>
          match Live.change (names_of f) (Origins.AssignView dst src) with
          | Some ns => Next (State (rename f ns) stack tail) | None => Bad end
      | Last n =>
          match Live.change (names_of f) (Origins.Last n) with
          | Some ns => Next (State (rename f ns) stack tail) | None => Bad end
      | Touch n =>
          match named f n with
          | Some e => ReadAtom i (protect c locks) e (fun _ => go tail)
          | None => Bad end
      | Inspect e => ReadAtom i (protect c locks) e (fun _ => go tail)
      | Assign dst e => ReadAtom i (protect c locks) e (fun v => go (Install dst v locks tail))
      | RetireLocal slot =>
          match authorize i (protect c locks) Change (Owner (slot,[])) with
          | Some (p,_) => Retire p (go tail) | None => Bad end
      | Raise => Panic Panics.Explicit
      | Assert b => if b then Next (go tail) else Panic Panics.Assertion
      | Hook n => Emit (Destruction.User n) (go tail)
      end
  end.

Definition certified g post pc F :=
  exists inv : control -> facts -> Prop, inv (start pc) F /\ closed post inv (decode g).
Theorem graph_safety : forall g post pc F,
  certified g post pc F -> forall fails fuel M out,
  matches F M -> observe fails (decode g) fuel (start pc) M [] = Some out ->
  match out with
  | Wrong => False
  | Done v N _ => exists G, matches G N /\ post v G
  | Aborted r _ _ => Panics.defined r
  | More _ _ _ => True
  end.
Proof.
  intros g post pc F [inv [entry graph]] fails fuel M out H run.
  assert (T : typed inv (start pc) M) by (exists F; auto).
  pose proof (all_prefixes fails post inv (decode g) graph fuel _ _ _ _ T run) as S.
  destruct out; exact S || exact Logic.I.
Qed.
