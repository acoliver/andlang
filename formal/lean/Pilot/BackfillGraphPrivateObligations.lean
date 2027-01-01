import Pilot.BackfillGraphPrivateFrame

set_option autoImplicit false
namespace Core0.GraphPrivate
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphForward GraphNested GraphScope GraphRegion GraphView GraphJobs GraphNames GraphIndex
open Core1 (Grant subplace localPlace paramFact)
open Core2 (Definition Scope Argument protect authorize inputsOk)
open Modular (Spec Pred obligation route)

variable (g : Program) (d0 : Definition) (rows : List Row8)
variable (P : Facts) (c : Scope) (gs0 : List (Option Grant)) (stack : List Saved)
variable (give : Kont) (post : Spec) (exit : Pred)
local notation "OB" => Stable8.OB g d0 rows P c gs0 stack give post exit
local notation "FR" => Stable8.FR d0 P c gs0
local notation "IL" => Stable8.I d0 P
local notation "CS" => Stable8.C c gs0
local notation "Ctx" => ctx8 g d0 rows P c gs0 give
local notation "Aft" => aft8 g d0 rows give
local notation "Rel" => nrel d0 IL CS
local notation "J" => Stable8.J g d0 rows P c gs0 stack give

theorem ob_after (ls : List LJ) (locks after free K G nm ns) (w : wfl d0 (ls.map Prod.fst))
    (r : Rel nm ns) (a : Aft ls locks after free K) (ok : K nm G = true) :
    J ⟨FR ls [] ns,stack,after⟩ (P ++ G) := by
  cases a with
  | unwind why _ cond => exact .unwind ls why locks G nm ns w r cond ok
  | atPc q => exact .atPc q G ls nm ns (present8In rows q G ls nm ok) r

theorem ob_check (ls : List LJ) (pl rest after K G nm ns) (w : wfl d0 (ls.map Prod.fst))
    (r : Rel nm ns) (a : Aft ls [] after false K) (rd : available (P ++ G) pl)
    (ok : jobs8 d0 (ls.map Prod.fst) false rest nm G K = true) :
    OB ⟨FR ls [] ns,stack,.checkPath pl (.jobs rest [] after)⟩ (P ++ G) := by
  unfold Stable8.OB
  exact ⟨rd,inv8.jobs ls rest [] after false K G nm ns w r a ok⟩

theorem ob_install8 (inputs : inputsOk P c d0 gs0) (dis : disjointGrants gs0)
    (ls : List LJ) (a v rest after K G nm ns) (w : wfl d0 (ls.map Prod.fst)) (r : Rel nm ns)
    (cont : Aft ls [] after false K) (ok : (match top_write d0 (ls.map Prod.fst) (nl nm) G a (shape v) with
      | some H => jobs8 d0 (ls.map Prod.fst) false rest nm H K | none => false) = true) :
    OB ⟨FR ls [] ns,stack,.install a v [] (.jobs rest [] after)⟩ (P ++ G) := by
  unfold Stable8.OB
  split at ok <;> try contradiction
  rename_i H wr
  simp only [decode,GraphJobs.protect_nil,eff8t d0 P c gs0 ls nm ns r]
  exact ⟨P,G,H,rfl,rfl,top_write_sound P c d0 gs0 inputs dis _ _ G a _ H w (VN d0 P c gs0 nm ns r) wr,
    inv8.jobs ls rest [] after false K H nm ns w r cont ok⟩

theorem ob_break8 (inputs : inputsOk P c d0 gs0) (dis : disjointGrants gs0)
    (ls : List LJ) (a v q G nm ns) (w : wfl d0 (ls.map Prod.fst)) (r : Rel nm ns)
    (ok : (match top_write d0 (ls.map Prod.fst) (nl nm) G a (shape v) with
      | some H => present8 rows q H ls nm | none => false) = true) :
    OB ⟨FR ls [] ns,stack,.breaking a v q⟩ (P ++ G) := by
  unfold Stable8.OB
  split at ok <;> try contradiction
  rename_i H wr
  simp only [decode,eff8t d0 P c gs0 ls nm ns r]
  exact ⟨P,G,H,rfl,rfl,top_write_sound P c d0 gs0 inputs dis _ _ G a _ H w (VN d0 P c gs0 nm ns r) wr,
    inv8.atPc q H ls nm ns (present8In rows q H ls nm ok) r⟩

theorem call8 (inputs : inputsOk P c d0 gs0) (dis : disjointGrants gs0)
    (ls : List LJ) (Ss k K fn args G nm ns) (w : wfl d0 (ls.map Prod.fst)) (r : Rel nm ns)
    (ctx : Ctx ls nm Ss k K) (vs : VS d0 Ss)
    (ev : eval5 g d0 (ls.map Prod.fst) (Ss ++ [nl nm]) G (.call fn args) K = true) :
    OB ⟨FR ls Ss ns,stack,.compute (.call fn args) k⟩ (P ++ G) := by
  unfold Stable8.OB
  rw [eval5Call] at ev
  split at ev <;> try contradiction
  rename_i d entry atFn
  split at ev <;> try contradiction
  rename_i tr ret
  split at ev <;> try contradiction
  rename_i L gs plan
  rw [Bool.and_eq_true] at ev
  obtain ⟨ready,argsOk⟩ := ev
  have v := VS_names d0 Ss _ vs (VN d0 P c gs0 nm ns r)
  obtain ⟨res,lv,ent⟩ := nestedReserve5 P c d0 gs0 inputs dis _ _ d args L gs G w v plan ready
  have dg := reserveDisjoint _ _ _ _ _ _ _ _ res
  rw [call_reserve8 g d0 P c gs0 stack ls Ss ns k fn args d entry L gs atFn (by
    rw [eff8 d0 P c gs0 ls Ss nm ns r,reserve_same _ _ _ _ _ _ _ (eff_same IL CS _ Ss (nl nm))]
    exact res)]
  refine ⟨?_,inv8.gather ls Ss k K d entry tr L gs [] d.parameters args [] G nm ns w r ctx vs
    (List.mem_iff_getElem?.mpr ⟨fn,atFn⟩) ret rfl .nil lv dg ent argsOk⟩
  rw [eff8 d0 P c gs0 ls Ss nm ns r]
  exact pushed_inputs d0 P c gs0 inputs dis ls Ss d gs G nm ns w r vs ent ready dg

theorem ob_compute8 (inputs : inputsOk P c d0 gs0) (dis : disjointGrants gs0)
    (ls : List LJ) (Ss e k K G nm ns) (w : wfl d0 (ls.map Prod.fst)) (r : Rel nm ns)
    (ctx : Ctx ls nm Ss k K) (vs : VS d0 Ss)
    (ev : eval8 g d0 (ls.map Prod.fst) (nl nm) Ss G e K = true) :
    OB ⟨FR ls Ss ns,stack,.compute e k⟩ (P ++ G) := by
  unfold Stable8.OB
  cases e with
  | call fn args =>
    exact call8 g d0 rows P c gs0 stack give post exit inputs dis ls Ss k K fn args G nm ns w r ctx vs
      (by cases Ss <;> exact ev)
  | atom a =>
    have aux : ∃ t H, (match Ss with
      | [] => top_atom d0 (ls.map Prod.fst) (nl nm) G a
      | _ :: _ => atomIn5 d0 (ls.map Prod.fst) (Ss ++ [nl nm]) G a) = some (t,H) ∧ K t H = true := by
      cases Ss with
      | nil =>
        simp only [eval8] at ev
        split at ev <;> try contradiction
        exact ⟨_,_,by assumption,ev⟩
      | cons L Ss =>
        simp only [eval8,eval5Atom,atomK5,List.cons_append] at ev
        split at ev <;> try contradiction
        rename_i t H found
        exact ⟨t,H,found,ev⟩
    obtain ⟨t,H,found,ok⟩ := aux
    refine ⟨P,G,t,H,rfl,rfl,atom8 d0 P c gs0 inputs dis ls Ss G a t H nm ns w r vs found,?_⟩
    intro v sv _
    exact inv8.deliver ls Ss v k K H nm ns w r ctx vs (by rw [sv]; exact ok)

theorem ob_computeI (inputs : inputsOk P c d0 gs0) (dis : disjointGrants gs0)
    (ls : List LJ) (z k G nm ns) (w : wfl d0 (ls.map Prod.fst)) (r : Rel nm ns)
    (ix : idx8 d0 rows ls nm G k z = true) :
    OB ⟨FR ls [] ns,stack,.compute (.atom (.lit (.int z))) k⟩ (P ++ G) := by
  unfold Stable8.OB
  refine ⟨P,G,intTy,G,rfl,rfl,atom8 d0 P c gs0 inputs dis ls [] G (.lit (.int z)) intTy G nm ns w r
    (by simp [VS]) rfl,?_⟩
  intro v _ eq
  change v = .int z at eq
  subst v
  exact inv8.deliverI ls z k G nm ns w r ix

theorem ob_deliverI (inputs : inputsOk P c d0 gs0) (dis : disjointGrants gs0)
    (ls : List LJ) (z k G nm ns) (w : wfl d0 (ls.map Prod.fst)) (r : Rel nm ns)
    (ix : idx8 d0 rows ls nm G k z = true) :
    OB ⟨FR ls [] ns,stack,.deliver (.int z) k⟩ (P ++ G) := by
  unfold Stable8.OB
  cases k <;> simp only [idx8,idxCheck,Bool.and_eq_true,decide_eq_true_eq,ite_true,ite_false,Bool.false_eq_true] at ix <;> try contradiction
  all_goals
    rename_i n p q
    obtain ⟨pos,ix⟩ := ix
    split at ix <;> try contradiction
    rename_i pair au
    obtain ⟨s,ch⟩ := pair
    simp only [Bool.and_eq_true] at ix
    obtain ⟨nc,ix⟩ := ix
    obtain ⟨via,auth⟩ := owner_sound P c d0 gs0 inputs dis _ _ _ p s ch w (VN d0 P c gs0 nm ns r) au nc
    split at ix <;> try contradiction
    rename_i x found
    simp only [decode,deliverStep,eff8t d0 P c gs0 ls nm ns r]
    simp only [borrow_intent] at auth
    simp only [show (FR ls [] ns).layoutOf = IL from rfl,auth,if_neg (show ¬ z < 0 by omega)]
    have base : get (P ++ G) (localPlace IL p) = some x := (Core1.getLocalBase (I := IL) (P := P) G p rfl).trans found
    first
    | exact ⟨x,base,inv8.select ls true n p z.toNat q (shape x) G nm ns w r ix⟩
    | exact ⟨x,base,inv8.select ls false n p z.toNat q (shape x) G nm ns w r ix⟩

theorem ob_select (ls : List LJ) (mutb : Bool) (n p z q t G nm ns)
    (w : wfl d0 (ls.map Prod.fst)) (r : Rel nm ns)
    (ok : selCheck d0 rows ls nm G mutb n p q z t = true) :
    OB ⟨FR ls [] ns,stack,if mutb then .selectingMut n p z q t else .selecting n p z q t⟩ (P ++ G) := by
  unfold Stable8.OB
  have dec : decode g ⟨FR ls [] ns,stack,if mutb then .selectingMut n p z q t else .selecting n p z q t⟩ =
      selectWith (if mutb then Job.watchMut else Job.watch) n p z q t (Control.mk (FR ls [] ns) stack) := by
    cases mutb <;> rfl
  rw [dec,selectWith]
  unfold selCheck at ok
  by_cases lt : z < (elements t).length
  · rw [if_pos lt]
    rw [if_pos lt] at ok
    split at ok <;> try contradiction
    rename_i fs atFs
    rw [atFs]
    refine inv8.jobs ls _ [] (.atPc q) false (fun n' H => present8 rows q H ls n') G nm ns w r (.atPc q) ?_
    cases mutb <;> exact ok
  · rw [if_neg lt]
    exact Nat.le_of_not_gt lt

open Core1 (selector Origins)
open Core2 (returnScope)

theorem view_back8 (inputs : inputsOk P c d0 gs0) (ls : List LJ) (nm : snm) (d : Definition)
    (gsym : List (Option GraphScope.Plan)) (G : Facts) (q : Nat) (m : mode) (t : Ty) (o : Origins)
    (n : Nat) (fs : path) (c' : Scope) (ret : d.returns = .view m t o)
    (cont : viewCont8 rows ls nm d gsym G q = true)
    (ent : ∀ x, some x ∈ gsym → entryOk d0 (ls.map Prod.fst) x) (sel : selector d.parameters m t o n fs)
    (scope : returnScope (rscope IL CS (ls.map Prod.fst)) (realG3 IL CS gsym) d.parameters m o n fs = some c') :
    ∃ sn chn fp, c' = rscope IL CS (.lChild m (sext sn fs) chn fp :: ls.map Prod.fst) ∧
      (((q,G),(.lChild m (sext sn fs) chn fp,[]) :: ls),nm) ∈ rows := by
  have allowed := (selectorBSpec _ _ _ _ _ _).mpr sel
  obtain ⟨mem,pm,input,src,atN,_,_,get⟩ := sel
  simp only [viewCont8,ret] at cont
  split at cont <;> try contradiction
  rename_i fp foot
  have here := List.all_eq_true.mp cont n mem
  simp only [atN] at here
  split at here <;> try contradiction
  rename_i mn sn chn eq gn
  cases eq
  have row := List.all_eq_true.mp here fs (pathsOfComplete _ _ _ get)
  simp only [allowed,Bool.not_true,Bool.false_or] at row
  refine ⟨sn,chn,fp,?_,present8In _ _ _ _ _ row⟩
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

theorem ob_computeV8 (inputs : inputsOk P c d0 gs0) (disjoint : disjointGrants gs0)
    (ls : List GraphJobs.LJ) (fn : Nat) (args : List Argument) (q : Nat) (G : Facts) (nm : snm) (ns : Live.Names) :
    wfl d0 (ls.map Prod.fst) → Rel nm ns → viewCall8 g d0 rows ls nm G fn args q = true →
    OB ⟨FR ls [] ns, stack, .compute (.call fn args) (.bindView q)⟩ (P ++ G) := by
  unfold Stable8.OB
  intro W rel V
  unfold viewCall8 at V
  split at V <;> try contradiction
  rename_i d entry Fn
  split at V <;> try contradiction
  rename_i m tv o Ret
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
  rw [call_reserve8 g d0 P c gs0 stack ls [] ns (.bindView q) fn args d entry L gsym Fn (by
    rw [eff8t d0 P c gs0 ls nm ns rel]; exact R),eff8t d0 P c gs0 ls nm ns rel]
  exact ⟨nestedInputs5 P c d0 gs0 inputs disjoint (ls.map Prod.fst) [nl nm] d gsym G W Vs Ent ready Dg,
    inv8.gatherView ls d entry m tv o L gsym [] d.parameters args [] q G nm ns
      W rel (List.mem_iff_getElem?.mpr ⟨fn, Fn⟩) Ret validOrigin rfl .nil Lv Dg Ent argsOk⟩

theorem ob_unwind8
    (retH : ∀ v G X ns, give (shape v) G = true → Effects.checks post
      (route g disj exit X (returnStep (FR [] [] ns) stack (.ret v)) (P ++ G))
      (returnStep (FR [] [] ns) stack (.ret v)) (P ++ G))
    (viewH : ∀ n fs (G : Facts) X ns, viewOk d0 n fs = true → Effects.checks post
      (route g disj exit X (returnStep (FR [] [] ns) stack (.viewResult n fs)) (P ++ G))
      (returnStep (FR [] [] ns) stack (.viewResult n fs)) (P ++ G))
    (ls : List LJ) (why : Exit) (locks : loans) (G : Facts) (nm : snm) (ns : Live.Names) (w : wfl d0 (ls.map Prod.fst))
    (rel : Rel nm ns) (lk : isView (symWhy why) = false → locks = [])
    (ok : unw8 g d0 rows give ls nm G (symWhy why) = true) :
    OB ⟨FR ls [] ns,stack,.unwind why locks⟩ (P ++ G) := by
  unfold Stable8.OB
  cases ls with
  | nil =>
    rw [unwind_none8 g d0 P c gs0 stack ns why locks lk]
    cases why <;> simp only [symWhy,unw8] at ok <;> try contradiction
    · exact retH _ G J ns ok
    · exact viewH _ _ G J ns ok
  | cons pair r =>
    obtain ⟨l,js⟩ := pair
    cases js with
    | cons a rest =>
      rw [unwind_job8 g d0 P c gs0 stack ns l a rest r why locks]
      refine inv8.jobs ((l,rest) :: r) [a] locks (.unwind why locks) (isView (symWhy why))
        (fun names H => unw8 g d0 rows give ((l,rest) :: r) names H (symWhy why)) G nm ns w rel (.unwind why locks lk) ?_
      rw [unw8,jobs8_cons] at ok
      exact ok
    | nil =>
      rw [unwind_pop8 g d0 P c gs0 stack ns l r why locks]
      have tail := wfl_tail8 d0 l (r.map Prod.fst) w
      rw [unw8,jobs8] at ok
      cases why <;> cases l <;> try (rename_i b; cases b)
      all_goals simp only [symWhy,bnd] at ok ⊢
      all_goals first
        | exact inv8.atPc _ G r nm ns (present8In _ _ _ _ _ ok) rel
        | exact inv8.unwind r _ locks G nm ns tail rel lk ok
        | split at ok <;> try contradiction
      rename_i a q found
      rw [found]
      exact inv8.breaking r a _ q G nm ns tail rel ok

open CapturePrefix (shapeEqSpec)

theorem ob_deliver8 (inputs : inputsOk P c d0 gs0) (disjoint : disjointGrants gs0)
    (ls : List GraphJobs.LJ) (Ss : Layers) (v : Value) (k : Sink) (K : Kont) (G : Facts) (nm : snm) (ns : Live.Names)
    (w : wfl d0 (ls.map Prod.fst))
    (rel : Rel nm ns) (ctx : Ctx ls nm Ss k K) (vs : VS d0 Ss)
    (kv : K (shape v) G = true) :
    OB ⟨FR ls Ss ns, stack, .deliver v k⟩ (P ++ G) := by
  unfold Stable8.OB
  unfold Modular.obligation
  cases ctx with
  | top =>
    cases k <;> simp only [sink8] at kv <;> try contradiction
    case ignore q =>
      simp only [CallGraph.decode, CallGraph.deliverStep, route, Effects.checks]
      exact .atPc q G ls nm ns (present8In _ _ _ _ _ kv) rel
    case store a q =>
      split at kv <;> try contradiction
      rename_i H wr
      simp only [CallGraph.decode, CallGraph.deliverStep, route, Effects.checks]
      rw [eff8t d0 P c gs0 ls nm ns rel]
      exact ⟨P, G, H, rfl, rfl,
        top_write_sound P c d0 gs0 inputs disjoint _ _ G a (shape v) H w (VN d0 P c gs0 nm ns rel) wr,
        inv8.atPc q H ls nm ns (present8In _ _ _ _ _ kv) rel⟩
    case test y n =>
      simp only [argumentKont8, Bool.and_eq_true, shapeEqSpec] at kv
      obtain ⟨⟨shape, yes⟩, no⟩ := kv
      cases v with
      | int z =>
        simp only [CallGraph.decode, CallGraph.deliverStep, route, Effects.checks]
        split
        · exact .atPc n G ls nm ns (present8In _ _ _ _ _ no) rel
        · exact .atPc y G ls nm ns (present8In _ _ _ _ _ yes) rel
      | unit | record => cases shape
    case give =>
      simp only [CallGraph.decode, CallGraph.deliverStep, route, Effects.checks]
      exact inv8.unwind ls (.ret v) [] G nm ns w rel (by intro; rfl) kv
    case leave =>
      simp only [CallGraph.decode, CallGraph.deliverStep, route, Effects.checks]
      exact inv8.unwind ls (.brk v) [] G nm ns w rel (by intro; rfl) kv
  | argument Ss0 k0 K0 d entry tr L gsym done t ps args slots inner inF ret doneEq slotsEq lv dis ent =>
    simp only [CallGraph.decode, CallGraph.deliverStep, route, Effects.checks]
    simp only [argumentKont8, Bool.and_eq_true, shapeEqSpec] at kv
    obtain ⟨shape, argsOk⟩ := kv
    have vs0 : VS d0 Ss0 := (validApp d0 L Ss0.join).mp vs |>.2
    apply inv8.gather ls Ss0 k0 K0 d entry tr L gsym (done ++ [(.byTake, t)]) ps args
      (slots ++ [occupied v]) G nm ns w rel inner vs0 inF ret
    · simpa [List.append_assoc] using doneEq
    · rw [List.map_append, ← shape]
      exact Core1.relatedApp slotsEq (.cons (Core0.filled v) .nil)
    · exact lv
    · exact dis
    · exact ent
    · exact argsOk
  | argumentView d entry m tv o L gsym done t ps args slots q inF ret vo doneEq slotsEq lv dis ent =>
    simp only [CallGraph.decode, CallGraph.deliverStep, route, Effects.checks]
    simp only [argumentKont8, Bool.and_eq_true, shapeEqSpec] at kv
    obtain ⟨shape, argsOk⟩ := kv
    apply inv8.gatherView ls d entry m tv o L gsym (done ++ [(.byTake, t)]) ps args
      (slots ++ [occupied v]) q G nm ns w rel inF ret vo
    · simpa using doneEq
    · rw [List.map_append, ← shape]
      exact Core1.relatedApp slotsEq (.cons (Core0.filled v) .nil)
    · exact lv
    · exact dis
    · exact ent
    · exact argsOk

end Core0.GraphPrivate
