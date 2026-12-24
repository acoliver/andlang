import Pilot.BackfillCore1
import Pilot.BackfillOrigins
import Pilot.Generate

namespace Canonical
open Origins Generate

def unique (e : Env) := Core1.NoDup (e.map Prod.fst)

private theorem memPerm {α : Type} {e f : List α} (p : Permutation e f) (a : α) :
    a ∈ e ↔ a ∈ f := by
  induction p with
  | nil => exact Iff.rfl
  | skip x _ ih => simp only [List.mem_cons, ih]
  | swap => simp only [List.mem_cons, or_left_comm]
  | trans _ _ ih jh => exact ih.trans jh

private theorem uniquePerm {e f : Env} (p : Permutation e f) (u : unique e) : unique f := by
  unfold unique at *
  induction p with
  | nil => exact u
  | skip x p ih =>
    cases u with
    | cons fresh tail =>
      refine .cons (fun h => fresh ?_) (ih tail)
      obtain ⟨y,m,eq⟩ := List.mem_map.mp h
      exact List.mem_map.mpr ⟨y,(memPerm p y).mpr m,eq⟩
  | swap x y l =>
    cases u with
    | cons hy rest =>
      cases rest with
      | cons hx tail =>
        simp only [List.map_cons, List.mem_cons, not_or] at hy
        exact .cons (by simp [Ne.symm hy.1,hx]) (.cons hy.2 tail)
  | trans _ _ ih jh => exact jh (ih u)

theorem lookupOfMember (e : Env) (n : Nat) (o : Origin) (u : unique e) (m : (n,o) ∈ e) :
    lookup n e = some o := by
  induction e with
  | nil => cases m
  | cons kv e ih =>
    obtain ⟨k,v⟩ := kv
    cases u with
    | cons fresh tail =>
      rcases List.mem_cons.mp m with eq | rest
      · cases eq; simp [lookup]
      · have ne : n ≠ k := by
          intro eq
          subst k
          exact fresh (List.mem_map_of_mem (a := (n,o)) Prod.fst rest)
        simp [lookup, ne, ih tail rest]

theorem lookupPerm (e f : Env) (u : unique e) (p : Permutation e f) (n : Nat) :
    lookup n e = lookup n f := by
  cases h : lookup n e with
  | some o => exact (lookupOfMember f n o (uniquePerm p u) ((memPerm p _).mp (member h))).symm
  | none =>
    cases k : lookup n f with
    | none => rfl
    | some o => exact h.symm.trans (lookupOfMember e n o u ((memPerm p _).mpr (member k)))

theorem forgetPerm (n : Nat) (e f : Env) (p : Permutation e f) :
    Permutation (forget n e) (forget n f) := by
  unfold forget
  induction p with
  | nil => exact .nil
  | skip x _ ih =>
    cases h : n == x.1 <;> simp [List.filter_cons, h] <;> first | exact ih | exact .skip x ih
  | swap x y l =>
    cases h : n == x.1 <;> cases k : n == y.1 <;> simp [List.filter_cons,h,k] <;>
      first | exact .refl _ | exact .swap x y _
  | trans _ _ ih jh => exact .trans ih jh

private theorem reversePerm {e f : Env} (p : Permutation e f) : Permutation f e := by
  induction p with
  | nil => exact .nil
  | skip x _ ih => exact .skip x ih
  | swap => exact .swap _ _ _
  | trans _ _ ih jh => exact .trans jh ih

theorem bindPerm (n : Nat) (o : Origin) (e f : Env) (p : Permutation e f) :
    Permutation (Origins.bind n o e) (Origins.bind n o f) :=
  .trans (inserted n o _) (.trans (.skip _ (forgetPerm n e f p)) (reversePerm (inserted n o _)))

theorem allPerm (test : Nat × Origin → Bool) (e f : Env) (p : Permutation e f) :
    e.all test = f.all test := by
  apply Bool.eq_iff_iff.mpr
  simp only [List.all_eq_true, memPerm p]

def same (x y : Option Env) :=
  match x,y with
  | some e, some f => Permutation e f
  | none, none => True
  | _, _ => False

theorem transferPerm (e f : Env) (u : unique e) (p : Permutation e f) (a : Op) :
    same (transfer e a) (transfer f a) := by
  cases a with
  | bind n o => exact bindPerm n o e f p
  | assignView n k =>
    simp only [transfer, lookupPerm e f u p k]
    cases lookup k f with
    | none => exact True.intro
    | some o => exact bindPerm n o e f p
  | last n => exact forgetPerm n e f p
  | use n =>
    simp only [transfer, lookupPerm e f u p n]
    cases lookup n f <;> simp [same,p]
  | write q =>
    simp only [transfer, allPerm _ e f p]
    split <;> simp [same,p]
  | pass => exact p
  | unknown => exact True.intro

def earlier (a b : Nat × Origin) := a.1 < b.1

-- StronglySorted checks the head against every member of the tail.
def ordered : Env → Prop
  | [] => True
  | a::e => ordered e ∧ ∀ b ∈ e, earlier a b

theorem insertOrdered (n : Nat) (o : Origin) (e : Env) (h : ordered e)
    (fresh : n ∉ e.map Prod.fst) : ordered (Origins.insert n o e) := by
  induction e with
  | nil => simp [Origins.insert, ordered]
  | cons kv e ih =>
    obtain ⟨k,v⟩ := kv
    simp only [List.map_cons, List.mem_cons, not_or] at fresh
    rw [Origins.insert]
    split
    · rename_i lt
      refine ⟨h, ?_⟩
      intro b mem
      rcases List.mem_cons.mp mem with rfl | rest
      · exact lt
      · exact Nat.lt_trans lt (h.2 b rest)
    · rename_i ge
      refine ⟨ih h.1 fresh.2, ?_⟩
      intro b mem
      rcases List.mem_cons.mp ((memPerm (inserted n o e) b).mp mem) with rfl | rest
      · exact Nat.lt_of_le_of_ne (Nat.le_of_not_lt ge) (Ne.symm fresh.1)
      · exact h.2 b rest

theorem forgetOrdered (n : Nat) (e : Env) (h : ordered e) : ordered (forget n e) := by
  induction e with
  | nil => exact h
  | cons a e ih =>
    unfold forget
    rw [List.filter_cons]
    split
    · exact ⟨ih h.1, fun b m => h.2 b (List.mem_filter.mp m).1⟩
    · exact ih h.1

theorem transferOrdered (e : Env) (a : Op) (f : Env) (h : ordered e)
    (tr : transfer e a = some f) : ordered f := by
  have bound (n o) : ordered (Origins.bind n o e) :=
    insertOrdered n o _ (forgetOrdered n e h) (absent n e)
  cases a <;> simp only [transfer] at tr
  case assignView n k => cases l : lookup k e <;> rw [l] at tr <;> cases tr; exact bound _ _
  case use n => cases l : lookup n e <;> rw [l] at tr <;> cases tr; exact h
  case write => split at tr <;> cases tr; exact h
  case bind => cases tr; exact bound _ _
  case last => cases tr; exact forgetOrdered _ _ h
  case pass => cases tr; exact h

-- Strict ordering excludes a second copy of the head, so membership suffices.
private theorem orderedExt (e f : Env) (h : ordered e) (j : ordered f)
    (mem : ∀ a, a ∈ e ↔ a ∈ f) : e = f := by
  induction e generalizing f with
  | nil =>
    cases f with
    | nil => rfl
    | cons b f => cases (mem b).mpr (.head _)
  | cons a e ih =>
    have m := (mem a).mp (.head _)
    cases f with
    | nil => cases m
    | cons b f =>
      have eq : a = b := by
        rcases List.mem_cons.mp m with eq | rest
        · exact eq
        rcases List.mem_cons.mp ((mem b).mpr (.head _)) with eq | other
        · exact eq.symm
        · exact False.elim (Nat.lt_asymm (h.2 b other) (j.2 a rest))
      subst b
      refine congrArg (List.cons a) (ih f h.1 j.1 ?_)
      intro x
      by_cases eq : x = a
      · subst x
        exact ⟨fun k => False.elim (Nat.lt_irrefl _ (h.2 a k)),
               fun k => False.elim (Nat.lt_irrefl _ (j.2 a k))⟩
      · simpa [eq] using mem x

theorem canonical (e f : Env) (h : ordered e) (j : ordered f) (p : Permutation e f) : e = f :=
  orderedExt e f h j (memPerm p)

def diamonds : Nat → Nat → Code
  | 0, _ => [[]]
  | k+1, p =>
    let a := Op.bind p .scalar
    let b := Op.bind (p+1) .scalar
    [(a,p+1),(b,p+2)] :: [(b,p+3)] :: [(a,p+3)] :: [(.pass,p+4)] :: diamonds k (p+4)

def count (n : Nat) :=
  match generate (4*n) (diamonds n 0) 0 (fun _ => true) with
  | .accepted t => some t.length
  | _ => none

theorem sharedRows : [1,2,3,4].map count = [5,9,13,17].map some := by rfl

theorem generatedOrdered (fuel : Nat) (g : Code) (entry : Nat) (post : Env → Bool) (t : Table)
    (h : generate fuel g entry post = .accepted t) : ∀ p e, (p,e) ∈ t → ordered e := by
  obtain ⟨valid, least⟩ := generated fuel g entry post t h
  have cert := (validateExact g entry post t).mp valid
  have both : models g entry post (fun p e => (p,e) ∈ t ∧ ordered e) := by
    refine ⟨⟨cert.starts, True.intro⟩, ?_⟩
    rintro p e ⟨m,ord⟩
    obtain ⟨es,node,done,edges⟩ := cert.closed p e m
    refine ⟨es,node,done,?_⟩
    intro a q edge
    obtain ⟨f,tr,found⟩ := edges a q edge
    exact ⟨f,tr,found,transferOrdered e a f ord tr⟩
  exact fun p e m => (least _ both p e m).2

theorem duplicateNamesAreObservable :
    transfer [(0,.scalar),(0,.loan Examples.root)] (.assignView 1 0) ≠
    transfer [(0,.loan Examples.root),(0,.scalar)] (.assignView 1 0) := by decide

end Canonical
