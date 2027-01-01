import Pilot.BackfillGraphNames

set_option autoImplicit false
namespace Core0.GraphNames.Statements
open Pilot.Ownership Suffix

-- GraphNames.v:35-106. Check the full functions, without specializing their arguments.
theorem sfx_del_contract : ∀ (n : Nat) (sx : List (Nat × path)) (k : Nat),
    k ≠ n → sfx (sfx_del n sx) k = sfx sx k := Suffix.sfx_del_preserves

theorem sfx_put_contract : ∀ (n : Nat) (fs : path) (sx : List (Nat × path)) (k : Nat),
    sfx (sfx_put n fs sx) k = if k = n then fs else sfx sx k := Suffix.sfx_put_value

theorem renv_forget_contract : ∀ (I : Core1.Layout) (C : Core2.Scope) (n : Nat) (E : senv),
    renv I C (sforget n E) = Origins.forget n (renv I C E) := renv_forget

theorem renv_insert_contract : ∀ (I : Core1.Layout) (C : Core2.Scope) (n : Nat)
    (o : sorigin) (E : senv), renv I C (sinsert n o E) =
      Origins.insert n (rorigin I C o) (renv I C E) := renv_insert

theorem renv_bind_contract : ∀ (I : Core1.Layout) (C : Core2.Scope) (n : Nat)
    (o : sorigin) (E : senv), renv I C (senv_bind n o E) =
      Origins.bind n (rorigin I C o) (renv I C E) := renv_bind

theorem renv_lookup_contract : ∀ (I : Core1.Layout) (C : Core2.Scope) (n : Nat) (E : senv),
    Origins.lookup n (renv I C E) = Option.map (rorigin I C) (slookup n E) := renv_lookup

theorem slookup_forget_other_contract : ∀ (E : senv) (n k : Nat),
    k ≠ n → slookup k (sforget n E) = slookup k E := slookup_forget_other

theorem slookup_forget_contract : ∀ (E : senv) (k n : Nat) (o : sorigin),
    slookup k (sforget n E) = some o → k ≠ n ∧ slookup k E = some o := slookup_forget

theorem slookup_insert_contract : ∀ (n : Nat) (o : sorigin) (E : senv) (k : Nat),
    n ∉ List.map Prod.fst E → slookup k (sinsert n o E) = slookup k ((n,o) :: E) := slookup_insert

theorem sforget_absent_contract : ∀ (n : Nat) (E : senv),
    n ∉ List.map Prod.fst (sforget n E) := sforget_absent

theorem slookup_bind_contract : ∀ (E : senv) (n : Nat) (o : sorigin) (k : Nat),
    slookup k (senv_bind n o E) = if k = n then some o else slookup k E := slookup_bind

theorem slookup_in_contract : ∀ (k : Nat) (E : senv) (o : sorigin),
    slookup k E = some o → (k,o) ∈ E := slookup_in

-- Lean helper, outside the historical count.
theorem filter_contract : ∀ (n : Nat) (sx : List (Nat × path)),
    sfx_del n sx = List.filter (fun p => p.1 != n) sx := Suffix.sfx_del_eq_filter

-- Reduction and boundary checks.
theorem frame (E : senv) (sx : List (Nat × path)) (ws : List Live.Writer) :
    sact ((E,sx),ws) = E ∧ ssx ((E,sx),ws) = sx ∧ sws ((E,sx),ws) = ws ∧
    no_names = (([],[]),[]) := ⟨rfl,rfl,rfl,rfl⟩

theorem realization (I : Core1.Layout) (C : Core2.Scope) (s : GraphForward.Source)
    (n : Nat) (E : List (Nat × sorigin)) :
    rorigin I C .scalar = .scalar ∧ rorigin I C (.loan s) = .loan (GraphForward.rplace I C s) ∧
    renv I C ((n,.loan s)::E) = (n,Origins.Origin.loan (GraphForward.rplace I C s)) :: renv I C E :=
  ⟨rfl,rfl,rfl⟩

theorem granted : renv ⟨10,[]⟩ ⟨⟨[Core1.lendGrant .Shared (7,[.Snd]) []],[some 0]⟩,[]⟩
    [(8,.loan (.param 0 [.Fst])),(2,.loan (.loc (3,[.Snd]))),(8,.scalar),(1,.loan (.param 1 []))] =
    ([(8,.loan (7,[.Snd,.Fst])),(2,.loan (13,[.Snd])),(8,.scalar),(1,.loan (0,[]))] : Origins.Env) := rfl

theorem unsorted (a b c d x : sorigin) :
    slookup 4 [(4,a),(2,b),(4,c)] = some a ∧
    sinsert 4 x [(4,a),(2,b),(9,c),(1,d)] = [(4,a),(2,b),(4,x),(9,c),(1,d)] ∧
    senv_bind 4 x [(4,a),(9,b),(2,c),(4,d),(9,a)] = [(4,x),(9,b),(2,c),(9,a)] :=
  ⟨rfl,rfl,rfl⟩

theorem freshness_required :
    slookup 1 (sinsert 1 .scalar [(1,.loan (.param 2 []))]) ≠
      slookup 1 [(1,.scalar),(1,.loan (.param 2 []))] := by
  intro h
  cases h

theorem suffix_duplicates (a b c d : path) :
    sfx [(3,a),(1,b),(3,c)] 3 = a ∧ sfx [(3,a)] 1 = [] ∧
    sfx_put 3 d [(3,a),(1,b),(3,c),(1,a)] = [(3,d),(1,b),(1,a)] := ⟨rfl,rfl,rfl⟩

theorem distinct_required : sfx (sfx_del 3 [(3,[.Fst])]) 3 ≠ sfx [(3,[.Fst])] 3 := by
  intro h
  cases h

end Core0.GraphNames.Statements
