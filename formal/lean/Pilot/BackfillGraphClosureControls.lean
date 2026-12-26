import Pilot.BackfillGraphClosureStatements
import Pilot.BackfillLastCasesGraphs

set_option autoImplicit false
namespace Core0.GraphClosure.Controls
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphNames GraphIndex
open CallCases (run never)

private def x : place := (0,[])
private def y : place := (1,[])
private def facts : Facts := [mark true intTy,mark true intTy]
private def store : Store := [occupied (.int 3),occupied (.int 5)]
private def caps : loans := [(.Exclusive,x),(.Shared,y)]
private def body : Captures.Body := .both (.inspect 1 []) (.changeTo 0 [] 9)
private def graph (xs : loans) (b : Captures.Body) (us : List Captures.Use) := LastCases.graph [
  .withClosure xs (some b) us 1, .eval (.atom (.copyInt (.Owner x))) .give]
private def check (xs : loans) (b : Captures.Body) (us : List Captures.Use) (nm : snm) :=
  node9_ok (graph xs b us) (mainD intTy) [(((1,facts),[]),nm)] (fun _ _ => false) (((0,facts),[]),nm)

theorem order_recovery :
    check caps.reverse body [.call] no_names = false ∧
    run (graph caps.reverse body [.call]) never store = some .wrong ∧
    check caps body [.call] no_names = true ∧
    run (graph caps body [.call]) never store =
      some (.done (.int 9) [occupied (.int 9),occupied (.int 5)] []) := ⟨rfl,rfl,rfl,rfl⟩

theorem name_recovery :
    check caps body [.call] (sbind no_names 17 (.loc x) []) = false ∧
    check caps body [.call] (sbind no_names 17 (.loc y) []) = true ∧
    check caps body [.call] (swriters no_names [⟨17,y,[]⟩]) = false ∧
    check caps body [.call] no_names = true := ⟨rfl,rfl,rfl,rfl⟩

theorem validation_recovery :
    check caps (.changeTo 1 [] 8) [] no_names = false ∧
    run (graph caps (.changeTo 1 [] 8) []) never store = some .wrong ∧
    check caps (.inspect 1 []) [] no_names = true ∧
    run (graph caps (.inspect 1 []) []) never store = some (.done (.int 3) store []) := ⟨rfl,rfl,rfl,rfl⟩

theorem dispatch_recovery (f : Activation) (st : List Saved) (q : Nat) :
    closureStep f st caps (some (.inspect 2 [])) [] q = .bad ∧
    closureStep f st caps (some body) [.call,.saveClosure] q = .bad ∧
    closureStep f st caps (some body) [.call,.readOwner y,.call] q =
      .next ⟨f,st,.capture [(.Shared,y),(.Exclusive,x)]
        (.validate [(.Via 1 [],false),(.Via 0 [],true)]
          (.jobs [.inspect (.copyInt (.Via 1 [])),.assign (.Via 0 []) (.lit (.int 9)),
            .inspect (.copyInt (.Owner y)),.inspect (.copyInt (.Via 1 [])),
            .assign (.Via 0 []) (.lit (.int 9))] [] (.restore f.current q)))⟩ := ⟨rfl,rfl,rfl⟩

theorem job_recovery :
    cj9 (mainD intTy) [] [] facts [.assign (.Owner x) (.lit (.unit ()))] (fun _ => true) = false ∧
    cj9 (mainD intTy) [] [] facts [.assign (.Owner x) (.lit (.int 9))] (fun _ => true) = true ∧
    cj9 (mainD intTy) [] [] facts [.raise] (fun _ => true) = false ∧
    cj9 (mainD intTy) [] [] facts [] (fun _ => false) = false := ⟨rfl,rfl,rfl,rfl⟩

theorem panic_distinct (g : Program) (f : Activation) (st : List Saved) (locks : loans) (k : Phase) :
    decode g ⟨f,st,.jobs [.raise] locks k⟩ = .panic .explicit ∧
    decode g ⟨f,st,.jobs [.assert false] locks k⟩ = .panic .assertion ∧
    decode g ⟨f,st,.jobs [.assert true] locks k⟩ = .next ⟨f,st,.jobs [] locks k⟩ := ⟨rfl,rfl,rfl⟩

end Core0.GraphClosure.Controls
