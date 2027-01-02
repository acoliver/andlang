import AtBindingDelta
open AtBindingDelta

example (owner : Bool) (p : Shape) :
    rejects owner p = false ↔ Valid owner p := check_exact owner p
example (p : Shape) : temporaryRejects false p = false := place_skips_new_guard p
example (p : Shape) : temporaryRejects true p = false ↔ Valid false p := temporary_exact p
example (owner : Bool) (p : Shape) :
    rejects owner (.borrow p) = false := borrowed_subtree owner p
example (owner : Bool) (p : Shape) :
    rejects owner (.bind true p) = rejects owner p := copy_preserves_owner owner p
example (p : Shape) :
    rejects false (.bind false p) = rejects true p := owned_binding_sets_owner p
example (p : Shape) :
    rejects true (.bind false p) = true := existing_owner_excludes_move p
example (owner : Bool) (l r : Shape) :
    rejects owner (.branches l r) = (rejects owner l || rejects owner r) :=
  sibling_visits owner l r
