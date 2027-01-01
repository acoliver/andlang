import Pilot.BackfillExclusiveLast

set_option autoImplicit false
set_option maxHeartbeats 2000000
namespace Core0.ChildLast
open Pilot.Memory Pilot.Ownership CallGraph CallCases LastCases
open Core2 (authorize extend emptyScope)

theorem release_fresh (f : Activation) (child : Core1.Grant) :
    endChild (openRegion f .block (extend f.current child)) =
      some (rescope (openRegion f .block (extend f.current child)) (hideChild f.current)) := by
  simp [endChild, openRegion, extend, Core1.extend]

theorem dead_name (f : Activation) (i : intent) (fs : path) :
    authorize f.layoutOf (effective (rescope f (hideChild f.current))) i (.Via 0 fs) = none := by
  simp [authorize, Core1.authorize, Core1.lookupGrant, effective, guarded, guarding, Core2.protect, rescope, hideChild]

theorem parent_exact (f : Activation) (i : intent) (n : Nat) (fs : path) :
    authorize f.layoutOf (effective (rescope f (hideChild f.current))) i (.Via (n+1) fs) =
      authorize f.layoutOf (effective f) i (.Via n fs) := by
  simp [authorize, Core1.authorize, Core1.lookupGrant, effective, guarded, guarding, Core2.protect, rescope, hideChild, Core1.permit]

inductive name where
  | Child
  | Parent

def parent : access := .Via 1 []
def assign (a : access) (z : Int) : Core2.Statement := .assign a (.atom (.lit (.int z)))
def read (a : access) : Core2.Expression := .atom (.copyInt a)

def receiver0 (a b : Int) (last : name) : Core2.Definition :=
  let child := assign via a
  let body : Core2.Statement := match last with
    | .Parent => .seq (.borrow .Exclusive via child) (.seq (assign via b) (.eval (read via)))
    | .Child => .borrow .Exclusive via (.seq child (.seq (assign parent b) (.eval (read via))))
  ⟨[(.byMut, intTy)], .owned intTy, [], body, .returnOwned (read via)⟩

def source (a b : Int) (last : name) : Core2.Program :=
  ⟨[receiver0 a b last], .eval (.call 0 [lend])⟩

def drive : Nat → Core2.Config → Option Core2.Outcome
  | 0, _ => none
  | n+1, c => match Core2.advance c with
    | .more j => drive n j
    | out => some out

def put_int (dst : access) (z : Int) : Job := .assign dst (.lit (.int z))
def lower (a b : Int) (last : name) : Program :=
  ⟨[(receiver0 a b last, 1)], ([.eval (.call 0 [lend]) .give, .borrow .Exclusive via 2,
    .perform (put_int via a) 3,
    (match last with | .Parent => .endChild 4 | .Child => .perform (put_int parent b) 5),
    .perform (put_int parent b) 5,
    .eval (read (match last with | .Child => via | .Parent => parent)) (.ignore 6),
    .eval (read parent) .give] : List Node).get?, fun _ => none⟩

theorem agrees (initial_value a b : Int) (last : name) (fails : Nat → Bool) :
    let M := [occupied (.int initial_value)]
    let N := [occupied (.int b)]
    drive 80 (Core2.start (source a b last) M) = some (match last with
      | .Parent => .done N | .Child => .wrong) ∧
    run (lower a b last) fails M = some (match last with
      | .Parent => .done (.int b) N [] | .Child => .wrong) := by
  cases last <;> exact ⟨rfl, rfl⟩

theorem accepted (a b : Int) : certified (lower a b .Parent) intResult 0 full := by
  apply finiteEntry _ _ _ _ 48
  refine ⟨viewInputs, viewInputs, trivial, All₂.cons (.int (by intro h; cases h)) .nil,
    ⟨.int true, rfl, rfl⟩, ?_⟩
  refine ⟨full, [.int false], intTy, [.int false], rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  intro v _ hv
  change v = .int a at hv
  subst v
  refine ⟨full, [.int false], [.int false], rfl, rfl, ⟨⟨x, [1,0], rfl⟩,
    .via (p := x) (via := [1,0]) rfl ⟨.int true, rfl, rfl, rfl⟩⟩, ?_⟩
  refine ⟨full, [.int false], intTy, [.int false], rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  intro w _ hw
  change w = .int b at hw
  subst w
  refine ⟨full, [.int false], [.int false], rfl, rfl, ⟨⟨x, [0], rfl⟩,
    .via (p := x) (via := [0]) rfl ⟨.int true, rfl, rfl, rfl⟩⟩, ?_⟩
  refine ⟨full, [.int false], intTy, [.int false], rfl, rfl,
    ⟨rfl, .copy (p := x) (via := [0]) rfl rfl⟩, ?_⟩
  intro _ _ _
  refine ⟨full, [.int false], intTy, [.int false], rfl, rfl,
    ⟨rfl, .copy (p := x) (via := [0]) rfl rfl⟩, ?_⟩
  intro z hz _
  cases z <;> try contradiction
  exact ⟨Nat.le_succ 1, rfl, rfl⟩

theorem rejected (a b : Int) (post : Value → Facts → Prop) :
    ¬ certified (lower a b .Child) post 0 full := noCertificate _ post rfl

def retirement (release : Bool) := graph [.openRegion .block 1, .declare 0 2,
  .perform (.watchMut 0 x []) 3, if release then .perform (.lastMut 0) 4 else ret, ret]

theorem live_retirement (post : Value → Facts → Prop) :
    ¬ certified (retirement false) post 0 full := noCertificate _ post rfl

theorem released_retirement : run (retirement true) never initial =
    some (.done (.int 7) [.int none] []) := rfl

theorem retirement_checks : certified (retirement true) (fun _ F => F = [.int false]) 0 full := by
  apply finiteEntry _ _ _ _ 30
  refine ⟨⟨.int true, rfl, rfl⟩, ⟨.int true, rfl, rfl⟩, ?_⟩
  refine ⟨[], full, intTy, full, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  intro _ _ _
  exact ⟨_, rfl, rfl⟩

def outer := extend emptyScope (Core1.lendGrant .Exclusive x [])
def base : Activation := ⟨Core1.mainLayout, outer, [], Live.empty⟩
def inner := openRegion base .block (extend outer (Core1.lendGrant .Exclusive (fieldPlace .Snd) [0]))
def after := rescope inner (hideChild outer)

theorem projected_write_blocked :
    authorize Core1.mainLayout (effective inner) .Change (.Via 1 [.Snd]) = none := rfl

theorem projected_write_restored :
    endChild inner = some after ∧ after.regions = inner.regions ∧
    authorize Core1.mainLayout (effective after) .Change (.Via 1 [.Snd]) =
      some (fieldPlace .Snd, [0]) ∧ endChild after = none := ⟨rfl, rfl, rfl, rfl⟩

def projected (release : Bool) := graph [.borrow .Exclusive (.Owner x) 1,
  .borrow .Exclusive (.Via 0 [.Snd]) 2, .perform (put_int via 9) 3,
  if release then .endChild 4 else .perform (put_int (.Via 1 [.Snd]) 8) 5,
  .perform (put_int (.Via 1 [.Snd]) 8) 5, ret]

theorem projected_pair : run (projected true) never pairStore =
    some (.done (.int 7) [occupied (.record (.int 3) (.int 8))] []) ∧
    run (projected false) never pairStore = some .wrong := ⟨rfl, rfl⟩

theorem stale_child (post : Value → Facts → Prop) : ¬ certified
    (graph [.borrow .Exclusive (.Owner x) 1, .borrow .Exclusive via 2,
      .endChild 3, .eval (read via) .give]) post 0 full := noCertificate _ post rfl

theorem pending_cleanup (post : Value → Facts → Prop) : ¬ certified
    (graph [.borrow .Exclusive (.Owner x) 1, .borrow .Exclusive via 2,
      .defer [.hook 7] 3, .endChild 4, ret]) post 0 full := noCertificate _ post rfl

theorem certificate_iff (z a b : Int) (last : name) :
    (∃ M, drive 80 (Core2.start (source a b last) [occupied (.int z)]) = some (.done M)) ↔
    (∃ post, certified (lower a b last) post 0 full) := by
  cases last with
  | Child =>
    constructor
    · rintro ⟨M, h⟩
      rw [(agrees z a b .Child never).1] at h
      cases h
    · rintro ⟨post, h⟩
      exact False.elim (rejected a b post h)
  | Parent => exact ⟨fun _ => ⟨intResult, accepted a b⟩, fun _ => ⟨_, (agrees z a b .Parent never).1⟩⟩

end Core0.ChildLast
