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

-- Named states keep each step small. Both arms share the tail after the release.
private def callerStack (yes no b : Int) : List Saved :=
  [⟨(CallGraph.start 0).here, receiver yes no b, gs, .give⟩]
private def calleeScope := Core2.calleeScope Core2.emptyScope gs
private def childFrame (yes no b : Int) : Activation :=
  ⟨Core2.calleeLayout 1 (receiver yes no b),
    Core2.extend calleeScope (Core1.lendGrant .Exclusive x [0]),
    [⟨.block, calleeScope, []⟩], Live.empty⟩
private def releasedFrame (yes no b : Int) : Activation :=
  rescope (childFrame yes no b) (hideChild calleeScope)

private theorem nextPre {g : Program} {n : Nat} {k j : Control} {F : Facts}
    (e : decode g k = .next j) (h : Effects.pre intResult (decode g) n j F) :
    Effects.pre intResult (decode g) (n+1) k F := by
  rw [Effects.pre, e]; exact h

private theorem joinReturn (yes no b : Int) (n : Nat) :
    Effects.pre intResult (decode (branch yes no b true true)) (n+20)
      ⟨releasedFrame yes no b, callerStack yes no b, .atPc 7⟩ (full ++ [.int false]) := by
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

private theorem nonzeroArm (yes no b : Int) (n : Nat) :
    Effects.pre intResult (decode (branch yes no b true true)) (n+30)
      ⟨childFrame yes no b, callerStack yes no b, .atPc 3⟩ (full ++ [.int false]) := by
  refine ⟨full, [.int false], intTy, [.int false], rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  intro u _ hu
  change u = .int yes at hu
  subst u
  refine ⟨full, [.int false], [.int false], rfl, rfl, ⟨⟨x, [1,0], rfl⟩,
    .via (p := x) (via := [1,0]) rfl ⟨.int true, rfl, rfl, rfl⟩⟩, ?_⟩
  change Effects.pre intResult (decode (branch yes no b true true)) (n+27)
    ⟨childFrame yes no b, callerStack yes no b, .jobs [] [] (.atPc 4)⟩ (full ++ [.int false])
  refine nextPre (j := ⟨childFrame yes no b, callerStack yes no b, .atPc 4⟩) rfl ?_
  refine nextPre (j := ⟨releasedFrame yes no b, callerStack yes no b, .atPc 7⟩) rfl ?_
  exact joinReturn yes no b (n+5)

private theorem zeroArm (yes no b : Int) (n : Nat) :
    Effects.pre intResult (decode (branch yes no b true true)) (n+30)
      ⟨childFrame yes no b, callerStack yes no b, .atPc 5⟩ (full ++ [.int false]) := by
  refine ⟨full, [.int false], intTy, [.int false], rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  intro u _ hu
  change u = .int no at hu
  subst u
  refine ⟨full, [.int false], [.int false], rfl, rfl, ⟨⟨x, [1,0], rfl⟩,
    .via (p := x) (via := [1,0]) rfl ⟨.int true, rfl, rfl, rfl⟩⟩, ?_⟩
  change Effects.pre intResult (decode (branch yes no b true true)) (n+27)
    ⟨childFrame yes no b, callerStack yes no b, .jobs [] [] (.atPc 6)⟩ (full ++ [.int false])
  refine nextPre (j := ⟨childFrame yes no b, callerStack yes no b, .atPc 6⟩) rfl ?_
  refine nextPre (j := ⟨releasedFrame yes no b, callerStack yes no b, .atPc 7⟩) rfl ?_
  exact joinReturn yes no b (n+5)

theorem branch_certified (yes no b : Int) : certified (branch yes no b true true) intResult 0 full := by
  apply finiteEntry _ _ _ _ 64
  refine ⟨viewInputs, viewInputs, trivial, All₂.cons (.int (by intro h; cases h)) .nil,
    ⟨.int true, rfl, rfl⟩, ?_⟩
  refine ⟨full, [.int false], intTy, [.int false], rfl, rfl,
    ⟨rfl, .copy (p := x) (via := [1,0]) rfl rfl⟩, ?_⟩
  intro v hv unused
  obtain ⟨z, rfl⟩ := Modules.intForm v hv
  cases z <;> rename_i n <;> cases n
  · change Effects.pre intResult (decode (branch yes no b true true)) 57
      ⟨childFrame yes no b, callerStack yes no b, .deliver (.int (.ofNat 0)) (.test 3 5)⟩
      (full ++ [.int false])
    refine nextPre (j := ⟨childFrame yes no b, callerStack yes no b, .atPc 5⟩) rfl ?_
    exact zeroArm yes no b 26
  · rename_i m
    change Effects.pre intResult (decode (branch yes no b true true)) 57
      ⟨childFrame yes no b, callerStack yes no b, .deliver (.int (.ofNat (m+1))) (.test 3 5)⟩
      (full ++ [.int false])
    refine nextPre (j := ⟨childFrame yes no b, callerStack yes no b, .atPc 3⟩) rfl ?_
    exact nonzeroArm yes no b 26
  · change Effects.pre intResult (decode (branch yes no b true true)) 57
      ⟨childFrame yes no b, callerStack yes no b, .deliver (.int (.negSucc 0)) (.test 3 5)⟩
      (full ++ [.int false])
    refine nextPre (j := ⟨childFrame yes no b, callerStack yes no b, .atPc 3⟩) rfl ?_
    exact nonzeroArm yes no b 26
  · rename_i m
    change Effects.pre intResult (decode (branch yes no b true true)) 57
      ⟨childFrame yes no b, callerStack yes no b, .deliver (.int (.negSucc (m+1))) (.test 3 5)⟩
      (full ++ [.int false])
    refine nextPre (j := ⟨childFrame yes no b, callerStack yes no b, .atPc 3⟩) rfl ?_
    exact nonzeroArm yes no b 26

theorem outcomes (yes no b : Int) (nonzero zero : Bool) (z : Int) (fails : Nat → Bool) :
    let M := [occupied (.int z)]
    let N := [occupied (.int b)]
    drive 80 (Core2.start (lexical yes no b) M) = some (.done N) ∧
    run (branch yes no b nonzero zero) fails M =
      some (if (if z == 0 then zero else nonzero) then .done (.int b) N [] else .wrong) := by
  cases z <;> rename_i n <;> cases n
  all_goals cases nonzero <;> cases zero <;> exact ⟨rfl, rfl⟩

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

theorem join_write (yes no b : Int) (nonzero zero : Bool) (z : Int) (fails : Nat → Bool) :
    let g := branch yes no b nonzero zero
    let released := if z == 0 then zero else nonzero
    let written := if z == 0 then no else yes
    ∃ k i c next, Effects.Reaches (decode g) fails (CallGraph.start 0) [occupied (.int z)] [] k
      [occupied (.int written), emptyCells intTy] [] ∧
      decode g k = .write i c parent (.int b) next ∧
      Core2.authorize i c .Change parent = (if released then some (x,[0]) else none) := by
  cases z <;> rename_i n <;> cases n <;> cases nonzero <;> cases zero
  all_goals
    first
    | refine ⟨_, _, _, _, prefix_reached 15 _ _ _ _ _ _ _ _ rfl, rfl, rfl⟩
    | refine ⟨_, _, _, _, prefix_reached 17 _ _ _ _ _ _ _ _ rfl, rfl, rfl⟩

end Core0.ChildBranch
