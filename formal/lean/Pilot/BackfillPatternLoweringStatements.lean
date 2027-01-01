import Pilot.BackfillPatternLowering

set_option autoImplicit false

namespace Core0.PatternLowering.Contracts
open Pilot.Memory Pilot.Ownership CallGraph CallCases LastCases

-- The eliminations also check that no variant or field went unaccounted for.
theorem payload_cases (k : Payload) : k = .number ∨ k = .ownedToken := by
  cases k <;> simp

theorem order_cases (o : Order) : o = .readFirst ∨ o = .replaceFirst := by
  cases o <;> simp

theorem arm_fields (k : Payload) (o : Order) (v : Option Int) :
    let a := Arm.mk k o v
    a.kind = k ∧ a.sequence = o ∧ a.replacement = v := ⟨rfl, rfl, rfl⟩

theorem arm_cases (a : Arm) : a = Arm.mk a.kind a.sequence a.replacement := rfl

theorem legal_eq (a : Arm) : legal a ↔ ¬ (a.kind = .ownedToken ∧ a.sequence = .replaceFirst) := by
  rcases a with ⟨_ | _, _ | _, v⟩ <;> simp [legal]

theorem answer_cases (r : Answer) :
    r = .miss ∨ r = .conflict ∨ ∃ (z : Int) (v : Option Int), r = .observed z v := by
  cases r with
  | miss => exact .inl rfl
  | conflict => exact .inr (.inl rfl)
  | observed z v => exact .inr (.inr ⟨z, v, rfl⟩)

theorem binding_cases (b : Binding) : (∃ z : Int, b = .snapshot z) ∨ b = .reference := by
  cases b with
  | snapshot z => exact .inl ⟨z, rfl⟩
  | reference => exact .inr rfl

theorem acquire_eq (k : Payload) (z : Int) : acquire k z =
    match k with | .number => .snapshot z | .ownedToken => .reference := by cases k <;> rfl

theorem observe_binding_eq (b : Binding) (v : Option Int) : observe_binding b v =
    match b with | .snapshot z => some z | .reference => v := by cases b <;> rfl

theorem source_eq (a : Arm) (input : Option Int) : source a input =
    match input, a.kind, a.sequence with
    | none, _, _ => .miss
    | some _, .ownedToken, .replaceFirst => .conflict
    | some z, _, _ => .observed z a.replacement := by
  rcases a with ⟨_ | _, _ | _, v⟩ <;> cases input <;> rfl

theorem encode_eq (v : Option Int) : encode v =
    match v with
    | some z => .record (.int 1) (.int z)
    | none => .record (.int 0) (.int 0) := by cases v <;> rfl

theorem memory_eq (v : Option Int) (s out : Int) : memory v s out =
    [occupied (encode v), .int (some s), .int (some out)] := rfl

theorem entry_facts_eq : entry_facts = [mark true pair, .int true, .int true] := rfl
theorem tmp_eq : tmp = (1, []) := rfl
theorem result_slot_eq : result_slot = (2, []) := rfl

theorem copy_eq (p : place) (dst : Sink) : copy p dst = .eval (.atom (.copyInt (.Owner p))) dst := rfl

theorem bind_eq (k : Payload) (q : Nat) : bind k q =
    match k with
    | .number => copy (fieldPlace .Snd) (.store (.Owner tmp) q)
    | .ownedToken => .perform (.watch 0 x [.Snd]) q := by cases k <;> rfl

theorem read_binding_eq (k : Payload) (q : Nat) : read_binding k q =
    match k with
    | .number => copy tmp (.store (.Owner result_slot) q)
    | .ownedToken => .readNamed 0 (.store (.Owner result_slot) q) := by cases k <;> rfl

theorem replace_eq (v : Option Int) (q : Nat) : replace v q =
    .eval (.atom (.lit (encode v))) (.store (.Owner x) q) := rfl

theorem lower_eq (a : Arm) : lower a =
    graph [copy (fieldPlace .Fst) (.test 1 6),
      bind a.kind (match a.sequence with | .readFirst => 2 | .replaceFirst => 4),
      read_binding a.kind (match a.kind, a.sequence with
        | .ownedToken, _ => 3 | .number, .readFirst => 4 | .number, .replaceFirst => 5),
      .perform (.last 0) (match a.sequence with | .readFirst => 4 | .replaceFirst => 5),
      replace a.replacement (match a.sequence with | .readFirst => 5 | .replaceFirst => 2),
      copy result_slot .give, .eval (.atom (.lit (.int (-1 : Int)))) .give] := by
  rcases a with ⟨_ | _, _ | _, v⟩ <;> rfl

theorem expected_eq (k : Payload) (s out : Int) (r : Answer) : expected k s out r =
    match r, k with
    | .miss, _ => .done (.int (-1 : Int)) (memory none s out) []
    | .conflict, _ => .wrong
    | .observed z v, .number => .done (.int z) (memory v z z) []
    | .observed z v, .ownedToken => .done (.int z) (memory v s z) [] := by
  cases r <;> cases k <;> rfl

theorem agrees_type : ∀ (a : Arm) (input : Option Int) (scratch output : Int),
    run (lower a) never (memory input scratch output) =
      some (expected a.kind scratch output (source a input)) := @agrees

theorem live_root_type : ∀ (f : Activation) (extra : loans) (name : Nat) (root : place)
    (a : access) (p : place) (via : List Nat),
    Origins.lookup name f.namesOf.active = some (.loan root) →
    Core2.authorize f.layoutOf (Core2.protect (effective f) extra) .Change a = some (p, via) →
    overlaps p root = false := @live_root

theorem post_eq (v : Value) (F : Facts) : post v F ↔ shape v = intTy ∧ F = entry_facts := Iff.rfl

theorem legal_checks_type : ∀ a, legal a → certified (lower a) post 0 entry_facts := @legal_checks

theorem initial_matches_type : ∀ (input : Option Int) (s out : Int),
    Matches entry_facts (memory input s out) := @initial_matches

theorem conflict_excludes_every_post_type : ∀ a, ¬ legal a →
    ∀ Q : Value → Facts → Prop, ¬ certified (lower a) Q 0 entry_facts := @conflict_excludes_every_post

theorem exact_acceptance_type : ∀ a, (∃ Q, certified (lower a) Q 0 entry_facts) ↔ legal a :=
  @exact_acceptance

theorem wrong_kind_is_observable_type : ∀ (z : Int) (v : Option Int),
    certified (lower ⟨.number, .replaceFirst, v⟩) post 0 entry_facts ∧
    source ⟨.ownedToken, .replaceFirst, v⟩ (some z) = .conflict ∧
    run (lower ⟨.number, .replaceFirst, v⟩) never (memory (some z) 0 0) =
      some (.done (.int z) (memory v z z) []) := @wrong_kind_is_observable

theorem historical_arm_eq : historicalReplacementArm = ⟨.ownedToken, .replaceFirst, some 5⟩ := rfl

theorem historical_replacement_is_five_type : historicalReplacement = some 5 :=
  @historical_replacement_is_five

theorem historical_replacement_source_shape_type :
    source historicalReplacementArm (some 5) = .conflict := @historical_replacement_source_shape

theorem identical_replacement_invalidates_type :
    run (lower ⟨.ownedToken, .replaceFirst, some 5⟩) never (memory (some 5) 0 0) = some .wrong :=
  @identical_replacement_invalidates

theorem inactive_unread_type :
    let M : Store := [.record (.int (some 0)) (.int none), .int none, .int none]
    run (lower ⟨.ownedToken, .readFirst, none⟩) never M = some (.done (.int (-1 : Int)) M []) :=
  @inactive_unread

theorem tag_write_eq (anchor : place) (fs : path) : tag_write anchor fs =
    graph [.perform (.watch 0 anchor fs) 1,
      .perform (.assign (.Owner (fieldPlace .Fst)) (.lit (.int 0))) 2, .readNamed 0 .give] := rfl

theorem tag_protected_type : run (tag_write x [.Snd]) never pairStore = some .wrong := @tag_protected

theorem narrow_anchor_misses_tag_type : run (tag_write (fieldPlace .Snd) []) never pairStore =
    some (.done (.int 4) [occupied (.record (.int 0) (.int 4))] []) := @narrow_anchor_misses_tag

theorem live_move_type : ∀ (f : Activation) (extra : loans) (name : Nat) (root p : place),
    Origins.lookup name f.namesOf.active = some (.loan root) →
    Core2.atomAllowed f.layoutOf (Core2.protect (effective f) extra) (.move p) = true →
    overlaps (Core1.localPlace f.layoutOf p) root = false := @live_move

theorem mut_call_eq (release : Bool) : mut_call release =
    Program.mk [(descriptor [(.byMut, pair)] (.owned intTy), 5)]
      ([.perform (.watch 0 x [.Snd]) 1,
        if release then .perform (.touch 0) 2 else .eval (.call 0 [lend]) (.ignore 4),
        .perform (.last 0) 3, .eval (.call 0 [lend]) .give, .readNamed 0 .give, ret] : List Node).get?
      (fun _ => none) := rfl

theorem mut_conflict_type : ∀ Q : Value → Facts → Prop, ¬ certified (mut_call false) Q 0 pairFacts :=
  @mut_conflict

theorem mut_after_last_type : run (mut_call true) never pairStore =
    some (.done (.int 7) pairStore []) := @mut_after_last

end Core0.PatternLowering.Contracts
