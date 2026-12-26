import Pilot.BackfillReturnedOrigin

set_option autoImplicit false
namespace Core0.ReturnedOrigin.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphLoop GraphJobs

-- The argument footprint is the place lent, not just the selected field.
theorem wholeInput : reader .whole = CallCases.descriptor [(.byBorrow,.record intTy intTy)]
    (.view .Shared intTy (.default false)) ∧ arg .whole = (0,[]) := ⟨rfl,rfl⟩

theorem projectedInput : reader .projected = CallCases.descriptor [(.byBorrow,intTy)]
    (.view .Shared intTy (.default false)) ∧ arg .projected = (0,[.Fst]) := ⟨rfl,rfl⟩

theorem conflict : ∀ (i : Input) (dst : field) (evidence : List (List Row7))
    (rows : List Row7) (t : Ty) (G : Facts), i = .whole ∨ dst = .Fst →
    validate7 (graph i dst) evidence 0 live rows t G = false := no_table

theorem accepts : validate7 (graph .projected .Snd) tables 0 live witness intTy live = true :=
  accepted

theorem certificate : ∃ inv : Control → Facts → Prop, inv (CallGraph.start 0) live ∧
    Effects.closed (specOf intTy live) inv (decode (graph .projected .Snd)) := safe

theorem returnsFirst : ∀ a b : Int,
    CallCases.run (graph .projected .Snd) CallCases.never
      [.record (.int (some a)) (.int (some b))] =
    some (.done (.int a) [.record (.int (some a)) (.int (some 7))] []) := result

theorem bothDestinations : ∀ dst : field,
    validate7 (released dst) [[((5,Core2.entryFacts (reader .whole)),[])]]
      0 live later intTy live = true := after_release


theorem live_eq : live = [.record (.int true) (.int true)] := rfl

theorem bound_eq (i : Input) (f : field) :
    bound i f =
      [(.lChild .Shared (.loc (0,[f])) ⟨[],.loc (arg i)⟩ [(.Shared,.loc (arg i))],[])] := rfl

theorem tables_eq :
    tables = [[((3,Core2.entryFacts (reader .projected)),[])]] := rfl

theorem witness_eq :
    witness =
      [((0,live),[]),((1,live),bound .projected .Fst),((2,live),bound .projected .Fst)] := rfl

theorem later_eq :
    later =
      [((0,live),[]),((1,live),bound .whole .Fst),((1,live),bound .whole .Snd),
       ((2,live),bound .whole .Fst),((2,live),bound .whole .Snd),((3,live),[]),((4,live),[])] := rfl
end Core0.ReturnedOrigin.Contracts
