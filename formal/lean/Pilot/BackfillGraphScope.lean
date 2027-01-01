import Pilot.BackfillGraphNestedMain

set_option autoImplicit false
namespace Core0.GraphScope
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphForward GraphNested
open Core1 (Layout Grant Formals loanMode localUsable lookupGrant subplace lendGrant)
open Core2 (Scope Definition Argument calleeLayout pendingMode protect)

-- Levels run from inside out. Child numbers count live grants from the bottom.
structure Chain where
  kids : List Nat
  root : Source

inductive Level where
  | lOpen (b : Core0.Exit.Boundary)
  | lChild (m : mode) (s : Source) (ch : Chain) (fp : List (mode × Source))
  | lHidden

def live : List Level → Nat
  | [] => 0
  | .lChild .. :: r => live r + 1
  | _ :: r => live r

def rviaChain (C : Scope) (ch : Chain) :=
  ch.kids.map (C.granted.active.length + ·) ++ rvia C ch.root

def kidGrant (I : Layout) (C : Scope) (m : mode) (s : Source) (ch : Chain) (fp : List (mode × Source)) : Grant :=
  ⟨m,rplace I C s,rviaChain C ch,realL I C fp⟩

def rscope (I : Layout) (C : Scope) : List Level → Scope
  | [] => C
  | .lOpen _ :: r => rscope I C r
  | .lChild m s ch fp :: r => Core2.extend (rscope I C r) (kidGrant I C m s ch fp)
  | .lHidden :: r => hideChild (rscope I C r)

def rregions (I : Layout) (C : Scope) : List Level → List Region
  | [] => []
  | .lOpen b :: r => ⟨b,rscope I C r,[]⟩ :: rregions I C r
  | _ :: r => ⟨.block,rscope I C r,[]⟩ :: rregions I C r

def kidlist (I : Layout) (C : Scope) : List Level → List Grant
  | [] => []
  | .lChild m s ch fp :: r => kidlist I C r ++ [kidGrant I C m s ch fp]
  | _ :: r => kidlist I C r

inductive SName where
  | sPar (n : Nat)
  | sKid (j : Nat) (m : mode) (s : Source) (ch : Chain) (fp : List (mode × Source))

def slook : List Level → Nat → Option SName
  | [], n => some (.sPar n)
  | .lOpen _ :: r, n => slook r n
  | .lChild m s ch fp :: r, n => match n with
    | 0 => some (.sKid (live r) m s ch fp)
    | n'+1 => slook r n'
  | .lHidden :: r, n => match n with
    | 0 => none
    | n'+1 => slook r n'

def sext (s : Source) (fs : path) : Source := match s with
  | .loc q => .loc (subplace q fs)
  | .param n xs => .param n (xs ++ fs)

def found (C : Scope) : Source → Prop
  | .loc _ => True
  | .param n _ => lookupGrant C.granted n ≠ none

def sameRoot : Source → Source → Prop
  | .loc _, .loc _ => True
  | .param n _, .param n' _ => n = n'
  | _, _ => False

def wfl (d : Definition) : List Level → Prop
  | [] => True
  | .lChild m s ch fp :: r => valid d (m,s) = true ∧ (∀ y ∈ fp, valid d y = true) ∧ sameRoot s ch.root ∧ wfl d r
  | _ :: r => wfl d r

def kclear : List Level → mode × Source → List Nat → Bool
  | [], _, _ => true
  | .lChild _ _ _ fp :: r, x, ks => (ks.any (live r == ·) || fp.all (compatSource x)) && kclear r x ks
  | _ :: r, x, ks => kclear r x ks

def sres (d : Definition) (ls : List Level) : access → Option ((mode × Source) × Chain)
  | .Owner q => some ((.Exclusive,.loc q),⟨[],.loc q⟩)
  | .Via n fs => match slook ls n with
    | some (.sPar n') => match d.parameters[n']? with
      | some (pn,_) => match loanMode pn with
        | some m => some ((m,.param n' fs),⟨[],.param n' fs⟩)
        | none => none
      | none => none
    | some (.sKid j m s ch _) => some ((m,sext s fs),⟨j :: ch.kids,ch.root⟩)
    | none => none

def ownerOk (d : Definition) (m : mode) : access → Bool
  | .Owner q => localUsable (calleeLayout 0 d) (borrow_intent m) q
  | .Via _ _ => true

def sauth (d : Definition) (ls : List Level) (m : mode) (a : access) : Option (Source × Chain) :=
  match sres d ls a with
  | some ((cap,s),ch) =>
    if may_use (borrow_intent m) cap && ownerOk d m a && kclear ls (m,s) ch.kids then some (s,ch) else none
  | none => none

abbrev Plan := (mode × Source) × Chain

def rg3 (I : Layout) (C : Scope) (x : Plan) := lendGrant x.1.1 (rplace I C x.1.2) (rviaChain C x.2)
def realG3 (I : Layout) (C : Scope) (gs : List (Option Plan)) := gs.map (Option.map (rg3 I C))
def proj (gs : List (Option Plan)) := gs.map (Option.map Prod.fst)

def symReserve3 (d : Definition) (ls : List Level) : Bool → List (mode × Source) → Formals → List Argument →
    Option (List (mode × Source) × List (Option Plan))
  | _, _, [], [] => some ([],[])
  | first, seen, (pm,_) :: ps, a :: args => match loanMode pm, a with
    | some m, .lend acc => match sauth d ls m acc with
      | some (s,ch) =>
        if seen.all (compatSource (m,s)) then
          match symReserve3 d ls false ((m,s) :: seen) ps args with
          | some (L,gs) => some ((pendingMode first m,s) :: L,some ((m,s),ch) :: gs)
          | none => none
        else none
      | none => none
    | none, .takeMove _ | none, .takeLiteral _ | none, .takeExpr _ =>
      match symReserve3 d ls false seen ps args with
      | some (L,gs) => some (L,none :: gs)
      | none => none
    | _, _ => none
  | _, _, _, _ => none

def entryOk (d : Definition) (ls : List Level) (x : Plan) :=
  valid d x.1 = true ∧ sameRoot x.1.2 x.2.root ∧ kclear ls x.1 x.2.kids = true

def kfps : List Level → List (mode × Source)
  | [] => []
  | .lChild _ _ _ fp :: r => fp ++ kfps r
  | _ :: r => kfps r

def srcReady (d : Definition) (G : Facts) : Source → Bool
  | .loc q => match get G q with
    | some x => readyTreeB x
    | none => false
  | .param n fs => match d.parameters[n]? with
    | some (_,tn) => (getFields fs tn).isSome
    | none => false

def symAtom3 (d : Definition) (ls : List Level) (G : Facts) : Expr → Option (Ty × Facts)
  | .lit v => some (shape v,G)
  | .copyInt a => match sauth d ls .Shared a with
    | some (s,_) => if readySrc d G s intTy then some (intTy,G) else none
    | none => none
  | .move q => if kclear ls (.Exclusive,.loc q) [] then symAtom d G (.move q) else none
  | _ => none

def symWrite3 (d : Definition) (ls : List Level) (G : Facts) (a : access) (t : Ty) : Option Facts :=
  match sauth d ls .Exclusive a with
  | some (s,_) => match a with
    | .Owner q => symWrite d G (.Owner q) t
    | .Via _ _ => if readySrc d G s t then some G else none
  | none => none

def argAtom3 (d : Definition) (ls : List Level) (S : List (mode × Source)) (G : Facts) (e : Expr) :=
  match e with
  | .lit _ => symAtom3 d ls G e
  | .move q => if clear_of .Change q (locs S) then symAtom3 d ls G e else none
  | _ => none

def cur (I : Layout) (C : Scope) (ls : List Level) (Ss : Layers) :=
  Ss.foldr (fun L X => protect X (realL I C L)) (rscope I C ls)

def ready5 (d0 : Definition) (ls : List Level) (Ss : Layers) (d : Definition) (gs : List (Option Plan)) (G : Facts) :=
  aligned2 d0 G d.parameters (proj gs) && pendOk Ss (proj gs) && bounded G Ss && bounded G [kfps ls]

end Core0.GraphScope
