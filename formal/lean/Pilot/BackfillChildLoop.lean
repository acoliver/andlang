import Pilot.BackfillChildBranch
import Pilot.BackfillLoops

set_option autoImplicit false
set_option maxHeartbeats 25000000
namespace Core0.ChildLoop
open Pilot.Memory Pilot.Ownership CallGraph CallCases Modular Modules ChildBranch
open Core2 (emptyScope calleeLayout calleeScope)

def loop_receiver := descriptor [(.byMut, intTy)] (.owned intTy)
def loop_grants := [some (Core1.lendGrant .Exclusive x [])]
def loop_domain : Domain := fun fn pc P c grants _ =>
  fn = loop_receiver ∧ pc = 1 ∧ P = full ∧ c = emptyScope ∧ grants = loop_grants

def child_loop (release : Bool) (child_write parent_write : Int) : Program :=
  ⟨[(loop_receiver, 1)], (fun
    | 0 => some (.eval (.call 0 [lend]) .give)
    | 1 => some (.eval (.atom (.copyInt via)) (.test 3 2))
    | 2 => some (.eval (.atom (.copyInt via)) .give)
    | 3 => some (.openRegion (.iter 1 2) 4)
    | 4 => some (.borrow .Exclusive via 5)
    | 5 => some (.perform (.assign via (.lit (.int child_write))) 6)
    | 6 => some (if release then .endChild 7 else .perform (.assert true) 7)
    | 7 => some (.perform (.assign (.Via 1 []) (.lit (.int parent_write))) 8)
    | 8 => some .continueLoop
    | _ => none), fun _ => none⟩

theorem loop_inputs : Core2.inputsOk full emptyScope loop_receiver loop_grants := viewInputs

def loop_header (s : Saved) (tail : List Saved) : Control :=
  ⟨⟨calleeLayout 1 loop_receiver, calleeScope emptyScope loop_grants, [], Live.empty⟩,
    s :: tail, .atPc 1⟩
def loop_cut (s : Saved) (tail : List Saved) : Pred := fun k F =>
  k = loop_header s tail ∧ F = full ++ Core2.entryFacts loop_receiver

private theorem loopArms (child_write parent_write : Int) (f : Activation) (dst : Sink)
    (tail : List Saved) (z : Int) :
    let s : Saved := ⟨f, loop_receiver, loop_grants, dst⟩
    Loops.leg (child_loop true child_write parent_write) loop_domain impossible
      (ResultAt full s tail) (loop_cut s tail) 62
      ⟨(loop_header s tail).here, s :: tail, .atPc (if z == 0 then 2 else 3)⟩ (full ++ [.int false]) := by
  intro s
  split
  · repeat refine Or.inr ?_
    refine ⟨full, [.int false], intTy, [.int false], rfl, rfl,
      ⟨rfl, .copy (p := x) (via := [0]) rfl rfl⟩, ?_⟩
    intro r hr _
    obtain ⟨i, rfl⟩ := intForm r hr
    repeat refine Or.inr ?_
    exact ⟨Nat.le_succ 1, ResultAt.byValue intTy (.int i) rfl rfl⟩
  · repeat refine Or.inr ?_
    refine ⟨⟨.int true, rfl, rfl⟩, ?_⟩
    repeat refine Or.inr ?_
    refine ⟨full, [.int false], intTy, [.int false], rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
    intro u _ hu
    change u = .int child_write at hu
    subst u
    repeat refine Or.inr ?_
    refine ⟨full, [.int false], [.int false], rfl, rfl, ⟨⟨x, [1,0], rfl⟩,
      .via (p := x) (via := [1,0]) rfl ⟨.int true, rfl, rfl, rfl⟩⟩, ?_⟩
    let f := (loop_header s tail).here
    let iter := openRegion f (.iter 1 2) f.current
    let child := openRegion iter .block (Core2.extend f.current (Core1.lendGrant .Exclusive x [0]))
    change Loops.leg (child_loop true child_write parent_write) loop_domain impossible
      (ResultAt full s tail) (loop_cut s tail) 57
      ⟨child, s :: tail, .jobs [] [] (.atPc 6)⟩ (full ++ [.int false])
    repeat refine Or.inr ?_
    refine ⟨full, [.int false], intTy, [.int false], rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
    intro w _ hw
    change w = .int parent_write at hw
    subst w
    repeat refine Or.inr ?_
    refine ⟨full, [.int false], [.int false], rfl, rfl, ⟨⟨x, [0], rfl⟩,
      .via (p := x) (via := [0]) rfl ⟨.int true, rfl, rfl, rfl⟩⟩, ?_⟩
    exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inl ⟨rfl, rfl⟩))))

theorem child_loop_body (child_write parent_write : Int) :
    functionOk (child_loop true child_write parent_write) loop_domain loop_receiver 1 := by
  rintro P c grants ⟨f, sig, saved, dst⟩ tail ⟨_, _, rfl, rfl, rfl⟩ _ hs hg _
  change sig = loop_receiver at hs
  change saved = loop_grants at hg
  subst sig saved
  let s : Saved := ⟨f, loop_receiver, loop_grants, dst⟩
  apply Loops.inductionAtCut _ loop_domain impossible (ResultAt full s tail) (loop_cut s tail)
  · rintro j G ⟨rfl, rfl⟩
    refine ⟨64, ?_⟩
    repeat refine Or.inr ?_
    refine ⟨full, [.int false], intTy, [.int false], rfl, rfl,
      ⟨rfl, .copy (p := x) (via := [0]) rfl rfl⟩, ?_⟩
    intro v hv _
    obtain ⟨z, rfl⟩ := intForm v hv
    exact Or.inr (loopArms child_write parent_write f dst tail z)
  · exact ⟨0, rfl, rfl⟩

theorem loop_slots : Matches (loop_receiver.parameters.map Core1.paramFact) [emptyCells intTy] :=
  All₂.cons (.int (by intro h; cases h)) .nil

theorem child_loop_certified (child_write parent_write : Int) :
    certified (child_loop true child_write parent_write) intResult 0 full := by
  apply link _ loop_domain
  · intro fn pc mem
    change (fn, pc) ∈ [(loop_receiver, 1)] at mem
    simp only [List.mem_singleton, Prod.mk.injEq] at mem
    obtain ⟨rfl, rfl⟩ := mem
    exact child_loop_body _ _
  · apply segments _ loop_domain intResult root root
    · intro _ _ h; exact False.elim h
    refine ⟨40, loop_inputs, loop_inputs, trivial, loop_slots, ?_⟩
    refine ⟨1, ⟨(CallGraph.start 0).here, loop_receiver, loop_grants, .give⟩, [], List.Mem.head _,
      ⟨rfl, rfl, rfl, rfl, rfl⟩, loop_inputs, rfl, rfl, rfl, rfl, trivial, ?_⟩
    intro k F ret
    cases ret with
    | byValue t v sig hv =>
      change Core1.Result.owned intTy = .owned t at sig
      cases sig
      exact ⟨hv, rfl⟩
    | byView _ _ _ _ _ _ _ sig | byScoped _ _ _ _ _ _ _ _ _ sig => cases sig

theorem zero_exit (release : Bool) (a b : Int) (fails : Nat → Bool) :
    run (child_loop release a b) fails [occupied (.int 0)] =
      some (.done (.int 0) [occupied (.int 0)] []) := rfl

theorem loop_certificate_iff (release : Bool) (a b : Int) :
    (∃ post, certified (child_loop release a b) post 0 full) ↔ release = true := by
  constructor
  · rintro ⟨post, h⟩
    cases release
    · exact False.elim (noCertificate (child_loop false a b) post rfl h)
    · rfl
  · rintro rfl; exact ⟨intResult, child_loop_certified a b⟩

def at_header := loop_header ⟨(CallGraph.start 0).here, loop_receiver, loop_grants, .give⟩ []
def slots (z : Int) := [occupied (.int z), emptyCells intTy]

theorem enter_header (a b z : Int) (fails : Nat → Bool) :
    livePrefix 4 (child_loop true a b) fails (CallGraph.start 0) [occupied (.int z)] [] =
      some (at_header, slots z, []) := rfl

theorem one_back_edge (a b z : Int) (fails : Nat → Bool) : z ≠ 0 →
    livePrefix 17 (child_loop true a b) fails at_header (slots z) [] = some (at_header, slots b, []) := by
  cases z <;> rename_i n <;> cases n <;> intro h
  · exact False.elim (h rfl)
  all_goals rfl

theorem zero_parent_exit (a z : Int) (fails : Nat → Bool) :
    run (child_loop true a 0) fails [occupied (.int z)] =
      some (.done (.int 0) [occupied (.int 0)] []) := by
  unfold run
  rw [observePrefix 76 (enter_header a 0 z fails)]
  by_cases hz : z = 0
  · subst z; rfl
  rw [observePrefix 59 (one_back_edge a 0 z fails hz)]
  rfl

theorem prefix_append (n m : Nat) (g : Program) (fails : Nat → Bool) (k : Control) (M : Store)
    (l : Effects.Trace) (j : Control) (N : Store) (t : Effects.Trace) :
    livePrefix n g fails k M l = some (j,N,t) →
    livePrefix (n+m) g fails k M l = livePrefix m g fails j N t := by
  induction n generalizing k M l with
  | zero => intro h; cases h; rw [Nat.zero_add]
  | succ n ih =>
    rw [Nat.succ_add, livePrefix, livePrefix]
    split
    · exact ih _ _ _
    · intro h; cases h

theorem repeat_header (n : Nat) (a b z : Int) (fails : Nat → Bool) : z ≠ 0 → b ≠ 0 →
    livePrefix (4 + 17 * (n+1)) (child_loop true a b) fails (CallGraph.start 0)
      [occupied (.int z)] [] = some (at_header, slots b, []) := by
  intro hz hb
  induction n with
  | zero => rw [prefix_append _ _ _ _ _ _ _ _ _ _ (enter_header a b z fails)]; exact one_back_edge _ _ _ _ hz
  | succ n ih =>
    rw [Nat.mul_succ, ← Nat.add_assoc, prefix_append _ _ _ _ _ _ _ _ _ _ ih]
    exact one_back_edge _ _ _ _ hb

theorem header_reachable (a b z : Int) (fails : Nat → Bool) : z ≠ 0 →
    Effects.Reaches (decode (child_loop true a b)) fails (CallGraph.start 0) [occupied (.int z)] []
      at_header (slots b) [] := by
  intro h
  apply prefix_reached (4+17)
  rw [prefix_append _ _ _ _ _ _ _ _ _ _ (enter_header a b z fails)]
  exact one_back_edge _ _ _ _ h

end Core0.ChildLoop
