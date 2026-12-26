import Pilot.BackfillExclusiveLast
import Pilot.BackfillSelection

set_option autoImplicit false
namespace Core0.ExclusiveLast.Contracts
open Pilot.Memory Pilot.Ownership CallGraph CallCases LastCases
open Core2 (authorize protect)

theorem extract_exact_type : ∀ (ws : List Live.Writer) (n : Nat) w rest,
    Live.extract n ws = some (w, rest) → w.key = n ∧
    ∃ pre post, ws = pre ++ w :: post ∧ rest = pre ++ post := extract_exact

theorem owner_excluded_type : ∀ (f : Activation) extra i a p via w,
    w ∈ f.namesOf.writers → authorize f.layoutOf (protect (effective f) extra) i a = some (p, via) →
    overlaps p (Core1.localPlace f.layoutOf w.root) = false := owner_excluded

theorem acquire_eq : acquire = Job.watchMut 0 x [] := rfl
theorem set9_eq : set9 = Job.setMut 0 (.int 9) := rfl
theorem indexed_eq : indexed = graph [.eval (.atom (.lit (.int 1))) (.indexMut 0 x 1),
    .perform set9 2, .readMut 0 (.ignore 3), .perform (.lastMut 0) 4,
    .perform (.assign (.Owner (fieldPlace .Fst)) (.lit (.int 8))) 5, ret] := rfl

theorem writes_selected_type : run indexed never pairStore =
    some (.done (.int 7) [occupied (.record (.int 8) (.int 9))] []) := writes_selected
theorem indexed_conflict_type : run (graph [.eval (.atom (.lit (.int 1))) (.indexMut 0 x 1),
    .perform (.inspect (.copyInt (.Owner (fieldPlace .Fst)))) 2, ret]) never pairStore =
    some .wrong := indexed_conflict
theorem two_disjoint_type : run (chain [.watchMut 0 (fieldPlace .Fst) [],
    .watchMut 1 (fieldPlace .Snd) [], set9, .lastMut 0, .setMut 1 (.int 8), .lastMut 1])
    never pairStore = some (.done (.int 7) [occupied (.record (.int 9) (.int 8))] []) := two_disjoint
theorem duplicate_key_type : run (chain [.watchMut 0 (fieldPlace .Fst) [],
    .watchMut 0 (fieldPlace .Snd) []]) never pairStore = some .wrong := duplicate_key

theorem competing_type : ∀ post, ¬ certified (chain [acquire, watch]) post 0 full := competing
theorem premature_type : ∀ post, ¬ certified (chain [acquire, .lastMut 0, set9]) post 0 full := premature
theorem delayed_type : ∀ post, ¬ certified (graph [.openRegion .block 1, .perform acquire 2,
    .defer [set9] 3, .perform (.lastMut 0) 4, ret]) post 0 full := delayed

theorem reuse_eq (release : Bool) : reuse release = Program.mk [(view, 6)]
    ([.perform acquire 1, .perform set9 2, .readMut 0 (.ignore 3),
      if release then .perform (.lastMut 0) 4 else .eval (.call 0 [lend]) (.bindView 5),
      .eval (.call 0 [lend]) (.bindView 5), .eval (.atom (.copyInt via)) .give,
      .returnView 0 []] : List Node).get? (fun _ => none) := rfl

theorem still_exclusive_type : ∀ post, ¬ certified (reuse false) post 0 full := still_exclusive
theorem reused_type : run (reuse true) never initial =
    some (.done (.int 9) [occupied (.int 9)] []) := reused
theorem reuse_checks_type : certified (reuse true) intResult 0 full := reuse_checks

theorem private_exclusion_type : ∀ (f : Activation) n c a extra i p via w rest (other : Live.Writer),
    Live.extract n f.namesOf.writers = some (w, rest) → privateAccess f n = some (c, a) →
    other ∈ rest → authorize f.layoutOf (protect c extra) i a = some (p, via) →
    overlaps p (Core1.localPlace f.layoutOf other.root) = false := private_exclusion

theorem indexed_checks_type : certified indexed (fun v F => v = .int 7 ∧ F = pairFacts) 0 pairFacts :=
  indexed_checks

end Core0.ExclusiveLast.Contracts

namespace Core0.ExclusiveLastAssumptions
open ExclusiveLast

def audited := PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk
  (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk Selection.selectionFor
  extract_exact) owner_excluded) private_exclusion) indexed_checks) writes_selected)
  indexed_conflict) two_disjoint) duplicate_key) competing) premature) delayed) still_exclusive)
  reused) reuse_checks

end Core0.ExclusiveLastAssumptions

namespace Core0.ExclusiveLast.Contracts

theorem audited_eq : ExclusiveLastAssumptions.audited =
    PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk
      (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk Selection.selectionFor extract_exact)
      owner_excluded) private_exclusion) indexed_checks) writes_selected) indexed_conflict)
      two_disjoint) duplicate_key) competing) premature) delayed) still_exclusive) reused) reuse_checks := rfl

end Core0.ExclusiveLast.Contracts
