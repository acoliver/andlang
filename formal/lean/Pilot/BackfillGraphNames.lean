import Pilot.BackfillGraphForwardReal
import Pilot.Origins
import Pilot.BackfillLive

set_option autoImplicit false

namespace Core0.GraphNames

open Pilot.Ownership
open Core0.GraphForward

inductive sorigin where
  | scalar
  | loan (source : Source)
  deriving DecidableEq

abbrev senv := List (Nat × sorigin)

def slookup (n : Nat) : senv → Option sorigin
  | [] => none
  | (k, o) :: rest => if n = k then some o else slookup n rest

def sforget (n : Nat) (env : senv) := env.filter fun entry => !(n == entry.1)

def sinsert (n : Nat) (o : sorigin) : senv → senv
  | [] => [(n, o)]
  | (k, v) :: rest => if n < k then (n, o) :: (k, v) :: rest else (k, v) :: sinsert n o rest

def senv_bind (n : Nat) (o : sorigin) (env : senv) := sinsert n o (sforget n env)

-- GraphNames.v:25-29 uses a left-associated product.
abbrev snm := (senv × List (Nat × path)) × List Live.Writer
def sact (nm : snm) := nm.1.1
def ssx (nm : snm) := nm.1.2
def sws (nm : snm) := nm.2
def no_names : snm := (([], []), [])

def rorigin (I : Core1.Layout) (C : Core2.Scope) : sorigin → Origins.Origin
  | .scalar => .scalar
  | .loan source => .loan (rplace I C source)

def renv (I : Core1.Layout) (C : Core2.Scope) (env : senv) : Origins.Env :=
  env.map fun entry => (entry.1, rorigin I C entry.2)

theorem slookup_forget_other (env : senv) (n k : Nat) (hne : k ≠ n) :
    slookup k (sforget n env) = slookup k env := by
  unfold sforget
  induction env with
  | nil => rfl
  | cons entry rest ih =>
    obtain ⟨j, o⟩ := entry
    by_cases hn : n = j
    · subst j
      simp [slookup, hne, ih]
    · simp [slookup, hn, ih]

theorem slookup_forget (env : senv) (k n : Nat) (o : sorigin)
    (found : slookup k (sforget n env) = some o) : k ≠ n ∧ slookup k env = some o := by
  by_cases same : k = n
  · subst k
    exfalso
    unfold sforget at found
    induction env with
    | nil => simp [slookup] at found
    | cons entry rest ih =>
      obtain ⟨j, v⟩ := entry
      by_cases h : n = j <;> apply ih <;> simpa [h, slookup] using found
  · exact ⟨same, (slookup_forget_other env n k same).symm.trans found⟩

theorem sforget_absent (n : Nat) (env : senv) : n ∉ (sforget n env).map Prod.fst := by
  simp [sforget, List.mem_map, List.mem_filter]
  intro entry _ neq same
  exact neq same.symm

theorem slookup_insert (n : Nat) (o : sorigin) (env : senv) (k : Nat)
    (fresh : n ∉ env.map Prod.fst) :
    slookup k (sinsert n o env) = slookup k ((n, o) :: env) := by
  induction env with
  | nil => rfl
  | cons entry rest ih =>
    obtain ⟨j, v⟩ := entry
    simp only [List.map_cons, List.mem_cons, not_or] at fresh
    simp only [sinsert]
    split
    · rfl
    · by_cases kj : k = j
      · subst k
        simp [slookup, Ne.symm fresh.1]
      · simp [slookup, kj, ih fresh.2]

theorem slookup_bind (env : senv) (n : Nat) (o : sorigin) (k : Nat) :
    slookup k (senv_bind n o env) = if k = n then some o else slookup k env := by
  rw [senv_bind, slookup_insert _ _ _ _ (sforget_absent n env)]
  by_cases same : k = n
  · subst k
    simp [slookup]
  · simp [slookup, same, slookup_forget_other env n k same]

theorem slookup_in (k : Nat) (env : senv) (o : sorigin)
    (found : slookup k env = some o) : (k, o) ∈ env := by
  induction env with
  | nil => simp [slookup] at found
  | cons entry rest ih =>
    obtain ⟨j, v⟩ := entry
    by_cases same : k = j
    · subst k
      simp [slookup] at found
      subst v
      exact List.mem_cons_self ..
    · simp [slookup, same] at found
      exact List.mem_cons_of_mem _ (ih found)

end Core0.GraphNames

namespace Core0.GraphNames.Suffix

open Pilot.Ownership

abbrev suffixes := List (Nat × path)

def sfx (suffixes : Suffix.suffixes) (name : Nat) : path :=
  match suffixes with
  | [] => []
  | (key, fields) :: rest => if name = key then fields else sfx rest name

def sfx_del (name : Nat) (suffixes : Suffix.suffixes) :=
  suffixes.filter fun entry => !(entry.1 == name)

def sfx_put (name : Nat) (fields : path) (suffixes : Suffix.suffixes) : Suffix.suffixes :=
  (name, fields) :: sfx_del name suffixes

theorem sfx_del_eq_filter (name : Nat) (suffixes : Suffix.suffixes) :
    sfx_del name suffixes = suffixes.filter fun entry => entry.1 != name := by
  rfl

theorem sfx_del_preserves (name : Nat) (suffixes : Suffix.suffixes) (key : Nat)
    (different : key ≠ name) : sfx (sfx_del name suffixes) key = sfx suffixes key := by
  rw [sfx_del_eq_filter]
  induction suffixes with
  | nil => rfl
  | cons entry rest ih =>
    obtain ⟨n, fields⟩ := entry
    by_cases removed : n = name
    · subst n
      simp [sfx, different, ih]
    · by_cases hit : key = n
      · subst key
        simp [sfx, removed]
      · simp [sfx, removed, hit, ih]

theorem sfx_put_value (name : Nat) (fields : path) (suffixes : Suffix.suffixes) (key : Nat) :
    sfx (sfx_put name fields suffixes) key = if key = name then fields else sfx suffixes key := by
  by_cases same : key = name
  · subst key
    simp [sfx_put, sfx]
  · simp [sfx_put, sfx, same, sfx_del_preserves name suffixes key same]

end Core0.GraphNames.Suffix

namespace Core0.GraphNames

theorem renv_forget (I : Core1.Layout) (C : Core2.Scope) (n : Nat) (env : senv) :
    renv I C (sforget n env) = Origins.forget n (renv I C env) := by
  unfold renv sforget Origins.forget
  rw [List.filter_map]
  rfl

theorem renv_insert (I : Core1.Layout) (C : Core2.Scope) (n : Nat) (o : sorigin) (env : senv) :
    renv I C (sinsert n o env) = Origins.insert n (rorigin I C o) (renv I C env) := by
  induction env with
  | nil => rfl
  | cons entry rest ih =>
    obtain ⟨k, v⟩ := entry
    unfold renv at ih ⊢
    by_cases before : n < k <;> simp [sinsert, Origins.insert, before, ih]

theorem renv_bind (I : Core1.Layout) (C : Core2.Scope) (n : Nat) (o : sorigin) (env : senv) :
    renv I C (senv_bind n o env) = Origins.bind n (rorigin I C o) (renv I C env) := by
  simp [senv_bind, Origins.bind, renv_insert, renv_forget]

theorem renv_lookup (I : Core1.Layout) (C : Core2.Scope) (n : Nat) (env : senv) :
    Origins.lookup n (renv I C env) = (slookup n env).map (rorigin I C) := by
  induction env with
  | nil => rfl
  | cons entry rest ih =>
    obtain ⟨k, o⟩ := entry
    unfold renv at ih ⊢
    by_cases same : n = k <;> simp [Origins.lookup, slookup, same, ih]

end Core0.GraphNames
