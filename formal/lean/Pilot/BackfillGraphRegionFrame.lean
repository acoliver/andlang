import Pilot.BackfillGraphRegion

set_option autoImplicit false
namespace Core0.GraphRegion
open Pilot.Memory Pilot.Ownership CallGraph Modular GraphCheck GraphForward GraphScope
open GraphNested (Layers Kont VS settled validApp)
open Core1 (Grant Formals paramFact)
open Core2 (Argument Definition Scope calleeLayout calleeScope inputsOk)
open CapturePrefix (shapeEqSpec)

section Frame
variable (g : Program) (d0 : Definition) (rows : List Row5) (P : Facts) (c : Scope)
  (gs0 : List (Option Grant)) (stack : List Saved) (give : Kont)

def I5 := calleeLayout P.length d0
def C5 := calleeScope c gs0
local notation "IL" => I5 d0 P
local notation "CS" => C5 c gs0

def frame5 (ls : List Level) (Ss : Layers) : Activation :=
  ⟨IL,cur IL CS ls Ss,rregions IL CS ls,Live.empty⟩

def finK5 (ls : List Level) (Ss : Layers) (d : Definition) (gsym : List (Option Plan)) (tr : Ty) (K : Kont) :=
  fun H => ready5 d0 ls Ss d gsym H && K tr H
def argK5 (g : Program) (d0 : Definition) (ls : List Level) (Ss : Layers) (t : Ty)
    (ps : Formals) (args : List Argument) (fin : Facts → Bool) (u : Ty) (G : Facts) : Bool :=
  shapeEq u t && args5 (eval5 g d0 ls Ss) d0 ls Ss ps args G fin

inductive Ctx5 (ls : List Level) : Layers → Sink → Kont → Prop where
  | cTop5 (k) : Ctx5 ls [] k (sink5 give d0 rows ls k)
  | cArg5 (Ss k K d entry tr L gsym done t ps args slots) :
      Ctx5 ls Ss k K → (d,entry) ∈ g.functions → d.returns = .owned tr →
      done ++ (.byTake,t) :: ps = d.parameters → Matches (done.map paramFact) slots →
      (∀ y ∈ L, valid d0 y = true) → disjointGrants (realG3 IL CS gsym) →
      (∀ x, some x ∈ gsym → entryOk d0 ls x) →
      Ctx5 ls (L :: Ss) (.argument d entry ps args slots (realG3 IL CS gsym) (cur IL CS ls Ss) k)
        (argK5 g d0 ls (L :: Ss) t ps args (finK5 d0 ls Ss d gsym tr K))

local notation "FR" => frame5 d0 P c gs0
inductive Inv5 : Control → Facts → Prop where
  | rAt (pc G ls) : ((pc,G),ls) ∈ rows → Inv5 ⟨FR ls [],stack,.atPc pc⟩ (P ++ G)
  | rCompute (ls Ss e k K G) : wfl d0 ls → Ctx5 g d0 rows P c gs0 give ls Ss k K → VS d0 Ss →
      eval5 g d0 ls Ss G e K = true → Inv5 ⟨FR ls Ss,stack,.compute e k⟩ (P ++ G)
  | rDeliver (ls Ss v k K G) : wfl d0 ls → Ctx5 g d0 rows P c gs0 give ls Ss k K → VS d0 Ss →
      K (shape v) G = true → Inv5 ⟨FR ls Ss,stack,.deliver v k⟩ (P ++ G)
  | rReturn (ls v G) : give (shape v) G = true → Inv5 ⟨FR ls [],stack,.unwind (.ret v) []⟩ (P ++ G)
  | rFall (ls l q G) : ((q,G),ls) ∈ rows → Inv5 ⟨FR (l :: ls) [],stack,.unwind (.fall q) []⟩ (P ++ G)

  | rGather (ls Ss k K d entry tr L gsym done ps args slots G) :
      wfl d0 ls → Ctx5 g d0 rows P c gs0 give ls Ss k K → VS d0 Ss →
      (d,entry) ∈ g.functions → d.returns = .owned tr → done ++ ps = d.parameters →
      Matches (done.map paramFact) slots → (∀ y ∈ L, valid d0 y = true) →
      disjointGrants (realG3 IL CS gsym) → (∀ x, some x ∈ gsym → entryOk d0 ls x) →
      args5 (eval5 g d0 ls (L :: Ss)) d0 ls (L :: Ss) ps args G (finK5 d0 ls Ss d gsym tr K) = true →
      Inv5 ⟨FR ls (L :: Ss),stack,.gather d entry ps args slots (realG3 IL CS gsym) (cur IL CS ls Ss) k⟩ (P ++ G)

theorem eff5 (ls : List Level) (Ss : Layers) : effective (FR ls Ss) = cur IL CS ls Ss :=
  guardedEmpty _ _ _ _

theorem guarded5 (ls : List Level) (Ss : Layers) (Y : Scope) : guarded (FR ls Ss) Y = Y :=
  guardedEmpty _ _ _ _

theorem endChild5 (m : mode) (s : Source) (ch : Chain) (fp : List (mode × Source)) (r : List Level) :
    endChild (FR (.lChild m s ch fp :: r) []) = some (FR (.lHidden :: r) []) := by
  simp [endChild,frame5,cur,rregions,rscope,Core2.extend,Core1.extend,rescope]

theorem ctx5Settled (ls : List Level) (Ss : Layers) (k : Sink) (K : Kont) (t : Ty) (G : Facts)
    (ctx : Ctx5 g d0 rows P c gs0 give ls Ss k K) (kt : K t G = true) : settled k := by
  cases ctx with
  | cTop5 k => cases k <;> simp only [sink5] at kt <;> first | contradiction | trivial
  | cArg5 => trivial

set_option maxHeartbeats 2000000 in
theorem frame5Stable (post : Spec) (exit : Pred) (inputs : inputsOk P c d0 gs0)
    (dis : disjointGrants gs0) (nodes : rows.all (node5Ok g d0 rows give) = true)
    (retH : ∀ v G X, give (shape v) G = true → Effects.checks post
      (route g disj exit X (returnStep (FR [] []) stack (.ret v)) (P ++ G))
      (returnStep (FR [] []) stack (.ret v)) (P ++ G)) :
    stable g disj post exit (Inv5 g d0 rows P c gs0 stack give) := by
  intro k F inv
  unfold obligation
  cases inv with
  | rAt pc G ls mem =>
    have node := List.all_eq_true.mp nodes _ mem
    rw [node5Ok,Bool.and_eq_true] at node
    obtain ⟨wf,node⟩ := node
    have w := wflbSpec _ _ wf
    split at node <;> try contradiction
    · rename_i e dst code
      rw [Bool.and_eq_true] at node
      simp only [decode,code,dispatchNode,nodeStep,node.1,if_true,route,Effects.checks]
      exact .rCompute ls [] e dst _ G w (.cTop5 dst) (by simp [VS]) node.2
    · rename_i q code
      simp only [decode,code,dispatchNode,nodeStep,route,Effects.checks]
      exact .rAt q G (.lOpen .block :: ls) (present5In _ _ _ _ node)
    · rename_i m a q code
      split at node <;> try contradiction
      rename_i s ch auth
      rw [Bool.and_eq_true] at node
      obtain ⟨real,v,_⟩ := sauthSound P c d0 gs0 inputs dis ls m a s ch w auth
      change Core2.authorize (FR ls []).layoutOf (effective (FR ls [])) (borrow_intent m) a =
        some (rplace IL CS s,rviaChain CS ch) at real
      simp only [decode,code,dispatchNode,nodeStep,real,route,Effects.checks]
      exact ⟨srcReadySound P c d0 gs0 inputs G m s v node.1,
        Inv5.rAt q G (.lChild m s ch [(m,s)] :: ls) (present5In _ _ _ _ node.2)⟩
    · rename_i q code
      cases ls with
      | nil => contradiction
      | cons l tail =>
        cases l <;> try contradiction
        simp only [decode,code,dispatchNode,nodeStep,endChild5,route,Effects.checks]
        exact .rAt q G (.lHidden :: tail) (present5In _ _ _ _ node)
    · rename_i q code
      cases ls with
      | nil => contradiction
      | cons l tail =>
        simp only [decode,code,dispatchNode,nodeStep,route,Effects.checks]
        exact .rFall tail l q G (present5In _ _ _ _ node)
  | rCompute ls Ss e k K G w ctx vs ev =>
    cases e with
    | atom a =>
      rw [eval5Atom,atomK5] at ev
      split at ev <;> try contradiction
      rename_i t H h
      refine ⟨P,G,t,H,rfl,rfl,nestedAtom5 P c d0 gs0 inputs dis ls Ss G a t H w vs h,?_⟩
      intro v sh _
      exact Inv5.rDeliver ls Ss v k K H w ctx vs (by rw [sh]; exact ev)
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
      change Core2.reserve (FR ls Ss).layoutOf (effective (FR ls Ss)) true [] d.parameters args =
        some (realL IL CS L,realG3 IL CS gs) at r
      have dg := reserveDisjoint _ _ _ _ _ _ _ _ r
      simp only [decode,computeStep,atFn]
      rw [r]
      exact ⟨nestedInputs5 P c d0 gs0 inputs dis ls Ss d gs G w vs ent ev.1 dg,
        Inv5.rGather ls Ss k K d pc tr L gs [] d.parameters args [] G w ctx vs
          (List.mem_iff_getElem?.mpr ⟨fn,atFn⟩) ret rfl .nil lv dg ent ev.2⟩
  | rDeliver ls Ss v k K G w ctx vs kv =>
    cases ctx with
    | cTop5 k =>
      cases k <;> simp only [sink5] at kv <;> try contradiction
      case ignore q => exact Inv5.rAt q G ls (present5In _ _ _ _ kv)
      case store a q =>
        split at kv <;> try contradiction
        rename_i H wr
        exact ⟨P,G,H,rfl,rfl,symWrite3Sound P c d0 gs0 inputs dis ls G a _ H w wr,
          Inv5.rAt q H ls (present5In _ _ _ _ kv)⟩
      case test y n =>
        simp only [Bool.and_eq_true,shapeEqSpec] at kv
        obtain ⟨⟨sh,yes⟩,no⟩ := kv
        cases v with
        | int z =>
          apply Inv5.rAt _ G ls
          split
          · exact present5In _ _ _ _ no
          · exact present5In _ _ _ _ yes
        | unit | record => cases sh
      case give => exact Inv5.rReturn ls v G kv
    | cArg5 Ss k K d pc tr L gs done t ps args slots ctx mem ret completed rel lv dg ent =>
      simp only [argK5,Bool.and_eq_true,shapeEqSpec] at kv
      refine Inv5.rGather ls Ss k K d pc tr L gs (done ++ [(.byTake,t)]) ps args (slots ++ [occupied v]) G
        w ctx ((validApp d0 L Ss.join).mp vs).2 mem ret (by simpa [List.append_assoc] using completed) ?_ lv dg ent kv.2
      rw [List.map_append,← kv.1]
      exact Core1.relatedApp rel (.cons (Core0.filled v) .nil)
  | rReturn ls v G gv =>
    cases ls with
    | nil => exact retH v G _ gv
    | cons l tail => cases l <;> exact Inv5.rReturn tail v G gv
  | rFall ls l q G mem => cases l <;> exact Inv5.rAt q G ls mem
  | rGather ls Ss k K d pc tr L gs done ps args slots G w ctx vs mem ret completed rel lv dg ent gat =>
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
      have back : sub (ResultAt (P ++ G) saved stack) (Inv5 g d0 rows P c gs0 stack give) := by
        intro _ _ res
        cases res with
        | byValue t v sig sh =>
          change d.returns = .owned t at sig
          rw [ret] at sig
          cases sig
          exact .rDeliver ls Ss v k K G w ctx vs (by rw [sh]; exact gat.2)
        | byView _ _ _ _ _ _ _ sig | byScoped _ _ _ _ _ _ _ _ _ sig => simp [saved,ret] at sig
      have valid : Core1.validOrigin d.parameters d.returns := by rw [ret]; trivial
      have comp : compatible (P ++ G) saved := by simp [compatible,saved,ret]
      have kind := ctx5Settled g d0 rows P c gs0 give ls Ss k K tr G ctx gat.2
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
          refine Inv5.rGather ls Ss k K d pc tr L gs (done ++ [(.byBorrow,t)]) ps args (slots ++ [emptyCells t]) G
            w ctx vs mem ret (by simpa using completed) ?_ lv dg ent gat
          rw [List.map_append]
          exact Core1.relatedApp rel (.cons (Core0.blank t) .nil)
        | byMut =>
          cases a <;> try contradiction
          refine Inv5.rGather ls Ss k K d pc tr L gs (done ++ [(.byMut,t)]) ps args (slots ++ [emptyCells t]) G
            w ctx vs mem ret (by simpa using completed) ?_ lv dg ent gat
          rw [List.map_append]
          exact Core1.relatedApp rel (.cons (Core0.blank t) .nil)
        | byTake =>
          have vl : VS d0 (L :: Ss) := (validApp d0 L Ss.join).mpr ⟨lv,vs⟩
          have arg := Ctx5.cArg5 Ss k K d pc tr L gs done t ps args slots ctx mem ret completed rel lv dg ent
          cases a with
          | lend => contradiction
          | takeMove q =>
            refine Inv5.rCompute ls (L :: Ss) (.atom (.move q)) _ _ G w arg vl ?_
            rw [eval5Atom]; exact gat
          | takeLiteral v =>
            refine Inv5.rCompute ls (L :: Ss) (.atom (.lit v)) _ _ G w arg vl ?_
            rw [eval5Atom]; exact gat
          | takeExpr e => exact Inv5.rCompute ls (L :: Ss) e _ _ G w arg vl gat
end Frame

namespace Stable5

abbrev J (g : Program) (d0 : Definition) (rows : List Row5) (P : Facts) (c : Scope)
    (gs0 : List (Option Grant)) (stack : List Saved) (give : Kont) :=
  Inv5 g d0 rows P c gs0 stack give
abbrev FR (d0 : Definition) (P : Facts) (c : Scope) (gs0 : List (Option Grant)) :=
  frame5 d0 P c gs0
abbrev I (d0 : Definition) (P : Facts) := I5 d0 P
abbrev C (c : Scope) (gs0 : List (Option Grant)) := C5 c gs0
abbrev CU (d0 : Definition) (P : Facts) (c : Scope) (gs0 : List (Option Grant))
    (ls : List Level) (Ss : Layers) := cur (I5 d0 P) (C5 c gs0) ls Ss
abbrev RAt' (g : Program) (d0 : Definition) (rows : List Row5) (P : Facts) (c : Scope)
    (gs0 : List (Option Grant)) (stack : List Saved) (give : Kont) :=
  @Inv5.rAt g d0 rows P c gs0 stack give
abbrev CArg' (g : Program) (d0 : Definition) (rows : List Row5) (P : Facts) (c : Scope)
    (gs0 : List (Option Grant)) (give : Kont) :=
  @Ctx5.cArg5 g d0 rows P c gs0 give

end Stable5
end Core0.GraphRegion
