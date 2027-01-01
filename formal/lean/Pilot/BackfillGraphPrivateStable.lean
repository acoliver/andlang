import Pilot.BackfillGraphPrivateJobs
import Pilot.BackfillGraphPrivateGather

set_option autoImplicit false
namespace Core0.GraphPrivate
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphForward GraphNested GraphScope GraphRegion GraphView GraphJobs GraphNames GraphIndex
open Core1 (Grant subplace)
open Core2 (Definition Scope protect authorize inputsOk)
open Modular (Spec Pred obligation route stable)

variable (g : Program) (d0 : Definition) (rows : List Row8)
variable (P : Facts) (c : Scope) (gs0 : List (Option Grant)) (stack : List Saved)
variable (give : Kont) (post : Spec) (exit : Pred)
local notation "OB" => Stable8.OB g d0 rows P c gs0 stack give post exit
local notation "FR" => Stable8.FR d0 P c gs0
local notation "IL" => Stable8.I d0 P
local notation "CS" => Stable8.C c gs0
local notation "J" => Stable8.J g d0 rows P c gs0 stack give

-- Only the current row is required here. The table-wide premise belongs to stability.
theorem ob_at8 (inputs : inputsOk P c d0 gs0) (dis : disjointGrants gs0)
    (lockH : ∀ ls ns n fs, viewOk d0 n fs = true → ∃ L,
      nodeStep (FR ls [] ns) stack (.returnView n fs) =
        .next ⟨FR ls [] ns,stack,.unwind (.viewResult n fs) L⟩)
    (pc : Nat) (G : Facts) (ls : List LJ) (nm : snm) (ns : Live.Names)
    (node : node8Ok g d0 rows give (((pc,G),ls),nm) = true) (r : nrel d0 IL CS nm ns) :
    OB ⟨FR ls [] ns,stack,.atPc pc⟩ (P ++ G) := by
  unfold Stable8.OB
  unfold obligation
  rw [node8Ok,Bool.and_eq_true] at node
  obtain ⟨wf,node⟩ := node
  have w := wflbSpec _ _ wf
  have vs : VS d0 [] := by simp [VS]
  split at node <;> try contradiction
  · rename_i e dst code
    simp only [decode,code,dispatchNode,nodeStep]
    split at node
    · rename_i q
      cases e with
      | atom => contradiction
      | call fn args => exact inv8.computeView ls fn args q G nm ns w r node
    · rename_i n p q
      split at node <;> try contradiction
      rename_i z
      exact inv8.computeI ls z (.indexInto n p q) G nm ns w r node
    · rename_i n p q
      split at node <;> try contradiction
      rename_i z
      exact inv8.computeI ls z (.indexMut n p q) G nm ns w r node
    · rw [Bool.and_eq_true] at node
      simp only [node.1,if_true]
      exact inv8.compute ls [] e dst _ G nm ns w r (.top dst) vs node.2
  · rename_i n dst code
    split at node <;> try contradiction
    rename_i e sn
    rw [Bool.and_eq_true] at node
    simp only [decode,code,dispatchNode,nodeStep,named8 d0 P c gs0 ls [] nm ns n e r sn,node.1,if_true]
    exact inv8.compute ls [] (.atom e) dst _ G nm ns w r (.top dst) vs node.2
  · rename_i n dst code
    split at node <;> try contradiction
    rename_i writer others ex
    rw [Bool.and_eq_true] at node
    obtain ⟨pub,node⟩ := node
    split at node <;> try contradiction
    rename_i t H read
    simp only [decode,code,dispatchNode,nodeStep,private8 d0 P c gs0 ls [] nm ns n r,ex,pub,if_true]
    refine ⟨P,G,t,H,rfl,rfl,top_atom_sound P c d0 gs0 inputs dis _ _ G _ t H w
      (nrel_others d0 IL CS nm ns others r) read,?_⟩
    intro v sh _
    exact inv8.deliver ls [] v dst _ H nm ns w r (.top dst) vs (by rw [sh]; exact node)
  · rename_i b q code
    simp only [decode,code,dispatchNode,nodeStep]
    exact Stable8.SAt' g d0 rows P c gs0 stack give q G ((.lOpen b,[]) :: ls) nm ns (present8In _ _ _ _ _ node) r
  · rename_i m a q code
    split at node <;> try contradiction
    rename_i s ch au
    simp only [Bool.and_eq_true] at node
    obtain ⟨⟨nc,rd⟩,pr⟩ := node
    obtain ⟨real,v,_⟩ := sauthSound P c d0 gs0 inputs dis _ m a s ch w au
    have clear := nclear_sound P c d0 gs0 inputs dis m s _ v (VN d0 P c gs0 nm ns r) nc
    have auth : authorize (FR ls [] ns).layoutOf (protect (rscope IL CS (ls.map Prod.fst))
        (realL IL CS (nl nm))) (borrow_intent m) a = some (rplace IL CS s,rviaChain CS ch) :=
      authorizeProtect _ _ _ _ _ _ _ real clear
    simp only [decode,code,dispatchNode,nodeStep,eff8t d0 P c gs0 ls nm ns r,auth]
    exact ⟨srcReadySound P c d0 gs0 inputs G m s v rd,
      Stable8.SAt' g d0 rows P c gs0 stack give q G ((.lChild m s ch [(m,s)],[]) :: ls) nm ns (present8In _ _ _ _ _ pr) r⟩
  · rename_i q code
    split at node <;> try contradiction
    rename_i m s ch fp tail
    simp only [decode,code,dispatchNode,nodeStep,end_child8 d0 P c gs0 ns m s ch fp tail]
    exact Stable8.SAt' g d0 rows P c gs0 stack give q G ((.lHidden,[]) :: tail) nm ns (present8In _ _ _ _ _ node) r
  · rename_i slot q code
    split at node <;> try contradiction
    rename_i l js tail
    simp only [decode,code,dispatchNode,declare8 d0 P c gs0 stack ns l js tail slot q]
    exact Stable8.SAt' g d0 rows P c gs0 stack give q G ((l,declare slot js) :: tail) nm ns (present8In _ _ _ _ _ node) r
  · rename_i body q code
    rw [Bool.and_eq_true] at node
    obtain ⟨ord,node⟩ := node
    split at node <;> try contradiction
    rename_i l js tail
    simp only [decode,code,dispatchNode,defer8 d0 P c gs0 stack ns l js tail body q ord]
    exact Stable8.SAt' g d0 rows P c gs0 stack give q G ((l,body ++ js) :: tail) nm ns (present8In _ _ _ _ _ node) r
  · rename_i a q code
    rw [Bool.and_eq_true] at node
    simp only [decode,code,dispatchNode,nodeStep,node.1,if_true]
    exact inv8.jobs ls [a] [] (.atPc q) false _ G nm ns w r (.atPc q) node.2
  · rename_i q code
    simp only [decode,code,dispatchNode,nodeStep]
    exact inv8.unwind ls (.fall q) [] G nm ns w r (fun _ => rfl) node
  · rename_i code
    simp only [decode,code,dispatchNode,nodeStep]
    exact inv8.unwind ls .again [] G nm ns w r (fun _ => rfl) node
  · rename_i n fs code
    rw [Bool.and_eq_true] at node
    obtain ⟨L,step⟩ := lockH ls ns n fs node.1
    simp only [decode,code,dispatchNode,step]
    exact inv8.unwind ls (.viewResult n fs) L G nm ns w r (by intro h; contradiction) node.2

theorem frame8_stable (inputs : inputsOk P c d0 gs0) (dis : disjointGrants gs0)
    (nodes : rows.all (node8Ok g d0 rows give) = true)
    (retH : ∀ v G X ns, give (shape v) G = true → Effects.checks post
      (route g disj exit X (returnStep (FR [] [] ns) stack (.ret v)) (P ++ G))
      (returnStep (FR [] [] ns) stack (.ret v)) (P ++ G))
    (viewH : ∀ n fs (G : Facts) X ns, viewOk d0 n fs = true → Effects.checks post
      (route g disj exit X (returnStep (FR [] [] ns) stack (.viewResult n fs)) (P ++ G))
      (returnStep (FR [] [] ns) stack (.viewResult n fs)) (P ++ G))
    (lockH : ∀ ls ns n fs, viewOk d0 n fs = true → ∃ L,
      nodeStep (FR ls [] ns) stack (.returnView n fs) =
        .next ⟨FR ls [] ns,stack,.unwind (.viewResult n fs) L⟩) :
    stable g disj post exit J := by
  intro k F inv
  cases inv with
  | atPc pc G ls nm ns mem r =>
    exact ob_at8 g d0 rows P c gs0 stack give post exit inputs dis lockH pc G ls nm ns (List.all_eq_true.mp nodes _ mem) r
  | compute ls Ss e k K G nm ns w r ctx vs ev =>
    exact ob_compute8 g d0 rows P c gs0 stack give post exit inputs dis ls Ss e k K G nm ns w r ctx vs ev
  | computeI ls z k G nm ns w r ix =>
    exact ob_computeI g d0 rows P c gs0 stack give post exit inputs dis ls z k G nm ns w r ix
  | computeView ls fn args q G nm ns w r ev =>
    exact ob_computeV8 g d0 rows P c gs0 stack give post exit inputs dis ls fn args q G nm ns w r ev
  | deliver ls Ss v k K G nm ns w r ctx vs ok =>
    exact ob_deliver8 g d0 rows P c gs0 stack give post exit inputs dis ls Ss v k K G nm ns w r ctx vs ok
  | deliverI ls z k G nm ns w r ix =>
    exact ob_deliverI g d0 rows P c gs0 stack give post exit inputs dis ls z k G nm ns w r ix
  | select ls mutb n p z q t G nm ns w r ok =>
    exact ob_select g d0 rows P c gs0 stack give post exit ls mutb n p z q t G nm ns w r ok
  | unwind ls why locks G nm ns w r lk ok =>
    exact ob_unwind8 g d0 rows P c gs0 stack give post exit retH viewH ls why locks G nm ns w r lk ok
  | jobs ls js locks after free K G nm ns w r aft ok =>
    exact ob_jobs8 g d0 rows P c gs0 stack give post exit inputs dis ls js locks after free K G nm ns w r aft ok
  | check ls pl rest after K G nm ns w r aft rd ok =>
    exact ob_check g d0 rows P c gs0 stack give post exit ls pl rest after K G nm ns w r aft rd ok
  | install ls a v rest after K G nm ns w r aft ok =>
    exact ob_install8 g d0 rows P c gs0 stack give post exit inputs dis ls a v rest after K G nm ns w r aft ok
  | breaking ls a v q G nm ns w r ok =>
    exact ob_break8 g d0 rows P c gs0 stack give post exit inputs dis ls a v q G nm ns w r ok
  | gather ls Ss k K d entry tr L gs done ps args slots G nm ns w r ctx vs mem ret eq rel lv dg ent ok =>
    exact ob_gather8 g d0 rows P c gs0 stack give post exit inputs dis ls Ss k K d entry tr L gs
      done ps args slots G nm ns w r ctx vs mem ret eq rel lv dg ent ok
  | gatherView ls d entry m t o L gs done ps args slots q G nm ns w r mem ret vo eq rel lv dg ent ok =>
    exact ob_gatherV8 g d0 rows P c gs0 stack give post exit inputs dis ls d entry m t o L gs
      done ps args slots q G nm ns w r mem ret vo eq rel lv dg ent ok

end Core0.GraphPrivate
