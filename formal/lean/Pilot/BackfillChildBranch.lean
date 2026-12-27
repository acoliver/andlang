import Pilot.BackfillChildLast
import Pilot.BackfillModules

set_option autoImplicit false
set_option maxHeartbeats 12000000
namespace Core0.ChildBranch
open Pilot.Memory Pilot.Ownership CallGraph CallCases ChildLast

def receiver (yes no b : Int) : Core2.Definition :=
  ⟨[(.byMut, intTy)], .owned intTy, [],
    .seq (.borrow .Exclusive via (.branch (read via) (assign via yes) (assign via no)))
      (assign via b), .returnOwned (read via)⟩
def lexical (yes no b : Int) : Core2.Program := ⟨[receiver yes no b], .eval (.call 0 [lend])⟩
def edge (release : Bool) : Node := if release then .endChild 7 else .perform (.assert true) 7
def branch (yes no b : Int) (nonzero zero : Bool) : Program :=
  ⟨[(receiver yes no b, 1)], ([.eval (.call 0 [lend]) .give, .borrow .Exclusive via 2,
    .eval (read via) (.test 3 5), .perform (put_int via yes) 4, edge nonzero,
    .perform (put_int via no) 6, edge zero, .perform (put_int parent b) 8,
    .eval (read parent) .give] : List Node).get?, fun _ => none⟩

def livePrefix : Nat → Program → (Nat → Bool) → Control → Store → Effects.Trace →
    Option (Control × Store × Effects.Trace)
  | 0, _, _, k, M, log => some (k, M, log)
  | n+1, g, fails, k, M, log => match Effects.execute fails (decode g k) M log with
    | .more N t j => livePrefix n g fails j N t
    | _ => none

theorem prefix_reached (fuel : Nat) (g : Program) (fails : Nat → Bool) (k : Control) (M : Store)
    (log : Effects.Trace) (j : Control) (N : Store) (t : Effects.Trace) :
    livePrefix fuel g fails k M log = some (j,N,t) → Effects.Reaches (decode g) fails k M log j N t := by
  induction fuel generalizing k M log with
  | zero => intro h; cases h; exact .here _ _ _
  | succ n ih =>
    rw [livePrefix]
    split
    · rename_i e
      exact fun h => .step _ _ _ _ _ _ _ _ _ e (ih _ _ _ h)
    · intro h; cases h

theorem continuePrefix {n : Nat} {g : Program} {fails : Nat → Bool} {k j : Control}
    {M N : Store} {l t : Effects.Trace} (m : Nat) (path : livePrefix n g fails k M l = some (j,N,t)) :
    livePrefix (n+m) g fails k M l = livePrefix m g fails j N t := by
  induction n generalizing k M l with
  | zero => cases path; rw [Nat.zero_add]
  | succ n ih =>
    rw [livePrefix] at path
    rw [Nat.succ_add, livePrefix]
    split at path
    · exact ih path
    · cases path

theorem observePrefix {n : Nat} {g : Program} {fails : Nat → Bool} {k j : Control}
    {M N : Store} {l t : Effects.Trace} (m : Nat) (path : livePrefix n g fails k M l = some (j,N,t)) :
    Effects.observe fails (decode g) (n+m) k M l = Effects.observe fails (decode g) m j N t := by
  induction n generalizing k M l with
  | zero => cases path; rw [Nat.zero_add]
  | succ n ih =>
    rw [livePrefix] at path
    rw [Nat.succ_add, Effects.observe]
    split at path
    · rename_i h; rw [h]; exact ih path
    · cases path

-- Keep the saved receiver intact. Only the current activation changes at the edge.
private abbrev saved (yes no b : Int) : List Saved :=
  [⟨(CallGraph.start 0).here, receiver yes no b, gs, .give⟩]

private abbrev child : Activation :=
  let c := Core2.calleeScope Core2.emptyScope gs
  openRegion ⟨⟨1, [.byMut]⟩, c, [], Live.empty⟩ .block (Core2.extend c (Core1.lendGrant .Exclusive x [0]))

private abbrev joinedFrame (release : Bool) :=
  if release then rescope child (hideChild (Core2.calleeScope Core2.emptyScope gs)) else child

private abbrev slots (z : Int) := [occupied (.int z), emptyCells intTy]

private abbrev writing (yes no b : Int) (release : Bool) : Control :=
  ⟨joinedFrame release, saved yes no b, .install parent (.int b) [] (.jobs [] [] (.atPc 8))⟩

private theorem permission (release : Bool) :
    Core2.authorize (joinedFrame release).layoutOf (Core2.protect (effective (joinedFrame release)) [])
      .Change parent = (if release then some (x,[0]) else none) := by
  cases release <;> rfl

private theorem choose (yes no b : Int) (nz ze : Bool) (z : Int) (fails : Nat → Bool) :
    livePrefix 8 (branch yes no b nz ze) fails (CallGraph.start 0) [occupied (.int z)] [] =
      some (⟨child, saved yes no b, .atPc (if z == 0 then 5 else 3)⟩, slots z, []) := rfl

private theorem putChild (yes no b : Int) (nz ze : Bool) (z : Int) (fails : Nat → Bool) :
    livePrefix 4 (branch yes no b nz ze) fails
      ⟨child, saved yes no b, .atPc (if z == 0 then 5 else 3)⟩ (slots z) [] =
    some (⟨child, saved yes no b, .atPc (if z == 0 then 6 else 4)⟩,
      slots (if z == 0 then no else yes), []) := by
  cases (z == 0) <;> rfl

private theorem crossEdge (yes no b : Int) (nz ze : Bool) (z : Int) (fails : Nat → Bool) :
    let release := if z == 0 then ze else nz
    let M := slots (if z == 0 then no else yes)
    livePrefix (if release then 3 else 5) (branch yes no b nz ze) fails
      ⟨child, saved yes no b, .atPc (if z == 0 then 6 else 4)⟩ M [] =
      some (writing yes no b release, M, []) := by
  dsimp only
  cases (z == 0)
  · cases nz <;> rfl
  · cases ze <;> rfl

private theorem toWrite (yes no b : Int) (nz ze : Bool) (z : Int) (fails : Nat → Bool) :
    let release := if z == 0 then ze else nz
    livePrefix (8 + (4 + (if release then 3 else 5))) (branch yes no b nz ze) fails
      (CallGraph.start 0) [occupied (.int z)] [] =
      some (writing yes no b release, slots (if z == 0 then no else yes), []) := by
  intro release
  rw [continuePrefix (4 + (if release then 3 else 5)) (choose yes no b nz ze z fails),
    continuePrefix (if release then 3 else 5) (putChild yes no b nz ze z fails)]
  exact crossEdge yes no b nz ze z fails

private theorem finishWrite (yes no b : Int) (nz ze release : Bool) (w : Int) (fails : Nat → Bool) :
    Effects.observe fails (decode (branch yes no b nz ze)) (if release then 65 else 63)
      (writing yes no b release) (slots w) [] =
      some (if release then .done (.int b) [occupied (.int b)] [] else .wrong) := by
  cases release <;> rfl

private theorem sourceDone (yes no b z : Int) :
    drive 80 (Core2.start (lexical yes no b) [occupied (.int z)]) = some (.done [occupied (.int b)]) := by
  let c := Core2.calleeScope Core2.emptyScope gs
  let k := Core2.Config.running [receiver yes no b] (slots z) ⟨1, [.byMut]⟩
    (Core2.extend c (Core1.lendGrant .Exclusive x [0]))
    (.run (if z == 0 then assign via no else assign via yes)
      (.endScope c (.next (assign via b) (.endBody (.returnOwned (read via))))))
    [⟨Core1.mainLayout, Core2.emptyScope, .value (.discard .stop)⟩]
  change drive 71 k = _
  dsimp only [k]
  cases (z == 0) <;> rfl

private theorem parentPre (yes no b : Int) :
    Effects.pre intResult (decode (branch yes no b true true)) 51
      ⟨joinedFrame true, saved yes no b, .atPc 7⟩ (full ++ [.int false]) := by
  refine ⟨full, [.int false], intTy, [.int false], rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  intro w _ hw
  change w = .int b at hw
  subst w
  refine ⟨full, [.int false], [.int false], rfl, rfl, ⟨⟨x, [0], rfl⟩,
    .via (p := x) (via := [0]) rfl ⟨.int true, rfl, rfl, rfl⟩⟩, ?_⟩
  refine ⟨full, [.int false], intTy, [.int false], rfl, rfl,
    ⟨rfl, .copy (p := x) (via := [0]) rfl rfl⟩, ?_⟩
  intro r hr _
  obtain ⟨_, rfl⟩ := Modules.intForm r hr
  exact ⟨Nat.le_succ 1, rfl, rfl⟩

private theorem stepPre {g : Program} {k j : Control} {n : Nat} {F : Facts}
    (row : decode g k = .next j) (h : Effects.pre intResult (decode g) n j F) :
    Effects.pre intResult (decode g) (n+1) k F := by
  rw [Effects.pre, row]; exact h

private theorem writePre (yes no b w : Int) (pc : Nat)
    (edgeRow : decode (branch yes no b true true) ⟨child, saved yes no b, .atPc pc⟩ =
      .next ⟨joinedFrame true, saved yes no b, .atPc 7⟩) :
    Effects.pre intResult (decode (branch yes no b true true)) 55
      ⟨child, saved yes no b, .jobs [put_int via w] [] (.atPc pc)⟩ (full ++ [.int false]) := by
  refine ⟨full, [.int false], intTy, [.int false], rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  intro u _ hu
  change u = .int w at hu
  subst u
  refine ⟨full, [.int false], [.int false], rfl, rfl, ⟨⟨x, [1,0], rfl⟩,
    .via (p := x) (via := [1,0]) rfl ⟨.int true, rfl, rfl, rfl⟩⟩, ?_⟩
  exact stepPre rfl (stepPre edgeRow (parentPre yes no b))

private theorem armPre (yes no b : Int) (takeZero : Bool) :
    Effects.pre intResult (decode (branch yes no b true true)) 56
      ⟨child, saved yes no b, .atPc (if takeZero then 5 else 3)⟩ (full ++ [.int false]) := by
  cases takeZero
  · exact stepPre rfl (writePre yes no b yes 4 rfl)
  · exact stepPre rfl (writePre yes no b no 6 rfl)

private theorem deliverPre (yes no b : Int) (v : Value) (hv : shape v = intTy) :
    Effects.pre intResult (decode (branch yes no b true true)) 57
      ⟨child, saved yes no b, .deliver v (.test 3 5)⟩ (full ++ [.int false]) := by
  obtain ⟨z, rfl⟩ := Modules.intForm v hv
  exact stepPre rfl (armPre yes no b (z == 0))

private theorem testPre (yes no b : Int) :
    Effects.pre intResult (decode (branch yes no b true true)) 59
      ⟨child, saved yes no b, .atPc 2⟩ (full ++ [.int false]) := by
  refine stepPre (j := ⟨child, saved yes no b, .compute (read via) (.test 3 5)⟩) rfl ?_
  refine ⟨full, [.int false], intTy, [.int false], rfl, rfl,
    ⟨rfl, .copy (p := x) (via := [1,0]) rfl rfl⟩, ?_⟩
  intro v hv _
  exact deliverPre yes no b v hv

theorem branch_certified (yes no b : Int) : certified (branch yes no b true true) intResult 0 full := by
  apply finiteEntry _ _ _ _ 64
  refine ⟨viewInputs, viewInputs, trivial, All₂.cons (.int (by intro h; cases h)) .nil,
    ⟨.int true, rfl, rfl⟩, ?_⟩
  exact testPre yes no b

theorem outcomes (yes no b : Int) (nonzero zero : Bool) (z : Int) (fails : Nat → Bool) :
    let M := [occupied (.int z)]
    let N := [occupied (.int b)]
    drive 80 (Core2.start (lexical yes no b) M) = some (.done N) ∧
    run (branch yes no b nonzero zero) fails M =
      some (if (if z == 0 then zero else nonzero) then .done (.int b) N [] else .wrong) := by
  refine ⟨sourceDone yes no b z, ?_⟩
  let release := if z == 0 then zero else nonzero
  have fuel : 80 = 8 + (4 + (if release then 3 else 5)) + (if release then 65 else 63) := by
    cases release <;> rfl
  unfold run
  rw [fuel, observePrefix (if release then 65 else 63) (toWrite yes no b nonzero zero z fails)]
  exact finishWrite yes no b nonzero zero release _ fails

theorem integer_matches (z : Int) : Matches full [occupied (.int z)] :=
  All₂.cons (.int (fun _ => ⟨z, rfl⟩)) .nil

theorem releases_required (yes no b : Int) (nonzero zero : Bool) (post : Value → Facts → Prop) :
    certified (branch yes no b nonzero zero) post 0 full → nonzero = true ∧ zero = true := by
  intro h
  have safe (z : Int) (bad : run (branch yes no b nonzero zero) never [occupied (.int z)] = some .wrong) : False :=
    graphSafety _ _ _ _ h never 80 _ .wrong (integer_matches z) bad
  constructor
  · cases nonzero
    · exact False.elim (safe 1 (outcomes yes no b false zero 1 never).2)
    · rfl
  · cases zero
    · exact False.elim (safe 0 (outcomes yes no b nonzero false 0 never).2)
    · rfl

theorem certificate_iff_both (yes no b : Int) (nonzero zero : Bool) :
    (∃ post, certified (branch yes no b nonzero zero) post 0 full) ↔ nonzero = true ∧ zero = true := by
  constructor
  · rintro ⟨post, h⟩
    exact releases_required yes no b nonzero zero post h
  · rintro ⟨rfl, rfl⟩
    exact ⟨intResult, branch_certified yes no b⟩

theorem join_write (yes no b : Int) (nonzero zero : Bool) (z : Int) (fails : Nat → Bool) :
    let g := branch yes no b nonzero zero
    let released := if z == 0 then zero else nonzero
    let written := if z == 0 then no else yes
    ∃ k i c next, Effects.Reaches (decode g) fails (CallGraph.start 0) [occupied (.int z)] [] k
      [occupied (.int written), emptyCells intTy] [] ∧
      decode g k = .write i c parent (.int b) next ∧
      Core2.authorize i c .Change parent = (if released then some (x,[0]) else none) := by
  intro g released written
  refine ⟨writing yes no b released, (joinedFrame released).layoutOf,
    Core2.protect (effective (joinedFrame released)) [],
    ⟨joinedFrame released, saved yes no b, .jobs [] [] (.atPc 8)⟩, ?_, rfl, permission released⟩
  exact prefix_reached _ _ _ _ _ _ _ _ _ (toWrite yes no b nonzero zero z fails)

end Core0.ChildBranch
