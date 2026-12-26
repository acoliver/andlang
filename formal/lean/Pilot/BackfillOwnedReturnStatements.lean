import Pilot.BackfillOwnedReturn

set_option autoImplicit false

namespace Core0.OwnedReturn.Contracts
open Pilot.Memory CallGraph

section Boundary
variable (T : Core2.Table) (I J : Core1.Layout) (C D : Core2.Scope)
  (u : Core2.Consumer) (src : List Core2.Frame) (dst : List Saved)
  (d : Core2.Definition) (gs : List (Option Core1.Grant)) (k : Sink)
  (rs : List Region) (ns : Live.Names) (g : Program)

theorem parent_eq : parent J D rs ns = Activation.mk J D rs ns := rfl

theorem source_eq (v : Value) (M : Store) : source T I J C D u src v M =
    .running T M I C (.deliver v .toCaller) (⟨J,D,.value u⟩ :: src) := rfl

theorem target_eq (v : Value) : target I J C D dst d gs k rs ns v =
    Control.mk ⟨I,C,[],Live.empty⟩ (⟨⟨J,D,rs,ns⟩,d,gs,k⟩ :: dst) (.unwind (.ret v) []) := rfl

theorem agree_eq (v : Value) (M : Store) :
    agree T I J C D u src dst d gs k rs ns g v M ↔
    Core2.advance (source T I J C D u src v M) =
      .more (.running T (List.take I.bottom M) J D (.deliver v u) src) ∧
    Effects.execute (fun _ => false) (decode g (target I J C D dst d gs k rs ns v)) M [] =
      .more (List.take I.bottom M) [] ⟨⟨J,D,rs,ns⟩,dst,.deliver v k⟩ := Iff.rfl

theorem pop_exact_type : ∀ (t : Ty) (v : Value) (M : Store), d.returns = .owned t →
    (agree T I J C D u src dst d gs k rs ns g v M ↔ shapeEq (shape v) t = true) :=
  pop_exact T I J C D u src dst d gs k rs ns g

theorem typed_delivery_type : ∀ (P F : Facts) (M : Store) (v : Value),
    Core1.baseOk I P → Matches (P ++ F) M →
    Core2.ControlType T I C P F (.deliver v .toCaller) (some d) →
    Matches P (M.take I.bottom) ∧ agree T I J C D u src dst d gs k rs ns g v M :=
  typed_delivery T I J C D u src dst d gs k rs ns g

theorem typed_tail_pop_type : ∀ (P F : Facts) (e : Expr) (M : Store) (t : Ty),
    d.returns = .owned t → Core2.TailType T I C P F d (.returnOwned (.atom e)) →
    Core1.baseOk I P → Matches (P ++ F) M →
    ∃ v N, Core2.atomEval I C M e = some (v,N) ∧ shape v = t ∧
      Matches P (N.take I.bottom) ∧ agree T I J C D u src dst d gs k rs ns g v N :=
  typed_tail_pop T I J C D u src dst d gs k rs ns g
end Boundary

theorem callee_eq (t : Ty) : callee t =
    Core2.Definition.mk [] (.owned t) [] .skip (.returnOwned (.atom (.lit (.unit ())))) := rfl

theorem caller_stmt_eq : caller_stmt = Core2.Statement.eval (.call 0 []) := rfl

theorem example_graph_eq (t : Ty) : example_graph t = Program.mk [(callee t,2)]
    (fun pc => match pc with
      | 0 => some (.eval (.call 0 []) (.ignore 1))
      | 1 | 2 => some (.eval (.atom (.lit (.unit ()))) .give)
      | _ => none) (fun _ => none) := rfl

theorem source_accepts_type : ∀ t : Ty, ∃ c,
    Core2.Reaches (Core2.start ⟨[callee t],caller_stmt⟩ []) c ∧ Core2.advance c = .done [] :=
  source_accepts

-- Compare the inputs before the two closed computations reduce to the same outcome.
theorem graph_refuses_type : Effects.observe (fun _ => false) (decode (example_graph intTy))
    24 (CallGraph.start 0) [] [] = some .wrong := by
  with_reducible apply graph_refuses

theorem graph_accepts_type : Effects.observe (fun _ => false)
    (decode (example_graph (shape (.unit () : Value)))) 24 (CallGraph.start 0) [] [] =
    some (.done (.unit ()) [] []) := by
  with_reducible apply graph_accepts

end Core0.OwnedReturn.Contracts
