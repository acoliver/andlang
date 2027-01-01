import Pilot.BackfillGraphViewProofs

set_option autoImplicit false
namespace Core0.GraphView
open Pilot.Memory Pilot.Ownership CallGraph Modular GraphCheck GraphForward GraphScope GraphRegion
open GraphNested (Layers Kont VS settled validApp)
open Core1 (Grant paramFact)
open Core2 (Argument Definition Scope inputsOk)
open CapturePrefix (shapeEqSpec)

namespace Frame6
abbrev FR (d0 : Definition) (P : Facts) (c : Scope) (gs0 : List (Option Grant)) :=
  frame5 d0 P c gs0
abbrev I (d0 : Definition) (P : Facts) := I5 d0 P
abbrev C (c : Scope) (gs0 : List (Option Grant)) := C5 c gs0
end Frame6

section Frame
variable (g : Program) (d0 : Definition) (rows : List Row5) (P : Facts) (c : Scope)
  (gs0 : List (Option Grant)) (stack : List Saved) (give : Kont)

local notation "IL" => I5 d0 P
local notation "CS" => C5 c gs0

inductive Ctx6 (ls : List Level) : Layers → Sink → Kont → Prop where
  | cTop6 (k) : Ctx6 ls [] k (sink5 give d0 rows ls k)
  | cArg6 (Ss k K d entry tr L gsym done t ps args slots) :
      Ctx6 ls Ss k K → (d,entry) ∈ g.functions → d.returns = .owned tr →
      done ++ (.byTake,t) :: ps = d.parameters → Matches (done.map paramFact) slots →
      (∀ y ∈ L, valid d0 y = true) → disjointGrants (realG3 IL CS gsym) →
      (∀ x, some x ∈ gsym → entryOk d0 ls x) →
      Ctx6 ls (L :: Ss) (.argument d entry ps args slots (realG3 IL CS gsym) (cur IL CS ls Ss) k)
        (argK5 g d0 ls (L :: Ss) t ps args (finK5 d0 ls Ss d gsym tr K))

  | cArgV6 (d entry m tv o L gsym done t ps args slots q) :
      (d,entry) ∈ g.functions → d.returns = .view m tv o → validOriginB d.parameters d.returns = true →
      done ++ (.byTake,t) :: ps = d.parameters → Matches (done.map paramFact) slots →
      (∀ y ∈ L, valid d0 y = true) → disjointGrants (realG3 IL CS gsym) →
      (∀ x, some x ∈ gsym → entryOk d0 ls x) →
      Ctx6 ls [L] (.argument d entry ps args slots (realG3 IL CS gsym) (cur IL CS ls []) (.bindView q))
        (argK5 g d0 ls [L] t ps args (finV d0 rows ls d gsym q))

local notation "FR" => frame5 d0 P c gs0
inductive Inv6 : Control → Facts → Prop where
  | sAt (pc G ls) : ((pc,G),ls) ∈ rows → Inv6 ⟨FR ls [],stack,.atPc pc⟩ (P ++ G)
  | sCompute (ls Ss e k K G) : wfl d0 ls → Ctx6 g d0 rows P c gs0 give ls Ss k K → VS d0 Ss →
      eval5 g d0 ls Ss G e K = true → Inv6 ⟨FR ls Ss,stack,.compute e k⟩ (P ++ G)
  | sComputeV (ls fn args q G) : wfl d0 ls → viewCall g d0 rows ls G fn args q = true →
      Inv6 ⟨FR ls [],stack,.compute (.call fn args) (.bindView q)⟩ (P ++ G)
  | sDeliver (ls Ss v k K G) : wfl d0 ls → Ctx6 g d0 rows P c gs0 give ls Ss k K → VS d0 Ss →
      K (shape v) G = true → Inv6 ⟨FR ls Ss,stack,.deliver v k⟩ (P ++ G)
  | sReturn (ls v G) : give (shape v) G = true → Inv6 ⟨FR ls [],stack,.unwind (.ret v) []⟩ (P ++ G)
  | sView (ls n fs L G) : viewOk d0 n fs = true →
      Inv6 ⟨FR ls [],stack,.unwind (.viewResult n fs) L⟩ (P ++ G)
  | sFall (ls l q G) : ((q,G),ls) ∈ rows → Inv6 ⟨FR (l :: ls) [],stack,.unwind (.fall q) []⟩ (P ++ G)

  | sGather (ls Ss k K d entry tr L gsym done ps args slots G) :
      wfl d0 ls → Ctx6 g d0 rows P c gs0 give ls Ss k K → VS d0 Ss →
      (d,entry) ∈ g.functions → d.returns = .owned tr → done ++ ps = d.parameters →
      Matches (done.map paramFact) slots → (∀ y ∈ L, valid d0 y = true) →
      disjointGrants (realG3 IL CS gsym) → (∀ x, some x ∈ gsym → entryOk d0 ls x) →
      args5 (eval5 g d0 ls (L :: Ss)) d0 ls (L :: Ss) ps args G (finK5 d0 ls Ss d gsym tr K) = true →
      Inv6 ⟨FR ls (L :: Ss),stack,.gather d entry ps args slots (realG3 IL CS gsym) (cur IL CS ls Ss) k⟩ (P ++ G)

  | sGatherV (ls d entry m tv o L gsym done ps args slots q G) :
      wfl d0 ls → (d,entry) ∈ g.functions → d.returns = .view m tv o →
      validOriginB d.parameters d.returns = true → done ++ ps = d.parameters →
      Matches (done.map paramFact) slots → (∀ y ∈ L, valid d0 y = true) →
      disjointGrants (realG3 IL CS gsym) → (∀ x, some x ∈ gsym → entryOk d0 ls x) →
      args5 (eval5 g d0 ls [L]) d0 ls [L] ps args G (finV d0 rows ls d gsym q) = true →
      Inv6 ⟨FR ls [L],stack,.gather d entry ps args slots (realG3 IL CS gsym) (cur IL CS ls []) (.bindView q)⟩ (P ++ G)

theorem ctx6Settled (ls : List Level) (Ss : Layers) (k : Sink) (K : Kont) (t : Ty) (G : Facts)
    (ctx : Ctx6 g d0 rows P c gs0 give ls Ss k K) (kt : K t G = true) : settled k := by
  cases ctx with
  | cTop6 k => cases k <;> simp only [sink5] at kt <;> first | contradiction | trivial
  | cArg6 | cArgV6 => trivial

theorem callReserve (ls : List Level) (Ss : Layers) (k : Sink) (fn : Nat) (args : List Argument)
    (d : Definition) (entry : Nat) (L : List (mode × Source)) (gsym : List (Option Plan))
    (atFn : g.functions[fn]? = some (d,entry))
    (r : Core2.reserve IL (cur IL CS ls Ss) true [] d.parameters args = some (realL IL CS L,realG3 IL CS gsym)) :
    decode g ⟨FR ls Ss,stack,.compute (.call fn args) k⟩ =
      .reserve (cur IL CS ls Ss) d (realG3 IL CS gsym)
        ⟨rescope (FR ls Ss) (Core2.protect (cur IL CS ls Ss) (realL IL CS L)),stack,
          .gather d entry d.parameters args [] (realG3 IL CS gsym) (cur IL CS ls Ss) k⟩ := by
  change Core2.reserve (FR ls Ss).layoutOf (effective (FR ls Ss)) true [] d.parameters args =
    some (realL IL CS L,realG3 IL CS gsym) at r
  simp only [decode,computeStep,atFn,r]
  rfl

set_option maxHeartbeats 2000000 in
theorem frame6Stable (post : Spec) (exit : Pred) (inputs : inputsOk P c d0 gs0)
    (dis : disjointGrants gs0) (nodes : rows.all (node6Ok g d0 rows give) = true)
    (retH : ∀ v G X, give (shape v) G = true → Effects.checks post
      (route g disj exit X (returnStep (FR [] []) stack (.ret v)) (P ++ G))
      (returnStep (FR [] []) stack (.ret v)) (P ++ G))
    (viewH : ∀ n fs (G : Facts) X, viewOk d0 n fs = true → Effects.checks post
      (route g disj exit X (returnStep (FR [] []) stack (.viewResult n fs)) (P ++ G))
      (returnStep (FR [] []) stack (.viewResult n fs)) (P ++ G))
    (lockH : ∀ ls n fs, viewOk d0 n fs = true → ∃ L, nodeStep (FR ls []) stack (.returnView n fs) =
      .next ⟨FR ls [],stack,.unwind (.viewResult n fs) L⟩) :
    stable g disj post exit (Inv6 g d0 rows P c gs0 stack give) := by
  intro k F inv
  unfold obligation
  cases inv with
  | sAt pc G ls mem =>
    have node := List.all_eq_true.mp nodes _ mem
    rw [node6Ok,Bool.and_eq_true] at node
    obtain ⟨wf,node⟩ := node
    have w := wflbSpec _ _ wf
    split at node <;> try contradiction
    · rename_i e dst code
      split at node
      · rename_i q
        cases e with
        | atom => contradiction
        | call fn args =>
          simp only [decode,code,dispatchNode,nodeStep,publicSink,if_true,route,Effects.checks]
          exact .sComputeV ls fn args q G w node
      rw [Bool.and_eq_true] at node
      simp only [decode,code,dispatchNode,nodeStep,node.1,if_true,route,Effects.checks]
      exact .sCompute ls [] e dst _ G w (.cTop6 dst) (by simp [VS]) node.2
    · rename_i q code
      simp only [decode,code,dispatchNode,nodeStep,route,Effects.checks]
      exact .sAt q G (.lOpen .block :: ls) (present5In _ _ _ _ node)
    · rename_i m a q code
      split at node <;> try contradiction
      rename_i s ch auth
      rw [Bool.and_eq_true] at node
      obtain ⟨real,v,_⟩ := sauthSound P c d0 gs0 inputs dis ls m a s ch w auth
      change Core2.authorize (FR ls []).layoutOf (effective (FR ls [])) (borrow_intent m) a =
        some (rplace IL CS s,rviaChain CS ch) at real
      simp only [decode,code,dispatchNode,nodeStep,real,route,Effects.checks]
      exact ⟨srcReadySound P c d0 gs0 inputs G m s v node.1,
        Inv6.sAt q G (.lChild m s ch [(m,s)] :: ls) (present5In _ _ _ _ node.2)⟩
    · rename_i q code
      cases ls with
      | nil => contradiction
      | cons l tail =>
        cases l <;> try contradiction
        simp only [decode,code,dispatchNode,nodeStep,endChild5,route,Effects.checks]
        exact .sAt q G (.lHidden :: tail) (present5In _ _ _ _ node)
    · rename_i q code
      cases ls with
      | nil => contradiction
      | cons l tail =>
        simp only [decode,code,dispatchNode,nodeStep,route,Effects.checks]
        exact .sFall tail l q G (present5In _ _ _ _ node)
    · rename_i n fs code
      obtain ⟨L,step⟩ := lockH ls n fs node
      simp only [decode,code,dispatchNode,step,route,Effects.checks]
      exact Inv6.sView ls n fs L G node
  | sCompute ls Ss e k K G w ctx vs ev =>
    cases e with
    | atom a =>
      rw [eval5Atom,atomK5] at ev
      split at ev <;> try contradiction
      rename_i t H h
      refine ⟨P,G,t,H,rfl,rfl,nestedAtom5 P c d0 gs0 inputs dis ls Ss G a t H w vs h,?_⟩
      intro v sh _
      exact Inv6.sDeliver ls Ss v k K H w ctx vs (by rw [sh]; exact ev)
    | call fn args =>
      rw [eval5Call] at ev
      split at ev <;> try contradiction
      rename_i d pc atFn
      split at ev <;> try contradiction
      rename_i tr ret
      split at ev <;> try contradiction
      rename_i L gs plan
      rw [Bool.and_eq_true] at ev
      obtain ⟨r,lv,ent⟩ := nestedReserve5 P c d0 gs0 inputs dis ls Ss d args L gs G w vs plan ev.1
      have dg := reserveDisjoint _ _ _ _ _ _ _ _ r
      rw [callReserve g d0 P c gs0 stack ls Ss k fn args d pc L gs atFn r]
      exact ⟨nestedInputs5 P c d0 gs0 inputs dis ls Ss d gs G w vs ent ev.1 dg,
        Inv6.sGather ls Ss k K d pc tr L gs [] d.parameters args [] G w ctx vs
          (List.mem_iff_getElem?.mpr ⟨fn,atFn⟩) ret rfl .nil lv dg ent ev.2⟩
  | sComputeV ls fn args q G w ev =>
    unfold viewCall at ev
    split at ev <;> try contradiction
    rename_i d pc atFn
    split at ev <;> try contradiction
    rename_i m tv o ret
    rw [Bool.and_eq_true] at ev
    obtain ⟨vo,ev⟩ := ev
    split at ev <;> try contradiction
    rename_i L gs plan
    rw [Bool.and_eq_true] at ev
    have vs : VS d0 [] := by simp [VS]
    obtain ⟨r,lv,ent⟩ := nestedReserve5 P c d0 gs0 inputs dis ls [] d args L gs G w vs plan ev.1
    have dg := reserveDisjoint _ _ _ _ _ _ _ _ r
    rw [callReserve g d0 P c gs0 stack ls [] (.bindView q) fn args d pc L gs atFn r]
    exact ⟨nestedInputs5 P c d0 gs0 inputs dis ls [] d gs G w vs ent ev.1 dg,
      Inv6.sGatherV ls d pc m tv o L gs [] d.parameters args [] q G w
        (List.mem_iff_getElem?.mpr ⟨fn,atFn⟩) ret vo rfl .nil lv dg ent ev.2⟩
  | sDeliver ls Ss v k K G w ctx vs kv =>
    cases ctx with
    | cTop6 k =>
      cases k <;> simp only [sink5] at kv <;> try contradiction
      case ignore q => exact Inv6.sAt q G ls (present5In _ _ _ _ kv)
      case store a q =>
        split at kv <;> try contradiction
        rename_i H wr
        exact ⟨P,G,H,rfl,rfl,symWrite3Sound P c d0 gs0 inputs dis ls G a _ H w wr,
          Inv6.sAt q H ls (present5In _ _ _ _ kv)⟩
      case test y n =>
        simp only [Bool.and_eq_true,shapeEqSpec] at kv
        obtain ⟨⟨sh,yes⟩,no⟩ := kv
        cases v with
        | int z =>
          apply Inv6.sAt _ G ls
          split
          · exact present5In _ _ _ _ no
          · exact present5In _ _ _ _ yes
        | unit | record => cases sh
      case give => exact Inv6.sReturn ls v G kv
    | cArg6 Ss k K d pc tr L gs done t ps args slots ctx mem ret completed rel lv dg ent =>
      simp only [argK5,Bool.and_eq_true,shapeEqSpec] at kv
      refine Inv6.sGather ls Ss k K d pc tr L gs (done ++ [(.byTake,t)]) ps args (slots ++ [occupied v]) G
        w ctx ((validApp d0 L Ss.join).mp vs).2 mem ret (by simpa [List.append_assoc] using completed) ?_ lv dg ent kv.2
      rw [List.map_append,← kv.1]
      exact Core1.relatedApp rel (.cons (Core0.filled v) .nil)
    | cArgV6 d pc m tv o L gs done t ps args slots q mem ret vo completed rel lv dg ent =>
      simp only [argK5,Bool.and_eq_true,shapeEqSpec] at kv
      refine Inv6.sGatherV ls d pc m tv o L gs (done ++ [(.byTake,t)]) ps args (slots ++ [occupied v]) q G
        w mem ret vo (by simpa using completed) ?_ lv dg ent kv.2
      rw [List.map_append,← kv.1]
      exact Core1.relatedApp rel (.cons (Core0.filled v) .nil)
  | sReturn ls v G gv =>
    cases ls with
    | nil => exact retH v G _ gv
    | cons l tail => cases l <;> exact Inv6.sReturn tail v G gv
  | sView ls n fs L G ok =>
    cases ls with
    | nil => exact viewH n fs G _ ok
    | cons l tail => cases l <;> exact Inv6.sView tail n fs L G ok
  | sFall ls l q G mem => cases l <;> exact Inv6.sAt q G ls mem
  | sGather ls Ss k K d pc tr L gs done ps args slots G w ctx vs mem ret completed rel lv dg ent gat =>
    simp only [decode]
    cases ps with
    | nil =>
      cases args <;> try contradiction
      change (ready5 d0 ls Ss d gs G && K tr G) = true at gat
      rw [Bool.and_eq_true] at gat
      rw [List.append_nil] at completed
      subst done
      have ok := nestedInputs5 P c d0 gs0 inputs dis ls Ss d gs G w vs ent gat.1 dg
      let saved : Saved := ⟨FR ls Ss,d,realG3 IL CS gs,k⟩
      have back : sub (ResultAt (P ++ G) saved stack) (Inv6 g d0 rows P c gs0 stack give) := by
        intro _ _ res
        cases res with
        | byValue t v sig sh =>
          change d.returns = .owned t at sig
          rw [ret] at sig
          cases sig
          exact .sDeliver ls Ss v k K G w ctx vs (by rw [sh]; exact gat.2)
        | byView _ _ _ _ _ _ _ sig | byScoped _ _ _ _ _ _ _ _ _ sig => simp [saved,ret] at sig
      have valid : Core1.validOrigin d.parameters d.returns := by rw [ret]; trivial
      have comp : compatible (P ++ G) saved := by simp [compatible,saved,ret]
      have kind := ctx6Settled g d0 rows P c gs0 give ls Ss k K tr G ctx gat.2
      cases k <;> try contradiction
      all_goals
        simp only [gatherStep,ret,guarded5]
        exact ⟨ok,valid,rel,pc,saved,stack,mem,dg,ok,rfl,rfl,rfl,rfl,comp,back⟩
    | cons pt ps =>
      obtain ⟨pm,t⟩ := pt
      cases args with
      | nil => cases pm <;> contradiction
      | cons a args =>
        cases pm with
        | byBorrow =>
          cases a <;> try contradiction
          refine Inv6.sGather ls Ss k K d pc tr L gs (done ++ [(.byBorrow,t)]) ps args (slots ++ [emptyCells t]) G
            w ctx vs mem ret (by simpa using completed) ?_ lv dg ent gat
          rw [List.map_append]
          exact Core1.relatedApp rel (.cons (Core0.blank t) .nil)
        | byMut =>
          cases a <;> try contradiction
          refine Inv6.sGather ls Ss k K d pc tr L gs (done ++ [(.byMut,t)]) ps args (slots ++ [emptyCells t]) G
            w ctx vs mem ret (by simpa using completed) ?_ lv dg ent gat
          rw [List.map_append]
          exact Core1.relatedApp rel (.cons (Core0.blank t) .nil)
        | byTake =>
          have vl : VS d0 (L :: Ss) := (validApp d0 L Ss.join).mpr ⟨lv,vs⟩
          have arg := Ctx6.cArg6 Ss k K d pc tr L gs done t ps args slots ctx mem ret completed rel lv dg ent
          cases a with
          | lend => contradiction
          | takeMove q =>
            refine Inv6.sCompute ls (L :: Ss) (.atom (.move q)) _ _ G w arg vl ?_
            rw [eval5Atom]; exact gat
          | takeLiteral v =>
            refine Inv6.sCompute ls (L :: Ss) (.atom (.lit v)) _ _ G w arg vl ?_
            rw [eval5Atom]; exact gat
          | takeExpr e => exact Inv6.sCompute ls (L :: Ss) e _ _ G w arg vl gat
  | sGatherV ls d pc m tv o L gs done ps args slots q G w mem ret vo completed rel lv dg ent gat =>
    simp only [decode]
    cases ps with
    | nil =>
      cases args <;> try contradiction
      change (ready5 d0 ls [] d gs G && viewCont rows ls d gs G q) = true at gat
      rw [Bool.and_eq_true] at gat
      rw [List.append_nil] at completed
      subst done
      have ok := nestedInputs5 P c d0 gs0 inputs dis ls [] d gs G w (by simp [VS]) ent gat.1 dg
      let saved : Saved := ⟨FR ls [],d,realG3 IL CS gs,.bindView q⟩
      -- The caller must resume for every legal selection, independent of the callee body.
      have back : sub (ResultAt (P ++ G) saved stack) (Inv6 g d0 rows P c gs0 stack give) := by
        intro _ _ res
        cases res with
        | byValue _ _ sig | byScoped _ _ _ _ _ _ _ _ _ sig => simp [saved,ret] at sig
        | byView m' t' o' n fs q' c' sig dst sel scope =>
          change d.returns = .view m' t' o' at sig
          rw [ret] at sig
          cases sig
          change Sink.bindView q = .bindView q' at dst
          cases dst
          obtain ⟨sn,chn,fp,rfl,row⟩ := viewBack P c d0 gs0 inputs rows ls d gs G q m tv o n fs c'
            ret gat.2 ent sel scope
          exact Inv6.sAt q G (.lChild m (sext sn fs) chn fp :: ls) row
      have comp : compatible (P ++ G) saved := by
        simp only [compatible,saved,ret]
        exact ⟨⟨q,rfl⟩,ok⟩
      simp only [gatherStep,ret,guarded5]
      exact ⟨ok,validOriginBSpec _ _ vo,rel,pc,saved,stack,mem,dg,ok,rfl,rfl,rfl,rfl,comp,back⟩
    | cons pt ps =>
      obtain ⟨pm,t⟩ := pt
      cases args with
      | nil => cases pm <;> contradiction
      | cons a args =>
        cases pm with
        | byBorrow =>
          cases a <;> try contradiction
          refine Inv6.sGatherV ls d pc m tv o L gs (done ++ [(.byBorrow,t)]) ps args (slots ++ [emptyCells t]) q G
            w mem ret vo (by simpa using completed) ?_ lv dg ent gat
          rw [List.map_append]
          exact Core1.relatedApp rel (.cons (Core0.blank t) .nil)
        | byMut =>
          cases a <;> try contradiction
          refine Inv6.sGatherV ls d pc m tv o L gs (done ++ [(.byMut,t)]) ps args (slots ++ [emptyCells t]) q G
            w mem ret vo (by simpa using completed) ?_ lv dg ent gat
          rw [List.map_append]
          exact Core1.relatedApp rel (.cons (Core0.blank t) .nil)
        | byTake =>
          have vl : VS d0 [L] := by simpa [VS] using lv
          have arg := Ctx6.cArgV6 (rows := rows) (give := give) d pc m tv o L gs done t ps args slots q
            mem ret vo completed rel lv dg ent
          cases a with
          | lend => contradiction
          | takeMove q =>
            refine Inv6.sCompute ls [L] (.atom (.move q)) _ _ G w arg vl ?_
            rw [eval5Atom]; exact gat
          | takeLiteral v =>
            refine Inv6.sCompute ls [L] (.atom (.lit v)) _ _ G w arg vl ?_
            rw [eval5Atom]; exact gat
          | takeExpr e => exact Inv6.sCompute ls [L] e _ _ G w arg vl gat
end Frame

namespace Stable6

abbrev J (g : Program) (d0 : Definition) (rows : List Row5) (P : Facts) (c : Scope)
    (gs0 : List (Option Grant)) (stack : List Saved) (give : Kont) :=
  Inv6 g d0 rows P c gs0 stack give
abbrev FR (d0 : Definition) (P : Facts) (c : Scope) (gs0 : List (Option Grant)) :=
  frame5 d0 P c gs0
abbrev I (d0 : Definition) (P : Facts) := I5 d0 P
abbrev C (c : Scope) (gs0 : List (Option Grant)) := C5 c gs0
abbrev CU (d0 : Definition) (P : Facts) (c : Scope) (gs0 : List (Option Grant))
    (ls : List Level) (Ss : Layers) := cur (I5 d0 P) (C5 c gs0) ls Ss
abbrev SAt' (g : Program) (d0 : Definition) (rows : List Row5) (P : Facts) (c : Scope)
    (gs0 : List (Option Grant)) (stack : List Saved) (give : Kont) :=
  @Inv6.sAt g d0 rows P c gs0 stack give
abbrev CArg' (g : Program) (d0 : Definition) (rows : List Row5) (P : Facts) (c : Scope)
    (gs0 : List (Option Grant)) (give : Kont) :=
  @Ctx6.cArg6 g d0 rows P c gs0 give

abbrev CArgV' (g : Program) (d0 : Definition) (rows : List Row5) (P : Facts) (c : Scope)
    (gs0 : List (Option Grant)) (give : Kont) :=
  @Ctx6.cArgV6 g d0 rows P c gs0 give

end Stable6
end Core0.GraphView
