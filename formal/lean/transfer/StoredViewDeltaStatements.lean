import StoredViewDelta
open StoredViewDelta

example (xs ys : List Projection) :
    pathStores (xs ++ ys) = (pathStores xs && pathStores ys) := path_append xs ys
example (xs ys : List Projection) :
    pathStores (xs ++ (.deref :: ys)) = false := deref_blocks xs ys
example (xs ys : List Projection) :
    pathStores (xs ++ (.field false :: ys)) = false := nonsolo_field_blocks xs ys
example (xs ys : List Projection) :
    pathStores (xs ++ (.index false false false :: ys)) = false := rejected_index_blocks xs ys
example :
    pathStores [.index true false false, .field true, .index false true false] = true :=
  nested_stored_path
example : stepStores (.index false false true) = true := list_index_stores
example : varBorrower true false false true true = true := new_array_eligible
example : varBorrower true false false true false = false := unscoped_array_not_eligible
example (oldEligible isArray hasScoped : Bool) :
    varBorrower true true oldEligible isArray hasScoped = false :=
  alias_not_eligible oldEligible isArray hasScoped
example (path : List Projection) :
    storedRoot false true true false true path = false := static_not_root path
example (path : List Projection) :
    storedRoot true true true true true path = false := alias_not_root path
example (path : List Projection) :
    storedRoot true true true false false path = false := unscoped_not_root path
example :
    storedRoot true true false false true [.index true false false] = true := const_stored_element
example :
    storedRoot true false (varBorrower true false false true true) false true
      [.index true false false] = true := var_stored_element
example (n : Nat) (s : Option Nat) :
    withStored (some n) s = some n := existing_preferred n s
example (s : Option Nat) : withStored none s = s := stored_fallback s
example : mutRead true false true = true := mut_array_read
example (borrowList borrowArray : Bool) :
    mutRead false borrowList borrowArray = false := mut_ineligible borrowList borrowArray
