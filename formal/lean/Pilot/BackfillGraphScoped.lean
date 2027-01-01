import Pilot.BackfillGraphPrivateFrame

set_option autoImplicit false
namespace Core0.GraphScoped
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphForward GraphNested GraphScope GraphRegion GraphView GraphJobs GraphNames GraphIndex GraphPrivate
open Core1 (Formals Origins Layout Grant originIndices originLocks localPlace readyAt)
open Core2 (Definition Scope Argument inputsOk authorize protect atomAllowed)

-- This caller rule starts after cleanup. Shape does not prove provenance.
structure ScopedResult where
  payload : Ty
  derives : Origins

def single_origin (ps : Formals) (r : ScopedResult) : Option (Nat × Ty) :=
  match originIndices ps r.derives with
  | [i] => match ps[i]? with
    | some (.byBorrow,t) => some (i,t)
    | _ => none
  | _ => none

def bind_scoped (ps : Formals) (r : ScopedResult) (gs : List (Option Grant)) (X : Scope)
    (M : Store) (v : Value) : Option (Store × Scope) :=
  match single_origin ps r with
  | some (i,_) => match gs[i]?, originLocks gs .Shared [i] with
    | some (some g), some L => match g.grantMode with
      | .Shared => if shapeEq (shape v) r.payload then
          some (M ++ [occupied v], protect X ((.Shared,(M.length,[])) :: L)) else none
      | .Exclusive => none
    | _, _ => none
  | none => none

abbrev ScopedRow := Row8 × (Nat × Source)

def scoped_cont (rows : List ScopedRow) (ps : Formals) (r : ScopedResult)
    (gsym : List (Option Plan)) (q : Nat) (G : Facts) (ls : List LJ) (nm : snm) : Bool :=
  match single_origin ps r with
  | some (i,_) => match gsym[i]? with
    | some (some ((.Shared,s),_)) => rows.any fun row =>
        present8 [row.1] q (G ++ [mark true r.payload]) ls nm &&
        row.2.1 == G.length && srcEqb row.2.2 s
    | _ => false
  | none => false

theorem scoped_cont_in (rows : List ScopedRow) (ps : Formals) (r : ScopedResult)
    (gsym : List (Option Plan)) (q : Nat) (G : Facts) (ls : List LJ) (nm : snm) :
    scoped_cont rows ps r gsym q G ls nm = true →
    ∃ i t s ch, single_origin ps r = some (i,t) ∧ ps[i]? = some (.byBorrow,t) ∧
      gsym[i]? = some (some ((.Shared,s),ch)) ∧
      ((((q,G ++ [mark true r.payload]),ls),nm),(G.length,s)) ∈ rows := by
  intro h
  unfold scoped_cont at h
  split at h <;> try contradiction
  rename_i i t one
  split at h <;> try contradiction
  rename_i s ch atI
  obtain ⟨⟨row,k,src⟩,mem,ok⟩ := List.any_eq_true.mp h
  simp only [Bool.and_eq_true, beq_iff_eq] at ok
  have eq := List.mem_singleton.mp (present8In _ _ _ _ _ ok.1.1)
  refine ⟨i,t,s,ch,one,?_,atI,?_⟩
  · unfold single_origin at one
    split at one <;> try contradiction
    split at one <;> try contradiction
    cases one
    assumption
  · rw [← eq,ok.1.2,srcEqbSpec _ _ ok.2] at mem
    exact mem

theorem append_payload (F : Facts) (M : Store) (v : Value) (t : Ty) :
    Matches F M → shape v = t → Matches (F ++ [mark true t]) (M ++ [occupied v]) := by
  rintro h rfl
  exact Core1.relatedApp h (.cons (Core0.filled v) .nil)

theorem scoped_back_single (I : Layout) (C X : Scope) (P G : Facts) (d : Definition)
    (r : ScopedResult) (gsym : List (Option Plan)) (rows : List ScopedRow) (q : Nat)
    (ls : List LJ) (nm : snm) (M : Store) (v : Value) :
    I.bottom = P.length → inputsOk (P ++ G) X d (realG3 I C gsym) →
    Matches (P ++ G) M → shape v = r.payload →
    scoped_cont rows d.parameters r gsym q G ls nm = true →
    ∃ i t s, single_origin d.parameters r = some (i,t) ∧
      (∃ ch, gsym[i]? = some (some ((.Shared,s),ch))) ∧
      ((((q,G ++ [mark true r.payload]),ls),nm),(G.length,s)) ∈ rows ∧
      readyAt (P ++ G) (rplace I C s) t ∧
      bind_scoped d.parameters r (realG3 I C gsym) X M v =
        some (M ++ [occupied v],protect X (realL I C [(.Shared,.loc (G.length,[])),(.Shared,s)])) ∧
      Matches (P ++ (G ++ [mark true r.payload])) (M ++ [occupied v]) := by
  intro base inputs hm sh cont
  obtain ⟨i,t,s,ch,one,formal,atI,row⟩ := scoped_cont_in _ _ _ _ _ _ _ _ cont
  obtain ⟨g,gn,_,_,_,rd⟩ := paramGrant _ _ _ _ i .byBorrow t .Shared inputs formal rfl
  simp only [realG3,List.getElem?_map,atI,Option.map] at gn
  cases gn
  refine ⟨i,t,s,one,⟨ch,atI⟩,row,rd,?_,?_⟩
  · simp only [bind_scoped,one,originLocksReal]
    simp only [viewFootprint,realG3,List.getElem?_map,atI,Option.map,rg3,Core1.lendGrant,
      sh,shapeEqRefl,if_true,← Core1.matchesLength hm,List.length_append,realL,realLoans,
      List.map_cons,List.map_nil,resolvePlace,localPlace,base]
  · rw [← List.append_assoc]
    exact append_payload _ _ _ _ hm sh

section Caller
variable (d0 : Definition) (P : Facts) (c : Scope) (gs0 : List (Option Grant))
local notation "IL" => I5 d0 P
local notation "CS" => C5 c gs0

theorem scoped_back_frame (ls : List LJ) (Ss : Layers) (nm : snm) (ns : Live.Names)
    (d : Definition) (args : List Argument) (L : List (mode × Source)) (gsym : List (Option Plan))
    (G : Facts) (r : ScopedResult) (rows : List ScopedRow) (q : Nat) (M : Store) (v : Value) :
    inputsOk P c d0 gs0 → disjointGrants gs0 → wfl d0 (ls.map Prod.fst) → nrel d0 IL CS nm ns → VS d0 Ss →
    symReserve3 d0 (ls.map Prod.fst) true [] d.parameters (args.map plain) = some (L,gsym) →
    ready5 d0 (ls.map Prod.fst) (Ss ++ [nl nm]) d gsym G = true →
    Matches (P ++ G) M → shape v = r.payload → scoped_cont rows d.parameters r gsym q G ls nm = true →
    let X := effective (frame8 d0 P c gs0 ls Ss ns)
    ∃ i t s, single_origin d.parameters r = some (i,t) ∧ found CS s ∧
      ((((q,G ++ [mark true r.payload]),ls),nm),(G.length,s)) ∈ rows ∧
      readyAt (P ++ (G ++ [mark true r.payload])) (rplace IL CS s) t ∧
      bind_scoped d.parameters r (realG3 IL CS gsym) X M v =
        some (M ++ [occupied v],protect X (realL IL CS [(.Shared,.loc (G.length,[])),(.Shared,s)])) ∧
      Matches (P ++ (G ++ [mark true r.payload])) (M ++ [occupied v]) := by
  intro inputs dis w rel vs plan rd hm sh cont X
  obtain ⟨res,_,ent⟩ := nestedReserve5 P c d0 gs0 inputs dis _ _ d args L gsym G w
    (VS_names d0 Ss _ vs (nrel_valid _ _ _ _ _ rel)) plan rd
  have call : inputsOk (P ++ G) X d (realG3 IL CS gsym) := by
    dsimp only [X]
    rw [eff8 d0 P c gs0 ls Ss nm ns rel]
    exact pushed_inputs d0 P c gs0 inputs dis ls Ss d gsym G nm ns w rel vs ent rd
      (reserveDisjoint _ _ _ _ _ _ _ _ res)
  obtain ⟨i,t,s,one,⟨ch,nth⟩,row,atS,bind,store⟩ :=
    scoped_back_single IL CS X P G d r gsym rows q ls nm M v rfl call hm sh cont
  refine ⟨i,t,s,one,foundValid P c d0 gs0 inputs .Shared s (ent _ (List.mem_iff_getElem?.mpr ⟨i,nth⟩)).1,
    row,?_,bind,store⟩
  rw [← List.append_assoc]
  exact Core2.readyAtAppend _ atS
end Caller

theorem scoped_access (I : Layout) (X : Scope) (slot origin : place) (i : intent)
    (a : access) (p : place) (via : List Nat) :
    authorize I (protect X [(.Shared,slot),(.Shared,origin)]) i a = some (p,via) ↔
    authorize I X i a = some (p,via) ∧
      (i = .Read ∨ (overlaps p slot = false ∧ overlaps p origin = false)) := by
  constructor
  · intro h
    obtain ⟨raw,cl⟩ := Core2.authorizeParts h
    simp only [protect,GraphCall.clearApp,Bool.and_eq_true] at raw cl
    refine ⟨by simp [authorize,raw,cl.2],?_⟩
    cases i
    · exact .inl rfl
    · right
      simpa [clear_of] using cl.1
  · rintro ⟨h,e⟩
    apply authorizeProtect _ _ _ _ _ _ _ h
    rcases e with rfl | ⟨s,o⟩
    · rfl
    · cases i <;> simp [clear_of,s,o]

theorem scoped_move (I : Layout) (X : Scope) (slot origin p : place) :
    atomAllowed I (protect X [(.Shared,slot),(.Shared,origin)]) (.move p) = true →
    overlaps (localPlace I p) slot = false ∧ overlaps (localPlace I p) origin = false ∧
    atomAllowed I X (.move p) = true := by
  simp [atomAllowed,protect,GraphCall.clearApp,clear_of,and_assoc]

end Core0.GraphScoped
