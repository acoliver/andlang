import Pilot.BackfillGraphCallbackStatements
import Pilot.BackfillCallCases

set_option autoImplicit false
namespace Core0.GraphCallback.Controls
open Pilot.Memory Pilot.Ownership CallGraph
open CallCases (descriptor run never)

private def params : Core1.Formals := [(.byBorrow,intTy),(.byBorrow,intTy)]
private def desc := descriptor params (.owned intTy)
private def info := (2,params,intTy)
private def iface : Iface := fun pc => if pc == 1 then some info else none
private def owner (pc : Nat) := if pc == 1 then some (2,2) else none
private def stand := [(desc,3)]
private def caps : List access := [.Owner (0,[]),.Owner (1,[])]
private def cells : Store := [occupied (.int 4),occupied (.int 7)]
private def graph (xs : List access) (jobs : List Job) : Program :=
  ⟨[(desc,1),(desc,3)],fun
    | 0 => some (.passCallback [1] 0 1 xs [] .give)
    | 1 => some (.applyCallback [] .give)
    | 3 => some (.openRegion .block 4)
    | 4 => some (.defer jobs 5)
    | 5 => some (.eval (.atom (.copyInt (.Via 0 []))) .give)
    | _ => none,fun _ => none⟩
private def suspended := cells ++ List.replicate 4 (emptyCells intTy)
private def hooks : List Job := [.hook 6,.hook 8]
private def good := graph caps hooks

theorem rowRecovery :
    cbrow good (fun _ => none) owner stand none 0 = false ∧
    cbrow good (fun _ => some info) owner stand none 0 = false ∧
    cbrow good iface owner stand none 0 = true ∧
    cbrow good iface owner stand none 1 = false ∧
    cbrow good iface (fun _ => some (1,2)) stand (some info) 1 = false ∧
    cbrow good iface owner [] (some info) 1 = false ∧
    cbrow good iface owner [(CallCases.plain,3)] (some info) 1 = false ∧
    cbrow good iface owner stand (some info) 1 = true := by repeat' constructor

theorem incomingRecovery (f : Activation) (st : List Saved) :
    dispatchNode good f [] (.applyCallback [] .give) = .bad ∧
    dispatchNode good f (⟨f,desc,[],.give⟩ :: st) (.applyCallback [] .give) = .bad ∧
    dispatchNode good f (⟨f,desc,[],.carry 1 2 .give⟩ :: st) (.applyCallback [.takeLiteral (.int 9)] .give) =
      .next ⟨f,⟨f,desc,[],.carry 1 2 .give⟩ :: st,
        .compute (.call 1 [.lend (.Via 0 []),.lend (.Via 1 []),.takeLiteral (.int 9)]) .give⟩ ∧
    instNode (fun _ => none) 1 (.applyCallback [] .give) = none ∧
    instNode owner 1 (.applyCallback [] .give) = some (.eval (.call 2 [.lend (.Via 0 []),.lend (.Via 1 [])]) .give) :=
  ⟨rfl,rfl,rfl,rfl,rfl⟩

theorem nestedRecovery :
    plainE good iface (.call 1 [.takeExpr (.call 0 [])]) = false ∧
    plainE good iface (.call 1 [.takeExpr (.call 1 [])]) = true := by
  simp [plainCall, plainArg, plainFn, good, graph, iface]

set_option maxRecDepth 8192 in
set_option maxHeartbeats 3000000 in
theorem captureRecovery :
    run (graph [.Owner (0,[])] hooks) never cells = some .wrong ∧
    run (graph caps.reverse hooks) never cells = some (.done (.int 7) cells [.user 6,.user 8]) ∧
    run good never cells = some (.done (.int 4) cells [.user 6,.user 8]) ∧
    run (inst good owner stand) never cells = some (.done (.int 4) cells [.user 6,.user 8]) := ⟨rfl,rfl,rfl,rfl⟩

set_option maxRecDepth 8192 in
set_option maxHeartbeats 3000000 in
theorem traceRecovery :
    run good (· == 6) cells = some (.aborted (.hookPanic 6) suspended [.user 6]) ∧
    run good (· == 8) cells = some (.aborted (.hookPanic 8) suspended [.user 6,.user 8]) ∧
    run (graph caps hooks.reverse) never cells = some (.done (.int 4) cells [.user 8,.user 6]) ∧
    run good never cells = some (.done (.int 4) cells [.user 6,.user 8]) := ⟨rfl,rfl,rfl,rfl⟩

theorem invocationRecovery (f : Activation) (st : List Saved) :
    closureStep f st [(.Exclusive,(0,[]))] (some (.changeTo 0 [] 9)) [.saveClosure] 5 = .bad ∧
    closureStep f st [(.Exclusive,(0,[]))] (some (.changeTo 0 [] 9)) [] 5 =
      .next ⟨f,st,.capture [(.Exclusive,(0,[]))] (.validate [(.Via 0 [],true)]
        (.jobs [] [] (.restore f.current 5)))⟩ ∧
    closureStep f st [(.Exclusive,(0,[]))] (some (.changeTo 0 [] 9)) [.call,.readOwner (1,[]),.call] 5 =
      .next ⟨f,st,.capture [(.Exclusive,(0,[]))] (.validate [(.Via 0 [],true)]
        (.jobs [.assign (.Via 0 []) (.lit (.int 9)),.inspect (.copyInt (.Owner (1,[]))),
          .assign (.Via 0 []) (.lit (.int 9))] [] (.restore f.current 5)))⟩ := ⟨rfl,rfl,rfl⟩

end Core0.GraphCallback.Controls
