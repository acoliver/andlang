import Pilot.BackfillGraphForwardInputs

set_option autoImplicit false

namespace Core0.GraphForward
open Pilot.Memory Pilot.Ownership GraphCall GraphCheck CallGraph
open Core1 (Grant Formals localPlace subplace)
open Core2 (Scope Definition Argument calleeLayout calleeScope inputsOk protect)

def locs (L : List (mode × Source)) : loans :=
  L.bind fun x => match x.2 with
    | .loc q => [(x.1,q)]
    | .param _ _ => []

def argAtom2 (d : Definition) (S : List (mode × Source)) (G : Facts) (e : Expr) : Option (Ty × Facts) :=
  match e with
  | .lit _ => symAtom d G e
  | .move q => if clear_of .Change q (locs S) then symAtom d G e else none
  | _ => none

section Arg
variable (P : Facts) (c : Scope) (d : Definition) (gs : List (Option Grant))
local notation "IL" => calleeLayout P.length d
local notation "CS" => calleeScope c gs

theorem clearRealLocal (inputs : inputsOk P c d gs) (q : place) (L : List (mode × Source))
    (v : ∀ x ∈ L, valid d x = true) (cl : clear_of .Change q (locs L) = true) :
    clear_of .Change (localPlace IL q) (realL IL CS L) = true := by
  induction L with
  | nil => rfl
  | cons x L ih =>
    obtain ⟨m,s⟩ := x
    rw [List.forall_mem_cons] at v
    change clear_of .Change (localPlace IL q) ([(m,rplace IL CS s)] ++ realL IL CS L) = true
    rw [clearApp,Bool.and_eq_true]
    cases s with
    | loc p =>
      change clear_of .Change q ([(m,p)] ++ locs L) = true at cl
      rw [clearApp,Bool.and_eq_true] at cl
      exact ⟨(clearShift IL .Change q [(m,p)]).trans cl.1,ih v.2 cl.2⟩
    | param n fs =>
      refine ⟨?_,ih v.2 cl⟩
      obtain ⟨g,_,pl,_,lt,_⟩ := parPlace P c d gs inputs m n fs v.1
      have ne : (localPlace IL q).1 ≠ (subplace g.target fs).1 :=
        Nat.ne_of_gt (Nat.lt_of_lt_of_le lt (localPlaceBound P c d gs q))
      rw [pl]
      cases m <;> simp [clear_of,overlapsApart _ _ ne]

theorem argAtom2Sound (inputs : inputsOk P c d gs) (S : List (mode × Source)) (G : Facts) (e : Expr)
    (t : Ty) (H : Facts) (v : ∀ x ∈ S, valid d x = true) (arg : argAtom2 d S G e = some (t,H)) :
    Core2.atomType IL (protect CS (realL IL CS S)) P G e t H := by
  cases e <;> simp only [argAtom2] at arg <;> try contradiction
  case lit x => exact ⟨rfl,(symAtomSound P c d gs G (.lit x) t H inputs arg).2⟩
  case move q =>
    split at arg <;> try contradiction
    rename_i clear
    obtain ⟨allowed,typed⟩ := symAtomSound P c d gs G (.move q) t H inputs arg
    refine ⟨?_,typed⟩
    simp only [Core2.atomAllowed,protect,clearApp,clearRealLocal P c d gs inputs q S v clear,Bool.true_and]
    exact allowed
end Arg

def gatherOk2 (d : Definition) (S : List (mode × Source)) :
    Facts → Formals → List Argument → (Facts → Bool) → Bool
  | G, [], [], finish => finish G
  | G, (.byTake,t) :: ps, a :: args, finish =>
    match Core2.ownedArgument a with
    | some (.atom e) => match argAtom2 d S G e with
      | some (u,H) => shapeEq u t && gatherOk2 d S H ps args finish
      | none => false
    | _ => false
  | G, (_,_) :: ps, .lend _ :: args, finish => gatherOk2 d S G ps args finish
  | _, _, _, _ => false

def disj : Modular.Domain := fun _ _ _ _ gs _ => disjointGrants gs

def call3Ok (g : Program) (d0 : Definition) (rows : List Row) (give : Ty → Facts → Bool)
    (G : Facts) (fn : Nat) (args : List Argument) (k : Sink) : Bool :=
  match g.functions[fn]? with
  | some (d,_) => match d.returns with
    | .owned tr => match symReserve2 d0 true [] d.parameters args with
      | some (L,gsym) => aligned2 d0 G d.parameters gsym && gatherOk2 d0 L G d.parameters args
          (fun H => aligned2 d0 H d.parameters gsym && sinkG give d0 rows k tr H)
      | none => false
    | _ => false
  | none => false

def node3Ok (g : Program) (d0 : Definition) (rows : List Row) (give : Ty → Facts → Bool) (r : Row) :=
  match g.code r.1 with
  | some (.eval (.atom e) k) => match symAtom d0 r.2 e with
    | some (t,H) => sinkG give d0 rows k t H
    | none => false
  | some (.eval (.call fn args) k) => publicSink k && call3Ok g d0 rows give r.2 fn args k
  | _ => false
end Core0.GraphForward
