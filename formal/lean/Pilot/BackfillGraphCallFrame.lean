import Pilot.BackfillGraphCallInputs

set_option autoImplicit false

namespace Core0.GraphCall
open Pilot.Memory Pilot.Ownership CallGraph Modular GraphCheck
open Core1 (Grant Formals paramFact)
open Core2 (Definition Scope calleeLayout calleeScope protect inputsOk)
open CapturePrefix (shapeEqSpec)

section Frame
variable (g : Program) (d0 : Definition) (rows : List Row) (P : Facts) (c : Scope)
  (gs0 : List (Option Grant)) (stack : List Saved) (give : Ty → Facts → Bool)

def I0 := calleeLayout P.length d0
def C0 := calleeScope c gs0
def fr : Activation := ⟨I0 d0 P, C0 c gs0, [], Live.empty⟩
def hold (S : loans) : Activation :=
  ⟨I0 d0 P, protect (C0 c gs0) (shiftL (I0 d0 P) S), [], Live.empty⟩
def final (d : Definition) (gsym : List (Option (mode × place))) (k : Sink) (tr : Ty) :=
  fun G => symInputs d G gsym && sinkG give d0 rows k tr G

inductive Inv : Control → Facts → Prop where
  | iAt (pc G) : (pc,G) ∈ rows → Inv ⟨fr d0 P c gs0, stack, .atPc pc⟩ (P ++ G)
  | iAtom (e k G t H) : symAtom d0 G e = some (t,H) → sinkG give d0 rows k t H = true →
      Inv ⟨fr d0 P c gs0, stack, .compute (.atom e) k⟩ (P ++ G)
  | iDeliver (v k G) : sinkG give d0 rows k (shape v) G = true →
      Inv ⟨fr d0 P c gs0, stack, .deliver v k⟩ (P ++ G)
  | iReturn (v G) : give (shape v) G = true →
      Inv ⟨fr d0 P c gs0, stack, .unwind (.ret v) []⟩ (P ++ G)
  | iCall (fn args k G d pc tr L gsym) : g.functions[fn]? = some (d,pc) → d.returns = .owned tr →
      symReserve (calleeLayout 0 d0) true [] d.parameters args = some (L,gsym) →
      symInputs d G gsym = true → gatherOk d0 L G d.parameters args (final d0 rows give d gsym k tr) = true →
      Inv ⟨fr d0 P c gs0, stack, .compute (.call fn args) k⟩ (P ++ G)
  | iGather (d pc done ps args slots k G tr L gsym) :
      (d,pc) ∈ g.functions → d.returns = .owned tr → done ++ ps = d.parameters →
      Matches (done.map paramFact) slots → gatherOk d0 L G ps args (final d0 rows give d gsym k tr) = true →
      Inv ⟨hold d0 P c gs0 L, stack, .gather d pc ps args slots (shiftG (I0 d0 P) gsym) (C0 c gs0) k⟩ (P ++ G)
  | iArg (d pc done t ps args slots k G e u H tr L gsym) :
      (d,pc) ∈ g.functions → d.returns = .owned tr → done ++ (.byTake,t) :: ps = d.parameters →
      Matches (done.map paramFact) slots → argAtom d0 L G e = some (u,H) → u = t →
      gatherOk d0 L H ps args (final d0 rows give d gsym k tr) = true →
      Inv ⟨hold d0 P c gs0 L, stack, .compute (.atom e)
        (.argument d pc ps args slots (shiftG (I0 d0 P) gsym) (C0 c gs0) k)⟩ (P ++ G)
  | iArgVal (d pc done t ps args slots k G v tr L gsym) :
      (d,pc) ∈ g.functions → d.returns = .owned tr → done ++ (.byTake,t) :: ps = d.parameters →
      Matches (done.map paramFact) slots → shape v = t →
      gatherOk d0 L G ps args (final d0 rows give d gsym k tr) = true →
      Inv ⟨hold d0 P c gs0 L, stack, .deliver v
        (.argument d pc ps args slots (shiftG (I0 d0 P) gsym) (C0 c gs0) k)⟩ (P ++ G)

-- The three abbreviations local to GraphCall.v's Stable section.
abbrev J := Inv g d0 rows P c gs0 stack give
abbrev I := I0 d0 P
abbrev C := C0 c gs0

set_option maxHeartbeats 1200000 in
theorem frameStable (post : Spec) (exit : Pred) (inputs : inputsOk P c d0 gs0)
    (nodes : rows.all (node2Ok g d0 rows give) = true)
    (retH : ∀ v G X, give (shape v) G = true → Effects.checks post
      (route g Modular.any exit X (returnStep (fr d0 P c gs0) stack (.ret v)) (P ++ G))
      (returnStep (fr d0 P c gs0) stack (.ret v)) (P ++ G)) :
    stable g Modular.any post exit (Inv g d0 rows P c gs0 stack give) := by
  intro k F inv
  unfold obligation
  cases inv with
  | iAt pc G mem =>
    have node := List.all_eq_true.mp nodes _ mem
    simp only [node2Ok] at node
    split at node <;> try contradiction
    · rename_i e dst code
      split at node <;> try contradiction
      rename_i t H checked
      simp only [decode, code, dispatchNode, nodeStep, sinkGPublic _ _ _ _ _ _ node, if_true,
        route, Effects.checks]
      exact .iAtom e dst G t H checked node
    · rename_i fn args dst code
      rw [Bool.and_eq_true] at node
      obtain ⟨pub,call⟩ := node
      unfold callOk at call
      split at call <;> try contradiction
      rename_i d pc' atFn
      split at call <;> try contradiction
      rename_i tr ret
      split at call <;> try contradiction
      rename_i L gs plan
      rw [Bool.and_eq_true] at call
      simp only [decode, code, dispatchNode, nodeStep, pub, if_true, route, Effects.checks]
      exact .iCall fn args dst G d pc' tr L gs atFn ret plan call.1 call.2
  | iAtom e k G t H checked sink =>
    refine ⟨P, G, t, H, rfl, rfl, symAtomSound P c d0 gs0 G e t H inputs checked, ?_⟩
    intro v sh _
    exact Inv.iDeliver v k H (by rw [sh]; exact sink)
  | iDeliver v k G sink =>
    cases k <;> simp only [sinkG, sinkOk] at sink <;> try contradiction
    case ignore q => exact Inv.iAt q G (presentIn _ _ _ sink)
    case store a q =>
      split at sink <;> try contradiction
      rename_i H w
      exact ⟨P,G,H,rfl,rfl,symWriteSound P c d0 gs0 G a _ H inputs w,
        Inv.iAt q H (presentIn _ _ _ sink)⟩
    case test y n =>
      simp only [Bool.and_eq_true, shapeEqSpec] at sink
      obtain ⟨⟨sh,yes⟩,no⟩ := sink
      cases v with
      | int z =>
        apply Inv.iAt _ G
        split
        · exact presentIn _ _ _ no
        · exact presentIn _ _ _ yes
      | unit | record => cases sh
    case give => exact Inv.iReturn v G sink
  | iReturn v G h => exact retH v G _ h
  | iCall fn args k G d pc tr L gs atFn ret plan ins gat =>
    have reserved : Core2.reserve (fr d0 P c gs0).layoutOf (effective (fr d0 P c gs0)) true [] d.parameters args =
        some (shiftL (I0 d0 P) L, shiftG (I0 d0 P) gs) :=
      reserveShift P c d0 gs0 true [] d.parameters args L gs inputs plan
    simp only [decode, computeStep, atFn]
    rw [reserved]
    exact ⟨symInputsSound P c d0 gs0 d G gs inputs ins,
      Inv.iGather d pc [] d.parameters args [] k G tr L gs (List.mem_iff_getElem?.mpr ⟨fn,atFn⟩)
        ret rfl .nil gat⟩
  | iGather d pc done ps args slots k G tr L gs mem ret completed rel gat =>
    change Effects.checks _ (route _ _ _ _ (gatherStep (hold d0 P c gs0 L) stack d pc ps args slots
      (shiftG (I0 d0 P) gs) (C0 c gs0) k) _) (gatherStep (hold d0 P c gs0 L) stack d pc ps args slots
      (shiftG (I0 d0 P) gs) (C0 c gs0) k) (P ++ G)
    cases ps with
    | nil =>
      cases args <;> try contradiction
      simp only [gatherOk, final, Bool.and_eq_true] at gat
      obtain ⟨ins,sink⟩ := gat
      rw [List.append_nil] at completed
      subst done
      have ok := symInputsSound P c d0 gs0 d G gs inputs ins
      let saved : Saved := ⟨fr d0 P c gs0, d, shiftG (I0 d0 P) gs, k⟩
      have back : sub (ResultAt (P ++ G) saved stack) (Inv g d0 rows P c gs0 stack give) := by
        intro _ _ res
        cases res with
        | byValue t v sig sh =>
          change d.returns = .owned t at sig
          rw [ret] at sig
          cases sig
          exact .iDeliver v k G (by rw [sh]; exact sink)
        | byView _ _ _ _ _ _ _ sig | byScoped _ _ _ _ _ _ _ _ _ sig =>
          simp [saved, ret] at sig
      have valid : Core1.validOrigin d.parameters d.returns := by rw [ret]; trivial
      have comp : compatible (P ++ G) saved := by simp [compatible, saved, ret]
      cases k <;> simp only [sinkG, sinkOk] at sink <;> try contradiction
      all_goals
        simp only [gatherStep, ret]
        exact ⟨ok, valid, rel, pc, saved, stack, mem, True.intro, ok, rfl, rfl, rfl, rfl, comp, back⟩
    | cons pt ps =>
      obtain ⟨pm,t⟩ := pt
      cases args with
      | nil => cases pm <;> contradiction
      | cons a args =>
        cases pm with
        | byBorrow =>
          cases a <;> try contradiction
          refine Inv.iGather d pc (done ++ [(.byBorrow,t)]) ps args (slots ++ [emptyCells t]) k G tr L gs
            mem ret (by simpa [List.append_assoc] using completed) ?_ gat
          rw [List.map_append]
          exact Core1.relatedApp rel (.cons (Core0.blank t) .nil)
        | byMut =>
          cases a <;> try contradiction
          refine Inv.iGather d pc (done ++ [(.byMut,t)]) ps args (slots ++ [emptyCells t]) k G tr L gs
            mem ret (by simpa [List.append_assoc] using completed) ?_ gat
          rw [List.map_append]
          exact Core1.relatedApp rel (.cons (Core0.blank t) .nil)
        | byTake =>
          rw [gatherOk] at gat
          split at gat <;> try contradiction
          rename_i e own
          split at gat <;> try contradiction
          rename_i u H arg
          simp only [Bool.and_eq_true, shapeEqSpec] at gat
          simp only [gatherStep, own, Effects.checks, route]
          exact .iArg d pc done t ps args slots k G e u H tr L gs mem ret completed rel arg gat.1 gat.2
  | iArg d pc done t ps args slots k G e u H tr L gs mem ret completed rel arg eq gat =>
    refine ⟨P,G,u,H,rfl,rfl,argAtomSound P c d0 gs0 L G e u H inputs arg,?_⟩
    intro v sh _
    exact Inv.iArgVal d pc done t ps args slots k H v tr L gs mem ret completed rel (sh.trans eq) gat
  | iArgVal d pc done t ps args slots k G v tr L gs mem ret completed rel sh gat =>
    refine Inv.iGather d pc (done ++ [(.byTake,t)]) ps args (slots ++ [occupied v]) k G tr L gs
      mem ret (by simpa [List.append_assoc] using completed) ?_ gat
    subst t
    rw [List.map_append]
    exact Core1.relatedApp rel (.cons (Core0.filled v) .nil)

end Frame
end Core0.GraphCall
