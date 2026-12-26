import Pilot.BackfillCore2Soundness
import Pilot.BackfillCallGraphDecoder

set_option autoImplicit false

namespace Core0.OwnedReturn
open Pilot.Memory CallGraph

section Boundary
variable (T : Core2.Table) (I J : Core1.Layout) (C D : Core2.Scope)
  (u : Core2.Consumer) (src : List Core2.Frame) (dst : List Saved)
  (d : Core2.Definition) (gs : List (Option Core1.Grant)) (k : Sink)
  (rs : List Region) (ns : Live.Names) (g : Program)

def parent : Activation := ⟨J,D,rs,ns⟩

def source (v : Value) (M : Store) : Core2.Config :=
  .running T M I C (.deliver v .toCaller) (⟨J,D,.value u⟩ :: src)

def target (v : Value) : Control :=
  ⟨⟨I,C,[],Live.empty⟩, ⟨parent J D rs ns,d,gs,k⟩ :: dst, .unwind (.ret v) []⟩

-- The two stacks need not correspond below the returning frame.
def agree (v : Value) (M : Store) : Prop :=
  Core2.advance (source T I J C D u src v M) =
    .more (.running T (M.take I.bottom) J D (.deliver v u) src) ∧
  Effects.execute (fun _ => false) (decode g (target I J C D dst d gs k rs ns v)) M [] =
    .more (M.take I.bottom) [] ⟨parent J D rs ns,dst,.deliver v k⟩

theorem pop_exact (t : Ty) (v : Value) (M : Store) (ret : d.returns = .owned t) :
    agree T I J C D u src dst d gs k rs ns g v M ↔ shapeEq (shape v) t = true := by
  unfold agree target
  simp only [decode, unwindStep, returnStep, ret]
  cases shapeEq (shape v) t with
  | true => exact ⟨fun _ => rfl, fun _ => ⟨rfl,rfl⟩⟩
  | false =>
    constructor
    · rintro ⟨_,h⟩; cases h
    · intro h; cases h

theorem typed_delivery (P F : Facts) (M : Store) (v : Value)
    (base : Core1.baseOk I P) (mem : Matches (P ++ F) M)
    (typed : Core2.ControlType T I C P F (.deliver v .toCaller) (some d)) :
    Matches P (M.take I.bottom) ∧ agree T I J C D u src dst d gs k rs ns g v M := by
  refine ⟨?_,?_⟩
  · rw [show I.bottom = P.length from base]
    exact Core1.matchesPop mem
  · cases typed with
    | deliver consumer =>
      generalize sh : shape v = t at consumer
      cases consumer with
      | toCaller ret =>
        exact (pop_exact T I J C D u src dst d gs k rs ns g _ v M ret).mpr (by rw [sh,shapeEqRefl])

theorem typed_tail_pop (P F : Facts) (e : Expr) (M : Store) (t : Ty)
    (ret : d.returns = .owned t)
    (typed : Core2.TailType T I C P F d (.returnOwned (.atom e)))
    (base : Core1.baseOk I P) (mem : Matches (P ++ F) M) :
    ∃ v N, Core2.atomEval I C M e = some (v,N) ∧ shape v = t ∧
      Matches P (N.take I.bottom) ∧ agree T I J C D u src dst d gs k rs ns g v N := by
  cases typed with
  | returnOwned sig expr =>
    rw [ret] at sig
    cases sig
    cases expr with
    | atom a =>
      obtain ⟨v,N,ran,sh,post⟩ := Core2.guardedAtomSound base mem a
      exact ⟨v,N,ran,sh,typed_delivery T I J C D u src dst d gs k rs ns g P _ N v base post
        (.deliver (.toCaller (by rw [sh,ret])))⟩
end Boundary

def callee (t : Ty) : Core2.Definition :=
  ⟨[],.owned t,[],.skip,.returnOwned (.atom (.lit (.unit ())))⟩

def caller_stmt : Core2.Statement := .eval (.call 0 [])

def example_graph (t : Ty) : Program :=
  ⟨[(callee t,2)], (fun
    | 0 => some (.eval (.call 0 []) (.ignore 1))
    | 1 | 2 => some (.eval (.atom (.lit (.unit ()))) .give)
    | _ => none), fun _ => none⟩

theorem source_accepts (t : Ty) : ∃ c,
    Core2.Reaches (Core2.start ⟨[callee t],caller_stmt⟩ []) c ∧ Core2.advance c = .done [] := by
  refine ⟨.running [callee t] [] Core1.mainLayout Core2.emptyScope (.run .skip .stop) [],?_,?_⟩
  · iterate 8 refine .step rfl ?_
    exact .refl _
  · rfl

theorem graph_refuses : Effects.observe (fun _ => false) (decode (example_graph intTy))
    24 (CallGraph.start 0) [] [] = some .wrong := by rfl

theorem graph_accepts : Effects.observe (fun _ => false)
    (decode (example_graph (shape (.unit () : Value)))) 24 (CallGraph.start 0) [] [] =
    some (.done (.unit ()) [] []) := by rfl

end Core0.OwnedReturn
