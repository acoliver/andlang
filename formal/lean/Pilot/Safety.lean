import Pilot.Core

namespace Core0
open Pilot.Ownership Pilot.Memory
variable {f g : Facts} {mem : Store} {p : place} {base : Option place}
variable {ls : loans} {e : Expr} {ty : Ty} {a : access}

theorem readyLoadTree {t : Fact} {u : Tree Option}
    (rel : TreeRel (F := fun _ => Bool) present t u) (ok : ready t) :
    ∃ v, loadTree u = some v ∧ shape v = shape t := by
  induction rel with
  | int h =>
    obtain ⟨x, rfl⟩ := h ok
    exact ⟨.int x, rfl, rfl⟩
  | unit h =>
    obtain ⟨x, rfl⟩ := h ok
    exact ⟨.unit x, rfl, rfl⟩
  | record _ _ left right =>
    obtain ⟨a,ha,sa⟩ := left ok.1
    obtain ⟨b,hb,sb⟩ := right ok.2
    refine ⟨.record a b, by simp [loadTree, ha, hb], ?_⟩
    simp [shape,treeMap] at sa sb ⊢
    exact ⟨sa,sb⟩

theorem readyLoad (hm : Matches f mem) (ok : available f p) :
    ∃ v, load mem p = some v := by
  obtain ⟨t,h,r⟩ := ok
  obtain ⟨u,hu,rel⟩ := relatedGet hm h
  obtain ⟨v,hv,_⟩ := readyLoadTree rel r
  exact ⟨v, by simp [load, hu, hv]⟩

theorem readyAnchor (hm : Matches f mem) (ok : anchor f base) : live mem base = true := by
  cases base with
  | none => rfl
  | some q =>
    obtain ⟨v,hv⟩ := readyLoad (p := q) hm ok
    simp [live, hv]

theorem blank (t : Ty) :
    TreeRel (F := fun _ => Bool) present (mark false t) (emptyCells t) := by
  induction t with
  | int => exact .int (by simp [present])
  | unit => exact .unit (by simp [present])
  | record _ _ l r => exact .record l r

theorem filled (v : Value) :
    TreeRel (F := fun _ => Bool) present (mark true (shape v)) (occupied v) := by
  induction v with
  | int x => exact .int (fun _ => ⟨x,rfl⟩)
  | unit x => exact .unit (fun _ => ⟨x,rfl⟩)
  | record _ _ l r => exact .record l r

theorem weakenTree {t u : Fact} {v : Tree Option}
    (h : TreeRel (F := fun _ => Bool) (G := fun _ => Bool) weaker t u)
    (rel : TreeRel (F := fun _ => Bool) present t v) :
    TreeRel (F := fun _ => Bool) present u v := by
  induction h generalizing v with
  | int weak => cases rel with | int live => exact .int (fun b => live (weak b))
  | unit weak => cases rel with | unit live => exact .unit (fun b => live (weak b))
  | record _ _ left right =>
    cases rel with
    | record l r => exact .record (left l) (right r)

theorem weaken (h : forgets f g) (hm : Matches f mem) : Matches g mem := by
  induction h generalizing mem with
  | nil => cases hm; exact .nil
  | cons w _ ih =>
    cases hm with
    | cons head tail => exact .cons (weakenTree w head) (ih tail)

theorem evalSound (ht : ExprType ls f e ty g) (hm : Matches f mem) :
    ∃ v n, eval mem ls e = some (v,n) ∧ shape v = ty ∧ Matches g n := by
  cases ht with
  | literal => exact ⟨_, _, rfl, rfl, hm⟩
  | copy resolveOK readyBase atP =>
    obtain ⟨u,hu,rel⟩ := relatedGet hm atP
    cases rel with
    | int liveCell =>
      obtain ⟨x, rfl⟩ := liveCell rfl
      exact ⟨.int x, mem, by simp [eval, resolveOK, readyAnchor hm readyBase,
        load, hu, loadTree], rfl, hm⟩
  | @move q t _ clear atP ok updated =>
    obtain ⟨u,hu,rel⟩ := relatedGet hm atP
    obtain ⟨v,hv,sv⟩ := readyLoadTree rel ok
    obtain ⟨n,hn,rel'⟩ := relatedPut hm (blank (shape t)) updated
    exact ⟨v,n,by simp [eval,clear,load,hu,hv,sv,hn],sv,rel'⟩

theorem writeSound {old : Fact} {v : Value} (hm : Matches f mem)
    (dest : resolve ls .Change a = some (p,base)) (liveBase : anchor f base)
    (atP : get f p = some old) (types : shape old = shape v)
    (updated : put f p (mark true (shape v)) = some g) :
    ∃ n, write mem ls a v = some n ∧ Matches g n := by
  obtain ⟨u,hu,rel⟩ := relatedGet hm atP
  obtain ⟨n,hn,rel'⟩ := relatedPut hm (filled v) updated
  exact ⟨n,by simp [write,dest,readyAnchor hm liveBase,hu,← relatedShape rel,
    types,shapeEqRefl,hn],rel'⟩

theorem guardSound (ht : ExprType ls f e intTy g) (hm : Matches f mem) :
    ∃ z n, eval mem ls e = some (.int z,n) ∧ Matches g n := by
  obtain ⟨v,n,hv,sv,hn⟩ := evalSound ht hm
  cases v with
  | int z => exact ⟨z,n,hv,hn⟩
  | unit | record => simp [shape,treeMap,intTy] at sv

theorem resumeSound {k : List Frame} (h : Cont ls f k) (hm : Matches f mem) :
    safe (resume mem ls k) := by
  induction h with
  | stop => trivial
  | @next ls _ _ _ _ st ct => cases ls <;> exact ⟨_,_,hm,st,ct⟩
  | endLoan ct => exact ⟨_,_,hm,.skip,ct⟩
  | forget w _ ih => exact ih (weaken w hm)

theorem advanceSound {c : Config} (h : wellTyped c) : safe (advance c) := by
  cases c with
  | run m l s k =>
    obtain ⟨_,_,hm,typed,ct⟩ := h
    cases typed with
    | skip => exact resumeSound ct hm
    | eval expr =>
      obtain ⟨v,n,hv,_,hn⟩ := evalSound expr hm
      simp only [advance,hv]
      exact ⟨_,_,hn,.skip,ct⟩
    | assign expr dest liveBase atP types update =>
      obtain ⟨v,n,hv,sv,hn⟩ := evalSound expr hm
      rw [← sv] at types update
      obtain ⟨t,ht,rel⟩ := writeSound hn dest liveBase atP types update
      simp only [advance,hv,ht]
      exact ⟨_,_,rel,.skip,ct⟩
    | seq first second => exact ⟨_,_,hm,first,.next second ct⟩
    | branch test yes no wy wn =>
      obtain ⟨z,n,hv,hn⟩ := guardSound test hm
      simp only [advance,choose,hv]
      split
      · exact ⟨_,_,hn,no,.forget wn ct⟩
      · exact ⟨_,_,hn,yes,.forget wy ct⟩
    | loop test body forget =>
      obtain ⟨z,n,hv,hn⟩ := guardSound test hm
      simp only [advance,choose,hv]
      split
      · exact ⟨_,_,hn,.skip,ct⟩
      · exact ⟨_,_,hn,body,.forget forget (.next (.loop test body forget) ct)⟩
    | borrow clear avail body =>
      obtain ⟨v,hv⟩ := readyLoad hm avail
      simp only [advance,clear,hv,if_true]
      exact ⟨_,_,hm,body,.endLoan ct⟩

theorem progress {c : Config} (h : wellTyped c) :
    (∃ m, advance c = .done m) ∨ (∃ d, step c d) := by
  have ok := advanceSound h
  cases e : advance c with
  | done m => exact .inl ⟨m, rfl⟩
  | more d => exact .inr ⟨d, e⟩
  | wrong => rw [e] at ok; exact False.elim ok

theorem preservation {c d : Config} (h : wellTyped c) (edge : step c d) : wellTyped d := by
  have ok := advanceSound h
  unfold step at edge
  rw [edge] at ok
  exact ok

theorem core0_safety {initial reachable : Config}
    (h : wellTyped initial) (r : Reaches initial reachable) :
    wellTyped reachable ∧
      ((∃ m, advance reachable = .done m) ∨ (∃ next, step reachable next)) := by
  induction r with
  | refl => exact ⟨h,progress h⟩
  | trans edge _ ih => exact ih (preservation h edge)

end Core0
