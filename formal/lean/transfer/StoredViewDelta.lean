import Std

namespace StoredViewDelta

/-- Projection classifications have already been resolved by the type checker. -/
inductive Projection where
  | field (soleBorrowing : Bool)
  | index (isArray isSlice borrowList : Bool)
  | deref

def stepStores : Projection → Bool
  | .field sole => sole
  | .index arr isSlice list => arr || isSlice || list
  | .deref => false

def pathStores : List Projection → Bool
  | [] => true
  | p :: ps => stepStores p && pathStores ps

/-- The new alternative for a nonalias mutable binding. -/
def varBorrower (isVar isAlias oldEligible isArray hasScoped : Bool) : Bool :=
  isVar && !isAlias && (oldEligible || (isArray && hasScoped))

/-- The place's final type and the root classification are resolved inputs. -/
def storedRoot (isLocal isConst varEligible isAlias finalScoped : Bool)
    (path : List Projection) : Bool :=
  isLocal && (isConst || varEligible) && !isAlias && finalScoped && pathStores path

/-- The existing source, if present, takes priority. -/
def withStored (existing stored : Option Nat) : Option Nat :=
  match existing with
  | some n => some n
  | none => stored

def mutRead (varEligible borrowList borrowArray : Bool) : Bool :=
  varEligible && (borrowList || borrowArray)

theorem path_append (xs ys : List Projection) :
    pathStores (xs ++ ys) = (pathStores xs && pathStores ys) := by
  induction xs with
  | nil => rfl
  | cons p ps ih =>
    simp [pathStores, ih, Bool.and_assoc]

theorem deref_blocks (xs ys : List Projection) :
    pathStores (xs ++ (.deref :: ys)) = false := by
  rw [path_append]
  cases pathStores xs <;> rfl

theorem nonsolo_field_blocks (xs ys : List Projection) :
    pathStores (xs ++ (.field false :: ys)) = false := by
  rw [path_append]
  cases pathStores xs <;> rfl

theorem rejected_index_blocks (xs ys : List Projection) :
    pathStores (xs ++ (.index false false false :: ys)) = false := by
  rw [path_append]
  cases pathStores xs <;> rfl

theorem nested_stored_path :
    pathStores [.index true false false, .field true, .index false true false] = true := rfl

theorem list_index_stores : stepStores (.index false false true) = true := rfl

theorem new_array_eligible : varBorrower true false false true true = true := rfl
theorem unscoped_array_not_eligible : varBorrower true false false true false = false := rfl

theorem alias_not_eligible (oldEligible isArray hasScoped : Bool) :
    varBorrower true true oldEligible isArray hasScoped = false := by
  cases oldEligible <;> cases isArray <;> cases hasScoped <;> rfl

theorem static_not_root (path : List Projection) :
    storedRoot false true true false true path = false := by
  cases pathStores path <;> rfl

theorem alias_not_root (path : List Projection) :
    storedRoot true true true true true path = false := by
  cases pathStores path <;> rfl

theorem unscoped_not_root (path : List Projection) :
    storedRoot true true true false false path = false := by
  cases pathStores path <;> rfl

theorem const_stored_element :
    storedRoot true true false false true [.index true false false] = true := rfl

theorem var_stored_element :
    storedRoot true false (varBorrower true false false true true) false true
      [.index true false false] = true := rfl

theorem existing_preferred (n : Nat) (s : Option Nat) :
    withStored (some n) s = some n := rfl

theorem stored_fallback (s : Option Nat) :
    withStored none s = s := rfl

theorem mut_array_read : mutRead true false true = true := rfl

theorem mut_ineligible (borrowList borrowArray : Bool) :
    mutRead false borrowList borrowArray = false := by
  cases borrowList <;> cases borrowArray <;> rfl

end StoredViewDelta
