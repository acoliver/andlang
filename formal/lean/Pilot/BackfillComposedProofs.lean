import Pilot.BackfillComposed

set_option autoImplicit false

namespace Core0.Composed
open Pilot.Memory Pilot.Ownership
open Core0.Exit (Target liveLoans)
open Core0.Panics (Instruction Reason)

def current (g : Program) (c : State) : Option Instruction :=
  match c.point with
  | .at p s => match g.code p with
    | some (.perform a _) => some (instruction (liveLoans s) a)
    | _ => none
  | .drain [] _ _ => none
  | .drain (op :: _) _ _ => some op

def cause (fails : Nat → Bool) (log : Trace) : Option Instruction → Option (Reason × Trace)
  | some .raise => some (.explicit, log)
  | some (.assert false) => some (.assertion, log)
  | some (.checkIndex i n) => if n ≤ i then some (.badIndex i n, log) else none
  | some (.dropEvent (.user id)) =>
    if fails id then some (.hookPanic id, log ++ [.user id]) else none
  | _ => none

def aborted : Outcome → Option ((Reason × Store) × Trace)
  | .abort r M log => some ((r, M), log)
  | _ => none

def report (M : Store) (r : Reason × Trace) := ((r.1, M), r.2)

theorem job_abort (fails : Nat → Bool) (op : Instruction) (M : Store) (log : Trace) (k : Control) :
    aborted (resumeJob fails op M log k) = (cause fails log (some op)).map (report M) := by
  cases op with
  | raise => rfl
  | assert b => cases b <;> rfl
  | checkIndex i n =>
    by_cases lt : i < n
    · simp [resumeJob, Panics.one, lt, cause, Nat.not_le.mpr lt, aborted]
    · simp [resumeJob, Panics.one, lt, cause, Nat.le_of_not_lt lt, aborted, report]
  | cleanup L a => unfold resumeJob; simp only [Panics.one]; cases Deferred.perform M (L,a) <;> rfl
  | dropEvent e =>
    cases e with
    | user id => cases h : fails id <;> simp [resumeJob, Panics.one, cause, h, aborted, report]
    | _ => rfl

theorem abort_exact (g : Program) (fails : Nat → Bool) (c : State) :
    aborted (advance g fails c) = (cause fails c.events (current g c)).map (report c.cells) := by
  rcases c with ⟨M, log, (⟨p,s⟩ | ⟨work,keep,t⟩)⟩
  · simp only [advance, current]
    cases g.code p with
    | none => rfl
    | some op =>
      cases op with
      | perform => exact job_abort _ _ _ _ _
      | _ => simp only [dispatch, Id.run, pure, cause, Option.map] <;> repeat' first | rfl | split
  · cases work with
    | cons => exact job_abort _ _ _ _ _
    | nil => simp only [current, advance, deliver, cause, Option.map]; repeat' first | rfl | split

abbrev Invariant := Nat → Frames → Facts → Prop

def writes (L : loans) (F : Facts) (a : access) (t : Ty) (G : Facts) : Prop :=
  ∃ p base old, resolve L .Change a = some (p,base) ∧ anchor F base ∧ get F p = some old ∧
    shape old = t ∧ put F p (mark true t) = some G

def lands (g : Program) (I : Invariant) (result : Ty) (post : Facts → Prop)
    (keep : Frames) (t : Target) (F : Facts) : Prop :=
  match t with
  | .go p => I p keep F
  | .leaveFn v => keep = [] ∧ shape v = result ∧ post F
  | .leaveLoop p v => ∃ a q G, g.receive p = some (a,q) ∧
      writes (liveLoans keep) F a (shape v) G ∧ I q keep G

inductive Checks (g : Program) (I : Invariant) (result : Ty) (post : Facts → Prop) :
    Frames → Facts → Node → Prop where
  | discardOK (s F e t G q) : ExprType (liveLoans s) F e t G → I q s G →
      Checks g I result post s F (.discard e q)
  | setOK (s F e t G a H q) : ExprType (liveLoans s) F e t G → writes (liveLoans s) G a t H →
      I q s H → Checks g I result post s F (.storeAt a e q)
  | branchOK (s F e G y n) : ExprType (liveLoans s) F e intTy G → I y s G → I n s G →
      Checks g I result post s F (.branch e y n)
  | enterOK (s F b q) : I q (⟨b,[],[]⟩ :: s) F → Checks g I result post s F (.enter b q)
  | lendOK (s F m p q) : clear_of (borrow_intent m) p (liveLoans s) = true → available F p →
      I q (⟨.block,[(m,p)],[]⟩ :: s) F → Checks g I result post s F (.lend m p q)
  | deferOK (r rs F body q) : I q (push body r :: rs) F →
      Checks g I result post (r :: rs) F (.defer body q)
  | performOK (s F a G q) : Panics.Typed F (instruction (liveLoans s) a) G → I q s G →
      Checks g I result post s F (.perform a q)
  | jumpOK (s F j t G) : ExprType (liveLoans s) F (operand j) t G →
      (∀ v : Value, shape v = t → ∃ out keep dest H, Exit.Exits (signal j v) s out keep dest ∧
        Panics.Path G (pending out keep) H ∧ lands g I result post keep dest H) →
      Checks g I result post s F (.jump j)
  | weaken (s F G op) : forgets F G → Checks g I result post s G op → Checks g I result post s F op

def closed (g : Program) (I : Invariant) (result : Ty) (post : Facts → Prop) : Prop :=
  ∀ p s F, I p s F → ∃ op, g.code p = some op ∧ Checks g I result post s F op

def ready (g : Program) (I : Invariant) (result : Ty) (post : Facts → Prop)
    (k : Control) (F : Facts) : Prop :=
  match k with
  | .at p s => I p s F
  | .drain work keep t => ∃ G, Panics.Path F work G ∧ lands g I result post keep t G

def typed (g : Program) (I : Invariant) (result : Ty) (post : Facts → Prop) (c : State) : Prop :=
  ∃ F, Matches F c.cells ∧ ready g I result post c.point F

def safe (g : Program) (I : Invariant) (result : Ty) (post : Facts → Prop) : Outcome → Prop
  | .more c => typed g I result post c
  | .done v M _ => shape v = result ∧ ∃ F, Matches F M ∧ post F
  | .abort r _ _ => Panics.defined r
  | .wrong => False

theorem writes_sound (L : loans) (F : Facts) (a : access) (v : Value) (G : Facts) (M : Store)
    (W : writes L F a (shape v) G) (init : Matches F M) :
    ∃ N, write M L a v = some N ∧ Matches G N := by
  obtain ⟨_,_,_,r,b,h,t,u⟩ := W
  exact writeSound init r b h t u

section Safety
variable (g : Program) (I : Invariant) (result : Ty) (post : Facts → Prop) (fails : Nat → Bool)

theorem job_sound (op : Instruction) (F G : Facts) (M : Store) (log : Trace) (k : Control)
    (T : Panics.Typed F op G) (init : Matches F M) (K : ready g I result post k G) :
    safe g I result post (resumeJob fails op M log k) := by
  have S := Panics.oneSafe fails F op G M log T init
  unfold resumeJob
  cases eq : Panics.one fails M log op <;> rw [eq] at S
  · exact ⟨G,S,K⟩
  · exact S
  · exact S

theorem deliver_sound (s : Frames) (t : Target) (F : Facts) (M : Store) (log : Trace)
    (K : lands g I result post s t F) (init : Matches F M) :
    safe g I result post (deliver g M log s t) := by
  cases t with
  | go => exact ⟨F,init,K⟩
  | leaveLoop p v =>
    obtain ⟨a,q,G,R,W,J⟩ := K
    obtain ⟨N,E,B⟩ := writes_sound _ _ _ v _ _ W init
    simp only [deliver,R,E]
    exact ⟨G,B,J⟩
  | leaveFn =>
    obtain ⟨rfl,S,P⟩ := K
    exact ⟨S,F,init,P⟩

theorem dispatch_sound (s : Frames) (F : Facts) (op : Node) (T : Checks g I result post s F op) :
    ∀ (M : Store) (log : Trace), Matches F M → safe g I result post (dispatch fails op M log s) := by
  induction T <;> intro M log init
  case discardOK s F e t G q E K =>
    obtain ⟨v,P,R,_,B⟩ := evalSound E init
    simp only [dispatch,R]
    exact ⟨G,B,K⟩
  case setOK s F e t G a H q E W K =>
    obtain ⟨v,P,R,S,B⟩ := evalSound E init
    rw [← S] at W
    obtain ⟨Q,D,J⟩ := writes_sound _ _ _ v _ _ W B
    simp only [dispatch,R,D]
    exact ⟨H,J,K⟩
  case branchOK s F e G y n E Y N =>
    obtain ⟨z,P,R,B⟩ := guardSound E init
    simp only [dispatch,R]
    split
    · exact ⟨G,B,N⟩
    · exact ⟨G,B,Y⟩
  case enterOK s F b q K => exact ⟨F,init,K⟩
  case lendOK s F m p q C A K =>
    obtain ⟨v,R⟩ := readyLoad init A
    simp only [dispatch,C,if_true,R]
    exact ⟨F,init,K⟩
  case deferOK r rs F body q K => exact ⟨F,init,K⟩
  case performOK s F a G q T K =>
    exact job_sound g I result post fails _ F G M log (.at q s) T init K
  case jumpOK s F j t G E routes =>
    obtain ⟨v,P,R,S,B⟩ := evalSound E init
    obtain ⟨out,keep,dest,H,X,D,K⟩ := routes v S
    simp only [dispatch,R,Exit.splitExact.mpr X]
    exact ⟨G,B,H,D,K⟩
  case weaken _ _ _ _ W _ ih => exact ih M log (Core0.weaken W init)

theorem progress_preservation (graph : closed g I result post) :
    ∀ c, typed g I result post c → safe g I result post (advance g fails c) := by
  rintro ⟨M,log,k⟩ ⟨F,init,K⟩
  cases k with
  | «at» p s =>
    obtain ⟨op,R,T⟩ := graph p s F K
    simp only [advance,R]
    exact dispatch_sound g I result post fails s F op T M log init
  | drain work keep t =>
    obtain ⟨G,path,land⟩ := K
    cases path with
    | stop => exact deliver_sound g I result post keep t F M log land init
    | next =>
      apply job_sound g I result post fails _ F _ M log _ _ init
      · exact ⟨G,by assumption,land⟩
      · assumption

theorem composed_safety (graph : closed g I result post) :
    ∀ entry F M, I entry [] F → Matches F M →
    ∀ c, Reaches g fails ⟨M,[],.at entry []⟩ c →
      typed g I result post c ∧ safe g I result post (advance g fails c) := by
  intro entry F M start init c path
  have T : typed g I result post ⟨M,[],.at entry []⟩ := ⟨F,init,start⟩
  generalize State.mk M [] (.at entry []) = first at path T
  induction path with
  | here state => exact ⟨T,progress_preservation g I result post fails graph state T⟩
  | step source next finish edge _ ih =>
    have P := progress_preservation g I result post fails graph source T
    rw [edge] at P
    exact ih P
end Safety

theorem observed_safe (g : Program) (I : Invariant) (result : Ty) (post : Facts → Prop)
    (graph : closed g I result post) (fails : Nat → Bool) (fuel : Nat) :
    ∀ c o, typed g I result post c → observe fuel g fails c = some o → safe g I result post o := by
  induction fuel with
  | zero => intro c o _ run; cases run
  | succ n ih =>
    intro c o T run
    have H := progress_preservation g I result post fails graph c T
    rw [observe] at run
    cases E : advance g fails c <;> rw [E] at H run
    · exact ih _ _ H run
    all_goals cases run; exact H

theorem no_wrong (g : Program) (I : Invariant) (result : Ty) (post : Facts → Prop)
    (graph : closed g I result post) (fails : Nat → Bool) (fuel : Nat) (c : State)
    (T : typed g I result post c) : observe fuel g fails c ≠ some .wrong :=
  fun run => observed_safe g I result post graph fails fuel c .wrong T run

end Core0.Composed
