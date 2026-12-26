import Pilot.BackfillGraphCaptureControls

set_option autoImplicit false
namespace Core0.GraphCapture.Mutations
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphNames GraphIndex GraphCapture.Controls
open CallCases (run never)

theorem table_recovery :
    validate9 (closure .Exclusive y) [rows] 0 F0 rows intTy F0 = false ∧
    validate9 (closure .Exclusive y) [] 0 F0 (rows.drop 1) intTy F0 = false ∧
    validate9 (closure .Exclusive y) [] 0 F0 (rows.take 1) intTy F0 = false ∧
    validate9 (closure .Exclusive y) [] 0 F0 rows intTy [] = false ∧
    validate9 (closure .Exclusive y) [] 0 F0 rows intTy F0 = true ∧
    certified (closure .Exclusive y) (specOf intTy F0) 0 F0 :=
  ⟨rfl,rfl,rfl,rfl,closure_accepted,closure_certified⟩

-- The two function entries require different rows even though the signatures agree.
private def fnRows (pc : Nat) : List Row8 := [(((pc,[]),[]),no_names)]

theorem evidence_recovery :
    let libraryGraph := { graph [
      .withClosure [(.Exclusive,x)] (some (.changeTo 0 [] 5)) [.call,.readOwner y] 1,
      .eval (.atom (.copyInt (.Owner x))) .give,
      .eval (.atom (.lit (.int 8))) .give, .eval (.atom (.lit (.int 9))) .give] with
        functions := [(mainD intTy,2),(mainD intTy,3)] }
    validate9 libraryGraph [fnRows 2] 0 F0 rows intTy F0 = false ∧
    validate9 libraryGraph [fnRows 3,fnRows 2] 0 F0 rows intTy F0 = false ∧
    validate9 libraryGraph [fnRows 2,fnRows 3] 0 F0 rows intTy F0 = true ∧
    certified libraryGraph (specOf intTy F0) 0 F0 :=
  by
    intro libraryGraph
    exact ⟨rfl,rfl,rfl,validated9_certified libraryGraph [fnRows 2,fnRows 3] _ _ rows _ _ rfl⟩

private def twoWrites (a b : Int) : Program := graph [
  .withClosure [(.Exclusive,x),(.Shared,y)] (some (.both (.changeTo 0 [] a) (.changeTo 0 [] b)))
    [.call,.readOwner y] 1,
  .eval (.atom (.copyInt (.Owner x))) .give]

theorem write_order :
    validate9 (twoWrites 5 7) [] 0 F0 rows intTy F0 = true ∧
    run (twoWrites 5 7) never store0 = some (.done (.int 7) [occupied (.int 7),occupied (.int 6)] []) ∧
    validate9 (twoWrites 7 5) [] 0 F0 rows intTy F0 = true ∧
    run (twoWrites 7 5) never store0 = some (.done (.int 5) [occupied (.int 5),occupied (.int 6)] []) :=
  ⟨rfl,rfl,rfl,rfl⟩

theorem dispatch (f : Activation) (st : List Saved) (q : Nat) :
    closureStep f st [(.Exclusive,x)] (some (.changeTo 1 [] 5)) [] q = .bad ∧
    closureStep f st [(.Exclusive,x)] none [.saveClosure] q = .bad ∧
    closureStep f st [(.Exclusive,x),(.Shared,y)] (some (.changeTo 0 [] 5)) [.call,.readOwner y] q =
      .next ⟨f,st,.capture [(.Shared,y),(.Exclusive,x)] (.validate [(.Via 0 [],true)]
        (.jobs [.assign (.Via 0 []) (.lit (.int 5)),.inspect (.copyInt (.Owner y))] []
          (.restore f.current q)))⟩ := ⟨rfl,rfl,rfl⟩

theorem wrong_not_certified (post : Value → Facts → Prop) : ¬ certified (pair_closure 1) post 0 F0 := by
  intro cert
  have matched : Matches F0 store0 :=
    All₂.cons (.int (fun _ => ⟨4,rfl⟩)) (.cons (.int (fun _ => ⟨6,rfl⟩)) .nil)
  exact graphSafety _ post 0 F0 cert never 80 store0 .wrong matched capture_order.2.2.2

theorem terminal_traces (g : Program) (f : Activation) (st : List Saved) (k : Phase)
    (locks : loans) (M : Store) (log : Effects.Trace) (n : Nat) :
    Effects.execute never (decode g ⟨f,st,.jobs [.raise] locks k⟩) M log = .aborted .explicit M log ∧
    Effects.execute never (decode g ⟨f,st,.jobs [.assert false] locks k⟩) M log = .aborted .assertion M log ∧
    Effects.execute (fun _ => true) (decode g ⟨f,st,.jobs [.hook n,.raise] locks k⟩) M log =
      .aborted (.hookPanic n) M (log ++ [.user n]) ∧
    Effects.execute never (decode g ⟨f,st,.jobs [.hook n,.raise] locks k⟩) M log =
      .more M (log ++ [.user n]) ⟨f,st,.jobs [.raise] locks k⟩ := ⟨rfl,rfl,rfl,rfl⟩

end Core0.GraphCapture.Mutations
