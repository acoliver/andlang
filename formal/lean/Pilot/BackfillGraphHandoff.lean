import Pilot.BackfillGraphApply

set_option autoImplicit false
namespace Core0.GraphHandoff
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphForward GraphNested GraphScope GraphRegion GraphView GraphJobs GraphNames GraphIndex GraphPrivate GraphClosure GraphCapture GraphCallback GraphApply
open Core1 (Grant Formals Origins originIndices originLocks handed selector)
open Core2 (Definition Scope Argument Expression inputsOk returnScope)

def scopedb (d0 : Definition) := match d0.returns with
  | .scopedTree .. => validOriginB d0.parameters d0.returns
  | _ => false

def scoped_ret11 (d0 : Definition) (t : Ty) := match d0.returns with
  | .scopedTree u _ => shapeEq t u && validOriginB d0.parameters d0.returns
  | _ => false

def unwH (d0 : Definition) (ls : List LJ) (nm : snm) (G : Facts) (t : Ty) : Bool :=
  match ls with
  | [] => scoped_ret11 d0 t
  | (_,js) :: r => jobs8 d0 (ls.map Prod.fst) true js nm G fun nm' G' => unwH d0 r nm' G' t

def hand11 (d0 : Definition) (ls : List LJ) (nm : snm) (G : Facts) (a : Expr) :=
  scopedb d0 && match top_atom d0 (ls.map Prod.fst) (nl nm) G a with
  | some (t,H) => unwH d0 ls nm H t
  | none => false

def idle : Fact → Bool
  | .int b | .unit b => !b
  | .record l r => idle l && idle r

def vacant (G : Facts) (x : Nat) := match Pilot.Memory.get G (x,[]) with
  | some t => idle t
  | none => false

def pin (x : Nat) : mode × Source := (.Shared,.loc (x,[]))

-- Only the first origin selects the grant. Every origin contributes a lock.
def scoped_cont11 (_g : Program) (d0 : Definition) (rows : List Row8) (_give : Kont)
    (ls : List LJ) (nm : snm) (d : Definition) (gsym : List (Option Plan)) (G : Facts) (k : Sink) :=
  match d.returns,k with
  | .scopedTree t o,.store (.Owner (x,[])) q =>
    match originIndices d.parameters o with
    | n :: _ => match viewFootprint gsym .Shared (originIndices d.parameters o), gsym[n]? with
      | some fp,some (some ((_,sn),chn)) =>
        let lv := Level.lChild .Shared (sext sn []) chn fp :: ls.map Prod.fst
        vacant G x && wflb d0 lv && match top_write d0 lv (nl nm) G (.Owner (x,[])) t with
        | some H => present8 rows q H ((.lChild .Shared (sext sn []) chn (pin x :: fp),[.retireLocal x]) :: ls) nm
        | none => false
      | _,_ => false
    | [] => false
  | _,_ => false

def finS11 (g : Program) (d0 : Definition) (rows : List Row8) (give : Kont) (ls : List LJ)
    (nm : snm) (d : Definition) (gsym : List (Option Plan)) (k : Sink) (G : Facts) :=
  ready5 d0 (ls.map Prod.fst) [nl nm] d gsym G && scoped_cont11 g d0 rows give ls nm d gsym G k

def atom_ev (d0 : Definition) (ls : List Level) (Ss : Layers) (G : Facts) (e : Expression) (K : Kont) :=
  match e with
  | .atom a => atomK5 d0 ls Ss G a K
  | .call .. => false

def scoped_call11 (g : Program) (d0 : Definition) (rows : List Row8) (give : Kont)
    (ls : List LJ) (nm : snm) (G : Facts) (fn : Nat) (args : List Argument) (k : Sink) :=
  match g.functions[fn]? with
  | some (d,_) => match d.returns with
    | .scopedTree .. => validOriginB d.parameters d.returns &&
      match symReserve3 d0 (ls.map Prod.fst) true [] d.parameters (args.map plain) with
      | some (L,gsym) => ready5 d0 (ls.map Prod.fst) [nl nm] d gsym G &&
        args5 (atom_ev d0 (ls.map Prod.fst) [L,nl nm]) d0 (ls.map Prod.fst) [L,nl nm]
          d.parameters args G (finS11 g d0 rows give ls nm d gsym k)
      | none => false
    | _ => false
  | none => false

def end11 (d0 : Definition) (rows : List Row8) (ls : List LJ) (nm : snm) (G : Facts) (q : Nat) :=
  match ls with
  | (.lChild .., j :: js) :: r => (j :: js).all (fun a => !ordinary a) &&
    jobs8 d0 (.lHidden :: r.map Prod.fst) false (j :: js) nm G fun n H =>
      present8 rows q H ((.lHidden,[]) :: r) n
  | _ => false

def node11_ok (g : Program) (d0 : Definition) (rows : List Row8) (give : Kont) (r : Row8) :=
  node9_ok g d0 rows give r ||
    let (((pc,G),ls),nm) := r
    wflb d0 (ls.map Prod.fst) && match g.code pc with
    | some (.eval (.call fn args) (.bindScoped k)) =>
      publicSink (.bindScoped k) && scoped_call11 g d0 rows give ls nm G fn args k
    | some (.eval (.atom a) .hand) => hand11 d0 ls nm G a
    | some (.endChild q) => end11 d0 rows ls nm G q
    | _ => false

def validate11_fn (g : Program) (d : Definition) (entry : Nat) (rows : List Row8) :=
  present8 rows entry (Core2.entryFacts d) [] no_names && rows.all (node11_ok g d rows (give3Fn d))

theorem callee_scoped (P : Facts) (c : Scope) (d0 : Definition) (gs0 : List (Option Grant)) (t : Ty) (o : Origins) :
    inputsOk P c d0 gs0 → d0.returns = .scopedTree t o → validOriginB d0.parameters d0.returns = true →
    (∃ L, originLocks gs0 .Shared (originIndices d0.parameters o) = some L) ∧
    ∃ n ns u, originIndices d0.parameters o = n :: ns ∧ handed d0.parameters d0.returns n = some (.Shared,u,o) ∧
      selector d0.parameters .Shared u o n [] ∧ ∀ c', ∃ D, returnScope c' gs0 d0.parameters .Shared o n [] = some D := by
  intro inputs ret vo
  rw [ret] at vo ⊢
  simp only [validOriginB,Bool.and_eq_true] at vo
  have each : ∀ i ∈ originIndices d0.parameters o, ∃ g, gs0[i]? = some (some g) := by
    intro i mem
    obtain ⟨g,h,_⟩ := calleeGrants P c d0 gs0 i inputs (.inl (List.all_eq_true.mp vo.2 i mem))
    exact ⟨g,h⟩
  obtain ⟨L,locks⟩ := originLocksSome _ .Shared _ each
  refine ⟨⟨L,locks⟩,?_⟩
  cases oi : originIndices d0.parameters o with
  | nil => simp [oi] at vo
  | cons n ns =>
    rw [oi] at vo locks
    have bn := List.all_eq_true.mp vo.2 n (by simp)
    obtain ⟨g,gn,pm,u,src,pn,m,gm⟩ := calleeGrants P c d0 gs0 n inputs (.inl bn)
    simp only [borrowedWith,pn,m] at bn
    refine ⟨n,ns,u,rfl,by simp [handed,pn],⟨by simp [oi],pm,u,src,pn,m,bn,rfl⟩,?_⟩
    intro c'
    simp [returnScope,Core1.returnScope,oi,gn,locks,gm,bn]

variable (g : Program) (ifc : Iface) (own : Nat → Option (Nat × Nat)) (ph : List (Definition × Nat))
local notation "gi" => inst g own ph

def validate11 (evidence : List (List Row8)) (pc : Nat) (F0 : Facts) (mainRows : List Row8) (t0 : Ty) (G0 : Facts) :=
  evidence.length == g.functions.length &&
    (List.zip g.functions evidence).all (fun (f,rows) =>
      validate11_fn gi f.1 f.2 rows && rowsCb g ifc own ph (ifc f.2) rows) &&
    present8 mainRows pc F0 [] no_names &&
    mainRows.all (node11_ok gi (mainD t0) mainRows (give3Main t0 G0)) &&
    rowsCb g ifc own ph none mainRows

theorem validate11_fn_conservative (d : Definition) (entry : Nat) (rows : List Row8) :
    validate9_fn gi d entry rows = true → validate11_fn gi d entry rows = true := by
  simp only [validate9_fn,validate11_fn,Bool.and_eq_true,List.all_eq_true]
  exact fun h => ⟨h.1,fun r mem => by simp [node11_ok,h.2 r mem]⟩

theorem validate11_conservative (evidence : List (List Row8)) (pc : Nat) (F0 : Facts)
    (mainRows : List Row8) (t0 : Ty) (G0 : Facts) :
    validate10 g ifc own ph evidence pc F0 mainRows t0 G0 = true →
    validate11 g ifc own ph evidence pc F0 mainRows t0 G0 = true := by
  simp only [validate10,validate11,Bool.and_eq_true,List.all_eq_true]
  rintro ⟨⟨⟨⟨len,fns⟩,start⟩,nodes⟩,cb⟩
  refine ⟨⟨⟨⟨len,?_⟩,start⟩,fun r h => by simp [node11_ok,nodes r h]⟩,cb⟩
  rintro ⟨⟨d,q⟩,rows⟩ h
  exact ⟨validate11_fn_conservative g own ph d q rows (fns _ h).1,(fns _ h).2⟩

end Core0.GraphHandoff
