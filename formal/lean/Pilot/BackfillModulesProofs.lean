import Pilot.BackfillModules
import Pilot.BackfillCallCasesProofs

set_option autoImplicit false

namespace Core0.Modules
open Pilot.Memory Pilot.Ownership CallGraph CallCases Modular
open Core2 (inputsOk entryFacts calleeLayout)

def unary := descriptor [(.byTake, intTy)] (.owned intTy)

def invoke (z : Int) (dst : Sink) := Node.eval (.call 0 [.takeLiteral (.int z)]) dst

def recursive : Program :=
  ⟨[(unary, 2)], fun pc => [invoke 0 (.ignore 1), invoke 1 .give,
    .eval (.atom (.copyInt (.Owner x))) (.test 3 4), invoke 0 .give,
    .eval (.atom (.lit (.int 7))) .give][pc]?, fun _ => none⟩

def simple : Domain := fun _ _ _ c G _ =>
  c.granted.active = [] ∧ c.pending = [] ∧ G = [none]

theorem inputs (P : Facts) (ns : List (Option Nat)) : inputsOk P ⟨⟨[], ns⟩, []⟩ unary [none] := by
  refine ⟨?_, ?_, ?_⟩
  · intro g h
    cases h
  · intro guard h
    cases h
  · intro n pm t m hp hm
    match n with
    | 0 => cases hp; cases hm
    | 1 | _+2 => cases hp

theorem entryShape : entryFacts unary = full := rfl

theorem prefixFacts (P : Facts) : P.length ≤ (P ++ full).length ∧ (P ++ full).take P.length = P := by
  simp [Nat.le_add_right]

theorem slotOk (z : Int) : Matches (unary.parameters.map Core1.paramFact) [occupied (.int z)] :=
  All₂.cons (.int (fun _ => ⟨z, rfl⟩)) .nil

private theorem advance {post : Spec} {E : Pred} {n : Nat} {F : Facts} {k : Control}
    (j : Control) (step : decode recursive k = .next j)
    (h : segment recursive simple post E root n j F) :
    segment recursive simple post E root (n+1) k F := by
  change obligation recursive simple post E (segment recursive simple post E root n) (decode recursive k) F
  rw [step]
  exact h

-- Reservation, argument evaluation and push consume five steps. At each site
-- the continuation must accept every integer, independently of the argument.
private theorem literalCall (post : Spec) (E : Pred) (n : Nat) (P A : Facts)
    (i : Core1.Layout) (ns : List (Option Nat)) (stack : List Saved) (z : Int) (dst : Sink)
    (base : i.bottom = P.length) (dest : dst = .give ∨ dst = .ignore 1)
    (resume : ∀ w : Int, segment recursive simple post E root n
      ⟨⟨i, ⟨⟨[], ns⟩, []⟩, [], Live.empty⟩, stack, .deliver (.int w) dst⟩ (P ++ A)) :
    segment recursive simple post E root (n+5)
      ⟨⟨i, ⟨⟨[], ns⟩, []⟩, [], Live.empty⟩, stack, .compute (.call 0 [.takeLiteral (.int z)]) dst⟩
      (P ++ A) := by
  let caller : Activation := ⟨i, ⟨⟨[], ns⟩, []⟩, [], Live.empty⟩
  have ok := inputs (P ++ A) ns
  let saved : Saved := ⟨caller, unary, [none], dst⟩
  have back : sub (ResultAt (P ++ A) saved stack)
      (segment recursive simple post E root n) := by
    intro k F ret
    cases ret with
    | byValue t v sig hv =>
      change Core1.Result.owned intTy = .owned t at sig
      cases sig
      obtain ⟨w, rfl⟩ := intForm v hv
      exact resume w
    | byView _ _ _ _ _ _ _ sig | byScoped _ _ _ _ _ _ _ _ _ sig => cases sig
  refine ⟨ok, P, A, intTy, A, rfl, base, ⟨rfl, .literal⟩, ?_⟩
  intro v _ hv
  change v = .int z at hv
  subst v
  rcases dest with rfl | rfl <;>
    exact ⟨ok, True.intro, slotOk z, 2, saved, stack, List.Mem.head _, ⟨rfl, rfl, rfl⟩,
      ok, rfl, rfl, rfl, rfl, True.intro, back⟩

theorem oneBody : functionOk recursive simple unary 2 := by
  rintro P ⟨⟨active, ns⟩, pending⟩ G ⟨f, sig, grants, dst⟩ tail ⟨ha, hp, rfl⟩ _ hs hg _
  change active = [] at ha
  change pending = [] at hp
  change sig = unary at hs
  change grants = [none] at hg
  subst active pending sig grants
  let s : Saved := ⟨f, unary, [none], dst⟩
  let i := calleeLayout P.length unary
  let frame : Activation := ⟨i, ⟨⟨[], [none]⟩, []⟩, [], Live.empty⟩
  apply segments recursive simple impossible (ResultAt P s tail) root
  · intro _ _ h
    exact False.elim h
  refine ⟨22, P, full, intTy, full, rfl, rfl, ⟨rfl, .copy (p := Core1.localPlace i x) (via := [])
    rfl (Core1.getLocalBase (I := i) (P := P) full x rfl)⟩, ?_⟩
  intro v hv _
  obtain ⟨z, rfl⟩ := intForm v hv
  have pop (w : Int) : ResultAt P s tail ⟨f, tail, .deliver (.int w) dst⟩
      ((P ++ full).take P.length) := by
    rw [(prefixFacts P).2]
    exact .byValue intTy (.int w) rfl rfl
  change segment recursive simple impossible (ResultAt P s tail) root 19
    ⟨frame, s :: tail, .atPc (if z == 0 then 4 else 3)⟩ (P ++ full)
  split
  · refine ⟨P, full, intTy, full, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
    intro w _ hw
    change w = .int 7 at hw
    subst w
    exact ⟨(prefixFacts P).1, pop 7⟩
  · refine advance ⟨frame, s :: tail, .compute (.call 0 [.takeLiteral (.int 0)]) .give⟩ rfl ?_
    refine literalCall impossible (ResultAt P s tail) 13 P full i [none] (s :: tail) 0 .give
      rfl (.inl rfl) ?_
    intro w
    exact ⟨(prefixFacts P).1, pop w⟩

theorem twoSitesAndRecursion : certified recursive output 0 [] := by
  apply link recursive simple
  · intro d pc mem
    change (d, pc) ∈ [(unary, 2)] at mem
    simp only [List.mem_singleton, Prod.mk.injEq] at mem
    obtain ⟨rfl, rfl⟩ := mem
    exact oneBody
  · apply segments recursive simple output root root
    · intro _ _ h
      exact False.elim h
    let main := (CallGraph.start 0).here
    refine ⟨30, advance ⟨main, [], .compute (.call 0 [.takeLiteral (.int 0)]) (.ignore 1)⟩ rfl ?_⟩
    refine literalCall output root 24 [] [] Core1.mainLayout [] [] 0 (.ignore 1)
      rfl (.inr rfl) ?_
    intro _
    refine advance (CallGraph.start 1) rfl ?_
    refine advance ⟨main, [], .compute (.call 0 [.takeLiteral (.int 1)]) .give⟩ rfl ?_
    refine literalCall output root 17 [] [] Core1.mainLayout [] [] 1 .give rfl (.inl rfl) ?_
    intro _
    exact ⟨rfl, rfl⟩

theorem recursiveReturns : run recursive never [] = some (.done (.int 7) [] []) := rfl

def viewDomain : Domain := fun _ _ P _ G _ => P = full ∧ G = gs

theorem pick : Core1.selector view.parameters .Shared intTy (.named [0]) 0 [] :=
  ⟨List.Mem.head _, .byMut, intTy, .Exclusive, rfl, rfl, rfl, rfl⟩

theorem viewBody : functionOk (returning [.hook 4]) viewDomain view 3 := by
  rintro P c G ⟨f, sig, grants, dst⟩ tail ⟨rfl, rfl⟩ _ hs hg compat
  change sig = view at hs
  change grants = gs at hg
  subst sig grants
  obtain ⟨⟨q, hd⟩, valid⟩ := compat
  change dst = .bindView q at hd
  subst dst
  apply segments (returning [.hook 4]) viewDomain impossible _ root
  · intro _ _ h
    exact False.elim h
  refine ⟨18, Nat.le_succ 1, valid, pick, _, rfl, ?_⟩
  exact ResultAt.byView .Shared intTy (.named [0]) 0 [] q _ rfl rfl pick rfl

theorem onlyPath (n : Nat) (fs : path)
    (h : Core1.selector view.parameters .Shared intTy (.named [0]) n fs) : n = 0 ∧ fs = [] := by
  obtain ⟨mem, pm, t, m, hp, _, _, fields⟩ := h
  change n ∈ [0] at mem
  simp only [List.mem_singleton] at mem
  subst n
  cases hp
  cases fs with
  | nil => exact ⟨rfl, rfl⟩
  | cons field _ => cases field <;> cases fields

theorem linkView : certified (returning [.hook 4]) intResult 0 full := by
  apply link (returning [.hook 4]) viewDomain
  · intro d pc mem
    change (d, pc) ∈ [(view, 3)] at mem
    simp only [List.mem_singleton, Prod.mk.injEq] at mem
    obtain ⟨rfl, rfl⟩ := mem
    exact viewBody
  · apply segments (returning [.hook 4]) viewDomain intResult root root
    · intro _ _ h
      exact False.elim h
    refine ⟨24, viewInputs, viewInputs, ?_, All₂.cons (.int (by intro h; cases h)) .nil, ?_⟩
    · refine ⟨(by intro h; cases h), .cons (by simp) .nil, ?_⟩
      intro i hi
      change i ∈ [0] at hi
      simp only [List.mem_singleton] at hi
      subst i
      exact ⟨.byMut, intTy, .Exclusive, rfl, rfl, rfl⟩
    refine ⟨3, ⟨(CallGraph.start 0).here, view, gs, .bindView 1⟩, [], List.Mem.head _,
      ⟨rfl, rfl⟩, viewInputs, rfl, rfl, rfl, rfl, ⟨⟨1, rfl⟩, viewInputs⟩, ?_⟩
    intro k F ret
    cases ret with
    | byValue _ _ sig | byScoped _ _ _ _ _ _ _ _ _ sig => cases sig
    | byView m t o n fs q c sig dest sel scope =>
      change Core1.Result.view .Shared intTy (.named [0]) = .view m t o at sig
      change Sink.bindView 1 = .bindView q at dest
      cases sig
      cases dest
      obtain ⟨rfl, rfl⟩ := onlyPath n fs sel
      cases scope
      refine ⟨[], full, intTy, full, rfl, rfl, ⟨rfl, .copy (p := x) (via := [0]) rfl rfl⟩, ?_⟩
      intro v hv _
      exact ⟨hv, rfl⟩

end Core0.Modules
