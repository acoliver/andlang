import Pilot.BackfillCallGraphProofs
import Pilot.BackfillLastCasesGraphs

set_option autoImplicit false
namespace Core0.LowerCore
open CallGraph
open Core2 (Statement)

def halt := Node.eval (.atom (.lit (.unit ()))) .give

def build : Statement → Nat → Nat → Option (Nat × List Node)
  | .skip, _, q => some (q, [])
  | .eval (.atom e), p, q => some (p, [.eval (.atom e) (.ignore q)])
  | .assign a (.atom e), p, q => some (p, [.eval (.atom e) (.store a q)])
  | .seq l r, p, q => do
    let (m,b) ← build r p q
    let (i,a) ← build l (p + b.length) m
    pure (i,b ++ a)
  | .branch (.atom e) l r, p, q => do
    let (y,a) ← build l (p+1) q
    let (n,b) ← build r (p+1+a.length) q
    pure (p,.eval (.atom e) (.test y n) :: (a ++ b))
  | .loop (.atom e) b, p, q => do
    let (i,a) ← build b (p+1) p
    pure (p,.eval (.atom e) (.test i q) :: a)
  | .borrow m src b, p, q => do
    let (i,a) ← build b (p+1) p
    pure (p+1+a.length,.fallTo q :: (a ++ [.borrow m src i]))
  | _, _, _ => none

def lower (s : Statement) : Option (Program × Nat) := do
  let (p,xs) ← build s 1 0
  pure (LastCases.graph (halt :: xs), p)

variable (g : Program)
inductive Placed : Statement → Nat → Nat → Prop
  | empty (q) : Placed .skip q q
  | discarded (e p q) : g.code p = some (.eval (.atom e) (.ignore q)) →
      Placed (.eval (.atom e)) p q
  | stored (a e p q) : g.code p = some (.eval (.atom e) (.store a q)) →
      Placed (.assign a (.atom e)) p q
  | sequence (a b p m q) : Placed a p m → Placed b m q → Placed (.seq a b) p q
  | branch (e a b p y n q) : g.code p = some (.eval (.atom e) (.test y n)) →
      Placed a y q → Placed b n q → Placed (.branch (.atom e) a b) p q
  | loop (e b p y q) : g.code p = some (.eval (.atom e) (.test y q)) →
      Placed b y p → Placed (.loop (.atom e) b) p q
  | scoped (m a b p y z q) : g.code p = some (.borrow m a y) → Placed b y z →
      g.code z = some (.fallTo q) → Placed (.borrow m a b) p q

def contains (base : Nat) (xs : List Node) :=
  ∀ i x, xs.get? i = some x → g.code (base+i) = some x

theorem head (b x xs) (h : contains g b (x::xs)) : g.code b = some x := h 0 x rfl

theorem tail (b x xs) (h : contains g b (x::xs)) : contains g (b+1) xs := by
  intro i v e
  rw [Nat.add_assoc, Nat.add_comm 1]
  exact h (i+1) v e

theorem split_code (b a c) (h : contains g b (a ++ c)) :
    contains g b a ∧ contains g (b+a.length) c := by
  induction a generalizing b with
  | nil =>
    refine ⟨?_, h⟩
    intro i v e
    cases i <;> cases e
  | cons x xs ih =>
    obtain ⟨l,r⟩ := ih _ (tail g b x (xs ++ c) h)
    constructor
    · intro i v e
      cases i with
      | zero => cases e; exact head g _ _ _ h
      | succ i =>
        rw [show b + i.succ = b + 1 + i by omega]
        exact l i v e
    · rw [List.length_cons, show b + (xs.length + 1) = b + 1 + xs.length by omega]
      exact r

theorem built (s base q p xs) (e : build s base q = some (p,xs)) (h : contains g base xs) :
    Placed g s p q := by
  induction s generalizing base q p xs with
  | skip => cases e; exact .empty _
  | eval a => cases a <;> cases e; exact .discarded _ _ _ (head g _ _ _ h)
  | assign a v => cases v <;> cases e; exact .stored _ _ _ _ (head g _ _ _ h)
  | seq a b left right =>
    rw [build] at e
    cases r : build b base q with
    | none => rw [r] at e; cases e
    | some t =>
      obtain ⟨m,ys⟩ := t
      rw [r] at e
      change (build a (base+ys.length) m).bind _ = _ at e
      cases l : build a (base+ys.length) m with
      | none => rw [l] at e; cases e
      | some t =>
        obtain ⟨i,zs⟩ := t
        rw [l] at e
        cases e
        obtain ⟨u,v⟩ := split_code g base ys zs h
        exact .sequence _ _ _ _ _ (left _ _ _ _ l v) (right _ _ _ _ r u)
  | branch v a b left right =>
    cases v with
    | call => cases e
    | atom t =>
      rw [build] at e
      cases l : build a (base+1) q with
      | none => rw [l] at e; cases e
      | some u =>
        obtain ⟨y,ys⟩ := u
        rw [l] at e
        change (build b (base+1+ys.length) q).bind _ = _ at e
        cases r : build b (base+1+ys.length) q with
        | none => rw [r] at e; cases e
        | some u =>
          obtain ⟨n,zs⟩ := u
          rw [r] at e
          cases e
          obtain ⟨u,v⟩ := split_code g _ ys zs (tail g _ _ _ h)
          exact .branch _ _ _ _ _ _ _ (head g _ _ _ h) (left _ _ _ _ l u) (right _ _ _ _ r v)
  | loop v b ih =>
    cases v with
    | call => cases e
    | atom t =>
      rw [build] at e
      cases r : build b (base+1) base with
      | none => rw [r] at e; cases e
      | some u =>
        obtain ⟨i,a⟩ := u
        rw [r] at e
        cases e
        exact .loop _ _ _ _ _ (head g _ _ _ h) (ih _ _ _ _ r (tail g _ _ _ h))
  | borrow m a b ih =>
    rw [build] at e
    cases r : build b (base+1) base with
    | none => rw [r] at e; cases e
    | some u =>
      obtain ⟨i,ys⟩ := u
      rw [r] at e
      cases e
      obtain ⟨u,v⟩ := split_code g _ ys _ (tail g _ _ _ h)
      exact .scoped _ _ _ _ _ _ _ (head g _ _ _ v) (ih _ _ _ _ r u) (head g _ _ _ h)
  | refCall => cases e

theorem layout_ok (s g p) (h : lower s = some (g,p)) :
    g.code 0 = some halt ∧ Placed g s p 0 := by
  unfold lower at h
  cases e : build s 1 0 with
  | none => rw [e] at h; cases h
  | some u =>
    obtain ⟨q,xs⟩ := u
    rw [e] at h
    cases h
    refine ⟨rfl, built _ _ _ _ _ _ e ?_⟩
    intro i x eq
    rw [Nat.add_comm]
    exact eq

end Core0.LowerCore
