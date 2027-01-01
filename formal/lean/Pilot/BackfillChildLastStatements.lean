import Pilot.BackfillChildLast

set_option autoImplicit false
namespace Core0.ChildLastAssumptions
def audited := PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (Core0.ChildLast.release_fresh) Core0.ChildLast.dead_name)
    Core0.ChildLast.parent_exact) Core0.ChildLast.agrees)
    Core0.ChildLast.accepted) Core0.ChildLast.rejected)
    Core0.ChildLast.live_retirement) Core0.ChildLast.released_retirement)
    Core0.ChildLast.retirement_checks) Core0.ChildLast.projected_write_blocked)
    Core0.ChildLast.projected_write_restored) Core0.ChildLast.projected_pair)
    Core0.ChildLast.stale_child) Core0.ChildLast.pending_cleanup)
    Core0.ChildLast.certificate_iff
end Core0.ChildLastAssumptions

namespace Core0.ChildLast.Contracts
open Pilot.Memory Pilot.Ownership CallGraph CallCases LastCases
open Core2 (authorize extend emptyScope)

theorem release_fresh_type : ∀ (f : Activation) (child : Core1.Grant), endChild (openRegion f .block (extend f.current child)) =
      some (rescope (openRegion f .block (extend f.current child)) (hideChild f.current)) := Core0.ChildLast.release_fresh

theorem dead_name_type : ∀ (f : Activation) (i : intent) (fs : path), authorize f.layoutOf (effective (rescope f (hideChild f.current))) i (.Via 0 fs) = none := Core0.ChildLast.dead_name

theorem parent_exact_type : ∀ (f : Activation) (i : intent) (n : Nat) (fs : path), authorize f.layoutOf (effective (rescope f (hideChild f.current))) i (.Via (n+1) fs) =
      authorize f.layoutOf (effective f) i (.Via n fs) := Core0.ChildLast.parent_exact

theorem name_distinct : name.Child ≠ name.Parent := by intro h; cases h

theorem parent_eq : parent =
    (.Via 1 []) := rfl

theorem assign_eq (a : access) (z : Int) : assign a z =
    (.assign a (.atom (.lit (.int z)))) := rfl

theorem read_eq (a : access) : read a =
    (.atom (.copyInt a)) := rfl

theorem receiver0_eq (a b : Int) (last : name) : receiver0 a b last =
    (let child := assign via a
      let body : Core2.Statement := match last with
        | .Parent => .seq (.borrow .Exclusive via child) (.seq (assign via b) (.eval (read via)))
        | .Child => .borrow .Exclusive via (.seq child (.seq (assign parent b) (.eval (read via))))
      ⟨[(.byMut, intTy)], .owned intTy, [], body, .returnOwned (read via)⟩) := rfl

theorem source_eq (a b : Int) (last : name) : source a b last =
    (⟨[receiver0 a b last], .eval (.call 0 [lend])⟩) := rfl

theorem drive_zero (c : Core2.Config) : drive 0 c = none := rfl

theorem drive_succ (n : Nat) (c : Core2.Config) : drive (n+1) c =
    (match Core2.advance c with | .more j => drive n j | out => some out) := by rw [drive]; cases Core2.advance c <;> rfl

theorem put_int_eq (dst : access) (z : Int) : put_int dst z =
    (.assign dst (.lit (.int z))) := rfl

theorem lower_eq (a b : Int) (last : name) : lower a b last =
    (⟨[(receiver0 a b last, 1)], ([.eval (.call 0 [lend]) .give, .borrow .Exclusive via 2,
        .perform (put_int via a) 3,
        (match last with | .Parent => .endChild 4 | .Child => .perform (put_int parent b) 5),
        .perform (put_int parent b) 5,
        .eval (read (match last with | .Child => via | .Parent => parent)) (.ignore 6),
        .eval (read parent) .give] : List Node).get?, fun _ => none⟩) := rfl

theorem agrees_type : ∀ (initial_value a b : Int) (last : name) (fails : Nat → Bool), let M := [occupied (.int initial_value)]
    let N := [occupied (.int b)]
    drive 80 (Core2.start (source a b last) M) = some (match last with
      | .Parent => .done N | .Child => .wrong) ∧
    run (lower a b last) fails M = some (match last with
      | .Parent => .done (.int b) N [] | .Child => .wrong) := Core0.ChildLast.agrees

theorem accepted_type : ∀ (a b : Int), certified (lower a b .Parent) intResult 0 full := Core0.ChildLast.accepted

theorem rejected_type : ∀ (a b : Int) (post : Value → Facts → Prop), ¬ certified (lower a b .Child) post 0 full := Core0.ChildLast.rejected

theorem retirement_eq (release : Bool) : retirement release =
    (graph [.openRegion .block 1, .declare 0 2,
      .perform (.watchMut 0 x []) 3, if release then .perform (.lastMut 0) 4 else ret, ret]) := rfl

theorem live_retirement_type : ∀ (post : Value → Facts → Prop), ¬ certified (retirement false) post 0 full := Core0.ChildLast.live_retirement

theorem released_retirement_type : run (retirement true) never initial =
    some (.done (.int 7) [.int none] []) := Core0.ChildLast.released_retirement

theorem retirement_checks_type : certified (retirement true) (fun _ F => F = [.int false]) 0 full := Core0.ChildLast.retirement_checks

theorem outer_eq : outer =
    (extend emptyScope (Core1.lendGrant .Exclusive x [])) := rfl

theorem base_eq : base =
    (⟨Core1.mainLayout, outer, [], Live.empty⟩) := rfl

theorem inner_eq : inner =
    (openRegion base .block (extend outer (Core1.lendGrant .Exclusive (fieldPlace .Snd) [0]))) := rfl

theorem after_eq : after =
    (rescope inner (hideChild outer)) := rfl

theorem projected_write_blocked_type : authorize Core1.mainLayout (effective inner) .Change (.Via 1 [.Snd]) = none := Core0.ChildLast.projected_write_blocked

theorem projected_write_restored_type : endChild inner = some after ∧ after.regions = inner.regions ∧
    authorize Core1.mainLayout (effective after) .Change (.Via 1 [.Snd]) =
      some (fieldPlace .Snd, [0]) ∧ endChild after = none := Core0.ChildLast.projected_write_restored

theorem projected_eq (release : Bool) : projected release =
    (graph [.borrow .Exclusive (.Owner x) 1,
      .borrow .Exclusive (.Via 0 [.Snd]) 2, .perform (put_int via 9) 3,
      if release then .endChild 4 else .perform (put_int (.Via 1 [.Snd]) 8) 5,
      .perform (put_int (.Via 1 [.Snd]) 8) 5, ret]) := rfl

theorem projected_pair_type : run (projected true) never pairStore =
    some (.done (.int 7) [occupied (.record (.int 3) (.int 8))] []) ∧
    run (projected false) never pairStore = some .wrong := Core0.ChildLast.projected_pair

theorem stale_child_type : ∀ (post : Value → Facts → Prop), ¬ certified
    (graph [.borrow .Exclusive (.Owner x) 1, .borrow .Exclusive via 2,
      .endChild 3, .eval (read via) .give]) post 0 full := Core0.ChildLast.stale_child

theorem pending_cleanup_type : ∀ (post : Value → Facts → Prop), ¬ certified
    (graph [.borrow .Exclusive (.Owner x) 1, .borrow .Exclusive via 2,
      .defer [.hook 7] 3, .endChild 4, ret]) post 0 full := Core0.ChildLast.pending_cleanup

theorem certificate_iff_type : ∀ (z a b : Int) (last : name), (∃ M, drive 80 (Core2.start (source a b last) [occupied (.int z)]) = some (.done M)) ↔
    (∃ post, certified (lower a b last) post 0 full) := Core0.ChildLast.certificate_iff

theorem audited_eq : Core0.ChildLastAssumptions.audited =
    PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (Core0.ChildLast.release_fresh) Core0.ChildLast.dead_name)
    Core0.ChildLast.parent_exact) Core0.ChildLast.agrees)
    Core0.ChildLast.accepted) Core0.ChildLast.rejected)
    Core0.ChildLast.live_retirement) Core0.ChildLast.released_retirement)
    Core0.ChildLast.retirement_checks) Core0.ChildLast.projected_write_blocked)
    Core0.ChildLast.projected_write_restored) Core0.ChildLast.projected_pair)
    Core0.ChildLast.stale_child) Core0.ChildLast.pending_cleanup)
    Core0.ChildLast.certificate_iff := rfl

end Core0.ChildLast.Contracts
