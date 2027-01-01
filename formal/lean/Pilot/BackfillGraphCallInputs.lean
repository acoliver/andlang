import Pilot.BackfillGraphCallCore

set_option autoImplicit false

namespace Core0.GraphCall
open Pilot.Memory Pilot.Ownership GraphCheck CallGraph
open Core1 (Layout Grant Formals localPlace install exclusions lendGrant)
open Core2 (Scope Definition calleeLayout calleeScope inputsOk protect Argument)
open CapturePrefix (shapeEqSpec)

-- Names count only installed grants, whereas n counts all arguments.
theorem symInputsSound (P : Facts) (c : Scope) (d0 : Definition) (gs0 : List (Option Grant))
    (d : Definition) (G : Facts) (gs : List (Option (mode × place)))
    (inputs : inputsOk P c d0 gs0) (sym : symInputs d G gs = true) :
    inputsOk (P ++ G) (calleeScope c gs0) d (shiftG (calleeLayout P.length d0) gs) := by
  let I := calleeLayout P.length d0
  let C := calleeScope c gs0
  let A := C.granted.active
  simp only [symInputs, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq] at sym
  obtain ⟨⟨al,pw⟩,lt⟩ := sym
  have live : (install A.length (shiftG I gs)).1 = (somes gs).map (shiftg I) := by
    rw [installLive, shiftG, somesMap]
  have active : (calleeScope C (shiftG I gs)).granted.active = A ++ (somes gs).map (shiftg I) :=
    congrArg (A ++ ·) live
  refine ⟨?_, ?_, ?_⟩
  · intro g hg guard mem
    rw [active, List.mem_append] at hg
    rw [List.length_append]
    rcases hg with old | new
    · exact Nat.lt_of_lt_of_le (inputs.1 g old guard mem) (Nat.le_add_right _ _)
    obtain ⟨⟨m,q⟩,here,rfl⟩ := List.mem_map.mp new
    simp only [shiftg, lendGrant, List.mem_singleton] at mem
    subst guard
    exact Nat.add_lt_add_left (lt _ here) _
  · intro guard mem
    rw [List.length_append]
    exact Nat.lt_of_lt_of_le (inputs.2.1 _ mem) (Nat.le_add_right _ _)
  · intro n pm t m formal lm
    obtain ⟨q,found,rd⟩ := alignedSpec G d.parameters gs n pm t m al formal lm
    let j := (somes (gs.take n)).length
    have atJ : (somes gs)[j]? = some (m,q) := somesNth gs n _ found
    have shifted : (shiftG I gs)[n]? = some (some (shiftg I (m,q))) := by
      rw [shiftG, List.getElem?_map, found]; rfl
    have name := (installName A.length _ n _ shifted).1
    have idx : (somes ((shiftG I gs).take n)).length = j := by
      rw [shiftG, ← List.map_take, somesMap, List.length_map]
    rw [idx] at name
    refine ⟨shiftg I (m,q), [A.length+j], shifted, rfl, ?_, ?_⟩
    · have lookup : Core1.lookupGrant (calleeScope C (shiftG I gs)).granted n =
          some (A.length+j, shiftg I (m,q)) := by
        have names : (calleeScope C (shiftG I gs)).granted.names[n]? = some (some (A.length+j)) := name
        simp only [Core1.lookupGrant, names, active]
        rw [List.getElem?_append_right (Nat.le_add_right _ _), Nat.add_sub_cancel_left,
          List.getElem?_map, atJ]
        rfl
      have fresh : P.length ≤ (localPlace I q).1 := Nat.le_add_right _ _
      have old := Core2.freshPending (borrow_intent m)
        (exclusionsBounded A [A.length+j] 0 P.length inputs.1) fresh
      have pending : clear_of (borrow_intent m) (localPlace I q) (calleeScope C (shiftG I gs)).pending = true :=
        Core2.freshPending _ inputs.2.1 fresh
      have perm : Core1.permit (calleeScope C (shiftG I gs)).granted (borrow_intent m)
          (localPlace I q) [A.length+j] = true := by
        rw [Core1.permit, active, exclusionsApp, clearApp, old, Bool.true_and, Nat.zero_add]
        apply exclusionsSkip
        intro k h ne atK
        rw [List.getElem?_map] at atK
        cases ey : (somes gs)[k]? with
        | none => rw [ey] at atK; contradiction
        | some y =>
          rw [ey] at atK
          cases Option.some.inj atK
          change clear_of (borrow_intent m) (localPlace I q) (shiftL I [y]) = true
          rw [clearShift]
          exact pairwiseSpec _ j k (m,q) y pw (by omega) atJ ey
      simp only [Core2.authorize, Core1.authorize, lookup, subplaceNil, shiftg, lendGrant,
        mayUseOwn, perm, pending, Bool.true_and, if_true]
    · unfold readyB at rd
      split at rd <;> try contradiction
      rename_i x got
      simp only [Bool.and_eq_true, readyTreeBSpec, shapeEqSpec] at rd
      refine ⟨x, ?_, rd⟩
      exact (Core1.getLocalBase (I := I) (P := P) G q rfl).trans got

def argAtom (d : Definition) (S : loans) (G : Facts) (e : Expr) : Option (Ty × Facts) :=
  match e with
  | .lit _ => symAtom d G e
  | .move q => if clear_of .Change q S then symAtom d G e else none
  | _ => none

theorem argAtomSound (P : Facts) (c : Scope) (d : Definition) (gs : List (Option Grant))
    (S : loans) (G : Facts) (e : Expr) (t : Ty) (H : Facts) (inputs : inputsOk P c d gs)
    (arg : argAtom d S G e = some (t,H)) :
    Core2.atomType (calleeLayout P.length d) (protect (calleeScope c gs) (shiftL (calleeLayout P.length d) S))
      P G e t H := by
  cases e <;> simp only [argAtom] at arg <;> try contradiction
  case lit v => exact ⟨rfl, (symAtomSound P c d gs G (.lit v) t H inputs arg).2⟩
  case move q =>
    split at arg <;> try contradiction
    rename_i clear
    obtain ⟨allowed,typed⟩ := symAtomSound P c d gs G (.move q) t H inputs arg
    refine ⟨?_, typed⟩
    simp only [Core2.atomAllowed, protect, clearApp, clearShift, clear, Bool.true_and]
    exact allowed

def gatherOk (d : Definition) (S : loans) : Facts → Formals → List Argument → (Facts → Bool) → Bool
  | G, [], [], finish => finish G
  | G, (.byTake,t) :: ps, a :: args, finish =>
    match Core2.ownedArgument a with
    | some (.atom e) => match argAtom d S G e with
      | some (u,H) => shapeEq u t && gatherOk d S H ps args finish
      | none => false
    | _ => false
  | G, (_,_) :: ps, .lend _ :: args, finish => gatherOk d S G ps args finish
  | _, _, _, _ => false

def sinkG (give : Ty → Facts → Bool) (d : Definition) (rows : List Row) (k : Sink) (t : Ty) (G : Facts) :=
  match k with
  | .give => give t G
  | _ => sinkOk d rows k t G

def callOk (g : Program) (d0 : Definition) (rows : List Row) (give : Ty → Facts → Bool)
    (G : Facts) (fn : Nat) (args : List Argument) (k : Sink) : Bool :=
  match g.functions[fn]? with
  | some (d,_) => match d.returns with
    | .owned tr => match symReserve (calleeLayout 0 d0) true [] d.parameters args with
      | some (L,gsym) => symInputs d G gsym && gatherOk d0 L G d.parameters args
          (fun H => symInputs d H gsym && sinkG give d0 rows k tr H)
      | none => false
    | _ => false
  | none => false

def node2Ok (g : Program) (d0 : Definition) (rows : List Row) (give : Ty → Facts → Bool) (r : Row) :=
  match g.code r.1 with
  | some (.eval (.atom e) k) => match symAtom d0 r.2 e with
    | some (t,H) => sinkG give d0 rows k t H
    | none => false
  | some (.eval (.call fn args) k) => publicSink k && callOk g d0 rows give r.2 fn args k
  | _ => false

theorem sinkGPublic (give : Ty → Facts → Bool) (d : Definition) (rows : List Row) (k : Sink)
    (t : Ty) (G : Facts) (ok : sinkG give d rows k t G = true) : publicSink k = true := by
  cases k <;> first | rfl | contradiction

end Core0.GraphCall
