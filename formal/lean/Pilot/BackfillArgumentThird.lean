import Pilot.BackfillArgumentArity
import Pilot.BackfillNestedTake

/- `formal/theories/ArgumentThird.v`: a third owned operand after a nested
   writer, and the sequenced repair of the overlapping case. -/

set_option autoImplicit false

namespace Core2.ArgumentThird
open Core2 Core2.Examples Core2.ArgumentLoan Core2.ArgumentArity Core2.NestedTake
  Pilot.Ownership Pilot.Memory
open Core0 (Facts intTy)
open Core1 (Passing Formals Grant Layout mainLayout lendGrant)

/- Every directly nested call taking a mutable first parameter must
   resolve its operand to a place disjoint from every planned lend.
   Neither argument list is restricted to two operands. -/
theorem nestedChangeDisjoint (T : Table) (I : Layout) (C : Scope) (P F : Facts)
    (ps : Formals) (args : List Argument) (G : Facts) (L : loans) (gs : List (Option Grant))
    (g : Grant) (f : Nat) (a : access) (rest : List Argument) (d : Definition) (t : Ty)
    (more : Formals)
    (plan : reserve I C true [] ps args = some (L,gs)) (granted_ : some g ∈ gs)
    (typed : ArgumentsType T I (protect C L) P F ps args G)
    (member : Argument.takeExpr (.call f (.lend a :: rest)) ∈ args)
    (lookup : T[f]? = some d) (params : d.parameters = (.byMut,t) :: more) :
    ∃ p via, Core1.authorize I C.granted .Change a = some (p,via) ∧
      overlaps p g.target = false := by
  have mutLend : ((Passing.byMut,t), Argument.lend a) ∈
      d.parameters.zip (.lend a :: rest) := by
    rw [params]
    exact List.mem_cons_self _ _
  obtain ⟨p, via, auth, apart⟩ :=
    nestedMutDisjoint _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ plan granted_ typed member lookup mutLend
  exact ⟨p, via, (authorizeParts auth).1, apart⟩

/- The third argument owns a pair independently of either caller root.
   The outer call reads it only if the borrowed first field is nonzero. -/
def thirdOuter : Definition :=
  ⟨[(.byBorrow,pairTy), (.byTake,intTy), (.byTake,pairTy)], .owned intTy, [], .skip,
    .returnIf (.atom (.copyInt (.Via 0 [.Fst])))
      (.returnOwned (.atom (.copyInt (.Owner (2,[.Fst])))))
      (.returnOwned (.atom (.lit (.int 0))))⟩
def thirdFunctions : Table := [thirdOuter, writer]
def secondRoot : place := (1,[])
def thirdGrants : List (Option Grant) := [xsGrant .Shared, none, none]
def thirdWriter (p : place) : Argument := .takeExpr (.call 1 [.lend (.Owner p)])
def storeThird (e : Expression) (c d : Int) : Statement :=
  .assign (.Owner (0,[.Snd]))
    (.call 0 [.lend nameXs, .takeExpr e, .takeLiteral (pairVal c d)])
def thirdExample (p : place) (c d : Int) : Program :=
  ⟨thirdFunctions, storeThird (.call 1 [.lend (.Owner p)]) c d⟩

theorem thirdOuterTyped : functionType thirdFunctions thirdOuter := by
  refine ⟨trivial, ?_⟩
  intro P C gs inputs
  obtain ⟨g, via, _, _, auth, isReady⟩ := inputs.2.2 0 .byBorrow pairTy .Shared rfl rfl
  refine ⟨entryFacts thirdOuter, .skip,
    .tailIf (G := entryFacts thirdOuter) ?_ (.returnOwned (G := entryFacts thirdOuter) rfl ?_)
      (.returnOwned rfl (.atom ⟨rfl, .literal⟩))⟩
  · exact readTyped _ _ _ _ _ _ _ _ (authorizedViaField [.Fst] auth)
      (intReadyGet (readyAtAppend _
        (Core1.readySubplace (fs := [.Fst]) (u := intTy) isReady rfl)))
  · exact readSlot _ _ _ _ _ _ inputs rfl rfl

theorem thirdFunctionsTyped : tableType thirdFunctions := by
  intro d member
  simp only [thirdFunctions, List.mem_cons, List.not_mem_nil, or_false] at member
  obtain rfl | rfl := member
  · exact thirdOuterTyped
  · exact writerTyped

theorem thirdOuterInputs : inputsOk twoPairs emptyScope thirdOuter thirdGrants := by
  refine ⟨?_, ?_, ?_⟩
  · intro g member guard_ inside
    simp [calleeScope, Core2.emptyScope, Core1.calleeScope, Core1.emptyScope, thirdGrants,
      xsGrant, Core1.install] at member
    subst g
    simp [lendGrant, Core2.Examples.xs] at inside
    subst inside
    exact (by decide : 0 < 2)
  · intro guard_ member; cases member
  · intro n pm t m found mode_
    match n with
    | 0 =>
      simp [thirdOuter] at found
      obtain ⟨rfl, rfl⟩ := found
      simp [Core1.loanMode] at mode_
      subst m
      exact ⟨_, [0], rfl, rfl, rfl, _, rfl, ⟨rfl, rfl⟩, rfl⟩
    | 1 =>
      simp [thirdOuter] at found
      obtain ⟨rfl, rfl⟩ := found
      simp [Core1.loanMode] at mode_
    | 2 =>
      simp [thirdOuter] at found
      obtain ⟨rfl, rfl⟩ := found
      simp [Core1.loanMode] at mode_
    | n+3 => simp [thirdOuter] at found

theorem secondWriterInputs :
    inputsOk twoPairs (protect emptyScope receiverMask) writer
      [some (lendGrant .Exclusive secondRoot [])] := by
  refine ⟨?_, ?_, ?_⟩
  · intro g member guard_ inside
    simp [calleeScope, protect, Core2.emptyScope, Core1.calleeScope, Core1.emptyScope,
      Core1.install] at member
    subst g
    simp [lendGrant, secondRoot] at inside
    subst inside
    exact (by decide : 1 < 2)
  · intro guard_ member
    simp [protect, Core2.emptyScope, receiverMask] at member
    subst guard_
    exact (by decide : 0 < 2)
  · intro n pm t m found mode_
    match n with
    | 0 =>
      simp [writer] at found
      obtain ⟨rfl, rfl⟩ := found
      simp [Core1.loanMode] at mode_
      subst m
      exact ⟨_, [0], rfl, rfl, rfl, _, rfl, ⟨rfl, rfl⟩, rfl⟩
    | n+1 => simp [writer] at found

theorem secondWriterTyped :
    ExprType thirdFunctions mainLayout (protect emptyScope receiverMask) [] twoPairs
      (.call 1 [.lend (.Owner secondRoot)]) intTy twoPairs :=
  .callOwned (d := writer) (L := [(.Shared,secondRoot)])
    (gs := [some (lendGrant .Exclusive secondRoot [])]) rfl rfl
    (.reserved rfl secondWriterInputs) (.lend (m := .Exclusive) rfl .nil) secondWriterInputs

theorem storeThirdTyped (e : Expression) (c d : Int)
    (operand : ExprType thirdFunctions mainLayout (protect emptyScope receiverMask) []
      twoPairs e intTy twoPairs) :
    StmtType thirdFunctions mainLayout emptyScope [] twoPairs (storeThird e c d) twoPairs :=
  .assign (G := twoPairs) (t := intTy)
    (.callOwned (d := thirdOuter) (L := receiverMask) (gs := thirdGrants) rfl rfl
      (.reserved rfl thirdOuterInputs)
      (.lend (m := .Shared) rfl (.takeExpr rfl operand
        (.takeExpr rfl (.atom ⟨rfl, .literal⟩) .nil)))
      thirdOuterInputs)
    ⟨⟨_, [], rfl⟩, .owner (old := .int true) (via := []) rfl rfl rfl rfl⟩

theorem thirdDisjointTyped (c d : Int) :
    programType (thirdExample secondRoot c d) twoPairs :=
  ⟨thirdFunctionsTyped, twoPairs, storeThirdTyped _ _ _ secondWriterTyped⟩

theorem thirdDisjointResult (a b c d u v : Int) :
    replay 48 (start (thirdExample secondRoot c d)
      [occupied (pairVal a b), occupied (pairVal u v)]) =
    .done [occupied (pairVal a (if a == 0 then 0 else c)), occupied (pairVal 10 11)] := by
  cases a with
  | ofNat n => cases n <;> rfl
  | negSucc n => rfl

/- The outer reservation itself succeeds for either writer target. Reject
   the overlapping case at argument typing, not by assuming a bad suffix. -/
theorem thirdPlan (p : place) (c d : Int) :
    CallPlan mainLayout emptyScope [] twoPairs thirdOuter
      [.lend nameXs, thirdWriter p, .takeLiteral (pairVal c d)] receiverMask thirdGrants :=
  .reserved rfl thirdOuterInputs

theorem thirdSameRootRejected (F : Facts) (c d : Int) :
    ¬ programType (thirdExample xs c d) F := by
  intro ⟨_, G, typed⟩
  cases typed with
  | assign expr _ =>
    cases expr with
    | callOwned found _ plan arguments _ =>
      cases found
      cases plan with
      | reserved plan _ =>
        cases plan
        obtain ⟨_, _, auth, apart⟩ :=
          nestedChangeDisjoint thirdFunctions mainLayout emptyScope [] F thirdOuter.parameters
            [.lend nameXs, thirdWriter xs, .takeLiteral (pairVal c d)] _ receiverMask
            thirdGrants (lendGrant .Shared xs []) 1 nameXs [] writer pairTy [] rfl
            (List.mem_cons_self _ _) arguments
            (List.mem_cons_of_mem _ (List.mem_cons_self _ _)) rfl rfl
        cases auth
        cases apart

/- Same-root repair: first save the nested result into a separate field.
   The read of this temporary is now the second operand, not the writer. -/
def saved : place := (1,[.Fst])
def sequenced (c d : Int) : Program :=
  ⟨thirdFunctions,
    .seq (.assign (.Owner saved) (.call 1 [.lend nameXs]))
      (storeThird (readInt (.Owner saved)) c d)⟩

theorem sequencedTyped (c d : Int) : programType (sequenced c d) twoPairs := by
  have inputs : inputsOk twoPairs emptyScope writer [xsGrant .Exclusive] := by
    refine ⟨?_, ?_, ?_⟩
    · intro g member guard_ inside
      simp [calleeScope, Core2.emptyScope, Core1.calleeScope, Core1.emptyScope, xsGrant,
        Core1.install] at member
      subst g
      simp [lendGrant, Core2.Examples.xs] at inside
      subst inside
      exact (by decide : 0 < 2)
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
  exact ⟨thirdFunctionsTyped, twoPairs,
    .seq (G := twoPairs)
      (.assign (G := twoPairs) (t := intTy)
        (.callOwned (d := writer) (L := receiverMask) (gs := [xsGrant .Exclusive]) rfl rfl
          (.reserved rfl inputs) (.lend (m := .Exclusive) rfl .nil) inputs)
        ⟨⟨_, [], rfl⟩, .owner (old := .int true) (via := []) rfl rfl rfl rfl⟩)
      (storeThirdTyped _ _ _ (readTyped _ _ _ _ _ _ saved [] rfl rfl))⟩

theorem sequencedResult (a b c d u v : Int) :
    replay 48 (start (sequenced c d)
      [occupied (pairVal a b), occupied (pairVal u v)]) =
    .done [occupied (pairVal 10 c), occupied (pairVal 0 v)] := by
  rfl

end Core2.ArgumentThird
