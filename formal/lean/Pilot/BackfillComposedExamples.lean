import Pilot.BackfillComposedProofs

set_option autoImplicit false

namespace Core0.Composed.Examples
open Pilot.Memory Pilot.Ownership
open Core0.Exit (Region liveLoans)

def p : place := (0,[])
def owner := access.Owner p
def view := Expr.copyInt (.Via 0 [])
def set_to (z : Int) := Job.ownerOp (.setInt p z)
def read := Job.ownerOp (.readAt p)
def loop := Exit.Boundary.iter 0 6

def sample (action : Job) : Program :=
  ⟨fun pc => match pc with
   | 0 => some (.enter loop 1)
   | 1 => some (.defer [set_to 2] 2)
   | 2 => some (.lend .Shared p 3)
   | 3 => some (.defer [action] 4)
   | 4 => some (.branch view 6 5)
   | 5 => some (.jump .again)
   | 6 => some (.jump (.stopLoop view))
   | 7 => some (.enter .block 8)
   | 8 => some (.defer [set_to 9] 9)
   | 9 => some (.defer [.hook 3] 10)
   | 10 => some (.jump (.give (.move p)))
   | _ => none,
   fun pc => match pc with
   | 6 => some (owner,7)
   | _ => none⟩

def full : Facts := [.int true]
def empty : Facts := [.int false]
def iter : Region Job := ⟨loop,[],[]⟩
def outer := push [set_to 2] iter
def loan : Region Job := ⟨.block,[(.Shared,p)],[]⟩
def inner := push [read] loan
def block : Region Job := ⟨.block,[],[]⟩
def restore := push [set_to 9] block
def final := push [.hook 3] restore

inductive Inv : Invariant where
  | p0 : Inv 0 [] full
  | p1 : Inv 1 [iter] full
  | p2 : Inv 2 [outer] full
  | p3 : Inv 3 [loan,outer] full
  | p4 : Inv 4 [inner,outer] full
  | p5 : Inv 5 [inner,outer] full
  | p6 : Inv 6 [inner,outer] full
  | p7 : Inv 7 [] full
  | p8 : Inv 8 [block] full
  | p9 : Inv 9 [restore] full
  | p10 : Inv 10 [final] full

def restored (F : Facts) := F = full

theorem view_ok : ExprType (liveLoans [inner,outer]) full view intTy full :=
  .copy (p := p) (base := some p) rfl ⟨.int true,rfl,rfl⟩ rfl

theorem loop_cleanup : Panics.Path full (pending [inner,outer] []) full := by
  refine Panics.Path.next _ (.cleanup [(.Shared,p)] (.readAt p)) full [.cleanup [] (.setInt p 2)] _ ?_ ?_
  · exact .tCleanup _ _ _ _ (.readOK (.copy (p := p) (base := none) rfl trivial rfl))
  · exact .next _ _ full _ _ (.tCleanup _ _ _ _ (.setOK (old := .int true) rfl rfl rfl rfl)) (.stop _)

theorem final_cleanup : Panics.Path empty (pending [final] []) full := by
  refine Panics.Path.next _ (.dropEvent (.user 3)) empty [.cleanup [] (.setInt p 9)] _ (.tDrop _ _) ?_
  exact .next _ _ full _ _ (.tCleanup _ _ _ _ (.setOK (old := .int false) rfl rfl rfl rfl)) (.stop _)

theorem graph_checks : closed (sample read) Inv intTy restored := by
  intro pc s F H
  cases H <;> refine ⟨_,rfl,?_⟩
  · exact .enterOK _ _ _ _ .p1
  · exact .deferOK _ _ _ _ _ .p2
  · exact .lendOK _ _ _ _ _ rfl ⟨.int true,rfl,rfl⟩ .p3
  · exact .deferOK _ _ _ _ _ .p4
  · exact .branchOK _ _ _ _ _ _ view_ok .p6 .p5
  · refine .jumpOK _ _ _ _ _ .literal ?_
    intro v _
    exact ⟨[inner,outer],[],.go 0,full,Exit.splitExact.mp rfl,loop_cleanup,Inv.p0⟩
  · refine .jumpOK _ _ _ _ _ view_ok ?_
    intro v S
    refine ⟨[inner,outer],[],.leaveLoop 6 v,full,Exit.splitExact.mp rfl,loop_cleanup,
      owner,7,full,rfl,?_,Inv.p7⟩
    rw [S]
    exact ⟨p,none,.int true,rfl,trivial,rfl,rfl,rfl⟩
  · exact .enterOK _ _ _ _ .p8
  · exact .deferOK _ _ _ _ _ .p9
  · exact .deferOK _ _ _ _ _ .p10
  · refine .jumpOK _ _ _ intTy empty (.move (t := .int true) rfl rfl rfl rfl) ?_
    intro v S
    exact ⟨[final],[],.leaveFn v,full,Exit.splitExact.mp rfl,final_cleanup,rfl,S,rfl⟩

def cell (z : Int) : Store := [.int (some z)]
def start (z : Int) : State := ⟨cell z,[],.at 0 []⟩

theorem initial (z : Int) : Matches full (cell z) := .cons (.int fun _ => ⟨z,rfl⟩) .nil

theorem every_input (z : Int) (fails : Nat → Bool) (c : State)
    (path : Reaches (sample read) fails (start z) c) :
    typed (sample read) Inv intTy restored c ∧
    safe (sample read) Inv intTy restored (advance (sample read) fails c) :=
  composed_safety _ _ _ _ fails graph_checks 0 full _ .p0 (initial z) c path

set_option maxRecDepth 8192
set_option maxHeartbeats 2000000

theorem goes_around_once : observe 40 (sample read) (fun _ => false) (start 0) =
    some (.done (.int 2) (cell 9) [.user 3]) := rfl

theorem saved_before_cleanup : observe 40 (sample read) (fun _ => false) (start 4) =
    some (.done (.int 4) (cell 9) [.user 3]) := rfl

theorem abort_skips_restore : observe 40 (sample read) (fun _ => true) (start 4) =
    some (.abort (.hookPanic 3) [.int none] [.user 3]) := rfl

theorem bad_cleanup : observe 40 (sample (set_to 8)) (fun _ => false) (start 4) = some .wrong := rfl

theorem cannot_certify (I : Invariant) (result : Ty) (post : Facts → Prop) (F : Facts)
    (graph : closed (sample (set_to 8)) I result post) (entry : I 0 [] F) (init : Matches F (cell 4)) :
    False := no_wrong _ _ _ _ graph (fun _ => false) 40 (start 4) ⟨F,init,entry⟩ bad_cleanup

theorem cannot_hide_return (I : Invariant) (result : Ty) (F : Facts)
    (graph : closed (sample read) I result (fun _ => False)) (entry : I 0 [] F)
    (init : Matches F (cell 4)) : False := by
  have S := observed_safe _ _ _ _ graph (fun _ => false) 40 (start 4) _ ⟨F,init,entry⟩ saved_before_cleanup
  obtain ⟨_,_,_,impossible⟩ := S
  exact impossible

def conditional : Program :=
  ⟨fun pc => match pc with
   | 0 => some (.enter .block 1)
   | 1 => some (.branch (.copyInt owner) 2 3)
   | 2 => some (.defer [set_to 8] 3)
   | 3 => some (.jump (.fallTo 4))
   | 4 => some (.jump (.give (.copyInt owner)))
   | _ => none, fun _ => none⟩

theorem skipped : observe 12 conditional (fun _ => false) (start 0) =
    some (.done (.int 0) (cell 0) []) := rfl

theorem reached : observe 12 conditional (fun _ => false) (start 1) =
    some (.done (.int 8) (cell 8) []) := rfl

def stale : Program :=
  ⟨fun pc => match pc with
   | 0 => some (.enter .block 1)
   | 1 => some (.defer [read] 2)
   | 2 => some (.jump (.give (.move p)))
   | _ => none, fun _ => none⟩

theorem stale_is_wrong : observe 8 stale (fun _ => true) (start 4) = some .wrong := rfl

theorem stale_has_no_typing (I : Invariant) (result : Ty) (post : Facts → Prop) (F : Facts)
    (graph : closed stale I result post) (entry : I 0 [] F) (init : Matches F (cell 4)) :
    False := no_wrong _ _ _ _ graph (fun _ => true) 8 (start 4) ⟨F,init,entry⟩ stale_is_wrong

def none : Nat → Bool := fun _ => false
def prog (c : Nat → Option Node) : Program := ⟨c,fun _ => Option.none⟩

theorem falling_to_a_node_with_no_code :
    observe 6 (prog (fun pc => match pc with
      | 0 => some (.enter (.iter 0 9) 1)
      | 1 => some (.jump (.fallTo 2))
      | _ => Option.none)) none (start 4) = some .wrong := rfl

theorem defer_outside_any_frame :
    observe 4 (prog (fun pc => match pc with
      | 0 => some (.defer [set_to 7] 1)
      | 1 => some (.jump (.give (.copyInt owner)))
      | _ => Option.none)) none (start 4) = some .wrong := rfl

theorem break_outside_any_loop :
    observe 4 (prog (fun pc => match pc with
      | 0 => some (.jump (.stopLoop (.copyInt owner)))
      | _ => Option.none)) none (start 4) = some .wrong := rfl

end Core0.Composed.Examples
