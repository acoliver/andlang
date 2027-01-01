import Pilot.BackfillLastCasesGraphs
import Pilot.BackfillCallCasesProofs

set_option autoImplicit false

namespace Core0.LastCases
open Pilot.Memory Pilot.Ownership CallGraph CallCases
open Core2 (protect)

-- Give saves 7 before the deferred assignment. Both the watched anchor and
-- the selected path must be ready, and the copy must type for any result.
theorem lastUseChecks : certified lastUse restored 0 full := by
  apply finiteEntry _ _ _ _ 32
  refine ⟨⟨.int true, rfl, rfl⟩, ⟨.int true, rfl, rfl⟩, ?_⟩
  refine ⟨[], full, intTy, full, rfl, rfl, ⟨rfl, .copy (p := x) (via := []) rfl rfl⟩, ?_⟩
  intro _ _ _
  refine ⟨[], full, intTy, full, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  intro v _ hv
  change v = .int 7 at hv
  refine ⟨[], full, intTy, full, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  intro w _ hw
  change w = .int 0 at hw
  subst w
  exact ⟨[], full, full, rfl, rfl, ⟨⟨x, [], rfl⟩,
    .owner (p := x) (via := []) (old := .int true) rfl rfl rfl rfl⟩, hv, rfl⟩

theorem cleanupChangesSlot : run lastUse never initial =
    some (.done (.int 7) [occupied (.int 0)] []) := rfl

theorem forgedLast (post : Value → Facts → Prop) : ¬ certified lies post 0 full :=
  noCertificate _ post rfl

theorem stillLive (post : Value → Facts → Prop) : ¬ certified noEnd post 0 full :=
  noCertificate _ post rfl

theorem reassignmentBad (post : Value → Facts → Prop) :
    ¬ certified (chain (reassigned ++ [clear, .touch 1])) post 0 full :=
  noCertificate _ post rfl

theorem overwrittenSlot :
    certified (chain (reassigned ++ [.touch 1, .last 1, clear])) restored 0 full := by
  apply finiteEntry _ _ _ _ 40
  refine ⟨⟨.int true, rfl, rfl⟩, ⟨.int true, rfl, rfl⟩, ?_⟩
  refine ⟨[], full, intTy, full, rfl, rfl, ⟨rfl, .copy (p := x) (via := []) rfl rfl⟩, ?_⟩
  intro _ _ _
  refine ⟨[], full, intTy, full, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  intro v _ hv
  change v = .int 0 at hv
  subst v
  refine ⟨[], full, full, rfl, rfl, ⟨⟨x, [], rfl⟩,
    .owner (p := x) (via := []) (old := .int true) rfl rfl rfl rfl⟩, ?_⟩
  refine ⟨[], full, intTy, full, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  intro w _ hw
  exact ⟨hw, rfl⟩

theorem oneArmBad (post : Value → Facts → Prop) : ¬ certified join post 0 full :=
  noCertificate _ post rfl

theorem savedFallBad (post : Value → Facts → Prop) : ¬ certified (saved false) post 0 full :=
  noCertificate _ post rfl

theorem savedBreakBad (post : Value → Facts → Prop) : ¬ certified (saved true) post 0 full :=
  noCertificate _ post rfl

theorem cannotDelegateWriter (post : Value → Facts → Prop) : ¬ certified crossCall post 0 full :=
  noCertificate _ post rfl

theorem pairBad (jobs : List Job) (post : Value → Facts → Prop)
    (bad : run (chain jobs) never pairStore = some .wrong) :
    ¬ certified (chain jobs) post 0 pairFacts := by
  intro cert
  have matched : Matches pairFacts pairStore :=
    All₂.cons (.record (.int (fun _ => ⟨3, rfl⟩)) (.int (fun _ => ⟨4, rfl⟩))) .nil
  exact graphSafety _ post 0 pairFacts cert never 80 pairStore .wrong matched bad

theorem discriminant (post : Value → Facts → Prop) :
    ¬ certified (chain [.watch 0 x [.Fst], replacePair, .touch 0]) post 0 pairFacts :=
  pairBad _ post rfl

theorem indexedSibling (post : Value → Facts → Prop) :
    ¬ certified (chain [.watch 0 x [.Fst], changeOther, .touch 0]) post 0 pairFacts :=
  pairBad _ post rfl

theorem fieldSibling : run (chain [.watch 0 (fieldPlace .Fst) [], changeOther, .touch 0])
    never pairStore = some (.done (.int 7) [occupied (.record (.int 3) (.int 9))] []) := rfl

-- The live locks sit between extra protections and the writer and ambient locks.
theorem pendingWrite (f : Activation) (extra : loans) (p : place)
    (h : clear_of .Change p (protect (effective f) extra).pending = true) :
    Origins.transfer f.namesOf.active (.write p) = some f.namesOf.active := by
  apply (Live.maskExact _ _).mp
  simp only [effective, guarded, guarding, protect, clear_of, List.all_eq_true] at h ⊢
  intro lock mem
  apply h lock
  rw [List.mem_append, List.mem_append]
  exact .inr (.inl mem)

theorem writeProjects (f : Activation) (extra : loans) (a : access) (p : place) (via : List Nat)
    (h : Core2.authorize f.layoutOf (protect (effective f) extra) .Change a = some (p, via)) :
    Origins.transfer f.namesOf.active (.write p) = some f.namesOf.active :=
  pendingWrite f extra p (Core2.authorizeParts h).2

theorem moveProjects (f : Activation) (extra : loans) (p : place)
    (h : Core2.atomAllowed f.layoutOf (protect (effective f) extra) (.move p) = true) :
    Origins.transfer f.namesOf.active (.write (Core1.localPlace f.layoutOf p)) =
      some f.namesOf.active :=
  pendingWrite f extra _ h

theorem readProjects (f : Activation) (n : Nat) (e : Expr) (h : named f n = some e) :
    Origins.transfer f.namesOf.active (.use n) = some f.namesOf.active := by
  unfold named Live.selected at h
  cases hk : Origins.lookup n f.namesOf.active with
  | none => rw [hk] at h; cases h
  | some => simp only [Origins.transfer, hk]; rfl

theorem ownedExitChecks : certified ownedExit restored 0 full := by
  apply finiteEntry _ _ _ _ 40
  refine ⟨⟨.int true, rfl, rfl⟩, ⟨.int true, rfl, rfl⟩, ?_⟩
  refine ⟨[], full, intTy, full, rfl, rfl, ⟨rfl, .copy (p := x) (via := []) rfl rfl⟩, ?_⟩
  intro _ _ _
  refine ⟨[], full, intTy, full, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  intro v _ hv
  change v = .int 0 at hv
  subst v
  refine ⟨[], full, full, rfl, rfl, ⟨⟨x, [], rfl⟩,
    .owner (p := x) (via := []) (old := .int true) rfl rfl rfl rfl⟩, ?_⟩
  refine ⟨[], full, intTy, full, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  intro w _ hw
  exact ⟨hw, rfl⟩

end Core0.LastCases
