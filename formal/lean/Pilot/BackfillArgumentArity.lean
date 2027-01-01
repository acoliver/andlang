import Pilot.BackfillArgumentLoan

/- `formal/theories/ArgumentArity.v`: the protection argument for argument
   lists of any length. -/

set_option autoImplicit false

namespace Core2.ArgumentArity
open Core2 Core2.Examples Core2.ArgumentLoan Pilot.Ownership Pilot.Memory
open Core0 (Facts intTy)
open Core1 (Passing Formals Grant Layout loanMode mainLayout lendGrant)

/- Pair each actual lend with its own formal, even when a place occurs
   more than once. A successful plan contains its authorized grant. -/
theorem plannedLend (I : Layout) (C : Scope) (ps : Formals) (args : List Argument)
    (first : Bool) (seen L : loans) (gs : List (Option Grant)) (pm : Passing) (t : Ty)
    (a : access) (m : mode)
    (plan : reserve I C first seen ps args = some (L,gs))
    (paired : ((pm,t), Argument.lend a) ∈ ps.zip args) (mode_ : loanMode pm = some m) :
    ∃ p via, authorize I C (borrow_intent m) a = some (p,via) ∧
      some (lendGrant m p via) ∈ gs := by
  induction ps generalizing first seen args L gs with
  | nil => simp at paired
  | cons head ps ih =>
    obtain ⟨formal, ty⟩ := head
    cases args with
    | nil => simp at paired
    | cons arg args =>
      rw [List.zip_cons_cons, List.mem_cons] at paired
      cases k : loanMode formal with
      | some k' =>
        cases arg with
        | takeMove | takeLiteral | takeExpr => simp [reserve, k] at plan
        | lend src =>
          simp only [reserve, k] at plan
          cases auth : authorize I C (borrow_intent k') src with
          | none => simp [auth] at plan
          | some found =>
            obtain ⟨q, route⟩ := found
            cases clear : clear_of (borrow_intent k') q seen with
            | false => simp [auth, clear] at plan
            | true =>
              cases tail : reserve I C false ((k',q) :: seen) ps args with
              | none => simp [auth, clear, tail] at plan
              | some out =>
                obtain ⟨locks, rest⟩ := out
                simp [auth, clear, tail] at plan
                obtain ⟨rfl, rfl⟩ := plan
                cases paired with
                | inl here =>
                  cases here
                  rw [mode_] at k
                  cases k
                  exact ⟨q, route, auth, List.mem_cons_self _ _⟩
                | inr later =>
                  obtain ⟨p, via, ok, entry⟩ := ih _ _ _ _ _ tail later
                  exact ⟨p, via, ok, List.mem_cons_of_mem _ entry⟩
      | none =>
        cases arg with
        | lend src => simp [reserve, k] at plan
        | takeMove | takeLiteral | takeExpr =>
          simp only [reserve, k] at plan
          cases tail : reserve I C false seen ps args with
          | none => simp [tail] at plan
          | some out =>
            obtain ⟨locks, rest⟩ := out
            simp [tail] at plan
            obtain ⟨rfl, rfl⟩ := plan
            cases paired with
            | inl here => cases here
            | inr later =>
              obtain ⟨p, via, ok, entry⟩ := ih _ _ _ _ _ tail later
              exact ⟨p, via, ok, List.mem_cons_of_mem _ entry⟩

/- Membership rather than a particular position: intervening arguments
   may change facts, but they cannot change the enclosing protection. -/
theorem ownedOperandTyped (T : Table) (I : Layout) (C : Scope) (P F : Facts) (ps : Formals)
    (args : List Argument) (G : Facts) (e : Expression)
    (typed : ArgumentsType T I C P F ps args G) (member : Argument.takeExpr e ∈ args) :
    ∃ U t V, ExprType T I C P U e t V := by
  induction args generalizing F ps with
  | nil => cases member
  | cons a args ih =>
    cases typed with
    | lend _ rest =>
      cases List.mem_cons.mp member with
      | inl bad => cases bad
      | inr later => exact ih _ _ rest later
    | takeExpr owned evaluated rest =>
      cases List.mem_cons.mp member with
      | inl same =>
        subst same
        cases owned
        exact ⟨_, _, _, evaluated⟩
      | inr later => exact ih _ _ rest later

/- Every directly nested call must reserve in the same protected scope,
   even though earlier operands may have changed the facts. -/
theorem operandReservation (T : Table) (I : Layout) (C : Scope) (P F : Facts) (ps : Formals)
    (args : List Argument) (G : Facts) (f : Nat) (inner : List Argument) (d : Definition)
    (typed : ArgumentsType T I C P F ps args G)
    (member : Argument.takeExpr (.call f inner) ∈ args) (lookup : T[f]? = some d) :
    ∃ L gs, reserve I C true [] d.parameters inner = some (L,gs) := by
  obtain ⟨_, _, _, evaluated⟩ := ownedOperandTyped _ _ _ _ _ _ _ _ _ typed member
  cases evaluated with
  | callOwned found _ plan _ _ =>
    rw [lookup] at found
    cases found
    cases plan with
    | reserved plan _ => exact ⟨_, _, plan⟩

theorem nestedMutDisjoint (T : Table) (I : Layout) (C : Scope) (P F : Facts) (ps : Formals)
    (args : List Argument) (G : Facts) (L : loans) (gs : List (Option Grant)) (g : Grant)
    (f : Nat) (inner : List Argument) (d : Definition) (t : Ty) (a : access)
    (plan : reserve I C true [] ps args = some (L,gs)) (entry : some g ∈ gs)
    (typed : ArgumentsType T I (protect C L) P F ps args G)
    (member : Argument.takeExpr (.call f inner) ∈ args) (lookup : T[f]? = some d)
    (mutLend : ((Passing.byMut,t), Argument.lend a) ∈ d.parameters.zip inner) :
    ∃ p via, authorize I (protect C L) .Change a = some (p,via) ∧
      overlaps p g.target = false := by
  obtain ⟨_, _, nested⟩ := operandReservation _ _ _ _ _ _ _ _ _ _ _ typed member lookup
  obtain ⟨p, via, auth, _⟩ :=
    plannedLend _ _ _ _ _ _ _ _ _ _ _ .Exclusive nested mutLend rfl
  exact ⟨p, via, auth, (argumentProtected _ _ _ _ _ _ _ plan entry).1 a p via auth⟩

/- Any intervening and trailing operands, any incoming and outgoing
   facts. The outer call has to keep its first shared lend. -/
theorem sharedWriterAnyArity (F G : Facts) (ps : Formals) (args : List Argument)
    (writes : mutate ∈ args) :
    ¬ operands F ((.byBorrow,pairTy) :: ps) (.lend nameXs :: args) G := by
  intro ⟨L, gs, plan, typed⟩
  obtain ⟨_, _, read_, entry⟩ :=
    plannedLend _ _ _ _ _ _ _ _ .byBorrow pairTy nameXs .Shared plan
      (List.mem_cons_self _ _) rfl
  cases read_
  obtain ⟨_, _, write_, apart⟩ :=
    nestedMutDisjoint defs _ _ _ _ _ _ _ _ _ _ 2 [.lend nameXs] writer pairTy nameXs
      plan entry typed (List.mem_cons_of_mem _ writes) rfl (List.mem_cons_self _ _)
  have raw := (authorizeParts write_).1
  cases raw
  cases apart

/- Keep a third, non-call operand in both cases. Only the nested
   callee changes, from a writer to a reader of the same pair. -/
def threeSlots : Formals := borrowed ++ [(.byTake,pairTy)]
def extra : Argument := .takeLiteral (pairVal 3 4)

theorem threeSlotWriter (G : Facts) :
    ¬ operands initialFacts threeSlots [.lend nameXs, mutate, extra] G :=
  sharedWriterAnyArity _ _ _ _ (List.mem_cons_self _ _)

theorem threeSlotReader :
    operands initialFacts threeSlots [.lend nameXs, .takeExpr lenXs, extra] initialFacts :=
  ⟨receiverMask, [xsGrant .Shared, none, none], rfl,
    .lend (m := .Shared) rfl (.takeExpr rfl
      (.callOwned (d := len) (L := receiverMask) (gs := [xsGrant .Shared]) rfl rfl
        (.reserved rfl lenInputs) (.lend (m := .Shared) rfl .nil) lenInputs)
      (.takeExpr rfl (.atom ⟨rfl, .literal⟩) .nil))⟩

/- The mutable lend is between two owned arguments, not a receiver.
   Only its root changes between the two cases. -/
def middleArgs (p : place) : List Argument :=
  [.takeLiteral (.int 1), .lend (.Owner p), .takeLiteral (.int 2)]
def middleSlots : Formals :=
  [(.byBorrow,pairTy), (.byTake,shape (F := Id) (.unit ())), (.byTake,pairTy)]
def middleCall (p : place) : List Argument :=
  [.lend nameXs, .takeExpr (.call 3 (middleArgs p)), extra]

theorem middleConflict (F G : Facts) : ¬ operands F middleSlots (middleCall xs) G := by
  intro ⟨_, _, plan, typed⟩
  cases plan
  obtain ⟨_, _, auth, apart⟩ :=
    nestedMutDisjoint defs mainLayout emptyScope [] F middleSlots (middleCall xs) G
      receiverMask [xsGrant .Shared, none, none] (lendGrant .Shared xs []) 3 (middleArgs xs)
      lateMut pairTy nameXs rfl (List.mem_cons_self _ _) typed
      (List.mem_cons_of_mem _ (List.mem_cons_self _ _)) rfl
      (List.mem_cons_of_mem _ (List.mem_cons_self _ _))
  have raw := (authorizeParts auth).1
  cases raw
  cases apart

theorem middleDisjoint : operands twoPairs middleSlots (middleCall (1,[])) twoPairs := by
  have inputs : inputsOk twoPairs (protect emptyScope receiverMask) lateMut
      [none, some (lendGrant .Exclusive (1,[]) []), none] := by
    refine ⟨?_, ?_, ?_⟩
    · intro g member guard_ inside
      simp [calleeScope, protect, Core2.emptyScope, Core1.calleeScope, Core1.emptyScope,
        Core1.install] at member
      subst g
      simp [lendGrant] at inside
      subst inside
      exact (by decide : 1 < 2)
    · intro guard_ member
      simp [protect, Core2.emptyScope, receiverMask] at member
      subst guard_
      exact (by decide : 0 < 2)
    · intro n pm t m found mode_
      match n with
      | 0 =>
        simp [lateMut] at found
        obtain ⟨rfl, rfl⟩ := found
        simp [Core1.loanMode] at mode_
      | 1 =>
        simp [lateMut] at found
        obtain ⟨rfl, rfl⟩ := found
        simp [Core1.loanMode] at mode_
        subst m
        exact ⟨_, [0], rfl, rfl, rfl, _, rfl, ⟨rfl, rfl⟩, rfl⟩
      | 2 =>
        simp [lateMut] at found
        obtain ⟨rfl, rfl⟩ := found
        simp [Core1.loanMode] at mode_
      | n+3 => simp [lateMut] at found
  exact ⟨receiverMask, [xsGrant .Shared, none, none], rfl,
    .lend (m := .Shared) rfl (.takeExpr rfl
      (.callOwned (d := lateMut) (L := [(.Exclusive,(1,[]))])
        (gs := [none, some (lendGrant .Exclusive (1,[]) []), none]) rfl rfl
        (.reserved rfl inputs)
        (.takeExpr rfl (.atom ⟨rfl, .literal⟩)
          (.lend (m := .Exclusive) rfl (.takeExpr rfl (.atom ⟨rfl, .literal⟩) .nil)))
        inputs)
      (.takeExpr rfl (.atom ⟨rfl, .literal⟩) .nil))⟩

end Core2.ArgumentArity
