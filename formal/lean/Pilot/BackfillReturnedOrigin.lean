import Pilot.BackfillGraphLoopMain

set_option autoImplicit false
namespace Core0.ReturnedOrigin
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphScope GraphJobs GraphLoop

inductive Input where
  | whole
  | projected

def arg : Input → place
  | .whole => (0, [])
  | .projected => (0, [.Fst])

def reader (i : Input) : Core2.Definition := CallCases.descriptor
  [(.byBorrow, match i with
    | .whole => .record intTy intTy
    | .projected => intTy)]
  (.view .Shared intTy (.default false))

def graph (i : Input) (dst : field) : Program :=
  ⟨[(reader i, 3)], ([
    .eval (.call 0 [.lend (.Owner (arg i))]) (.bindView 1),
    .eval (.atom (.lit (.int 7))) (.store (.Owner (0, [dst])) 2),
    .eval (.atom (.copyInt (.Via 0 []))) .give,
    .returnView 0 (match i with | .whole => [.Fst] | .projected => [])] : List Node).get?,
    fun _ => none⟩

def live : Facts := [.record (.int true) (.int true)]

def bound (i : Input) (f : field) : List LJ :=
  [(.lChild .Shared (.loc (0, [f])) ⟨[], .loc (arg i)⟩ [(.Shared, .loc (arg i))], [])]

-- Every accepting table must contain the first successor, whatever its postcondition.
theorem no_table (i : Input) (dst : field) (evidence : List (List Row7))
    (rows : List Row7) (t : Ty) (G : Facts) (conflict : i = .whole ∨ dst = .Fst) :
    validate7 (graph i dst) evidence 0 live rows t G = false := by
  cases ok : validate7 (graph i dst) evidence 0 live rows t G with
  | false => rfl
  | true =>
    simp only [validate7, Bool.and_eq_true] at ok
    have nodes := List.all_eq_true.mp ok.2
    have callOK := nodes _ (present7In _ _ _ _ ok.1.2)
    have first : present7 rows 1 live (bound i .Fst) = true := by
      cases i with
      | whole =>
        change (present7 rows 1 live (bound .whole .Fst) &&
          (present7 rows 1 live (bound .whole .Snd) && true) && true) = true at callOK
        exact (Bool.and_eq_true _ _ |>.mp (Bool.and_eq_true _ _ |>.mp callOK).1).1
      | projected =>
        change (present7 rows 1 live (bound .projected .Fst) && true && true) = true at callOK
        simpa only [Bool.and_true] using callOK
    have storeOK := nodes _ (present7In _ _ _ _ first)
    change GraphRegion.eval5 (graph i dst) (mainD t) ((bound i .Fst).map Prod.fst) [] live
      (.atom (.lit (.int 7))) (sink7 (graph i dst) (mainD t) rows (GraphForward.give3Main t G)
        (bound i .Fst) (.store (.Owner (0, [dst])) 2)) = true at storeOK
    rw [GraphRegion.eval5Atom] at storeOK
    cases i with
    | whole => cases dst <;> exact storeOK.symm
    | projected =>
      rcases conflict with h | rfl
      · cases h
      · exact storeOK.symm

def tables : List (List Row7) := [[((3, Core2.entryFacts (reader .projected)), [])]]

def witness : List Row7 :=
  [((0, live), []), ((1, live), bound .projected .Fst), ((2, live), bound .projected .Fst)]

theorem accepted : validate7 (graph .projected .Snd) tables 0 live witness intTy live = true := by
  rfl

theorem safe : certified (graph .projected .Snd) (specOf intTy live) 0 live :=
  validated7Certified _ _ _ _ _ _ _ accepted

theorem result (a b : Int) :
    CallCases.run (graph .projected .Snd) CallCases.never
      [.record (occupied (.int a)) (occupied (.int b))] =
    some (.done (.int a) [.record (occupied (.int a)) (occupied (.int 7))] []) := rfl

def released (dst : field) : Program :=
  ⟨[(reader .whole, 5)], ([
    .eval (.call 0 [.lend (.Owner (arg .whole))]) (.bindView 1),
    .eval (.atom (.copyInt (.Via 0 []))) (.ignore 2),
    .fallTo 3,
    .eval (.atom (.lit (.int 7))) (.store (.Owner (0, [dst])) 4),
    .eval (.atom (.copyInt (.Owner (0, [dst])))) .give,
    .returnView 0 [.Fst]] : List Node).get?, fun _ => none⟩

def later : List Row7 :=
  [((0, live), []), ((1, live), bound .whole .Fst), ((1, live), bound .whole .Snd),
   ((2, live), bound .whole .Fst), ((2, live), bound .whole .Snd), ((3, live), []), ((4, live), [])]

theorem after_release (dst : field) :
    validate7 (released dst) [[((5, Core2.entryFacts (reader .whole)), [])]] 0 live later intTy live = true := by
  cases dst <;> rfl

end Core0.ReturnedOrigin
