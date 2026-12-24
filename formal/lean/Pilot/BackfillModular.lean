import Pilot.BackfillCallGraphProofs

set_option autoImplicit false

namespace Core0.Modular
open Pilot.Memory Pilot.Ownership CallGraph
open Core1 (Grant selector originIndices localPlace)
open Core2 (Definition Scope calleeLayout calleeScope inputsOk entryFacts returnScope)
open Effects (Effect checks)

abbrev Pred := Control → Facts → Prop
abbrev Spec := Value → Facts → Prop
abbrev Domain := Definition → Nat → Facts → Scope → List (Option Grant) → Option (Nat × Nat) → Prop

def any : Domain := fun _ _ _ _ _ _ => True

def entry (d : Definition) (pc : Nat) (P : Facts) (c : Scope) (gs : List (Option Grant))
    (s : Saved) (tail : List Saved) : Control :=
  ⟨⟨calleeLayout P.length d, calleeScope c gs, [], Live.empty⟩, s :: tail, .atPc pc⟩

-- Every permitted return restores exactly the caller's prefix P.
inductive ResultAt (P : Facts) (s : Saved) (tail : List Saved) : Control → Facts → Prop where
  | byValue (t v) : s.signature.returns = .owned t → shape v = t →
      ResultAt P s tail ⟨s.caller, tail, .deliver v s.destination⟩ P
  | byView (m t o n fs q c) : s.signature.returns = .view m t o → s.destination = .bindView q →
      selector s.signature.parameters m t o n fs →
      returnScope s.caller.current s.grants s.signature.parameters m o n fs = some c →
      ResultAt P s tail ⟨openRegion s.caller .block c, tail, .atPc q⟩ P
  | byScoped (t o n ns u v x q c) : s.signature.returns = .scopedTree t o →
      s.destination = .bindScoped (.store (.Owner (x, [])) q) → shape v = t →
      originIndices s.signature.parameters o = n :: ns →
      selector s.signature.parameters .Shared u o n [] →
      returnScope s.caller.current s.grants s.signature.parameters .Shared o n [] = some c →
      ResultAt P s tail ⟨bindBlock s.caller c x, tail, .install (.Owner (x, [])) v []
        (.restore (sealScope (localPlace s.caller.layoutOf (x, [])) c) q)⟩ P

def sub (A B : Pred) := ∀ k F, A k F → B k F
def root : Pred := fun _ _ => False

def compatible (P : Facts) (s : Saved) : Prop :=
  match s.signature.returns with
  | .owned _ => True
  | .scopedTree .. => (∃ x q, s.destination = .bindScoped (.store (.Owner (x, [])) q)) ∧
      inputsOk P s.caller.current s.signature s.grants
  | .view .. => (∃ q, s.destination = .bindView q) ∧ inputsOk P s.caller.current s.signature s.grants

-- At a call the caller supplies the continuation for every signature result.
def route (g : Program) (D : Domain) (exit inside : Pred) (op : Effect Control) (F : Facts) : Pred :=
  match op with
  | .push c d gs _ _ => fun k G =>
      ∃ pc s tail, (d, pc) ∈ g.functions ∧ D d pc F c gs (incoming [s]) ∧
        inputsOk F c d gs ∧ s.signature = d ∧ s.grants = gs ∧
        k = entry d pc F c gs s tail ∧ G = F ++ entryFacts d ∧
        compatible F s ∧ sub (ResultAt F s tail) inside
  | .pop .. | .project .. => exit
  | _ => inside

def obligation (g : Program) (D : Domain) (post : Spec) (exit inside : Pred)
    (op : Effect Control) (F : Facts) := checks post (route g D exit inside op F) op F

def stable (g : Program) (D : Domain) (post : Spec) (exit L : Pred) :=
  ∀ k F, L k F → obligation g D post exit L (decode g k) F

def proves (g : Program) (D : Domain) (post : Spec) (exit : Pred) (k : Control) (F : Facts) :=
  ∃ L : Pred, L k F ∧ stable g D post exit L

def impossible : Spec := fun _ _ => False

def functionOk (g : Program) (D : Domain) (d : Definition) (pc : Nat) :=
  ∀ P c gs s tail, D d pc P c gs (incoming [s]) → inputsOk P c d gs →
    s.signature = d → s.grants = gs → compatible P s →
    proves g D impossible (ResultAt P s tail) (entry d pc P c gs s tail) (P ++ entryFacts d)

def library (g : Program) (D : Domain) := ∀ d pc, (d, pc) ∈ g.functions → functionOk g D d pc

inductive Linked (g : Program) (D : Domain) (post : Spec) : Control → Facts → Prop where
  | attach (Q : Spec) (E L : Pred) (k F) : (∀ v G, Q v G → post v G) →
      stable g D Q E L → (∀ j G, E j G → Linked g D post j G) → L k F → Linked g D post k F

theorem changePost (A B : Spec) (L : Pred) (op : Effect Control) (F : Facts)
    (inc : ∀ v G, A v G → B v G) (h : checks A L op F) : checks B L op F := by
  cases op <;> first | exact h | exact inc _ _ h

theorem linkClosed (g : Program) (D : Domain) (post : Spec) (lib : library g D) :
    Effects.closed post (Linked g D post) (decode g) := by
  intro k F h
  cases h with
  | attach Q E L k F inc ok back here =>
    have inside : sub L (Linked g D post) := fun j G hj => .attach Q E L j G inc ok back hj
    refine changePost Q post _ _ _ inc (Effects.widen ?_ (ok k F here))
    cases decode g k
    case push c d gs slots next =>
      rintro j G ⟨pc, s, tail, mem, dom, inputs, sig, gr, rfl, rfl, compat, resume⟩
      obtain ⟨B, start, valid⟩ := lib d pc mem F c gs s tail dom inputs sig gr compat
      exact .attach impossible (ResultAt F s tail) B _ _ (fun _ _ h => False.elim h) valid
        (fun u A r => inside u A (resume u A r)) start
    all_goals first | exact inside | exact back

theorem link (g : Program) (D : Domain) (post : Spec) (pc : Nat) (F : Facts)
    (lib : library g D) (h : proves g D post root (CallGraph.start pc) F) : certified g post pc F := by
  obtain ⟨L, here, ok⟩ := h
  exact ⟨Linked g D post, .attach post root L _ _ (fun _ _ h => h) ok
    (fun _ _ h => False.elim h) here, linkClosed g D post lib⟩

theorem grow (g : Program) (D : Domain) (post : Spec) (E A B : Pred) (op : Effect Control)
    (F : Facts) (inc : sub A B) (h : obligation g D post E A op F) : obligation g D post E B op F := by
  refine Effects.widen ?_ h
  cases op
  case push =>
    rintro j G ⟨pc, s, tail, mem, dom, inputs, sig, gr, k, eq, compat, resume⟩
    exact ⟨pc, s, tail, mem, dom, inputs, sig, gr, k, eq, compat, fun u U r => inc u U (resume u U r)⟩
  all_goals first | exact inc | exact fun _ _ h => h

def segment (g : Program) (D : Domain) (post : Spec) (E cut : Pred) : Nat → Pred
  | 0 => cut
  | n+1 => fun k F => obligation g D post E (segment g D post E cut n) (decode g k) F

theorem segments (g : Program) (D : Domain) (post : Spec) (E cut : Pred) (k : Control) (F : Facts)
    (cycle : ∀ j G, cut j G → ∃ n, segment g D post E cut (n+1) j G)
    (start : ∃ n, segment g D post E cut n k F) : proves g D post E k F := by
  refine ⟨fun j G => ∃ n, segment g D post E cut n j G, start, ?_⟩
  rintro j G ⟨n, h⟩
  have step : ∃ m, segment g D post E cut (m+1) j G := by
    cases n with
    | zero => exact cycle j G h
    | succ m => exact ⟨m, h⟩
  obtain ⟨m, hm⟩ := step
  exact grow g D post E (segment g D post E cut m) _ _ _ (fun _ _ t => ⟨m, t⟩) hm

end Core0.Modular
