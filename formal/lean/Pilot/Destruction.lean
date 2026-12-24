import Pilot.Deferred

namespace Core0.Destruction
open Pilot.Memory
inductive Cell where
  | absent | leaf (id : Nat) | pair (hook : Option Nat) (left right : Cell)

def full : Cell → Bool
  | .absent => false
  | .leaf _ => true
  | .pair _ l r => full l && full r

def legal : Cell → Bool
  | .pair none l r => legal l && legal r
  | .pair (some _) l r => full l && full r
  | _ => true

inductive Event where
  | user (id : Nat) | destroy (id : Nat) | retire (slot : Nat) | evaluated | install

def hookEvents : Option Nat → List Event
  | some n => [.user n]
  | none => []

def order : Cell → List Event
  | .absent => []
  | .leaf n => [.destroy n]
  | .pair h l r => hookEvents h ++ (order l ++ order r)

abbrev Binding := Nat × Cell
def bindingOrder (b : Binding) := order b.2 ++ [Event.retire b.1]
def expected (bs : List Binding) := bs.reverse.bind bindingOrder

inductive Task where
  | visit (x : Cell) | emit (e : Event)

def meaning : Task → List Event
  | .visit x => order x
  | .emit e => [e]

def push (k : List Task) (b : Binding) := Task.visit b.2 :: .emit (.retire b.1) :: k
def schedule (bs : List Binding) := bs.foldl push []
def tick : List Task → Option (List Event × List Task)
  | [] => none
  | .emit e :: k => some ([e],k)
  | .visit .absent :: k => some ([],k)
  | .visit (.leaf n) :: k => some ([.destroy n],k)
  | .visit (.pair h l r) :: k => some (hookEvents h,.visit l :: .visit r :: k)

def nodes : Cell → Nat
  | .pair _ l r => (nodes l + nodes r) + 1
  | _ => 1

def cost : List Task → Nat
  | [] => 0
  | .emit _ :: k => cost k + 1
  | .visit x :: k => nodes x + cost k

def execute : Nat → List Task → Option (List Event)
  | _, [] => some []
  | 0, _::_ => none
  | n+1, t::k => (tick (t::k)).bind fun (out,rest) => (execute n rest).map (out ++ ·)

theorem tickExact (t : Task) (k : List Task) :
    ∃ out rest, tick (t::k) = some (out,rest) ∧ cost (t::k) = cost rest + 1 ∧
      (t::k).bind meaning = out ++ rest.bind meaning := by
  cases t with
  | emit e => exact ⟨_,_,rfl,rfl,rfl⟩
  | visit x =>
    cases x <;> refine ⟨_,_,rfl,?_,?_⟩ <;>
      simp [cost,nodes,List.bind,meaning,order,List.append_assoc] <;> omega

theorem runExact (fuel : Nat) (todo : List Task) (h : cost todo = fuel) :
    execute fuel todo = some (todo.bind meaning) := by
  induction fuel generalizing todo with
  | zero =>
    cases todo with
    | nil => rfl
    | cons t k =>
      obtain ⟨_,_,_,c,_⟩ := tickExact t k
      omega
  | succ n ih =>
    cases todo with
    | nil => rfl
    | cons t k =>
      obtain ⟨out,rest,e,c,trace⟩ := tickExact t k
      have run := ih rest (by omega)
      simp [execute,e,run,trace]

private theorem bindAppend (xs ys : List Binding) :
    (xs ++ ys).bind bindingOrder = xs.bind bindingOrder ++ ys.bind bindingOrder := by
  induction xs <;> simp_all [List.bind,List.append_assoc]

theorem buildOrder (bs : List Binding) (k : List Task) :
    (bs.foldl push k).bind meaning = expected bs ++ k.bind meaning := by
  induction bs generalizing k with
  | nil => rfl
  | cons x xs ih =>
    rw [List.foldl_cons,ih,expected,expected,List.reverse_cons,bindAppend]
    simp [List.bind,push,meaning,bindingOrder,List.append_assoc]

theorem scopeOrder (bs : List Binding) :
    execute (cost (schedule bs)) (schedule bs) = some (expected bs) := by
  rw [runExact _ _ rfl, schedule, buildOrder]
  simp

def assign : Option (Cell × Cell) → Option (List Event × Cell)
  | none => none
  | some (old,new) =>
    if legal old && full new then
      (execute (nodes old) [.visit old]).map fun es => (Event.evaluated :: es ++ [.install],new)
    else none

theorem assignOrder (old new : Cell) (a : legal old = true) (b : full new = true) :
    assign (some (old,new)) = some (Event.evaluated :: order old ++ [.install],new) := by
  have run := runExact (nodes old) [.visit old] (by simp [cost])
  simp [assign,a,b,run,List.bind,meaning]

def closeRegion (slots : Store → List Binding) (m : Store) (work : Exit.Jobs Deferred.Action) :=
  (Deferred.execute m work).bind fun n =>
    let bs := slots n
    if bs.all (fun b => legal b.2) then execute (cost (schedule bs)) (schedule bs) else none

theorem destructionOrder :
    (∀ (slots : Store → List Binding) m work n, Deferred.execute m work = some n →
      (slots n).all (fun b => legal b.2) = true → closeRegion slots m work = some (expected (slots n))) ∧
    (∀ bs, execute (cost (schedule bs)) (schedule bs) = some (expected bs)) ∧
    (∀ old new, legal old = true → full new = true →
      assign (some (old,new)) = some (Event.evaluated :: order old ++ [.install],new)) := by
  refine ⟨?_,scopeOrder,assignOrder⟩
  intro slots m work n e h
  simp [closeRegion,e,h,scopeOrder]
  exact List.all_eq_true.mp h

inductive Justified : Bool → Cell → List Event → Prop
  | hole : Justified false .absent []
  | owned {b n} : Justified b (.leaf n) [.destroy n]
  | plain {b l r xs ys} : Justified b l xs → Justified b r ys →
      Justified b (.pair none l r) (xs ++ ys)
  | hook {n l r xs ys} : Justified true l xs → Justified true r ys →
      Justified false (.pair (some n) l r) (.user n :: (xs ++ ys))
  | nestedHook {n l r xs ys} : Justified true l xs → Justified true r ys →
      Justified true (.pair (some n) l r) (.user n :: (xs ++ ys))

theorem fullTrace (x : Cell) (h : full x = true) : Justified true x (order x) := by
  induction x with
  | absent => contradiction
  | leaf => exact .owned
  | pair tag _ _ l r =>
    obtain ⟨a,b⟩ := Bool.and_eq_true _ _ |>.mp h
    cases tag <;> simp only [order, hookEvents, List.nil_append, List.cons_append]
    · exact .plain (l a) (r b)
    · exact .nestedHook (l a) (r b)

theorem legalTrace (x : Cell) (h : legal x = true) : Justified false x (order x) := by
  induction x with
  | absent => exact .hole
  | leaf => exact .owned
  | pair tag _ _ l r =>
    cases tag <;> simp only [legal,Bool.and_eq_true] at h <;> simp only [order, hookEvents, List.nil_append, List.cons_append]
    · exact .plain (l h.1) (r h.2)
    · exact .hook (fullTrace _ h.1) (fullTrace _ h.2)
end Core0.Destruction
