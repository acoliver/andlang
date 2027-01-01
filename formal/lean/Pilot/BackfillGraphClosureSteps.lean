import Pilot.BackfillGraphClosure
import Pilot.BackfillGraphClosureFrame

set_option autoImplicit false
namespace Core0.GraphClosure
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphForward GraphNested GraphScope GraphRegion GraphView GraphJobs GraphNames GraphIndex GraphPrivate
open Core1 (Grant)
open Core2 (Definition Scope protect authorize inputsOk)
open Modular (Spec Pred obligation route stable)

variable (g : Program) (d0 : Definition) (rows : List Row8)
variable (P : Facts) (c : Scope) (gs0 : List (Option Grant)) (stack : List Saved)
variable (give : Kont) (post : Spec) (exit : Pred)
local notation "OB" => Stable9.OB g d0 rows P c gs0 stack give post exit
local notation "FC" => Stable9.FC d0 P c gs0
local notation "OUT" => Stable9.OUT d0 P c gs0
local notation "IL" => Stable9.I d0 P
local notation "CS" => Stable9.C c gs0

theorem VN9 (nm ns) (r : nrel d0 IL CS nm ns) : ∀ y ∈ nl nm, valid d0 y = true :=
  nrel_valid d0 IL CS nm ns r

theorem effc (ls cs nm ns) (r : nrel d0 IL CS nm ns) :
    effective (FC ls cs ns) = protect (rscope IL CS (cs ++ ls.map Prod.fst)) (realL IL CS (nl nm)) :=
  effective_rel d0 IL CS _ _ nm ns r

theorem ob_rest (ls cs q G nm ns) (r : nrel d0 IL CS nm ns) (row : present8 rows q G ls nm = true) :
    OB ⟨FC ls cs ns,stack,.restore (OUT ls) q⟩ (P ++ G) := by
  exact inv9.e8 _ _ (inv8.atPc q G ls nm ns (present8In _ _ _ _ _ row) r)

theorem ob_jobsc (inputs : inputsOk P c d0 gs0) (dis : disjointGrants gs0)
    (ls : List LJ) (cs js q G nm ns) (w : wfl d0 (cs ++ ls.map Prod.fst))
    (w0 : wfl d0 (ls.map Prod.fst)) (r : nrel d0 IL CS nm ns)
    (ok : cj9 d0 (cs ++ ls.map Prod.fst) (nl nm) G js (fun H => present8 rows q H ls nm) = true) :
    OB ⟨FC ls cs ns,stack,.jobs js [] (.restore (OUT ls) q)⟩ (P ++ G) := by
  unfold Stable9.OB obligation
  cases js with
  | nil => exact inv9.rest ls cs q G nm ns r ok
  | cons j rest =>
    rw [dec_job]
    have vn := VN9 d0 P c gs0 nm ns r
    cases j <;> simp only [cj9] at ok <;> try contradiction
    · split at ok <;> try contradiction
      rename_i t H read
      simp only [protect_nil,effc d0 P c gs0 ls cs nm ns r]
      exact ⟨P,G,t,H,rfl,rfl,top_atom_sound P c d0 gs0 inputs dis _ _ G _ t H w vn read,
        fun _ _ _ => inv9.jobs ls cs rest q H nm ns w w0 r ok⟩
    · split at ok <;> try contradiction
      rename_i t H read
      simp only [protect_nil,effc d0 P c gs0 ls cs nm ns r]
      refine ⟨P,G,t,H,rfl,rfl,top_atom_sound P c d0 gs0 inputs dis _ _ G _ t H w vn read,?_⟩
      intro v sh _
      exact inv9.inst ls cs _ v rest q H nm ns w w0 r (by unfold install9; rw [sh]; exact ok)

theorem ob_inst (inputs : inputsOk P c d0 gs0) (dis : disjointGrants gs0)
    (ls : List LJ) (cs a v js q G nm ns) (w : wfl d0 (cs ++ ls.map Prod.fst))
    (w0 : wfl d0 (ls.map Prod.fst)) (r : nrel d0 IL CS nm ns)
    (ok : (match top_write d0 (cs ++ ls.map Prod.fst) (nl nm) G a (shape v) with
      | some H => cj9 d0 (cs ++ ls.map Prod.fst) (nl nm) H js (fun H' => present8 rows q H' ls nm)
      | none => false) = true) :
    OB ⟨FC ls cs ns,stack,.install a v [] (.jobs js [] (.restore (OUT ls) q))⟩ (P ++ G) := by
  unfold Stable9.OB obligation
  simp only [decode,protect_nil,effc d0 P c gs0 ls cs nm ns r]
  split at ok <;> try contradiction
  rename_i H wr
  exact ⟨P,G,H,rfl,rfl,top_write_sound P c d0 gs0 inputs dis _ _ G a (shape v) H w
    (VN9 d0 P c gs0 nm ns r) wr, inv9.jobs ls cs js q H nm ns w w0 r ok⟩

theorem ob_val (inputs : inputsOk P c d0 gs0) (dis : disjointGrants gs0)
    (ls : List LJ) (cs tests js q G nm ns) (w : wfl d0 (cs ++ ls.map Prod.fst))
    (w0 : wfl d0 (ls.map Prod.fst)) (r : nrel d0 IL CS nm ns)
    (ok : val9 d0 (cs ++ ls.map Prod.fst) (nl nm) G tests (fun H =>
      cj9 d0 (cs ++ ls.map Prod.fst) (nl nm) H js (fun H' => present8 rows q H' ls nm)) = true) :
    OB ⟨FC ls cs ns,stack,.validate tests (.jobs js [] (.restore (OUT ls) q))⟩ (P ++ G) := by
  unfold Stable9.OB obligation
  cases tests with
  | nil => exact inv9.jobs ls cs js q G nm ns w w0 r ok
  | cons pair rest =>
    obtain ⟨a,mutb⟩ := pair
    rw [val9,Bool.and_eq_true] at ok
    obtain ⟨mutok,ok⟩ := ok
    split at ok <;> try contradiction
    rename_i t H read
    have vn := VN9 d0 P c gs0 nm ns r
    have ty := top_atom_sound P c d0 gs0 inputs dis _ _ G _ t H w vn read
    have auth : ∃ x, authorize (FC ls cs ns).layoutOf
        (protect (rscope IL CS (cs ++ ls.map Prod.fst)) (realL IL CS (nl nm)))
        (if mutb then .Change else .Read) a = some x := by
      cases mutb with
      | true =>
        simp only [if_true] at mutok
        split at mutok <;> try contradiction
        rename_i s ch au
        obtain ⟨real,v,_⟩ := sauthSound P c d0 gs0 inputs dis _ .Exclusive a s ch w au
        exact ⟨_,authorizeProtect _ _ _ _ _ _ _ real
          (nclear_sound P c d0 gs0 inputs dis .Exclusive s _ v vn mutok)⟩
      | false =>
        have allowed := ty.1
        simp only [Core2.atomAllowed,Core2.copyAllowed] at allowed
        split at allowed <;> try contradiction
        exact ⟨_,by assumption⟩
    obtain ⟨x,au⟩ := auth
    simp only [decode,effc d0 P c gs0 ls cs nm ns r,au]
    exact ⟨P,G,t,H,rfl,rfl,ty,fun _ _ _ => inv9.val ls cs rest js q H nm ns w w0 r ok⟩

theorem ob_cap (inputs : inputsOk P c d0 gs0) (dis : disjointGrants gs0)
    (ls : List LJ) (cs rest tests js q G nm ns) (w : wfl d0 (cs ++ ls.map Prod.fst))
    (w0 : wfl d0 (ls.map Prod.fst)) (r : nrel d0 IL CS nm ns)
    (ok : caps9 d0 cs (ls.map Prod.fst) (nl nm) G rest (fun ds =>
      val9 d0 (ds ++ ls.map Prod.fst) (nl nm) G tests (fun H =>
        cj9 d0 (ds ++ ls.map Prod.fst) (nl nm) H js (fun H' => present8 rows q H' ls nm))) = true) :
    OB ⟨FC ls cs ns,stack,.capture rest (.validate tests (.jobs js [] (.restore (OUT ls) q)))⟩ (P ++ G) := by
  unfold Stable9.OB obligation
  cases rest with
  | nil => exact inv9.val ls cs tests js q G nm ns w w0 r ok
  | cons pair tail =>
    obtain ⟨m,p⟩ := pair
    rw [caps9] at ok
    split at ok <;> try contradiction
    rename_i s ch au
    simp only [Bool.and_eq_true] at ok
    obtain ⟨⟨nc,rd⟩,ok⟩ := ok
    have eq := sauthOwner _ _ _ _ _ _ au
    subst s
    obtain ⟨real,v,same⟩ := sauthSound P c d0 gs0 inputs dis _ m _ _ ch w au
    have auth : authorize (FC ls cs ns).layoutOf
        (protect (rscope IL CS (cs ++ ls.map Prod.fst)) (realL IL CS (nl nm)))
        (borrow_intent m) (.Owner p) = some (rplace IL CS (.loc p),rviaChain CS ch) :=
      authorizeProtect _ _ _ _ _ _ _ real
        (nclear_sound P c d0 gs0 inputs dis m _ _ v (VN9 d0 P c gs0 nm ns r) nc)
    simp only [decode,effc d0 P c gs0 ls cs nm ns r,auth]
    refine ⟨srcReadySound P c d0 gs0 inputs G m _ v rd,
      inv9.cap ls (.lChild m (.loc p) ch [(m,.loc p)] :: cs) tail tests js q G nm ns ?_ w0 r ok⟩
    exact ⟨v,by simpa using v,same,w⟩

theorem ob_clo (pc G) (ls : List LJ) (nm ns caps b us q) (w : wfl d0 (ls.map Prod.fst))
    (r : nrel d0 IL CS nm ns) (code : g.code pc = some (.withClosure caps b us q))
    (ok : clo_ok d0 rows ls nm G caps b us q = true) :
    OB ⟨frame8 d0 P c gs0 ls [] ns,stack,.atPc pc⟩ (P ++ G) := by
  unfold Stable9.OB obligation
  simp only [decode,code,dispatchNode,nodeStep,Contracts.closure_parts]
  unfold clo_ok clo_parts at ok
  cases b <;> simp only [Bool.and_eq_true] at ok <;> obtain ⟨good,ok⟩ := ok <;>
    split at ok <;> try contradiction
  all_goals
    rename_i js jobs
    simp only [good,jobs]
    exact inv9.cap ls [] caps.reverse _ js q G nm ns w w r ok

end Core0.GraphClosure
