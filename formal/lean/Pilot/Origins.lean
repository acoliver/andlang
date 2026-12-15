import Pilot.Loans

namespace Origins
open Pilot.Ownership

inductive Origin where
  | scalar | loan (p : place)
  deriving DecidableEq
inductive Op where
  | bind (dst : Nat) (source : Origin)
  | assignView (dst src : Nat)
  | last (n : Nat) | use (n : Nat) | write (p : place) | pass | unknown
abbrev Env := List (Nat × Origin)

def lookup (n : Nat) : Env → Option Origin
  | [] => none
  | (k,v)::rest => if n = k then some v else lookup n rest
def forget (n : Nat) (e : Env) := e.filter fun kv => !(n == kv.1)
def insert (n : Nat) (o : Origin) : Env → Env
  | [] => [(n,o)]
  | (k,v)::rest =>
    if n < k then (n,o)::(k,v)::rest else (k,v)::insert n o rest
def bind (n : Nat) (o : Origin) (e : Env) := insert n o (forget n e)

def excludes (p : place) : Origin → Bool
  | .scalar => true
  | .loan q => !overlaps p q

def transfer (e : Env) : Op → Option Env
  | .bind n o => some (bind n o e)
  | .assignView n k => (lookup k e).map fun o => bind n o e
  | .last n => some (forget n e)
  | .use n => (lookup n e).map fun _ => e
  | .write p => if e.all (fun kv => excludes p kv.2) then some e else none
  | .pass => some e
  | .unknown => none

inductive Derives : Env → List Op → Env → Prop
  | nil {e} : Derives e [] e
  | edge {e a f xs g} : transfer e a = some f → Derives f xs g → Derives e (a::xs) g

def check (e : Env) : List Op → Option Env
  | [] => some e
  | a::xs => (transfer e a).bind fun f => check f xs

theorem exactCheck (e : Env) (xs : List Op) (g : Env) :
    check e xs = some g ↔ Derives e xs g := by
  constructor
  · induction xs generalizing e with
    | nil => simp [check]; rintro rfl; exact .nil
    | cons a xs ih =>
      intro h
      cases he : transfer e a with
      | none => simp [check,he] at h
      | some f => exact .edge he (ih f (by simpa [check,he] using h))
  · intro h
    induction h with
    | nil => rfl
    | edge tr _ ih => simp [check,tr,ih]

abbrev Clock := place → Nat
abbrev Values := Nat → Option (Origin × Nat)
def stamp (c : Clock) : Origin → Nat
  | .scalar => 0
  | .loan p => c p
def bump (c : Clock) (p : place) : Clock := fun q => if overlaps p q then c q + 1 else c q
def set (v : Values) (n : Nat) (x : Origin × Nat) : Values := fun k => if k = n then some x else v k

def runEdge (c : Clock) (v : Values) : Op → Option (Clock × Values)
  | .bind n o => some (c,set v n (o,stamp c o))
  | .assignView n k => (v k).map fun x => (c,set v n x)
  | .last _ | .pass => some (c,v)
  | .use n => do
    let (o,t) ← v n
    if t = stamp c o then some (c,v) else none
  | .write p => some (bump c p,v)
  | .unknown => none

def run (c : Clock) (v : Values) : List Op → Option (Clock × Values)
  | [] => some (c,v)
  | a::xs => (runEdge c v a).bind fun (d,w) => run d w xs

def agrees (e : Env) (c : Clock) (v : Values) :=
  ∀ n o, lookup n e = some o → v n = some (o,stamp c o)

theorem lookupInsert (e : Env) (n k : Nat) (o : Origin) (h : n ∉ e.map Prod.fst) :
    lookup k (insert n o e) = lookup k ((n,o)::e) := by
  induction e with
  | nil => rfl
  | cons x xs ih =>
    obtain ⟨i,a⟩ := x
    simp only [List.map_cons,List.mem_cons,not_or] at h
    rw [insert]
    split
    · rfl
    · by_cases eq : k = n
      · subst k; simp [lookup,h.1,ih h.2]
      · simp [lookup,eq,ih h.2]

theorem absent (n : Nat) (e : Env) : n ∉ (forget n e).map Prod.fst := by
  simp [forget,List.mem_map,List.mem_filter]
  intro a _ ne he
  exact ne he.symm

theorem lookupForget (e : Env) (k n : Nat) (o : Origin)
    (h : lookup k (forget n e) = some o) : k ≠ n ∧ lookup k e = some o := by
  induction e with
  | nil => contradiction
  | cons x xs ih =>
    obtain ⟨i,a⟩ := x
    by_cases eq : n = i
    · subst i
      have hz := ih (by simpa [forget] using h)
      simp [lookup,hz]
    · have ne : forget n ((i,a)::xs) = (i,a)::forget n xs := by simp [forget,eq]
      rw [ne,lookup] at h
      split at h
      · subst k; exact ⟨Ne.symm eq,by simpa [lookup] using h⟩
      · rename_i hk; exact ⟨(ih h).1,by simp [lookup,hk,(ih h).2]⟩

theorem bindAgrees {e c v} (h : agrees e c v) (n : Nat) (o : Origin) :
    agrees (bind n o e) c (set v n (o,stamp c o)) := by
  intro k a found
  rw [bind,lookupInsert _ n k o (absent n e),lookup] at found
  split at found
  · subst k; cases found; simp [set]
  · obtain ⟨ne,orig⟩ := lookupForget _ _ _ _ found
    simp [set,ne,h k a orig]

theorem member {e : Env} {k o} (h : lookup k e = some o) : (k,o) ∈ e := by
  induction e with
  | nil => contradiction
  | cons x xs ih =>
    obtain ⟨i,a⟩ := x
    rw [lookup] at h
    split at h
    · subst k; cases h; simp
    · exact List.mem_cons_of_mem _ (ih h)

theorem edgeSound {e f c v a} (tr : transfer e a = some f) (ok : agrees e c v) :
    ∃ d w, runEdge c v a = some (d,w) ∧ agrees f d w := by
  cases a with
  | bind n o => cases tr; exact ⟨_,_,rfl,bindAgrees ok n o⟩
  | assignView n k =>
    cases h : lookup k e <;> simp [transfer,h] at tr
    rename_i o
    subst f
    exact ⟨_,_,by simp [runEdge,ok _ _ h],bindAgrees ok n o⟩
  | last n =>
    cases tr
    exact ⟨_,_,rfl,fun k o h => ok k o (lookupForget e k n o h).2⟩
  | use n =>
    cases h : lookup n e <;> simp [transfer,h] at tr
    subst f
    exact ⟨c,v,by simp [runEdge,ok _ _ h],ok⟩
  | write p =>
    simp only [transfer] at tr
    split at tr <;> try contradiction
    rename_i clear
    have ef : e = f := Option.some.inj tr
    subst f
    refine ⟨_,_,rfl,?_⟩
    intro n o h
    rw [ok n o h]
    have untouched := List.all_eq_true.mp clear _ (member h)
    cases o with
    | scalar => rfl
    | loan q =>
      simp [excludes] at untouched
      simp [stamp,bump,untouched]
  | pass => cases tr; exact ⟨_,_,rfl,ok⟩
  | unknown => contradiction

theorem originSafety {e xs g} (h : Derives e xs g) (c : Clock) (v : Values) (ok : agrees e c v) :
    ∃ d w, run c v xs = some (d,w) ∧ agrees g d w := by
  induction h generalizing c v with
  | nil => exact ⟨_,_,rfl,ok⟩
  | edge tr _ ih =>
    obtain ⟨d,w,step,a⟩ := edgeSound tr ok
    simpa [run,step] using ih d w a

theorem invalidationExact (c : Clock) (p q : place) :
    (overlaps p q = true → bump c p q = c q + 1) ∧
    (overlaps p q = false → bump c p q = c q) ∧
    (bump c p q = c q + 1 → overlaps p q = true) := by
  cases h : overlaps p q <;> simp [bump,h] <;> omega

end Origins
