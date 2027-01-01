import Pilot.BackfillCallGraphDecoder

set_option autoImplicit false

namespace Core0.ViewReturn
open Pilot.Memory Pilot.Ownership CallGraph Effects

-- Stop before executing the first instruction in the caller.
def drive (g : Program) : Nat → Effects.Outcome Control → Effects.Outcome Control
  | n+1, .more M log k => drive g n (execute (fun _ => false) (decode g k) M log)
  | _, r => r

theorem failed (g : Program) (n : Nat) : drive g n .wrong = .wrong := by
  cases n <;> rfl

section Return
variable (g : Program) (T : Core2.Table) (I J : Core1.Layout) (C D : Core2.Scope)
  (M : Store) (s : Core2.Statement) (k : Core2.Kont) (q : Nat)
  (src : List Core2.Frame) (dst : List Saved) (d : Core2.Definition)
  (gs : List (Option Core1.Grant)) (outer : List Region) (n : Nat) (fs : path)

def parent : Activation := ⟨J,D,outer,Live.empty⟩

def stack : List Saved := ⟨parent J D outer,d,gs,.bindView q⟩ :: dst

def original : Core2.Config :=
  .running T M I C (.finish (.returnView (.Via n fs))) (⟨J,D,.view d gs s k⟩ :: src)

def at_return (rs : List Region) (pc : Nat) : Control :=
  ⟨⟨I,C,rs,Live.empty⟩,stack J D q dst d gs outer,.atPc pc⟩

def surviving : Store := M.take I.bottom

inductive Paired : Core2.Outcome → Effects.Outcome Control → Prop where
  | rejected : Paired .wrong .wrong
  | resumed (E : Core2.Scope) : Paired
      (.more (.running T (surviving I M) J E (.run s (.endScope D k)) src))
      (.more (surviving I M) [] ⟨openRegion (parent J D outer) .block E,dst,.atPc q⟩)

theorem unwind_empty (rs : List Region) (B : Core2.Scope) (locks : loans)
    (empty : ∀ r ∈ rs, r.jobs = []) :
    drive g (rs.length + 1) (.more M []
      ⟨⟨I,B,rs,Live.empty⟩,stack J D q dst d gs outer,.unwind (.viewResult n fs) locks⟩) =
    execute (fun _ => false)
      (returnStep ⟨I,C,[],Live.empty⟩ (stack J D q dst d gs outer) (.viewResult n fs)) M [] := by
  induction rs generalizing B with
  | nil => rfl
  | cons r rs ih =>
    obtain ⟨b,E,work⟩ := r
    have h : work = [] := empty ⟨b,E,work⟩ (by simp)
    subst work
    exact ih E (fun r hr => empty r (List.mem_cons_of_mem _ hr))

theorem project_pair :
    Paired T I J D M s k q src dst outer
      (Core2.advance (original T I J C D M s k src d gs n fs))
      (execute (fun _ => false)
        (returnStep ⟨I,C,[],Live.empty⟩ (stack J D q dst d gs outer) (.viewResult n fs)) M []) := by
  cases ret : d.returns with
  | owned | scopedTree =>
    simp only [original, Core2.advance, stack, returnStep, ret]
    exact .rejected
  | view m t o =>
    simp only [original, Core2.advance, stack, returnStep, ret, execute, Core1.handed, parent]
    cases Core1.returnLive (M.take I.bottom) gs n fs t with
    | false => exact .rejected
    | true =>
      cases Core2.returnScope D gs d.parameters m o n fs with
      | none => exact .rejected
      | some E => exact .resumed E

-- The graph checks all origins before unwinding. Core2 checks them at projection.
theorem view_agreement (pc : Nat) (rs : List Region)
    (code : g.code pc = some (.returnView n fs)) (empty : ∀ r ∈ rs, r.jobs = []) :
    Paired T I J D M s k q src dst outer
      (Core2.advance (original T I J C D M s k src d gs n fs))
      (drive g (rs.length + 2) (.more M [] (at_return I J C D q dst d gs outer rs pc))) := by
  rw [drive]
  simp only [at_return, decode, code, dispatchNode, nodeStep, stack]
  cases ret : d.returns with
  | owned | scopedTree =>
    simp only [original, Core2.advance, ret, execute, failed]
    exact .rejected
  | view m t o =>
    simp only
    cases origins : Core1.originLocks gs m (Core1.originIndices d.parameters o) with
    | some locks =>
      change Paired _ _ _ _ _ _ _ _ _ _ _ _ (drive g (rs.length + 1) (.more M []
        ⟨⟨I,C,rs,Live.empty⟩,stack J D q dst d gs outer,.unwind (.viewResult n fs) locks⟩))
      rw [unwind_empty g I J C D M q dst d gs outer n fs rs C locks empty]
      exact project_pair T I J C D M s k q src dst d gs outer n fs
    | none =>
      simp only [original, Core2.advance, ret, execute, failed]
      cases Core1.returnLive (M.take I.bottom) gs n fs t with
      | false => exact .rejected
      | true =>
        simp only [Core2.returnScope, Core1.returnScope, origins]
        cases gs[n]? with
        | none => exact .rejected
        | some a => cases a <;> exact .rejected

theorem typed_resume (pc : Nat) (rs : List Region)
    (code : g.code pc = some (.returnView n fs)) (empty : ∀ r ∈ rs, r.jobs = [])
    (typed : Core2.wellTyped (original T I J C D M s k src d gs n fs)) :
    ∃ E, Core2.wellTyped (.running T (surviving I M) J E (.run s (.endScope D k)) src) ∧
      Core2.advance (original T I J C D M s k src d gs n fs) =
        .more (.running T (surviving I M) J E (.run s (.endScope D k)) src) ∧
      drive g (rs.length + 2) (.more M [] (at_return I J C D q dst d gs outer rs pc)) =
        .more (surviving I M) [] ⟨openRegion (parent J D outer) .block E,dst,.atPc q⟩ := by
  have safe := Core2.advanceSound typed
  have pair := view_agreement g T I J C D M s k q src dst d gs outer n fs pc rs code empty
  generalize Core2.advance _ = a at pair safe ⊢
  generalize drive _ _ _ = b at pair ⊢
  cases pair with
  | rejected => exact False.elim safe
  | resumed E => exact ⟨E,safe,rfl,rfl⟩
end Return

namespace Cases

def cells : Store := [occupied (.int 4)]
def grants0 := [some (Core1.lendGrant .Exclusive (0,[]) [])]
def sig0 (names : List Nat) : Core2.Definition :=
  ⟨names.map (fun _ => (.byMut,intTy)),.view .Shared intTy (.named names),[],.skip,
    .returnView (.Via 0 [])⟩
def graph : Program := ⟨[],fun _ => some (.returnView 0 []),fun _ => none⟩
def before (b : Nat) (names : List Nat) : Core2.Config :=
  .running [] cells ⟨b,[]⟩ Core2.emptyScope (.finish (.returnView (.Via 0 [])))
    [⟨Core1.mainLayout,Core2.emptyScope,.view (sig0 names) grants0 .skip .stop⟩]
def caller : Activation := ⟨Core1.mainLayout,Core2.emptyScope,[],Live.empty⟩
def run (b : Nat) (names : List Nat) (work : List Job) : Effects.Outcome Control :=
  drive graph 4 (.more cells []
    ⟨⟨⟨b,[]⟩,Core2.emptyScope,
       [⟨.block,Core2.emptyScope,work⟩,⟨.iter 2 3,Core2.emptyScope,[]⟩],Live.empty⟩,
     [⟨caller,sig0 names,grants0,.bindView 1⟩],.atPc 0⟩)

theorem survives : ∃ E,
    Core2.advance (before 1 [0]) = .more (.running [] cells Core1.mainLayout E
      (.run .skip (.endScope Core2.emptyScope .stop)) []) ∧
    run 1 [0] [] = .more cells [] ⟨openRegion caller .block E,[],.atPc 1⟩ := by
  exact ⟨_,rfl,rfl⟩

theorem callee_only :
    Core2.advance (before 0 [0]) = .wrong ∧ run 0 [0] [] = .wrong := ⟨rfl,rfl⟩

theorem missing_other_origin :
    Core2.advance (before 1 [0,1]) = .wrong ∧ run 1 [0,1] [] = .wrong := ⟨rfl,rfl⟩

theorem extra_cleanup :
    (∃ c, Core2.advance (before 1 [0]) = .more c) ∧
    run 1 [0] [.raise] = .aborted .explicit cells [] := ⟨⟨_,rfl⟩,rfl⟩

end Cases
end Core0.ViewReturn
