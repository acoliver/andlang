import Pilot.BackfillGraphNamesScope

set_option autoImplicit false
namespace Core0.GraphNames
open Pilot.Memory Pilot.Ownership CallGraph GraphForward GraphNested GraphScope GraphRegion
open Core1 (Grant localPlace subplace)
open Core2 (Definition Scope protect authorize atomType writeType inputsOk)

def nclear (m : mode) (s : Source) (N : List (mode × Source)) := N.all (compatSource (m,s))

def top_atom (d : Definition) (ls : List Level) (N : List (mode × Source)) (G : Facts)
    (e : Expr) : Option (Ty × Facts) :=
  match e with
  | .lit _ => symAtom3 d ls G e
  | .copyInt a => match sauth d ls .Shared a with
    | some (s,_) => if nclear .Shared s N then symAtom3 d ls G e else none
    | none => none
  | .move q => if nclear .Exclusive (.loc q) N then symAtom3 d ls G e else none
  | _ => none

def top_write (d : Definition) (ls : List Level) (N : List (mode × Source)) (G : Facts)
    (a : access) (t : Ty) : Option Facts :=
  match sauth d ls .Exclusive a with
  | some (s,_) => if nclear .Exclusive s N then symWrite3 d ls G a t else none
  | none => none

def place_readyb (G : Facts) (q : place) := match get G q with
  | some x => GraphCheck.readyTreeB x
  | none => false

section Top
variable (P : Facts) (c : Scope) (d : Definition) (gs : List (Option Grant))
local notation "IL" => I5 d P
local notation "CS" => C5 c gs

theorem nclear_sound (inputs : inputsOk P c d gs) (dis : disjointGrants gs) (m : mode) (s : Source)
    (N : List (mode × Source)) (v : valid d (m,s) = true) (vn : ∀ y ∈ N, valid d y = true)
    (ok : nclear m s N = true) :
    clear_of (borrow_intent m) (rplace IL CS s) (realL IL CS N) = true := by
  apply clearEach
  intro y hy
  obtain ⟨z,hz,rfl⟩ := List.mem_map.mp hy
  exact compatReal P c d gs inputs dis (m,s) z v (vn z hz) (List.all_eq_true.mp ok z hz)

theorem top_atom_sound (inputs : inputsOk P c d gs) (dis : disjointGrants gs) (ls : List Level)
    (N : List (mode × Source)) (G : Facts) (e : Expr) (t : Ty) (H : Facts)
    (w : wfl d ls) (vn : ∀ y ∈ N, valid d y = true) (h : top_atom d ls N G e = some (t,H)) :
    atomType IL (protect (rscope IL CS ls) (realL IL CS N)) P G e t H := by
  cases e <;> simp only [top_atom] at h <;> try contradiction
  case lit => exact atom_protect _ _ _ _ _ _ _ _ (symAtom3Sound P c d gs inputs dis ls G _ t H w h) trivial
  case copyInt a =>
    split at h <;> try contradiction
    rename_i s ch au
    split at h <;> try contradiction
    rename_i nc
    apply atom_protect _ _ _ _ _ _ _ _ (symAtom3Sound P c d gs inputs dis ls G _ t H w h)
    obtain ⟨real,v,_⟩ := sauthSound P c d gs inputs dis ls .Shared a s ch w au
    intro p via auth
    obtain ⟨rfl,_⟩ := Prod.mk.inj (Option.some.inj (auth.symm.trans real))
    exact nclear_sound P c d gs inputs dis .Shared s N v vn nc
  case move q =>
    split at h <;> try contradiction
    rename_i nc
    exact atom_protect _ _ _ _ _ _ _ _ (symAtom3Sound P c d gs inputs dis ls G _ t H w h)
      (nclear_sound P c d gs inputs dis .Exclusive (.loc q) N rfl vn nc)

theorem top_write_sound (inputs : inputsOk P c d gs) (dis : disjointGrants gs) (ls : List Level)
    (N : List (mode × Source)) (G : Facts) (a : access) (t : Ty) (H : Facts)
    (w : wfl d ls) (vn : ∀ y ∈ N, valid d y = true) (h : top_write d ls N G a t = some H) :
    writeType IL (protect (rscope IL CS ls) (realL IL CS N)) P G a t H := by
  unfold top_write at h
  split at h <;> try contradiction
  rename_i s ch au
  split at h <;> try contradiction
  rename_i nc
  apply write_protect _ _ _ _ _ _ _ _ (symWrite3Sound P c d gs inputs dis ls G a t H w h)
  obtain ⟨real,v,_⟩ := sauthSound P c d gs inputs dis ls .Exclusive a s ch w au
  intro p via auth
  obtain ⟨rfl,_⟩ := Prod.mk.inj (Option.some.inj (auth.symm.trans real))
  exact nclear_sound P c d gs inputs dis .Exclusive s N v vn nc

theorem owner_sound (inputs : inputsOk P c d gs) (dis : disjointGrants gs) (ls : List Level)
    (N : List (mode × Source)) (m : mode) (q : place) (s : Source) (ch : Chain)
    (w : wfl d ls) (vn : ∀ y ∈ N, valid d y = true) (au : sauth d ls m (.Owner q) = some (s,ch))
    (nc : nclear m (.loc q) N = true) :
    ∃ via, authorize IL (protect (rscope IL CS ls) (realL IL CS N)) (borrow_intent m) (.Owner q) =
      some (localPlace IL q, via) := by
  have eq := GraphJobs.sauthOwner _ _ _ _ _ _ au
  subst s
  exact ⟨rviaChain CS ch, authorizeProtect _ _ _ _ _ _ _
    (sauthSound P c d gs inputs dis ls m _ _ ch w au).1
    (nclear_sound P c d gs inputs dis m (.loc q) N rfl vn nc)⟩

-- Only Inputs occurs in the source proof of this section lemma.
theorem place_readyb_sound (inputs : inputsOk P c d gs) (G : Facts) (q : place)
    (rd : place_readyb G q = true) : available (P ++ G) (localPlace IL q) :=
  srcReadySound P c d gs inputs G .Shared (.loc q) rfl rd
end Top

-- GraphNames.v:478-568. A failed assertion and a raise cut off the continuation.
def jobs8 (d : Definition) (ls : List Level) (free : Bool) (js : List Job) (nm : snm) (G : Facts)
    (K : snm → Facts → Bool) : Bool :=
  match js with
  | [] => K nm G
  | a :: rest => match a with
    | .hook _ => jobs8 d ls free rest nm G K
    | .assert b => if b then jobs8 d ls free rest nm G K else true
    | .raise => true
    | .alias dst src => match schange nm (.assignView dst src) with
      | some nm' => jobs8 d ls free rest nm' G K
      | none => false
    | .last n => match schange nm (.last n) with
      | some nm' => jobs8 d ls free rest nm' G K
      | none => false
    | .lastMut n => match Live.extract n (sws nm) with
      | some (_,others) => jobs8 d ls free rest (swriters nm others) G K
      | none => false
    | .inspect e => if free then false else
      match top_atom d ls (nl nm) G e with
      | some (_,H) => jobs8 d ls free rest nm H K
      | none => false
    | .assign a e => if free then false else
      match top_atom d ls (nl nm) G e with
      | some (t,H) => match top_write d ls (nl nm) H a t with
        | some F => jobs8 d ls free rest nm F K
        | none => false
      | none => false
    | .retireLocal slot => if free then false else
      match sauth d ls .Exclusive (.Owner (slot,[])), Effects.clearFacts G (slot,[]) with
      | some _, some H => nclear .Exclusive (.loc (slot,[])) (nl nm) && jobs8 d ls free rest nm H K
      | _, _ => false
    | .touch n => if free then false else
      match snamed nm n with
      | some e => match top_atom d ls (nl nm) G e with
        | some (_,H) => jobs8 d ls free rest nm H K
        | none => false
      | none => false
    | .watch n p fs => if free then false else
      match sauth d ls .Shared (.Owner p) with
      | some _ => nclear .Shared (.loc p) (nl nm) && place_readyb G p &&
          place_readyb G (p.1,p.2 ++ fs) && jobs8 d ls free rest (sbind nm n (.loc p) fs) G K
      | none => false
    | .watchAt n a fs => if free then false else
      match sauth d ls .Shared a with
      | some (s,_) => nclear .Shared s (nl nm) && srcReady d G s &&
          srcReady d G (sext s fs) && jobs8 d ls free rest (sbind nm n s fs) G K
      | none => false
    | .touchAt n => if free then false else
      match slookup n (sact nm) with
      | some (.loan s) => srcReady d G (sext s (Suffix.sfx (ssx nm) n)) && jobs8 d ls free rest nm G K
      | _ => false
    | .watchMut n p fs => if free then false else
      match Live.extract n (sws nm), sauth d ls .Exclusive (.Owner p) with
      | none, some _ => nclear .Exclusive (.loc p) (nl nm) && place_readyb G p &&
          place_readyb G (p.1,p.2 ++ fs) &&
          jobs8 d ls free rest (swriters nm (⟨n,p,fs⟩ :: sws nm)) G K
      | _, _ => false
    | .setMut n v => if free then false else
      match Live.extract n (sws nm) with
      | some (w,others) => match top_write d ls (nlocks (sact nm) others) G
          (.Owner (subplace w.root w.fields)) (shape v) with
        | some H => jobs8 d ls free rest nm H K
        | none => false
      | none => false

theorem jobs8_cons (d : Definition) (ls : List Level) (free : Bool) (a : Job) (rest : List Job)
    (nm : snm) (G : Facts) (K : snm → Facts → Bool) :
    jobs8 d ls free (a :: rest) nm G K =
    jobs8 d ls free [a] nm G (fun nm' H => jobs8 d ls free rest nm' H K) := by
  cases a <;> simp only [jobs8] <;> first | rfl | (repeat' split <;> try rfl)

def origin_eqb : sorigin → sorigin → Bool
  | .scalar, .scalar => true
  | .loan s, .loan t => srcEqb s t
  | _, _ => false

theorem origin_eqb_spec (a b : sorigin) (h : origin_eqb a b = true) : a = b := by
  cases a <;> cases b <;> first | rfl | contradiction | exact congrArg sorigin.loan (srcEqbSpec _ _ h)

universe u v

def pair_eqb {A : Sort u} {B : Sort v} (ea : A → A → Bool) (eb : B → B → Bool)
    (x y : PProd A B) := ea x.1 y.1 && eb x.2 y.2

theorem pair_eqb_spec {A : Sort u} {B : Sort v} (ea : A → A → Bool) (eb : B → B → Bool)
    (ha : ∀ a b, ea a b = true → a = b) (hb : ∀ a b, eb a b = true → a = b)
    (x y : PProd A B) (h : pair_eqb ea eb x y = true) : x = y := by
  rw [pair_eqb, Bool.and_eq_true] at h
  exact PProd.ext (ha _ _ h.1) (hb _ _ h.2)

abbrev prodPairMk {A : Type u} {B : Type v} (x : A × B) : PProd A B := PProd.mk x.1 x.2

abbrev prod_pair_eqb {A : Type u} {B : Type v} (ea : A → A → Bool) (eb : B → B → Bool)
    (x y : A × B) := pair_eqb ea eb (prodPairMk x) (prodPairMk y)

theorem prod_pair_eqb_spec {A : Type u} {B : Type v} (ea : A → A → Bool) (eb : B → B → Bool)
    (ha : ∀ a b, ea a b = true → a = b) (hb : ∀ a b, eb a b = true → a = b)
    (x y : A × B) (h : prod_pair_eqb ea eb x y = true) : x = y := by
  have pairs : prodPairMk x = prodPairMk y := pair_eqb_spec ea eb ha hb _ _ h
  cases x
  cases y
  cases pairs
  rfl

def writer_eqb (a b : Live.Writer) :=
  a.key == b.key && a.root.1 == b.root.1 && pathEqb a.root.2 b.root.2 && pathEqb a.fields b.fields

theorem writer_eqb_spec (a b : Live.Writer) (h : writer_eqb a b = true) : a = b := by
  obtain ⟨k,⟨n,p⟩,fs⟩ := a
  obtain ⟨l,⟨m,q⟩,gs⟩ := b
  simp only [writer_eqb, Bool.and_eq_true, beq_iff_eq] at h
  rw [h.1.1.1,h.1.1.2,pathEqbSpec _ _ h.1.2,pathEqbSpec _ _ h.2]

def snm_eqb (a b : snm) :=
  listEqb (prod_pair_eqb (· == ·) origin_eqb) (sact a) (sact b) &&
  listEqb (prod_pair_eqb (· == ·) pathEqb) (ssx a) (ssx b) && listEqb writer_eqb (sws a) (sws b)

theorem snm_eqb_spec (a b : snm) (h : snm_eqb a b = true) : a = b := by
  simp only [snm_eqb, Bool.and_eq_true] at h
  have nat : ∀ a b : Nat, (a == b) = true → a = b := fun _ _ e => eq_of_beq e
  exact Prod.ext (Prod.ext
    (listEqbSpec _ (prod_pair_eqb_spec _ _ nat origin_eqb_spec) _ _ h.1.1)
    (listEqbSpec _ (prod_pair_eqb_spec _ _ nat pathEqbSpec) _ _ h.1.2))
    (listEqbSpec _ writer_eqb_spec _ _ h.2)

end Core0.GraphNames
