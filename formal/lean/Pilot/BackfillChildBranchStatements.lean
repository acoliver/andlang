import Pilot.BackfillChildBranch

set_option autoImplicit false
namespace Core0.ChildBranchAssumptions
def audited := PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (Core0.ChildBranch.branch_certified) Core0.ChildBranch.outcomes)
    Core0.ChildBranch.integer_matches) Core0.ChildBranch.releases_required)
    Core0.ChildBranch.certificate_iff_both) Core0.ChildBranch.join_write
end Core0.ChildBranchAssumptions

namespace Core0.ChildBranch.Contracts
open Pilot.Memory Pilot.Ownership CallGraph CallCases ChildLast

theorem receiver_eq (yes no b : Int) : receiver yes no b =
    (⟨[(.byMut, intTy)], .owned intTy, [],
        .seq (.borrow .Exclusive via (.branch (read via) (assign via yes) (assign via no)))
          (assign via b), .returnOwned (read via)⟩) := rfl

theorem lexical_eq (yes no b : Int) : lexical yes no b =
    (⟨[receiver yes no b], .eval (.call 0 [lend])⟩) := rfl

theorem edge_eq (release : Bool) : edge release =
    (if release then .endChild 7 else .perform (.assert true) 7) := rfl

theorem branch_eq (yes no b : Int) (nonzero zero : Bool) : branch yes no b nonzero zero =
    (⟨[(receiver yes no b, 1)], ([.eval (.call 0 [lend]) .give, .borrow .Exclusive via 2,
        .eval (read via) (.test 3 5), .perform (put_int via yes) 4, edge nonzero,
        .perform (put_int via no) 6, edge zero, .perform (put_int parent b) 8,
        .eval (read parent) .give] : List Node).get?, fun _ => none⟩) := rfl

theorem branch_certified_type : ∀ (yes no b : Int), certified (branch yes no b true true) intResult 0 full := Core0.ChildBranch.branch_certified

theorem outcomes_type : ∀ (yes no b : Int) (nonzero zero : Bool) (z : Int) (fails : Nat → Bool), let M := [occupied (.int z)]
    let N := [occupied (.int b)]
    drive 80 (Core2.start (lexical yes no b) M) = some (.done N) ∧
    run (branch yes no b nonzero zero) fails M =
      some (if (if z == 0 then zero else nonzero) then .done (.int b) N [] else .wrong) := Core0.ChildBranch.outcomes

theorem integer_matches_type : ∀ (z : Int), Matches full [occupied (.int z)] := Core0.ChildBranch.integer_matches

theorem releases_required_type : ∀ (yes no b : Int) (nonzero zero : Bool) (post : Value → Facts → Prop), certified (branch yes no b nonzero zero) post 0 full → nonzero = true ∧ zero = true := Core0.ChildBranch.releases_required

theorem certificate_iff_both_type : ∀ (yes no b : Int) (nonzero zero : Bool), (∃ post, certified (branch yes no b nonzero zero) post 0 full) ↔ nonzero = true ∧ zero = true := Core0.ChildBranch.certificate_iff_both

theorem prefix_zero (g : Program) (fails : Nat → Bool) (k : Control) (M : Store) (log : Effects.Trace) :
    livePrefix 0 g fails k M log = some (k,M,log) := rfl

theorem prefix_succ (n : Nat) (g : Program) (fails : Nat → Bool) (k : Control) (M : Store) (log : Effects.Trace) :
    livePrefix (n+1) g fails k M log = (match Effects.execute fails (decode g k) M log with
      | .more N t j => livePrefix n g fails j N t | _ => none) := by rw [livePrefix]; cases Effects.execute fails (decode g k) M log <;> rfl

theorem prefix_reached_type : ∀ (fuel : Nat) (g : Program) (fails : Nat → Bool) (k : Control) (M : Store)
    (log : Effects.Trace) (j : Control) (N : Store) (t : Effects.Trace), livePrefix fuel g fails k M log = some (j,N,t) → Effects.Reaches (decode g) fails k M log j N t := Core0.ChildBranch.prefix_reached

theorem join_write_type : ∀ (yes no b : Int) (nonzero zero : Bool) (z : Int) (fails : Nat → Bool), let g := branch yes no b nonzero zero
    let released := if z == 0 then zero else nonzero
    let written := if z == 0 then no else yes
    ∃ k i c next, Effects.Reaches (decode g) fails (CallGraph.start 0) [occupied (.int z)] [] k
      [occupied (.int written), emptyCells intTy] [] ∧
      decode g k = .write i c parent (.int b) next ∧
      Core2.authorize i c .Change parent = (if released then some (x,[0]) else none) := Core0.ChildBranch.join_write

theorem audited_eq : Core0.ChildBranchAssumptions.audited =
    PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (Core0.ChildBranch.branch_certified) Core0.ChildBranch.outcomes)
    Core0.ChildBranch.integer_matches) Core0.ChildBranch.releases_required)
    Core0.ChildBranch.certificate_iff_both) Core0.ChildBranch.join_write := rfl

end Core0.ChildBranch.Contracts
