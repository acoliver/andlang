import Pilot.BackfillArgumentLoan

/- `formal/theories/NestedTake.v`: a nested call that moves a pair while the
   outer call holds a shared lend. -/

set_option autoImplicit false

namespace Core2.NestedTake
open Core2 Core2.Examples Core2.ArgumentLoan Pilot.Ownership Pilot.Memory
open Core0 (Facts intTy)
open Core1 (Passing Formals Grant Layout mainLayout localPlace lendGrant)

/- The ownership shape of argument_take. The inner call moves a pair
   and returns its first field. The outer call reads the borrowed pair
   after the inner call returns. Both reads affect the caller's store. -/
def readInt (a : access) : Expression := .atom (.copyInt a)
def consume : Definition :=
  ⟨[(.byTake,pairTy)], .owned intTy, [], .skip,
    .returnOwned (readInt (.Owner xsFirst))⟩
def selectValue : Definition :=
  ⟨borrowed, .owned intTy, [], .skip,
    .returnIf (readInt (.Via 0 [.Fst]))
      (.returnOwned (readInt (.Owner (1,[]))))
      (.returnOwned (.atom (.lit (.int 0))))⟩
def functions2 : Table := [selectValue, consume]
def second : place := (1,[])
def nestedArg (p : place) : Argument := .takeExpr (.call 1 [.takeMove p])
def exampleProgram (p : place) : Program :=
  ⟨functions2, .assign (.Owner (0,[.Snd])) (.call 0 [.lend nameXs, nestedArg p])⟩

theorem readTyped (T : Table) (I : Layout) (C : Scope) (P F : Facts) (a : access) (p : place)
    (via : List Nat) (auth : authorize I C .Read a = some (p,via))
    (got : Pilot.Memory.get (P++F) p = some (.int true)) :
    ExprType T I C P F (readInt a) intTy F :=
  .atom ⟨by simp [atomAllowed, copyAllowed, auth], .copy (authorizeParts auth).1 got⟩

theorem readSlot (T : Table) (P : Facts) (C : Scope) (gs : List (Option Grant))
    (d : Definition) (p : place) (inputs : inputsOk P C d gs)
    (usable : Core1.localUsable (calleeLayout P.length d) .Read p = true)
    (got : Pilot.Memory.get (entryFacts d) p = some (.int true)) :
    ExprType T (calleeLayout P.length d) (calleeScope C gs) P (entryFacts d)
      (readInt (.Owner p)) intTy (entryFacts d) := by
  obtain ⟨bound, mask, _⟩ := inputs
  have fresh : P.length ≤ (localPlace (calleeLayout P.length d) p).1 := Nat.le_add_right _ _
  have permitted : Core1.permit (calleeScope C gs).granted .Read
      (localPlace (calleeLayout P.length d) p) [] = true :=
    Core1.freshPermitted bound fresh
  have raw : Core1.authorize (calleeLayout P.length d) (calleeScope C gs).granted .Read
      (.Owner p) = some (localPlace (calleeLayout P.length d) p, []) := by
    simp only [Core1.authorize, usable, permitted, Bool.and_self, if_true]
  have clear : clear_of .Read (localPlace (calleeLayout P.length d) p)
      (calleeScope C gs).pending = true := freshPending _ mask fresh
  refine readTyped _ _ _ _ _ _ (localPlace (calleeLayout P.length d) p) []
    (by simp only [authorize, raw, clear, if_true]) ?_
  rw [Core1.getLocalBase (I := calleeLayout P.length d) (P := P) _ _ rfl]
  exact got

theorem functionsTyped : tableType functions2 := by
  intro d member
  simp only [functions2, List.mem_cons, List.not_mem_nil, or_false] at member
  obtain rfl | rfl := member
  · refine ⟨trivial, ?_⟩
    intro P C gs inputs
    obtain ⟨g, via, _, _, auth, isReady⟩ := inputs.2.2 0 .byBorrow pairTy .Shared rfl rfl
    refine ⟨entryFacts selectValue, .skip,
      .tailIf (G := entryFacts selectValue) ?_ (.returnOwned (G := entryFacts selectValue) rfl ?_)
        (.returnOwned rfl (.atom ⟨rfl, .literal⟩))⟩
    · exact readTyped _ _ _ _ _ _ _ _ (authorizedViaField [.Fst] auth)
        (intReadyGet (readyAtAppend _
          (Core1.readySubplace (fs := [.Fst]) (u := intTy) isReady rfl)))
    · exact readSlot _ _ _ _ _ _ inputs rfl rfl
  · refine ⟨trivial, ?_⟩
    intro P C gs inputs
    exact ⟨entryFacts consume, .skip,
      .returnOwned (G := entryFacts consume) rfl (readSlot _ _ _ _ _ _ inputs rfl rfl)⟩

def afterMove : Facts := initialFacts ++ [mark false pairTy]
def outerGrants : List (Option Grant) := [xsGrant .Shared, none]

theorem outerInputs (t : Fact) :
    inputsOk (initialFacts ++ [t]) emptyScope selectValue outerGrants := by
  refine ⟨?_, ?_, ?_⟩
  · intro g member guard_ inside
    simp [calleeScope, Core2.emptyScope, Core1.calleeScope, Core1.emptyScope, outerGrants,
      xsGrant, Core1.install] at member
    subst g
    simp [lendGrant, Core2.Examples.xs] at inside
    subst inside
    exact (by decide : 0 < 2)
  · intro guard_ member; cases member
  · intro n pm u m found mode_
    match n with
    | 0 =>
      simp [selectValue, borrowed] at found
      obtain ⟨rfl, rfl⟩ := found
      simp [Core1.loanMode] at mode_
      subst m
      exact ⟨_, [0], rfl, rfl, rfl, _, rfl, ⟨rfl, rfl⟩, rfl⟩
    | 1 =>
      simp [selectValue, borrowed] at found
      obtain ⟨rfl, rfl⟩ := found
      simp [Core1.loanMode] at mode_
    | n+2 => simp [selectValue, borrowed] at found

theorem innerInputs (t : Fact) :
    inputsOk (initialFacts ++ [t]) (protect emptyScope receiverMask) consume [none] := by
  refine ⟨?_, ?_, ?_⟩
  · intro g member
    simp [calleeScope, protect, Core2.emptyScope, Core1.calleeScope, Core1.emptyScope,
      Core1.install] at member
  · intro guard_ member
    simp [protect, Core2.emptyScope, receiverMask] at member
    subst guard_
    exact (by decide : 0 < 2)
  · intro n pm u m found mode_
    match n with
    | 0 =>
      simp [consume] at found
      obtain ⟨rfl, rfl⟩ := found
      simp [Core1.loanMode] at mode_
    | n+1 => simp [consume] at found

theorem differentRootTyped : programType (exampleProgram second) twoPairs :=
  ⟨functionsTyped, afterMove,
    .assign (G := afterMove) (t := intTy)
      (.callOwned (d := selectValue) (L := receiverMask) (gs := outerGrants) rfl rfl
        (.reserved rfl (outerInputs (mark true pairTy)))
        (.lend (m := .Shared) rfl (.takeExpr rfl
          (.callOwned (d := consume) (L := []) (gs := [none]) rfl rfl
            (.reserved rfl (innerInputs (mark true pairTy)))
            (.takeExpr rfl
              (.atom ⟨rfl, .move (old := mark true pairTy) rfl rfl ⟨rfl, rfl⟩ rfl⟩) .nil)
            (innerInputs (mark false pairTy)))
          .nil))
        (outerInputs (mark false pairTy)))
      ⟨⟨_, [], rfl⟩, .owner (old := .int true) (via := []) rfl rfl rfl rfl⟩⟩

/- Invert both calls to the move itself. In particular, the rejection
   does not depend on the outer recheck after argument evaluation. -/
theorem sameRootRejected (F : Facts) : ¬ programType (exampleProgram xs) F := by
  intro ⟨_, G, typed⟩
  cases typed with
  | assign expr _ =>
    cases expr with
    | callOwned found _ plan arguments _ =>
      cases found
      cases plan with
      | reserved plan _ =>
        cases plan
        cases arguments with
        | lend _ rest =>
          cases rest with
          | takeExpr owned evaluated _ =>
            cases owned
            cases evaluated with
            | callOwned found _ plan arguments _ =>
              cases found
              cases plan with
              | reserved plan _ =>
                cases plan
                cases arguments with
                | takeExpr owned evaluated _ =>
                  cases owned
                  cases evaluated with
                  | atom atom =>
                    have disjoint :=
                      (argumentProtected mainLayout emptyScope borrowed
                        [.lend nameXs, nestedArg xs] receiverMask outerGrants
                        (lendGrant .Shared xs []) rfl (List.mem_cons_self _ _)).2
                        xs _ _ _ _ atom
                    cases disjoint

/- The shared pair survives, the consumed slot is empty, and the
   assignment to the shared pair is permitted only after the return. -/
theorem differentRootResult (a b c d : Int) :
    replay 48 (start (exampleProgram second)
      [occupied (pairVal a b), occupied (pairVal c d)]) =
    .done [occupied (pairVal a (if a == 0 then 0 else c)), emptyCells pairTy] := by
  cases a with
  | ofNat n => cases n <;> rfl
  | negSucc n => rfl

end Core2.NestedTake
