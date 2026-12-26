import Pilot.BackfillLastCasesProofs

set_option autoImplicit false

namespace Core0.PatternLowering
open Pilot.Memory Pilot.Ownership CallGraph CallCases LastCases
open Core2 (protect)

inductive Payload where
  | number
  | ownedToken

inductive Order where
  | readFirst
  | replaceFirst

structure Arm where
  kind : Payload
  sequence : Order
  replacement : Option Int

def legal (a : Arm) : Prop :=
  match a.kind, a.sequence with
  | .ownedToken, .replaceFirst => False
  | _, _ => True

inductive Answer where
  | miss
  | conflict
  | observed (original : Int) (remaining : Option Int)

inductive Binding where
  | snapshot (z : Int)
  | reference

def acquire (k : Payload) (z : Int) : Binding :=
  match k with
  | .number => .snapshot z
  | .ownedToken => .reference

def observe_binding (b : Binding) (original : Option Int) : Option Int :=
  match b with
  | .snapshot z => some z
  | .reference => original

-- Replacing a token ends its generation even if the next token has the same bits.
def source (a : Arm) (input : Option Int) : Answer :=
  match input with
  | none => .miss
  | some original =>
    let b := acquire a.kind original
    let live := match a.sequence with | .readFirst => input | .replaceFirst => none
    match observe_binding b live with
    | none => .conflict
    | some z => .observed z a.replacement

def encode (v : Option Int) : Value :=
  match v with
  | none => .record (.int 0) (.int 0)
  | some z => .record (.int 1) (.int z)

def memory (tag : Option Int) (scratch output : Int) : Store :=
  [occupied (encode tag), occupied (.int scratch), occupied (.int output)]

def entry_facts : Facts := [mark true pair, .int true, .int true]
def tmp : place := (1, [])
def result_slot : place := (2, [])

def copy (p : place) (dst : Sink) : Node := .eval (.atom (.copyInt (.Owner p))) dst

def bind (k : Payload) (q : Nat) : Node :=
  match k with
  | .number => copy (fieldPlace .Snd) (.store (.Owner tmp) q)
  | .ownedToken => .perform (.watch 0 x [.Snd]) q

def read_binding (k : Payload) (q : Nat) : Node :=
  let dst := Sink.store (.Owner result_slot) q
  match k with
  | .number => copy tmp dst
  | .ownedToken => .readNamed 0 dst

def replace (v : Option Int) (q : Nat) : Node := .eval (.atom (.lit (encode v))) (.store (.Owner x) q)

def historicalReplacement : Option Int := some 5

def historicalReplacementArm : Arm := ⟨.ownedToken, .replaceFirst, historicalReplacement⟩

def lower (a : Arm) : Program :=
  let k := a.kind
  let first := match a.sequence with | .readFirst => 2 | .replaceFirst => 4
  let afterRead := match a.sequence with | .readFirst => 4 | .replaceFirst => 5
  let afterWrite := match a.sequence with | .readFirst => 5 | .replaceFirst => 2
  graph [copy (fieldPlace .Fst) (.test 1 6),
    bind k first,
    read_binding k (match k with | .number => afterRead | .ownedToken => 3),
    .perform (.last 0) afterRead,
    replace a.replacement afterWrite,
    copy result_slot .give,
    .eval (.atom (.lit (.int (-1 : Int)))) .give]

def expected (k : Payload) (scratch output : Int) (r : Answer) : Effects.Outcome Control :=
  match r with
  | .miss => .done (.int (-1 : Int)) (memory none scratch output) []
  | .conflict => .wrong
  | .observed z v =>
    .done (.int z) (memory v (match k with | .number => z | .ownedToken => scratch) z) []

set_option maxHeartbeats 2000000 in
theorem agrees (a : Arm) (input : Option Int) (scratch output : Int) :
    run (lower a) never (memory input scratch output) =
      some (expected a.kind scratch output (source a input)) := by
  rcases a with ⟨_ | _, _ | _, _ | _⟩ <;> cases input <;> rfl

theorem live_root (f : Activation) (extra : loans) (name : Nat) (root : place)
    (a : access) (p : place) (via : List Nat)
    (h : Origins.lookup name f.namesOf.active = some (.loan root))
    (auth : Core2.authorize f.layoutOf (protect (effective f) extra) .Change a = some (p, via)) :
    overlaps p root = false := by
  have w := writeProjects f extra a p via auth
  simp only [Origins.transfer] at w
  split at w
  · rename_i all
    simpa only [Origins.excludes, Bool.not_eq_true'] using List.all_eq_true.mp all _ (Origins.member h)
  · contradiction

def post (v : Value) (F : Facts) : Prop := shape v = intTy ∧ F = entry_facts

set_option maxHeartbeats 6000000 in
theorem legal_checks (a : Arm) (h : legal a) : certified (lower a) post 0 entry_facts := by
  obtain ⟨k, o, v⟩ := a
  apply finiteEntry _ _ _ _ 40
  refine ⟨[], entry_facts, intTy, entry_facts, rfl, rfl,
    ⟨rfl, .copy (p := fieldPlace .Fst) (via := []) rfl rfl⟩, ?_⟩
  intro tag ht _
  cases tag with
  | unit | record => cases ht
  | int z =>
    -- The certificate must cover every integer tag, including negative tags.
    change Int at z
    rcases z with (_ | n) | n
    · refine ⟨[], entry_facts, intTy, entry_facts, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
      intro value hv _
      exact ⟨hv, rfl⟩
    all_goals
      cases k <;> cases o <;> cases v <;> try exact False.elim h
    all_goals
      repeat
        first
        | exact ⟨rfl, rfl⟩
        | refine ⟨⟨mark true pair, rfl, ⟨rfl, rfl⟩⟩, ⟨.int true, rfl, rfl⟩, ?_⟩
        | refine ⟨[], entry_facts, pair, entry_facts, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
          intro value _ eq
          cases eq
        | refine ⟨[], entry_facts, entry_facts, rfl, rfl, ⟨⟨x, [], rfl⟩,
            .owner (p := x) (via := []) (old := mark true pair) rfl rfl rfl rfl⟩, ?_⟩
        | refine ⟨[], entry_facts, entry_facts, rfl, rfl, ⟨⟨tmp, [], rfl⟩,
            .owner (p := tmp) (via := []) (old := .int true) rfl rfl rfl rfl⟩, ?_⟩
        | refine ⟨[], entry_facts, entry_facts, rfl, rfl, ⟨⟨result_slot, [], rfl⟩,
            .owner (p := result_slot) (via := []) (old := .int true) rfl rfl rfl rfl⟩, ?_⟩
        | first
          | refine ⟨[], entry_facts, intTy, entry_facts, rfl, rfl,
              ⟨rfl, .copy (p := fieldPlace .Snd) (via := []) rfl rfl⟩, ?_⟩
          | refine ⟨[], entry_facts, intTy, entry_facts, rfl, rfl,
              ⟨rfl, .copy (p := tmp) (via := []) rfl rfl⟩, ?_⟩
          | refine ⟨[], entry_facts, intTy, entry_facts, rfl, rfl,
              ⟨rfl, .copy (p := result_slot) (via := []) rfl rfl⟩, ?_⟩
          intro value hv _
          cases value <;> try solve | cases hv

theorem initial_matches (input : Option Int) (scratch output : Int) :
    Matches entry_facts (memory input scratch output) := by
  cases input <;>
    exact All₂.cons (.record (.int (fun _ => ⟨_, rfl⟩)) (.int (fun _ => ⟨_, rfl⟩)))
      (.cons (.int (fun _ => ⟨scratch, rfl⟩)) (.cons (.int (fun _ => ⟨output, rfl⟩)) .nil))

theorem conflict_excludes_every_post (a : Arm) (h : ¬ legal a) :
    ∀ Q, ¬ certified (lower a) Q 0 entry_facts := by
  intro Q cert
  rcases a with ⟨_ | _, _ | _, v⟩ <;> try exact h True.intro
  exact graphSafety _ Q 0 entry_facts cert never 80 _ .wrong (initial_matches (some 5) 0 0)
    (agrees ⟨.ownedToken, .replaceFirst, v⟩ (some 5) 0 0)

theorem exact_acceptance (a : Arm) : (∃ Q, certified (lower a) Q 0 entry_facts) ↔ legal a := by
  constructor
  · rintro ⟨Q, cert⟩
    rcases a with ⟨_ | _, _ | _, v⟩ <;> try exact True.intro
    exact conflict_excludes_every_post ⟨.ownedToken, .replaceFirst, v⟩ (fun h => h) Q cert
  · exact fun h => ⟨post, legal_checks a h⟩

theorem wrong_kind_is_observable (z : Int) (v : Option Int) :
    certified (lower ⟨.number, .replaceFirst, v⟩) post 0 entry_facts ∧
    source ⟨.ownedToken, .replaceFirst, v⟩ (some z) = .conflict ∧
    run (lower ⟨.number, .replaceFirst, v⟩) never (memory (some z) 0 0) =
      some (.done (.int z) (memory v z z) []) :=
  ⟨legal_checks _ True.intro, rfl, agrees ⟨.number, .replaceFirst, v⟩ (some z) 0 0⟩

theorem historical_replacement_is_five : historicalReplacement = some 5 := rfl

theorem historical_replacement_source_shape :
    source historicalReplacementArm (some 5) = .conflict := rfl

theorem identical_replacement_invalidates :
    run (lower historicalReplacementArm) never (memory (some 5) 0 0) = some .wrong := rfl

theorem inactive_unread :
    let M : Store := [.record (.int (some 0)) (.int none), .int none, .int none]
    run (lower ⟨.ownedToken, .readFirst, none⟩) never M = some (.done (.int (-1 : Int)) M []) := rfl

def tag_write (anchor : place) (fs : path) : Program := graph
  [.perform (.watch 0 anchor fs) 1,
   .perform (.assign (.Owner (fieldPlace .Fst)) (.lit (.int 0))) 2, .readNamed 0 .give]

theorem tag_protected : run (tag_write x [.Snd]) never pairStore = some .wrong := rfl

theorem narrow_anchor_misses_tag : run (tag_write (fieldPlace .Snd) []) never pairStore =
    some (.done (.int 4) [occupied (.record (.int 0) (.int 4))] []) := rfl

theorem live_move (f : Activation) (extra : loans) (name : Nat) (root p : place)
    (h : Origins.lookup name f.namesOf.active = some (.loan root))
    (auth : Core2.atomAllowed f.layoutOf (protect (effective f) extra) (.move p) = true) :
    overlaps (Core1.localPlace f.layoutOf p) root = false := by
  have w := moveProjects f extra p auth
  simp only [Origins.transfer] at w
  split at w
  · rename_i all
    simpa only [Origins.excludes, Bool.not_eq_true'] using List.all_eq_true.mp all _ (Origins.member h)
  · contradiction

def mut_call (release : Bool) : Program :=
  ⟨[(descriptor [(.byMut, pair)] (.owned intTy), 5)],
    ([.perform (.watch 0 x [.Snd]) 1,
      if release then .perform (.touch 0) 2 else .eval (.call 0 [lend]) (.ignore 4),
      .perform (.last 0) 3, .eval (.call 0 [lend]) .give, .readNamed 0 .give, ret] : List Node).get?,
    fun _ => none⟩

theorem mut_conflict (Q : Value → Facts → Prop) : ¬ certified (mut_call false) Q 0 pairFacts := by
  intro cert
  have m : Matches pairFacts pairStore :=
    All₂.cons (.record (.int (fun _ => ⟨3, rfl⟩)) (.int (fun _ => ⟨4, rfl⟩))) .nil
  exact graphSafety _ Q 0 pairFacts cert never 80 pairStore .wrong m rfl

theorem mut_after_last : run (mut_call true) never pairStore = some (.done (.int 7) pairStore []) := rfl

end Core0.PatternLowering
