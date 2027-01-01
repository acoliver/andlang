import Pilot.BackfillComposedExamples

set_option autoImplicit false
namespace Core0.Composed.Contracts
open Pilot.Memory Pilot.Ownership
open Core0.Exit (liveLoans Target)
open Core0.Panics (Instruction Reason)

theorem instruction_eq (L : loans) (a : Job) : instruction L a = match a with
  | .ownerOp op => .cleanup L op
  | .fail => .raise
  | .assert b => .assert b
  | .bounds i n => .checkIndex i n
  | .hook id => .dropEvent (.user id) := by cases a <;> rfl

theorem pending_eq (out keep : Frames) : pending out keep =
    (Exit.drain [] keep out).map (fun j => instruction j.1 j.2) := rfl

theorem operand_eq (j : Edge) : operand j = match j with
  | .give e | .stopLoop e => e
  | _ => .lit (.unit ()) := by cases j <;> rfl

theorem signal_eq (j : Edge) (v : Value) : signal j v = match j with
  | .fallTo p => .fall p
  | .again => .next
  | .give _ => .ret v
  | .stopLoop _ => .brk v := by cases j <;> rfl

theorem push_eq (body : List Job) (r : Exit.Region Job) :
    push body r = ⟨r.kind,r.held,body ++ r.actions⟩ := rfl

section
variable (g : Program) (fails : Nat → Bool) (M : Store) (log : Trace) (s : Frames)

theorem resume_eq (op : Instruction) (k : Control) : resumeJob fails op M log k =
    match Panics.one fails M log op with
    | .resume N t => .more ⟨N,t,k⟩
    | .aborted r t => .abort r M t
    | .stuck => .wrong := rfl

theorem deliver_eq (t : Target) : deliver g M log s t = match t with
  | .go p => .more ⟨M,log,.at p s⟩
  | .leaveFn v => match s with
    | [] => .done v M log
    | _ => .wrong
  | .leaveLoop p v => match g.receive p with
    | some (a,q) => match write M (liveLoans s) a v with
      | some N => .more ⟨N,log,.at q s⟩
      | none => .wrong
    | none => .wrong := by cases t <;> rfl

theorem dispatch_eq (op : Node) : dispatch fails op M log s =
    let L := liveLoans s
    match op with
    | .discard e q => match eval M L e with
      | some (_,N) => .more ⟨N,log,.at q s⟩
      | none => .wrong
    | .storeAt a e q => match eval M L e with
      | some (v,N) => match write N L a v with
        | some P => .more ⟨P,log,.at q s⟩
        | none => .wrong
      | none => .wrong
    | .branch e y n => match eval M L e with
      | some (Pilot.Memory.Tree.int z,N) => .more ⟨N,log,.at (if @BEq.beq Int _ z 0 then n else y) s⟩
      | _ => .wrong
    | .enter b q => .more ⟨M,log,.at q (⟨b,[],[]⟩ :: s)⟩
    | .lend m p q =>
      if clear_of (borrow_intent m) p L then
        match load M p with
        | some _ => .more ⟨M,log,.at q (⟨.block,[(m,p)],[]⟩ :: s)⟩
        | none => .wrong
      else .wrong
    | .defer body q => match s with
      | [] => .wrong
      | r :: rs => .more ⟨M,log,.at q (push body r :: rs)⟩
    | .perform a q => resumeJob fails (instruction L a) M log (.at q s)
    | .jump j => match eval M L (operand j) with
      | some (v,N) => match Exit.splitExit (signal j v) s with
        | some (out,keep,t) => .more ⟨N,log,.drain (pending out keep) keep t⟩
        | none => .wrong
      | none => .wrong := by cases op <;> rfl

theorem advance_eq (c : State) : advance g fails c = match c.point with
  | .at p stack => match g.code p with
    | none => .wrong
    | some op => dispatch fails op c.cells c.events stack
  | .drain [] keep t => deliver g c.cells c.events keep t
  | .drain (op :: rest) keep t => resumeJob fails op c.cells c.events (.drain rest keep t) := by
  rcases c with ⟨_,_,(⟨p,stack⟩ | ⟨work,keep,t⟩)⟩
  · simp only [advance]; cases g.code p <;> rfl
  · cases work <;> rfl

end

-- These statements bind the section parameters in discharge order.
theorem progress_preservation_type :
    ∀ (g : Program) (I : Nat → Frames → Facts → Prop) (result : Ty) (post : Facts → Prop)
      (fails : Nat → Bool), closed g I result post →
      ∀ c : State, typed g I result post c → safe g I result post (advance g fails c) :=
  @progress_preservation

theorem composed_safety_type :
    ∀ (g : Program) (I : Nat → Frames → Facts → Prop) (result : Ty) (post : Facts → Prop)
      (fails : Nat → Bool), closed g I result post →
      ∀ (entry : Nat) (F : Facts) (M : Store), I entry [] F → Matches F M →
      ∀ c : State, Reaches g fails (State.mk M [] (.at entry [])) c →
        typed g I result post c ∧ safe g I result post (advance g fails c) :=
  @composed_safety

theorem here_type : ∀ (g : Program) (fails : Nat → Bool) (c : State), Reaches g fails c c :=
  @Reaches.here

theorem step_type : ∀ (g : Program) (fails : Nat → Bool) (c d r : State),
    advance g fails c = .more d → Reaches g fails d r → Reaches g fails c r := @Reaches.step

theorem abort_exact_type : ∀ (g : Program) (fails : Nat → Bool) (c : State),
    aborted (advance g fails c) = Option.map (report c.cells) (cause fails c.events (current g c)) :=
  @abort_exact

theorem job_abort_type : ∀ (fails : Nat → Bool) (op : Instruction) (M : Store) (log : Trace) (k : Control),
    aborted (resumeJob fails op M log k) = Option.map (report M) (cause fails log (some op)) := @job_abort

theorem current_eq (g : Program) (c : State) : current g c =
    match c.point with
    | .at p s => match g.code p with
      | some (.perform a _) => some (instruction (liveLoans s) a)
      | _ => none
    | .drain [] _ _ => none
    | .drain (a :: _) _ _ => some a := by
  rcases c with ⟨M,l,(⟨p,s⟩ | ⟨w,k,t⟩)⟩
  · cases h : g.code p with
    | none => simp [current,h]
    | some n => cases n <;> simp [current,h]
  · cases w <;> rfl

theorem cause_eq (fails : Nat → Bool) (l : Trace) (a : Option Instruction) : cause fails l a =
    match a with
    | some .raise => some (.explicit,l)
    | some (.assert false) => some (.assertion,l)
    | some (.checkIndex i n) => if n ≤ i then some (.badIndex i n,l) else none
    | some (.dropEvent (.user id)) => if fails id then some (.hookPanic id,l ++ [.user id]) else none
    | _ => none := by
  cases a with
  | none => rfl
  | some op =>
    cases op with
    | assert b => cases b <;> rfl
    | dropEvent e => cases e <;> rfl
    | _ => rfl

theorem aborted_eq (o : Outcome) : aborted o = match o with
    | .abort r M log => some ((r,M),log)
    | _ => none := by cases o <;> rfl

theorem report_eq (M : Store) (r : Reason × Trace) : report M r = ((r.1,M),r.2) := rfl

theorem writes_eq (L : loans) (F : Facts) (a : access) (t : Ty) (G : Facts) :
    writes L F a t G = (∃ p b old, resolve L .Change a = some (p,b) ∧ anchor F b ∧
      get F p = some old ∧ shape old = t ∧ put F p (mark true t) = some G) := rfl

theorem writes_sound_type : ∀ (L : loans) (F : Facts) (a : access) (v : Value) (G : Facts) (M : Store),
    writes L F a (shape v) G → Matches F M → ∃ N, write M L a v = some N ∧ Matches G N := @writes_sound

section
variable (g : Program) (I : Invariant) (r : Ty) (P : Facts → Prop)

theorem lands_eq (s : Frames) (t : Target) (F : Facts) : lands g I r P s t F = match t with
  | .go p => I p s F
  | .leaveFn v => s = [] ∧ shape v = r ∧ P F
  | .leaveLoop p v => ∃ a q G, g.receive p = some (a,q) ∧ writes (liveLoans s) F a (shape v) G ∧ I q s G :=
  by cases t <;> rfl

theorem discard_type : ∀ s F e t G q, ExprType (liveLoans s) F e t G → I q s G →
    Checks g I r P s F (.discard e q) := Checks.discardOK

theorem set_type : ∀ s F e t G a H q, ExprType (liveLoans s) F e t G →
    writes (liveLoans s) G a t H → I q s H → Checks g I r P s F (.storeAt a e q) := Checks.setOK

theorem branch_type : ∀ s F e G y n, ExprType (liveLoans s) F e intTy G → I y s G → I n s G →
    Checks g I r P s F (.branch e y n) := Checks.branchOK

theorem enter_type : ∀ s F b q, I q (⟨b,[],[]⟩ :: s) F → Checks g I r P s F (.enter b q) :=
  Checks.enterOK

theorem lend_type : ∀ s F m p q, clear_of (borrow_intent m) p (liveLoans s) = true → available F p →
    I q (⟨.block,[(m,p)],[]⟩ :: s) F → Checks g I r P s F (.lend m p q) := Checks.lendOK

theorem defer_type : ∀ region rest F body q, I q (push body region :: rest) F →
    Checks g I r P (region :: rest) F (.defer body q) := Checks.deferOK

theorem perform_type : ∀ s F a G q, Panics.Typed F (instruction (liveLoans s) a) G → I q s G →
    Checks g I r P s F (.perform a q) := Checks.performOK

theorem jump_type : ∀ s F j t G, ExprType (liveLoans s) F (operand j) t G →
    (∀ v : Value, shape v = t → ∃ out keep dest H, Exit.Exits (signal j v) s out keep dest ∧
      Panics.Path G (pending out keep) H ∧ lands g I r P keep dest H) →
    Checks g I r P s F (.jump j) := Checks.jumpOK

theorem weaken_type : ∀ s F G op, forgets F G → Checks g I r P s G op → Checks g I r P s F op :=
  Checks.weaken

theorem closed_eq : closed g I r P =
    (∀ p s F, I p s F → ∃ n, g.code p = some n ∧ Checks g I r P s F n) := rfl

theorem ready_eq (k : Control) (F : Facts) : ready g I r P k F = match k with
  | .at p s => I p s F
  | .drain w s t => ∃ G, Panics.Path F w G ∧ lands g I r P s t G := by cases k <;> rfl

theorem typed_eq (c : State) : typed g I r P c =
    (∃ F, Matches F c.cells ∧ ready g I r P c.point F) := rfl

theorem safe_eq (o : Outcome) : safe g I r P o = match o with
  | .more c => typed g I r P c
  | .done v M _ => shape v = r ∧ ∃ F, Matches F M ∧ P F
  | .abort why _ _ => Panics.defined why
  | .wrong => False := by cases o <;> rfl
end

theorem job_sound_type : ∀ (g : Program) (I : Invariant) (r : Ty) (P : Facts → Prop)
    (fails : Nat → Bool) (op : Instruction) (F G : Facts) (M : Store) (l : Trace) (k : Control),
    Panics.Typed F op G → Matches F M → ready g I r P k G →
    safe g I r P (resumeJob fails op M l k) := @job_sound

theorem deliver_sound_type : ∀ (g : Program) (I : Invariant) (r : Ty) (P : Facts → Prop)
    (s : Frames) (t : Target) (F : Facts) (M : Store) (l : Trace), lands g I r P s t F →
    Matches F M → safe g I r P (deliver g M l s t) := @deliver_sound

theorem dispatch_sound_type : ∀ (g : Program) (I : Invariant) (r : Ty) (P : Facts → Prop)
    (fails : Nat → Bool) (s : Frames) (F : Facts) (op : Node), Checks g I r P s F op →
    ∀ (M : Store) (l : Trace), Matches F M → safe g I r P (dispatch fails op M l s) := @dispatch_sound

theorem observed_safe_type : ∀ (g : Program) (I : Invariant) (r : Ty) (P : Facts → Prop),
    closed g I r P → ∀ (fails : Nat → Bool) (n : Nat) (c : State) (o : Outcome),
    typed g I r P c → observe n g fails c = some o → safe g I r P o := @observed_safe

theorem no_wrong_type : ∀ (g : Program) (I : Invariant) (r : Ty) (P : Facts → Prop),
    closed g I r P → ∀ (fails : Nat → Bool) (n : Nat) (c : State),
    typed g I r P c → observe n g fails c ≠ some .wrong := @no_wrong

theorem observe_zero (g : Program) (f : Nat → Bool) (c : State) : observe 0 g f c = none := rfl

theorem observe_step (n : Nat) (g : Program) (f : Nat → Bool) (c : State) :
    observe (n+1) g f c = match advance g f c with
    | .more d => observe n g f d
    | o => some o := by rw [observe]; cases advance g f c <;> rfl

open Examples

theorem p_eq : p = (0,[]) := rfl
theorem owner_eq : owner = access.Owner p := rfl
theorem view_eq : view = Expr.copyInt (.Via 0 []) := rfl
theorem set_to_eq (z : Int) : set_to z = Job.ownerOp (.setInt p z) := rfl
theorem read_eq : Examples.read = Job.ownerOp (.readAt p) := rfl
theorem loop_eq : loop = Exit.Boundary.iter 0 6 := rfl
theorem full_eq : full = [.int true] := rfl
theorem empty_eq : empty = [.int false] := rfl
theorem iter_eq : iter = ⟨loop,[],[]⟩ := rfl
theorem outer_eq : outer = push [set_to 2] iter := rfl
theorem loan_eq : loan = ⟨.block,[(.Shared,p)],[]⟩ := rfl
theorem inner_eq : inner = push [read] loan := rfl
theorem block_eq : block = ⟨.block,[],[]⟩ := rfl
theorem restore_eq : restore = push [set_to 9] block := rfl
theorem final_eq : final = push [.hook 3] restore := rfl
theorem cell_eq (z : Int) : cell z = [.int (some z)] := rfl

theorem p0_type : Inv 0 [] full := Inv.p0
theorem p1_type : Inv 1 [iter] full := Inv.p1
theorem p2_type : Inv 2 [outer] full := Inv.p2
theorem p3_type : Inv 3 [loan,outer] full := Inv.p3
theorem p4_type : Inv 4 [inner,outer] full := Inv.p4
theorem p5_type : Inv 5 [inner,outer] full := Inv.p5
theorem p6_type : Inv 6 [inner,outer] full := Inv.p6
theorem p7_type : Inv 7 [] full := Inv.p7
theorem p8_type : Inv 8 [block] full := Inv.p8
theorem p9_type : Inv 9 [restore] full := Inv.p9
theorem p10_type : Inv 10 [final] full := Inv.p10

theorem start_eq (z : Int) : Examples.start z = ⟨[.int (some z)],[],.at 0 []⟩ := rfl

theorem sample_eq (a : Job) : sample a = ⟨fun pc => match pc with
    | 0 => some (.enter (.iter 0 6) 1)
    | 1 => some (.defer [set_to 2] 2)
    | 2 => some (.lend .Shared p 3)
    | 3 => some (.defer [a] 4)
    | 4 => some (.branch view 6 5)
    | 5 => some (.jump .again)
    | 6 => some (.jump (.stopLoop view))
    | 7 => some (.enter .block 8)
    | 8 => some (.defer [set_to 9] 9)
    | 9 => some (.defer [.hook 3] 10)
    | 10 => some (.jump (.give (.move p)))
    | _ => Option.none,
    fun pc => match pc with
    | 6 => some (owner,7)
    | _ => Option.none⟩ := rfl

theorem conditional_eq : conditional = ⟨fun pc => match pc with
    | 0 => some (.enter .block 1)
    | 1 => some (.branch (.copyInt owner) 2 3)
    | 2 => some (.defer [set_to 8] 3)
    | 3 => some (.jump (.fallTo 4))
    | 4 => some (.jump (.give (.copyInt owner)))
    | _ => Option.none, fun _ => Option.none⟩ := rfl

theorem stale_eq : stale = ⟨fun pc => match pc with
    | 0 => some (.enter .block 1)
    | 1 => some (.defer [read] 2)
    | 2 => some (.jump (.give (.move p)))
    | _ => Option.none, fun _ => Option.none⟩ := rfl

theorem restored_eq (F : Facts) : restored F = (F = [.int true]) := rfl

theorem prog_eq (code : Nat → Option Node) : prog code = ⟨code,fun _ => Option.none⟩ := rfl

theorem none_eq (id : Nat) : Examples.none id = false := rfl

theorem view_ok_type : ExprType (liveLoans [inner,outer]) full view intTy full := view_ok
theorem loop_cleanup_type : Panics.Path full (pending [inner,outer] []) full := loop_cleanup
theorem final_cleanup_type : Panics.Path empty (pending [final] []) full := final_cleanup
theorem graph_checks_type : closed (sample read) Inv intTy restored := graph_checks
theorem initial_type : ∀ z : Int, Matches full (cell z) := initial

theorem every_input_type : ∀ (z : Int) (fails : Nat → Bool) (c : State),
    Reaches (sample read) fails (Examples.start z) c → typed (sample read) Inv intTy restored c ∧
    safe (sample read) Inv intTy restored (advance (sample read) fails c) := @every_input

theorem goes_around_once_type : observe 40 (sample read) (fun _ => false) (Examples.start 0) =
    some (.done (.int 2) (cell 9) [.user 3]) := goes_around_once

theorem saved_before_cleanup_type : observe 40 (sample read) (fun _ => false) (Examples.start 4) =
    some (.done (.int 4) (cell 9) [.user 3]) := saved_before_cleanup

theorem abort_skips_restore_type : observe 40 (sample read) (fun _ => true) (Examples.start 4) =
    some (.abort (.hookPanic 3) [.int Option.none] [.user 3]) := abort_skips_restore

theorem bad_cleanup_type : observe 40 (sample (set_to 8)) (fun _ => false) (Examples.start 4) = some .wrong :=
  bad_cleanup

theorem cannot_certify_type : ∀ (I : Invariant) (r : Ty) (P : Facts → Prop) (F : Facts),
    closed (sample (set_to 8)) I r P → I 0 [] F → Matches F (cell 4) → False := @cannot_certify

theorem cannot_hide_return_type : ∀ (I : Invariant) (r : Ty) (F : Facts),
    closed (sample read) I r (fun _ => False) → I 0 [] F → Matches F (cell 4) → False := @cannot_hide_return

theorem skipped_type : observe 12 conditional (fun _ => false) (Examples.start 0) =
    some (.done (.int 0) (cell 0) []) := skipped

theorem reached_type : observe 12 conditional (fun _ => false) (Examples.start 1) =
    some (.done (.int 8) (cell 8) []) := reached

theorem stale_is_wrong_type : observe 8 stale (fun _ => true) (Examples.start 4) = some .wrong := stale_is_wrong

theorem stale_has_no_typing_type : ∀ (I : Invariant) (r : Ty) (P : Facts → Prop) (F : Facts),
    closed stale I r P → I 0 [] F → Matches F (cell 4) → False := @stale_has_no_typing

theorem falling_to_a_node_with_no_code_type : observe 6 (prog (fun pc => match pc with
    | 0 => some (.enter (.iter 0 9) 1) | 1 => some (.jump (.fallTo 2)) | _ => Option.none))
    Examples.none (Examples.start 4) = some .wrong := falling_to_a_node_with_no_code

theorem defer_outside_any_frame_type : observe 4 (prog (fun pc => match pc with
    | 0 => some (.defer [set_to 7] 1) | 1 => some (.jump (.give (.copyInt owner))) | _ => Option.none))
    Examples.none (Examples.start 4) = some .wrong := defer_outside_any_frame

theorem break_outside_any_loop_type : observe 4 (prog (fun pc => match pc with
    | 0 => some (.jump (.stopLoop (.copyInt owner))) | _ => Option.none))
    Examples.none (Examples.start 4) = some .wrong := break_outside_any_loop

end Core0.Composed.Contracts
