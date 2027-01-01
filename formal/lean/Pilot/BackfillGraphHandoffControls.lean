import Pilot.BackfillGraphHandoffLink

set_option autoImplicit false
set_option maxRecDepth 8192
set_option maxHeartbeats 3000000
namespace Core0.GraphHandoff.Controls
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphForward GraphNested GraphRegion GraphScope GraphJobs GraphNames GraphIndex GraphApply
open CallCases (run never descriptor)

def copy := descriptor [(.byBorrow,intTy)] (.scopedTree intTy (.default false))
def x : access := .Owner (0,[])
def y : access := .Owner (1,[])
def z : access := .Owner (2,[])
def graphs (fs : List (Core2.Definition × Nat)) (main callees : List Node) : Program :=
  ⟨fs,fun pc => if pc < 4 then main[pc]? else callees[pc-4]?,fun _ => none⟩
def graph (main : List Node) := graphs [(copy,4)] main [.eval (.atom (.copyInt (.Via 0 []))) .hand]
def bind_to (slot : Nat) := Node.eval (.call 0 [.lend x]) (.bindScoped (.store (.Owner (slot,[])) 1))
def call := bind_to 1
def read (a : access) (dst : Sink) := Node.eval (.atom (.copyInt a)) dst
def put (a : access) (q : Nat) := Node.eval (.atom (.lit (.int 9))) (.store a q)
def good := graph [call,read y (.store z 2),.endChild 3,read z .give]
def F0 : Facts := [.int true,.int false,.int true]
def F3 : Facts := [.int true,.int true,.int true]
def store0 (a : Int) : Store := [occupied (.int a),emptyCells intTy,occupied (.int 0)]
def final (a : Int) : Store := [occupied (.int a),emptyCells intTy,occupied (.int a)]
def child_of (d : Core2.Definition) (args : List Core2.Argument) (slot : Nat) : Level :=
  match symReserve3 (mainD intTy) [] true [] d.parameters (args.map plain) with
  | some (_,some ((_,sn),chn) :: rest) => .lChild .Shared (sext sn []) chn
      (pin slot :: (.Shared,sn) :: rest.map fun r => match r with
      | some ((_,s),_) => (.Shared,s)
      | none => (.Shared,sn))
  | _ => .lHidden

def bound : List LJ := [(child_of copy [.lend x] 1,[.retireLocal 1])]
def ended : List LJ := [(.lHidden,[])]
def evidence : List (List Row8) := [[(((4,Core2.entryFacts copy),[]),no_names)]]
def rows (rs : List (Facts × List LJ)) : List Row8 :=
  ((List.range rs.length).zip rs).map fun (n,G,ls) => (((n,G),ls),no_names)
def main_rows := rows [(F0,[]),(F3,bound),(F3,bound),(F0,ended)]
def v11r (gr : Program) (ev : List (List Row8)) (rs : List Row8) :=
  validate11 gr (fun _ => none) (fun _ => none) [] ev 0 F0 rs intTy F0
def v11 (gr : Program) (rs : List Row8) := v11r gr evidence rs

theorem accepted : v11 good main_rows = true := by rfl
theorem certified_good : certified good (specOf intTy F0) 0 F0 :=
  validated11_certified good (fun _ => none) (fun _ => none) [] evidence 0 F0 main_rows intTy F0 accepted
theorem runs (a : Int) : run good never (store0 a) = some (.done (.int a) (final a) []) := by rfl

def wrong (gr : Program) := ∀ a, run gr never (store0 a) = some .wrong
def late := graph [call,.endChild 2,put x 3,read y .give]
def leave := graph [call,.fallTo 2,read x .give]
def via := graph [call,.endChild 2,read (.Via 0 []) (.store z 3),read z .give]
theorem after_end :
    v11 late (rows [(F0,[]),(F3,bound),(F0,ended),(F0,ended)]) = false ∧ wrong late ∧
    v11 leave (rows [(F0,[]),(F3,bound),(F0,[])]) = false ∧ wrong leave ∧
    v11 via (rows [(F0,[]),(F3,bound),(F0,ended),(F0,ended)]) = false ∧ wrong via :=
  ⟨by rfl,fun _ => by rfl,by rfl,fun _ => by rfl,by rfl,fun _ => by rfl⟩

def esc := graph [.eval (.call 0 [.lend x]) (.bindScoped .give),read z .give]
def stale := graph [bind_to 2,.endChild 2,put z 3,read x .give]
def onto := graph [bind_to 0,.endChild 2,put x 3,read x .give]
theorem escape :
    v11 esc (rows [(F0,[]),(F0,[])]) = false ∧ wrong esc ∧
    v11 stale (rows [(F0,[]),(F0,[(child_of copy [.lend x] 2,[.retireLocal 2])]),
      ([.int true,.int false,.int false],ended),(F0,ended)]) = false ∧
    v11 onto (rows [(F0,[]),(F0,[(child_of copy [.lend x] 0,[.retireLocal 0])]),
      ([.int false,.int false,.int true],ended),(F0,ended)]) = false ∧ wrong onto :=
  ⟨by rfl,fun _ => by rfl,by rfl,by rfl,fun _ => by rfl⟩

def inside (n : Node) := graph [call,n,.endChild 3,read z .give]
def lend_origin := inside (.borrow .Exclusive x 2)
def move_origin := inside (.eval (.atom (.move (0,[]))) (.store z 2))
def write_bound := inside (put y 2)
def move_bound := inside (.eval (.atom (.move (1,[]))) (.store z 2))
def inside_rows := rows [(F0,[]),(F3,bound),(F3,bound),(F0,ended)]
theorem frozen_inside : v11 lend_origin inside_rows = false ∧ wrong lend_origin ∧
    v11 move_origin inside_rows = false ∧ wrong move_origin ∧
    v11 write_bound inside_rows = false ∧ wrong write_bound ∧
    v11 move_bound inside_rows = false ∧ wrong move_bound :=
  ⟨by rfl,fun _ => by rfl,by rfl,fun _ => by rfl,by rfl,fun _ => by rfl,by rfl,fun _ => by rfl⟩

def pair := descriptor [(.byBorrow,intTy),(.byBorrow,intTy)] (.scopedTree intTy (.default false))
def both (main : List Node) := graphs [(pair,4)] main [.eval (.atom (.copyInt (.Via 0 []))) .hand]
def call2 := Node.eval (.call 0 [.lend x,.lend z]) (.bindScoped (.store (.Owner (1,[])) 1))
def bound2 : List LJ := [(child_of pair [.lend x,.lend z] 1,[.retireLocal 1])]
def evidence2 : List (List Row8) := [[(((4,Core2.entryFacts pair),[]),no_names)]]
def both_good := both [call2,.endChild 2,put z 3,read z .give]
def both_bad := both [call2,put z 2,.endChild 3,read z .give]
theorem two_origins :
    v11r both_good evidence2 (rows [(F0,[]),(F3,bound2),(F0,ended),(F0,ended)]) = true ∧
    (∀ a, run both_good never (store0 a) =
      some (.done (.int 9) [occupied (.int a),emptyCells intTy,occupied (.int 9)] [])) ∧
    v11r both_bad evidence2 (rows [(F0,[]),(F3,bound2),(F3,bound2),(F0,ended)]) = false ∧ wrong both_bad :=
  ⟨by rfl,fun _ => by rfl,by rfl,fun _ => by rfl⟩

def plain_give := graphs [(copy,4)] [call,read y (.store z 2),.endChild 3,read z .give]
  [.eval (.atom (.copyInt (.Via 0 []))) .give]
theorem rejected : v11 plain_give main_rows = false ∧ wrong plain_give ∧
    validate10 good (fun _ => none) (fun _ => none) [] evidence 0 F0 main_rows intTy F0 = false :=
  ⟨by rfl,fun _ => by rfl,by rfl⟩

def cleanup (k : Sink) : List Node := [.openRegion .block 5,.defer [.assign (.Via 0 []) (.lit (.int 5))] 6,
  .eval (.atom (.copyInt (.Via 0 []))) k]
def mutcopy := descriptor [(.byMut,intTy)] (.scopedTree intTy (.default false))
theorem frozen :
    wrong (graphs [(mutcopy,4)] [call,read y (.store z 2),.endChild 3,read z .give] (cleanup .hand)) ∧
    wrong (graphs [(mutcopy,4)] [call,read y (.store z 2),.endChild 3,read z .give] (cleanup .give)) ∧
    hand11 mutcopy [(.lOpen .block,[.assign (.Via 0 []) (.lit (.int 5))])] no_names
      (Core2.entryFacts mutcopy) (.copyInt (.Via 0 [])) = false := ⟨fun _ => by rfl,fun _ => by rfl,by rfl⟩

-- The static vacancy check rejects stale, although this particular execution succeeds.
theorem stale_runs (a : Int) : run stale never (store0 a) =
    some (.done (.int a) [occupied (.int a),emptyCells intTy,occupied (.int 9)] []) := by rfl

theorem queue_recovery :
    end11 (mainD intTy) main_rows [(child_of copy [.lend x] 1,[.hook 3,.retireLocal 1])] no_names F3 3 = false ∧
    end11 (mainD intTy) main_rows [(child_of copy [.lend x] 1,[.retireLocal 1,.hook 3])] no_names F3 3 = false ∧
    end11 (mainD intTy) main_rows bound no_names F3 3 = true ∧
    v11r good [] main_rows = false ∧ v11r good evidence main_rows = true := ⟨by rfl,by rfl,by rfl,by rfl,by rfl⟩

end Core0.GraphHandoff.Controls
