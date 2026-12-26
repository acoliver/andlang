import Pilot.BackfillCoreBridge
import Pilot.BackfillLastCasesProofs

set_option autoImplicit false
set_option maxHeartbeats 3000000
set_option maxRecDepth 8192
namespace Core0.BridgeCases
open Pilot.Memory Pilot.Ownership CallGraph LowerCore CoreBridge
open Core2 (Statement Reaches advance)
open CallCases (x via full matchesInitial)
open LastCases (graph)

def test := Core2.Expression.atom (.copyInt (.Owner x))
def set (a : access) (z : Int) := Statement.assign a (.atom (.lit (.int z)))
def loop := Statement.loop test (.borrow .Exclusive (.Owner x) (set via 0))
def good := Statement.seq loop (.branch test .skip (set (.Owner x) 7))
def bad := Statement.loop test (.borrow .Shared (.Owner x) (set (.Owner x) 0))
def final_store : Store := [occupied (.int 7)]

theorem unsupported_call : lower (.branch (.atom (.lit (.int 1))) .skip (.eval (.call 0 []))) = none := rfl
theorem unsupported_view : lower (.refCall 0 [] .skip) = none := rfl
theorem empty_loop_back_edge : lower (.loop test .skip) =
    some (graph [halt,.eval test (.test 1 0)],1) := rfl

def target := graph [halt,.eval test (.test 0 2),.eval (.atom (.lit (.int 7))) (.store (.Owner x) 0),
  .eval test (.test 6 1),.fallTo 3,.eval (.atom (.lit (.int 0))) (.store via 4),
  .borrow .Exclusive (.Owner x) 5]
theorem emitted : lower good = some (target,3) := rfl

theorem positive_run : ∃ cfg, Core2.Reaches (initial good CallCases.initial) cfg ∧
    Core2.advance cfg = .done final_store := by
  refine ⟨?_,?_,?_⟩
  rotate_left
  repeat (apply Core2.Reaches.step; rfl)
  exact .refl _
  rfl

theorem negative_run : ∃ cfg, Core2.Reaches (initial bad CallCases.initial) cfg ∧
    Core2.advance cfg = .wrong := by
  refine ⟨?_,?_,?_⟩
  rotate_left
  repeat (apply Core2.Reaches.step; rfl)
  exact .refl _
  rfl

theorem graph_result : eventually target (.done (.unit ()) final_store []) (CallGraph.start 3) CallCases.initial := by
  obtain ⟨cfg,r,d⟩ := positive_run
  exact preserve_store _ _ _ _ _ _ emitted r d

theorem no_bad_certificate (g pc Q) (l : lower bad = some (g,pc)) : ¬ certified g Q pc full := by
  intro cert
  obtain ⟨cfg,r,d⟩ := negative_run
  have h := source_safety _ _ _ _ _ _ _ l cert matchesInitial r
  rw [d] at h
  exact h

theorem bad_is_translated : ∃ g pc, lower bad = some (g,pc) := by
  exact ⟨graph [halt,.eval test (.test 4 0),.fallTo 1,
    .eval (.atom (.lit (.int 0))) (.store (.Owner x) 2),.borrow .Shared (.Owner x) 3],1,rfl⟩

def post (v : Value) (F : Facts) := v = .unit () ∧ F = full
def segment : Nat → Control → Facts → Prop
  | 0, _, _ => False
  | n+1, k, F => (k = CallGraph.start 3 ∧ F = full) ∨ Effects.checks post (segment n) (decode target k) F

-- Once the guard has delivered an integer, each path either finishes or returns to PC 3.
theorem header : Effects.checks post (segment 26) (decode target (CallGraph.start 3)) full := by
  have finish (n : Nat) : segment (n+4) (CallGraph.start 0) full := by
    refine Or.inr (Or.inr ⟨[],full,.unit (),full,rfl,rfl,⟨rfl,.literal⟩,?_⟩)
    intro v _ hv
    change v = .unit () at hv
    exact Or.inr (Or.inr ⟨hv,rfl⟩)
  have exit : segment 24 (CallGraph.start 1) full := by
    refine Or.inr (Or.inr ⟨[],full,intTy,full,rfl,rfl,⟨rfl,.copy (p := x) (via := []) rfl rfl⟩,?_⟩)
    intro v shape guard
    cases v <;> try contradiction
    rename_i z
    cases z with
    | negSucc => exact Or.inr (finish 17)
    | ofNat n =>
      cases n with
      | succ => exact Or.inr (finish 17)
      | zero =>
        refine Or.inr (Or.inr (Or.inr ⟨[],full,intTy,full,rfl,rfl,⟨rfl,.literal⟩,?_⟩))
        intro w _ hw
        change w = .int 7 at hw
        subst w
        exact Or.inr ⟨[],full,full,rfl,rfl,⟨⟨x,[],rfl⟩,
          .owner (p := x) (via := []) (old := .int true) rfl rfl rfl rfl⟩,finish 14⟩
  have iterate : segment 24 (CallGraph.start 6) full := by
    refine Or.inr ⟨⟨.int true,rfl,rfl⟩,Or.inr (Or.inr ⟨[],full,intTy,full,rfl,rfl,⟨rfl,.literal⟩,?_⟩)⟩
    intro w _ hw
    change w = .int 0 at hw
    subst w
    exact Or.inr ⟨[],full,full,rfl,rfl,⟨⟨x,[0],rfl⟩,
      .via (p := x) (via := [0]) rfl ⟨.int true,rfl,rfl,rfl⟩⟩,Or.inr (Or.inr (Or.inl ⟨rfl,rfl⟩))⟩
  refine Or.inr ⟨[],full,intTy,full,rfl,rfl,⟨rfl,.copy (p := x) (via := []) rfl rfl⟩,?_⟩
  intro v shape guard
  cases v <;> try contradiction
  rename_i z
  cases z with
  | negSucc => exact Or.inr iterate
  | ofNat n => cases n <;> first | exact Or.inr exit | exact Or.inr iterate

theorem certified_target : certified target post 3 full := by
  refine ⟨fun k F => ∃ n, segment n k F, ⟨1,Or.inl ⟨rfl,rfl⟩⟩,?_⟩
  rintro k F ⟨n,h⟩
  cases n with
  | zero => contradiction
  | succ n =>
    rcases h with ⟨rfl,rfl⟩ | h
    · exact Effects.widen (fun _ _ t => ⟨26,t⟩) header
    · exact Effects.widen (fun _ _ t => ⟨n,t⟩) h

theorem safe_original (M cfg) (h : Matches full M) (r : Core2.Reaches (initial good M) cfg) :
    Core2.advance cfg ≠ .wrong := by
  intro e
  have t := source_safety _ _ _ _ _ _ _ emitted certified_target h r
  rw [e] at t
  exact t

end Core0.BridgeCases
