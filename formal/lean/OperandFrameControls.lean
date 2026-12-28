import Pilot.BackfillOperandFrameSchemes

set_option autoImplicit false
open Core2 Core0.OperandFrame
open Core1 (Layout loanMode)

-- Keep both motives arbitrary. A constant motive can hide a misplaced IH.
private theorem operandFrameControls (T : Table) (I : Layout)
    (E : ∀ C P F e t G, ExprType T I C P F e t G → Prop)
    (A : ∀ C P F ps xs G, ArgumentsType T I C P F ps xs G → Prop)
    (atom : ∀ C P F e t G (h : atomType I C P F e t G), E C P F (.atom e) t G (.atom h))
    (call : ∀ C P F (f : Nat) xs (d : Definition) t G L gs
      (i : T[f]? = some d) (r : d.returns = .owned t) (p : CallPlan I C P F d xs L gs)
      (a : ArgumentsType T I (protect C L) P F d.parameters xs G),
      A (protect C L) P F d.parameters xs G a → ∀ b : inputsOk (P ++ G) C d gs,
      E C P F (.call f xs) t G (.callOwned i r p a b))
    (nil : ∀ C P F, A C P F [] [] F .nil)
    (lend : ∀ C P F pm t a m ps xs G (l : loanMode pm = some m)
      (u : ArgumentsType T I C P F ps xs G), A C P F ps xs G u →
      A C P F ((pm,t)::ps) (.lend a::xs) G (.lend l u))
    (take : ∀ C P F t a e ps xs G H (o : ownedArgument a = some e)
      (x : ExprType T I C P F e t G), E C P F e t G x →
      ∀ y : ArgumentsType T I C P G ps xs H, A C P G ps xs H y →
      A C P F ((.byTake,t)::ps) (a::xs) H (.takeExpr o x y)) :
    (∀ C P F e t G (h : ExprType T I C P F e t G), E C P F e t G h) ∧
    (∀ C P F ps xs G (h : ArgumentsType T I C P F ps xs G), A C P F ps xs G h) := by
  constructor
  · fail_if_success exact expr_frame_ind T I A E atom call nil lend take
    fail_if_success exact expr_frame_ind T I E A call atom nil lend take
    fail_if_success exact expr_frame_ind T I E A atom nil call lend take
    fail_if_success exact expr_frame_ind T I E A atom call lend nil take
    fail_if_success exact expr_frame_ind T I E A atom call nil take lend
    fail_if_success
      exact expr_frame_ind T I E A atom
        (fun c p b f xs d t g l gs i r plan a ih ok => call c p b f xs d t g l gs i r plan a ok ih) nil lend take
    fail_if_success
      exact expr_frame_ind T I E A atom call nil
        (fun c p b pm t a m ps xs g l u _ => lend c p b pm t a m ps xs g l u) take
    fail_if_success
      exact expr_frame_ind T I E A atom call nil lend
        (fun c p b t a e ps xs g h o x ih y jt => take c p b t a e ps xs g h o x y ih jt)
    exact expr_frame_ind T I E A atom call nil lend take
  · fail_if_success exact args_frame_ind T I A E atom call nil lend take
    fail_if_success exact args_frame_ind T I E A call atom nil lend take
    fail_if_success exact args_frame_ind T I E A atom nil call lend take
    fail_if_success exact args_frame_ind T I E A atom call lend nil take
    fail_if_success exact args_frame_ind T I E A atom call nil take lend
    fail_if_success
      exact args_frame_ind T I E A atom
        (fun c p b f xs d t g l gs i r plan a ih ok => call c p b f xs d t g l gs i r plan a ok ih) nil lend take
    fail_if_success
      exact args_frame_ind T I E A atom call nil
        (fun c p b pm t a m ps xs g l u _ => lend c p b pm t a m ps xs g l u) take
    fail_if_success
      exact args_frame_ind T I E A atom call nil lend
        (fun c p b t a e ps xs g h o x ih y jt => take c p b t a e ps xs g h o x y ih jt)
    exact args_frame_ind T I E A atom call nil lend take
