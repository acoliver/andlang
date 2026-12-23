import Pilot.BackfillCore1Soundness
import Pilot.BackfillCore2Soundness
import Pilot.BackfillArgumentThird

/- Statement contracts for safety and argument loan theorems. `Replay.lean` requires
   theorem names only, so each proposition is restated here from the Rocq
   source and `lake build` fails if the theorem no longer proves it.
   `example` adds no constant, so nothing here counts as another theorem. -/

set_option autoImplicit false

example : ∀ {initial reachable : Core1.Config},
    Core1.wellTyped initial → Core1.Reaches initial reachable →
    Core1.wellTyped reachable ∧
      ((∃ M, Core1.advance reachable = .done M) ∨
        (∃ next, Core1.step reachable next)) :=
  @Core1.core1_safety

example : ∀ {initial reachable : Core2.Config},
    Core2.wellTyped initial → Core2.Reaches initial reachable →
    Core2.wellTyped reachable ∧
      ((∃ M, Core2.advance reachable = .done M) ∨
        (∃ next, Core2.step reachable next)) :=
  @Core2.core2_safety

/- The protection and rejection results of the argument loan files, restated
   from `ArgumentLoan.v`, `ArgumentArity.v`, `NestedTake.v` and
   `ArgumentThird.v`. -/
section Arguments
open Core2 Core2.Examples Core2.ArgumentLoan Pilot.Ownership Pilot.Memory
open Core0 (Facts)
open Core1 (Passing Formals Grant Layout)

example : ∀ (I : Layout) (C : Scope) (ps : Formals) (args : List Argument) (L : loans)
    (gs : List (Option Grant)) (g : Grant),
    reserve I C true [] ps args = some (L,gs) → some g ∈ gs →
    (∀ a p via, authorize I (protect C L) .Change a = some (p,via) →
      overlaps p g.target = false) ∧
    (∀ p t P F G, atomType I (protect C L) P F (.move p) t G →
      overlaps (Core1.localPlace I p) g.target = false) :=
  Core2.ArgumentLoan.argumentProtected

example : ∀ (T : Table) (I : Layout) (C : Scope) (P F : Facts) (ps : Formals)
    (args : List Argument) (G : Facts) (L : loans) (gs : List (Option Grant)) (g : Grant)
    (f : Nat) (inner : List Argument) (d : Definition) (t : Ty) (a : access),
    reserve I C true [] ps args = some (L,gs) → some g ∈ gs →
    ArgumentsType T I (protect C L) P F ps args G →
    Argument.takeExpr (.call f inner) ∈ args → T[f]? = some d →
    ((Passing.byMut,t), Argument.lend a) ∈ d.parameters.zip inner →
    ∃ p via, authorize I (protect C L) .Change a = some (p,via) ∧
      overlaps p g.target = false :=
  Core2.ArgumentArity.nestedMutDisjoint

example : ∀ (F G : Facts) (ps : Formals) (args : List Argument), mutate ∈ args →
    ¬ operands F ((.byBorrow,pairTy) :: ps) (.lend nameXs :: args) G :=
  Core2.ArgumentArity.sharedWriterAnyArity

example : ∀ F : Facts,
    ¬ programType (Core2.NestedTake.exampleProgram Core2.Examples.xs) F :=
  Core2.NestedTake.sameRootRejected

example : ∀ (T : Table) (I : Layout) (C : Scope) (P F : Facts) (ps : Formals)
    (args : List Argument) (G : Facts) (L : loans) (gs : List (Option Grant)) (g : Grant)
    (f : Nat) (a : access) (rest : List Argument) (d : Definition) (t : Ty) (more : Formals),
    reserve I C true [] ps args = some (L,gs) → some g ∈ gs →
    ArgumentsType T I (protect C L) P F ps args G →
    Argument.takeExpr (.call f (.lend a :: rest)) ∈ args →
    T[f]? = some d → d.parameters = (.byMut,t) :: more →
    ∃ p via, Core1.authorize I C.granted .Change a = some (p,via) ∧
      overlaps p g.target = false :=
  Core2.ArgumentThird.nestedChangeDisjoint

example : ∀ (F : Facts) (c d : Int),
    ¬ programType (Core2.ArgumentThird.thirdExample Core2.Examples.xs c d) F :=
  Core2.ArgumentThird.thirdSameRootRejected

end Arguments
