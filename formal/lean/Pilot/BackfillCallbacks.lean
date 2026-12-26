import Pilot.BackfillLastCasesStatements

set_option autoImplicit false
namespace Core0.Callbacks
open Pilot.Memory Pilot.Ownership CallGraph CallCases LastCases
open Core2 (Argument inputsOk emptyScope)

theorem listed_spec (body : List Nat) (pc : Nat) : listed body pc = true ↔ pc ∈ body := by
  simp [listed, List.any_eq_true, eq_comm (a := pc)]

def successor (dst : Sink) (q : Nat) : Prop := match dst with
  | .ignore p => q = p
  | .test y n => q = y ∨ q = n
  | _ => False

theorem receiver_closed (g : Program) (count : Nat) (body : List Nat) (entry : Nat)
    (h : receiverOk g count body entry = true) :
    entry ∈ body ∧ ∀ p ∈ body,
      (∃ v, g.code p = some (.eval (.atom (.lit v)) .give)) ∨
      ∃ args dst, g.code p = some (.applyCallback args dst) ∧
        (∀ a ∈ args, callbackArg count a = true) ∧ (∀ q, successor dst q → q ∈ body) := by
  simp only [receiverOk, Bool.and_eq_true, listed_spec, List.all_eq_true] at h
  refine ⟨h.1, ?_⟩
  intro p hp
  have op := h.2 p hp
  unfold receiverNode at op
  split at op
  · rename_i args dst e
    obtain ⟨ha, hs⟩ := Bool.and_eq_true _ _ |>.mp op
    refine .inr ⟨args, dst, e, List.all_eq_true.mp ha, ?_⟩
    intro q hq
    cases dst <;> simp only [successor] at hq <;> try contradiction
    · subst q; exact (listed_spec _ _).mp hs
    · simp only [callbackSink, Bool.and_eq_true, listed_spec] at hs
      rcases hq with rfl | rfl
      · exact hs.1
      · exact hs.2
  · rename_i v e
    exact .inl ⟨v, e⟩
  · contradiction

theorem forwarded (n i : Nat) (h : i < n) : (forward n).get? i = some (.lend (.Via i [])) := by
  have atOffset (k j : Nat) (xs : List Nat) :
      (List.range.loop k xs).get? (k+j) = xs.get? j := by
    induction k generalizing j xs with
    | zero => simp [List.range.loop]
    | succ k ih =>
      rw [List.range.loop, Nat.succ_add, ← Nat.add_succ, ih]
      rfl
  have below (k : Nat) (xs : List Nat) (lt : i < k) :
      (List.range.loop k xs).get? i = some i := by
    induction k generalizing xs with
    | zero => exact False.elim (Nat.not_lt_zero _ lt)
    | succ k ih =>
      rw [List.range.loop]
      rcases Nat.lt_or_eq_of_le (Nat.le_of_lt_succ lt) with l | e
      · exact ih _ l
      · subst k; exact atOffset i 0 (i :: xs)
  have found : (List.range n).get? i = some i := below n [] h
  simp only [List.get?_eq_getElem?] at found
  simp [forward, List.get?_eq_getElem?, List.getElem?_map, found]

def mutableSig := descriptor [(.byMut, intTy)] (.owned intTy)
def shared := descriptor [(.byBorrow, intTy)] (.owned intTy)
def send (fn : Nat) : Node := .passCallback [1, 2] 0 fn [.Owner x] [] .give
def twice (fn : Nat) : Program :=
  ⟨[(mutableSig, 1), (mutableSig, 3), (mutableSig, 5)], ([send fn, .applyCallback [] (.ignore 2),
    .applyCallback [] .give, .perform (.assign via (.lit (.int 9))) 4,
    .eval (.atom (.copyInt via)) .give, .eval (.atom (.copyInt via)) .give] : List Node).get?,
    fun _ => none⟩

theorem writes_capture : run (twice 1) never initial = some (.done (.int 9) [occupied (.int 9)] []) := rfl
theorem different_target : run (twice 2) never initial = some (.done (.int 4) initial []) := rfl

def bad (body : List Nat) (op : Node) : Program :=
  ⟨[(mutableSig, 1), (mutableSig, 3)], ([.passCallback body 0 1 [.Owner x] [] .give, op,
    .eval (.atom (.copyInt via)) .give, ret] : List Node).get?, fun _ => none⟩

theorem hidden_capture (post : Value → Facts → Prop) :
    ¬ certified (bad [1] (.eval (.atom (.copyInt via)) .give)) post 0 full := noCertificate _ post rfl
theorem hidden_argument (post : Value → Facts → Prop) :
    ¬ certified (bad [1] (.applyCallback [.lend via] .give)) post 0 full := noCertificate _ post rfl
theorem missing_successor (post : Value → Facts → Prop) :
    ¬ certified (bad [1] (.applyCallback [] (.ignore 2))) post 0 full := noCertificate _ post rfl
theorem invented_continuation (post : Value → Facts → Prop) :
    ¬ certified (graph [.eval (.atom (.lit (.int 0))) (.carry 0 0 .give)]) post 0 full :=
  noCertificate _ post rfl
theorem no_ambient_callback (post : Value → Facts → Prop) :
    ¬ certified (graph [.applyCallback [] .give]) post 0 full := noCertificate _ post rfl

def hole : Facts := [.int false]

set_option maxHeartbeats 4000000 in
set_option maxRecDepth 8192 in
theorem captured_checks : certified (twice 1) intResult 0 full := by
  apply finiteEntry _ _ _ _ 64
  have nested : inputsOk (full ++ hole) (Core2.calleeScope emptyScope gs) mutableSig
      [some (Core1.lendGrant .Exclusive x [0])] := by
    refine ⟨?_, ?_, ?_⟩
    · intro g hg guard hg2
      change g ∈ [Core1.lendGrant .Exclusive x [], Core1.lendGrant .Exclusive x [0]] at hg
      simp only [List.mem_cons, List.not_mem_nil, or_false] at hg
      rcases hg with rfl | rfl <;>
        change guard ∈ [(.Exclusive, x)] at hg2 <;>
        simp only [List.mem_singleton] at hg2 <;> subst guard <;> exact Nat.zero_lt_succ 1
    · intro guard hg; cases hg
    · intro n pm t m hp hm
      match n with
      | 0 => cases hp; cases hm; exact ⟨_, [1, 0], rfl, rfl, rfl, .int true, rfl, rfl, rfl⟩
      | 1 | _+2 => cases hp
  refine ⟨viewInputs, viewInputs, True.intro, All₂.cons (.int (by intro h; cases h)) .nil, ?_⟩
  refine ⟨nested, nested, True.intro, All₂.cons (.int (by intro h; cases h)) .nil, ?_⟩
  refine ⟨full ++ hole, hole, intTy, hole, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  intro v _ hv
  change v = .int 9 at hv
  subst v
  refine ⟨full ++ hole, hole, hole, rfl, rfl, ⟨⟨x, [1, 0], rfl⟩,
    .via (p := x) (via := [1, 0]) rfl ⟨.int true, rfl, rfl, rfl⟩⟩, ?_⟩
  refine ⟨full ++ hole, hole, intTy, hole, rfl, rfl, ⟨rfl, .copy (p := x) (via := [1, 0]) rfl rfl⟩, ?_⟩
  intro z hz _
  cases z <;> try cases hz
  refine ⟨Nat.le_succ 2, nested, nested, True.intro, All₂.cons (.int (by intro h; cases h)) .nil, ?_⟩
  refine ⟨full ++ hole, hole, intTy, hole, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  intro v _ hv
  change v = .int 9 at hv
  subst v
  refine ⟨full ++ hole, hole, hole, rfl, rfl, ⟨⟨x, [1, 0], rfl⟩,
    .via (p := x) (via := [1, 0]) rfl ⟨.int true, rfl, rfl, rfl⟩⟩, ?_⟩
  refine ⟨full ++ hole, hole, intTy, hole, rfl, rfl, ⟨rfl, .copy (p := x) (via := [1, 0]) rfl rfl⟩, ?_⟩
  intro w hw _
  cases w <;> try cases hw
  exact ⟨Nat.le_succ 2, Nat.le_succ 1, rfl, rfl⟩

def mismatch : Program := ⟨[(shared, 1), (mutableSig, 2)],
  ([send 1, .applyCallback [] .give, ret] : List Node).get?, fun _ => none⟩
theorem cannot_upgrade_capture (post : Value → Facts → Prop) :
    ¬ certified mismatch post 0 full := noCertificate _ post rfl

def live_conflict : Program := ⟨[(mutableSig, 1), (mutableSig, 2)], ([.perform watch 3, .applyCallback [] .give,
  ret, .passCallback [1] 0 1 [.Owner x] [] (.ignore 4), .perform (.touch 0) 5, ret] : List Node).get?,
  fun _ => none⟩
theorem cannot_capture_live_owner (post : Value → Facts → Prop) :
    ¬ certified live_conflict post 0 full := noCertificate _ post rfl

def aborting : Program := ⟨[(mutableSig, 1), (mutableSig, 2)], ([.openRegion .block 3, .applyCallback [] .give,
  .perform .raise 5, .defer [.hook 9] 4, .passCallback [1] 0 1 [.Owner x] [] .give,
  ret] : List Node).get?, fun _ => none⟩
theorem callback_abort : run aborting never initial =
    some (.aborted .explicit (initial ++ [.int none, .int none]) []) := rfl

theorem no_private_operand (count : Nat) (args : List Argument)
    (h : args.all (callbackArg count) = true) (i : Nat) (fs : path)
    (a : .lend (.Via i fs) ∈ args) : count ≤ i :=
  of_decide_eq_true (List.all_eq_true.mp h _ a)

theorem callback_edge (g : Program) (f : Activation) (s : Saved) (tail : List Saved)
    (fn count : Nat) (dst : Sink) (args : List Argument) (k : Sink)
    (h : s.destination = .carry fn count dst) :
    dispatchNode g f (s :: tail) (.applyCallback args k) =
      .next ⟨f, s :: tail, .compute (.call fn (forward count ++ args)) k⟩ := by
  simp [dispatchNode, incoming, h]

end Core0.Callbacks
