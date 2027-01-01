import Pilot.BackfillCore2Examples

/- `formal/theories/ArgumentLoan.v`: a planned lend protects its target while
   later owned operands evaluate. -/

set_option autoImplicit false

namespace Core2.ArgumentLoan
open Core2 Core2.Examples Pilot.Ownership Pilot.Memory
open Core0 (Facts intTy)
open Core1 (Formals Grant Layout mainLayout localPlace lendGrant)

/- A planned lend protects its physical target while owned operands
   evaluate. The nested call may itself be reserving a receiver. -/
theorem argumentProtected (I : Layout) (C : Scope) (ps : Formals) (args : List Argument)
    (L : loans) (gs : List (Option Grant)) (g : Grant)
    (plan : reserve I C true [] ps args = some (L,gs)) (entry : some g ∈ gs) :
    (∀ a p via, authorize I (protect C L) .Change a = some (p,via) →
      overlaps p g.target = false) ∧
    (∀ p t P F G, atomType I (protect C L) P F (.move p) t G →
      overlaps (localPlace I p) g.target = false) := by
  have locks := (reserveFootprints plan g entry).2
  have held : ∃ m, (m,g.target) ∈ (protect C L).pending := by
    cases locks with
    | inl h => exact ⟨_, List.mem_append.mpr (.inl h)⟩
    | inr h => exact ⟨_, List.mem_append.mpr (.inl h)⟩
  obtain ⟨m, held⟩ := held
  exact ⟨fun _ _ _ auth => authorizedPendingDisjoint (.inl rfl) auth held,
    fun _ _ _ _ _ typed => movingPendingDisjoint typed held⟩

/- Compare argument lists at the premises of `OwnParam_call_owned`. Reuse the
   typed len and writer of `Core2.Examples`. The outer result type is
   irrelevant to these premises. -/
def operands (F : Facts) (ps : Formals) (args : List Argument) (G : Facts) : Prop :=
  ∃ L gs, reserve mainLayout emptyScope true [] ps args = some (L,gs) ∧
    ArgumentsType defs mainLayout (protect emptyScope L) [] F ps args G

def borrowed : Formals := [(.byBorrow,pairTy), (.byTake,intTy)]
def mutate : Argument := .takeExpr (.call 2 [.lend nameXs])
def snapshot : Argument := .takeExpr (.atom (.copyInt (.Owner xsFirst)))

theorem sharedThenRead :
    operands initialFacts borrowed [.lend nameXs, .takeExpr lenXs] initialFacts :=
  ⟨receiverMask, [xsGrant .Shared, none], rfl,
    .lend (m := .Shared) rfl (.takeExpr rfl
      (.callOwned (d := len) (L := receiverMask) (gs := [xsGrant .Shared]) rfl rfl
        (.reserved rfl lenInputs) (.lend (m := .Shared) rfl .nil) lenInputs)
      .nil)⟩

theorem writerInputs : inputsOk initialFacts emptyScope writer [xsGrant .Exclusive] := by
  refine ⟨?_, ?_, ?_⟩
  · intro g member guard_ inside
    simp [calleeScope, Core2.emptyScope, Core1.calleeScope, Core1.emptyScope, xsGrant,
      Core1.install] at member
    subst g
    simp [lendGrant, xs] at inside
    subst inside
    exact (by decide : 0 < 1)
  · intro guard_ member; cases member
  · intro n pm t m found mode_
    match n with
    | 0 =>
      simp [writer] at found
      obtain ⟨rfl, rfl⟩ := found
      simp [Core1.loanMode] at mode_
      subst m
      exact ⟨_, [0], rfl, rfl, rfl, _, rfl, ⟨rfl, rfl⟩, rfl⟩
    | n+1 => simp [writer] at found

theorem copyThenWrite :
    operands initialFacts [(.byTake,intTy), (.byTake,intTy)] [snapshot, mutate]
      initialFacts :=
  ⟨[], [none, none], rfl,
    .takeExpr rfl (copyOwned (p := xsFirst) (via := []) rfl rfl)
      (.takeExpr rfl
        (.callOwned (d := writer) (L := receiverMask) (gs := [xsGrant .Exclusive]) rfl rfl
          (.reserved rfl writerInputs) (.lend (m := .Exclusive) rfl .nil) writerInputs)
        .nil)⟩

theorem sharedThenWriteRejected (G : Facts) :
    ¬ operands initialFacts borrowed [.lend nameXs, mutate] G := by
  intro ⟨_, _, plan, arguments⟩
  cases plan
  cases arguments with
  | lend _ rest =>
    cases rest with
    | takeExpr owned evaluated _ =>
      cases owned
      cases evaluated with
      | callOwned found _ plan _ _ =>
        cases found
        cases plan with
        | reserved plan _ => cases plan

/- Hold the source facts and signature fixed, changing only the moved root. -/
def twoPairs : Facts := initialFacts ++ initialFacts
def borrowTake : Formals := [(.byBorrow,pairTy), (.byTake,pairTy)]

theorem disjointMove :
    operands twoPairs borrowTake [.lend nameXs, .takeMove (1,[])]
      (initialFacts ++ [mark false pairTy]) :=
  ⟨receiverMask, [xsGrant .Shared, none], rfl,
    .lend (m := .Shared) rfl (.takeExpr rfl
      (.atom ⟨rfl, .move (old := mark true pairTy) rfl rfl ⟨rfl, rfl⟩ rfl⟩) .nil)⟩

theorem sharedThenMoveRejected (G : Facts) :
    ¬ operands twoPairs borrowTake [.lend nameXs, .takeMove xs] G := by
  intro ⟨_, _, plan, arguments⟩
  cases plan
  cases arguments with
  | lend _ rest =>
    cases rest with
    | takeExpr owned evaluated _ =>
      cases owned
      cases evaluated with
      | atom atom => cases atom.1

/- Observe the snapshot in the caller. The writer replaces xs with (10,11)
   before the outer function returns its first slot into xs.second. -/
def keepFirst : Definition :=
  ⟨[(.byTake,intTy), (.byTake,intTy)], .owned intTy, [], .skip,
    .returnOwned (.atom (.copyInt (.Owner (0,[]))))⟩

def copyProgram : Program :=
  ⟨[keepFirst, len, writer],
    .assign (.Owner (0,[.Snd])) (.call 0 [snapshot, mutate])⟩

theorem copyResult (a b : Int) :
    replay 40 (start copyProgram [occupied (pairVal a b)]) =
      .done [occupied (pairVal 10 a)] := by
  rfl

end Core2.ArgumentLoan
