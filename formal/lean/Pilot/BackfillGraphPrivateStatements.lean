import Pilot.BackfillGraphPrivateObligations

set_option autoImplicit false
namespace Core0.GraphPrivate.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphForward GraphNested GraphScope GraphRegion GraphView GraphJobs GraphNames GraphIndex
open Core1 (Grant subplace localPlace paramFact selector Origins)
open Core2 (Definition Scope Argument protect authorize inputsOk returnScope)
open Modular (Spec Pred obligation route)

variable (g : Program) (d0 : Definition) (rows : List Row8)
variable (P : Facts) (c : Scope) (gs0 : List (Option Grant)) (stack : List Saved)
variable (give : Kont) (post : Spec) (exit : Pred)
local notation "IL" => I5 d0 P
local notation "CS" => C5 c gs0
local notation "FR" => frame8 d0 P c gs0

theorem frame8_eq (ls : List LJ) (Ss : Layers) (ns : Live.Names) :
    FR ls Ss ns = Activation.mk IL (cur IL CS (ls.map Prod.fst) Ss)
      (GraphJobs.attach (rregions IL CS (ls.map Prod.fst)) (ls.map Prod.snd)) ns := rfl

theorem tail : ∀ (l : Level) (r : List Level), wfl d0 (l :: r) → wfl d0 r := wfl_tail8 d0

theorem local_path : ∀ (i : Core1.Layout) (p : place) (fs : path),
    subplace (localPlace i p) fs = localPlace i (p.1,p.2 ++ fs) := subplace_local

theorem empty_queue (f : Activation) (stack : List Saved) (locks : loans) (k : Phase) :
    decode g ⟨f,stack,.jobs [] locks k⟩ = .next ⟨f,stack,k⟩ := dec_jobs_nil g f stack locks k

theorem dec_job_type (f : Activation) (st : List Saved) (a : Job) (rest : List Job) (locks : loans) (after : Phase) :
    decode g ⟨f,st,.jobs (a :: rest) locks after⟩ =
    let i := f.layoutOf
    let c := effective f
    let go := Control.mk f st
    let tail := Phase.jobs rest locks after
    match a with
    | .watchMut n p fs =>
      let ns := f.namesOf
      match Live.extract n ns.writers, authorize i (protect c locks) .Change (.Owner p) with
      | none, some (anchor, _) =>
        let fresh := Live.replace ns (⟨n, p, fs⟩ :: ns.writers)
        .ready anchor ⟨rename f fresh, st, .checkPath (subplace anchor fs) tail⟩
      | _, _ => .bad
    | .setMut n v =>
      match privateAccess f n with
      | some (priv, a') => .write i (protect priv locks) a' v (go tail)
      | none => .bad
    | .lastMut n =>
      match Live.extract n f.namesOf.writers with
      | some (_, rest') => .next ⟨rename f (Live.replace f.namesOf rest'), st, tail⟩
      | none => .bad
    | .watch n p fs =>
      match authorize i (protect c locks) .Read (.Owner p) with
      | some (anchor, _) => .ready anchor ⟨rename f (Live.bind f.namesOf n anchor fs), st,
          .checkPath (subplace anchor fs) tail⟩
      | none => .bad
    | .watchAt n a' fs =>
      match authorize i (protect c locks) .Read a' with
      | some (anchor, _) => .ready anchor ⟨rename f (Live.bind f.namesOf n anchor fs), st,
          .checkPath (subplace anchor fs) tail⟩
      | none => .bad
    | .touchAt n =>
      match Live.selected f.namesOf n with
      | some p => .ready p (go tail)
      | none => .bad
    | .alias dst src =>
      match Live.change f.namesOf (.assignView dst src) with
      | some ns => .next ⟨rename f ns, st, tail⟩
      | none => .bad
    | .last n =>
      match Live.change f.namesOf (.last n) with
      | some ns => .next ⟨rename f ns, st, tail⟩
      | none => .bad
    | .touch n =>
      match named f n with
      | some e => .readAtom i (protect c locks) e (fun _ => go tail)
      | none => .bad
    | .inspect e => .readAtom i (protect c locks) e (fun _ => go tail)
    | .assign dst e => .readAtom i (protect c locks) e (fun v => go (.install dst v locks tail))
    | .retireLocal slot =>
      match authorize i (protect c locks) .Change (.Owner (slot, [])) with
      | some (p, _) => .retire p (go tail)
      | none => .bad
    | .raise => .panic .explicit
    | .assert b => if b then .next (go tail) else .panic .assertion
    | .hook n => .emit (.user n) (go tail) :=
  dec_job g f st a rest locks after

-- State the entire dispatch without referring to an implementation-side job handler.
theorem dispatch (f : Activation) (stack : List Saved) (j : Job) (js : List Job) (locks : loans) (after : Phase) :
    decode g ⟨f,stack,.jobs (j :: js) locks after⟩ =
    let i := f.layoutOf
    let ns := f.namesOf
    let restricted := protect (effective f) locks
    let tail := Phase.jobs js locks after
    let next := Control.mk f stack tail
    match j with
    | .hook n => .emit (.user n) next
    | .assert b => if b then .next next else .panic .assertion
    | .raise => .panic .explicit
    | .retireLocal x => match authorize i restricted .Change (.Owner (x,[])) with
      | some (p,_) => .retire p next
      | none => .bad
    | .assign dst e => .readAtom i restricted e (fun v => ⟨f,stack,.install dst v locks tail⟩)
    | .inspect e => .readAtom i restricted e (fun _ => next)
    | .touch n => match named f n with
      | some e => .readAtom i restricted e (fun _ => next)
      | none => .bad
    | .last n => match Live.change ns (.last n) with
      | some ns' => .next ⟨rename f ns',stack,tail⟩
      | none => .bad
    | .alias dst src => match Live.change ns (.assignView dst src) with
      | some ns' => .next ⟨rename f ns',stack,tail⟩
      | none => .bad
    | .touchAt n => match Live.selected ns n with
      | some p => .ready p next
      | none => .bad
    | .watchAt n a fs => match authorize i restricted .Read a with
      | some (p,_) => .ready p ⟨rename f (Live.bind ns n p fs),stack,.checkPath (subplace p fs) tail⟩
      | none => .bad
    | .watch n p fs => match authorize i restricted .Read (.Owner p) with
      | some (root,_) => .ready root ⟨rename f (Live.bind ns n root fs),stack,.checkPath (subplace root fs) tail⟩
      | none => .bad
    | .lastMut n => match Live.extract n ns.writers with
      | some (_,ws) => .next ⟨rename f (Live.replace ns ws),stack,tail⟩
      | none => .bad
    | .setMut n v => match privateAccess f n with
      | some (scope,a) => .write i (protect scope locks) a v next
      | none => .bad
    | .watchMut n p fs => match Live.extract n ns.writers, authorize i restricted .Change (.Owner p) with
      | none,some (root,_) => .ready root ⟨rename f (Live.replace ns (⟨n,p,fs⟩ :: ns.writers)),stack,
          .checkPath (subplace root fs) tail⟩
      | _,_ => .bad := by
  rw [dec_job]
  cases j <;> rfl

theorem empty_unwind : ∀ ns why locks, (isView (symWhy why) = false → locks = []) →
    decode g ⟨FR [] [] ns,stack,.unwind why locks⟩ = returnStep (FR [] [] ns) stack why :=
  unwind_none8 g d0 P c gs0 stack

theorem schedule : ∀ ns l a rest r why locks,
    decode g ⟨FR ((l,a :: rest) :: r) [] ns,stack,.unwind why locks⟩ =
    .next ⟨FR ((l,rest) :: r) [] ns,stack,.jobs [a] locks (.unwind why locks)⟩ :=
  unwind_job8 g d0 P c gs0 stack

theorem pop : ∀ ns l r why locks,
    decode g ⟨FR ((l,[]) :: r) [] ns,stack,.unwind why locks⟩ =
    match why,bnd l with
    | .fall q,_ => .next ⟨FR r [] ns,stack,.atPc q⟩
    | .again,.iter h _ => .next ⟨FR r [] ns,stack,.atPc h⟩
    | .brk v,.iter _ dest => match g.receive dest with
      | some (a,q) => .next ⟨FR r [] ns,stack,.breaking a v q⟩
      | none => .bad
    | _,_ => .next ⟨FR r [] ns,stack,.unwind why locks⟩ := unwind_pop8 g d0 P c gs0 stack

theorem close_child : ∀ ns m s ch fp r,
    endChild (FR ((.lChild m s ch fp,[]) :: r) [] ns) = some (FR ((.lHidden,[]) :: r) [] ns) :=
  end_child8 d0 P c gs0

theorem declare_slot : ∀ ns l js r x q,
    nodeStep (FR ((l,js) :: r) [] ns) stack (.declare x q) =
    .next ⟨FR ((l,declare x js) :: r) [] ns,stack,.atPc q⟩ := declare8 d0 P c gs0 stack

theorem defer_jobs : ∀ ns l js r (body : List Job) q, body.all ordinary = true →
    nodeStep (FR ((l,js) :: r) [] ns) stack (.defer body q) =
    .next ⟨FR ((l,body ++ js) :: r) [] ns,stack,.atPc q⟩ := defer8 d0 P c gs0 stack

theorem reserve_call : ∀ ls Ss ns k fn args d entry L gs,
    g.functions[fn]? = some (d,entry) →
    Core2.reserve IL (effective (FR ls Ss ns)) true [] d.parameters args = some (realL IL CS L,realG3 IL CS gs) →
    decode g ⟨FR ls Ss ns,stack,.compute (.call fn args) k⟩ =
    .reserve (effective (FR ls Ss ns)) d (realG3 IL CS gs) ⟨FR ls (L :: Ss) ns,stack,
      .gather d entry d.parameters args [] (realG3 IL CS gs) (cur IL CS (ls.map Prod.fst) Ss) k⟩ :=
  call_reserve8 g d0 P c gs0 stack

theorem index_eq (ls nm G k z) : idx8 d0 rows ls nm G k z = match k with
  | .indexInto n p q => idxCheck d0 rows ls nm G false n p q z
  | .indexMut n p q => idxCheck d0 rows ls nm G true n p q z
  | _ => false := by cases k <;> rfl

theorem settled_eq (k) : settled8 k ↔ match k with
  | .ignore _ | .store .. | .test .. | .give | .leave | .argument .. => True
  | _ => False := by cases k <;> rfl

local notation "Ctx" => ctx8 g d0 rows P c gs0 give
local notation "Aft" => aft8 g d0 rows give
local notation "Rel" => nrel d0 IL CS
local notation "J" => inv8 g d0 rows P c gs0 stack give
local notation "OB" => obligation g disj post exit J

theorem aft8_free_type : ∀ (ls locks after free K) (_h : Aft ls locks after free K) (_e : free = false), locks = [] :=
  GraphPrivate.aft8_free g d0 rows give

theorem ctx8_settled_type : ∀ (ls nm Ss k K t G) (_h : Ctx ls nm Ss k K) (_ok : K t G = true), settled8 k :=
  GraphPrivate.ctx8_settled g d0 rows P c gs0 give

theorem VS_names_type : ∀ (Ss : Layers) (N : List (mode × Source)) (_h : VS d0 Ss)
    (_v : ∀ y ∈ N, valid d0 y = true), VS d0 (Ss ++ [N]) :=
  GraphPrivate.VS_names d0

theorem eff8_type : ∀ (ls Ss nm ns) (_r : Rel nm ns),
    effective (FR ls Ss ns) = protect (cur IL CS (ls.map Prod.fst) Ss) (realL IL CS (nl nm)) :=
  GraphPrivate.eff8 d0 P c gs0

theorem eff8t_type : ∀ (ls nm ns) (_r : Rel nm ns),
    effective (FR ls [] ns) = protect (rscope IL CS (ls.map Prod.fst)) (realL IL CS (nl nm)) :=
  GraphPrivate.eff8t d0 P c gs0

theorem named8_type : ∀ (ls Ss nm ns n e) (_r : Rel nm ns) (_h : snamed nm n = some e),
    named (FR ls Ss ns) n = some e :=
  GraphPrivate.named8 d0 P c gs0

theorem guarded8_type : ∀ (ls Ss nm ns Y) (_r : Rel nm ns),
    guarded (FR ls Ss ns) Y = protect Y (realL IL CS (nl nm)) :=
  GraphPrivate.guarded8 d0 P c gs0

theorem private8_type : ∀ (ls Ss nm ns n) (_r : Rel nm ns),
    privateAccess (FR ls Ss ns) n = match Live.extract n (sws nm) with
    | some (w,others) => some (protect (cur IL CS (ls.map Prod.fst) Ss)
        (realL IL CS (nlocks (sact nm) others)),.Owner (subplace w.root w.fields))
    | none => none :=
  GraphPrivate.private8 d0 P c gs0

theorem VN_type : ∀ (nm ns) (_r : Rel nm ns), ∀ y ∈ nl nm, valid d0 y = true :=
  GraphPrivate.VN d0 P c gs0

theorem ready5_nil_type : ∀ (ls Ss d gsym G) (_h : ready5 d0 ls Ss d gsym G = true), ready5 d0 ls [] d gsym G = true :=
  GraphPrivate.ready5_nil d0

theorem atom8_type : ∀ (_inputs : inputsOk P c d0 gs0) (_dis : disjointGrants gs0)
    (ls : List LJ) (Ss : Layers) (G a t H nm ns) (_w : wfl d0 (ls.map Prod.fst)) (_r : Rel nm ns)
    (_vs : VS d0 Ss) (_h : (match (generalizing := false) Ss with
      | [] => top_atom d0 (ls.map Prod.fst) (nl nm) G a
      | _ :: _ => atomIn5 d0 (ls.map Prod.fst) (Ss ++ [nl nm]) G a) = some (t,H)),
    Core2.atomType IL (effective (FR ls Ss ns)) P G a t H :=
  GraphPrivate.atom8 d0 P c gs0

theorem pushed_inputs_type : ∀ (_inputs : inputsOk P c d0 gs0) (_dis : disjointGrants gs0)
    (ls : List LJ) (Ss d gsym G nm ns) (_w : wfl d0 (ls.map Prod.fst)) (_r : Rel nm ns) (_vs : VS d0 Ss)
    (_ent : ∀ x, some x ∈ gsym → entryOk d0 (ls.map Prod.fst) x)
    (_ok : ready5 d0 (ls.map Prod.fst) (Ss ++ [nl nm]) d gsym G = true)
    (_dg : disjointGrants (realG3 IL CS gsym)),
    inputsOk (P ++ G) (protect (cur IL CS (ls.map Prod.fst) Ss) (realL IL CS (nl nm))) d (realG3 IL CS gsym) :=
  GraphPrivate.pushed_inputs d0 P c gs0

theorem ob_after_type : ∀ (ls : List LJ) (locks after free K G nm ns) (_w : wfl d0 (ls.map Prod.fst))
    (_r : Rel nm ns) (_a : Aft ls locks after free K) (_ok : K nm G = true),
    J ⟨FR ls [] ns,stack,after⟩ (P ++ G) :=
  GraphPrivate.ob_after g d0 rows P c gs0 stack give

theorem ob_check_type : ∀ (ls : List LJ) (pl rest after K G nm ns) (_w : wfl d0 (ls.map Prod.fst))
    (_r : Rel nm ns) (_a : Aft ls [] after false K) (_rd : available (P ++ G) pl)
    (_ok : jobs8 d0 (ls.map Prod.fst) false rest nm G K = true),
    OB (decode g ⟨FR ls [] ns,stack,.checkPath pl (.jobs rest [] after)⟩) (P ++ G) :=
  GraphPrivate.ob_check g d0 rows P c gs0 stack give post exit

theorem ob_install8_type : ∀ (_inputs : inputsOk P c d0 gs0) (_dis : disjointGrants gs0)
    (ls : List LJ) (a v rest after K G nm ns) (_w : wfl d0 (ls.map Prod.fst)) (_r : Rel nm ns)
    (_cont : Aft ls [] after false K) (_ok : (match top_write d0 (ls.map Prod.fst) (nl nm) G a (shape v) with
      | some H => jobs8 d0 (ls.map Prod.fst) false rest nm H K | none => false) = true),
    OB (decode g ⟨FR ls [] ns,stack,.install a v [] (.jobs rest [] after)⟩) (P ++ G) :=
  GraphPrivate.ob_install8 g d0 rows P c gs0 stack give post exit

theorem ob_break8_type : ∀ (_inputs : inputsOk P c d0 gs0) (_dis : disjointGrants gs0)
    (ls : List LJ) (a v q G nm ns) (_w : wfl d0 (ls.map Prod.fst)) (_r : Rel nm ns)
    (_ok : (match top_write d0 (ls.map Prod.fst) (nl nm) G a (shape v) with
      | some H => present8 rows q H ls nm | none => false) = true),
    OB (decode g ⟨FR ls [] ns,stack,.breaking a v q⟩) (P ++ G) :=
  GraphPrivate.ob_break8 g d0 rows P c gs0 stack give post exit

theorem call8_type : ∀ (_inputs : inputsOk P c d0 gs0) (_dis : disjointGrants gs0)
    (ls : List LJ) (Ss k K fn args G nm ns) (_w : wfl d0 (ls.map Prod.fst)) (_r : Rel nm ns)
    (_ctx : Ctx ls nm Ss k K) (_vs : VS d0 Ss)
    (_ev : eval5 g d0 (ls.map Prod.fst) (Ss ++ [nl nm]) G (.call fn args) K = true),
    OB (decode g ⟨FR ls Ss ns,stack,.compute (.call fn args) k⟩) (P ++ G) :=
  GraphPrivate.call8 g d0 rows P c gs0 stack give post exit

theorem ob_compute8_type : ∀ (_inputs : inputsOk P c d0 gs0) (_dis : disjointGrants gs0)
    (ls : List LJ) (Ss e k K G nm ns) (_w : wfl d0 (ls.map Prod.fst)) (_r : Rel nm ns)
    (_ctx : Ctx ls nm Ss k K) (_vs : VS d0 Ss)
    (_ev : eval8 g d0 (ls.map Prod.fst) (nl nm) Ss G e K = true),
    OB (decode g ⟨FR ls Ss ns,stack,.compute e k⟩) (P ++ G) :=
  GraphPrivate.ob_compute8 g d0 rows P c gs0 stack give post exit

theorem ob_computeI_type : ∀ (_inputs : inputsOk P c d0 gs0) (_dis : disjointGrants gs0)
    (ls : List LJ) (z k G nm ns) (_w : wfl d0 (ls.map Prod.fst)) (_r : Rel nm ns)
    (_ix : idx8 d0 rows ls nm G k z = true),
    OB (decode g ⟨FR ls [] ns,stack,.compute (.atom (.lit (.int z))) k⟩) (P ++ G) :=
  GraphPrivate.ob_computeI g d0 rows P c gs0 stack give post exit

theorem ob_deliverI_type : ∀ (_inputs : inputsOk P c d0 gs0) (_dis : disjointGrants gs0)
    (ls : List LJ) (z k G nm ns) (_w : wfl d0 (ls.map Prod.fst)) (_r : Rel nm ns)
    (_ix : idx8 d0 rows ls nm G k z = true),
    OB (decode g ⟨FR ls [] ns,stack,.deliver (.int z) k⟩) (P ++ G) :=
  GraphPrivate.ob_deliverI g d0 rows P c gs0 stack give post exit

theorem ob_select_type : ∀ (ls : List LJ) (mutb : Bool) (n p z q t G nm ns)
    (_w : wfl d0 (ls.map Prod.fst)) (_r : Rel nm ns)
    (_ok : selCheck d0 rows ls nm G mutb n p q z t = true),
    OB (decode g ⟨FR ls [] ns,stack,if mutb then .selectingMut n p z q t else .selecting n p z q t⟩) (P ++ G) :=
  GraphPrivate.ob_select g d0 rows P c gs0 stack give post exit

theorem view_back8_type : ∀ (_inputs : inputsOk P c d0 gs0) (ls : List LJ) (nm : snm) (d : Definition)
    (gsym : List (Option GraphScope.Plan)) (G : Facts) (q : Nat) (m : mode) (t : Ty) (o : Origins)
    (n : Nat) (fs : path) (c' : Scope) (_ret : d.returns = .view m t o)
    (_cont : viewCont8 rows ls nm d gsym G q = true)
    (_ent : ∀ x, some x ∈ gsym → entryOk d0 (ls.map Prod.fst) x) (_sel : selector d.parameters m t o n fs)
    (_scope : returnScope (rscope IL CS (ls.map Prod.fst)) (realG3 IL CS gsym) d.parameters m o n fs = some c'),
    ∃ sn chn fp, c' = rscope IL CS (.lChild m (sext sn fs) chn fp :: ls.map Prod.fst) ∧
      (((q,G),(.lChild m (sext sn fs) chn fp,[]) :: ls),nm) ∈ rows :=
  GraphPrivate.view_back8 d0 rows P c gs0

theorem ob_computeV8_type : ∀ (_inputs : inputsOk P c d0 gs0) (_disjoint : disjointGrants gs0)
    (ls : List GraphJobs.LJ) (fn : Nat) (args : List Argument) (q : Nat) (G : Facts) (nm : snm) (ns : Live.Names),
    wfl d0 (ls.map Prod.fst) → Rel nm ns → viewCall8 g d0 rows ls nm G fn args q = true →
    OB
      (decode g ⟨FR ls [] ns, stack, .compute (.call fn args) (.bindView q)⟩) (P ++ G) :=
  GraphPrivate.ob_computeV8 g d0 rows P c gs0 stack give post exit

theorem ob_unwind8_type : ∀
    (_retH : ∀ v G X ns, give (shape v) G = true → Effects.checks post
      (route g disj exit X (returnStep (FR [] [] ns) stack (.ret v)) (P ++ G))
      (returnStep (FR [] [] ns) stack (.ret v)) (P ++ G))
    (_viewH : ∀ n fs (G : Facts) X ns, viewOk d0 n fs = true → Effects.checks post
      (route g disj exit X (returnStep (FR [] [] ns) stack (.viewResult n fs)) (P ++ G))
      (returnStep (FR [] [] ns) stack (.viewResult n fs)) (P ++ G))
    (ls : List LJ) (why : Exit) (locks : loans) (G : Facts) (nm : snm) (ns : Live.Names) (_w : wfl d0 (ls.map Prod.fst))
    (_rel : Rel nm ns) (_lk : isView (symWhy why) = false → locks = [])
    (_ok : unw8 g d0 rows give ls nm G (symWhy why) = true),
    OB
      (decode g ⟨FR ls [] ns,stack,.unwind why locks⟩) (P ++ G) :=
  GraphPrivate.ob_unwind8 g d0 rows P c gs0 stack give post exit

theorem deliver : inputsOk P c d0 gs0 → disjointGrants gs0 →
    ∀ (ls : List LJ) Ss v k K G nm ns, wfl d0 (ls.map Prod.fst) → Rel nm ns →
    Ctx ls nm Ss k K → VS d0 Ss → K (shape v) G = true →
    OB (decode g ⟨FR ls Ss ns,stack,.deliver v k⟩) (P ++ G) :=
  ob_deliver8 g d0 rows P c gs0 stack give post exit

end Core0.GraphPrivate.Contracts
