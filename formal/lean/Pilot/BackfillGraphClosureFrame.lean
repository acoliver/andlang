import Pilot.BackfillGraphPrivateStable

set_option autoImplicit false
namespace Core0.GraphClosure
open Pilot.Memory Pilot.Ownership CallGraph Captures GraphCheck GraphForward GraphNested GraphScope GraphRegion GraphView GraphJobs GraphNames GraphIndex GraphPrivate
open Core1 (Grant)
open Core2 (Definition Scope)
open Modular (Spec Pred obligation)

variable (g : Program) (d0 : Definition) (rows : List Row8)
variable (P : Facts) (c : Scope) (gs0 : List (Option Grant)) (stack : List Saved)
variable (give : Kont) (post : Spec) (exit : Pred)

def framec (ls : List LJ) (cs : List Level) (ns : Live.Names) : Activation :=
  ⟨I5 d0 P, rscope (I5 d0 P) (C5 c gs0) (cs ++ ls.map Prod.fst),
    GraphJobs.attach (rregions (I5 d0 P) (C5 c gs0) (ls.map Prod.fst)) (ls.map Prod.snd), ns⟩

def clo_parts (caps : loans) (b : Option Body) :=
  match b with
  | some a => (boundb caps.length a, accesses a, CallGraph.invoke a)
  | none => (true, [], [])

def caps9 (cs ls : List Level) (N : List (mode × Source)) (G : Facts)
    (xs : loans) (K : List Level → Bool) : Bool :=
  match xs with
  | [] => K cs
  | (m,p) :: rest => match sauth d0 (cs ++ ls) m (.Owner p) with
    | some (s,ch) => nclear m s N && srcReady d0 G s &&
        caps9 (.lChild m s ch [(m,s)] :: cs) ls N G rest K
    | none => false

def val9 (lv : List Level) (N : List (mode × Source)) (G : Facts)
    (ts : List (access × Bool)) (K : Facts → Bool) : Bool :=
  match ts with
  | [] => K G
  | (a,mutb) :: rest =>
    (if mutb then match sauth d0 lv .Exclusive a with
      | some (s,_) => nclear .Exclusive s N
      | none => false
     else true) &&
    match top_atom d0 lv N G (.copyInt a) with
    | some (_,H) => val9 lv N H rest K
    | none => false

def cj9 (lv : List Level) (N : List (mode × Source)) (G : Facts)
    (js : List Job) (K : Facts → Bool) : Bool :=
  match js with
  | [] => K G
  | .inspect e :: rest => match top_atom d0 lv N G e with
    | some (_,H) => cj9 lv N H rest K
    | none => false
  | .assign a e :: rest => match top_atom d0 lv N G e with
    | some (t,H) => match top_write d0 lv N H a t with
      | some G2 => cj9 lv N G2 rest K
      | none => false
    | none => false
  | _ => false

def clo_ok (ls : List LJ) (nm : snm) (G : Facts) (caps : loans) (b : Option Body)
    (us : List Use) (q : Nat) : Bool :=
  let (ok,tests,body) := clo_parts caps b
  ok && match usesOf body us with
  | some js => caps9 d0 [] (ls.map Prod.fst) (nl nm) G caps.reverse fun cs =>
      val9 d0 (cs ++ ls.map Prod.fst) (nl nm) G tests fun G1 =>
        cj9 d0 (cs ++ ls.map Prod.fst) (nl nm) G1 js fun G2 => present8 rows q G2 ls nm
  | none => false

def node9_ok (r : Row8) : Bool :=
  node8Ok g d0 rows give r ||
  let (((pc,G),ls),nm) := r
  wflb d0 (ls.map Prod.fst) && match g.code pc with
  | some (.withClosure caps b us q) => clo_ok d0 rows ls nm G caps b us q
  | _ => false

namespace Frame9
abbrev I := I5 d0 P
abbrev C := C5 c gs0
abbrev FC (ls : List LJ) (cs : List Level) (ns : Live.Names) := framec d0 P c gs0 ls cs ns
abbrev OUT (ls : List LJ) := rscope (I5 d0 P) (C5 c gs0) (ls.map Prod.fst)
abbrev N (nm : snm) := nl nm
abbrev LV (cs : List Level) (ls : List LJ) := cs ++ ls.map Prod.fst
abbrev KJ (ls : List LJ) (nm : snm) (q : Nat) := fun G2 => present8 rows q G2 ls nm
end Frame9

def afterCaps (ls : List LJ) (nm : snm) (G : Facts) (tests : List (access × Bool))
    (js : List Job) (q : Nat) (cs : List Level) : Bool :=
  val9 d0 (cs ++ ls.map Prod.fst) (nl nm) G tests fun H =>
    cj9 d0 (cs ++ ls.map Prod.fst) (nl nm) H js (Frame9.KJ rows ls nm q)

def install9 (ls : List LJ) (cs : List Level) (nm : snm) (G : Facts) (a : access)
    (v : Value) (js : List Job) (q : Nat) : Bool :=
  match top_write d0 (cs ++ ls.map Prod.fst) (nl nm) G a (shape v) with
  | some H => cj9 d0 (cs ++ ls.map Prod.fst) (nl nm) H js (fun F => present8 rows q F ls nm)
  | none => false

section Frame
open Frame9
local notation "FR" => Frame9.FC d0 P c gs0
local notation "OUTER" => Frame9.OUT d0 P c gs0
local notation "Rel" => nrel d0 (Frame9.I d0 P) (Frame9.C c gs0)

inductive inv9 : Control → Facts → Prop where
  | e8 (k F) : inv8 g d0 rows P c gs0 stack give k F → inv9 k F
  | cap (ls cs rest tests js q G nm ns) : wfl d0 (LV cs ls) → wfl d0 (ls.map Prod.fst) → Rel nm ns →
      caps9 d0 cs (ls.map Prod.fst) (N nm) G rest (afterCaps d0 rows ls nm G tests js q) = true →
      inv9 ⟨FR ls cs ns,stack,.capture rest (.validate tests (.jobs js [] (.restore (OUTER ls) q)))⟩ (P ++ G)
  | val (ls cs tests js q G nm ns) : wfl d0 (LV cs ls) → wfl d0 (ls.map Prod.fst) → Rel nm ns →
      val9 d0 (LV cs ls) (N nm) G tests (cj9 d0 (LV cs ls) (N nm) · js (KJ rows ls nm q)) = true →
      inv9 ⟨FR ls cs ns,stack,.validate tests (.jobs js [] (.restore (OUTER ls) q))⟩ (P ++ G)
  | jobs (ls cs js q G nm ns) : wfl d0 (LV cs ls) → wfl d0 (ls.map Prod.fst) → Rel nm ns →
      cj9 d0 (LV cs ls) (N nm) G js (KJ rows ls nm q) = true →
      inv9 ⟨FR ls cs ns,stack,.jobs js [] (.restore (OUTER ls) q)⟩ (P ++ G)
  | inst (ls cs a v js q G nm ns) : wfl d0 (LV cs ls) → wfl d0 (ls.map Prod.fst) → Rel nm ns →
      install9 d0 rows ls cs nm G a v js q = true →
      inv9 ⟨FR ls cs ns,stack,.install a v [] (.jobs js [] (.restore (OUTER ls) q))⟩ (P ++ G)
  | rest (ls cs q G nm ns) : Rel nm ns → present8 rows q G ls nm = true →
      inv9 ⟨FR ls cs ns,stack,.restore (OUTER ls) q⟩ (P ++ G)
end Frame

namespace Stable9
abbrev J := inv9 g d0 rows P c gs0 stack give
abbrev J8 := inv8 g d0 rows P c gs0 stack give
abbrev I := I5 d0 P
abbrev C := C5 c gs0
abbrev FC (ls : List LJ) (cs : List Level) (ns : Live.Names) := framec d0 P c gs0 ls cs ns
abbrev OUT (ls : List LJ) := rscope (I5 d0 P) (C5 c gs0) (ls.map Prod.fst)
abbrev OB (k : Control) (F : Facts) := obligation g disj post exit (J g d0 rows P c gs0 stack give) (decode g k) F
end Stable9
end Core0.GraphClosure
