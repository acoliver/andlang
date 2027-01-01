import Pilot.BackfillGraphForwardCheck

set_option autoImplicit false

namespace Core0.GraphForward
open Pilot.Memory Pilot.Ownership CallGraph Modular GraphCheck
open Core1 (Grant Formals paramFact)
open Core2 (Definition Scope calleeLayout calleeScope protect inputsOk)
open GraphCall (sinkG sinkGPublic)
open CapturePrefix (shapeEqSpec)

section Frame
variable (g : Program) (d0 : Definition) (rows : List Row) (P : Facts) (c : Scope)
  (gs0 : List (Option Grant)) (stack : List Saved) (give : Ty → Facts → Bool)

def I3 := calleeLayout P.length d0
def C3 := calleeScope c gs0
def fr3 : Activation := ⟨I3 d0 P, C3 c gs0, [], Live.empty⟩
def hold3 (S : List (mode × Source)) : Activation :=
  ⟨I3 d0 P, protect (C3 c gs0) (realL (I3 d0 P) (C3 c gs0) S), [], Live.empty⟩
def final3 (d : Definition) (gsym : List (Option (mode × Source))) (k : Sink) (tr : Ty) :=
  fun G => aligned2 d0 G d.parameters gsym && sinkG give d0 rows k tr G

inductive Inv3 : Control → Facts → Prop where
  | jAt (pc G) : (pc,G) ∈ rows → Inv3 ⟨fr3 d0 P c gs0, stack, .atPc pc⟩ (P ++ G)
  | jAtom (e k G t H) : symAtom d0 G e = some (t,H) → sinkG give d0 rows k t H = true →
      Inv3 ⟨fr3 d0 P c gs0, stack, .compute (.atom e) k⟩ (P ++ G)
  | jDeliver (v k G) : sinkG give d0 rows k (shape v) G = true →
      Inv3 ⟨fr3 d0 P c gs0, stack, .deliver v k⟩ (P ++ G)
  | jReturn (v G) : give (shape v) G = true →
      Inv3 ⟨fr3 d0 P c gs0, stack, .unwind (.ret v) []⟩ (P ++ G)
  | jCall (fn args k G d pc tr L gsym) : g.functions[fn]? = some (d,pc) → d.returns = .owned tr →
      symReserve2 d0 true [] d.parameters args = some (L,gsym) →
      aligned2 d0 G d.parameters gsym = true → gatherOk2 d0 L G d.parameters args (final3 d0 rows give d gsym k tr) = true →
      Inv3 ⟨fr3 d0 P c gs0, stack, .compute (.call fn args) k⟩ (P ++ G)
  | jGather (d pc done ps args slots k G tr L gsym) :
      (∀ x ∈ L, valid d0 x = true) → disjointGrants (realG (I3 d0 P) (C3 c gs0) gsym) →
      (d,pc) ∈ g.functions → d.returns = .owned tr → done ++ ps = d.parameters →
      Matches (done.map paramFact) slots → gatherOk2 d0 L G ps args (final3 d0 rows give d gsym k tr) = true →
      Inv3 ⟨hold3 d0 P c gs0 L, stack, .gather d pc ps args slots (realG (I3 d0 P) (C3 c gs0) gsym) (C3 c gs0) k⟩ (P ++ G)
  | jArg (d pc done t ps args slots k G e u H tr L gsym) :
      (∀ x ∈ L, valid d0 x = true) → disjointGrants (realG (I3 d0 P) (C3 c gs0) gsym) →
      (d,pc) ∈ g.functions → d.returns = .owned tr → done ++ (.byTake,t) :: ps = d.parameters →
      Matches (done.map paramFact) slots → argAtom2 d0 L G e = some (u,H) → u = t →
      gatherOk2 d0 L H ps args (final3 d0 rows give d gsym k tr) = true →
      Inv3 ⟨hold3 d0 P c gs0 L, stack, .compute (.atom e)
        (.argument d pc ps args slots (realG (I3 d0 P) (C3 c gs0) gsym) (C3 c gs0) k)⟩ (P ++ G)
  | jArgVal (d pc done t ps args slots k G v tr L gsym) :
      (∀ x ∈ L, valid d0 x = true) → disjointGrants (realG (I3 d0 P) (C3 c gs0) gsym) →
      (d,pc) ∈ g.functions → d.returns = .owned tr → done ++ (.byTake,t) :: ps = d.parameters →
      Matches (done.map paramFact) slots → shape v = t →
      gatherOk2 d0 L G ps args (final3 d0 rows give d gsym k tr) = true →
      Inv3 ⟨hold3 d0 P c gs0 L, stack, .deliver v
        (.argument d pc ps args slots (realG (I3 d0 P) (C3 c gs0) gsym) (C3 c gs0) k)⟩ (P ++ G)

-- The three abbreviations local to GraphForward.v's Stable section.
abbrev J := Inv3 g d0 rows P c gs0 stack give
abbrev I := I3 d0 P
abbrev C := C3 c gs0

set_option maxHeartbeats 1200000 in
theorem frame3Stable (post : Spec) (exit : Pred) (inputs : inputsOk P c d0 gs0)
    (dis : disjointGrants gs0) (nodes : rows.all (node3Ok g d0 rows give) = true)
    (retH : ∀ v G X, give (shape v) G = true → Effects.checks post
      (route g disj exit X (returnStep (fr3 d0 P c gs0) stack (.ret v)) (P ++ G))
      (returnStep (fr3 d0 P c gs0) stack (.ret v)) (P ++ G)) :
    stable g disj post exit (Inv3 g d0 rows P c gs0 stack give) := by
  intro k F inv
  unfold obligation
  cases inv with
  | jAt pc G mem =>
    have node := List.all_eq_true.mp nodes _ mem
    simp only [node3Ok] at node
    split at node <;> try contradiction
    · rename_i e dst code
      split at node <;> try contradiction
      rename_i t H checked
      simp only [decode, code, dispatchNode, nodeStep, sinkGPublic _ _ _ _ _ _ node, if_true,
        route, Effects.checks]
      exact .jAtom e dst G t H checked node
    · rename_i fn args dst code
      rw [Bool.and_eq_true] at node
      obtain ⟨pub,call⟩ := node
      unfold call3Ok at call
      split at call <;> try contradiction
      rename_i d pc' atFn
      split at call <;> try contradiction
      rename_i tr ret
      split at call <;> try contradiction
      rename_i L gs plan
      rw [Bool.and_eq_true] at call
      simp only [decode, code, dispatchNode, nodeStep, pub, if_true, route, Effects.checks]
      exact .jCall fn args dst G d pc' tr L gs atFn ret plan call.1 call.2
  | jAtom e k G t H checked sink =>
    refine ⟨P, G, t, H, rfl, rfl, symAtomSound P c d0 gs0 G e t H inputs checked, ?_⟩
    intro v sh _
    exact Inv3.jDeliver v k H (by rw [sh]; exact sink)
  | jDeliver v k G sink =>
    cases k <;> simp only [sinkG, sinkOk] at sink <;> try contradiction
    case ignore q => exact Inv3.jAt q G (presentIn _ _ _ sink)
    case store a q =>
      split at sink <;> try contradiction
      rename_i H w
      exact ⟨P,G,H,rfl,rfl,symWriteSound P c d0 gs0 G a _ H inputs w,
        Inv3.jAt q H (presentIn _ _ _ sink)⟩
    case test y n =>
      simp only [Bool.and_eq_true, shapeEqSpec] at sink
      obtain ⟨⟨sh,yes⟩,no⟩ := sink
      cases v with
      | int z =>
        apply Inv3.jAt _ G
        split
        · exact presentIn _ _ _ no
        · exact presentIn _ _ _ yes
      | unit | record => cases sh
    case give => exact Inv3.jReturn v G sink
  | jReturn v G h => exact retH v G _ h
  | jCall fn args k G d pc tr L gs atFn ret plan ins gat =>
    obtain ⟨reserved,lv⟩ := reserveReal P c d0 gs0 inputs dis true [] d.parameters args L gs (by simp) plan
    change Core2.reserve (fr3 d0 P c gs0).layoutOf (effective (fr3 d0 P c gs0)) true [] d.parameters args =
      some (realL (I3 d0 P) (C3 c gs0) L, realG (I3 d0 P) (C3 c gs0) gs) at reserved
    have dg := reserveDisjoint _ _ _ _ _ _ _ _ reserved
    simp only [decode, computeStep, atFn]
    rw [reserved]
    exact ⟨symInputs2Sound P c d0 gs0 inputs d G gs dg ins,
      Inv3.jGather d pc [] d.parameters args [] k G tr L gs lv dg (List.mem_iff_getElem?.mpr ⟨fn,atFn⟩)
        ret rfl .nil gat⟩
  | jGather d pc done ps args slots k G tr L gs lv dg mem ret completed rel gat =>
    change Effects.checks _ (route _ _ _ _ (gatherStep (hold3 d0 P c gs0 L) stack d pc ps args slots
      (realG (I3 d0 P) (C3 c gs0) gs) (C3 c gs0) k) _) (gatherStep (hold3 d0 P c gs0 L) stack d pc ps args slots
      (realG (I3 d0 P) (C3 c gs0) gs) (C3 c gs0) k) (P ++ G)
    cases ps with
    | nil =>
      cases args <;> try contradiction
      simp only [gatherOk2, final3, Bool.and_eq_true] at gat
      obtain ⟨ins,sink⟩ := gat
      rw [List.append_nil] at completed
      subst done
      have ok := symInputs2Sound P c d0 gs0 inputs d G gs dg ins
      let saved : Saved := ⟨fr3 d0 P c gs0, d, realG (I3 d0 P) (C3 c gs0) gs, k⟩
      have back : sub (ResultAt (P ++ G) saved stack) (Inv3 g d0 rows P c gs0 stack give) := by
        intro _ _ res
        cases res with
        | byValue t v sig sh =>
          change d.returns = .owned t at sig
          rw [ret] at sig
          cases sig
          exact .jDeliver v k G (by rw [sh]; exact sink)
        | byView _ _ _ _ _ _ _ sig | byScoped _ _ _ _ _ _ _ _ _ sig =>
          simp [saved, ret] at sig
      have valid : Core1.validOrigin d.parameters d.returns := by rw [ret]; trivial
      have comp : compatible (P ++ G) saved := by simp [compatible, saved, ret]
      cases k <;> simp only [sinkG, sinkOk] at sink <;> try contradiction
      all_goals
        simp only [gatherStep, ret]
        exact ⟨ok, valid, rel, pc, saved, stack, mem, dg, ok, rfl, rfl, rfl, rfl, comp, back⟩
    | cons pt ps =>
      obtain ⟨pm,t⟩ := pt
      cases args with
      | nil => cases pm <;> contradiction
      | cons a args =>
        cases pm with
        | byBorrow =>
          cases a <;> try contradiction
          refine Inv3.jGather d pc (done ++ [(.byBorrow,t)]) ps args (slots ++ [emptyCells t]) k G tr L gs
            lv dg mem ret (by simpa [List.append_assoc] using completed) ?_ gat
          rw [List.map_append]
          exact Core1.relatedApp rel (.cons (Core0.blank t) .nil)
        | byMut =>
          cases a <;> try contradiction
          refine Inv3.jGather d pc (done ++ [(.byMut,t)]) ps args (slots ++ [emptyCells t]) k G tr L gs
            lv dg mem ret (by simpa [List.append_assoc] using completed) ?_ gat
          rw [List.map_append]
          exact Core1.relatedApp rel (.cons (Core0.blank t) .nil)
        | byTake =>
          rw [gatherOk2] at gat
          split at gat <;> try contradiction
          rename_i e own
          split at gat <;> try contradiction
          rename_i u H arg
          simp only [Bool.and_eq_true, shapeEqSpec] at gat
          simp only [gatherStep, own, Effects.checks, route]
          exact .jArg d pc done t ps args slots k G e u H tr L gs lv dg mem ret completed rel arg gat.1 gat.2
  | jArg d pc done t ps args slots k G e u H tr L gs lv dg mem ret completed rel arg eq gat =>
    refine ⟨P,G,u,H,rfl,rfl,argAtom2Sound P c d0 gs0 inputs L G e u H lv arg,?_⟩
    intro v sh _
    exact Inv3.jArgVal d pc done t ps args slots k H v tr L gs lv dg mem ret completed rel (sh.trans eq) gat
  | jArgVal d pc done t ps args slots k G v tr L gs lv dg mem ret completed rel sh gat =>
    refine Inv3.jGather d pc (done ++ [(.byTake,t)]) ps args (slots ++ [occupied v]) k G tr L gs
      lv dg mem ret (by simpa [List.append_assoc] using completed) ?_ gat
    subst t
    rw [List.map_append]
    exact Core1.relatedApp rel (.cons (Core0.filled v) .nil)

end Frame
end Core0.GraphForward
