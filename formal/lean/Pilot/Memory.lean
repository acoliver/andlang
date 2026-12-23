import Pilot.Loans

-- Core0.Syntax and Core0.Memory. Share projection and update between types,
-- runtime values, optional cells and the checker's initialization bits.
namespace Pilot.Memory
open Pilot.Ownership

universe u v

-- The payload universe is a parameter, as in the source. The domain stays `Type`
-- because a tree applies `F` only to `Int` and `Unit`.
inductive Tree (F : Type → Type u) : Type u where
  | int : F Int → Tree F
  | unit : F Unit → Tree F
  | record : Tree F → Tree F → Tree F

abbrev Ty := Tree (fun _ => Unit)
abbrev Value := Tree Id
abbrev Fact := Tree (fun _ => Bool)
abbrev Store := List (Tree Option)

variable {F : Type → Type u} {G : Type → Type v}

def treeMap (f : ∀ A, F A → G A) : Tree F → Tree G
  | .int x => .int (f _ x)
  | .unit x => .unit (f _ x)
  | .record l r => .record (treeMap f l) (treeMap f r)

def shape : Tree F → Ty := treeMap fun _ _ => ()
def mark (b : Bool) : Ty → Fact := treeMap fun _ _ => b
def emptyCells : Ty → Tree Option := treeMap fun _ _ => none
def occupied : Value → Tree Option := treeMap fun _ x => some x

def shapeEq : Ty → Ty → Bool
  | .int _, .int _ | .unit _, .unit _ => true
  | .record l r, .record a b => shapeEq l a && shapeEq r b
  | _, _ => false

def getFields {F : Type → Type u} : path → Tree F → Option (Tree F)
  | [], t => some t
  | .Fst :: p, .record l _ => getFields p l
  | .Snd :: p, .record _ r => getFields p r
  | _, _ => none

def setFields {F : Type → Type u} : path → Tree F → Tree F → Option (Tree F)
  | [], _, x => some x
  | .Fst :: p, .record l r, x => (setFields p l x).map (fun a => .record a r)
  | .Snd :: p, .record l r, x => (setFields p r x).map (.record l)
  | _, _, _ => none

def replaceLocal {A : Type u} : Nat → List A → A → Option (List A)
  | _, [], _ => none
  | 0, _ :: rest, x => some (x :: rest)
  | n+1, a :: rest, x => (replaceLocal n rest x).map (a :: ·)

def get {F : Type → Type u} (xs : List (Tree F)) (p : place) := xs[p.1]?.bind (getFields p.2)
def put {F : Type → Type u} (xs : List (Tree F)) (p : place) (new : Tree F) := do
  let old ← xs[p.1]?
  let t ← setFields p.2 old new
  replaceLocal p.1 xs t

inductive TreeRel (R : ∀ A, F A → G A → Prop) : Tree F → Tree G → Prop
  | int {x y} : R Int x y → TreeRel R (.int x) (.int y)
  | unit {x y} : R Unit x y → TreeRel R (.unit x) (.unit y)
  | record {l a r b} : TreeRel R l a → TreeRel R r b → TreeRel R (.record l r) (.record a b)

inductive All₂ {A : Type u} {B : Type v} (R : A → B → Prop) : List A → List B → Prop
  | nil : All₂ R [] []
  | cons {x y xs ys} : R x y → All₂ R xs ys → All₂ R (x::xs) (y::ys)

abbrev MemRel (R : ∀ A, F A → G A → Prop) := All₂ (TreeRel R)

theorem shapeEqRefl (t : Ty) : shapeEq t t = true := by
  induction t <;> simp_all [shapeEq]

variable {R : ∀ A, F A → G A → Prop} {t x t' : Tree F} {u y : Tree G}
variable {xs xs' : List (Tree F)} {ys : List (Tree G)}

theorem relatedShape (h : TreeRel R t u) : shape t = shape u := by
  unfold shape
  induction h <;> simp_all [treeMap]

theorem relatedNth {A : Type u} {B : Type v} {r : A → B → Prop} {as : List A} {bs : List B}
    {n : Nat} {a : A} (h : All₂ r as bs) (atN : as[n]? = some a) :
    ∃ b, bs[n]? = some b ∧ r a b := by
  induction h generalizing n with
  | nil => simp at atN
  | cons head _ ih =>
    cases n with
    | zero => simp at atN ⊢; subst a; exact head
    | succ n => simp at atN ⊢; exact ih (n := n) atN

theorem relatedGetFields {p : path} (h : TreeRel R t u) (atP : getFields p t = some x) :
    ∃ y, getFields p u = some y ∧ TreeRel R x y := by
  induction p generalizing t u with
  | nil => simp [getFields] at atP; subst x; exact ⟨_, rfl, h⟩
  | cons f p ih =>
    cases h <;> cases f <;> simp [getFields] at atP ⊢
    all_goals apply ih _ atP; assumption

theorem relatedGet {p : place} (h : MemRel R xs ys) (atP : get xs p = some x) :
    ∃ y, get ys p = some y ∧ TreeRel R x y := by
  unfold get at *
  cases e : xs[p.1]? with
  | none => simp [e] at atP
  | some a =>
    obtain ⟨b, eb, rel⟩ := relatedNth h e
    simp [e, eb] at atP ⊢
    exact relatedGetFields rel atP

theorem relatedSetFields {p : path} (h : TreeRel R t u) (v : TreeRel R x y)
    (update : setFields p t x = some t') :
    ∃ u', setFields p u y = some u' ∧ TreeRel R t' u' := by
  induction p generalizing t u t' with
  | nil => simp [setFields] at update; subst t'; exact ⟨_, rfl, v⟩
  | cons f p ih =>
    cases h with
    | int | unit => cases f <;> simp [setFields] at update
    | record left right =>
      cases f <;> simp [setFields] at update ⊢
      · obtain ⟨a, ha, rfl⟩ := update
        obtain ⟨b, hb, rel⟩ := ih left ha
        exact ⟨_, ⟨b,hb,rfl⟩, .record rel right⟩
      · obtain ⟨a, ha, rfl⟩ := update
        obtain ⟨b, hb, rel⟩ := ih right ha
        exact ⟨_, ⟨b,hb,rfl⟩, .record left rel⟩

theorem relatedReplaceLocal {A : Type u} {B : Type v} {r : A → B → Prop} {as out : List A} {bs : List B}
    {n : Nat} {a : A} {b : B} (h : All₂ r as bs) (v : r a b)
    (update : replaceLocal n as a = some out) :
    ∃ us, replaceLocal n bs b = some us ∧ All₂ r out us := by
  induction h generalizing n out with
  | nil => cases n <;> simp [replaceLocal] at update
  | cons head tail ih =>
    cases n with
    | zero =>
      simp [replaceLocal] at update
      subst out
      exact ⟨_, rfl, .cons v tail⟩
    | succ n =>
      simp [replaceLocal] at update ⊢
      obtain ⟨l, hl, rfl⟩ := update
      obtain ⟨m, hm, rel⟩ := ih hl
      exact ⟨_, ⟨m,hm,rfl⟩, .cons head rel⟩

theorem relatedPut {p : place} (h : MemRel R xs ys) (v : TreeRel R x y)
    (update : put xs p x = some xs') :
    ∃ ys', put ys p y = some ys' ∧ MemRel R xs' ys' := by
  unfold put at *
  cases e : xs[p.1]? with
  | none => simp [e] at update
  | some a =>
    obtain ⟨b, eb, rel⟩ := relatedNth h e
    cases set : setFields p.2 a x with
    | none => simp [e, set] at update
    | some a' =>
      obtain ⟨b', eb', rel'⟩ := relatedSetFields rel v set
      simp [e, set, eb, eb'] at update ⊢
      exact relatedReplaceLocal h rel' update

end Pilot.Memory
