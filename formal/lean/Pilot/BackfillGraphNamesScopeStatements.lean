import Pilot.BackfillGraphNamesTop

set_option autoImplicit false
namespace Core0.GraphNames.Statements
open Pilot.Memory Pilot.Ownership Suffix GraphForward GraphScope GraphRegion CallGraph
open Core1 (Layout Grant localPlace)
open Core2 (Scope Definition authorize protect atomType writeType inputsOk reserve calleeScope)

-- Independent statements in GraphNames.v order. Frame is CallGraph.Activation.
theorem named_rel_contract : ∀ (d : Definition) (I : Layout) (C X : Scope) (rs : List Region)
    (nm : snm) (ns : Live.Names) (n : Nat) (e : Expr), nrel d I C nm ns → snamed nm n = some e →
    named (Activation.mk I X rs ns) n = some e := named_rel

theorem selected_rel_contract : ∀ (d : Definition) (I : Layout) (C : Scope) (nm : snm)
    (ns : Live.Names) (n : Nat) (s : Source), nrel d I C nm ns → slookup n (sact nm) = some (.loan s) →
    Live.selected ns n = some (Core1.subplace (rplace I C s) (sfx (ssx nm) n)) := selected_rel

theorem valid_sext_contract : ∀ (d : Definition) (m : mode) (s : Source) (p : path),
    valid d (m,sext s p) = valid d (m,s) := valid_sext

theorem nrel_source_contract : ∀ (d : Definition) (I : Layout) (C : Scope) (nm : snm)
    (ns : Live.Names) (n : Nat) (s : Source), nrel d I C nm ns → slookup n (sact nm) = some (.loan s) →
    valid d (.Shared,s) = true := nrel_source

theorem locks_real_contract : ∀ (I : Layout) (C : Scope) (E : senv),
    Live.locks (renv I C E) = realL I C (List.bind E (fun b => match b.2 with
      | sorigin.loan s => [(mode.Shared,s)] | sorigin.scalar => [])) := locks_real

theorem realL_app_contract : ∀ (I : Layout) (C : Scope) (A B : List (mode × Source)),
    realL I C (A ++ B) = realL I C A ++ realL I C B := realL_app

theorem names_locks_contract : ∀ (I : Layout) (C : Scope) (E : senv) (ws : List Live.Writer),
    Live.locks (renv I C E) ++ writerLocks I ws = realL I C (nlocks E ws) := names_locks

theorem guarding_rel_contract : ∀ (d : Definition) (I : Layout) (C X0 X : Scope) (rs : List Region)
    (nm : snm) (ns : Live.Names) (ws : List Live.Writer), nrel d I C nm ns →
    guarding (Activation.mk I X0 rs ns) X ws = protect X (realL I C (nlocks (sact nm) ws)) := guarding_rel

theorem effective_rel_contract : ∀ (d : Definition) (I : Layout) (C X : Scope) (rs : List Region)
    (nm : snm) (ns : Live.Names), nrel d I C nm ns →
    effective (Activation.mk I X rs ns) = protect X (realL I C (nl nm)) := effective_rel

theorem guarded_rel_contract : ∀ (d : Definition) (I : Layout) (C X0 Y : Scope) (rs : List Region)
    (nm : snm) (ns : Live.Names), nrel d I C nm ns →
    guarded (Activation.mk I X0 rs ns) Y = protect Y (realL I C (nl nm)) := guarded_rel

theorem atom_protect_contract : ∀ (I : Layout) (X : Scope) (L : loans) (P F : Facts) (e : Expr)
    (t : Ty) (G : Facts), atomType I X P F e t G →
    (match e with
      | .copyInt a => ∀ p via, authorize I X .Read a = some (p,via) → clear_of .Read p L = true
      | .move q => clear_of .Change (localPlace I q) L = true
      | _ => True) → atomType I (protect X L) P F e t G := atom_protect

theorem write_protect_contract : ∀ (I : Layout) (X : Scope) (L : loans) (P F : Facts)
    (a : access) (t : Ty) (G : Facts), writeType I X P F a t G →
    (∀ p via, authorize I X .Change a = some (p,via) → clear_of .Change p L = true) →
    writeType I (protect X L) P F a t G := write_protect

theorem clear_same_contract : ∀ (i : intent) (p : place) (A B : loans),
    (∀ x, x ∈ A ↔ x ∈ B) → clear_of i p A = clear_of i p B := clear_same

theorem authorize_same_contract : ∀ (I : Layout) (X Y : Scope) (i : intent) (a : access),
    same X Y → authorize I X i a = authorize I Y i a := authorize_same

theorem reserve_same_contract : ∀ (I : Layout) (X Y : Scope) (b : Bool) (L : loans)
    (ps : Core1.Formals) (args : List Core2.Argument), same X Y →
    reserve I X b L ps args = reserve I Y b L ps args := reserve_same

theorem atom_same_contract : ∀ (I : Layout) (X Y : Scope) (P F : Facts) (e : Expr) (t : Ty) (G : Facts),
    same X Y → atomType I X P F e t G → atomType I Y P F e t G := atom_same

theorem write_same_contract : ∀ (I : Layout) (X Y : Scope) (P F : Facts) (a : access) (t : Ty) (G : Facts),
    same X Y → writeType I X P F a t G → writeType I Y P F a t G := write_same

theorem callee_same_contract : ∀ (X Y : Scope) (gs : List (Option Grant)), same X Y →
    same (calleeScope X gs) (calleeScope Y gs) := callee_same

theorem inputs_same_contract : ∀ (F : Facts) (X Y : Scope) (d : Definition) (gs : List (Option Grant)),
    same X Y → inputsOk F X d gs → inputsOk F Y d gs := inputs_same

theorem same_sym_contract : ∀ X Y : Scope, same X Y → same Y X := same_sym

theorem eff_same_contract : ∀ (I : Layout) (C : Scope) (ls : List Level) (Ss : GraphNested.Layers)
    (N : List (mode × Source)), same (protect (cur I C ls Ss) (realL I C N))
      (cur I C ls (Ss ++ [N])) := eff_same

-- Expand the section lets so these check both the scope and the layout instantiation.
theorem nclear_sound_contract : ∀ (P : Facts) (c : Scope) (d : Definition) (gs : List (Option Grant)),
    inputsOk P c d gs → disjointGrants gs → ∀ (m : mode) (s : Source) (N : List (mode × Source)),
    valid d (m,s) = true → (∀ y ∈ N, valid d y = true) → nclear m s N = true →
    clear_of (borrow_intent m) (rplace (Core2.calleeLayout P.length d) (calleeScope c gs) s)
      (realL (Core2.calleeLayout P.length d) (calleeScope c gs) N) = true := nclear_sound

theorem top_atom_sound_contract : ∀ (P : Facts) (c : Scope) (d : Definition) (gs : List (Option Grant)),
    inputsOk P c d gs → disjointGrants gs → ∀ (ls : List Level) (N : List (mode × Source))
    (G : Facts) (e : Expr) (t : Ty) (H : Facts), wfl d ls → (∀ y ∈ N, valid d y = true) →
    top_atom d ls N G e = some (t,H) → atomType (I5 d P)
      (protect (rscope (I5 d P) (C5 c gs) ls) (realL (I5 d P) (C5 c gs) N)) P G e t H := top_atom_sound

theorem top_write_sound_contract : ∀ (P : Facts) (c : Scope) (d : Definition) (gs : List (Option Grant)),
    inputsOk P c d gs → disjointGrants gs → ∀ (ls : List Level) (N : List (mode × Source))
    (G : Facts) (a : access) (t : Ty) (H : Facts), wfl d ls → (∀ y ∈ N, valid d y = true) →
    top_write d ls N G a t = some H → writeType (I5 d P)
      (protect (rscope (I5 d P) (C5 c gs) ls) (realL (I5 d P) (C5 c gs) N)) P G a t H := top_write_sound

theorem owner_sound_contract : ∀ (P : Facts) (c : Scope) (d : Definition) (gs : List (Option Grant)),
    inputsOk P c d gs → disjointGrants gs → ∀ (ls : List Level) (N : List (mode × Source))
    (m : mode) (q : place) (s : Source) (ch : Chain), wfl d ls → (∀ y ∈ N, valid d y = true) →
    sauth d ls m (.Owner q) = some (s,ch) → nclear m (.loc q) N = true →
    ∃ via, authorize (I5 d P) (protect (rscope (I5 d P) (C5 c gs) ls) (realL (I5 d P) (C5 c gs) N))
      (borrow_intent m) (.Owner q) = some (localPlace (I5 d P) q,via) := owner_sound

theorem place_readyb_sound_contract : ∀ (P : Facts) (c : Scope) (d : Definition) (gs : List (Option Grant)),
    inputsOk P c d gs → ∀ (G : Facts) (q : place), place_readyb G q = true →
    ∃ x, get (P ++ G) (localPlace (Core2.calleeLayout P.length d) q) = some x ∧ ready x := place_readyb_sound

theorem jobs8_cons_contract : ∀ (d : Definition) (ls : List Level) (free : Bool) (a : Job)
    (rest : List Job) (nm : snm) (G : Facts) (K : snm → Facts → Bool),
    jobs8 d ls free (a :: rest) nm G K =
      jobs8 d ls free [a] nm G (fun b F => jobs8 d ls free rest b F K) := jobs8_cons

theorem origin_eqb_spec_contract : ∀ a b : sorigin, origin_eqb a b = true → a = b := origin_eqb_spec

universe u v
theorem pair_eqb_spec_contract : ∀ {A : Sort u} {B : Sort v} (ea : A → A → Bool) (eb : B → B → Bool),
    (∀ a b, ea a b = true → a = b) → (∀ a b, eb a b = true → a = b) →
    ∀ x y : PProd A B, pair_eqb ea eb x y = true → x = y := @pair_eqb_spec

theorem pair_eqb_sort_examples :
    pair_eqb (fun (_ _ : True) => true) (fun (_ _ : Nat) => true)
      (PProd.mk True.intro 7) (PProd.mk True.intro 7) = true ∧
    pair_eqb (fun (_ _ : Nat) => true) (fun (_ _ : True) => true)
      (PProd.mk 7 True.intro) (PProd.mk 7 True.intro) = true ∧
    pair_eqb (fun (a b : Nat) => decide (a = b)) (fun (a b : String) => decide (a = b))
      (PProd.mk 7 "payload") (PProd.mk 7 "payload") = true ∧
    pair_eqb (fun (a b : Nat) => decide (a = b)) (fun (a b : String) => decide (a = b))
      (PProd.mk 7 "payload") (PProd.mk 8 "payload") = false := by
  decide

theorem prod_pair_eqb_spec_contract : ∀ {A : Type u} {B : Type v}
    (ea : A → A → Bool) (eb : B → B → Bool),
    (∀ a b, ea a b = true → a = b) → (∀ a b, eb a b = true → a = b) →
    ∀ x y : A × B, prod_pair_eqb ea eb x y = true → x = y := @prod_pair_eqb_spec

theorem writer_eqb_spec_contract : ∀ a b : Live.Writer, writer_eqb a b = true → a = b := writer_eqb_spec

theorem snm_eqb_spec_contract : ∀ a b : snm, snm_eqb a b = true → a = b := snm_eqb_spec

end Core0.GraphNames.Statements
