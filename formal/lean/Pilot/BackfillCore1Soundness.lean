import Pilot.BackfillCore1Typing

/- `formal/theories/Core1Soundness.v`. -/

set_option autoImplicit false

namespace Core1
open Pilot.Ownership Pilot.Memory
open Core0 (Expr Facts ready forgets weaker intTy Matches present load loadTree eval write)

universe u v in
theorem relatedApp {A : Type u} {B : Type v} {R : A → B → Prop} {P F : List A} {Q M : List B}
    (h : All₂ R P Q) (k : All₂ R F M) : All₂ R (P++F) (Q++M) := by
  induction h with
  | nil => exact k
  | cons head _ ih => exact .cons head ih

theorem matchesPop {P F : Facts} {M : Store} (h : Matches (P++F) M) :
    Matches P (M.take P.length) := by
  induction P generalizing M with
  | nil => exact .nil
  | cons a P ih =>
    cases h with
    | cons head tail => exact .cons head (ih tail)

theorem matchesLength {F : Facts} {M : Store} (h : Matches F M) : F.length = M.length := by
  induction h with
  | nil => rfl
  | cons _ _ ih => simp [ih]

theorem weakerRefl (t : Fact) :
    TreeRel (F := fun _ => Bool) (G := fun _ => Bool) weaker t t := by
  induction t with
  | int => exact .int (fun h => h)
  | unit => exact .unit (fun h => h)
  | record _ _ l r => exact .record l r

theorem forgetsPrefix (P : Facts) {F G : Facts} (h : forgets F G) :
    forgets (P++F) (P++G) := by
  induction P with
  | nil => exact h
  | cons p _ ih => exact .cons (weakerRefl p) ih

universe u in
theorem nthShift {A : Type u} (P F : List A) (n : Nat) : (P++F)[P.length+n]? = F[n]? := by
  induction P with
  | nil => simp
  | cons a P ih => simp [Nat.succ_add, ih]

theorem getLocalBase {I : Layout} {P : Facts} (F : Facts) (p : place) (base : baseOk I P) :
    Pilot.Memory.get (P++F) (localPlace I p) = Pilot.Memory.get F p := by
  unfold baseOk at base
  simp [Pilot.Memory.get, localPlace, base, nthShift]

universe u in
theorem replaceLocalShift {A : Type u} (P F : List A) (n : Nat) (a : A) :
    replaceLocal (P.length+n) (P++F) a = (replaceLocal n F a).map (P ++ ·) := by
  induction P with
  | nil => cases h : replaceLocal n F a <;> simp [h]
  | cons x P ih =>
    have shift : (x :: P).length + n = (P.length + n) + 1 := by simp [Nat.succ_add]
    rw [shift]
    simp only [List.cons_append, replaceLocal]
    simp only [List.append_eq, ih]
    cases replaceLocal n F a <;> simp

theorem putLocalBase {I : Layout} {P F G : Facts} {p : place} {a : Fact}
    (base : baseOk I P) (h : put F p a = some G) :
    put (P++F) (localPlace I p) a = some (P++G) := by
  unfold baseOk at base
  unfold put at h ⊢
  simp only [localPlace, base, nthShift]
  cases e : F[p.1]? with
  | none => simp [e] at h
  | some t =>
    cases s : setFields p.2 t a with
    | none => simp [e, s] at h
    | some t' =>
      simp [e, s] at h
      simp [s, replaceLocalShift, h]

universe u in
theorem putGetSameFields {F : Type → Type u} {fs : path} {t u : Tree F}
    (h : getFields fs t = some u) : setFields fs t u = some t := by
  induction fs generalizing t with
  | nil => simp [getFields] at h; simp [setFields, h]
  | cons f fs ih =>
    cases f <;> cases t <;> simp [getFields] at h <;> simp [setFields, ih h]

universe u in
theorem replaceLocalSame {A : Type u} {xs : List A} {n : Nat} {a : A} (h : xs[n]? = some a) :
    replaceLocal n xs a = some xs := by
  induction xs generalizing n with
  | nil => simp at h
  | cons x xs ih =>
    cases n with
    | zero => simp at h; simp [replaceLocal, h]
    | succ n => simp at h; simp [replaceLocal, ih h]

universe u in
theorem putGetSame {F : Type → Type u} {M : List (Tree F)} {p : place} {a : Tree F}
    (h : Pilot.Memory.get M p = some a) : put M p a = some M := by
  unfold Pilot.Memory.get at h
  unfold put
  cases e : M[p.1]? with
  | none => simp [e] at h
  | some t =>
    simp [e] at h
    simp [putGetSameFields h, replaceLocalSame e]

theorem readyMark {a : Fact} (h : ready a) : mark true (shape a) = a := by
  induction a with
  | int b => simp [ready] at h; subst b; rfl
  | unit b => simp [ready] at h; subst b; rfl
  | record l r ihl ihr =>
    change Tree.record (mark true (shape l)) (mark true (shape r)) = Tree.record l r
    rw [ihl h.1, ihr h.2]

theorem loadShape {F : Facts} {p : place} {t : Ty} {M : Store}
    (h : readyAt F p t) (hm : Matches F M) : ∃ v, load M p = some v ∧ shape v = t := by
  obtain ⟨a, at_, isReady, sh⟩ := h
  obtain ⟨u, atU, rel⟩ := relatedGet hm at_
  obtain ⟨v, loaded, sv⟩ := Core0.readyLoadTree rel isReady
  exact ⟨v, by simp [load, atU, loaded], sv.trans sh⟩

theorem authorizedOwner {I : Layout} {C : Scope} {i : intent} {q p : place} {via : List Nat}
    (h : authorize I C i (.Owner q) = some (p,via)) : p = localPlace I q := by
  simp only [authorize] at h
  split at h
  · cases h; rfl
  · cases h

theorem atomSound {I : Layout} {C : Scope} {P F G : Facts} {e : Expr} {t : Ty} {M : Store}
    (base : baseOk I P) (hm : Matches (P++F) M) (typed : AtomType I C P F e t G) :
    ∃ v N, atomEval I C M e = some (v,N) ∧ shape v = t ∧ Matches (P++G) N := by
  cases typed with
  | literal => exact ⟨_, _, rfl, rfl, hm⟩
  | @copy a p via auth atP =>
    have core : Core0.ExprType [] (P++F) (.copyInt (.Owner p)) intTy (P++F) :=
      .copy (base := none) rfl trivial atP
    obtain ⟨v, N, ran, sv, after⟩ := Core0.evalSound core hm
    exact ⟨v, N, by simp only [atomEval, auth, ran], sv, after⟩
  | @move p old G allowed atF isReady updated =>
    have core : Core0.ExprType [] (P++F) (.move (localPlace I p)) (shape old) (P++G) :=
      .move rfl (by rw [getLocalBase F p base]; exact atF) isReady (putLocalBase base updated)
    obtain ⟨v, N, ran, sv, after⟩ := Core0.evalSound core hm
    exact ⟨v, N, by simp only [atomEval, allowed, if_true, ran], sv, after⟩

theorem write1Sound {I : Layout} {C : Scope} {P F G : Facts} {a : access} {v : Value}
    {M : Store} (base : baseOk I P) (hm : Matches (P++F) M)
    (typed : WriteType I C P F a (shape v) G) :
    ∃ N, assignValue I C M a v = some N ∧ Matches (P++G) N := by
  generalize sv : shape v = t at typed
  cases typed with
  | @owner q p via old _ _ auth atF sh updated =>
    subst sv
    have eq := authorizedOwner auth
    subst p
    have atP : Pilot.Memory.get (P++F) (localPlace I q) = some old := by
      rw [getLocalBase F q base]; exact atF
    obtain ⟨N, wrote, after⟩ := Core0.writeSound (ls := []) (a := .Owner (localPlace I q))
      (base := none) (v := v) hm rfl trivial atP sh (putLocalBase base updated)
    exact ⟨N, by simp only [assignValue, auth, wrote], after⟩
  | @via n fs p via _ auth isReady =>
    obtain ⟨old, atP, ok, sh⟩ := isReady
    have types : shape old = shape v := sh.trans sv.symm
    have same : put (P++F) p (mark true (shape v)) = some (P++F) := by
      rw [← types, readyMark ok]
      exact putGetSame atP
    obtain ⟨N, wrote, after⟩ := Core0.writeSound (ls := []) (a := .Owner p)
      (base := none) (v := v) hm rfl trivial atP types same
    exact ⟨N, by simp only [assignValue, auth, wrote], after⟩

theorem argumentSound {I : Layout} {C : Scope} {P F G : Facts} {seen seen' : loans}
    {p : Passing × Ty} {a : Argument} {g : Option Grant} {M : Store}
    (base : baseOk I P) (hm : Matches (P++F) M)
    (typed : ArgumentType I C P seen F p a seen' G g) :
    ∃ N c, nextArgument I C M seen p a = some (N,c,g,seen') ∧
      TreeRel (F := fun _ => Bool) present (paramFact p) c ∧ Matches (P++G) N := by
  cases typed with
  | takeLiteral =>
    exact ⟨M, occupied _, by simp [nextArgument, shapeEqRefl], Core0.filled _, hm⟩
  | takeMove clear atom =>
    obtain ⟨v, N, ran, sv, after⟩ := atomSound base hm atom
    subst sv
    exact ⟨N, occupied v, by simp [nextArgument, clear, ran, shapeEqRefl],
      Core0.filled v, after⟩
  | @lend pm t a m p via mode_ auth clear isReady =>
    obtain ⟨v, loaded, sv⟩ := loadShape isReady hm
    cases pm <;> simp [loanMode] at mode_ <;> subst m <;>
      exact ⟨M, emptyCells t,
        by simp [nextArgument, loanMode, auth, clear, loaded, sv, shapeEqRefl],
        Core0.blank t, hm⟩

theorem prepareSound {I : Layout} {C : Scope} {P F G : Facts} {seen : loans}
    {ps : Formals} {args : List Argument} {gs : List (Option Grant)} {M : Store}
    (base : baseOk I P) (hm : Matches (P++F) M)
    (typed : ArgumentsType I C P seen F ps args G gs) :
    ∃ N slots, prepare I C M seen ps args = some (N,slots,gs) ∧
      Matches (P++G) N ∧ Matches (ps.map paramFact) slots := by
  induction typed generalizing M with
  | nil => exact ⟨M, [], rfl, hm, .nil⟩
  | cons one _ ih =>
    obtain ⟨N, c, first, relC, afterN⟩ := argumentSound base hm one
    obtain ⟨K, cs, rest, afterK, relCs⟩ := ih afterN
    exact ⟨K, c :: cs, by simp [prepare, first, rest], afterK, .cons relC relCs⟩

theorem emptyLocalsMatch (ts : List Ty) :
    Matches (ts.map (mark false)) (ts.map emptyCells) := by
  induction ts with
  | nil => exact .nil
  | cons t _ ih => exact .cons (Core0.blank t) ih

theorem programStart {p : Program} {F : Facts} {M : Store}
    (typed : programType p F) (hm : Matches F M) : wellTyped (start p M) := by
  obtain ⟨tables, G, main⟩ := typed
  exact ⟨tables, [], F, none, rfl, hm, .run main (.stop), .bottom⟩

def safe : Outcome → Prop
  | .more c => wellTyped c
  | .done _ => True
  | .wrong => False

theorem runWellTyped {T : Table} {M : Store} {I : Layout} {C : Scope} {s : Statement}
    {k : Kont} {stack : List Frame} {P F G : Facts} {r : Option Definition}
    (tables : tableType T) (base : baseOk I P) (hm : Matches (P++F) M)
    (st : StackType T P r stack) (typed : StmtType T I C P F s G)
    (kont : KontType T I P C G k r) :
    wellTyped (.running T M I C (.run s k) stack) :=
  ⟨tables, P, F, r, base, hm, .run typed kont, st⟩

theorem configWellTyped {T : Table} {M : Store} {I : Layout} {C : Scope} {c : Control}
    {stack : List Frame} {P F : Facts} {r : Option Definition}
    (tables : tableType T) (base : baseOk I P) (hm : Matches (P++F) M)
    (st : StackType T P r stack) (typed : ControlType T I C P F c r) :
    wellTyped (.running T M I C c stack) :=
  ⟨tables, P, F, r, base, hm, typed, st⟩

theorem enterSound {T : Table} {M : Store} {I : Layout} {C : Scope} {f : Nat}
    {args : List Argument}
    {dst : Definition → List (Option Grant) → Option Destination}
    {stack : List Frame} {P F G : Facts} {d : Definition} {gs : List (Option Grant)}
    {dst' : Destination}
    (tables : tableType T) (base : baseOk I P) (hm : Matches (P++F) M)
    (found : T[f]? = some d)
    (arguments : ArgumentsType I C P [] F d.parameters args G gs)
    (inputs : inputsOk (P++G) C d gs) (dest : dst d gs = some dst')
    (st : StackType T (P++G) (some d) (⟨I, C, dst'⟩ :: stack)) :
    safe (enter T M I C f args dst stack) := by
  obtain ⟨N, slots, ran, afterN, relSlots⟩ := prepareSound base hm arguments
  obtain ⟨_, check⟩ := tables d (List.getElem?_mem found)
  obtain ⟨H, body, tail⟩ := check _ _ _ inputs
  simp only [enter, found, ran, dest, safe]
  rw [← matchesLength afterN]
  refine runWellTyped tables rfl ?_ st body (.body tail)
  rw [List.append_assoc N]
  exact relatedApp afterN (relatedApp relSlots (emptyLocalsMatch _))

theorem resumeSound {T : Table} {M : Store} {I : Layout} {P F : Facts} {C : Scope}
    {k : Kont} {r : Option Definition} {stack : List Frame}
    (kont : KontType T I P C F k r) (tables : tableType T) (base : baseOk I P)
    (hm : Matches (P++F) M) (st : StackType T P r stack) :
    safe (advance (.running T M I C (.run .skip k) stack)) := by
  induction kont with
  | stop => cases st; exact trivial
  | next typed rest =>
    exact runWellTyped tables base hm st typed rest
  | scope rest =>
    exact runWellTyped tables base hm st (.skip) rest
  | body tail =>
    exact configWellTyped tables base hm st (.finish tail)
  | forget weaker_ _ ih =>
    exact ih (Core0.weaken (forgetsPrefix P weaker_) hm) st

theorem runSound {T : Table} {M : Store} {I : Layout} {C : Scope} {P F : Facts}
    {s : Statement} {G : Facts} {k : Kont} {r : Option Definition} {stack : List Frame}
    (tables : tableType T) (base : baseOk I P) (hm : Matches (P++F) M)
    (st : StackType T P r stack) (typed : StmtType T I C P F s G)
    (kont : KontType T I P C G k r) :
    safe (advance (.running T M I C (.run s k) stack)) := by
  cases typed with
  | skip => exact resumeSound kont tables base hm st
  | eval expr =>
    exact configWellTyped tables base hm st
      (.compute expr (.discard kont))
  | assign expr written =>
    exact configWellTyped tables base hm st
      (.compute expr (.place written kont))
  | seq first second =>
    exact runWellTyped tables base hm st first (.next second kont)
  | branch test yes no wy wn =>
    exact configWellTyped tables base hm st
      (.compute test (.choose yes no wy wn kont))
  | loop test body weaker_ =>
    exact configWellTyped tables base hm st
      (.compute test (.repeatLoop test body weaker_ kont))
  | borrow auth avail body =>
    obtain ⟨v, loaded⟩ := Core0.readyLoad hm avail
    simp only [advance, auth, loaded, safe]
    exact runWellTyped tables base hm st body (.scope kont)
  | @refCall _ _ _ f args s d m t o G' gs _ found sig arguments inputs isPresent bodies =>
    refine enterSound (d := d) (gs := gs) (dst' := .view d gs s k)
      tables base hm found arguments inputs ?_ ?_
    · simp [doViewCall, sig]
    · have bodies' := (refCallPremise (selector d.parameters m t o)
        (fun n fs => returnScope C gs d.parameters m o n fs)
        (fun D => StmtType T I D P G' s G)).mpr ⟨isPresent, bodies⟩
      exact .saveView base st sig inputs bodies' kont

theorem computeSound {T : Table} {M : Store} {I : Layout} {C : Scope} {P F : Facts}
    {e : Expression} {t : Ty} {G : Facts} {u : Consumer} {r : Option Definition}
    {stack : List Frame}
    (tables : tableType T) (base : baseOk I P) (hm : Matches (P++F) M)
    (st : StackType T P r stack) (expr : ExprType T I C P F e t G)
    (consumer : ConsumerType T I C P G t u r) :
    safe (advance (.running T M I C (.compute e u) stack)) := by
  cases expr with
  | atom atom =>
    obtain ⟨v, N, ran, sv, after⟩ := atomSound base hm atom
    simp only [advance, ran, safe]
    rw [← sv] at consumer
    exact configWellTyped tables base after st (.deliver consumer)
  | @callOwned f args d _ _ gs found sig arguments inputs =>
    refine enterSound (d := d) (gs := gs) (dst' := .value u)
      tables base hm found arguments inputs ?_ ?_
    · simp [doOwnedCall, sig]
    · exact .saveValue base st sig consumer

theorem deliverSound {T : Table} {M : Store} {I : Layout} {C : Scope} {P F : Facts}
    {v : Value} {u : Consumer} {r : Option Definition} {stack : List Frame}
    (tables : tableType T) (base : baseOk I P) (hm : Matches (P++F) M)
    (st : StackType T P r stack) (consumer : ConsumerType T I C P F (shape v) u r) :
    safe (advance (.running T M I C (.deliver v u) stack)) := by
  generalize sv : shape v = t at consumer
  cases consumer with
  | discard kont =>
    exact runWellTyped tables base hm st (.skip) kont
  | place written kont =>
    subst sv
    obtain ⟨N, wrote, after⟩ := write1Sound base hm written
    simp only [advance, wrote, safe]
    exact runWellTyped tables base after st (.skip) kont
  | choose yes no wy wn kont =>
    cases v with
    | int z =>
      simp only [advance]
      split
      · exact runWellTyped tables base hm st no (.forget wn kont)
      · exact runWellTyped tables base hm st yes (.forget wy kont)
    | unit | record => simp [shape, treeMap, intTy] at sv
  | repeatLoop test body weaker_ kont =>
    cases v with
    | int z =>
      simp only [advance]
      split
      · exact runWellTyped tables base hm st (.skip) kont
      · exact runWellTyped tables base hm st body
          (.forget weaker_
            (.next (.loop test body weaker_) kont))
    | unit | record => simp [shape, treeMap, intTy] at sv
  | toCaller sig =>
    cases st with
    | @saveValue _ _ _ _ _ t' _ _ _ base' st' sig' consumer' =>
      simp only [advance, safe]
      have eq : t' = t := by rw [sig] at sig'; exact (Result.owned.inj sig').symm
      rw [eq] at consumer'
      refine configWellTyped tables base' ?_ st' (.deliver (sv ▸ consumer'))
      unfold baseOk at base
      rw [base]
      exact matchesPop hm
    | saveView _ _ sig' =>
      rw [sig] at sig'; cases sig'
  | chooseReturn yes no =>
    cases v with
    | int z =>
      simp only [advance]
      split
      · exact configWellTyped tables base hm st (.finish no)
      · exact configWellTyped tables base hm st (.finish yes)
    | unit | record => simp [shape, treeMap, intTy] at sv

universe u in
theorem getFieldsApp {F : Type → Type u} (a : Tree F) (xs ys : path) :
    getFields (xs++ys) a =
      match getFields xs a with
      | some b => getFields ys b
      | none => none := by
  induction xs generalizing a with
  | nil => simp [getFields]
  | cons f xs ih => cases f <;> cases a <;> simp [getFields, ih]

theorem shapedReadyField {fs : path} {a : Fact} {t : Ty} (isReady : ready a)
    (h : getFields fs (shape a) = some t) :
    ∃ b, getFields fs a = some b ∧ ready b ∧ shape b = t := by
  induction fs generalizing a with
  | nil => simp [getFields] at h; exact ⟨a, by simp [getFields], isReady, h⟩
  | cons f fs ih =>
    cases a with
    | int | unit => cases f <;> simp [shape, treeMap, getFields] at h
    | record l r =>
      cases f
      · exact ih isReady.1 h
      · exact ih isReady.2 h

theorem readySubplace {P : Facts} {p : place} {t u : Ty} {fs : path}
    (h : readyAt P p t) (route : getFields fs t = some u) : readyAt P (subplace p fs) u := by
  obtain ⟨a, at_, isReady, sh⟩ := h
  rw [← sh] at route
  obtain ⟨b, got, readyB, shB⟩ := shapedReadyField isReady route
  refine ⟨b, ?_, readyB, shB⟩
  unfold Pilot.Memory.get at at_ ⊢
  unfold subplace
  cases e : P[p.1]? with
  | none => simp [e] at at_
  | some root =>
    simp [e] at at_
    simp [e, getFieldsApp, at_, got]

theorem returnLiveSound {P : Facts} {M : Store} {C : Scope} {d : Definition}
    {gs : List (Option Grant)} {m : mode} {t : Ty} {o : Origins} {n : Nat} {fs : path}
    (hm : Matches P M) (inputs : inputsOk P C d gs)
    (sel : selector d.parameters m t o n fs) : returnLive M gs n fs t = true := by
  obtain ⟨_, pm, input, source, atN, mode_, _, route⟩ := sel
  obtain ⟨g, via, atG, _, _, isReady⟩ := inputs.2 _ _ _ _ atN mode_
  obtain ⟨v, loaded, sv⟩ := loadShape (readySubplace isReady route) hm
  simp [returnLive, atG, loaded, sv, shapeEqRefl]

theorem finishSound {T : Table} {M : Store} {I : Layout} {C : Scope} {P F : Facts}
    {d : Definition} {z : Tail} {stack : List Frame}
    (tables : tableType T) (base : baseOk I P) (hm : Matches (P++F) M)
    (st : StackType T P (some d) stack) (tail : TailType T I C P F d z) :
    safe (advance (.running T M I C (.finish z) stack)) := by
  cases tail with
  | returnOwned sig expr =>
    exact configWellTyped tables base hm st
      (.compute expr (.toCaller sig))
  | @origin _ _ m t o n fs sig sel =>
    cases st with
    | saveValue _ _ sig' =>
      rw [sig] at sig'; cases sig'
    | saveView base' st' sig' inputs bodies kont =>
      rw [sig] at sig'
      cases sig'
      unfold baseOk at base
      have pre := matchesPop hm
      obtain ⟨D', scoped_, body⟩ := bodies n fs sel
      have live := returnLiveSound pre inputs sel
      simp only [advance, sig, base, live, scoped_, if_true, safe]
      exact runWellTyped tables base' pre st' body (.scope kont)
  | tailIf test yes no =>
    exact configWellTyped tables base hm st
      (.compute test (.chooseReturn yes no))

theorem advanceSound {c : Config} (typed : wellTyped c) : safe (advance c) := by
  cases c with
  | running T M I C c stack =>
    obtain ⟨tables, P, F, r, base, hm, control, st⟩ := typed
    cases control with
    | run stmt kont => exact runSound tables base hm st stmt kont
    | compute expr consumer => exact computeSound tables base hm st expr consumer
    | deliver consumer => exact deliverSound tables base hm st consumer
    | finish tail => exact finishSound tables base hm st tail

theorem progress {c : Config} (typed : wellTyped c) :
    (∃ M, advance c = .done M) ∨ (∃ c', step c c') := by
  have ok := advanceSound typed
  cases e : advance c with
  | done M => exact .inl ⟨M, rfl⟩
  | more c' => exact .inr ⟨c', e⟩
  | wrong => rw [e] at ok; exact False.elim ok

theorem preservation {c c' : Config} (typed : wellTyped c) (edge : step c c') :
    wellTyped c' := by
  have ok := advanceSound typed
  unfold step at edge
  rw [edge] at ok
  exact ok

theorem core1_safety {initial reachable : Config}
    (typed : wellTyped initial) (run : Reaches initial reachable) :
    wellTyped reachable ∧
      ((∃ M, advance reachable = .done M) ∨ (∃ next, step reachable next)) := by
  induction run with
  | refl => exact ⟨typed, progress typed⟩
  | step edge _ ih => exact ih (preservation typed edge)

/- A physical check, independent of how the source named a place. Delegated
   access exempts its own grant and its source chain, never a sibling grant. -/
theorem exclusionsContains {L : List Grant} {i n : Nat} {g : Grant} {via : List Nat}
    {guard : mode × place} (entry : L[i]? = some g) (out : n+i ∉ via)
    (inside : guard ∈ g.footprint) : guard ∈ exclusions L via n := by
  induction L generalizing i n with
  | nil => simp at entry
  | cons h L ih =>
    cases i with
    | zero =>
      simp at entry
      subst h
      have miss : via.any (n == ·) = false := by
        cases found : via.any (n == ·) with
        | false => rfl
        | true =>
          obtain ⟨k, member, same⟩ := List.any_eq_true.mp found
          have eq : n = k := by simpa using same
          exact absurd (eq ▸ member) (by simpa using out)
      simp only [exclusions, miss]
      exact List.mem_append_left _ inside
    | succ i =>
      simp at entry
      apply List.mem_append_right
      apply ih entry
      have shift : n + 1 + i = n + (i + 1) := by omega
      rw [shift]
      exact out

theorem permittedChangeDisjoint {C : Scope} {p q : place} {via : List Nat} {i : Nat}
    {g : Grant} {m : mode} (allowed : permit C .Change p via = true)
    (entry : C.active[i]? = some g) (out : i ∉ via) (inside : (m,q) ∈ g.footprint) :
    overlaps p q = false := by
  have held : (m,q) ∈ exclusions C.active via 0 :=
    exclusionsContains entry (by simpa using out) inside
  unfold permit clear_of at allowed
  have clear := List.all_eq_true.mp allowed _ held
  cases m <;> simpa using clear

theorem authorizedChangeDisjoint {I : Layout} {C : Scope} {a : access} {p q : place}
    {via : List Nat} {i : Nat} {g : Grant} {m : mode}
    (auth : authorize I C .Change a = some (p,via)) (entry : C.active[i]? = some g)
    (out : i ∉ via) (inside : (m,q) ∈ g.footprint) : overlaps p q = false := by
  cases a with
  | Owner p' =>
    simp only [authorize] at auth
    split at auth
    · rename_i ok
      cases auth
      simp only [Bool.and_eq_true] at ok
      exact permittedChangeDisjoint ok.2 entry out inside
    · cases auth
  | Via n fs =>
    simp only [authorize] at auth
    split at auth
    · split at auth
      · rename_i ok
        cases auth
        simp only [Bool.and_eq_true] at ok
        exact permittedChangeDisjoint ok.2 entry out inside
      · cases auth
    · cases auth

theorem movingOwnerDisjoint {I : Layout} {C : Scope} {p q : place} {i : Nat} {g : Grant}
    {m : mode} (ok : ownerMoveOk I C p = true) (entry : C.active[i]? = some g)
    (inside : (m,q) ∈ g.footprint) : overlaps (localPlace I p) q = false := by
  simp only [ownerMoveOk, Bool.and_eq_true] at ok
  exact permittedChangeDisjoint ok.2 entry (by simp) inside

theorem freshPermitted {C : Scope} {n : Nat} {i : intent} {p : place} {via : List Nat}
    (bound : scopeBounded n C) (ge : n ≤ p.1) : permit C i p via = true := by
  have below : ∀ (L : List Grant) (k : Nat) (q' : mode × place),
      (∀ g ∈ L, ∀ guard ∈ g.footprint, guard.2.1 < n) →
      q' ∈ exclusions L via k → q'.2.1 < n := by
    intro L
    induction L with
    | nil => intro k q' _ member; simp [exclusions] at member
    | cons g L ih =>
      intro k q' all member
      simp only [exclusions, List.mem_append] at member
      cases member with
      | inl here =>
        split at here
        · simp at here
        · exact all g (List.mem_cons_self _ _) _ here
      | inr there =>
        exact ih _ _ (fun g' h => all g' (List.mem_cons_of_mem _ h)) there
  unfold permit clear_of
  apply List.all_eq_true.mpr
  intro ⟨m, q⟩ member
  have lt := below _ _ _ bound member
  have ne : (p.1 == q.1) = false := by
    simp only [beq_eq_false_iff_ne]
    simp only at lt
    omega
  cases i <;> cases m <;> simp [overlaps, ne]

end Core1
