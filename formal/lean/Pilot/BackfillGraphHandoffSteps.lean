import Pilot.BackfillGraphHandoffFrame

set_option autoImplicit false
namespace Core0.GraphHandoff
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphForward GraphNested GraphScope GraphRegion GraphView GraphJobs GraphNames GraphIndex GraphPrivate GraphClosure GraphCapture GraphCallback GraphApply
open Core1 (Grant Formals Origins originIndices originLocks handed selector localPlace paramFact)
open Core2 (Definition Scope Argument Expression inputsOk returnScope protect)
open Modular (Pred Spec obligation route stable)

variable (g : Program) (d0 : Definition) (rows : List Row8)
variable (P : Facts) (c : Scope) (gs0 : List (Option Grant)) (stack : List Saved)
variable (give : Kont) (post : Spec) (exit : Pred)
local notation "IL" => I5 d0 P
local notation "CS" => C5 c gs0
local notation "FR" => frame8 d0 P c gs0
local notation "CU" => Stable11.CU d0 P c gs0
local notation "Rel" => nrel d0 IL CS

local notation "J" => inv11 g d0 rows P c gs0 stack give
local notation "OB" => Stable11.OB g d0 rows P c gs0 stack give post exit

theorem ob_unwH (handRet : ∀ v G X ns, scoped_ret11 d0 (shape v) = true → Effects.checks post
      (route g disj exit X (handStep (FR [] [] ns) stack v) (P ++ G))
      (handStep (FR [] [] ns) stack v) (P ++ G))
    (ls v L G nm ns) : wfl d0 (ls.map Prod.fst) → Rel nm ns → L ≠ [] →
      unwH d0 ls nm G (shape v) = true → OB ⟨FR ls [] ns,stack,.unwind (.ret v) L⟩ (P ++ G) := by
  unfold Stable11.OB
  intro w r ne ok
  cases ls with
  | nil =>
    cases L with
    | nil => contradiction
    | cons => exact handRet v G J ns ok
  | cons pair tail =>
    obtain ⟨l,js⟩ := pair
    cases js with
    | nil =>
      rw [unwind_pop8 g d0 P c gs0 stack ns l tail (.ret v) L]
      rw [unwH,jobs8] at ok
      exact inv11.unwH tail v L G nm ns (wfl_tail8 d0 l _ w) r ne ok
    | cons a rest =>
      rw [unwind_job8 g d0 P c gs0 stack ns l a rest tail (.ret v) L]
      rw [unwH,jobs8_cons] at ok
      exact inv11.jobsH ((l,rest) :: tail) [a] v L G nm ns w r ne ok

theorem ob_jobsH (ls js v L G nm ns) : wfl d0 (ls.map Prod.fst) → Rel nm ns → L ≠ [] →
      jobs8 d0 (ls.map Prod.fst) true js nm G (fun n H => unwH d0 ls n H (shape v)) = true →
      OB ⟨FR ls [] ns,stack,.jobs js L (.unwind (.ret v) L)⟩ (P ++ G) := by
  unfold Stable11.OB
  intro w r ne ok
  cases js with
  | nil => exact inv11.unwH ls v L G nm ns w r ne ok
  | cons a rest =>
    have names : (FR ls [] ns).namesOf = ns := rfl
    rw [dec_job]
    cases a <;> simp only [jobs8] at ok <;> try contradiction
    case raise => exact True.intro
    case assert b =>
      cases b
      · exact True.intro
      · exact inv11.jobsH ls rest v L G nm ns w r ne ok
    case hook => exact inv11.jobsH ls rest v L G nm ns w r ne ok
    case alias | last =>
      split at ok <;> try contradiction
      rename_i nm' ch
      obtain ⟨ns',hc,hr⟩ := nrel_change d0 IL CS nm ns _ nm' r ch
      simp only [names,hc]
      exact inv11.jobsH ls rest v L G nm' ns' w hr ne ok
    case lastMut n =>
      split at ok <;> try contradiction
      rename_i writer others ex
      simp only [names,r.2.1,ex]
      exact inv11.jobsH ls rest v L G (swriters nm others) _ w
        (nrel_writers d0 IL CS nm ns others r) ne ok
theorem ob_handD (handLock : scopedb d0 = true → ∃ L, L ≠ [] ∧ ∀ f v,
      deliverStep f stack v .hand = .next ⟨f,stack,.unwind (.ret v) L⟩)
    (ls v G nm ns) : wfl d0 (ls.map Prod.fst) → Rel nm ns → scopedb d0 = true →
      unwH d0 ls nm G (shape v) = true → OB ⟨FR ls [] ns,stack,.deliver v .hand⟩ (P ++ G) := by
  unfold Stable11.OB
  intro w r sc ok
  obtain ⟨L,ne,step⟩ := handLock sc
  simp only [decode,step]
  exact inv11.unwH ls v L G nm ns w r ne ok

theorem ob_handC (inputs : inputsOk P c d0 gs0) (dis : disjointGrants gs0)
    (ls a G nm ns) : wfl d0 (ls.map Prod.fst) → Rel nm ns → hand11 d0 ls nm G a = true →
      OB ⟨FR ls [] ns,stack,.compute (.atom a) .hand⟩ (P ++ G) := by
  unfold Stable11.OB
  intro w r h
  rw [hand11,Bool.and_eq_true] at h
  obtain ⟨sc,h⟩ := h
  split at h <;> try contradiction
  rename_i t H aok
  simp only [decode,computeStep,eff11 d0 P c gs0 ls [] nm ns r]
  refine ⟨P,G,t,H,rfl,rfl,top_atom_sound P c d0 gs0 inputs dis _ _ G a t H w (VN11 d0 P c gs0 nm ns r) aok,?_⟩
  intro v sh _
  exact inv11.handD ls v H nm ns w r sc (by rw [sh]; exact h)

theorem ob_computeS (inputs : inputsOk P c d0 gs0) (disjoint : disjointGrants gs0)
    (ls : List GraphJobs.LJ) (fn : Nat) (args : List Argument) (k : Sink) (G : Facts) (nm : snm) (ns : Live.Names) :
    wfl d0 (ls.map Prod.fst) → Rel nm ns → scoped_call11 g d0 rows give ls nm G fn args k = true →
    OB ⟨FR ls [] ns, stack, .compute (.call fn args) (.bindScoped k)⟩ (P ++ G) := by
  unfold Stable11.OB
  intro W rel V
  unfold scoped_call11 at V
  split at V <;> try contradiction
  rename_i d entry Fn
  split at V <;> try contradiction
  rename_i tv o Ret
  rw [Bool.and_eq_true] at V
  obtain ⟨validOrigin, V⟩ := V
  split at V <;> try contradiction
  rename_i L gsym Plan
  rw [Bool.and_eq_true] at V
  obtain ⟨ready,argsOk⟩ := V
  have Vs := VS_names d0 [] _ (by simp [VS]) (VN d0 P c gs0 nm ns rel)
  obtain ⟨R, Lv, Ent⟩ := nestedReserve5 P c d0 gs0 inputs disjoint
    (ls.map Prod.fst) [nl nm] d args L gsym G W Vs Plan ready
  have Dg := reserveDisjoint _ _ _ _ _ _ _ _ R
  rw [call_reserve8 g d0 P c gs0 stack ls [] ns (.bindScoped k) fn args d entry L gsym Fn (by
    rw [eff8t d0 P c gs0 ls nm ns rel]; exact R),eff8t d0 P c gs0 ls nm ns rel]
  exact ⟨nestedInputs5 P c d0 gs0 inputs disjoint (ls.map Prod.fst) [nl nm] d gsym G W Vs Ent ready Dg,
    inv11.gatherS ls d entry tv o L gsym [] d.parameters args [] k G nm ns
      W rel (List.mem_iff_getElem?.mpr ⟨fn, Fn⟩) Ret validOrigin rfl .nil Lv Dg Ent argsOk⟩

theorem cont_store (ls nm d gs G k) : scoped_cont11 g d0 rows give ls nm d gs G k = true →
    ∃ x q, k = .store (.Owner (x,[])) q := by
  intro h
  unfold scoped_cont11 at h
  split at h <;> try contradiction
  exact ⟨_,_,rfl⟩

theorem scoped_back11 (inputs : inputsOk P c d0 gs0) (ls : List LJ) (nm : snm) (d : Definition)
    (gsym : List (Option Plan)) (G : Facts) (x q : Nat) (t : Ty) (o : Origins)
    (n : Nat) (ns : List Nat) (D : Scope) (ret : d.returns = .scopedTree t o)
    (cont : scoped_cont11 g d0 rows give ls nm d gsym G (.store (.Owner (x,[])) q) = true)
    (ent : ∀ y, some y ∈ gsym → entryOk d0 (ls.map Prod.fst) y) (oi : originIndices d.parameters o = n :: ns)
    (scope : returnScope (rscope IL CS (ls.map Prod.fst)) (realG3 IL CS gsym) d.parameters .Shared o n [] = some D) :
    ∃ sn chn fp H, D = rscope IL CS (.lChild .Shared (sext sn []) chn fp :: ls.map Prod.fst) ∧
      wfl d0 (.lChild .Shared (sext sn []) chn fp :: ls.map Prod.fst) ∧
      top_write d0 (.lChild .Shared (sext sn []) chn fp :: ls.map Prod.fst) (nl nm) G (.Owner (x,[])) t = some H ∧
      present8 rows q H ((.lChild .Shared (sext sn []) chn (pin x :: fp),[.retireLocal x]) :: ls) nm = true := by
  simp only [scoped_cont11,ret,oi] at cont
  split at cont <;> try contradiction
  rename_i fp mn sn chn foot gn
  simp only [Bool.and_eq_true] at cont
  obtain ⟨⟨_,wf⟩,wr⟩ := cont
  split at wr <;> try contradiction
  rename_i H tw
  refine ⟨sn,chn,fp,H,?_,wflbSpec _ _ wf,tw,wr⟩
  have v := (ent _ (List.mem_iff_getElem?.mpr ⟨n,gn⟩)).1
  have found := foundValid P c d0 gs0 inputs mn sn v
  simp only [returnScope,Core1.returnScope,oi,originLocksReal,foot] at scope
  simp only [realG3,List.getElem?_map,gn,Option.map] at scope
  split at scope <;> try contradiction
  rename_i projected
  split at projected <;> try contradiction
  cases projected
  cases scope
  simp only [rscope,kidGrant,rplaceSext IL CS sn [] found]
  rfl

theorem seal_last_app (q : place) (l : List Grant) (y : Grant) :
    sealLast q (l ++ [y]) = l ++ [{y with footprint := (.Shared,q) :: y.footprint}] := by
  simp [sealLast]

theorem seal_kid (m s ch fp x r) : sealScope (localPlace IL (x,[])) (rscope IL CS (.lChild m s ch fp :: r)) =
    rscope IL CS (.lChild m s ch (pin x :: fp) :: r) := by
  simp only [rscope,sealScope,Core2.extend,Core1.extend,seal_last_app]
  rfl

theorem ob_pin (ls m s ch fp x q G nm ns) : Rel nm ns →
      present8 rows q G ((.lChild m s ch (pin x :: fp),[.retireLocal x]) :: ls) nm = true →
      OB ⟨FR ((.lChild m s ch fp,[.retireLocal x]) :: ls) [] ns,stack,
        .restore (sealScope (localPlace IL (x,[])) (rscope IL CS (.lChild m s ch fp :: ls.map Prod.fst))) q⟩ (P ++ G) := by
  unfold Stable11.OB
  intro r row
  simp only [decode,seal_kid]
  exact up8 g d0 rows P c gs0 stack give _ _
    (.atPc q G ((.lChild m s ch (pin x :: fp),[.retireLocal x]) :: ls) nm ns (present8In _ _ _ _ _ row) r)

theorem ob_bind (inputs : inputsOk P c d0 gs0) (dis : disjointGrants gs0)
    (ls m s ch fp x v q G H nm ns) : wfl d0 (.lChild m s ch fp :: ls.map Prod.fst) → Rel nm ns →
      top_write d0 (.lChild m s ch fp :: ls.map Prod.fst) (nl nm) G (.Owner (x,[])) (shape v) = some H →
      present8 rows q H ((.lChild m s ch (pin x :: fp),[.retireLocal x]) :: ls) nm = true →
      OB ⟨FR ((.lChild m s ch fp,[.retireLocal x]) :: ls) [] ns,stack,.install (.Owner (x,[])) v []
        (.restore (sealScope (localPlace IL (x,[])) (rscope IL CS (.lChild m s ch fp :: ls.map Prod.fst))) q)⟩ (P ++ G) := by
  unfold Stable11.OB
  intro w r tw row
  simp only [decode,protect_nil,eff11 d0 P c gs0 _ [] nm ns r]
  exact ⟨P,G,H,rfl,rfl,top_write_sound P c d0 gs0 inputs dis _ _ G _ _ H w (VN11 d0 P c gs0 nm ns r) tw,
    inv11.pin ls m s ch fp x q H nm ns r row⟩

theorem end_block11 (m s ch fp) (js : List Job) (r ns) (ok : js.all (fun j => !ordinary j) = true) :
    endBlock (FR ((.lChild m s ch fp,js) :: r) [] ns) = some (FR ((.lHidden,[]) :: r) [] ns,js) := by
  simp [endBlock,frame8,cur,rregions,rscope,Core2.extend,Core1.extend,GraphJobs.attach,ok]

theorem ob_end (pc q G) (ls : List LJ) (nm ns) (r : Rel nm ns) (w : wfl d0 (ls.map Prod.fst))
    (code : g.code pc = some (.endChild q)) (e : end11 d0 rows ls nm G q = true) :
    OB ⟨FR ls [] ns,stack,.atPc pc⟩ (P ++ G) := by
  unfold Stable11.OB
  unfold end11 at e
  split at e <;> try contradiction
  rename_i m s ch fp j js tail
  rw [Bool.and_eq_true] at e
  have emp : endChild (FR ((.lChild m s ch fp,j :: js) :: tail) [] ns) = none := rfl
  simp only [decode,code,dispatchNode,nodeStep,emp,end_block11 d0 P c gs0 m s ch fp _ tail ns e.1]
  exact up8 g d0 rows P c gs0 stack give _ _ (.jobs ((.lHidden,[]) :: tail) (j :: js) [] (.atPc q) false
    (fun n H => present8 rows q H ((.lHidden,[]) :: tail) n) G nm ns
    (wfl_tail8 d0 (.lChild m s ch fp) (tail.map Prod.fst) w) r (.atPc q) e.2)

end Core0.GraphHandoff
