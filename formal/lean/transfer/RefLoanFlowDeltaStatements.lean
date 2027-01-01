import RefLoanFlowDelta
open RefLoanFlowDelta

example (root : Nat) (path a b : List Nat) :
    project (project ⟨⟨root, path⟩, true⟩ a true true) b true true =
    ⟨⟨root, path ++ (a ++ b)⟩, true⟩ := exact_chain root path a b
example (p : Place) (rest : List Nat) (owned whole : Bool) :
    project ⟨p, false⟩ rest owned whole = ⟨p, false⟩ := opaque_stays_outer p rest owned whole
example (p : Place) (rest : List Nat) (whole : Bool) :
    project ⟨p, true⟩ rest false whole = ⟨p, false⟩ := invalid_projection_keeps_outer p rest whole
example (p : Place) (rest : List Nat) :
    (project ⟨p, true⟩ rest true false).exact = false := partial_projection_is_inexact p rest
example (p : Place) (e : Bool) (rest : List Nat) :
    covers (widen ⟨p, e⟩).place ⟨p.root, p.fields ++ rest⟩ ∧
    (widen ⟨p, e⟩).exact = false := widen_covers_extension p e rest
example (a b : Option Bool) :
    mergeFlag a b ≠ none ↔ a ≠ none ∨ b ≠ none := joined_presence a b
example (b : Option Bool) : mergeFlag (some false) b = some false := joined_any_opaque_left b
example (a : Option Bool) : mergeFlag a (some false) = some false := joined_any_opaque_right a
example (old : Store) (id : Nat) (value : Loans) (p : Place) :
    assign old id value id p = value p := assign_replaces old id value p
example (old : Store) (id other : Nat) (value : Loans) (p : Place) (h : other ≠ id) :
    assign old id value other p = old other p := assign_other_unchanged old id other value p h
example (old : Store) (id : Nat) (value : Loans) (p : Place) (h : old id p ≠ none) :
    extendStore old id value id p ≠ none := extend_keeps_old old id value p h
example (a b : Store) (id : Nat) (p : Place) :
    joinStore a b id p ≠ none ↔ a id p ≠ none ∨ b id p ≠ none := join_keeps_either a b id p
example (b : Option Store) : joinPaths none b = b := unreachable_left b
example (a : Option Store) : joinPaths a none = a := unreachable_right a
