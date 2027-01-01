import Pilot.Captures

/- Independent checks of the capture API and safety contracts. -/
open Core0.Captures Pilot.Ownership

example : ∀ b, invoke b =
    match b with
    | .inspect n fs => .eval (.copyInt (.Via n fs))
    | .changeTo n fs z => .assign (.Via n fs) (.lit (.int z))
    | .both x y => .seq (invoke x) (invoke y) := by intro b; cases b <;> rfl

example : ∀ b uses, lower b uses =
    match uses with
    | [] => some .skip
    | u::us => do return .seq (← lowerUse b u) (← lower b us) := by
  intro b uses
  cases uses <;> rfl

example : ∀ outer f caps b uses h,
    closureType outer f caps b uses h =
      (Installs outer f caps ∧ bound caps.length b ∧
        (∃ g, Core0.StmtType (caps ++ outer) f (invoke b) g) ∧
        UsesType (caps ++ outer) b f uses h) := by
  intros; rfl

example : ∀ outer f caps s g, Installs outer f caps →
    Core0.StmtType (caps ++ outer) f s g → Core0.StmtType outer f (wrap caps s) g := by
  intro outer f caps s g installed typed
  exact wrapTyped installed typed
example : ∀ ls b f uses g, UsesType ls b f uses g →
    ∃ s, lower b uses = some s ∧ Core0.StmtType ls f s g := by
  intro ls b f uses g typed
  exact lowerTyped typed
example : ∀ ls b f uses g, UsesType ls b f uses g → Use.saveClosure ∉ uses := by
  intro ls b f uses g typed
  exact noEscape typed

example : ∀ outer f caps b uses h,
    Installs outer f caps → bound caps.length b →
    (∃ g, Core0.StmtType (caps ++ outer) f (invoke b) g) →
    UsesType (caps ++ outer) b f uses h →
    Use.saveClosure ∉ uses ∧
      ∃ s, lower b uses = some s ∧
        Core0.StmtType outer f (wrap caps s) h ∧
        ∀ m k c, Core0.Matches f m → Core0.Cont outer h k →
          Core0.Reaches (.run m outer (wrap caps s) k) c →
            Core0.wellTyped c ∧
              ((∃ n, Core0.advance c = .done n) ∨ (∃ d, Core0.step c d)) := by
  intro outer f caps b uses h installed bounded bodyTyped usesTyped
  exact captureSafety ⟨installed, bounded, bodyTyped, usesTyped⟩

example : ∀ caps b, bound caps.length b → Confined caps (invoke b) := by
  intro caps b bounded
  exact footprint caps b bounded
