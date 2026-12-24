import Pilot.BackfillIndex
import Pilot.BackfillIndexSoundness

set_option autoImplicit false

namespace Core0.IndexExamples
open Core2.Index Pilot.Ownership
open Core1 (lendGrant Passing)
open Core0 (intTy)

def root : place := (0, [])
def xs : place := (0, [.Fst])
def ys : place := (0, [.Snd])
def D : Context := ⟨[xs, ys], Core2.emptyScope⟩
def initial : Heap := fun _ => [7, 9]
def execute (args : Inputs) (ops : List Op) :=
  run (Nat.succ ops.length) args (runConfig initial [] ops [])

def twoReads : List Op :=
  [.bind .Shared xs 0, .bind .Shared xs 1, .copy 1, .copy 0, .end, .end]

theorem bothShared : check D [] twoReads = true := by rfl
theorem exactOffsets :
    match execute (fun i => i) twoReads with
    | .done _ [9, 7] => True
    | _ => False := by exact True.intro

theorem atLength : execute (fun i => 2 * i) twoReads = .bounds xs 2 2 [] := by rfl
theorem emptyCollection :
    check D [] [.replace xs [], .bind .Shared xs 0, .end] = true ∧
    execute (fun _ => 0) [.replace xs [], .bind .Shared xs 0, .end] = .bounds xs 0 0 [] := by
  exact ⟨rfl, rfl⟩
theorem sharedThenWriter :
    check D [] [.bind .Shared xs 0, .bind .Exclusive xs 1, .end, .copy 0, .end] = false := by rfl
theorem writerThenReader :
    check D [] [.bind .Exclusive xs 0, .bind .Shared xs 1, .end, .store 0 4, .end] = false := by rfl
theorem twoWriters :
    check D [] [.bind .Exclusive xs 0, .bind .Exclusive xs 1, .end, .store 0 4, .end] = false := by rfl
theorem sharedIsReadOnly : check D [] [.bind .Shared xs 0, .store 0 4, .end] = false := by rfl

def stale : List Op := [.bind .Shared xs 0, .replace xs [], .copy 0, .end]
theorem rejectStale : check D [] stale = false := by rfl
theorem staleIsWrong : execute (fun _ => 0) stale = .wrong := by rfl
theorem afterEnd : check D [] [.bind .Shared xs 0, .copy 0, .end, .replace xs []] = true := by rfl
theorem expiredName : check D [] [.bind .Shared xs 0, .end, .copy 0] = false := by rfl

def siblings : List Op :=
  [.bind .Shared ys 0, .bind .Exclusive xs 1, .store 0 42, .copy 0, .end,
   .bind .Shared xs 0, .copy 0, .end, .replace xs [], .copy 0, .end]
theorem siblingAllowed : check D [] siblings = true := by rfl
theorem onlySelectedElementChanges :
    match execute (fun i => i) siblings with
    | .done _ [7, 7, 42] => True
    | _ => False := by exact True.intro

def old := Core2.extend Core2.emptyScope (Core1.lendGrant .Exclusive root [])
theorem ambientParentBlocksIndex :
    check ⟨[xs], old⟩ [] [.bind .Shared xs 0, .end] = false := by rfl
theorem pendingReaderBlocksIndexWrite :
    check ⟨[xs], Core2.protect Core2.emptyScope [(.Shared, root)]⟩
      [] [.bind .Exclusive xs 0, .end] = false := by rfl

def heldView := Core2.Index.protectMask Core2.emptyScope [((.Shared, xs), 1)]
theorem indexedBlocksParent :
    Core2.authorize Core1.mainLayout heldView .Change (.Owner root) = none := by rfl
theorem indexedAllowsSibling :
    Core2.authorize Core1.mainLayout heldView .Change (.Owner ys) = some (ys, []) := by rfl
theorem olderNameCannotBypassMask :
    Core2.authorize Core1.mainLayout (Core2.Index.protectMask old [((.Shared, xs), 1)])
      .Change (.Via 0 [.Fst]) = none := by rfl
theorem receiverCannotActivateOverIndex :
    Core2.reserve Core1.mainLayout heldView true [] [(Core1.Passing.byMut, intTy)]
      [.lend (.Owner root)] = none := by rfl

theorem undeclaredBind : check D [] [.bind .Shared root 0, .end] = false := by rfl
theorem undeclaredReplace : check D [] [.replace root []] = false := by rfl

end Core0.IndexExamples
