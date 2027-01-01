import Pilot.BackfillGraphNamesLocks

set_option autoImplicit false

namespace Core0.GraphNames.Statements

theorem in_sinsert_contract : ∀ (b : Nat × sorigin) (n : Nat) (o : sorigin) (E : senv),
    b ∈ sinsert n o E → b = (n, o) ∨ b ∈ E := in_sinsert

theorem in_senv_bind_contract : ∀ (b : Nat × sorigin) (n : Nat) (o : sorigin) (E : senv),
    b ∈ senv_bind n o E → b = (n, o) ∨ b ∈ E := in_senv_bind

theorem in_sforget_contract : ∀ (b : Nat × sorigin) (n : Nat) (E : senv),
    b ∈ sforget n E → b ∈ E := in_sforget

open Pilot.Ownership GraphForward Suffix

theorem nlocks_sub_contract : ∀ (d0 : Core2.Definition) (E E' : senv) (ws ws' : List Live.Writer),
    (∀ b ∈ E', b ∈ E ∨ ∀ s : Source, b.2 = .loan s → GraphForward.valid d0 (.Shared,s) = true) →
    (∀ y ∈ nlocks E ws, GraphForward.valid d0 y = true) →
    ∀ y ∈ nlocks E' ws', GraphForward.valid d0 y = true := nlocks_sub

theorem nlocks_loan_contract : ∀ (d0 : Core2.Definition) (E : senv) (ws : List Live.Writer)
    (k : Nat) (s : Source), (∀ y ∈ nlocks E ws, GraphForward.valid d0 y = true) →
    (k, .loan s) ∈ E → GraphForward.valid d0 (.Shared,s) = true := nlocks_loan

theorem nrel_valid_contract : ∀ (d0 : Core2.Definition) (I : Core1.Layout) (C : Core2.Scope)
    (nm : snm) (ns : Live.Names), nrel d0 I C nm ns →
    ∀ y ∈ nl nm, GraphForward.valid d0 y = true := nrel_valid

theorem nrel_empty_contract : ∀ (d0 : Core2.Definition) (I : Core1.Layout) (C : Core2.Scope),
    nrel d0 I C no_names Live.empty := nrel_empty

theorem nrel_bind_contract : ∀ (d0 : Core2.Definition) (I : Core1.Layout) (C : Core2.Scope)
    (nm : snm) (ns : Live.Names) (n : Nat) (s : Source) (fs : path),
    GraphForward.valid d0 (.Shared,s) = true → nrel d0 I C nm ns →
    nrel d0 I C (sbind nm n s fs) (Live.bind ns n (GraphForward.rplace I C s) fs) := nrel_bind

theorem nrel_change_contract : ∀ (d0 : Core2.Definition) (I : Core1.Layout) (C : Core2.Scope)
    (nm : snm) (ns : Live.Names) (a : Origins.Op) (nm' : snm),
    nrel d0 I C nm ns → schange nm a = some nm' →
    ∃ ns' : Live.Names, Live.change ns a = some ns' ∧ nrel d0 I C nm' ns' := nrel_change

theorem nrel_writers_contract : ∀ (d0 : Core2.Definition) (I : Core1.Layout) (C : Core2.Scope)
    (nm : snm) (ns : Live.Names) (ws : List Live.Writer), nrel d0 I C nm ns →
    nrel d0 I C (swriters nm ws) (Live.replace ns ws) := nrel_writers

-- Check definitions independently of the statements that use them.
theorem relation (d : Core2.Definition) (I : Core1.Layout) (C : Core2.Scope)
    (nm : snm) (ns : Live.Names) : nrel d I C nm ns ↔
    ns.active = renv I C nm.1.1 ∧ ns.writers = nm.2 ∧
    (∀ n s, slookup n nm.1.1 = some (.loan s) → ns.suffix n = sfx nm.1.2 n) ∧
    ∀ y ∈ nlocks nm.1.1 nm.2, GraphForward.valid d y = true := Iff.rfl

theorem lock_order (s t : Source) (w v : Live.Writer) :
    nl (([(4,.scalar),(4,.loan s),(1,.loan t),(4,.loan s)],[(4,[.Fst])]),[w,v]) =
    [(.Shared,s),(.Shared,t),(.Shared,s),(.Exclusive,.loc w.root),(.Exclusive,.loc v.root)] := rfl

theorem formals (d : Core2.Definition) (t : Pilot.Memory.Ty) (fs : path) :
    let ps : Core1.Formals := [(.byBorrow,t),(.byMut,t),(.byTake,t)]
    let fn := { d with parameters := ps }
    valid fn (.Shared,.param 0 fs) = true ∧ valid fn (.Exclusive,.param 0 fs) = false ∧
    valid fn (.Shared,.param 1 fs) = true ∧ valid fn (.Exclusive,.param 1 fs) = true ∧
    valid fn (.Shared,.param 2 fs) = false ∧ valid fn (.Shared,.param 3 fs) = false ∧
    valid fn (.Exclusive,.loc (9,fs)) = true := ⟨rfl,rfl,rfl,rfl,rfl,rfl,rfl⟩

theorem grants (pending : loans) (I : Core1.Layout) (g h : Core1.Grant) (fs : path) :
    let C : Core2.Scope := ⟨⟨[g,h],[some 1,none,some 2]⟩,pending⟩
    rplace I C (.param 0 fs) = (h.target.1,h.target.2 ++ fs) ∧
    rplace I C (.param 1 fs) = (0,[]) ∧ rplace I C (.param 2 fs) = (0,[]) ∧
    rplace I C (.param 3 fs) = (0,[]) ∧ rplace I C (.loc (7,fs)) = (I.bottom+7,fs) :=
  ⟨rfl,rfl,rfl,rfl,rfl⟩

theorem rejected (nm : snm) (n : Nat) (o : Origins.Origin) (p : place) :
    schange nm (.bind n o) = none ∧ schange nm (.use n) = none ∧
    schange nm (.write p) = none ∧ schange nm .pass = none ∧ schange nm .unknown = none ∧
    schange no_names (.assignView n n) = none ∧
    Live.change Live.empty (.assignView n n) = none := ⟨rfl,rfl,rfl,rfl,rfl,rfl,rfl⟩

theorem changes (s : Source) (fs : path) (ws : List Live.Writer) :
    let nm : snm := (([(1,.scalar),(2,.loan s),(2,.scalar)],[(1,[]),(2,fs),(2,[])]),ws)
    schange nm (.assignView 2 1) = some (([(1,.scalar),(2,.scalar)],[(2,[]),(1,[])]),ws) ∧
    schange nm (.assignView 2 2) = some (([(1,.scalar),(2,.loan s)],[(2,fs),(1,[])]),ws) ∧
    schange nm (.last 2) = some (([(1,.scalar)],[(1,[])]),ws) ∧
    schange nm (.last 0) = some nm ∧
    sbind nm 2 s fs = (([(1,.scalar),(2,.loan s)],[(2,fs),(1,[])]),ws) := ⟨rfl,rfl,rfl,rfl,rfl⟩

theorem invalid_bind (d : Core2.Definition) (I : Core1.Layout) (C : Core2.Scope) (ns : Live.Names) :
    ¬ nrel { d with parameters := [] } I C (sbind no_names 0 (.param 0 []) []) ns := by
  intro rel
  have bad := rel.2.2.2 (.Shared,.param 0 []) (List.mem_cons_self ..)
  cases bad

end Core0.GraphNames.Statements
