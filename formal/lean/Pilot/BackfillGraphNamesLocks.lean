import Pilot.BackfillGraphNames

set_option autoImplicit false

namespace Core0.GraphNames

open Pilot.Ownership
open Core0.GraphForward

theorem in_sinsert (b : Nat × sorigin) (n : Nat) (o : sorigin) (env : senv) :
    b ∈ sinsert n o env → b = (n, o) ∨ b ∈ env := by
  induction env with
  | nil => simp [sinsert]
  | cons entry rest ih =>
    rcases entry with ⟨k, v⟩
    by_cases before : n < k
    · simp only [sinsert, if_pos before, List.mem_cons]
      intro h
      rcases h with h | h
      · exact Or.inl h
      · exact Or.inr h
    · simp only [sinsert, if_neg before, List.mem_cons]
      intro h
      rcases h with h | h
      · exact Or.inr (Or.inl h)
      · rcases ih h with eq | old
        · exact Or.inl eq
        · exact Or.inr (Or.inr old)

theorem in_senv_bind (b : Nat × sorigin) (n : Nat) (o : sorigin) (env : senv) :
    b ∈ senv_bind n o env → b = (n, o) ∨ b ∈ env := by
  intro h
  rcases in_sinsert b n o (sforget n env) h with eq | kept
  · exact Or.inl eq
  · exact Or.inr ((List.mem_filter.mp kept).1)

theorem in_sforget (b : Nat × sorigin) (n : Nat) (env : senv) :
    b ∈ sforget n env → b ∈ env := fun h => (List.mem_filter.mp h).1

-- GraphNames.v:126-149. Keep shadowed loans and lock writer roots, not selections.
def nlocks (E : senv) (ws : List Live.Writer) : List (mode × Source) :=
  E.bind (fun b => match b.2 with
    | .loan s => [(.Shared, s)]
    | .scalar => []) ++ ws.map (fun w => (.Exclusive, .loc w.root))

def nl (nm : snm) := nlocks (sact nm) (sws nm)

theorem nlocks_sub (d0 : Core2.Definition) (E E' : senv) (ws ws' : List Live.Writer)
    (sub : ∀ b ∈ E', b ∈ E ∨ ∀ s, b.2 = .loan s → valid d0 (.Shared,s) = true)
    (ok : ∀ y ∈ nlocks E ws, valid d0 y = true) :
    ∀ y ∈ nlocks E' ws', valid d0 y = true := by
  intro y hy
  rcases List.mem_append.mp hy with shared | writer
  · obtain ⟨b,hb,hit⟩ := List.mem_bind.mp shared
    rcases sub b hb with old | fresh
    · exact ok y (List.mem_append.mpr (.inl (List.mem_bind.mpr ⟨b,old,hit⟩)))
    · cases h : b.2 with
      | scalar => simp [h] at hit
      | loan s =>
        simp [h] at hit
        subst y
        exact fresh s h
  · obtain ⟨w,_,rfl⟩ := List.mem_map.mp writer
    rfl

theorem nlocks_loan (d0 : Core2.Definition) (E : senv) (ws : List Live.Writer) (k : Nat) (s : Source)
    (ok : ∀ y ∈ nlocks E ws, valid d0 y = true) (member : (k, .loan s) ∈ E) :
    valid d0 (.Shared,s) = true := by
  apply ok
  exact List.mem_append.mpr (.inl (List.mem_bind.mpr ⟨(k,.loan s),member,List.mem_cons_self ..⟩))

open Suffix

-- Suffixes of absent or scalar names need not agree.
def nrel (d0 : Core2.Definition) (I : Core1.Layout) (C : Core2.Scope) (nm : snm) (ns : Live.Names) : Prop :=
  ns.active = renv I C (sact nm) ∧ ns.writers = sws nm ∧
  (∀ k s, slookup k (sact nm) = some (.loan s) → ns.suffix k = sfx (ssx nm) k) ∧
  ∀ y ∈ nl nm, valid d0 y = true

theorem nrel_valid (d0 : Core2.Definition) (I : Core1.Layout) (C : Core2.Scope) (nm : snm) (ns : Live.Names)
    (rel : nrel d0 I C nm ns) : ∀ y ∈ nl nm, valid d0 y = true := rel.2.2.2

theorem nrel_empty (d0 : Core2.Definition) (I : Core1.Layout) (C : Core2.Scope) :
    nrel d0 I C no_names Live.empty := by
  refine ⟨rfl,rfl,?_,?_⟩
  · intro k s h
    cases h
  · intro y h
    cases h

def sbind (nm : snm) (n : Nat) (s : Source) (fs : path) : snm :=
  ((senv_bind n (.loan s) (sact nm), sfx_put n fs (ssx nm)), sws nm)

theorem nrel_bind (d0 : Core2.Definition) (I : Core1.Layout) (C : Core2.Scope)
    (nm : snm) (ns : Live.Names) (n : Nat) (s : Source) (fs : path)
    (vs : valid d0 (.Shared,s) = true) (rel : nrel d0 I C nm ns) :
    nrel d0 I C (sbind nm n s fs) (Live.bind ns n (rplace I C s) fs) := by
  obtain ⟨active,writers,suffix,ok⟩ := rel
  refine ⟨?_,writers,?_,?_⟩
  · simp only [Live.bind, active, sact, sbind, renv_bind, rorigin]
  · intro k q found
    simp only [sact, sbind, slookup_bind] at found
    simp only [Live.bind, ssx, sbind, sfx_put_value, beq_iff_eq]
    by_cases same : k = n
    · simp [same]
    · simp only [if_neg same] at found ⊢
      exact suffix k q found
  · refine nlocks_sub d0 (sact nm) (senv_bind n (.loan s) (sact nm)) (sws nm) (sws nm) ?_ ok
    intro b hb
    rcases in_senv_bind _ _ _ _ hb with rfl | old
    · right
      intro q h
      cases h
      exact vs
    · exact .inl old

def schange (nm : snm) : Origins.Op → Option snm
  | .assignView dst src =>
    match slookup src (sact nm) with
    | some o => some ((senv_bind dst o (sact nm), sfx_put dst (sfx (ssx nm) src) (ssx nm)), sws nm)
    | none => none
  | .last n => some ((sforget n (sact nm), sfx_del n (ssx nm)), sws nm)
  | _ => none

theorem nrel_change (d0 : Core2.Definition) (I : Core1.Layout) (C : Core2.Scope)
    (nm : snm) (ns : Live.Names) (a : Origins.Op) (nm' : snm)
    (rel : nrel d0 I C nm ns) (changed : schange nm a = some nm') :
    ∃ ns', Live.change ns a = some ns' ∧ nrel d0 I C nm' ns' := by
  obtain ⟨active,writers,suffix,ok⟩ := rel
  unfold Live.change
  rw [active]
  cases a <;> simp only [schange] at changed <;> try contradiction
  case assignView dst src =>
    cases source : slookup src (sact nm) with
    | none => simp [source] at changed
    | some o =>
      simp only [source, Option.some.injEq] at changed
      subst nm'
      simp only [Origins.transfer, renv_lookup, source, Option.map_some]
      refine ⟨_,rfl,?_,writers,?_,?_⟩
      · simp only [sact, renv_bind]
      · intro k q found
        simp only [sact, slookup_bind] at found
        simp only [ssx, sfx_put_value, beq_iff_eq]
        by_cases same : k = dst
        · simp only [if_pos same] at found ⊢
          cases found
          exact suffix src q source
        · simp only [if_neg same] at found ⊢
          exact suffix k q found
      · refine nlocks_sub d0 (sact nm) (senv_bind dst o (sact nm)) (sws nm) (sws nm) ?_ ok
        intro b hb
        rcases in_senv_bind _ _ _ _ hb with rfl | old
        · right
          intro q h
          change o = .loan q at h
          subst o
          exact nlocks_loan d0 (sact nm) (sws nm) src q ok (slookup_in _ _ _ source)
        · exact .inl old
  case last n =>
    cases changed
    rw [Origins.transfer]
    refine ⟨_,rfl,?_,writers,?_,?_⟩
    · simp only [sact, renv_forget]
    · intro k q found
      obtain ⟨ne,old⟩ := slookup_forget (sact nm) k n (.loan q) found
      exact (suffix k q old).trans (sfx_del_preserves n (ssx nm) k ne).symm
    · exact nlocks_sub d0 (sact nm) (sforget n (sact nm)) (sws nm) (sws nm)
        (fun b hb => .inl (in_sforget b n _ hb)) ok

def swriters (nm : snm) (ws : List Live.Writer) : snm := ((sact nm, ssx nm), ws)

theorem nrel_writers (d0 : Core2.Definition) (I : Core1.Layout) (C : Core2.Scope)
    (nm : snm) (ns : Live.Names) (ws : List Live.Writer) (rel : nrel d0 I C nm ns) :
    nrel d0 I C (swriters nm ws) (Live.replace ns ws) := by
  obtain ⟨active,_,suffix,ok⟩ := rel
  exact ⟨active,rfl,suffix,nlocks_sub d0 (sact nm) (sact nm) (sws nm) ws (fun _ h => .inl h) ok⟩

end Core0.GraphNames
