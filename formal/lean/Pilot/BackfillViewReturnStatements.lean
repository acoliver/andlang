import Pilot.BackfillViewReturn

set_option autoImplicit false

namespace Core0.ViewReturn.Contracts
open Pilot.Memory Pilot.Ownership CallGraph Effects

section Return
variable (g : Program) (T : Core2.Table) (I J : Core1.Layout) (C D : Core2.Scope)
  (M : Store) (s : Core2.Statement) (k : Core2.Kont) (q : Nat)
  (src : List Core2.Frame) (dst : List Saved) (d : Core2.Definition)
  (gs : List (Option Core1.Grant)) (outer : List Region) (n : Nat) (fs : path)

theorem drive_zero (r : Effects.Outcome Control) : drive g 0 r = r := by cases r <;> rfl

theorem drive_step (r : Effects.Outcome Control) : drive g (n+1) r =
    match r with
    | .more N log state => drive g n (execute (fun _ => false) (decode g state) N log)
    | _ => r := by cases r <;> rfl

theorem failed_type : ∀ fuel, drive g fuel .wrong = .wrong := failed g

theorem parent_eq : parent J D outer = Activation.mk J D outer Live.empty := rfl

theorem stack_eq : stack J D q dst d gs outer =
    ⟨⟨J,D,outer,Live.empty⟩,d,gs,.bindView q⟩ :: dst := rfl

theorem original_eq : original T I J C D M s k src d gs n fs =
    .running T M I C (.finish (.returnView (.Via n fs))) (⟨J,D,.view d gs s k⟩ :: src) := rfl

theorem at_return_eq (rs : List Region) (pc : Nat) : at_return I J C D q dst d gs outer rs pc =
    Control.mk ⟨I,C,rs,Live.empty⟩ (⟨⟨J,D,outer,Live.empty⟩,d,gs,.bindView q⟩ :: dst) (.atPc pc) := rfl

theorem surviving_eq : surviving I M = M.take I.bottom := rfl

theorem rejected_type : Paired T I J D M s k q src dst outer .wrong .wrong := Paired.rejected

theorem resumed_type : ∀ E, Paired T I J D M s k q src dst outer
    (.more (.running T (M.take I.bottom) J E (.run s (.endScope D k)) src))
    (.more (M.take I.bottom) [] ⟨⟨J,E,⟨.block,D,[]⟩ :: outer,Live.empty⟩,dst,.atPc q⟩) :=
  Paired.resumed

-- Check that the two constructors exhaust the relation, including the saved scope.
theorem paired_only (a : Core2.Outcome) (b : Effects.Outcome Control)
    (pair : Paired T I J D M s k q src dst outer a b) :
    (a = .wrong ∧ b = .wrong) ∨ ∃ E,
      a = .more (.running T (M.take I.bottom) J E (.run s (.endScope D k)) src) ∧
      b = .more (M.take I.bottom) [] ⟨⟨J,E,⟨.block,D,[]⟩ :: outer,Live.empty⟩,dst,.atPc q⟩ := by
  cases pair with
  | rejected => exact .inl ⟨rfl,rfl⟩
  | resumed E => exact .inr ⟨E,rfl,rfl⟩

theorem unwind_empty_type : ∀ (rs : List Region) (B : Core2.Scope) (locks : loans),
    (∀ r ∈ rs, r.jobs = []) →
    drive g (rs.length + 1) (.more M []
      ⟨⟨I,B,rs,Live.empty⟩,stack J D q dst d gs outer,.unwind (.viewResult n fs) locks⟩) =
    execute (fun _ => false)
      (returnStep ⟨I,C,[],Live.empty⟩ (stack J D q dst d gs outer) (.viewResult n fs)) M [] :=
  unwind_empty g I J C D M q dst d gs outer n fs

theorem project_pair_type : Paired T I J D M s k q src dst outer
    (Core2.advance (original T I J C D M s k src d gs n fs))
    (execute (fun _ => false)
      (returnStep ⟨I,C,[],Live.empty⟩ (stack J D q dst d gs outer) (.viewResult n fs)) M []) :=
  project_pair T I J C D M s k q src dst d gs outer n fs

theorem view_agreement_type : ∀ (pc : Nat) (rs : List Region),
    g.code pc = some (.returnView n fs) → (∀ r ∈ rs, r.jobs = []) →
    Paired T I J D M s k q src dst outer
      (Core2.advance (original T I J C D M s k src d gs n fs))
      (drive g (rs.length + 2) (.more M [] (at_return I J C D q dst d gs outer rs pc))) :=
  view_agreement g T I J C D M s k q src dst d gs outer n fs

theorem typed_resume_type : ∀ (pc : Nat) (rs : List Region),
    g.code pc = some (.returnView n fs) → (∀ r ∈ rs, r.jobs = []) →
    Core2.wellTyped (original T I J C D M s k src d gs n fs) →
    ∃ E, Core2.wellTyped (.running T (M.take I.bottom) J E (.run s (.endScope D k)) src) ∧
      Core2.advance (original T I J C D M s k src d gs n fs) =
        .more (.running T (M.take I.bottom) J E (.run s (.endScope D k)) src) ∧
      drive g (rs.length + 2) (.more M [] (at_return I J C D q dst d gs outer rs pc)) =
        .more (M.take I.bottom) [] ⟨⟨J,E,⟨.block,D,[]⟩ :: outer,Live.empty⟩,dst,.atPc q⟩ :=
  typed_resume g T I J C D M s k q src dst d gs outer n fs
end Return

open Cases

theorem cells_eq : cells = [occupied (.int 4)] := rfl

theorem grants0_eq : grants0 = [some (Core1.lendGrant .Exclusive (0,[]) [])] := rfl

theorem sig0_eq (names : List Nat) : sig0 names = Core2.Definition.mk
    (names.map (fun _ => (.byMut,intTy))) (.view .Shared intTy (.named names)) [] .skip
    (.returnView (.Via 0 [])) := rfl

theorem graph_eq : graph = Program.mk [] (fun _ => some (.returnView 0 [])) (fun _ => none) := rfl

theorem before_eq (b : Nat) (names : List Nat) : before b names =
    .running [] cells ⟨b,[]⟩ Core2.emptyScope (.finish (.returnView (.Via 0 [])))
      [⟨Core1.mainLayout,Core2.emptyScope,.view (sig0 names) grants0 .skip .stop⟩] := rfl

theorem caller_eq : caller = Activation.mk Core1.mainLayout Core2.emptyScope [] Live.empty := rfl

theorem run_eq (b : Nat) (names : List Nat) (work : List Job) : run b names work =
    drive graph 4 (.more cells []
      ⟨⟨⟨b,[]⟩,Core2.emptyScope,
        [⟨.block,Core2.emptyScope,work⟩,⟨.iter 2 3,Core2.emptyScope,[]⟩],Live.empty⟩,
       [⟨caller,sig0 names,grants0,.bindView 1⟩],.atPc 0⟩) := rfl

theorem survives_type : ∃ E,
    Core2.advance (before 1 [0]) = .more (.running [] cells Core1.mainLayout E
      (.run .skip (.endScope Core2.emptyScope .stop)) []) ∧
    run 1 [0] [] = .more cells [] ⟨openRegion caller .block E,[],.atPc 1⟩ := survives

theorem callee_only_type :
    Core2.advance (before 0 [0]) = .wrong ∧ run 0 [0] [] = .wrong := callee_only

theorem missing_other_origin_type :
    Core2.advance (before 1 [0,1]) = .wrong ∧ run 1 [0,1] [] = .wrong := missing_other_origin

theorem extra_cleanup_type :
    (∃ c, Core2.advance (before 1 [0]) = .more c) ∧
    run 1 [0] [.raise] = .aborted .explicit cells [] := extra_cleanup

end Core0.ViewReturn.Contracts
