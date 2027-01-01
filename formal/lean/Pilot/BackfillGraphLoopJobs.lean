import Pilot.BackfillGraphLoopFrame
import Pilot.BackfillModular

set_option autoImplicit false

namespace Core0.GraphLoop
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphForward GraphScope GraphRegion GraphView GraphJobs GraphNested
open Core1 (Grant)
open Core2 (Definition Scope)
open Core0.Modular (Domain Spec Pred obligation)

namespace Stable7

abbrev J (g : Program) (d0 : Definition) (rows : List Row7) (P : Facts) (c : Scope)
    (gs0 : List (Option Grant)) (stack : List Saved) (give : Kont) :=
  Frame7.inv7 g d0 rows P c gs0 stack give
abbrev FR (d0 : Definition) (P : Facts) (c : Scope) (gs0 : List (Option Grant)) :=
  GraphJobs.frame7 d0 P c gs0
abbrev I (d0 : Definition) (P : Facts) := I5 d0 P
abbrev C (c : Scope) (gs0 : List (Option Grant)) := C5 c gs0
abbrev CU (d0 : Definition) (P : Facts) (c : Scope) (gs0 : List (Option Grant))
    (ls : List LJ) (Ss : Layers) := cur (I5 d0 P) (C5 c gs0) (ls.map Prod.fst) Ss
abbrev OB (g : Program) (d0 : Definition) (rows : List Row7) (P : Facts) (c : Scope)
    (gs0 : List (Option Grant)) (stack : List Saved) (give : Kont) (post : Spec) (exit : Pred)
    (k : Control) (F : Facts) :=
  obligation g disj post exit (J g d0 rows P c gs0 stack give) (CallGraph.decode g k) F

end Stable7

open Modular (route)
variable (g : Program) (d0 : Definition) (rows : List Row7) (P : Facts) (c : Scope)
  (gs0 : List (Option Grant)) (stack : List Saved) (give : Kont) (post : Spec) (exit : Pred)
local notation "Inside" => Frame7.inv7 g d0 rows P c gs0 stack give
local notation "Frame" => frame7 d0 P c gs0

theorem obInstall (inputs : Core2.inputsOk P c d0 gs0) (dis : disjointGrants gs0)
    (ls : List LJ) (a : access) (v : Value) (rest : List Job) (after : Phase)
    (K : Facts → Bool) (G : Facts) (w : wfl d0 (ls.map Prod.fst))
    (cont : Frame7.aft g d0 rows give ls [] after false K)
    (ok : (match symWrite3 d0 (ls.map Prod.fst) G a (shape v) with
      | some H => jobsOk d0 (ls.map Prod.fst) false rest H K
      | none => false) = true) :
    obligation g disj post exit Inside
      (decode g ⟨Frame ls [],stack,.install a v [] (.jobs rest [] after)⟩) (P ++ G) := by
  split at ok <;> try contradiction
  rename_i H wr
  rw [Steps.installStep g d0 P c gs0 stack ls a v (.jobs rest [] after)]
  simp only [Steps.frame,Steps.FR,eff7,obligation,route,Effects.checks]
  exact ⟨P,G,H,rfl,rfl,symWrite3Sound P c d0 gs0 inputs dis _ G a _ H w wr,
    Frame7.inv7.jobs ls rest [] after false K H w cont ok⟩

theorem obBreak (inputs : Core2.inputsOk P c d0 gs0) (dis : disjointGrants gs0)
    (r : List LJ) (a : access) (v : Value) (q : Nat) (G : Facts)
    (w : wfl d0 (r.map Prod.fst))
    (ok : (match symWrite3 d0 (r.map Prod.fst) G a (shape v) with
      | some H => present7 rows q H r
      | none => false) = true) :
    obligation g disj post exit Inside
      (decode g ⟨Frame r [],stack,.breaking a v q⟩) (P ++ G) := by
  split at ok <;> try contradiction
  rename_i H wr
  rw [Steps.breakingStep g d0 P c gs0 stack r a v q]
  simp only [Steps.frame,Steps.FR,eff7,obligation,route,Effects.checks]
  exact ⟨P,G,H,rfl,rfl,symWrite3Sound P c d0 gs0 inputs dis _ G a _ H w wr,
    Frame7.inv7.atPc q H r (present7In rows q H r ok)⟩

theorem obJobs (inputs : Core2.inputsOk P c d0 gs0) (dis : disjointGrants gs0)
    (ls : List LJ) (js : List Job) (locks : loans) (after : Phase) (free : Bool)
    (K : Facts → Bool) (G : Facts) (w : wfl d0 (ls.map Prod.fst))
    (cont : Frame7.aft g d0 rows give ls locks after free K)
    (ok : jobsOk d0 (ls.map Prod.fst) free js G K = true) :
    obligation g disj post exit Inside
      (decode g ⟨Frame ls [],stack,.jobs js locks after⟩) (P ++ G) := by
  cases js with
  | nil =>
    rw [Steps.jobsNil g d0 P c gs0 stack ls locks after]
    simp only [obligation,route,Effects.checks]
    cases cont with
    | unwind why _ lk => exact .unwind ls why _ G w lk ok
    | atPc q => exact .atPc q G ls (present7In _ _ _ _ ok)
  | cons a rest =>
    cases a <;> simp only [jobsOk] at ok <;> try contradiction
    case inspect e =>
      cases free <;> try contradiction
      have lk := aft_free g d0 rows give cont rfl
      subst locks
      simp only [Bool.false_eq_true, if_false] at ok
      split at ok <;> try contradiction
      rename_i t H read
      rw [Steps.jobsInspect g d0 P c gs0 stack ls e rest after]
      simp only [Steps.frame,Steps.FR,eff7,obligation,route,Effects.checks]
      exact ⟨P,G,t,H,rfl,rfl,symAtom3Sound P c d0 gs0 inputs dis _ G e t H w read,
        fun _ _ _ => Frame7.inv7.jobs ls rest [] after false K H w cont ok⟩
    case assign a e =>
      cases free <;> try contradiction
      have lk := aft_free g d0 rows give cont rfl
      subst locks
      simp only [Bool.false_eq_true, if_false] at ok
      split at ok <;> try contradiction
      rename_i t H read
      rw [Steps.jobsAssign g d0 P c gs0 stack ls a e rest after]
      simp only [Steps.frame,Steps.FR,eff7,obligation,route,Effects.checks]
      refine ⟨P,G,t,H,rfl,rfl,symAtom3Sound P c d0 gs0 inputs dis _ G e t H w read,?_⟩
      intro v sv _
      exact Frame7.inv7.install ls a v rest after K H w cont (by rw [sv]; exact ok)
    case retireLocal slot =>
      cases free <;> try contradiction
      have lk := aft_free g d0 rows give cont rfl
      subst locks
      cases auth : sauth d0 (ls.map Prod.fst) .Exclusive (.Owner (slot,[])) with
      | none => simp [auth] at ok
      | some pair =>
        obtain ⟨src,ch⟩ := pair
        cases cl : Effects.clearFacts G (slot,[]) with
        | none => simp [auth,cl] at ok
        | some H =>
          simp [auth,cl] at ok
          obtain ⟨via,real,clear⟩ := retireSound P c d0 gs0 inputs dis _ G slot src ch H w auth cl
          rw [Steps.jobsRetire g d0 P c gs0 stack ls slot rest after]
          change Core2.authorize (Frame ls []).layoutOf (effective (Frame ls [])) .Change
            (.Owner (slot,[])) = some (Core1.localPlace (I5 d0 P) (slot,[]), via) at real
          simp only [Steps.frame,Steps.FR,real,obligation,route,Effects.checks]
          exact ⟨P ++ H,clear,Frame7.inv7.jobs ls rest [] after false K H w cont ok⟩
    case raise => rw [Steps.jobsRaise g d0 P c gs0 stack ls rest locks after]; trivial
    case assert b =>
      rw [Steps.jobsAssert g d0 P c gs0 stack ls b rest locks after]
      cases b
      · trivial
      · exact Frame7.inv7.jobs ls rest locks after free K G w cont ok
    case hook n =>
      rw [Steps.jobsHook g d0 P c gs0 stack ls n rest locks after]
      exact Frame7.inv7.jobs ls rest locks after free K G w cont ok

theorem obUnwind
    (retH : ∀ v G X, give (shape v) G = true → Effects.checks post
      (route g disj exit X (returnStep (Frame [] []) stack (.ret v)) (P ++ G))
      (returnStep (Frame [] []) stack (.ret v)) (P ++ G))
    (viewH : ∀ n fs (G : Facts) X, viewOk d0 n fs = true → Effects.checks post
      (route g disj exit X (returnStep (Frame [] []) stack (.viewResult n fs)) (P ++ G))
      (returnStep (Frame [] []) stack (.viewResult n fs)) (P ++ G))
    (ls : List LJ) (why : Exit) (locks : loans) (G : Facts) (w : wfl d0 (ls.map Prod.fst))
    (lk : isView (symWhy why) = false → locks = [])
    (ok : unw g d0 rows give ls G (symWhy why) = true) :
    obligation g disj post exit Inside
      (decode g ⟨Frame ls [],stack,.unwind why locks⟩) (P ++ G) := by
  cases ls with
  | nil =>
    rw [Steps.unwindNone g d0 P c gs0 stack why locks lk]
    cases why <;> simp only [symWhy,unw] at ok <;> try contradiction
    · exact retH _ G Inside ok
    · exact viewH _ _ G Inside ok
  | cons pair r =>
    obtain ⟨l,js⟩ := pair
    cases js with
    | cons a rest =>
      rw [Steps.unwindJob g d0 P c gs0 stack l a rest r why locks]
      refine Frame7.inv7.jobs ((l,rest) :: r) [a] locks (.unwind why locks) (isView (symWhy why))
        (fun H => unw g d0 rows give ((l,rest) :: r) H (symWhy why)) G w (.unwind why locks lk) ?_
      rw [unw,jobsOkCons] at ok
      exact ok
    | nil =>
      rw [Steps.unwindPop g d0 P c gs0 stack l r why locks]
      have tail := Steps.wflTail d0 l (r.map Prod.fst) w
      rw [unw,jobsOk] at ok
      cases why <;> cases l <;> try (rename_i b; cases b)
      all_goals simp only [symWhy,bnd] at ok ⊢
      all_goals first
        | exact Frame7.inv7.atPc _ G r (present7In _ _ _ _ ok)
        | exact Frame7.inv7.unwind r _ locks G tail lk ok
        | split at ok <;> try contradiction
      rename_i a q found
      rw [found]
      exact Frame7.inv7.breaking r a _ q G tail ok

end Core0.GraphLoop
