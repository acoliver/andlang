import Pilot.BackfillGraphPrivateStable

set_option autoImplicit false
namespace Core0.GraphPrivate.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphForward GraphNested GraphScope GraphRegion GraphView GraphJobs GraphNames GraphIndex
open Core1 (Grant paramFact)
open Core2 (Definition Scope Argument inputsOk)
open Modular (Spec Pred obligation route stable)

variable (g : Program) (d0 : Definition) (rows : List Row8)
variable (P : Facts) (c : Scope) (gs0 : List (Option Grant)) (stack : List Saved)
variable (give : Kont) (post : Spec) (exit : Pred)
local notation "IL" => I5 d0 P
local notation "CS" => C5 c gs0
local notation "FR" => frame8 d0 P c gs0
local notation "J" => inv8 g d0 rows P c gs0 stack give

theorem ob_jobs8_type : inputsOk P c d0 gs0 → disjointGrants gs0 →
    ∀ (ls : List LJ) (js : List Job) (locks : loans) (after : Phase) (free : Bool)
      (K : snm → Facts → Bool) (G : Facts) (nm : snm) (ns : Live.Names),
    wfl d0 (ls.map Prod.fst) → nrel d0 IL CS nm ns → aft8 g d0 rows give ls locks after free K →
    jobs8 d0 (ls.map Prod.fst) free js nm G K = true →
    obligation g disj post exit J (decode g ⟨FR ls [] ns,stack,.jobs js locks after⟩) (P ++ G) :=
  ob_jobs8 g d0 rows P c gs0 stack give post exit

theorem ob_gather8_type : inputsOk P c d0 gs0 → disjointGrants gs0 →
    ∀ (ls : List LJ) (Ss : Layers) (k : Sink) (K : Kont) (d : Definition) (entry : Nat) (tr : Ty)
      (L : List (mode × Source)) (gsym : List (Option Plan)) (done ps : Core1.Formals)
      (args : List Argument) (slots : Store) (G : Facts) (nm : snm) (ns : Live.Names),
    wfl d0 (ls.map Prod.fst) → nrel d0 IL CS nm ns → ctx8 g d0 rows P c gs0 give ls nm Ss k K →
    VS d0 Ss → (d,entry) ∈ g.functions → d.returns = .owned tr → done ++ ps = d.parameters →
    Matches (done.map paramFact) slots → (∀ y ∈ L, valid d0 y = true) →
    disjointGrants (realG3 IL CS gsym) → (∀ x, some x ∈ gsym → entryOk d0 (ls.map Prod.fst) x) →
    args5 (fun H e cont => eval5 g d0 (ls.map Prod.fst) (L :: (Ss ++ [nl nm])) H e cont)
      d0 (ls.map Prod.fst) (L :: (Ss ++ [nl nm])) ps args G
      (finK5 d0 (ls.map Prod.fst) (Ss ++ [nl nm]) d gsym tr K) = true →
    obligation g disj post exit J (decode g ⟨FR ls (L :: Ss) ns,stack,
      .gather d entry ps args slots (realG3 IL CS gsym) (cur IL CS (ls.map Prod.fst) Ss) k⟩) (P ++ G) :=
  ob_gather8 g d0 rows P c gs0 stack give post exit

theorem ob_gatherV8_type : inputsOk P c d0 gs0 → disjointGrants gs0 →
    ∀ (ls : List LJ) (d : Definition) (entry : Nat) (m : mode) (tv : Ty) (o : Core1.Origins)
      (L : List (mode × Source)) (gsym : List (Option Plan)) (done ps : Core1.Formals)
      (args : List Argument) (slots : Store) (q : Nat) (G : Facts) (nm : snm) (ns : Live.Names),
    wfl d0 (ls.map Prod.fst) → nrel d0 IL CS nm ns → (d,entry) ∈ g.functions →
    d.returns = .view m tv o → validOriginB d.parameters d.returns = true →
    done ++ ps = d.parameters → Matches (done.map paramFact) slots → (∀ y ∈ L, valid d0 y = true) →
    disjointGrants (realG3 IL CS gsym) → (∀ x, some x ∈ gsym → entryOk d0 (ls.map Prod.fst) x) →
    args5 (fun H e cont => eval5 g d0 (ls.map Prod.fst) [L,nl nm] H e cont)
      d0 (ls.map Prod.fst) [L,nl nm] ps args G (finV8 d0 rows ls nm d gsym q) = true →
    obligation g disj post exit J (decode g ⟨FR ls [L] ns,stack,
      .gather d entry ps args slots (realG3 IL CS gsym) (cur IL CS (ls.map Prod.fst) []) (.bindView q)⟩) (P ++ G) :=
  ob_gatherV8 g d0 rows P c gs0 stack give post exit

theorem ob_at8_type : inputsOk P c d0 gs0 → disjointGrants gs0 →
    (∀ ls ns n fs, viewOk d0 n fs = true → ∃ L, nodeStep (FR ls [] ns) stack (.returnView n fs) =
      .next ⟨FR ls [] ns,stack,.unwind (.viewResult n fs) L⟩) →
    ∀ (pc : Nat) (G : Facts) (ls : List LJ) (nm : snm) (ns : Live.Names),
    node8Ok g d0 rows give (((pc,G),ls),nm) = true → nrel d0 IL CS nm ns →
    obligation g disj post exit J (decode g ⟨FR ls [] ns,stack,.atPc pc⟩) (P ++ G) :=
  ob_at8 g d0 rows P c gs0 stack give post exit

theorem frame8_stable_type : inputsOk P c d0 gs0 → disjointGrants gs0 →
    rows.all (node8Ok g d0 rows give) = true →
    (∀ v G X ns, give (shape v) G = true → Effects.checks post
      (route g disj exit X (returnStep (FR [] [] ns) stack (.ret v)) (P ++ G))
      (returnStep (FR [] [] ns) stack (.ret v)) (P ++ G)) →
    (∀ n fs (G : Facts) X ns, viewOk d0 n fs = true → Effects.checks post
      (route g disj exit X (returnStep (FR [] [] ns) stack (.viewResult n fs)) (P ++ G))
      (returnStep (FR [] [] ns) stack (.viewResult n fs)) (P ++ G)) →
    (∀ ls ns n fs, viewOk d0 n fs = true → ∃ L, nodeStep (FR ls [] ns) stack (.returnView n fs) =
      .next ⟨FR ls [] ns,stack,.unwind (.viewResult n fs) L⟩) →
    stable g disj post exit J :=
  frame8_stable g d0 rows P c gs0 stack give post exit

end Core0.GraphPrivate.Contracts
