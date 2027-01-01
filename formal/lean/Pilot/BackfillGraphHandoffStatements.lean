import Pilot.BackfillGraphHandoffControls

set_option autoImplicit false
namespace Core0.GraphHandoff.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphForward GraphNested GraphScope GraphRegion GraphView GraphJobs GraphNames GraphIndex GraphPrivate
open Core1 (lendGrant Formals Origins Layout Grant originIndices originLocks localPlace readyAt selector handed paramFact)
open Core2 (extend emptyScope Definition Scope Argument inputsOk authorize protect atomAllowed returnScope)
open GraphClosure GraphCapture GraphCallback GraphApply Modular
open Core2 (emptyScope calleeLayout)

section

theorem callee_scoped_type : ∀ (P : Facts) (c : Scope) (d0 : Definition) (gs0 : List (Option Grant)) (t : Ty) (o : Origins),
    inputsOk P c d0 gs0 → d0.returns = .scopedTree t o → validOriginB d0.parameters d0.returns = true →
    (∃ L, originLocks gs0 .Shared (originIndices d0.parameters o) = some L) ∧
    ∃ n ns u, originIndices d0.parameters o = n :: ns ∧ handed d0.parameters d0.returns n = some (.Shared,u,o) ∧
      selector d0.parameters .Shared u o n [] ∧ ∀ c', ∃ D, returnScope c' gs0 d0.parameters .Shared o n [] = some D :=
  callee_scoped

theorem validate11_fn_conservative_type : ∀ (g : Program) (own : Nat → Option (Nat × Nat))
    (ph : List (Definition × Nat)) (d : Definition) (entry : Nat) (rows : List Row8),
    validate9_fn (inst g own ph) d entry rows = true → validate11_fn (inst g own ph) d entry rows = true :=
  validate11_fn_conservative

theorem validate11_conservative_type : ∀ (g : Program) (ifc : Iface) (own : Nat → Option (Nat × Nat))
    (ph : List (Definition × Nat)) (evidence : List (List Row8)) (pc : Nat) (F0 : Facts)
    (mainRows : List Row8) (t0 : Ty) (G0 : Facts),
    validate10 g ifc own ph evidence pc F0 mainRows t0 G0 = true →
    validate11 g ifc own ph evidence pc F0 mainRows t0 G0 = true :=
  validate11_conservative
end

section
variable (g : Program) (d0 : Definition) (rows : List Row8)
variable (P : Facts) (c : Scope) (gs0 : List (Option Grant)) (stack : List Saved)
variable (give : Kont) (post : Spec) (exit : Pred)
local notation "IL" => I5 d0 P
local notation "CS" => C5 c gs0
local notation "FR" => frame8 d0 P c gs0
local notation "CU" => Frame8.CU d0 P c gs0
local notation "Rel" => nrel d0 IL CS
local notation "J" => inv11 g d0 rows P c gs0 stack give
local notation "OB" => Stable11.OB g d0 rows P c gs0 stack give post exit

theorem e9_constructor : ∀ k F, inv9 g d0 rows P c gs0 stack give k F → J k F :=
  @inv11.e9 g d0 rows P c gs0 stack give

theorem computeS_constructor : ∀ ls fn args k G nm ns, wfl d0 (ls.map Prod.fst) → Rel nm ns →
      scoped_call11 g d0 rows give ls nm G fn args k = true →
      J ⟨FR ls [] ns,stack,.compute (.call fn args) (.bindScoped k)⟩ (P ++ G) :=
  @inv11.computeS g d0 rows P c gs0 stack give

theorem gatherS_constructor : ∀ ls d entry tv o L gs done ps args slots k G nm ns, wfl d0 (ls.map Prod.fst) → Rel nm ns → (d,entry) ∈ g.functions → d.returns = .scopedTree tv o →
      validOriginB d.parameters d.returns = true → done ++ ps = d.parameters → Matches (done.map paramFact) slots →
      (∀ y ∈ L, valid d0 y = true) → disjointGrants (realG3 IL CS gs) →
      (∀ x, some x ∈ gs → entryOk d0 (ls.map Prod.fst) x) →
      args5 (atom_ev d0 (ls.map Prod.fst) [L,nl nm]) d0 (ls.map Prod.fst) [L,nl nm] ps args G
        (finS11 g d0 rows give ls nm d gs k) = true →
      J ⟨FR ls [L] ns,stack,.gather d entry ps args slots (realG3 IL CS gs) (CU ls []) (.bindScoped k)⟩ (P ++ G) :=
  @inv11.gatherS g d0 rows P c gs0 stack give

theorem argS_constructor : ∀ ls d entry tv o L gs done t ps args slots k a G nm ns, wfl d0 (ls.map Prod.fst) → Rel nm ns → (d,entry) ∈ g.functions → d.returns = .scopedTree tv o →
      validOriginB d.parameters d.returns = true → done ++ (.byTake,t) :: ps = d.parameters →
      Matches (done.map paramFact) slots → (∀ y ∈ L, valid d0 y = true) → disjointGrants (realG3 IL CS gs) →
      (∀ x, some x ∈ gs → entryOk d0 (ls.map Prod.fst) x) →
      atomK5 d0 (ls.map Prod.fst) [L,nl nm] G a (fun u H => shapeEq u t &&
        args5 (atom_ev d0 (ls.map Prod.fst) [L,nl nm]) d0 (ls.map Prod.fst) [L,nl nm] ps args H
          (finS11 g d0 rows give ls nm d gs k)) = true →
      J ⟨FR ls [L] ns,stack,.compute (.atom a)
        (.argument d entry ps args slots (realG3 IL CS gs) (CU ls []) (.bindScoped k))⟩ (P ++ G) :=
  @inv11.argS g d0 rows P c gs0 stack give

theorem argD_constructor : ∀ ls d entry tv o L gs done t ps args slots k v G nm ns, wfl d0 (ls.map Prod.fst) → Rel nm ns → (d,entry) ∈ g.functions → d.returns = .scopedTree tv o →
      validOriginB d.parameters d.returns = true → done ++ (.byTake,t) :: ps = d.parameters →
      Matches (done.map paramFact) slots → (∀ y ∈ L, valid d0 y = true) → disjointGrants (realG3 IL CS gs) →
      (∀ x, some x ∈ gs → entryOk d0 (ls.map Prod.fst) x) → shape v = t →
      args5 (atom_ev d0 (ls.map Prod.fst) [L,nl nm]) d0 (ls.map Prod.fst) [L,nl nm] ps args G
        (finS11 g d0 rows give ls nm d gs k) = true →
      J ⟨FR ls [L] ns,stack,.deliver v
        (.argument d entry ps args slots (realG3 IL CS gs) (CU ls []) (.bindScoped k))⟩ (P ++ G) :=
  @inv11.argD g d0 rows P c gs0 stack give

theorem handC_constructor : ∀ ls a G nm ns, wfl d0 (ls.map Prod.fst) → Rel nm ns → hand11 d0 ls nm G a = true →
      J ⟨FR ls [] ns,stack,.compute (.atom a) .hand⟩ (P ++ G) :=
  @inv11.handC g d0 rows P c gs0 stack give

theorem handD_constructor : ∀ ls v G nm ns, wfl d0 (ls.map Prod.fst) → Rel nm ns → scopedb d0 = true →
      unwH d0 ls nm G (shape v) = true → J ⟨FR ls [] ns,stack,.deliver v .hand⟩ (P ++ G) :=
  @inv11.handD g d0 rows P c gs0 stack give

theorem unwH_constructor : ∀ ls v L G nm ns, wfl d0 (ls.map Prod.fst) → Rel nm ns → L ≠ [] →
      unwH d0 ls nm G (shape v) = true → J ⟨FR ls [] ns,stack,.unwind (.ret v) L⟩ (P ++ G) :=
  @inv11.unwH g d0 rows P c gs0 stack give

theorem jobsH_constructor : ∀ ls js v L G nm ns, wfl d0 (ls.map Prod.fst) → Rel nm ns → L ≠ [] →
      jobs8 d0 (ls.map Prod.fst) true js nm G (fun n H => unwH d0 ls n H (shape v)) = true →
      J ⟨FR ls [] ns,stack,.jobs js L (.unwind (.ret v) L)⟩ (P ++ G) :=
  @inv11.jobsH g d0 rows P c gs0 stack give

theorem bind_constructor : ∀ ls m s ch fp x v q G H nm ns, wfl d0 (.lChild m s ch fp :: ls.map Prod.fst) → Rel nm ns →
      top_write d0 (.lChild m s ch fp :: ls.map Prod.fst) (nl nm) G (.Owner (x,[])) (shape v) = some H →
      present8 rows q H ((.lChild m s ch (pin x :: fp),[.retireLocal x]) :: ls) nm = true →
      J ⟨FR ((.lChild m s ch fp,[.retireLocal x]) :: ls) [] ns,stack,.install (.Owner (x,[])) v []
        (.restore (sealScope (localPlace IL (x,[])) (rscope IL CS (.lChild m s ch fp :: ls.map Prod.fst))) q)⟩ (P ++ G) :=
  @inv11.bind g d0 rows P c gs0 stack give

theorem pin_constructor : ∀ ls m s ch fp x q G nm ns, Rel nm ns →
      present8 rows q G ((.lChild m s ch (pin x :: fp),[.retireLocal x]) :: ls) nm = true →
      J ⟨FR ((.lChild m s ch fp,[.retireLocal x]) :: ls) [] ns,stack,
        .restore (sealScope (localPlace IL (x,[])) (rscope IL CS (.lChild m s ch fp :: ls.map Prod.fst))) q⟩ (P ++ G) :=
  @inv11.pin g d0 rows P c gs0 stack give

theorem up8_type : ∀ k F, Stable11.J8 g d0 rows P c gs0 stack give k F → J k F :=
  up8 g d0 rows P c gs0 stack give

theorem up9_type : ∀ k F, Stable11.J9 g d0 rows P c gs0 stack give k F → J k F :=
  up9 g d0 rows P c gs0 stack give

theorem VN11_type : ∀ (nm ns),
    Rel nm ns → ∀ y ∈ nl nm, valid d0 y = true :=
  VN11 d0 P c gs0

theorem eff11_type : ∀ (ls Ss nm ns),
    Rel nm ns → effective (FR ls Ss ns) = protect (CU ls Ss) (realL IL CS (nl nm)) :=
  eff11 d0 P c gs0

theorem VL11_type : ∀ (L : List (mode × Source)) (_lv : ∀ y ∈ L, valid d0 y = true),
    VS d0 [L] :=
  VL11 d0

theorem inv11_shape_type : ∀ (k : Control) (F : Facts),
    J k F → k.callers = stack ∧
    ∀ pc, k.doing = .atPc pc → ∃ G ls nm, (((pc,G),ls),nm) ∈ rows :=
  inv11_shape g d0 rows P c gs0 stack give
end

section
variable (g : Program) (d0 : Definition) (rows : List Row8)
variable (P : Facts) (c : Scope) (gs0 : List (Option Grant)) (stack : List Saved)
variable (give : Kont) (post : Spec) (exit : Pred)
local notation "IL" => I5 d0 P
local notation "CS" => C5 c gs0
local notation "FR" => frame8 d0 P c gs0
local notation "CU" => Frame8.CU d0 P c gs0
local notation "Rel" => nrel d0 IL CS
local notation "J" => inv11 g d0 rows P c gs0 stack give
local notation "OB" => Stable11.OB g d0 rows P c gs0 stack give post exit

theorem ob_unwH_type : ∀ (_handRet : ∀ v G X ns, scoped_ret11 d0 (shape v) = true → Effects.checks post
      (route g disj exit X (handStep (FR [] [] ns) stack v) (P ++ G))
      (handStep (FR [] [] ns) stack v) (P ++ G))
    (ls v L G nm ns),
    wfl d0 (ls.map Prod.fst) → Rel nm ns → L ≠ [] →
      unwH d0 ls nm G (shape v) = true → OB ⟨FR ls [] ns,stack,.unwind (.ret v) L⟩ (P ++ G) :=
  ob_unwH g d0 rows P c gs0 stack give post exit

theorem ob_jobsH_type : ∀ (ls js v L G nm ns),
    wfl d0 (ls.map Prod.fst) → Rel nm ns → L ≠ [] →
      jobs8 d0 (ls.map Prod.fst) true js nm G (fun n H => unwH d0 ls n H (shape v)) = true →
      OB ⟨FR ls [] ns,stack,.jobs js L (.unwind (.ret v) L)⟩ (P ++ G) :=
  ob_jobsH g d0 rows P c gs0 stack give post exit

theorem ob_handD_type : ∀ (_handLock : scopedb d0 = true → ∃ L, L ≠ [] ∧ ∀ f v,
      deliverStep f stack v .hand = .next ⟨f,stack,.unwind (.ret v) L⟩)
    (ls v G nm ns),
    wfl d0 (ls.map Prod.fst) → Rel nm ns → scopedb d0 = true →
      unwH d0 ls nm G (shape v) = true → OB ⟨FR ls [] ns,stack,.deliver v .hand⟩ (P ++ G) :=
  ob_handD g d0 rows P c gs0 stack give post exit

theorem ob_handC_type : ∀ (_inputs : inputsOk P c d0 gs0) (_dis : disjointGrants gs0)
    (ls a G nm ns),
    wfl d0 (ls.map Prod.fst) → Rel nm ns → hand11 d0 ls nm G a = true →
      OB ⟨FR ls [] ns,stack,.compute (.atom a) .hand⟩ (P ++ G) :=
  ob_handC g d0 rows P c gs0 stack give post exit

theorem ob_computeS_type : ∀ (_inputs : inputsOk P c d0 gs0) (_disjoint : disjointGrants gs0)
    (ls : List GraphJobs.LJ) (fn : Nat) (args : List Argument) (k : Sink) (G : Facts) (nm : snm) (ns : Live.Names),
    wfl d0 (ls.map Prod.fst) → Rel nm ns → scoped_call11 g d0 rows give ls nm G fn args k = true →
    OB ⟨FR ls [] ns, stack, .compute (.call fn args) (.bindScoped k)⟩ (P ++ G) :=
  ob_computeS g d0 rows P c gs0 stack give post exit

theorem cont_store_type : ∀ (ls nm d gs G k),
    scoped_cont11 g d0 rows give ls nm d gs G k = true →
    ∃ x q, k = .store (.Owner (x,[])) q :=
  cont_store g d0 rows give

theorem scoped_back11_type : ∀ (_inputs : inputsOk P c d0 gs0) (ls : List LJ) (nm : snm) (d : Definition)
    (gsym : List (Option Plan)) (G : Facts) (x q : Nat) (t : Ty) (o : Origins)
    (n : Nat) (ns : List Nat) (D : Scope) (_ret : d.returns = .scopedTree t o)
    (_cont : scoped_cont11 g d0 rows give ls nm d gsym G (.store (.Owner (x,[])) q) = true)
    (_ent : ∀ y, some y ∈ gsym → entryOk d0 (ls.map Prod.fst) y) (_oi : originIndices d.parameters o = n :: ns)
    (_scope : returnScope (rscope IL CS (ls.map Prod.fst)) (realG3 IL CS gsym) d.parameters .Shared o n [] = some D),
    ∃ sn chn fp H, D = rscope IL CS (.lChild .Shared (sext sn []) chn fp :: ls.map Prod.fst) ∧
      wfl d0 (.lChild .Shared (sext sn []) chn fp :: ls.map Prod.fst) ∧
      top_write d0 (.lChild .Shared (sext sn []) chn fp :: ls.map Prod.fst) (nl nm) G (.Owner (x,[])) t = some H ∧
      present8 rows q H ((.lChild .Shared (sext sn []) chn (pin x :: fp),[.retireLocal x]) :: ls) nm = true :=
  scoped_back11 g d0 rows P c gs0 give

theorem seal_last_app_type : ∀ (q : place) (l : List Grant) (y : Grant),
    sealLast q (l ++ [y]) = l ++ [{y with footprint := (.Shared,q) :: y.footprint}] :=
  seal_last_app

theorem seal_kid_type : ∀ (m s ch fp x r),
    sealScope (localPlace IL (x,[])) (rscope IL CS (.lChild m s ch fp :: r)) =
    rscope IL CS (.lChild m s ch (pin x :: fp) :: r) :=
  seal_kid d0 P c gs0

theorem ob_pin_type : ∀ (ls m s ch fp x q G nm ns),
    Rel nm ns →
      present8 rows q G ((.lChild m s ch (pin x :: fp),[.retireLocal x]) :: ls) nm = true →
      OB ⟨FR ((.lChild m s ch fp,[.retireLocal x]) :: ls) [] ns,stack,
        .restore (sealScope (localPlace IL (x,[])) (rscope IL CS (.lChild m s ch fp :: ls.map Prod.fst))) q⟩ (P ++ G) :=
  ob_pin g d0 rows P c gs0 stack give post exit

theorem ob_bind_type : ∀ (_inputs : inputsOk P c d0 gs0) (_dis : disjointGrants gs0)
    (ls m s ch fp x v q G H nm ns),
    wfl d0 (.lChild m s ch fp :: ls.map Prod.fst) → Rel nm ns →
      top_write d0 (.lChild m s ch fp :: ls.map Prod.fst) (nl nm) G (.Owner (x,[])) (shape v) = some H →
      present8 rows q H ((.lChild m s ch (pin x :: fp),[.retireLocal x]) :: ls) nm = true →
      OB ⟨FR ((.lChild m s ch fp,[.retireLocal x]) :: ls) [] ns,stack,.install (.Owner (x,[])) v []
        (.restore (sealScope (localPlace IL (x,[])) (rscope IL CS (.lChild m s ch fp :: ls.map Prod.fst))) q)⟩ (P ++ G) :=
  ob_bind g d0 rows P c gs0 stack give post exit

theorem end_block11_type : ∀ (m s ch fp) (js : List Job) (r ns) (_ok : js.all (fun j => !ordinary j) = true),
    endBlock (FR ((.lChild m s ch fp,js) :: r) [] ns) = some (FR ((.lHidden,[]) :: r) [] ns,js) :=
  end_block11 d0 P c gs0

theorem ob_end_type : ∀ (pc q G) (ls : List LJ) (nm ns) (_r : Rel nm ns) (_w : wfl d0 (ls.map Prod.fst))
    (_code : g.code pc = some (.endChild q)) (_e : end11 d0 rows ls nm G q = true),
    OB ⟨FR ls [] ns,stack,.atPc pc⟩ (P ++ G) :=
  ob_end g d0 rows P c gs0 stack give post exit
end

section
variable (g : Program) (d0 : Definition) (rows : List Row8)
variable (P : Facts) (c : Scope) (gs0 : List (Option Grant)) (stack : List Saved)
variable (give : Kont) (post : Spec) (exit : Pred)
local notation "IL" => I5 d0 P
local notation "CS" => C5 c gs0
local notation "FR" => frame8 d0 P c gs0
local notation "CU" => Frame8.CU d0 P c gs0
local notation "Rel" => nrel d0 IL CS
local notation "J" => inv11 g d0 rows P c gs0 stack give
local notation "OB" => Stable11.OB g d0 rows P c gs0 stack give post exit

theorem ob_argD_type : ∀ (ls d entry tv o L gs done t ps args slots k v G nm ns),
    wfl d0 (ls.map Prod.fst) → Rel nm ns → (d,entry) ∈ g.functions → d.returns = .scopedTree tv o →
      validOriginB d.parameters d.returns = true → done ++ (.byTake,t) :: ps = d.parameters →
      Matches (done.map paramFact) slots → (∀ y ∈ L, valid d0 y = true) → disjointGrants (realG3 IL CS gs) →
      (∀ x, some x ∈ gs → entryOk d0 (ls.map Prod.fst) x) → shape v = t →
      args5 (atom_ev d0 (ls.map Prod.fst) [L,nl nm]) d0 (ls.map Prod.fst) [L,nl nm] ps args G
        (finS11 g d0 rows give ls nm d gs k) = true →
      OB ⟨FR ls [L] ns,stack,.deliver v
        (.argument d entry ps args slots (realG3 IL CS gs) (CU ls []) (.bindScoped k))⟩ (P ++ G) :=
  ob_argD g d0 rows P c gs0 stack give post exit

theorem ob_argS_type : ∀ (_inputs : inputsOk P c d0 gs0) (_dis : disjointGrants gs0)
    (ls d entry tv o L gs done t ps args slots k a G nm ns),
    wfl d0 (ls.map Prod.fst) → Rel nm ns → (d,entry) ∈ g.functions → d.returns = .scopedTree tv o →
      validOriginB d.parameters d.returns = true → done ++ (.byTake,t) :: ps = d.parameters →
      Matches (done.map paramFact) slots → (∀ y ∈ L, valid d0 y = true) → disjointGrants (realG3 IL CS gs) →
      (∀ x, some x ∈ gs → entryOk d0 (ls.map Prod.fst) x) →
      atomK5 d0 (ls.map Prod.fst) [L,nl nm] G a (fun u H => shapeEq u t &&
        args5 (atom_ev d0 (ls.map Prod.fst) [L,nl nm]) d0 (ls.map Prod.fst) [L,nl nm] ps args H
          (finS11 g d0 rows give ls nm d gs k)) = true →
      OB ⟨FR ls [L] ns,stack,.compute (.atom a)
        (.argument d entry ps args slots (realG3 IL CS gs) (CU ls []) (.bindScoped k))⟩ (P ++ G) :=
  ob_argS g d0 rows P c gs0 stack give post exit

theorem ob_gatherS_type : ∀ (_inputs : inputsOk P c d0 gs0) (_dis : disjointGrants gs0)
    (ls d entry tv o L gs done ps args slots k G nm ns),
    wfl d0 (ls.map Prod.fst) → Rel nm ns → (d,entry) ∈ g.functions → d.returns = .scopedTree tv o →
      validOriginB d.parameters d.returns = true → done ++ ps = d.parameters → Matches (done.map paramFact) slots →
      (∀ y ∈ L, valid d0 y = true) → disjointGrants (realG3 IL CS gs) →
      (∀ x, some x ∈ gs → entryOk d0 (ls.map Prod.fst) x) →
      args5 (atom_ev d0 (ls.map Prod.fst) [L,nl nm]) d0 (ls.map Prod.fst) [L,nl nm] ps args G
        (finS11 g d0 rows give ls nm d gs k) = true →
      OB ⟨FR ls [L] ns,stack,.gather d entry ps args slots (realG3 IL CS gs) (CU ls []) (.bindScoped k)⟩ (P ++ G) :=
  ob_gatherS g d0 rows P c gs0 stack give post exit

theorem ob_atS_type : ∀ (pc : Nat) (G : Facts) (ls : List LJ) (nm ns) (_w : wfl d0 (ls.map Prod.fst)) (_r : Rel nm ns)
    (_node : (match g.code pc with
    | some (.eval (.call fn args) (.bindScoped k)) =>
      publicSink (.bindScoped k) && scoped_call11 g d0 rows give ls nm G fn args k
    | some (.eval (.atom a) .hand) => hand11 d0 ls nm G a
    | some (.endChild q) => end11 d0 rows ls nm G q
    | _ => false) = true),
    OB ⟨FR ls [] ns,stack,.atPc pc⟩ (P ++ G) :=
  ob_atS g d0 rows P c gs0 stack give post exit

theorem frame11_stable_type : ∀ (_inputs : inputsOk P c d0 gs0) (_dis : disjointGrants gs0)
    (_nodes : rows.all (node11_ok g d0 rows give) = true)
    (_retH : ∀ v G X ns, give (shape v) G = true → Effects.checks post
      (route g disj exit X (returnStep (frame8 d0 P c gs0 [] [] ns) stack (.ret v)) (P ++ G))
      (returnStep (frame8 d0 P c gs0 [] [] ns) stack (.ret v)) (P ++ G))
    (_viewH : ∀ n fs (G : Facts) X ns, viewOk d0 n fs = true → Effects.checks post
      (route g disj exit X (returnStep (frame8 d0 P c gs0 [] [] ns) stack (.viewResult n fs)) (P ++ G))
      (returnStep (frame8 d0 P c gs0 [] [] ns) stack (.viewResult n fs)) (P ++ G))
    (_lockH : ∀ ls ns n fs, viewOk d0 n fs = true → ∃ L,
      nodeStep (frame8 d0 P c gs0 ls [] ns) stack (.returnView n fs) =
        .next ⟨frame8 d0 P c gs0 ls [] ns,stack,.unwind (.viewResult n fs) L⟩)
    (_handLock : scopedb d0 = true → ∃ L, L ≠ [] ∧ ∀ f v,
      deliverStep f stack v .hand = .next ⟨f,stack,.unwind (.ret v) L⟩)
    (_handRet : ∀ v G X ns, scoped_ret11 d0 (shape v) = true → Effects.checks post
      (route g disj exit X (handStep (FR [] [] ns) stack v) (P ++ G))
      (handStep (FR [] [] ns) stack v) (P ++ G)),
    stable g disj post exit J :=
  frame11_stable g d0 rows P c gs0 stack give post exit
end

section

theorem frame11_fn_type : ∀ (graph : Program) (d : Definition) (q : Nat) (rows : List Row8)
    (P : Facts) (c : Scope) (gs : List (Option Grant)) (s : Saved) (tail : List Saved),
    validate11_fn graph d q rows = true → disjointGrants gs → inputsOk P c d gs →
    s.signature = d → s.grants = gs → compatible P s →
    stable graph disj impossible (ResultAt P s tail) (inv11 graph d rows P c gs (s :: tail) (give3Fn d)) :=
  frame11_fn

theorem validated11_fn_type : ∀ (g : Program) (d : Definition) (entry : Nat) (rows : List Row8),
    validate11_fn g d entry rows = true → functionOk g disj d entry :=
  validated11_fn

theorem lifted_stable11_type : ∀ (g : Program) (ifc : Iface) (own : Nat → Option (Nat × Nat))
    (ph : List (Definition × Nat)) (d : Definition) (rows : List Row8) (P : Facts) (c : Scope)
    (gs : List (Option Grant)) (stack : List Saved) (give : GraphNested.Kont) (post : Spec) (exit : Pred)
    (fif : Option (Nat × Formals × Ty)),
    fcb g ifc fif (incoming stack) →
    rowsCb g ifc own ph fif rows = true → stable (inst g own ph) disj post exit (inv11 (inst g own ph) d rows P c gs stack give) →
    stable g (D10 g ifc) post exit (lifted g (inst g own ph) ifc (inv11 (inst g own ph) d rows P c gs stack give)) :=
  lifted_stable11

theorem validated11_fn_cb_type : ∀ (g : Program) (ifc : Iface) (own : Nat → Option (Nat × Nat))
    (ph : List (Definition × Nat)) (d : Definition) (q : Nat) (rows : List Row8),
    validate11_fn (inst g own ph) d q rows = true → rowsCb g ifc own ph (ifc q) rows = true →
    functionOk g (D10 g ifc) d q :=
  validated11_fn_cb

theorem validated11_certified_type : ∀ (g : Program) (ifc : Iface) (own : Nat → Option (Nat × Nat))
    (ph : List (Definition × Nat)) (evidence : List (List Row8)) (pc : Nat) (F0 : Facts)
    (mainRows : List Row8) (t0 : Ty) (G0 : Facts),
    validate11 g ifc own ph evidence pc F0 mainRows t0 G0 = true → certified g (specOf t0 G0) pc F0 :=
  validated11_certified
end

section
open Core0.GraphHandoff.Controls
open CallCases (run never)

theorem accepted_type : v11 good main_rows = true :=
  Controls.accepted

theorem certified_good_type : certified good (specOf intTy F0) 0 F0 :=
  Controls.certified_good

theorem runs_type : ∀ (a : Int),
    run good never (store0 a) = some (.done (.int a) (final a) []) :=
  Controls.runs

theorem after_end_type : v11 late (rows [(F0,[]),(F3,bound),(F0,ended),(F0,ended)]) = false ∧ (∀ a, run late never (store0 a) = some .wrong) ∧
    v11 leave (rows [(F0,[]),(F3,bound),(F0,[])]) = false ∧ (∀ a, run leave never (store0 a) = some .wrong) ∧
    v11 via (rows [(F0,[]),(F3,bound),(F0,ended),(F0,ended)]) = false ∧ (∀ a, run via never (store0 a) = some .wrong) :=
  Controls.after_end

theorem escape_type : v11 esc (rows [(F0,[]),(F0,[])]) = false ∧ (∀ a, run esc never (store0 a) = some .wrong) ∧
    v11 stale (rows [(F0,[]),(F0,[(child_of copy [.lend x] 2,[.retireLocal 2])]),
      ([.int true,.int false,.int false],ended),(F0,ended)]) = false ∧
    v11 onto (rows [(F0,[]),(F0,[(child_of copy [.lend x] 0,[.retireLocal 0])]),
      ([.int false,.int false,.int true],ended),(F0,ended)]) = false ∧ (∀ a, run onto never (store0 a) = some .wrong) :=
  Controls.escape

theorem frozen_inside_type : v11 lend_origin inside_rows = false ∧ (∀ a, run lend_origin never (store0 a) = some .wrong) ∧
    v11 move_origin inside_rows = false ∧ (∀ a, run move_origin never (store0 a) = some .wrong) ∧
    v11 write_bound inside_rows = false ∧ (∀ a, run write_bound never (store0 a) = some .wrong) ∧
    v11 move_bound inside_rows = false ∧ (∀ a, run move_bound never (store0 a) = some .wrong) :=
  Controls.frozen_inside

theorem two_origins_type : v11r both_good evidence2 (rows [(F0,[]),(F3,bound2),(F0,ended),(F0,ended)]) = true ∧
    (∀ a, run both_good never (store0 a) =
      some (.done (.int 9) [occupied (.int a),emptyCells intTy,occupied (.int 9)] [])) ∧
    v11r both_bad evidence2 (rows [(F0,[]),(F3,bound2),(F3,bound2),(F0,ended)]) = false ∧ (∀ a, run both_bad never (store0 a) = some .wrong) :=
  Controls.two_origins

theorem rejected_type : v11 plain_give main_rows = false ∧ (∀ a, run plain_give never (store0 a) = some .wrong) ∧
    validate10 good (fun _ => none) (fun _ => none) [] evidence 0 F0 main_rows intTy F0 = false :=
  Controls.rejected

theorem frozen_type : wrong (graphs [(mutcopy,4)] [call,read y (.store z 2),.endChild 3,read z .give] (cleanup .hand)) ∧
    wrong (graphs [(mutcopy,4)] [call,read y (.store z 2),.endChild 3,read z .give] (cleanup .give)) ∧
    hand11 mutcopy [(.lOpen .block,[.assign (.Via 0 []) (.lit (.int 5))])] no_names
      (Core2.entryFacts mutcopy) (.copyInt (.Via 0 [])) = false :=
  Controls.frozen

theorem stale_runs_type : ∀ (a : Int),
    run stale never (store0 a) =
    some (.done (.int a) [occupied (.int a),emptyCells intTy,occupied (.int 9)] []) :=
  Controls.stale_runs

theorem queue_recovery_type : end11 (mainD intTy) main_rows [(child_of copy [.lend x] 1,[.hook 3,.retireLocal 1])] no_names F3 3 = false ∧
    end11 (mainD intTy) main_rows [(child_of copy [.lend x] 1,[.retireLocal 1,.hook 3])] no_names F3 3 = false ∧
    end11 (mainD intTy) main_rows bound no_names F3 3 = true ∧
    v11r good [] main_rows = false ∧ v11r good evidence main_rows = true :=
  Controls.queue_recovery
end

end Core0.GraphHandoff.Contracts
