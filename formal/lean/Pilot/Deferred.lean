import Pilot.Exit

namespace Core0.Deferred
open Pilot.Memory Pilot.Ownership Core0.Exit

inductive Action where
  | readAt (p : place) | takeAt (p : place) | setInt (p : place) (z : Int)

def register (body : List Action) (r : Region Action) := { r with actions := body ++ r.actions }
def build (r : Region Action) (reached : List (List Action)) :=
  reached.foldl (fun acc body => register body acc) r

theorem lifo (reached : List (List Action)) (r : Region Action) :
    (build r reached).actions = reached.reverse.join ++ r.actions := by
  induction reached generalizing r with
  | nil => rfl
  | cons a rest ih =>
    change (build (register a r) rest).actions = _
    rw [ih]
    have h (xs : List (List Action)) : (xs ++ [a]).join = xs.join ++ a := by
      induction xs <;> simp [List.join,List.append_assoc, *]
    simp [register,h,List.append_assoc]

def perform (m : Store) : loans × Action → Option Store
  | (ls,.readAt p) => (eval m ls (.copyInt (.Owner p))).map Prod.snd
  | (ls,.takeAt p) => (eval m ls (.move p)).map Prod.snd
  | (ls,.setInt p z) => write m ls (.Owner p) (.int z)

inductive Enabled (ls : loans) : Facts → Action → Facts → Prop
  | readOK {f p g} : ExprType ls f (.copyInt (.Owner p)) intTy g → Enabled ls f (.readAt p) g
  | takeOK {f p g t} : ExprType ls f (.move p) t g → Enabled ls f (.takeAt p) g
  | setOK {f p z g old} : resolve ls .Change (.Owner p) = some (p,none) →
      get f p = some old → shape old = intTy → put f p (mark true intTy) = some g →
      Enabled ls f (.setInt p z) g

inductive Checked : Facts → Jobs Action → Facts → Prop
  | empty {f} : Checked f [] f
  | cons {f ls a g rest h} : Enabled ls f a g → Checked g rest h → Checked f ((ls,a)::rest) h

def execute (m : Store) : Jobs Action → Option Store
  | [] => some m
  | x::rest => (perform m x).bind fun n => execute n rest

theorem actionSound {ls f a g m} (h : Enabled ls f a g) (hm : Matches f m) :
    ∃ n, perform m (ls,a) = some n ∧ Matches g n := by
  cases h with
  | readOK t | takeOK t =>
    obtain ⟨v,n,e,_,mn⟩ := evalSound t hm
    exact ⟨n, by simp [perform,e], mn⟩
  | setOK r e sh u =>
    rename_i p z old
    exact writeSound (v := .int z) hm r trivial e sh u

theorem executeSound {f work g} (h : Checked f work g) (m : Store) (hm : Matches f m) :
    ∃ n, execute m work = some n ∧ Matches g n := by
  induction h generalizing m with
  | empty => exact ⟨_,rfl,hm⟩
  | cons ok _ ih =>
    obtain ⟨n,e,mn⟩ := actionSound ok hm
    simp only [execute,e,Option.bind]
    exact ih n mn

def leave (j : Jump) (s : Stack Action) (saved : loans) (m : Store) :=
  (route j s saved).bind fun (work,ls,t) => (execute m work).map fun n => (n,ls,t)

theorem deferSafety :
    (∀ reached r, (build r reached).actions = reached.reverse.join ++ r.actions) ∧
    (∀ j s saved work ls t f g m, route j s saved = some (work,ls,t) →
      Checked f work g → Matches f m →
      ∃ n, leave j s saved m = some (n,ls,t) ∧ Matches g n) := by
  refine ⟨lifo,?_⟩
  intro j s saved work ls t f g m hr ok hm
  obtain ⟨n,e,mn⟩ := executeSound ok m hm
  exact ⟨n,by simp [leave,hr,e],mn⟩
end Core0.Deferred
