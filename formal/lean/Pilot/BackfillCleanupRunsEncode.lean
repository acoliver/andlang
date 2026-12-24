import Pilot.BackfillCleanupRuns
import Pilot.Extracted

/- GraphApply.validate10 is available in the extraction. Translate the entire
   CallGraph.Program input type, including suspended arguments, without a
   PC cutoff or a default for unsupported constructors. -/
set_option autoImplicit false
namespace Core0.CleanupRuns.Encode
open Pilot.Memory Pilot.Ownership CallGraph Machine

def positive : Nat → r_positive
  | 0 => .r_XH
  | n+1 => r_succ (positive n)

def integer : Int → r_z
  | .ofNat 0 => .r_Z0
  | .ofNat (n+1) => .r_Zpos (positive n)
  | .negSucc n => .r_Zneg (positive n)

def magnitude : r_positive → Nat
  | .r_XH => 1
  | .r_XO n => 2 * magnitude n
  | .r_XI n => 2 * magnitude n + 1

theorem succMagnitude (p : r_positive) : magnitude (r_succ p) = magnitude p + 1 := by
  induction p <;> simp_all [r_succ, magnitude] <;> omega

theorem positiveMagnitude (n : Nat) : magnitude (positive n) = n + 1 := by
  induction n <;> simp_all [positive, magnitude, succMagnitude]

def readInt : r_z → Int
  | .r_Z0 => 0
  | .r_Zpos p => .ofNat (magnitude p)
  | .r_Zneg p => -Int.ofNat (magnitude p)

theorem readInteger (z : Int) : readInt (integer z) = z := by
  match z with
  | .ofNat 0 => rfl
  | .ofNat (n+1) | .negSucc n => simp only [integer, readInt, positiveMagnitude] <;> rfl

def fields (fs : path) : r_path := fs.map fun | .Fst => .r_Fst | .Snd => .r_Snd
def loc (p : place) : r_place := (p.1, fields p.2)
def ref : access → r_access
  | .Owner p => .r_Owner (loc p)
  | .Via i fs => .r_Via i (fields fs)

def permission : mode → r_mode
  | .Shared => .r_Shared
  | .Exclusive => .r_Exclusive

def locks (ls : loans) : r_loans := ls.map fun (m, p) => (permission m, loc p)

def ty : Ty → r_ty
  | .int u => .r_Int u
  | .unit u => .r_Unit u
  | .record a b => .r_Record (ty a) (ty b)

def value : Value → r_value
  | .int z => .r_Int (integer z)
  | .unit u => .r_Unit u
  | .record a b => .r_Record (value a) (value b)

def slot : Tree Option → r_tree Option
  | .int z => .r_Int (z.map integer)
  | .unit u => .r_Unit u
  | .record a b => .r_Record (slot a) (slot b)

def atom : Expr → r_expr
  | .lit v => .r_Lit (value v)
  | .copyInt a => .r_CopyInt (ref a)
  | .move p => .r_Move (loc p)
  | .viewAsValue p => .r_ViewAsValue (loc p)

def passing : Core1.Passing → r_passing
  | .byBorrow => .r_ByBorrow
  | .byMut => .r_ByMut
  | .byTake => .r_ByTake

def formals (ps : Core1.Formals) : r_formals := ps.map fun (m, t) => (passing m, ty t)

def origins : Core1.Origins → r_origins
  | .default b => .r_Default b
  | .named ns => .r_Named ns

def result : Core1.Result → r_result
  | .owned t => .r_Owned (ty t)
  | .view m t o => .r_View (permission m) (ty t) (origins o)
  | .scopedTree t o => .r_Scoped (ty t) (origins o)

mutual
  def expression : Core2.Expression → r_expression0
    | .atom e => .r_Atom0 (atom e)
    | .call f args => .r_Call0 f (arguments args)
  def arguments : List Core2.Argument → List r_argument0
    | [] => []
    | a :: rest => argument a :: arguments rest
  def argument : Core2.Argument → r_argument0
    | .lend a => .r_Lend0 (ref a)
    | .takeMove p => .r_TakeMove0 (loc p)
    | .takeLiteral v => .r_TakeLiteral0 (value v)
    | .takeExpr e => .r_TakeExpr (expression e)
end

def statement : Core2.Statement → r_statement0
  | .skip => .r_Skip0
  | .eval e => .r_Eval0 (expression e)
  | .assign a e => .r_Assign0 (ref a) (expression e)
  | .seq a b => .r_Seq0 (statement a) (statement b)
  | .branch e a b => .r_If0 (expression e) (statement a) (statement b)
  | .loop e b => .r_While0 (expression e) (statement b)
  | .borrow m a b => .r_Borrow0 (permission m) (ref a) (statement b)
  | .refCall f args b => .r_RefCall0 f (arguments args) (statement b)

def tail : Core2.Tail → r_tail0
  | .returnOwned e => .r_ReturnOwned0 (expression e)
  | .returnView a => .r_ReturnView0 (ref a)
  | .returnIf e a b => .r_ReturnIf0 (expression e) (tail a) (tail b)

def descriptor (d : Core2.Definition) : r_definition0 :=
  .r_Def0 (formals d.parameters) (result d.returns) (d.locals.map ty) (statement d.body) (tail d.final)

def grant (g : Core1.Grant) : r_grant :=
  .r_Grant (permission g.grantMode) (loc g.target) g.ancestors (locks g.footprint)

def scope (s : Core2.Scope) : r_scope0 :=
  .r_Scope0 (.r_Scope (s.granted.active.map grant) s.granted.names) (locks s.pending)

def sink : Sink → r_sink
  | .carry f n k => .r_Carry f n (sink k)
  | .indexMut n p q => .r_IndexMut n (loc p) q
  | .indexInto n p q => .r_IndexInto n (loc p) q
  | .ignore q => .r_Ignore q
  | .store a q => .r_Store0 (ref a) q
  | .test y n => .r_Test y n
  | .give => .r_Give0
  | .leave => .r_Leave
  | .bindView q => .r_BindView q
  | .bindScoped k => .r_BindScoped (sink k)
  | .argument d pc ps args slots gs s k => .r_Argument (descriptor d) pc (formals ps)
      (arguments args) (slots.map slot) (gs.map (Option.map grant)) (scope s) (sink k)
  | .hand => .r_Hand

def job : Job → r_job0
  | .watchMut n p fs => .r_WatchMut n (loc p) (fields fs)
  | .setMut n v => .r_SetMut n (value v)
  | .lastMut n => .r_LastMut n
  | .watch n p fs => .r_Watch n (loc p) (fields fs)
  | .watchAt n a fs => .r_WatchAt n (ref a) (fields fs)
  | .touchAt n => .r_TouchAt n
  | .alias d s => .r_Alias d s
  | .last n => .r_Last0 n
  | .touch n => .r_Touch n
  | .inspect e => .r_Inspect0 (atom e)
  | .assign a e => .r_Assign2 (ref a) (atom e)
  | .retireLocal i => .r_RetireLocal i
  | .raise => .r_Raise0
  | .assert b => .r_Assert1 b
  | .hook n => .r_Hook0 n

def body : Captures.Body → r_body
  | .inspect n fs => .r_Inspect n (fields fs)
  | .changeTo n fs z => .r_ChangeTo n (fields fs) (integer z)
  | .both a b => .r_Both (body a) (body b)

def use : Captures.Use → r_use
  | .call => .r_Call1
  | .readOwner p => .r_ReadOwner (loc p)
  | .writeOwner p z => .r_WriteOwner (loc p) (integer z)
  | .saveClosure => .r_SaveClosure

def boundary : Core0.Exit.Boundary → r_boundary
  | .block => .r_Block
  | .iter h a => .r_Iter h a

def node : Node → r_node0
  | .passCallback b r f cs args k => .r_PassCallback b r f (cs.map ref) (arguments args) (sink k)
  | .applyCallback args k => .r_ApplyCallback (arguments args) (sink k)
  | .withClosure cs b us q => .r_WithClosure (locks cs) (b.map body) (us.map use) q
  | .readMut n k => .r_ReadMut n (sink k)
  | .readNamed n k => .r_ReadNamed n (sink k)
  | .eval e k => .r_Eval2 (expression e) (sink k)
  | .openRegion b q => .r_Open (boundary b) q
  | .borrow m a q => .r_Borrow2 (permission m) (ref a) q
  | .endChild q => .r_EndChild q
  | .declare i q => .r_Declare i q
  | .defer jobs q => .r_Defer0 (jobs.map job) q
  | .perform j q => .r_Perform0 (job j) q
  | .fallTo q => .r_FallTo0 q
  | .continueLoop => .r_Continue0
  | .returnView n fs => .r_ReturnView1 n (fields fs)

def program (g : Program) : r_program2 :=
  .r_Program2 (g.functions.map fun (d, n) => (descriptor d, n))
    (fun pc => (g.code pc).map node)
    (fun pc => (g.receive pc).map fun (a, n) => (ref a, n))

end Core0.CleanupRuns.Encode
