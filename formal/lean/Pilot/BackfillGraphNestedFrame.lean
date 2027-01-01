import Pilot.BackfillGraphNestedProofs

set_option autoImplicit false
namespace Core0.GraphNested
open Pilot.Memory Pilot.Ownership CallGraph Modular GraphCheck GraphForward
open Core1 (Grant Formals paramFact)
open Core2 (Definition Scope calleeLayout calleeScope inputsOk)
open GraphCall (sinkG)
open CapturePrefix (shapeEqSpec)

section Frame
variable (g : Program) (d0 : Definition) (rows : List Row) (P : Facts) (c : Scope)
  (gs0 : List (Option Grant)) (stack : List Saved) (give : Kont)

def I4 := calleeLayout P.length d0
def C4 := calleeScope c gs0
def frameL (Ss : Layers) : Activation :=
  ⟨I4 d0 P, scopeL (C4 c gs0) (layers (I4 d0 P) (C4 c gs0) Ss), [], Live.empty⟩
def finK (Ss : Layers) (d : Definition) (gsym : Symbols) (tr : Ty) (K : Kont) :=
  fun H => ready d0 Ss d gsym H && K tr H
def VS (Ss : Layers) := ∀ y ∈ Ss.join, valid d0 y = true

abbrev FR := frameL d0 P c gs0
abbrev I := I4 d0 P
abbrev C := C4 c gs0
abbrev SC (Ss : Layers) := scopeL (C4 c gs0) (layers (I4 d0 P) (C4 c gs0) Ss)

def argK (Ss : Layers) (t : Ty) (ps : Formals) (args : List Core2.Argument) (fin : Facts → Bool)
    (u : Ty) (G : Facts) : Bool :=
  shapeEq u t && argsWith (evalOk g d0 Ss) d0 Ss ps args G fin

inductive Ctx : Layers → Sink → Kont → Prop where
  | cTop (k) : Ctx [] k (sinkG give d0 rows k)
  | cArg (Ss k K d entry tr L gsym done t ps args slots) :
      Ctx Ss k K → (d,entry) ∈ g.functions → d.returns = .owned tr →
      done ++ (.byTake,t) :: ps = d.parameters → Matches (done.map paramFact) slots →
      (∀ y ∈ L, valid d0 y = true) → disjointGrants (realG (I4 d0 P) (C4 c gs0) gsym) →
      Ctx (L :: Ss) (.argument d entry ps args slots (realG (I4 d0 P) (C4 c gs0) gsym) (SC d0 P c gs0 Ss) k)
        (argK g d0 (L :: Ss) t ps args (finK d0 Ss d gsym tr K))

inductive Inv4 : Control → Facts → Prop where
  | qAt (pc G) : (pc,G) ∈ rows → Inv4 ⟨frameL d0 P c gs0 [], stack, .atPc pc⟩ (P ++ G)
  | qCompute (Ss e k K G) : Ctx g d0 rows P c gs0 give Ss k K → VS d0 Ss →
      evalOk g d0 Ss G e K = true → Inv4 ⟨frameL d0 P c gs0 Ss, stack, .compute e k⟩ (P ++ G)
  | qDeliver (Ss v k K G) : Ctx g d0 rows P c gs0 give Ss k K → VS d0 Ss →
      K (shape v) G = true → Inv4 ⟨frameL d0 P c gs0 Ss, stack, .deliver v k⟩ (P ++ G)
  | qReturn (v G) : give (shape v) G = true →
      Inv4 ⟨frameL d0 P c gs0 [], stack, .unwind (.ret v) []⟩ (P ++ G)
  | qGather (Ss k K d entry tr L gsym done ps args slots G) :
      Ctx g d0 rows P c gs0 give Ss k K → VS d0 Ss → (d,entry) ∈ g.functions → d.returns = .owned tr →
      done ++ ps = d.parameters → Matches (done.map paramFact) slots →
      (∀ y ∈ L, valid d0 y = true) → disjointGrants (realG (I4 d0 P) (C4 c gs0) gsym) →
      argsWith (evalOk g d0 (L :: Ss)) d0 (L :: Ss) ps args G (finK d0 Ss d gsym tr K) = true →
      Inv4 ⟨frameL d0 P c gs0 (L :: Ss), stack,
        .gather d entry ps args slots (realG (I4 d0 P) (C4 c gs0) gsym) (SC d0 P c gs0 Ss) k⟩ (P ++ G)

abbrev J := Inv4 g d0 rows P c gs0 stack give

def settled : Sink → Prop
  | .ignore _ | .store _ _ | .test _ _ | .give | .argument .. => True
  | _ => False

theorem ctxSettled (Ss : Layers) (k : Sink) (K : Kont) (t : Ty) (G : Facts)
    (ctx : Ctx g d0 rows P c gs0 give Ss k K) (kt : K t G = true) : settled k := by
  cases ctx with
  | cTop k => cases k <;> simp only [sinkG,sinkOk] at kt <;> first | contradiction | trivial
  | cArg => trivial

set_option maxHeartbeats 1800000 in
theorem frame4Stable (post : Spec) (exit : Pred) (inputs : inputsOk P c d0 gs0)
    (dis : disjointGrants gs0) (nodes : rows.all (node4Ok g d0 rows give) = true)
    (retH : ∀ v G X, give (shape v) G = true → Effects.checks post
      (route g disj exit X (returnStep (frameL d0 P c gs0 []) stack (.ret v)) (P ++ G))
      (returnStep (frameL d0 P c gs0 []) stack (.ret v)) (P ++ G)) :
    stable g disj post exit (Inv4 g d0 rows P c gs0 stack give) := by
  intro k F inv
  unfold obligation
  cases inv with
  | qAt pc G mem =>
    have node := List.all_eq_true.mp nodes _ mem
    simp only [node4Ok] at node
    split at node <;> try contradiction
    rename_i e dst code
    obtain ⟨pub,ev⟩ := Bool.and_eq_true _ _ |>.mp node
    simp only [decode,code,dispatchNode,nodeStep,pub,if_true,route,Effects.checks]
    exact .qCompute [] e dst _ G (.cTop dst) (by simp [VS]) ev
  | qCompute Ss e k K G ctx vs ev =>
    cases e with
    | atom a =>
      rw [evalAtom,atomK] at ev
      split at ev <;> try contradiction
      rename_i t H h
      refine ⟨P,G,t,H,rfl,rfl,nestedAtom P c d0 gs0 inputs Ss G a t H vs h,?_⟩
      intro v sh _
      exact Inv4.qDeliver Ss v k K H ctx vs (by rw [sh]; exact ev)
    | call fn args =>
      rw [evalCall] at ev
      split at ev <;> try contradiction
      rename_i d pc atFn
      split at ev <;> try contradiction
      rename_i tr ret
      split at ev <;> try contradiction
      rename_i L gs plan
      rw [Bool.and_eq_true] at ev
      obtain ⟨r,lv⟩ := nestedReserve P c d0 gs0 inputs dis Ss d args L gs G vs plan ev.1
      change Core2.reserve (frameL d0 P c gs0 Ss).layoutOf (effective (frameL d0 P c gs0 Ss))
        true [] d.parameters args = some (realL (I4 d0 P) (C4 c gs0) L,realG (I4 d0 P) (C4 c gs0) gs) at r
      have dg := reserveDisjoint _ _ _ _ _ _ _ _ r
      simp only [decode,computeStep,atFn]
      rw [r]
      exact ⟨nestedInputs P c d0 gs0 inputs dis Ss d gs G vs ev.1 dg,
        Inv4.qGather Ss k K d pc tr L gs [] d.parameters args [] G ctx vs
          (List.mem_iff_getElem?.mpr ⟨fn,atFn⟩) ret rfl .nil lv dg ev.2⟩
  | qDeliver Ss v k K G ctx vs kv =>
    cases ctx with
    | cTop k =>
      cases k <;> simp only [sinkG,sinkOk] at kv <;> try contradiction
      case ignore q => exact Inv4.qAt q G (presentIn _ _ _ kv)
      case store a q =>
        split at kv <;> try contradiction
        rename_i H w
        exact ⟨P,G,H,rfl,rfl,symWriteSound P c d0 gs0 G a _ H inputs w,Inv4.qAt q H (presentIn _ _ _ kv)⟩
      case test y n =>
        simp only [Bool.and_eq_true,shapeEqSpec] at kv
        obtain ⟨⟨sh,yes⟩,no⟩ := kv
        cases v with
        | int z =>
          apply Inv4.qAt _ G
          split
          · exact presentIn _ _ _ no
          · exact presentIn _ _ _ yes
        | unit | record => cases sh
      case give => exact Inv4.qReturn v G kv
    | cArg Ss k K d pc tr L gs done t ps args slots ctx mem ret completed rel lv dg =>
      simp only [argK,Bool.and_eq_true,shapeEqSpec] at kv
      refine Inv4.qGather Ss k K d pc tr L gs (done ++ [(.byTake,t)]) ps args (slots ++ [occupied v]) G
        ctx ((validApp d0 L Ss.join).mp vs).2 mem ret (by simpa using completed) ?_ lv dg kv.2
      rw [List.map_append,← kv.1]
      exact Core1.relatedApp rel (.cons (Core0.filled v) .nil)
  | qReturn v G gv => exact retH v G _ gv
  | qGather Ss k K d pc tr L gs done ps args slots G ctx vs mem ret completed rel lv dg gat =>
    change Effects.checks _ (route _ _ _ _ (gatherStep (frameL d0 P c gs0 (L :: Ss)) stack d pc ps args slots
      (realG (I4 d0 P) (C4 c gs0) gs) (SC d0 P c gs0 Ss) k) _) (gatherStep (frameL d0 P c gs0 (L :: Ss))
      stack d pc ps args slots (realG (I4 d0 P) (C4 c gs0) gs) (SC d0 P c gs0 Ss) k) (P ++ G)
    cases ps with
    | nil =>
      cases args <;> try contradiction
      change (ready d0 Ss d gs G && K tr G) = true at gat
      rw [Bool.and_eq_true] at gat
      rw [List.append_nil] at completed
      subst done
      have ok := nestedInputs P c d0 gs0 inputs dis Ss d gs G vs gat.1 dg
      let saved : Saved := ⟨frameL d0 P c gs0 Ss,d,realG (I4 d0 P) (C4 c gs0) gs,k⟩
      have back : sub (ResultAt (P ++ G) saved stack) (Inv4 g d0 rows P c gs0 stack give) := by
        intro _ _ res
        cases res with
        | byValue t v sig sh =>
          change d.returns = .owned t at sig
          rw [ret] at sig
          cases sig
          exact .qDeliver Ss v k K G ctx vs (by rw [sh]; exact gat.2)
        | byView _ _ _ _ _ _ _ sig | byScoped _ _ _ _ _ _ _ _ _ sig => simp [saved,ret] at sig
      have valid : Core1.validOrigin d.parameters d.returns := by rw [ret]; trivial
      have comp : compatible (P ++ G) saved := by simp [compatible,saved,ret]
      have kind := ctxSettled g d0 rows P c gs0 give Ss k K tr G ctx gat.2
      cases k <;> try contradiction
      all_goals
        simp only [gatherStep,ret]
        exact ⟨ok,valid,rel,pc,saved,stack,mem,dg,ok,rfl,rfl,rfl,rfl,comp,back⟩
    | cons pt ps =>
      obtain ⟨pm,t⟩ := pt
      cases args with
      | nil => cases pm <;> contradiction
      | cons a args =>
        cases pm with
        | byBorrow =>
          cases a <;> try contradiction
          refine Inv4.qGather Ss k K d pc tr L gs (done ++ [(.byBorrow,t)]) ps args (slots ++ [emptyCells t]) G
            ctx vs mem ret (by simpa using completed) ?_ lv dg gat
          rw [List.map_append]
          exact Core1.relatedApp rel (.cons (Core0.blank t) .nil)
        | byMut =>
          cases a <;> try contradiction
          refine Inv4.qGather Ss k K d pc tr L gs (done ++ [(.byMut,t)]) ps args (slots ++ [emptyCells t]) G
            ctx vs mem ret (by simpa using completed) ?_ lv dg gat
          rw [List.map_append]
          exact Core1.relatedApp rel (.cons (Core0.blank t) .nil)
        | byTake =>
          have vl : VS d0 (L :: Ss) := (validApp d0 L Ss.join).mpr ⟨lv,vs⟩
          have arg := Ctx.cArg Ss k K d pc tr L gs done t ps args slots ctx mem ret completed rel lv dg
          cases a with
          | lend => contradiction
          | takeMove q =>
            refine Inv4.qCompute (L :: Ss) (.atom (.move q)) _ _ G arg vl ?_
            rw [evalAtom]; exact gat
          | takeLiteral v =>
            refine Inv4.qCompute (L :: Ss) (.atom (.lit v)) _ _ G arg vl ?_
            rw [evalAtom]; exact gat
          | takeExpr e => exact Inv4.qCompute (L :: Ss) e _ _ G arg vl gat
end Frame
end Core0.GraphNested
