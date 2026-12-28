import Pilot.BackfillOperandFrame

set_option autoImplicit false
namespace Core0.OperandFrame
open Core2 Pilot.Memory Pilot.Ownership
open Core1 (Layout loanMode)

theorem expr_frame_ind (T : Table) (I : Layout)
    (E : ∀ C P F e t G, Core2.ExprType T I C P F e t G → Prop)
    (A : ∀ C P F ps xs G, ArgumentsType T I C P F ps xs G → Prop)
    (atCase : ∀ C P F e t G (h : atomType I C P F e t G), E C P F (.atom e) t G (.atom h))
    (callCase : ∀ C P F (f : Nat) xs (d : Definition) t G L gs
      (i : T[f]? = some d) (r : d.returns = .owned t) (p : CallPlan I C P F d xs L gs)
      (a : ArgumentsType T I (protect C L) P F d.parameters xs G),
      A (protect C L) P F d.parameters xs G a → ∀ b : inputsOk (P ++ G) C d gs,
      E C P F (.call f xs) t G (.callOwned i r p a b))
    (nilCase : ∀ C P F, A C P F [] [] F .nil)
    (lendCase : ∀ C P F pm t a m ps xs G (l : loanMode pm = some m)
      (u : ArgumentsType T I C P F ps xs G), A C P F ps xs G u →
      A C P F ((pm,t)::ps) (.lend a::xs) G (.lend l u))
    (takeCase : ∀ C P F t a e ps xs G H (o : ownedArgument a = some e)
      (x : Core2.ExprType T I C P F e t G), E C P F e t G x →
      ∀ y : ArgumentsType T I C P G ps xs H, A C P G ps xs H y →
      A C P F ((.byTake,t)::ps) (a::xs) H (.takeExpr o x y)) :
    ∀ C P F s z G (h : Core2.ExprType T I C P F s z G), E C P F s z G h := by
  intro C P F s z G h
  refine @Core2.ExprType.rec T I E A ?_ ?_ ?_ ?_ ?_ C P F s z G h
  · intro c q b e t g u; exact atCase c q b e t g u
  · intro c q b f xs d t g l gs i r p a ok ih
    exact callCase c q b f xs d t g l gs i r p a ih ok
  · intro c q b; exact nilCase c q b
  · intro c q b pm t a m ps xs g l u ih; exact lendCase c q b pm t a m ps xs g l u ih
  · intro c q b t a e ps xs g k o x y ih jt
    exact takeCase c q b t a e ps xs g k o x ih y jt

theorem args_frame_ind (T : Table) (I : Layout)
    (E : ∀ C P F e t G, Core2.ExprType T I C P F e t G → Prop)
    (A : ∀ C P F ps xs G, ArgumentsType T I C P F ps xs G → Prop)
    (atCase : ∀ C P F e t G (h : atomType I C P F e t G), E C P F (.atom e) t G (.atom h))
    (callCase : ∀ C P F (f : Nat) xs (d : Definition) t G L gs
      (i : T[f]? = some d) (r : d.returns = .owned t) (p : CallPlan I C P F d xs L gs)
      (a : ArgumentsType T I (protect C L) P F d.parameters xs G),
      A (protect C L) P F d.parameters xs G a → ∀ b : inputsOk (P ++ G) C d gs,
      E C P F (.call f xs) t G (.callOwned i r p a b))
    (nilCase : ∀ C P F, A C P F [] [] F .nil)
    (lendCase : ∀ C P F pm t a m ps xs G (l : loanMode pm = some m)
      (u : ArgumentsType T I C P F ps xs G), A C P F ps xs G u →
      A C P F ((pm,t)::ps) (.lend a::xs) G (.lend l u))
    (takeCase : ∀ C P F t a e ps xs G H (o : ownedArgument a = some e)
      (x : Core2.ExprType T I C P F e t G), E C P F e t G x →
      ∀ y : ArgumentsType T I C P G ps xs H, A C P G ps xs H y →
      A C P F ((.byTake,t)::ps) (a::xs) H (.takeExpr o x y)) :
    ∀ C P F s z G (h : ArgumentsType T I C P F s z G), A C P F s z G h := by
  intro C P F s z G h
  refine @ArgumentsType.rec T I E A ?_ ?_ ?_ ?_ ?_ C P F s z G h
  · intro c q b e t g u; exact atCase c q b e t g u
  · intro c q b f xs d t g l gs i r p a ok ih
    exact callCase c q b f xs d t g l gs i r p a ih ok
  · intro c q b; exact nilCase c q b
  · intro c q b pm t a m ps xs g l u ih; exact lendCase c q b pm t a m ps xs g l u ih
  · intro c q b t a e ps xs g k o x y ih jt
    exact takeCase c q b t a e ps xs g k o x ih y jt

end Core0.OperandFrame

namespace Core0.OperandFrame.Contracts
open Core2 Pilot.Memory Pilot.Ownership
open Core1 (Layout loanMode)

theorem expr_frame_ind_type (T : Table) (I : Layout)
    (E : ∀ C P F e t G, Core2.ExprType T I C P F e t G → Prop)
    (A : ∀ C P F ps xs G, ArgumentsType T I C P F ps xs G → Prop)
    (atCase : ∀ C P F e t G (h : atomType I C P F e t G), E C P F (.atom e) t G (.atom h))
    (callCase : ∀ C P F (f : Nat) xs (d : Definition) t G L gs (i : T[f]? = some d)
      (r : d.returns = .owned t) (p : CallPlan I C P F d xs L gs)
      (a : ArgumentsType T I (protect C L) P F d.parameters xs G),
      A (protect C L) P F d.parameters xs G a → ∀ b : inputsOk (P ++ G) C d gs,
      E C P F (.call f xs) t G (.callOwned i r p a b))
    (nilCase : ∀ C P F, A C P F [] [] F .nil)
    (lendCase : ∀ C P F pm t a m ps xs G (l : loanMode pm = some m)
      (u : ArgumentsType T I C P F ps xs G), A C P F ps xs G u →
      A C P F ((pm,t)::ps) (.lend a::xs) G (.lend l u))
    (takeCase : ∀ C P F t a e ps xs G H (o : ownedArgument a = some e)
      (x : Core2.ExprType T I C P F e t G), E C P F e t G x →
      ∀ y : ArgumentsType T I C P G ps xs H, A C P G ps xs H y →
      A C P F ((.byTake,t)::ps) (a::xs) H (.takeExpr o x y)) :
    ∀ C P F s z G (h : Core2.ExprType T I C P F s z G), E C P F s z G h :=
  Core0.OperandFrame.expr_frame_ind T I E A atCase callCase nilCase lendCase takeCase

theorem args_frame_ind_type (T : Table) (I : Layout)
    (E : ∀ C P F e t G, Core2.ExprType T I C P F e t G → Prop)
    (A : ∀ C P F ps xs G, ArgumentsType T I C P F ps xs G → Prop)
    (atCase : ∀ C P F e t G (h : atomType I C P F e t G), E C P F (.atom e) t G (.atom h))
    (callCase : ∀ C P F (f : Nat) xs (d : Definition) t G L gs (i : T[f]? = some d)
      (r : d.returns = .owned t) (p : CallPlan I C P F d xs L gs)
      (a : ArgumentsType T I (protect C L) P F d.parameters xs G),
      A (protect C L) P F d.parameters xs G a → ∀ b : inputsOk (P ++ G) C d gs,
      E C P F (.call f xs) t G (.callOwned i r p a b))
    (nilCase : ∀ C P F, A C P F [] [] F .nil)
    (lendCase : ∀ C P F pm t a m ps xs G (l : loanMode pm = some m)
      (u : ArgumentsType T I C P F ps xs G), A C P F ps xs G u →
      A C P F ((pm,t)::ps) (.lend a::xs) G (.lend l u))
    (takeCase : ∀ C P F t a e ps xs G H (o : ownedArgument a = some e)
      (x : Core2.ExprType T I C P F e t G), E C P F e t G x →
      ∀ y : ArgumentsType T I C P G ps xs H, A C P G ps xs H y →
      A C P F ((.byTake,t)::ps) (a::xs) H (.takeExpr o x y)) :
    ∀ C P F s z G (h : ArgumentsType T I C P F s z G), A C P F s z G h :=
  Core0.OperandFrame.args_frame_ind T I E A atCase callCase nilCase lendCase takeCase

end Core0.OperandFrame.Contracts
