import Pilot.BackfillCore2Typing
import Pilot.BackfillCore1Soundness

/- `formal/theories/Core2Soundness.v`. -/

set_option autoImplicit false

namespace Core2
open Pilot.Ownership Pilot.Memory
open Core0 (Expr Facts forgets intTy Matches present)
open Core1 (Passing Formals Grant Layout loanMode lendGrant returnLive readyAt paramFact
  selector subplace)

theorem authorizeParts {I : Layout} {C : Scope} {i : intent} {a : access} {p : place}
    {via : List Nat} (h : authorize I C i a = some (p,via)) :
    Core1.authorize I C.granted i a = some (p,via) ∧ clear_of i p C.pending = true := by
  unfold authorize at h
  split at h
  · rename_i raw
    split at h
    · rename_i clear
      cases h
      exact ⟨raw, clear⟩
    · cases h
  · cases h

theorem guardedAtomSound {I : Layout} {C : Scope} {P F G : Facts} {e : Expr} {t : Ty}
    {M : Store} (base : baseOk I P) (hm : Matches (P++F) M)
    (typed : atomType I C P F e t G) :
    ∃ v N, atomEval I C M e = some (v,N) ∧ shape v = t ∧ Matches (P++G) N := by
  obtain ⟨guard_, atom⟩ := typed
  obtain ⟨v, N, ran, sv, after⟩ := Core1.atomSound base hm atom
  exact ⟨v, N, by simp only [atomEval, guard_, if_true, ran], sv, after⟩

theorem guardedWriteSound {I : Layout} {C : Scope} {P F G : Facts} {a : access} {v : Value}
    {M : Store} (base : baseOk I P) (hm : Matches (P++F) M)
    (typed : writeType I C P F a (shape v) G) :
    ∃ N, assignValue I C M a v = some N ∧ Matches (P++G) N := by
  obtain ⟨⟨p, via, auth⟩, written⟩ := typed
  have raw := (authorizeParts auth).1
  obtain ⟨N, stepped, after⟩ := Core1.write1Sound base hm written
  unfold Core1.assignValue at stepped
  rw [raw] at stepped
  exact ⟨N, by unfold assignValue; rw [auth]; exact stepped, after⟩

theorem liveSelectorSound {P : Facts} {M : Store} {C : Scope} {d : Definition}
    {gs : List (Option Grant)} {n : Nat} {pm : Passing} {input : Ty} {m : mode} {fs : path}
    {t : Ty} (hm : Matches P M) (inputs : inputsOk P C d gs)
    (atN : d.parameters[n]? = some (pm,input)) (mode_ : loanMode pm = some m)
    (route : getFields fs input = some t) : returnLive M gs n fs t = true := by
  obtain ⟨g, via, atG, _, _, isReady⟩ := inputs.2.2 _ _ _ _ atN mode_
  obtain ⟨v, loaded, sv⟩ := Core1.loadShape (Core1.readySubplace isReady route) hm
  simp [returnLive, atG, loaded, sv, shapeEqRefl]

theorem liveInputsSound {P : Facts} {M : Store} {C : Scope} {d : Definition}
    {gs : List (Option Grant)} (hm : Matches P M) (inputs : inputsOk P C d gs) :
    liveInputs M gs d.parameters 0 = true := by
  have all : ∀ n pm t m, d.parameters[n]? = some (pm,t) → loanMode pm = some m →
      returnLive M gs n [] t = true := fun _ _ _ _ atN mode_ =>
    liveSelectorSound hm inputs atN mode_ (by simp [getFields])
  -- The counter carried by `liveInputs` is the absolute formal index.
  have rest : ∀ (ps : Formals) (n : Nat),
      (∀ k pm t m, ps[k]? = some (pm,t) → loanMode pm = some m →
        returnLive M gs (n+k) [] t = true) → liveInputs M gs ps n = true := by
    intro ps
    induction ps with
    | nil => intro n _; rfl
    | cons head ps ih =>
      obtain ⟨pm,t⟩ := head
      intro n check
      simp only [liveInputs, Bool.and_eq_true]
      constructor
      · cases e : loanMode pm with
        | none => rfl
        | some m => exact check 0 pm t m (by simp) e
      · apply ih
        intro k p u m atK mode_
        have shift : n + 1 + k = n + (k+1) := by omega
        rw [shift]
        exact check (k+1) p u m (by simpa using atK) mode_
  exact rest _ _ (fun k pm t m atK mode_ => by simpa using all k pm t m atK mode_)

theorem assembleOne {d : Definition} {slots : Store} {pm : Passing} {t : Ty} {ps : Formals}
    {c : Tree Option} (h : assembled d slots ((pm,t) :: ps))
    (cell : TreeRel (F := fun _ => Bool) present (paramFact (pm,t)) c) :
    assembled d (slots ++ [c]) ps := by
  obtain ⟨done, sig, cells⟩ := h
  refine ⟨done ++ [(pm,t)], by simp [sig], ?_⟩
  rw [List.map_append]
  exact Core1.relatedApp cells (.cons cell .nil)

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

theorem beginCallSound {T : Table} {M : Store} {I : Layout} {C : Scope} {f : Nat}
    {args : List Argument} {dst : Request} {stack : List Frame} {P F G : Facts}
    {d : Definition} {L : loans} {gs : List (Option Grant)} {r : Option Definition}
    (tables : tableType T) (base : baseOk I P) (hm : Matches (P++F) M)
    (st : StackType T P r stack) (found : T[f]? = some d)
    (plan : CallPlan I C P F d args L gs)
    (arguments : ArgumentsType T I (protect C L) P F d.parameters args G)
    (inputs : inputsOk (P++G) C d gs) (dest : RequestType T I P C G d gs dst r) :
    safe (beginCall T M I C f args dst stack) := by
  cases plan with
  | reserved plan initial =>
    simp only [beginCall, found, plan, liveInputsSound hm initial, if_true, safe]
    exact configWellTyped tables base hm st
      (.activate (List.getElem?_mem found) ⟨[], rfl, .nil⟩ arguments inputs dest)

theorem activateSound {T : Table} {M : Store} {I : Layout} {C : Scope} {d : Definition}
    {slots : Store} {gs : List (Option Grant)} {dst : Request} {stack : List Frame}
    {P F : Facts} {r : Option Definition}
    (tables : tableType T) (base : baseOk I P) (hm : Matches (P++F) M)
    (st : StackType T P r stack) (inTable : d ∈ T) (collected : assembled d slots [])
    (inputs : inputsOk (P++F) C d gs) (dest : RequestType T I P C F d gs dst r) :
    safe (activate T M I C d slots gs dst stack) := by
  obtain ⟨done, sig, cells⟩ := collected
  rw [List.append_nil] at sig
  rw [← sig] at cells
  obtain ⟨_, check⟩ := tables d inTable
  obtain ⟨H, body, tail⟩ := check _ _ _ inputs
  have enter : ∀ dst', callDestination d gs dst = some dst' →
      StackType T (P++F) (some d) (⟨I, C, dst'⟩ :: stack) →
      safe (activate T M I C d slots gs dst stack) := by
    intro dst' chosen saved
    simp only [activate, liveInputsSound hm inputs, if_true, chosen, safe]
    rw [← Core1.matchesLength hm]
    refine runWellTyped tables rfl ?_ saved body (.body tail)
    rw [List.append_assoc M]
    exact Core1.relatedApp hm (Core1.relatedApp cells (Core1.emptyLocalsMatch _))
  cases dest with
  | ownedDestination owned consumer =>
    exact enter _ (by simp [callDestination, owned]) (.saveValue base st owned consumer)
  | viewDestination viewed bodies kont =>
    exact enter _ (by simp [callDestination, viewed]) (.saveView base st viewed inputs bodies kont)

theorem argumentsSound {T : Table} {M : Store} {I : Layout} {C : Scope} {P F : Facts}
    {d : Definition} {ps : Formals} {args : List Argument} {slots : Store}
    {gs : List (Option Grant)} {outer : Scope} {dst : Request} {G : Facts}
    {r : Option Definition} {stack : List Frame}
    (tables : tableType T) (base : baseOk I P) (hm : Matches (P++F) M)
    (st : StackType T P r stack) (inTable : d ∈ T) (collected : assembled d slots ps)
    (typed : ArgumentsType T I C P F ps args G) (inputs : inputsOk (P++G) outer d gs)
    (dest : RequestType T I P outer G d gs dst r) :
    safe (advance (.running T M I C (.arguments d ps args slots gs outer dst) stack)) := by
  cases typed with
  | nil =>
    simp only [advance]
    exact activateSound tables base hm st inTable collected inputs dest
  | @lend _ _ _ pm t a m ps args _ mode_ rest =>
    cases pm <;> simp [loanMode] at mode_ <;> simp only [advance, safe] <;>
      exact configWellTyped tables base hm st
        (.activate inTable (assembleOne collected (Core0.blank t)) rest inputs dest)
  | takeExpr owned evaluated rest =>
    simp only [advance, owned, safe]
    exact configWellTyped tables base hm st
      (.compute evaluated (.takeResult inTable collected rest inputs dest))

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
    exact ih (Core0.weaken (Core1.forgetsPrefix P weaker_) hm) st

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
  | @refCall _ _ _ f args s d m t o G' L gs _ found sig plan arguments inputs isPresent bodies =>
    have bodies' := (Core1.refCallPremise (selector d.parameters m t o)
      (fun n fs => returnScope C gs d.parameters m o n fs)
      (fun D => StmtType T I D P G' s G)).mpr ⟨isPresent, bodies⟩
    simp only [advance]
    exact beginCallSound tables base hm st found plan arguments inputs
      (.viewDestination sig bodies' kont)

theorem computeSound {T : Table} {M : Store} {I : Layout} {C : Scope} {P F : Facts}
    {e : Expression} {t : Ty} {G : Facts} {u : Consumer} {r : Option Definition}
    {stack : List Frame}
    (tables : tableType T) (base : baseOk I P) (hm : Matches (P++F) M)
    (st : StackType T P r stack) (expr : ExprType T I C P F e t G)
    (consumer : ConsumerType T I P C G t u r) :
    safe (advance (.running T M I C (.compute e u) stack)) := by
  cases expr with
  | atom atom =>
    obtain ⟨v, N, ran, sv, after⟩ := guardedAtomSound base hm atom
    simp only [advance, ran, safe]
    rw [← sv] at consumer
    exact configWellTyped tables base after st (.deliver consumer)
  | callOwned found sig plan arguments inputs =>
    simp only [advance]
    exact beginCallSound tables base hm st found plan arguments inputs
      (.ownedDestination sig consumer)

theorem deliverSound {T : Table} {M : Store} {I : Layout} {C : Scope} {P F : Facts}
    {v : Value} {u : Consumer} {r : Option Definition} {stack : List Frame}
    (tables : tableType T) (base : baseOk I P) (hm : Matches (P++F) M)
    (st : StackType T P r stack) (consumer : ConsumerType T I P C F (shape v) u r) :
    safe (advance (.running T M I C (.deliver v u) stack)) := by
  generalize sv : shape v = t at consumer
  cases consumer with
  | discard kont =>
    exact runWellTyped tables base hm st (.skip) kont
  | place written kont =>
    subst sv
    obtain ⟨N, wrote, after⟩ := guardedWriteSound base hm written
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
      have eq : t' = t := by rw [sig] at sig'; exact (Core1.Result.owned.inj sig').symm
      rw [eq] at consumer'
      refine configWellTyped tables base' ?_ st' (.deliver (sv ▸ consumer'))
      unfold baseOk Core1.baseOk at base
      rw [base]
      exact Core1.matchesPop hm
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
  | takeResult inTable collected arguments inputs dest =>
    subst sv
    simp only [advance, safe]
    exact configWellTyped tables base hm st
      (.activate inTable (assembleOne collected (Core0.filled v)) arguments inputs dest)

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
      unfold baseOk Core1.baseOk at base
      have pre := Core1.matchesPop hm
      obtain ⟨D', scoped_, body⟩ := bodies n fs sel
      obtain ⟨_, pm, input, source, atN, mode_, _, route⟩ := sel
      have live := liveSelectorSound pre inputs atN mode_ route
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
    | activate inTable collected arguments inputs dest =>
      exact argumentsSound tables base hm st inTable collected arguments inputs dest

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

theorem core2_safety {initial reachable : Config}
    (typed : wellTyped initial) (run : Reaches initial reachable) :
    wellTyped reachable ∧
      ((∃ M, advance reachable = .done M) ∨ (∃ next, step reachable next)) := by
  induction run with
  | refl => exact ⟨typed, progress typed⟩
  | step edge _ ih => exact ih (preservation typed edge)

/- The mask check never consults a delegation chain. In particular, both a
   write and the acquisition of an exclusive grant use `Change`. -/
theorem pendingChangeDisjoint {i : intent} {p : place} {L : loans} {m : mode} {q : place}
    (which : i = .Change ∨ m = .Exclusive) (clear : clear_of i p L = true)
    (inMask : (m,q) ∈ L) : overlaps p q = false := by
  unfold clear_of at clear
  have one := List.all_eq_true.mp clear _ inMask
  cases i <;> cases m <;> first | simpa using one | simp at which

theorem authorizedPendingDisjoint {I : Layout} {C : Scope} {i : intent} {a : access}
    {p : place} {via : List Nat} {m : mode} {q : place}
    (which : i = .Change ∨ m = .Exclusive) (auth : authorize I C i a = some (p,via))
    (inMask : (m,q) ∈ C.pending) : overlaps p q = false :=
  pendingChangeDisjoint which (authorizeParts auth).2 inMask

theorem movingPendingDisjoint {I : Layout} {C : Scope} {p : place} {t : Ty} {P F G : Facts}
    {m : mode} {q : place} (typed : atomType I C P F (.move p) t G)
    (inMask : (m,q) ∈ C.pending) : overlaps (Core1.localPlace I p) q = false :=
  pendingChangeDisjoint (.inl rfl) typed.1 inMask

/- Every planned lend both honors the prior activation modes and leaves a
   protection for its physical target, even when named via an older grant. -/
theorem reserveFootprints {I : Layout} {C : Scope} {first : Bool} {seen : loans}
    {ps : Formals} {args : List Argument} {L : loans} {gs : List (Option Grant)}
    (plan : reserve I C first seen ps args = some (L,gs)) :
    ∀ g, some g ∈ gs →
      clear_of (borrow_intent g.grantMode) g.target seen = true ∧
      ((g.grantMode,g.target) ∈ L ∨ (.Shared,g.target) ∈ L) := by
  induction ps generalizing first seen args L gs with
  | nil =>
    cases args with
    | nil =>
      simp [reserve] at plan
      obtain ⟨rfl, rfl⟩ := plan
      intro g entry; cases entry
    | cons a args => simp [reserve] at plan
  | cons head ps ih =>
    obtain ⟨pm,t⟩ := head
    cases args with
    | nil => simp [reserve] at plan
    | cons a args =>
      cases mode_ : loanMode pm with
      | some m =>
        cases a with
        | takeMove | takeLiteral | takeExpr => simp [reserve, mode_] at plan
        | lend a =>
          simp only [reserve, mode_] at plan
          cases auth : authorize I C (borrow_intent m) a with
          | none => simp [auth] at plan
          | some found =>
            obtain ⟨p,via⟩ := found
            cases clear : clear_of (borrow_intent m) p seen with
            | false => simp [auth, clear] at plan
            | true =>
              cases rest : reserve I C false ((m,p) :: seen) ps args with
              | none => simp [auth, clear, rest] at plan
              | some out =>
                obtain ⟨Ls,Gs⟩ := out
                simp [auth, clear, rest] at plan
                obtain ⟨rfl, rfl⟩ := plan
                intro g entry
                cases List.mem_cons.mp entry with
                | inl same =>
                  cases same
                  refine ⟨clear, ?_⟩
                  cases first
                  · exact .inl (List.mem_cons_self _ _)
                  · exact .inr (List.mem_cons_self _ _)
                | inr later =>
                  obtain ⟨both, locks⟩ := ih rest g later
                  constructor
                  · simp only [clear_of, List.all_cons, Bool.and_eq_true] at both ⊢
                    exact both.2
                  · cases locks with
                    | inl h => exact .inl (List.mem_cons_of_mem _ h)
                    | inr h => exact .inr (List.mem_cons_of_mem _ h)
      | none =>
        have skip : ∀ out, reserve I C false seen ps args = out →
            (match out with
              | some (Ls,Gs) => some (Ls, none :: Gs)
              | none => none) = some (L,gs) →
            ∀ g, some g ∈ gs →
              clear_of (borrow_intent g.grantMode) g.target seen = true ∧
              ((g.grantMode,g.target) ∈ L ∨ (.Shared,g.target) ∈ L) := by
          intro out rest eq g entry
          cases out with
          | none => cases eq
          | some out =>
            obtain ⟨Ls,Gs⟩ := out
            cases eq
            cases List.mem_cons.mp entry with
            | inl bad => cases bad
            | inr later => exact ih rest g later
        cases a with
        | lend a => simp [reserve, mode_] at plan
        | takeMove | takeLiteral | takeExpr =>
          simp only [reserve, mode_] at plan
          exact skip _ rfl plan

theorem reserveReceiver {I : Layout} {C : Scope} {t : Ty} {a : access} {ps : Formals}
    {args : List Argument} {L : loans} {gs : List (Option Grant)}
    (plan : reserve I C true [] ((.byMut,t) :: ps) (.lend a :: args) = some (L,gs)) :
    ∃ p via later rest,
      authorize I C .Change a = some (p,via) ∧
      L = (.Shared,p) :: later ∧ gs = some (lendGrant .Exclusive p via) :: rest ∧
      reserve I C false [(.Exclusive,p)] ps args = some (later,rest) ∧
      (∀ g, some g ∈ rest → overlaps g.target p = false) := by
  simp only [reserve, loanMode, borrow_intent] at plan
  cases auth : authorize I C .Change a with
  | none => simp [auth] at plan
  | some found =>
    obtain ⟨p,via⟩ := found
    cases rest : reserve I C false [(.Exclusive,p)] ps args with
    | none => simp [auth, rest, clear_of] at plan
    | some out =>
      obtain ⟨later,others⟩ := out
      simp [auth, rest, clear_of, pendingMode] at plan
      obtain ⟨rfl, rfl⟩ := plan
      refine ⟨p, via, later, others, rfl, rfl, rfl, rest, ?_⟩
      intro g entry
      have clear := (reserveFootprints rest g entry).1
      exact pendingChangeDisjoint (.inr rfl) clear (List.mem_singleton.mpr rfl)

theorem overlapSubplace {p q : place} {fs : path}
    (h : overlaps (subplace p fs) q = true) : overlaps p q = true := by
  obtain ⟨n,xs⟩ := p
  obtain ⟨k,ys⟩ := q
  simp only [overlaps, subplace, Bool.and_eq_true] at h ⊢
  refine ⟨h.1, ?_⟩
  have along := h.2
  clear h
  induction xs generalizing ys with
  | nil => simp [path_overlap]
  | cons x xs ih =>
    cases ys with
    | nil => simp [path_overlap]
    | cons y ys =>
      cases x <;> cases y <;> simp [path_overlap] at along ⊢ <;> exact ih _ along

theorem clearSubplace {i : intent} {p : place} {L : loans} (fs : path)
    (clear : clear_of i p L = true) : clear_of i (subplace p fs) L = true := by
  unfold clear_of at clear ⊢
  apply List.all_eq_true.mpr
  intro ⟨m, q⟩ member
  have before := List.all_eq_true.mp clear _ member
  have disjoint : overlaps p q = false → overlaps (subplace p fs) q = false := by
    intro off
    cases on : overlaps (subplace p fs) q with
    | false => rfl
    | true => rw [overlapSubplace on] at off; cases off
  cases i <;> cases m <;> first | rfl | (simp at before ⊢; exact disjoint before)

theorem authorizedViaField {I : Layout} {C : Scope} {i : intent} {n : Nat} {p : place}
    {via : List Nat} (fs : path) (auth : authorize I C i (.Via n []) = some (p,via)) :
    authorize I C i (.Via n fs) = some (subplace p fs, via) := by
  obtain ⟨raw, guard_⟩ := authorizeParts auth
  simp only [Core1.authorize] at raw
  cases name : Core1.lookupGrant C.granted n with
  | none => simp [name] at raw
  | some found =>
    obtain ⟨k,g⟩ := found
    have root : subplace g.target [] = g.target := by simp [subplace]
    simp only [name, root] at raw
    split at raw
    · rename_i permitted
      cases raw
      rw [Bool.and_eq_true] at permitted
      obtain ⟨use_, clear⟩ := permitted
      have field : Core1.permit C.granted i (subplace g.target fs) (k :: g.ancestors) = true :=
        clearSubplace fs clear
      unfold authorize
      simp only [Core1.authorize, name, use_, field, Bool.and_self, if_true,
        clearSubplace fs guard_]
    · cases raw

theorem readyAtAppend {P : Facts} (F : Facts) {p : place} {t : Ty}
    (h : readyAt P p t) : readyAt (P++F) p t := by
  obtain ⟨a, at_, isReady, sh⟩ := h
  refine ⟨a, ?_, isReady, sh⟩
  unfold Pilot.Memory.get at at_ ⊢
  cases e : P[p.1]? with
  | none => simp [e] at at_
  | some root =>
    have same : (P++F)[p.1]? = some root := by
      obtain ⟨lt, _⟩ := List.getElem?_eq_some.mp e
      rw [List.getElem?_append lt]; exact e
    rw [same]
    rw [e] at at_
    exact at_

theorem freshPending {L : loans} {bound : Nat} (i : intent) {p : place}
    (below : ∀ guard ∈ L, guard.2.1 < bound) (fresh : bound ≤ p.1) :
    clear_of i p L = true := by
  unfold clear_of
  apply List.all_eq_true.mpr
  intro ⟨m, q⟩ entry
  have lt := below _ entry
  have ne : (p.1 == q.1) = false := by
    simp only [beq_eq_false_iff_ne]
    simp only at lt
    omega
  cases i <;> cases m <;> simp [overlaps, ne]

end Core2
