import Pilot.BackfillLowerCore

set_option autoImplicit false
namespace Core0.LowerCore.Contracts
open CallGraph
open Core2 (Statement)

theorem halt_eq : halt = .eval (.atom (.lit (.unit ()))) .give := rfl

theorem build_eq (s : Statement) (base out : Nat) : build s base out =
    match s with
    | .skip => some (out,[])
    | .eval (.atom e) => some (base,[.eval (.atom e) (.ignore out)])
    | .assign a (.atom e) => some (base,[.eval (.atom e) (.store a out)])
    | .seq l r =>
      match build r base out with
      | none => none
      | some (m,b) => match build l (base+b.length) m with
        | none => none
        | some (p,a) => some (p,b++a)
    | .branch (.atom e) l r =>
      match build l base.succ out with
      | none => none
      | some (y,a) => match build r (base.succ+a.length) out with
        | none => none
        | some (n,b) => some (base,.eval (.atom e) (.test y n)::(a++b))
    | .loop (.atom e) b =>
      match build b base.succ base with
      | some (p,a) => some (base,.eval (.atom e) (.test p out)::a)
      | none => none
    | .borrow m src b =>
      match build b base.succ base with
      | some (p,a) => some (base.succ+a.length,.fallTo out::(a++[.borrow m src p]))
      | none => none
    | _ => none := by
  cases s with
  | skip | refCall => rfl
  | eval v | assign _ v => cases v <;> rfl
  | seq l r =>
    simp only [build]
    split <;> rename_i firstEq <;> rw [firstEq] <;> try rfl
    split <;> rename_i eq <;> simp only [bind, Option.bind,eq] <;> rfl
  | branch v l r =>
    cases v with
    | call => rfl
    | atom =>
      simp only [build]
      split <;> rename_i firstEq <;> rw [firstEq] <;> try rfl
      split <;> rename_i eq <;> simp only [bind, Option.bind,eq] <;> rfl
  | loop v b =>
    cases v with
    | call => rfl
    | atom => simp only [build]; split <;> rename_i eq <;> rw [eq] <;> rfl
  | borrow _ _ b => simp only [build]; split <;> rename_i eq <;> rw [eq] <;> rfl

theorem lower_eq (s) : lower s = match build s 1 0 with
    | some (p,xs) => some (⟨[],(halt::xs).get?,fun _ => none⟩,p)
    | none => none := by unfold lower; cases build s 1 0 <;> rfl

theorem placed_cases (g : Program) (s p q) (h : Placed g s p q) (P : Statement → Nat → Nat → Prop)
    (empty : ∀ i, P .skip i i)
    (drop : ∀ e i j, g.code i = some (.eval (.atom e) (.ignore j)) → P (.eval (.atom e)) i j)
    (store : ∀ a e i j, g.code i = some (.eval (.atom e) (.store a j)) → P (.assign a (.atom e)) i j)
    (seq : ∀ a b i m j, Placed g a i m → Placed g b m j → P (.seq a b) i j)
    (branch : ∀ e a b i y n j, g.code i = some (.eval (.atom e) (.test y n)) →
      Placed g a y j → Placed g b n j → P (.branch (.atom e) a b) i j)
    (loop : ∀ e b i y j, g.code i = some (.eval (.atom e) (.test y j)) →
      Placed g b y i → P (.loop (.atom e) b) i j)
    (borrow : ∀ m a b i y z j, g.code i = some (.borrow m a y) → Placed g b y z →
      g.code z = some (.fallTo j) → P (.borrow m a b) i j) : P s p q := by
  cases h with
  | empty => exact empty _
  | discarded _ _ _ h => exact drop _ _ _ h
  | stored _ _ _ _ h => exact store _ _ _ _ h
  | sequence _ _ _ _ _ l r => exact seq _ _ _ _ _ l r
  | branch _ _ _ _ _ _ _ h l r => exact branch _ _ _ _ _ _ _ h l r
  | loop _ _ _ _ _ h b => exact loop _ _ _ _ _ h b
  | «scoped» _ _ _ _ _ _ _ h b e => exact borrow _ _ _ _ _ _ _ h b e

theorem contains_eq (g b xs) : contains g b xs =
    (∀ i x, List.get? xs i = some x → g.code (b+i) = some x) := rfl
theorem head_type : ∀ g b x xs, contains g b (x::xs) → g.code b = some x := head
theorem tail_type : ∀ g b x xs, contains g b (x::xs) → contains g b.succ xs := tail
theorem split_code_type : ∀ g b a c, contains g b (a++c) → contains g b a ∧ contains g (b+a.length) c := split_code
theorem built_type : ∀ g s base q p xs, build s base q = some (p,xs) →
    contains g base xs → Placed g s p q := built
theorem layout_ok_type : ∀ s g p, lower s = some (g,p) → g.code 0 = some halt ∧ Placed g s p 0 := layout_ok

end Core0.LowerCore.Contracts
