import Std

namespace AtBindingDelta

/-- Abstract pattern shape after type classification. Branches represent
    independent sibling visits, and a borrow ends the ownership traversal.
    This does not model type inference, local identities or lowering. -/
inductive Shape where
  | leaf
  | borrow (inner : Shape)
  | bind (copied : Bool) (inner : Shape)
  | branches (left right : Shape)

/-- The temporary-only checker carries the presence of an enclosing owner. -/
def rejects (owner : Bool) : Shape → Bool
  | .leaf => false
  | .borrow _ => false
  | .bind copied inner =>
    (owner && !copied) || rejects (owner || !copied) inner
  | .branches left right => rejects owner left || rejects owner right

/-- No nested non-copy binding may acquire an already owned part.
    Independent sibling visits inherit, but do not change, the owner. -/
def Valid (owner : Bool) : Shape → Prop
  | .leaf => True
  | .borrow _ => True
  | .bind true inner => Valid owner inner
  | .bind false inner => owner = false ∧ Valid true inner
  | .branches left right => Valid owner left ∧ Valid owner right

theorem check_exact (owner : Bool) (p : Shape) :
    rejects owner p = false ↔ Valid owner p := by
  induction p generalizing owner with
  | leaf => simp [rejects, Valid]
  | borrow _ _ => simp [rejects, Valid]
  | bind copied inner ih =>
    cases copied <;> cases owner <;> simp [rejects, Valid, ih]
  | branches left right ihL ihR =>
    simp only [rejects, Valid, ← ihL, ← ihR]
    cases hL : rejects owner left <;> cases hR : rejects owner right <;> simp

def temporaryRejects (temporary : Bool) (p : Shape) : Bool :=
  temporary && rejects false p

theorem place_skips_new_guard (p : Shape) :
    temporaryRejects false p = false := rfl

theorem temporary_exact (p : Shape) :
    temporaryRejects true p = false ↔ Valid false p := by
  simpa [temporaryRejects] using check_exact false p

theorem borrowed_subtree (owner : Bool) (p : Shape) :
    rejects owner (.borrow p) = false := rfl

theorem copy_preserves_owner (owner : Bool) (p : Shape) :
    rejects owner (.bind true p) = rejects owner p := by
  cases owner <;> rfl

theorem owned_binding_sets_owner (p : Shape) :
    rejects false (.bind false p) = rejects true p := rfl

theorem existing_owner_excludes_move (p : Shape) :
    rejects true (.bind false p) = true := rfl

theorem sibling_visits (owner : Bool) (l r : Shape) :
    rejects owner (.branches l r) =
      (rejects owner l || rejects owner r) := rfl

end AtBindingDelta
