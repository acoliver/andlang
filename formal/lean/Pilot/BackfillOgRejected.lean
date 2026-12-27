import Pilot.BackfillOgRows

set_option autoImplicit false
namespace Core0.OgRejected
open CallGraph GraphIndex GraphForward GraphClosure GraphCallback

def at_pc (pc : Nat) (r : Row8) : Bool := r.1.1.1 == pc

def only_at (g : Program) (own : Nat → Option (Nat × Nat)) (ph : List (Core2.Definition × Nat))
    (evidence : List (List Row8)) (fn pc : Nat) : Bool :=
  match g.functions[fn]?, evidence[fn]? with
  | some (d, _), some rs =>
    let ok := node9_ok (inst g own ph) d rs (give3Fn d)
    rs.all (fun r => at_pc pc r || ok r) && rs.any (fun r => at_pc pc r && !ok r)
  | _, _ => false

def only_at2 (g : Program) (own : Nat → Option (Nat × Nat)) (ph : List (Core2.Definition × Nat))
    (evidence : List (List Row8)) (fn pc1 pc2 : Nat) : Bool :=
  match g.functions[fn]?, evidence[fn]? with
  | some (d, _), some rs =>
    let ok := node9_ok (inst g own ph) d rs (give3Fn d)
    rs.all (fun r => at_pc pc1 r || at_pc pc2 r || ok r) &&
    rs.any (fun r => at_pc pc1 r && !ok r) && rs.any (fun r => at_pc pc2 r && !ok r)
  | _, _ => false

-- The full frame remains in scope when a segment crosses a branch or a loop edge.
def outside (g : Program) (own : Nat → Option (Nat × Nat)) (ph : List (Core2.Definition × Nat))
    (ev : List (List Row8)) (fn : Nat) (exceptAt : Row8 → Bool) (r : Row8) : Bool :=
  match g.functions[fn]? with
  | some (d, _) => exceptAt r || node9_ok (inst g own ph) d (OgRows.rows ev fn) (give3Fn d) r
  | none => false

end Core0.OgRejected
