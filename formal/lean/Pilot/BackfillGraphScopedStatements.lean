import Pilot.BackfillGraphScopedControls

set_option autoImplicit false
namespace Core0.GraphScoped.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphForward GraphNested GraphScope GraphRegion GraphView GraphJobs GraphNames GraphIndex GraphPrivate
open Core1 (lendGrant Formals Origins Layout Grant originIndices originLocks localPlace readyAt selector handed paramFact)
open Core2 (extend emptyScope Definition Scope Argument inputsOk authorize protect atomAllowed returnScope)

section

theorem single_equation (ps : Formals) (r : ScopedResult) : single_origin ps r =
    (match originIndices ps r.derives with
    | [i] => match ps[i]? with
      | some (.byBorrow,t) => some (i,t)
      | _ => none
    | _ => none) := rfl

theorem binding (ps : Formals) (r : ScopedResult) (gs : List (Option Grant)) (X : Scope) (M : Store) (v : Value) :
    bind_scoped ps r gs X M v = (match single_origin ps r with
    | some (i,_) => match gs[i]?, originLocks gs .Shared [i] with
      | some (some g),some L => match g.grantMode with
        | .Shared => if shapeEq (shape v) r.payload then
            some (M ++ [occupied v],protect X ((.Shared,(M.length,[])) :: L)) else none
        | .Exclusive => none
      | _,_ => none
    | none => none) := rfl

theorem continuation (rows : List ScopedRow) (ps : Formals) (r : ScopedResult) (gs : List (Option Plan))
    (q : Nat) (G : Facts) (ls : List LJ) (nm : snm) : scoped_cont rows ps r gs q G ls nm =
    (match single_origin ps r with
    | some (i,_) => match gs[i]? with
      | some (some ((.Shared,s),_)) => rows.any fun row => present8 [row.1] q (G ++ [mark true r.payload]) ls nm &&
          row.2.1 == G.length && srcEqb row.2.2 s
      | _ => false
    | none => false) := rfl

theorem scoped_cont_in_type : ∀ (rows : List ScopedRow) (ps : Formals) (r : ScopedResult)
    (gsym : List (Option Plan)) (q : Nat) (G : Facts) (ls : List LJ) (nm : snm),
    scoped_cont rows ps r gsym q G ls nm = true →
    ∃ i t s ch, single_origin ps r = some (i,t) ∧ ps[i]? = some (.byBorrow,t) ∧
      gsym[i]? = some (some ((.Shared,s),ch)) ∧
      ((((q,G ++ [mark true r.payload]),ls),nm),(G.length,s)) ∈ rows :=
  scoped_cont_in

theorem append_payload_type : ∀ (F : Facts) (M : Store) (v : Value) (t : Ty),
    Matches F M → shape v = t → Matches (F ++ [mark true t]) (M ++ [occupied v]) :=
  append_payload

theorem scoped_back_single_type : ∀ (I : Layout) (C X : Scope) (P G : Facts) (d : Definition)
    (r : ScopedResult) (gsym : List (Option Plan)) (rows : List ScopedRow) (q : Nat)
    (ls : List LJ) (nm : snm) (M : Store) (v : Value),
    I.bottom = P.length → inputsOk (P ++ G) X d (realG3 I C gsym) →
    Matches (P ++ G) M → shape v = r.payload →
    scoped_cont rows d.parameters r gsym q G ls nm = true →
    ∃ i t s, single_origin d.parameters r = some (i,t) ∧
      (∃ ch, gsym[i]? = some (some ((.Shared,s),ch))) ∧
      ((((q,G ++ [mark true r.payload]),ls),nm),(G.length,s)) ∈ rows ∧
      readyAt (P ++ G) (rplace I C s) t ∧
      bind_scoped d.parameters r (realG3 I C gsym) X M v =
        some (M ++ [occupied v],protect X (realL I C [(.Shared,.loc (G.length,[])),(.Shared,s)])) ∧
      Matches (P ++ (G ++ [mark true r.payload])) (M ++ [occupied v]) :=
  scoped_back_single

theorem scoped_back_frame_type : ∀ (d0 : Definition) (P : Facts) (c : Scope) (gs0 : List (Option Grant))
    (ls : List LJ) (Ss : Layers) (nm : snm) (ns : Live.Names)
    (d : Definition) (args : List Argument) (L : List (mode × Source)) (gsym : List (Option Plan))
    (G : Facts) (r : ScopedResult) (rows : List ScopedRow) (q : Nat) (M : Store) (v : Value),
    inputsOk P c d0 gs0 → disjointGrants gs0 → wfl d0 (ls.map Prod.fst) → nrel d0 (I5 d0 P) (C5 c gs0) nm ns → VS d0 Ss →
    symReserve3 d0 (ls.map Prod.fst) true [] d.parameters (args.map plain) = some (L,gsym) →
    ready5 d0 (ls.map Prod.fst) (Ss ++ [nl nm]) d gsym G = true →
    Matches (P ++ G) M → shape v = r.payload → scoped_cont rows d.parameters r gsym q G ls nm = true →
    let X := effective (frame8 d0 P c gs0 ls Ss ns)
    ∃ i t s, single_origin d.parameters r = some (i,t) ∧ found (C5 c gs0) s ∧
      ((((q,G ++ [mark true r.payload]),ls),nm),(G.length,s)) ∈ rows ∧
      readyAt (P ++ (G ++ [mark true r.payload])) (rplace (I5 d0 P) (C5 c gs0) s) t ∧
      bind_scoped d.parameters r (realG3 (I5 d0 P) (C5 c gs0) gsym) X M v =
        some (M ++ [occupied v],protect X (realL (I5 d0 P) (C5 c gs0) [(.Shared,.loc (G.length,[])),(.Shared,s)])) ∧
      Matches (P ++ (G ++ [mark true r.payload])) (M ++ [occupied v]) :=
  scoped_back_frame

theorem scoped_access_type : ∀ (I : Layout) (X : Scope) (slot origin : place) (i : intent)
    (a : access) (p : place) (via : List Nat),
    authorize I (protect X [(.Shared,slot),(.Shared,origin)]) i a = some (p,via) ↔
    authorize I X i a = some (p,via) ∧
      (i = .Read ∨ (overlaps p slot = false ∧ overlaps p origin = false)) :=
  scoped_access

theorem scoped_move_type : ∀ (I : Layout) (X : Scope) (slot origin p : place),
    atomAllowed I (protect X [(.Shared,slot),(.Shared,origin)]) (.move p) = true →
    overlaps (localPlace I p) slot = false ∧ overlaps (localPlace I p) origin = false ∧
    atomAllowed I X (.move p) = true :=
  scoped_move
end

section
open Core0.GraphScoped.Controls
open CallCases (run never)

theorem accepts_type : check [next 7 1 field_source] = true :=
  Controls.accepts

theorem cannot_mix_rows_type : check [next 7 1 (.loc (0,[.Snd])),next 8 1 field_source,next 7 0 field_source] = false :=
  Controls.cannot_mix_rows

theorem needs_initialized_result_type : check [((((7,G ++ [mark false pair.payload]),[]),no_names),(1,field_source))] = false :=
  Controls.needs_initialized_result

theorem restricted_type : single_origin ps ⟨intTy,.named []⟩ = none ∧ single_origin ps ⟨intTy,.named [0]⟩ = none ∧
    single_origin ps ⟨intTy,.named [2]⟩ = none ∧ single_origin [(.byMut,intTy)] pair = none ∧
    single_origin [(.byBorrow,intTy),(.byBorrow,intTy)] pair = none ∧
    scoped_cont [next 7 1 field_source] ps pair [none,none] 7 G [] no_names = false :=
  Controls.restricted

theorem handoff_type : bind_scoped ps pair args outer M v =
    some (M ++ [occupied v],protect outer [(.Shared,(2,[])),(.Shared,(1,[.Fst]))]) :=
  Controls.handoff

theorem malformed_type : bind_scoped ps pair args outer M (.unit ()) = none ∧
    bind_scoped ps pair [none,none] outer M v = none ∧
    bind_scoped ps pair [none,some (lendGrant .Exclusive (1,[.Fst]) [])] outer M v = none :=
  Controls.malformed

theorem exclusion_type : (match bind_scoped ps pair args outer M v with
    | some (_,X) => authorize layout1 X .Change (.Owner (0,[])) = none ∧
        authorize layout1 X .Change (.Owner (0,[.Snd])) = some ((1,[.Snd]),[]) ∧
        authorize layout1 X .Read (.Owner (0,[.Fst])) = some ((1,[.Fst]),[]) ∧
        authorize layout1 X .Change (.Owner (1,[.Snd])) = none ∧
        atomAllowed layout1 X (.move (0,[.Fst])) = false ∧ atomAllowed layout1 X (.move (1,[])) = false
    | none => False) :=
  Controls.exclusion

theorem checked_frame_type : ∃ s, next 7 1 s ∈ [next 7 1 field_source] ∧
    bind_scoped ps pair args outer M v = some (M ++ [occupied v],
      protect outer (realL layout1 emptyScope [(.Shared,.loc (1,[])),(.Shared,s)])) :=
  Controls.checked_frame

theorem delegated_type : let X := extend outer (lendGrant .Exclusive (1,[]) [])
    authorize layout1 X .Change (.Via 0 [.Fst]) = some ((1,[.Fst]),[0]) ∧
    match bind_scoped ps pair [none,some (lendGrant .Shared (1,[.Fst]) [0])] X M v with
    | some (_,Y) => authorize layout1 Y .Change (.Via 0 [.Fst]) = none ∧
        authorize layout1 Y .Read (.Via 0 [.Fst]) = some ((1,[.Fst]),[0]) ∧
        authorize layout1 Y .Change (.Via 0 [.Snd]) = some ((1,[.Snd]),[0])
    | none => False :=
  Controls.delegated

theorem recovery_type : scoped_cont [next 7 1 field_source] ps pair
      [none,some ((.Exclusive,field_source),⟨[],field_source⟩)] 7 G [] no_names = false ∧
    check [next 7 0 field_source,next 7 1 field_source] = true ∧
    authorize layout1 outer .Change (.Owner (0,[.Fst])) = some ((1,[.Fst]),[]) ∧
    atomAllowed layout1 outer (.move (0,[.Fst])) = true :=
  Controls.recovery
end

end Core0.GraphScoped.Contracts
