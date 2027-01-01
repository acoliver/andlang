import Pilot.BackfillOgData

set_option autoImplicit false

namespace Core0.OgData.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphNames GraphJobs GraphCallback GraphHandoff

theorem program_eq (fs : List (Core2.Definition × Nat)) (ops : List Node)
    (rs : List (Option (access × Nat))) : program fs ops rs =
    ⟨fs, fun pc => ops[pc]?, fun pc => rs[pc]?.join⟩ := rfl

def graph (fs : List (Core2.Definition × Nat)) (ops : List Node) : Program :=
  program fs ops (List.replicate ops.length none)

def intT : Ty := .int ()
def unitT : Ty := .unit ()
def pairT : Ty := .record intT intT

def localFn (locals : List Ty) : Core2.Definition :=
  .mk [] (.owned unitT) locals .skip (.returnOwned (.atom (.lit (.unit ()))))

def takePair : Core2.Definition :=
  .mk [(.byTake, pairT)] (.owned intT) [] .skip (.returnOwned (.atom (.lit (.unit ()))))

def compareFn : Core2.Definition :=
  .mk [(.byBorrow, intT), (.byTake, intT)] (.owned intT) [] .skip (.returnOwned (.atom (.lit (.unit ()))))

def unitNode : Node := .eval (.atom (.lit (.unit ()))) .give
def zeroNode : Node := .eval (.atom (.lit (.int 0))) .give

def moveStart (second : Int) : List Node :=
  [.eval (.call 1 []) .give, .openRegion .block 2,
   .eval (.atom (.copyInt (.Owner (0,[.Snd])))) .give, .openRegion .block 4, .declare 0 5,
   .eval (.atom (.lit (.record (.int 1) (.int second)))) (.store (.Owner (0,[])) 6), .declare 1 7]

theorem moved_g_eq : OgMoved.g = graph [(takePair,1),(localFn [pairT,intT,intT],3)]
    (moveStart 2 ++ [.eval (.call 0 [.takeMove (0,[])]) (.store (.Owner (1,[])) 8),
      .declare 2 9, .eval (.call 0 [.takeMove (0,[])]) (.store (.Owner (2,[])) 10), unitNode]) := rfl

theorem branch_g_eq : OgBranchMoved.g = graph [(takePair,1),(localFn [pairT,intT],3),(compareFn,14)]
    (moveStart 2 ++ [.eval (.atom (.lit (.int 0))) (.store (.Owner (1,[])) 8),
      .eval (.call 2 [.lend (.Owner (1,[])),.takeLiteral (.int 0)]) (.test 9 12),
      .openRegion .block 10, .eval (.call 0 [.takeMove (0,[])]) (.store (.Owner (1,[])) 11),
      .fallTo 12, .eval (.call 0 [.takeMove (0,[])]) (.store (.Owner (1,[])) 13), unitNode, zeroNode]) := rfl

theorem loop_g_eq : OgLoopMoved.g = graph [(takePair,1),(localFn [pairT,intT],3),(compareFn,16)]
    (moveStart 1 ++ [.eval (.atom (.lit (.int 0))) (.store (.Owner (1,[])) 8), .openRegion (.iter 8 8) 9,
      .eval (.call 2 [.lend (.Owner (1,[])),.takeLiteral (.int 2)]) (.test 10 14),
      .openRegion .block 11, .eval (.call 0 [.takeMove (0,[])]) (.store (.Owner (1,[])) 12),
      .fallTo 13, .continueLoop, .fallTo 15, unitNode, zeroNode]) := rfl

def sourceFn : Core2.Definition :=
  .mk [] (.owned intT) [] .skip (.returnOwned (.atom (.lit (.unit ()))))

def writeFn : Core2.Definition :=
  .mk [(.byMut,intT)] (.owned unitT) [] .skip (.returnOwned (.atom (.lit (.unit ()))))

def viewStart (slot : Nat) : List Node :=
  [.eval (.call 0 []) .give, .openRegion .block 2, .declare slot 3,
   .eval (.atom (.lit (.int 0))) (.store (.Owner (slot,[])) 4), .declare 0 5]

def viewEnd : List Node :=
  [.perform (.touch 1) 10, .perform (.last 1) 11, .perform (.last 1) 12, unitNode, zeroNode, unitNode]

theorem reassign_g_eq : OgPairReassignBad.g = graph
    [(localFn [intT,unitT,intT],1),(sourceFn,13),(writeFn,14)]
    (viewStart 2 ++ [.eval (.call 1 []) (.store (.Owner (0,[])) 6), .perform (.watch 1 (2,[]) []) 7,
      .perform (.watch 1 (0,[]) []) 8, .eval (.call 2 [.lend (.Owner (0,[]))]) (.ignore 9)] ++ viewEnd) := rfl

theorem alias_g_eq : OgPairAliasBad.g = graph
    [(localFn [intT,unitT,unitT,intT],1),(sourceFn,18),(writeFn,19)]
    (viewStart 3 ++ [.eval (.call 1 []) (.store (.Owner (0,[])) 6), .perform (.watch 1 (3,[]) []) 7,
      .perform (.watch 1 (0,[]) []) 8, .perform (.alias 2 1) 9, .perform (.watch 1 (3,[]) []) 10,
      .eval (.call 2 [.lend (.Owner (0,[]))]) (.ignore 11), .perform (.touch 2) 12,
      .perform (.last 2) 13, .perform (.touch 1) 14, .perform (.last 1) 15,
      .perform (.last 1) 16, .perform (.last 2) 17, unitNode, zeroNode, unitNode]) := rfl

theorem field_g_eq : OgPairFieldsBad.g = graph
    [(localFn [pairT,unitT,intT],1),(sourceFn,13),(writeFn,14)]
    (viewStart 2 ++ [.eval (.call 1 []) (.store (.Owner (0,[.Fst])) 6),
      .eval (.call 1 []) (.store (.Owner (0,[.Snd])) 7), .perform (.watch 1 (0,[.Fst]) []) 8,
      .eval (.call 2 [.lend (.Owner (0,[.Fst]))]) (.ignore 9)] ++ viewEnd) := rfl

def tagged (t : Ty) : Ty := .record intT (.record unitT t)

def readFn (t : Ty) : Core2.Definition :=
  .mk [(.byBorrow,tagged t)] (.owned intT) [] .skip (.returnOwned (.atom (.lit (.unit ()))))

theorem payload_g_eq : OgPairCopyPayloadBad.g = graph
    [(localFn [tagged intT,unitT],1),(sourceFn,16),(readFn intT,17)]
    [.eval (.call 0 []) .give, .openRegion .block 2, .declare 0 3,
     .eval (.atom (.lit (.record (.int 1) (.record (.unit ()) (.int 0))))) (.store (.Owner (0,[])) 4),
     .eval (.call 1 []) (.store (.Owner (0,[.Snd,.Snd])) 5),
     .eval (.call 2 [.lend (.Owner (0,[]))]) (.test 6 13), .openRegion .block 7,
     .perform (.watch 2 (0,[.Snd,.Snd]) []) 8,
     .eval (.atom (.lit (.record (.int 0) (.record (.unit ()) (.int 0))))) (.store (.Owner (0,[])) 9),
     .perform (.touch 2) 10, .perform (.last 2) 11, .perform (.last 2) 12, .fallTo 13,
     .perform (.last 2) 14, .perform (.last 2) 15, unitNode, zeroNode, zeroNode] := rfl

def armStart : List Node :=
  [.eval (.call 0 []) .give, .openRegion .block 2, .declare 0 3,
   .eval (.atom (.lit (.record (.int 1) (.record (.unit ()) (.record (.int 0) (.int 0)))))) (.store (.Owner (0,[])) 4),
   .eval (.atom (.lit (.int 5))) (.store (.Owner (0,[.Snd,.Snd,.Fst])) 5),
   .eval (.call 1 []) (.store (.Owner (0,[.Snd,.Snd,.Snd])) 6),
   .eval (.call 2 [.lend (.Owner (0,[]))]) (.test 7 18), .openRegion .block 8,
   .perform (.watch 2 (0,[.Snd,.Snd]) [.Fst]) 9, .perform (.watch 3 (0,[.Snd,.Snd]) [.Snd]) 10,
   .eval (.atom (.lit (.record (.int 0) (.record (.unit ()) (.record (.int 0) (.int 0)))))) (.store (.Owner (0,[])) 11),
   .perform (.touch 2) 12, .perform (.touch 3) 13, .perform (.last 2) 14,
   .perform (.last 3) 15, .perform (.last 2) 16, .perform (.last 3) 17]

theorem arm_g_eq : OgPairMatchArmBad.g = graph
    [(localFn [tagged pairT,unitT],1),(sourceFn,25),(readFn pairT,26)]
    (armStart ++ [.fallTo 20, .openRegion .block 19, .fallTo 20, .perform (.last 2) 21,
      .perform (.last 3) 22, .perform (.last 2) 23, .perform (.last 3) 24, unitNode, zeroNode, zeroNode]) := rfl

theorem pattern_g_eq : OgPairPatternBad.g = graph
    [(localFn [tagged pairT,unitT],1),(sourceFn,23),(readFn pairT,24)]
    (armStart ++ [.fallTo 18, .perform (.last 2) 19, .perform (.last 3) 20,
      .perform (.last 2) 21, .perform (.last 3) 22, unitNode, zeroNode, zeroNode]) := rfl

end Core0.OgData.Contracts
