import Pilot.Origins

namespace Origins
open Pilot.Ownership

-- The four rules of Sorting.Permutation, including multiplicities and order of the swap.
inductive Permutation {α : Type u} : List α → List α → Prop where
  | nil : Permutation [] []
  | skip (x : α) {l l'} : Permutation l l' → Permutation (x::l) (x::l')
  | swap (x y : α) (l) : Permutation (y::x::l) (x::y::l)
  | trans {l m n} : Permutation l m → Permutation m n → Permutation l n

theorem Permutation.refl {α : Type u} (l : List α) : Permutation l l := by
  induction l with
  | nil => exact .nil
  | cons x _ ih => exact .skip x ih

theorem inserted (n : Nat) (o : Origin) (e : Env) :
    Permutation (insert n o e) ((n,o)::e) := by
  induction e with
  | nil => exact .refl _
  | cons kv rest ih =>
    obtain ⟨k,v⟩ := kv
    rw [insert]
    split
    · exact .refl _
    · exact .trans (.skip (k,v) ih) (.swap (n,o) (k,v) rest)

-- Restore the source binder order without changing the API used by OriginOrder.
namespace Historical

theorem lookupInsert (n : Nat) (o : Origin) (e : Env) (k : Nat) (fresh : n ∉ e.map Prod.fst) :
    lookup k (insert n o e) = lookup k ((n,o)::e) :=
  Origins.lookupInsert e n k o fresh

theorem bindAgrees (e : Env) (c : Clock) (v : Values) (n : Nat) (o : Origin) (h : agrees e c v) :
    agrees (bind n o e) c (set v n (o,stamp c o)) := Origins.bindAgrees h n o

theorem edgeSound (e : Env) (a : Op) (f : Env) (c : Clock) (v : Values)
    (tr : transfer e a = some f) (h : agrees e c v) :
    ∃ d w, runEdge c v a = some (d,w) ∧ agrees f d w := Origins.edgeSound tr h

end Historical

namespace Examples

def root : place := (0,[])
def field : place := (0,[.Fst])
def sibling : place := (0,[.Snd])
def bad (xs : List Op) := ∀ g, ¬ Derives [] xs g
def good (xs : List Op) := ∃ g, Derives [] xs g

theorem rejects (xs : List Op) (h : check [] xs = none) : bad xs := by
  intro g der
  rw [(exactCheck [] xs g).mpr der] at h
  contradiction

theorem accepts (xs : List Op) (g : Env) (h : check [] xs = some g) : good xs :=
  ⟨g,(exactCheck [] xs g).mp h⟩

theorem patternBad : bad [.bind 0 (.loan root), .write root, .use 0] := rejects _ rfl

theorem patternStale : run (fun _ => 0) (fun _ => none)
    [.bind 0 (.loan root), .write root, .use 0] = none := rfl

theorem beforeWrite : good [.bind 0 (.loan root), .use 0, .last 0, .write root] :=
  accepts _ _ rfl

theorem copied : good [.bind 0 .scalar, .write root, .use 0] := accepts _ _ rfl

theorem structBad : bad [.bind 0 .scalar, .bind 1 (.loan field), .write root, .use 0, .use 1] :=
  rejects _ rfl

theorem siblingOk : good [.bind 1 (.loan field), .write sibling, .use 1] := accepts _ _ rfl

theorem fakeLast : bad [.bind 0 (.loan root), .last 0, .write root, .use 0] := rejects _ rfl

theorem interveningBad (n : Nat) :
    bad ([.bind 0 (.loan root), .write root] ++ List.replicate n .pass ++ [.use 0]) :=
  rejects _ rfl

theorem interveningGood : good [.bind 0 (.loan root), .use 0, .last 0, .write root, .pass] :=
  accepts _ _ rfl

theorem reassignBad : bad [.bind 0 .scalar, .bind 1 (.loan root), .assignView 0 1,
    .bind 1 .scalar, .write root, .use 0] := rejects _ rfl

theorem reassignOk : good [.bind 0 (.loan root), .bind 0 .scalar, .write root, .use 0] :=
  accepts _ _ rfl

theorem staleCopy : run (fun _ => 0) (fun _ => none)
    [.bind 1 (.loan root), .write root, .assignView 0 1, .use 0] = none := rfl

theorem deferredBad : bad [.bind 0 (.loan root), .assignView 1 0, .last 0, .write root, .use 1] :=
  rejects _ rfl

theorem deferredOk : good [.write root, .bind 0 (.loan root), .assignView 1 0, .last 0, .use 1] :=
  accepts _ _ rfl

theorem unknownClosed : bad [.bind 0 (.loan root), .unknown, .use 0] := rejects _ rfl

end Examples

inductive Payload where
  | number | ownedText | product (l r : Payload)

def copies : Payload → Bool
  | .number => true
  | .ownedText => false
  | .product l r => copies l && copies r

inductive Projection where
  | field (f : Pilot.Ownership.field) | variant | element

-- The first non-field projection protects the enclosing place, not its suffix.
def anchor (base : place) : List Projection → place
  | .field f :: rest => anchor (base.1,base.2 ++ [f]) rest
  | _ => base

def matched (success : Bool) (name : Nat) (base : place) (path : List Projection)
    (t : Payload) : Op :=
  if success then .bind name (if copies t then .scalar else .loan (anchor base path))
  else .pass

namespace Patterns
open Examples

def pair := Payload.product .number .ownedText
def somePair := matched true 0 root [.variant] pair

theorem issue35NoDerivation : bad [somePair, .write root, .use 0] := patternBad

theorem issue35AfterUse : good [somePair, .use 0, .last 0, .write root] := beforeWrite

theorem copyPair : good [matched true 0 root [.variant] (.product .number .number),
    .write root, .use 0] := copied

theorem noBindingOnMiss : bad [matched false 0 root [.variant] pair, .use 0] := rejects _ rfl

theorem projectedFields : good [matched true 0 root [.field .Fst] .ownedText,
    .write sibling, .use 0] := accepts _ _ rfl

theorem indexProtectsCollection :
    bad [matched true 0 root [.element, .field .Snd] .ownedText, .write root, .use 0] := patternBad

theorem indexAfterUse :
    good [matched true 0 root [.element] .ownedText, .use 0, .last 0, .write root] := beforeWrite

theorem parentWriteStalesFieldView : run (fun _ => 0) (fun _ => none)
    [.bind 0 (.loan Examples.field), .write root, .use 0] = none := rfl

theorem fieldWriteStalesWholeView : run (fun _ => 0) (fun _ => none)
    [.bind 0 (.loan root), .write Examples.field, .use 0] = none := rfl

theorem siblingWriteKeepsView : ∃ r, run (fun _ => 0) (fun _ => none)
    [.bind 0 (.loan Examples.field), .write sibling, .use 0] = some r := ⟨_,rfl⟩

theorem indexBlocksOtherField :
    bad [matched true 0 root [.element, .field .Snd] .ownedText, .write Examples.field, .use 0] :=
  rejects _ rfl

theorem variantBlocksOtherField :
    bad [matched true 0 root [.variant, .field .Snd] .ownedText, .write Examples.field, .use 0] :=
  rejects _ rfl

theorem passKeepsTheLoan : good [.bind 0 (.loan root), .pass, .use 0] := accepts _ _ rfl

end Patterns
end Origins
