import Pilot.BackfillGraphViewMain

set_option autoImplicit false
namespace Core0.GraphJobs
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphForward GraphNested GraphScope GraphRegion GraphView
open Core1 (Grant Origins originIndices selector localPlace)
open Core2 (Definition Scope protect inputsOk returnScope)
open GraphNested (scopeExt)

abbrev LJ := Level × List Job

def bnd : Level → Exit.Boundary
  | .lOpen b => b
  | _ => .block

def attach : List Region → List (List Job) → List Region
  | r :: rs, js :: jss => ⟨r.boundary, r.outside, js⟩ :: attach rs jss
  | rs, _ => rs

def frame7 (d0 : Definition) (P : Facts) (c : Scope) (gs0 : List (Option Core1.Grant))
    (ls : List LJ) (Ss : Layers) : Activation :=
  ⟨I5 d0 P, cur (I5 d0 P) (C5 c gs0) (ls.map Prod.fst) Ss,
    attach (rregions (I5 d0 P) (C5 c gs0) (ls.map Prod.fst)) (ls.map Prod.snd), Live.empty⟩

theorem frame7_cons (d0 : Definition) (P : Facts) (c : Scope) (gs0 : List (Option Core1.Grant))
    (l : Level) (js : List Job) (r : List LJ) (Ss : Layers) :
    frame7 d0 P c gs0 ((l,js) :: r) Ss =
    ⟨I5 d0 P, cur (I5 d0 P) (C5 c gs0) (l :: r.map Prod.fst) Ss,
      ⟨bnd l, rscope (I5 d0 P) (C5 c gs0) (r.map Prod.fst), js⟩ ::
        attach (rregions (I5 d0 P) (C5 c gs0) (r.map Prod.fst)) (r.map Prod.snd), Live.empty⟩ := by
  cases l <;> rfl

theorem protect_nil (X : Scope) : protect X [] = X := by
  apply scopeExt <;> rfl

theorem eff7 (d0 : Definition) (P : Facts) (c : Scope) (gs0 : List (Option Core1.Grant))
    (ls : List LJ) (Ss : Layers) :
    effective (frame7 d0 P c gs0 ls Ss) = cur (I5 d0 P) (C5 c gs0) (ls.map Prod.fst) Ss := by
  unfold effective frame7
  exact guardedEmpty _ _ _ _

theorem guarded7 (d0 : Definition) (P : Facts) (c : Scope) (gs0 : List (Option Core1.Grant))
    (ls : List LJ) (Ss : Layers) (Y : Scope) :
    guarded (frame7 d0 P c gs0 ls Ss) Y = Y := by
  unfold frame7
  exact guardedEmpty _ _ _ _

def valueEqb : Value → Value → Bool
  | .int x, .int y => @BEq.beq Int _ x y
  | .unit _, .unit _ => true
  | .record l r, .record l' r' => valueEqb l l' && valueEqb r r'
  | _, _ => false

theorem valueEqbSpec (a b : Value) (h : valueEqb a b = true) : a = b := by
  induction a generalizing b with
  | int x =>
    cases b <;> try contradiction
    exact congrArg Tree.int (eq_of_beq (α := Int) h)
  | unit => cases b <;> first | rfl | contradiction
  | record l r ihl ihr =>
    cases b <;> try contradiction
    rw [valueEqb,Bool.and_eq_true] at h
    rw [ihl _ h.1,ihr _ h.2]

def accessEqb : access → access → Bool
  | .Owner (n,fs), .Owner (n',fs') | .Via n fs, .Via n' fs' => n == n' && pathEqb fs fs'
  | _, _ => false

theorem accessEqbSpec (a b : access) (h : accessEqb a b = true) : a = b := by
  cases a <;> cases b <;> simp only [accessEqb,Bool.and_eq_true,beq_iff_eq] at h <;> try contradiction
  · exact congrArg access.Owner (Prod.ext h.1 (pathEqbSpec _ _ h.2))
  · rw [h.1,pathEqbSpec _ _ h.2]

def exprEqb : Expr → Expr → Bool
  | .lit v, .lit w => valueEqb v w
  | .copyInt x, .copyInt y => accessEqb x y
  | .move (n,fs), .move (n',fs') => n == n' && pathEqb fs fs'
  | _, _ => false

theorem exprEqbSpec (a b : Expr) (h : exprEqb a b = true) : a = b := by
  cases a <;> cases b <;> try contradiction
  · exact congrArg Expr.lit (valueEqbSpec _ _ h)
  · exact congrArg Expr.copyInt (accessEqbSpec _ _ h)
  · simp only [exprEqb,Bool.and_eq_true,beq_iff_eq] at h
    exact congrArg Expr.move (Prod.ext h.1 (pathEqbSpec _ _ h.2))

-- Comparison is deliberately partial: even identical unsupported jobs do not match.
def jobEqb : Job → Job → Bool
  | .inspect e, .inspect e' => exprEqb e e'
  | .assign x e, .assign x' e' => accessEqb x x' && exprEqb e e'
  | .retireLocal n, .retireLocal n' => n == n'
  | .raise, .raise => true
  | .assert x, .assert y => x == y
  | .hook n, .hook n' => n == n'
  | .watch n q fs, .watch n' q' fs' =>
    n == n' && q.1 == q'.1 && pathEqb q.2 q'.2 && pathEqb fs fs'
  | .alias d s, .alias d' s' => d == d' && s == s'
  | .last n, .last n' | .touch n, .touch n' => n == n'
  | _, _ => false

theorem jobEqbSpec (a b : Job) (h : jobEqb a b = true) : a = b := by
  unfold jobEqb at h
  split at h <;> try contradiction
  · rw [exprEqbSpec _ _ h]
  · rw [Bool.and_eq_true] at h
    rw [accessEqbSpec _ _ h.1,exprEqbSpec _ _ h.2]
  · rw [eq_of_beq h]
  · rfl
  · rw [eq_of_beq h]
  · rw [eq_of_beq h]
  · simp only [Bool.and_eq_true,beq_iff_eq] at h
    obtain ⟨⟨⟨name,slot⟩,anchor⟩,fs⟩ := h
    rw [name,Prod.ext slot (pathEqbSpec _ _ anchor),pathEqbSpec _ _ fs]
  · simp only [Bool.and_eq_true,beq_iff_eq] at h
    rw [h.1,h.2]
  · rw [eq_of_beq h]
  · rw [eq_of_beq h]

def ljEqb (a b : LJ) := levelEqb a.1 b.1 && listEqb jobEqb a.2 b.2

theorem ljEqbSpec (a b : LJ) (h : ljEqb a b = true) : a = b := by
  rw [ljEqb,Bool.and_eq_true] at h
  exact Prod.ext (levelEqbSpec _ _ h.1) (listEqbSpec _ jobEqbSpec _ _ h.2)

abbrev Row7 := (Nat × Facts) × List LJ

def present7 (rows : List Row7) (q : Nat) (G : Facts) (ls : List LJ) : Bool :=
  rows.any fun r => r.1.1 == q && factsEqB r.1.2 G && listEqb ljEqb r.2 ls

theorem present7In (rows : List Row7) (q : Nat) (G : Facts) (ls : List LJ)
    (h : present7 rows q G ls = true) : ((q,G),ls) ∈ rows := by
  obtain ⟨⟨⟨pc,F⟩,levels⟩,mem,eq⟩ := List.any_eq_true.mp h
  simp only [Bool.and_eq_true,beq_iff_eq] at eq
  rw [eq.1.1,factsEqBSpec _ _ eq.1.2,listEqbSpec _ ljEqbSpec _ _ eq.2] at mem
  exact mem

-- A view in flight locks its origins. Panic paths never invoke the continuation.
def jobsOk (d0 : Definition) (ls : List Level) (free : Bool) (js : List Job) (G : Facts)
    (K : Facts → Bool) : Bool :=
  match js with
  | [] => K G
  | a :: rest => match a with
    | .hook _ => jobsOk d0 ls free rest G K
    | .assert b => if b then jobsOk d0 ls free rest G K else true
    | .raise => true
    | .inspect e => if free then false else
      match symAtom3 d0 ls G e with
      | some (_,G') => jobsOk d0 ls free rest G' K
      | none => false
    | .assign x e => if free then false else
      match symAtom3 d0 ls G e with
      | some (t,G1) => match symWrite3 d0 ls G1 x t with
        | some G2 => jobsOk d0 ls free rest G2 K
        | none => false
      | none => false
    | .retireLocal slot => if free then false else
      match sauth d0 ls .Exclusive (.Owner (slot,[])), Effects.clearFacts G (slot,[]) with
      | some _, some G' => jobsOk d0 ls free rest G' K
      | _, _ => false
    | _ => false

inductive SWhy where
  | wFall (q : Nat)
  | wAgain
  | wBreak (t : Ty)
  | wReturn (t : Ty)
  | wView (n : Nat) (fs : path)

def symWhy : CallGraph.Exit → SWhy
  | .fall q => .wFall q
  | .again => .wAgain
  | .brk v => .wBreak (shape v)
  | .ret v => .wReturn (shape v)
  | .viewResult n fs => .wView n fs

def isView : SWhy → Bool
  | .wView .. => true
  | _ => false

-- Jobs run inside their own level. A break writes only after that level is gone.
def unw (g : Program) (d0 : Definition) (rows : List Row7) (give : Kont) (ls : List LJ)
    (G : Facts) (w : SWhy) : Bool :=
  match ls with
  | [] => match w with
    | .wReturn t => give t G
    | .wView n fs => viewOk d0 n fs
    | _ => false
  | (l,js) :: r => jobsOk d0 (ls.map Prod.fst) (isView w) js G fun G' =>
    match w, bnd l with
    | .wFall q, _ => present7 rows q G' r
    | .wAgain, .iter h _ => present7 rows h G' r
    | .wBreak t, .iter _ dest => match g.receive dest with
      | some (a,q) => match symWrite3 d0 (r.map Prod.fst) G' a t with
        | some G'' => present7 rows q G'' r
        | none => false
      | none => false
    | _, _ => unw g d0 rows give r G' w

theorem jobsOkCons (d0 : Definition) (ls : List Level) (free : Bool) (a : Job) (rest : List Job)
    (G : Facts) (K : Facts → Bool) : jobsOk d0 ls free (a :: rest) G K =
    jobsOk d0 ls free [a] G (fun G' => jobsOk d0 ls free rest G' K) := by
  cases a <;> simp only [jobsOk]

theorem sauthOwner (d0 : Definition) (ls : List Level) (m : mode) (q : place) (s : Source)
    (ch : Chain) (auth : sauth d0 ls m (.Owner q) = some (s,ch)) : s = .loc q := by
  simp only [sauth,sres] at auth
  split at auth <;> try contradiction
  exact (Prod.mk.inj (Option.some.inj auth)).1.symm

theorem retireSound (P : Facts) (c : Scope) (d0 : Definition) (gs0 : List (Option Grant))
    (inputs : inputsOk P c d0 gs0) (dis : disjointGrants gs0) (ls : List Level) (G : Facts)
    (slot : Nat) (s : Source) (ch : Chain) (G' : Facts) (w : wfl d0 ls)
    (auth : sauth d0 ls .Exclusive (.Owner (slot,[])) = some (s,ch))
    (clear : Effects.clearFacts G (slot,[]) = some G') :
    ∃ via, Core2.authorize (I5 d0 P) (rscope (I5 d0 P) (C5 c gs0) ls) .Change (.Owner (slot,[])) =
      some (localPlace (I5 d0 P) (slot,[]),via) ∧
      Effects.clearFacts (P ++ G) (localPlace (I5 d0 P) (slot,[])) = some (P ++ G') := by
  have owner := sauthOwner _ _ _ _ _ _ auth
  subst s
  refine ⟨rviaChain (C5 c gs0) ch,(sauthSound P c d0 gs0 inputs dis ls .Exclusive _ _ ch w auth).1,?_⟩
  have base : Core1.baseOk (I5 d0 P) P := rfl
  unfold Effects.clearFacts at clear ⊢
  rw [Core1.getLocalBase _ _ base]
  cases h : get G (slot,[]) <;> simp only [h] at clear <;> try contradiction
  exact Core1.putLocalBase base clear

-- A returned view adds an empty child without changing any caller jobs.
def viewCont7 (rows : List Row7) (ls : List LJ) (d : Definition)
    (gsym : List (Option GraphScope.Plan)) (G : Facts) (q : Nat) : Bool :=
  match d.returns with
  | .view m t o =>
    let ns := originIndices d.parameters o
    match viewFootprint gsym m ns with
    | some fp => ns.all fun n =>
      match d.parameters[n]?, gsym[n]? with
      | some (_,input), some (some ((_,sn),chn)) =>
        (pathsOf input).all fun fs =>
          !(selectorB d.parameters m t o n fs) ||
            present7 rows q G ((.lChild m (sext sn fs) chn fp,[]) :: ls)
      | _, _ => false
    | none => false
  | .owned _ | .scopedTree _ _ => false

section Back7
variable (P : Facts) (c : Scope) (d0 : Definition) (gs0 : List (Option Grant))
local notation "IL" => I5 d0 P
local notation "CS" => C5 c gs0

theorem viewBack7 (inputs : inputsOk P c d0 gs0) (rows : List Row7) (ls : List LJ) (d : Definition)
    (gsym : List (Option GraphScope.Plan)) (G : Facts) (q : Nat) (m : mode) (t : Ty) (o : Origins)
    (n : Nat) (fs : path) (c' : Scope) (ret : d.returns = .view m t o)
    (cont : viewCont7 rows ls d gsym G q = true)
    (ent : ∀ x, some x ∈ gsym → entryOk d0 (ls.map Prod.fst) x) (sel : selector d.parameters m t o n fs)
    (scope : returnScope (rscope IL CS (ls.map Prod.fst)) (realG3 IL CS gsym) d.parameters m o n fs = some c') :
    ∃ sn chn fp, c' = rscope IL CS (.lChild m (sext sn fs) chn fp :: ls.map Prod.fst) ∧
      ((q,G),(.lChild m (sext sn fs) chn fp,[]) :: ls) ∈ rows := by
  have allowed := (selectorBSpec _ _ _ _ _ _).mpr sel
  obtain ⟨mem,pm,input,src,atN,_,_,get⟩ := sel
  simp only [viewCont7,ret] at cont
  split at cont <;> try contradiction
  rename_i fp foot
  have here := List.all_eq_true.mp cont n mem
  simp only [atN] at here
  split at here <;> try contradiction
  rename_i mn sn chn eq gn
  cases eq
  have row := List.all_eq_true.mp here fs (pathsOfComplete _ _ _ get)
  simp only [allowed,Bool.not_true,Bool.false_or] at row
  refine ⟨sn,chn,fp,?_,present7In _ _ _ _ row⟩
  have v := (ent _ (List.mem_iff_getElem?.mpr ⟨n,gn⟩)).1
  have found := foundValid P c d0 gs0 inputs mn sn v
  simp only [returnScope,Core1.returnScope,originLocksReal,foot] at scope
  simp only [realG3,List.getElem?_map,gn,Option.map] at scope
  split at scope <;> try contradiction
  rename_i projected
  split at projected <;> try contradiction
  cases projected
  cases scope
  simp only [rscope,kidGrant,rplaceSext IL CS sn fs found]
  rfl
end Back7

def sink7 (g : Program) (d0 : Definition) (rows : List Row7) (give : Kont) (ls : List LJ)
    (k : Sink) (t : Ty) (G : Facts) : Bool :=
  match k with
  | .ignore q => present7 rows q G ls
  | .store a q => match symWrite3 d0 (ls.map Prod.fst) G a t with
    | some G' => present7 rows q G' ls
    | none => false
  | .test y n => shapeEq t intTy && present7 rows y G ls && present7 rows n G ls
  | .give => unw g d0 rows give ls G (.wReturn t)
  | .leave => unw g d0 rows give ls G (.wBreak t)
  | _ => false

def finV7 (d0 : Definition) (rows : List Row7) (ls : List LJ) (d : Definition)
    (gsym : List (Option GraphScope.Plan)) (q : Nat) (G : Facts) : Bool :=
  ready5 d0 (ls.map Prod.fst) [] d gsym G && viewCont7 rows ls d gsym G q

def viewCall7 (g : Program) (d0 : Definition) (rows : List Row7) (ls : List LJ)
    (G : Facts) (fn : Nat) (args : List Core2.Argument) (q : Nat) : Bool :=
  let levels := ls.map Prod.fst
  match g.functions[fn]? with
  | some (d,_) => match d.returns with
    | .view .. => validOriginB d.parameters d.returns &&
      match symReserve3 d0 levels true [] d.parameters (args.map plain) with
      | some (L,gsym) => ready5 d0 levels [] d gsym G &&
        args5 (eval5 g d0 levels [L]) d0 levels [L] d.parameters args G (finV7 d0 rows ls d gsym q)
      | none => false
    | _ => false
  | none => false

def node7Ok (g : Program) (d0 : Definition) (rows : List Row7) (give : Kont) (r : Row7) : Bool :=
  let ((pc,G),ls) := r
  let levels := ls.map Prod.fst
  wflb d0 levels && match g.code pc with
  | some (.eval e k) => match k with
    | .bindView q => match e with
      | .call fn args => viewCall7 g d0 rows ls G fn args q
      | .atom _ => false
    | _ => publicSink k && eval5 g d0 levels [] G e (sink7 g d0 rows give ls k)
  | some (.openRegion b q) => present7 rows q G ((.lOpen b,[]) :: ls)
  | some (.borrow m a q) => match sauth d0 levels m a with
    | some (s,ch) => srcReady d0 G s && present7 rows q G ((.lChild m s ch [(m,s)],[]) :: ls)
    | none => false
  | some (.endChild q) => match ls with
    | (.lChild ..,[]) :: tail => present7 rows q G ((.lHidden,[]) :: tail)
    | _ => false
  | some (.declare slot q) => match ls with
    | (l,js) :: tail => present7 rows q G ((l,declare slot js) :: tail)
    | [] => false
  | some (.defer body q) => body.all ordinary && match ls with
    | (l,js) :: tail => present7 rows q G ((l,body ++ js) :: tail)
    | [] => false
  | some (.perform a q) => ordinary a && jobsOk d0 levels false [a] G (fun G' => present7 rows q G' ls)
  | some (.fallTo q) => unw g d0 rows give ls G (.wFall q)
  | some .continueLoop => unw g d0 rows give ls G .wAgain
  | some (.returnView n fs) => viewOk d0 n fs && unw g d0 rows give ls G (.wView n fs)
  | _ => false

end Core0.GraphJobs
