import Pilot.BackfillGraphClosureStable

set_option autoImplicit false
namespace Core0.GraphClosure.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphForward GraphNested GraphScope GraphRegion GraphView GraphJobs GraphNames GraphIndex GraphPrivate
open Core1 (Grant)
open Core2 (Definition Scope inputsOk protect)
open Modular (Spec Pred obligation route)

variable (g : Program) (d : Definition) (rows : List Row8) (P : Facts) (c : Scope)
variable (gs : List (Option Grant)) (st : List Saved) (give : Kont) (post : Spec) (exit : Pred)
local notation "FR" => framec d P c gs
local notation "Base" => frame8 d P c gs
local notation "Inv" => inv9 g d rows P c gs st give
local notation "Rel" => nrel d (I5 d P) (C5 c gs)
local notation "Out" => rscope (I5 d P) (C5 c gs)

theorem mono_type : ∀ (g : Program) (D : Modular.Domain) (post : Spec) (exit : Pred) (A B : Pred) (op : Effects.Effect Control) F,
    (∀ k H, A k H → B k H) → obligation g D post exit A op F → obligation g D post exit B op F :=
  @obligation_mono

theorem parts_type : ∀ (f : Activation) (st : List Saved) (caps : loans) (b : Option Captures.Body) us q,
    closureStep f st caps b us q =
      let (ok,ts,body) := clo_parts caps b
      match ok, usesOf body us with
      | true, some js => .next ⟨f,st,.capture caps.reverse (.validate ts (.jobs js [] (.restore f.current q)))⟩
      | _, _ => .bad := by
  intro f st caps b us q
  cases b <;> exact closure_parts f st caps _ us q

theorem frame_type (ls cs ns) : FR ls cs ns =
    ⟨I5 d P,Out (cs ++ ls.map Prod.fst),GraphJobs.attach
      (rregions (I5 d P) (C5 c gs) (ls.map Prod.fst)) (ls.map Prod.snd),ns⟩ := rfl

theorem VN9_type : ∀ nm ns, Rel nm ns → ∀ y ∈ nl nm, valid d y = true := VN9 d P c gs

theorem effc_type : ∀ ls cs nm ns, Rel nm ns → effective (FR ls cs ns) =
    protect (Out (cs ++ ls.map Prod.fst)) (realL (I5 d P) (C5 c gs) (nl nm)) := effc d P c gs

theorem rest_type : ∀ (ls : List LJ) cs q G nm ns, Rel nm ns → present8 rows q G ls nm = true →
    obligation g disj post exit Inv (decode g ⟨FR ls cs ns,st,.restore (Out (ls.map Prod.fst)) q⟩) (P ++ G) :=
  ob_rest g d rows P c gs st give post exit

theorem jobs_type : inputsOk P c d gs → disjointGrants gs →
    ∀ (ls : List LJ) (cs : List Level) js q G nm ns,
    wfl d (cs ++ ls.map Prod.fst) → wfl d (ls.map Prod.fst) → Rel nm ns →
    cj9 d (cs ++ ls.map Prod.fst) (nl nm) G js (fun H => present8 rows q H ls nm) = true →
    obligation g disj post exit Inv (decode g ⟨FR ls cs ns,st,
      .jobs js [] (.restore (Out (ls.map Prod.fst)) q)⟩) (P ++ G) :=
  ob_jobsc g d rows P c gs st give post exit

theorem inst_type : inputsOk P c d gs → disjointGrants gs →
    ∀ (ls : List LJ) (cs : List Level) a v js q G nm ns,
    wfl d (cs ++ ls.map Prod.fst) → wfl d (ls.map Prod.fst) → Rel nm ns →
    (match top_write d (cs ++ ls.map Prod.fst) (nl nm) G a (shape v) with
     | some H => cj9 d (cs ++ ls.map Prod.fst) (nl nm) H js (fun F => present8 rows q F ls nm)
     | none => false) = true →
    obligation g disj post exit Inv (decode g ⟨FR ls cs ns,st,
      .install a v [] (.jobs js [] (.restore (Out (ls.map Prod.fst)) q))⟩) (P ++ G) :=
  ob_inst g d rows P c gs st give post exit

theorem val_type : inputsOk P c d gs → disjointGrants gs →
    ∀ (ls : List LJ) (cs : List Level) ts js q G nm ns,
    wfl d (cs ++ ls.map Prod.fst) → wfl d (ls.map Prod.fst) → Rel nm ns →
    val9 d (cs ++ ls.map Prod.fst) (nl nm) G ts (fun H =>
      cj9 d (cs ++ ls.map Prod.fst) (nl nm) H js (fun F => present8 rows q F ls nm)) = true →
    obligation g disj post exit Inv (decode g ⟨FR ls cs ns,st,
      .validate ts (.jobs js [] (.restore (Out (ls.map Prod.fst)) q))⟩) (P ++ G) :=
  ob_val g d rows P c gs st give post exit

theorem cap_type : inputsOk P c d gs → disjointGrants gs →
    ∀ (ls : List LJ) (cs : List Level) xs ts js q G nm ns,
    wfl d (cs ++ ls.map Prod.fst) → wfl d (ls.map Prod.fst) → Rel nm ns →
    caps9 d cs (ls.map Prod.fst) (nl nm) G xs (fun ds =>
      val9 d (ds ++ ls.map Prod.fst) (nl nm) G ts (fun H =>
        cj9 d (ds ++ ls.map Prod.fst) (nl nm) H js (fun F => present8 rows q F ls nm))) = true →
    obligation g disj post exit Inv (decode g ⟨FR ls cs ns,st,
      .capture xs (.validate ts (.jobs js [] (.restore (Out (ls.map Prod.fst)) q)))⟩) (P ++ G) :=
  ob_cap g d rows P c gs st give post exit

theorem clo_type : ∀ pc G (ls : List LJ) nm ns caps b us q,
    wfl d (ls.map Prod.fst) → Rel nm ns → g.code pc = some (.withClosure caps b us q) →
    clo_ok d rows ls nm G caps b us q = true →
    obligation g disj post exit Inv (decode g ⟨Base ls [] ns,st,.atPc pc⟩) (P ++ G) :=
  ob_clo g d rows P c gs st give post exit

theorem stable_type : inputsOk P c d gs → disjointGrants gs →
    rows.all (node9_ok g d rows give) = true →
    (∀ v G X ns, give (shape v) G = true → Effects.checks post
      (route g disj exit X (returnStep (Base [] [] ns) st (.ret v)) (P ++ G))
      (returnStep (Base [] [] ns) st (.ret v)) (P ++ G)) →
    (∀ n fs (G : Facts) X ns, viewOk d n fs = true → Effects.checks post
      (route g disj exit X (returnStep (Base [] [] ns) st (.viewResult n fs)) (P ++ G))
      (returnStep (Base [] [] ns) st (.viewResult n fs)) (P ++ G)) →
    (∀ ls ns n fs, viewOk d n fs = true → ∃ locks,
      nodeStep (Base ls [] ns) st (.returnView n fs) =
        .next ⟨Base ls [] ns,st,.unwind (.viewResult n fs) locks⟩) →
    ∀ k F, Inv k F → obligation g disj post exit Inv (decode g k) F :=
  frame9_stable g d rows P c gs st give post exit

theorem inv_e8 : ∀ k F, inv8 g d rows P c gs st give k F → Inv k F := inv9.e8

theorem inv_cap : ∀ (ls : List LJ) (cs : List Level) xs ts js q G nm ns,
    wfl d (cs ++ ls.map Prod.fst) → wfl d (ls.map Prod.fst) → Rel nm ns →
    caps9 d cs (ls.map Prod.fst) (nl nm) G xs (fun ds =>
      val9 d (ds ++ ls.map Prod.fst) (nl nm) G ts (fun H =>
        cj9 d (ds ++ ls.map Prod.fst) (nl nm) H js (fun F => present8 rows q F ls nm))) = true →
    Inv ⟨FR ls cs ns,st,
      .capture xs (.validate ts (.jobs js [] (.restore (Out (ls.map Prod.fst)) q)))⟩ (P ++ G) := inv9.cap

theorem inv_val : ∀ (ls : List LJ) (cs : List Level) ts js q G nm ns,
    wfl d (cs ++ ls.map Prod.fst) → wfl d (ls.map Prod.fst) → Rel nm ns →
    val9 d (cs ++ ls.map Prod.fst) (nl nm) G ts (fun H =>
      cj9 d (cs ++ ls.map Prod.fst) (nl nm) H js (fun F => present8 rows q F ls nm)) = true →
    Inv ⟨FR ls cs ns,st,
      .validate ts (.jobs js [] (.restore (Out (ls.map Prod.fst)) q))⟩ (P ++ G) := inv9.val

theorem inv_jobs : ∀ (ls : List LJ) (cs : List Level) js q G nm ns,
    wfl d (cs ++ ls.map Prod.fst) → wfl d (ls.map Prod.fst) → Rel nm ns →
    cj9 d (cs ++ ls.map Prod.fst) (nl nm) G js (fun H => present8 rows q H ls nm) = true →
    Inv ⟨FR ls cs ns,st,
      .jobs js [] (.restore (Out (ls.map Prod.fst)) q)⟩ (P ++ G) := inv9.jobs

theorem inv_inst : ∀ (ls : List LJ) (cs : List Level) a v js q G nm ns,
    wfl d (cs ++ ls.map Prod.fst) → wfl d (ls.map Prod.fst) → Rel nm ns →
    (match top_write d (cs ++ ls.map Prod.fst) (nl nm) G a (shape v) with
     | some H => cj9 d (cs ++ ls.map Prod.fst) (nl nm) H js (fun F => present8 rows q F ls nm)
     | none => false) = true →
    Inv ⟨FR ls cs ns,st,
      .install a v [] (.jobs js [] (.restore (Out (ls.map Prod.fst)) q))⟩ (P ++ G) := inv9.inst

theorem inv_rest : ∀ (ls : List LJ) cs q G nm ns, Rel nm ns → present8 rows q G ls nm = true →
    Inv ⟨FR ls cs ns,st,.restore (Out (ls.map Prod.fst)) q⟩ (P ++ G) := inv9.rest

end Core0.GraphClosure.Contracts
