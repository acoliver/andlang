import Pilot.BackfillGraphForwardMain

set_option autoImplicit false
namespace Core0.GraphNested
open Pilot.Memory Pilot.Ownership GraphForward GraphCheck CallGraph
open GraphCall (somes sinkG)
open Core1 (Layout Formals)
open Core2 (Scope Definition Argument Expression protect)

-- Only the reservation pass sees placeholders. Evaluation uses the original operands.
def plain : Argument → Argument
  | .takeExpr _ => .takeLiteral (.int 0)
  | a => a

abbrev Layers := List (List (mode × Source))
abbrev Symbols := List (Option (mode × Source))
abbrev Kont := Ty → Facts → Bool

def pend (C : Scope) : List loans → loans
  | [] => C.pending
  | Y :: r => Y ++ pend C r

def scopeL (C : Scope) (Ys : List loans) : Scope := ⟨C.granted, pend C Ys⟩
def layers (I : Layout) (C : Scope) (Ss : Layers) := Ss.map (realL I C)

def pendOk (Ss : Layers) (gsym : Symbols) : Bool :=
  (somes gsym).all fun x => Ss.join.all (compatSource x)

def bounded (G : Facts) (Ss : Layers) : Bool :=
  Ss.join.all fun y => match y.2 with
    | .loc q => decide (q.1 < G.length)
    | .param _ _ => true

def ready (d0 : Definition) (Ss : Layers) (d : Definition) (gsym : Symbols) (G : Facts) :=
  aligned2 d0 G d.parameters gsym && pendOk Ss gsym && bounded G Ss

def atomIn (d0 : Definition) (Ss : Layers) (G : Facts) (a : Expr) :=
  match Ss with
  | [] => symAtom d0 G a
  | _ :: _ => argAtom2 d0 Ss.join G a

def atomK (d0 : Definition) (Ss : Layers) (G : Facts) (a : Expr) (K : Kont) :=
  match atomIn d0 Ss G a with
  | some (t,H) => K t H
  | none => false

-- The membership proof lets Lean see the strict subexpression in evalOk.
private def argsLoop (d0 : Definition) (Ss : Layers) :
    (ps : Formals) → (args : List Argument) → Facts → (Facts → Bool) →
    (∀ e, Argument.takeExpr e ∈ args → Facts → Kont → Bool) → Bool
  | [], [], G, fin, _ => fin G
  | (.byTake,t) :: ps, a :: args, G, fin, ev =>
    let next := fun u H => shapeEq u t && argsLoop d0 Ss ps args H fin
      (fun e h => ev e (List.mem_cons_of_mem _ h))
    match a with
    | .takeExpr e => ev e (by simp) G next
    | .takeMove q => atomK d0 Ss G (.move q) next
    | .takeLiteral v => atomK d0 Ss G (.lit v) next
    | .lend _ => false
  | (_,_) :: ps, .lend _ :: args, G, fin, ev =>
    argsLoop d0 Ss ps args G fin (fun e h => ev e (List.mem_cons_of_mem _ h))
  | _, _, _, _, _ => false

def argsWith (ev : Facts → Expression → Kont → Bool) (d0 : Definition) (Ss : Layers)
    (ps : Formals) (args : List Argument) (G : Facts) (fin : Facts → Bool) :=
  argsLoop d0 Ss ps args G fin (fun e _ H => ev H e)

def evalOk (g : Program) (d0 : Definition) (Ss : Layers) (G : Facts) (e : Expression) (K : Kont) : Bool :=
  match e with
  | .atom a => atomK d0 Ss G a K
  | .call fn args => match g.functions[fn]? with
    | some (d,_) => match d.returns with
      | .owned tr => match symReserve2 d0 true [] d.parameters (args.map plain) with
        | some (L,gsym) => ready d0 Ss d gsym G &&
          argsLoop d0 (L :: Ss) d.parameters args G (fun H => ready d0 Ss d gsym H && K tr H)
            (fun child _ H J => evalOk g d0 (L :: Ss) H child J)
        | none => false
      | _ => false
    | none => false
termination_by sizeOf e
decreasing_by
  have lt := List.sizeOf_lt_of_mem (by assumption : Argument.takeExpr child ∈ args)
  change sizeOf child < sizeOf (Expression.call fn args)
  rw [Argument.takeExpr.sizeOf_spec] at lt
  rw [Expression.call.sizeOf_spec]
  omega

theorem evalAtom (g : Program) (d0 : Definition) (Ss : Layers) (G : Facts) (a : Expr) (K : Kont) :
    evalOk g d0 Ss G (.atom a) K = atomK d0 Ss G a K := by rw [evalOk]

theorem evalCall (g : Program) (d0 : Definition) (Ss : Layers) (G : Facts) (fn : Nat)
    (args : List Argument) (K : Kont) : evalOk g d0 Ss G (.call fn args) K =
    match g.functions[fn]? with
    | some (d,_) => match d.returns with
      | .owned tr => match symReserve2 d0 true [] d.parameters (args.map plain) with
        | some (L,gsym) => ready d0 Ss d gsym G &&
          argsWith (evalOk g d0 (L :: Ss)) d0 (L :: Ss) d.parameters args G
            (fun H => ready d0 Ss d gsym H && K tr H)
        | none => false
      | _ => false
    | none => false := by
  rw [evalOk]
  rfl

def node4Ok (g : Program) (d0 : Definition) (rows : List Row) (give : Kont) (r : Row) :=
  match g.code r.1 with
  | some (.eval e k) => publicSink k && evalOk g d0 [] r.2 e (sinkG give d0 rows k)
  | _ => false

end Core0.GraphNested
