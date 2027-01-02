import Std

/- Port of the executable part of formal/pilot/Fragment.v.
   Calls and jumps receive the same remaining depth, not a shared step budget. -/
namespace Pilot
inductive Value where
  | bit (b : Bool) | num (n : Nat) | text (xs : List Nat) | lexer (xs : List Nat)
  deriving Repr, DecidableEq
inductive Op where
  | Load (d s : Nat) | GetSrc (d s : Nat) | Store (d s : Nat)
  | Len (d s : Nat) | ByteAt (d s i : Nat)
  | Gt (d a b : Nat) | Ge (d a b : Nat) | Lt (d a b : Nat) | Le (d a b : Nat)
  | Eq (d a b : Nat) | Ne (d a b : Nat)
  | Not (d s : Nat) | ContractsOn (d : Nat)
  | CallEnsures (d r i t b : Nat) | CallTextEnsures (d r i p s : Nat)
  | AddUsize (d a b : Nat) | SubUsize (d a b : Nat)
  | ConstUsize (d n : Nat) | ConstBool (d : Nat) (b : Bool)
  | CallLinked (d s i p k : Nat) | CallSelf (d s i p k : Nat)
inductive Term where
  | Goto (dest : Nat) | Branch (test yes no : Nat) | Ret (src : Nat)
  | ContractFail | RequiresFail
structure Block where
  ops : List Op
  exit : Term
structure Code where
  params : List Nat
  slots : Nat
  vals : Nat
  entry : Nat
  blocks : List Block

inductive Outcome where
  | returned (b : Bool) | timeout | invalid | bounds | overflow | failedRequires | failedEnsures
  | selfEdge (s : List Nat) (i : Nat) (p : List Nat) (k : Nat)
  deriving Repr, DecidableEq
open Outcome Value

abbrev Bank := Nat → Option Value
abbrev Call := List Value → Outcome
abbrev Jump := Nat → Bank → Bank → Outcome
def emptyBank : Bank := fun _ => none
def put (bank : Bank) (i : Nat) (x : Value) : Bank :=
  fun j => if i == j then some x else bank j

def bindArgs : List Nat → List Value → Bank
  | n::ns, x::xs => put (bindArgs ns xs) n x
  | _, _ => emptyBank

def init (go : Jump) (f : Code) (args : List Value) : Outcome :=
  if args.length == f.params.length && f.params.all (· < f.slots) then
    go f.entry (bindArgs f.params args) emptyBank
  else invalid

def limit : Nat := 18446744073709551616

def eqValue : Option Value → Option Value → Option Bool
  | some (.num a), some (.num b) => some (a == b)
  | some (.bit a), some (.bit b) => some (a == b)
  | _, _ => none

def exec (checks : Bool) (call self : Call) (f : Code) (next : Bank → Bank → Outcome)
    (s v : Bank) : List Op → Outcome
  | [] => next s v
  | o::ops =>
    let cont := fun s' v' => exec checks call self f next s' v' ops
    let write := fun d (x : Option Value) =>
      if d < f.vals then
        match x with
        | some w => cont s (put v d w)
        | none => invalid
      else invalid
    let wb := fun d b => write d (some (bit b))
    let resume := fun d r => match r with
      | returned b => wb d b
      | other => other
    let cmp := fun d a b (rel : Nat → Nat → Bool) =>
      match v a, v b with
      | some (.num x), some (.num y) => wb d (rel x y)
      | _, _ => invalid
    match o with
    | .Load d a => write d (s a)
    | .Store d a =>
      match v a with
      | some x => if d < f.slots then cont (put s d x) v else invalid
      | _ => invalid
    | .GetSrc d a =>
      match s a with
      | some (.lexer xs) => write d (some (text xs))
      | _ => invalid
    | .Len d a =>
      match v a with
      | some (.text xs) => write d (some (num xs.length))
      | _ => invalid
    | .ByteAt d a b =>
      match v a, v b with
      | some (.text xs), some (.num i) =>
        match xs[i]? with
        | some n => write d (some (num n))
        | _ => bounds
      | _, _ => invalid
    | .Gt d a b => cmp d a b (fun x y => decide (x > y))
    | .Ge d a b => cmp d a b (fun x y => decide (x ≥ y))
    | .Lt d a b => cmp d a b (fun x y => decide (x < y))
    | .Le d a b => cmp d a b (fun x y => decide (x ≤ y))
    | .Eq d a b => write d ((eqValue (v a) (v b)).map bit)
    | .Ne d a b => write d ((eqValue (v a) (v b)).map (fun z => bit (!z)))
    | .Not d a =>
      match v a with
      | some (.bit x) => wb d (!x)
      | _ => invalid
    | .ContractsOn d => wb d checks
    | .ConstBool d b => wb d b
    | .ConstUsize d n => if n < limit then write d (some (num n)) else invalid
    | .AddUsize d a b =>
      match v a, v b with
      | some (.num x), some (.num y) =>
        if x + y < limit then write d (some (num (x+y))) else overflow
      | _, _ => invalid
    | .SubUsize d a b =>
      match v a, v b with
      | some (.num x), some (.num y) =>
        if y ≤ x ∧ x-y < limit then write d (some (num (x-y))) else overflow
      | _, _ => invalid
    | .CallEnsures d r i t b =>
      match v r, v i, v t, v b with
      | some (.bit w), some (.num j), some (.text xs), some (.num n) =>
        resume d (call [bit w, num j, text xs, num n])
      | _, _, _, _ => invalid
    | .CallTextEnsures d r i p a =>
      match v r, v i, v p, v a with
      | some (.bit w), some (.num j), some (.text ys), some (.text xs) =>
        resume d (call [bit w, num j, text ys, text xs])
      | _, _, _, _ => invalid
    | .CallLinked d a i p k | .CallSelf d a i p k =>
      match v a, v i, v p, v k with
      | some (.text xs), some (.num j), some (.text ys), some (.num n) =>
        let args := [text xs, num j, text ys, num n]
        match o with
        | .CallSelf .. => if d < f.vals then resume d (self args) else invalid
        | _ => resume d (call args)
      | _, _, _, _ => invalid

def runBlock (checks : Bool) : Nat → List (Code × Bool) → Bool → Code → Jump
  | 0, _, _, _, _, _, _ => timeout
  | fuel+1, links, recur, f, pc, s, v =>
    let go := runBlock checks fuel links recur f
    let call := fun args => match links with
      | (g,r)::rest => init (runBlock checks fuel rest r g) g args
      | [] => invalid
    let self := fun args => if recur then init go f args else
      match args with
      | [.text xs, .num i, .text ys, .num k] => selfEdge xs i ys k
      | _ => invalid
    match f.blocks[pc]? with
    | none => invalid
    | some blk =>
      let finish := fun s' (v' : Bank) => match blk.exit with
        | .Goto dest => go dest s' v'
        | .Branch test yes no =>
          match v' test with
          | some (.bit b) => go (if b then yes else no) s' v'
          | _ => invalid
        | .Ret a => match v' a with
          | some (.bit b) => returned b
          | _ => invalid
        | .ContractFail => failedEnsures
        | .RequiresFail => failedRequires
      exec checks call self f finish s v blk.ops

def body_run (fuel : Nat) (checks : Bool) (body helper : Code) (s : List Nat) (i b : Nat) :=
  init (runBlock checks fuel [(helper,false)] false body) body [lexer s, num i, num b]
def predicate_run (fuel : Nat) (checks : Bool) (helper : Code) (s : List Nat) (i b : Nat) (r : Bool) :=
  init (runBlock checks fuel [] false helper) helper [bit r, num i, text s, num b]
def bytes_at_run (fuel : Nat) (checks : Bool) (body helper callee : Code) (s : List Nat) (i : Nat) (p : List Nat) :=
  init (runBlock checks fuel [(helper,false),(callee,true)] false body) body [lexer s, num i, text p]
def bytes_at_predicate_run (fuel : Nat) (checks : Bool) (helper callee : Code) (s : List Nat) (i : Nat) (p : List Nat) (r : Bool) :=
  init (runBlock checks fuel [(callee,true)] false helper) helper [bit r, num i, text p, text s]
end Pilot
