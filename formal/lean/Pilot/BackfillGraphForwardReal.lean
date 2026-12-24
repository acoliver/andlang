import Pilot.BackfillGraphForward

set_option autoImplicit false

namespace Core0.GraphForward
open Pilot.Memory Pilot.Ownership GraphCall GraphCheck
open Core1 (Grant Layout Passing Formals loanMode subplace lookupGrant localPlace lendGrant readyAt install)
open Core2 (Scope Definition Argument calleeLayout calleeScope inputsOk authorize reserve)

-- The source uses Core2 scopes. Only the granted component determines the
-- place and ancestry; authorization below still checks pending loans.
def rplace (I : Layout) (C : Scope) := resolvePlace I C.granted
def rvia (C : Scope) := resolveVia C.granted
def rgrant (I : Layout) (C : Scope) := realGrant I C.granted
def realG (I : Layout) (C : Scope) := realGrants I C.granted
def realL (I : Layout) (C : Scope) := realLoans I C.granted
def valid (d : Definition) (x : mode × Source) := validSource d x.1 x.2

theorem pathOverlapSym (xs ys : path) : path_overlap xs ys = path_overlap ys xs := by
  induction xs generalizing ys with
  | nil => cases ys with
    | nil => rfl
    | cons b ys => cases b <;> rfl
  | cons a xs ih =>
    cases ys with
    | nil => cases a <;> rfl
    | cons b ys => cases a <;> cases b <;> first | rfl | exact ih ys

theorem overlapsSym (p q : place) : overlaps p q = overlaps q p := by
  rw [overlaps, overlaps, pathOverlapSym]
  by_cases h : p.1 = q.1
  · simp [h]
  rw [(beq_eq_false_iff_ne _ _).mpr h, (beq_eq_false_iff_ne _ _).mpr (Ne.symm h)]

theorem compatValue (m : mode) (p : place) (m' : mode) (q : place) :
    compat (m,p) (m',q) = (match m, m' with
      | .Shared, .Shared => true
      | _, _ => !(overlaps p q)) := by
  cases m <;> cases m' <;> simp [compat, clear_of, borrow_intent]

theorem compatSym (x y : mode × place) : compat x y = compat y x := by
  obtain ⟨m,p⟩ := x
  obtain ⟨n,q⟩ := y
  rw [compatValue, compatValue, overlapsSym]
  cases m <;> cases n <;> rfl

theorem reserveCompat (I : Layout) (C : Scope) (first : Bool) (seen : loans) (ps : Formals)
    (args : List Argument) (L : loans) (gs : List (Option Grant))
    (plan : reserve I C first seen ps args = some (L,gs)) :
    ∀ (i j : Nat) a b, i < j → gs[i]? = some (some a) → gs[j]? = some (some b) → grantCompat b a = true := by
  induction ps generalizing first seen args L gs with
  | nil =>
    cases args <;> simp [reserve] at plan
    obtain ⟨rfl,rfl⟩ := plan
    simp
  | cons pt ps ih =>
    obtain ⟨pm,t⟩ := pt
    cases args with
    | nil => contradiction
    | cons a args =>
      cases lm : loanMode pm <;> cases a <;> simp only [reserve, lm] at plan <;> try contradiction
      case some.lend m acc =>
        split at plan <;> try contradiction
        rename_i p via _auth
        split at plan <;> try contradiction
        split at plan <;> try contradiction
        rename_i locks rest recPlan
        simp only [Option.some.injEq, Prod.mk.injEq] at plan
        obtain ⟨rfl,rfl⟩ := plan
        intro i j x y lt gx gy
        cases j with
        | zero => omega
        | succ j =>
          rw [List.getElem?_cons_succ] at gy
          cases i with
          | zero =>
            simp only [List.getElem?_cons_zero, Option.some.injEq] at gx
            subst x
            have clear := (Core2.reserveFootprints recPlan y (List.mem_iff_getElem?.mpr ⟨j,gy⟩)).1
            rw [clear_of, List.all_cons, Bool.and_eq_true] at clear
            exact List.all_eq_true.mpr fun z hz => by
              rw [List.mem_singleton] at hz
              subst z
              exact clear.1
          | succ i =>
            rw [List.getElem?_cons_succ] at gx
            exact ih false _ args locks rest recPlan i j x y (by omega) gx gy
      all_goals
        split at plan <;> try contradiction
        rename_i locks rest recPlan
        simp only [Option.some.injEq, Prod.mk.injEq] at plan
        obtain ⟨rfl,rfl⟩ := plan
        intro i j x y lt gx gy
        cases i <;> cases j <;> simp at gx gy
        rename_i i j
        exact ih false seen args locks rest recPlan i j x y (Nat.lt_of_succ_lt_succ lt) gx gy

theorem reserveDisjoint (I : Layout) (C : Scope) (first : Bool) (seen : loans) (ps : Formals)
    (args : List Argument) (L : loans) (gs : List (Option Grant))
    (plan : reserve I C first seen ps args = some (L,gs)) : disjointGrants gs := by
  intro i j a b ne ga gb
  by_cases lt : i < j
  · change compat (a.grantMode,a.target) (b.grantMode,b.target) = true
    rw [compatSym]
    exact reserveCompat _ _ _ _ _ _ _ _ plan i j a b lt ga gb
  exact reserveCompat _ _ _ _ _ _ _ _ plan j i b a (by omega) gb ga

theorem lookupInstalled (C : Scope) (gs : List (Option Grant)) (n : Nat) (g : Grant)
    (gn : gs[n]? = some (some g)) : lookupGrant (calleeScope C gs).granted n =
      some (C.granted.active.length + (somes (gs.take n)).length,g) := by
  let A := C.granted.active
  obtain ⟨name,live⟩ := installName A.length gs n g gn
  have names : (calleeScope C gs).granted.names[n]? = some (some (A.length + (somes (gs.take n)).length)) := name
  have active : (calleeScope C gs).granted.active = A ++ somes gs :=
    congrArg (A ++ ·) (installLive A.length gs)
  simp only [lookupGrant, names, active]
  rw [List.getElem?_append_right (Nat.le_add_right _ _), Nat.add_sub_cancel_left, live]
  rfl

theorem paramGrant (P : Facts) (c : Scope) (d : Definition) (gs : List (Option Grant))
    (n : Nat) (pm : Passing) (t : Ty) (m : mode) (inputs : inputsOk P c d gs)
    (formal : d.parameters[n]? = some (pm,t)) (lm : loanMode pm = some m) :
    ∃ g, gs[n]? = some (some g) ∧ g.grantMode = m ∧
      lookupGrant (calleeScope c gs).granted n = some (c.granted.active.length + (somes (gs.take n)).length,g) ∧
      authorize (calleeLayout P.length d) (calleeScope c gs) (borrow_intent m) (.Via n []) =
        some (g.target,(c.granted.active.length + (somes (gs.take n)).length) :: g.ancestors) ∧
      readyAt P g.target t := by
  obtain ⟨g,via,gn,gm,auth,rd⟩ := inputs.2.2 n pm t m formal lm
  have look := lookupInstalled c gs n g gn
  refine ⟨g,gn,gm,look,?_,rd⟩
  have raw := (Core2.authorizeParts auth).1
  simp only [Core1.authorize, look, subplaceNil] at raw
  split at raw <;> try contradiction
  rw [auth, ← raw]

theorem noOverlapSub (p q : place) (fs fs' : path) (no : overlaps p q = false) :
    overlaps (subplace p fs) (subplace q fs') = false := by
  cases h : overlaps (subplace p fs) (subplace q fs') with
  | false => rfl
  | true =>
    have left := Core2.overlapSubplace h
    rw [overlapsSym] at left
    have both := Core2.overlapSubplace left
    rw [overlapsSym,no] at both
    contradiction

theorem pathOverlapApp (xs a b : path) : path_overlap (xs ++ a) (xs ++ b) = path_overlap a b := by
  induction xs with
  | nil => rfl
  | cons x xs ih => cases x <;> exact ih

theorem overlapsSub (t : place) (fs fs' : path) :
    overlaps (subplace t fs) (subplace t fs') = overlaps (0,fs) (0,fs') := by
  simp [overlaps,subplace,pathOverlapApp]

theorem overlapsApart (p q : place) (ne : p.1 ≠ q.1) : overlaps p q = false := by
  rw [overlaps, (beq_eq_false_iff_ne _ _).mpr ne]; rfl

theorem validPar (d : Definition) (m : mode) (n : Nat) (fs : path)
    (v : valid d (m,.param n fs) = true) : ∃ pn tn mn, d.parameters[n]? = some (pn,tn) ∧
      loanMode pn = some mn ∧ may_use (borrow_intent m) mn = true := by
  simp only [valid, validSource] at v
  split at v <;> try contradiction
  rename_i pn tn formal
  split at v <;> try contradiction
  rename_i mn lm
  exact ⟨pn,tn,mn,formal,lm,v⟩

theorem getBound (G : Facts) (q : place) (a : Fact) (got : get G q = some a) : q.1 < G.length := by
  apply Nat.lt_of_not_ge
  intro ge
  rw [Pilot.Memory.get, List.getElem?_eq_none ge] at got
  contradiction

section Real
variable (P : Facts) (c : Scope) (d : Definition) (gs : List (Option Grant))
local notation "IL" => calleeLayout P.length d
local notation "CS" => calleeScope c gs

theorem parPlace (inputs : inputsOk P c d gs) (m : mode) (n : Nat) (fs : path)
    (v : valid d (m,.param n fs) = true) :
    ∃ g, gs[n]? = some (some g) ∧ rplace IL CS (.param n fs) = subplace g.target fs ∧
      rvia CS (.param n fs) = (c.granted.active.length + (somes (gs.take n)).length) :: g.ancestors ∧
      g.target.1 < P.length ∧ may_use (borrow_intent m) g.grantMode = true ∧
      authorize IL CS (borrow_intent m) (.Via n fs) = some (subplace g.target fs, rvia CS (.param n fs)) := by
  obtain ⟨pn,tn,mn,formal,lm,use⟩ := validPar _ _ _ _ v
  obtain ⟨g,gn,gm,look,auth,a,got,_⟩ := paramGrant P c d gs n pn tn mn inputs formal lm
  simp only [rplace,resolvePlace,rvia,resolveVia,look]
  refine ⟨g,gn,rfl,rfl,getBound P _ a got,gm.symm ▸ use,?_⟩
  have field := Core2.authorizedViaField fs auth
  cases m <;> cases mn <;> first | exact field | contradiction | exact readFromChange _ _ _ _ field

theorem localPlaceBound (q : place) : P.length ≤ (rplace IL CS (.loc q)).1 := Nat.le_add_right _ _

theorem compatReal (inputs : inputsOk P c d gs) (dis : disjointGrants gs) (x y : mode × Source)
    (vx : valid d x = true) (vy : valid d y = true) (ok : compatSource x y = true) :
    compat (x.1,rplace IL CS x.2) (y.1,rplace IL CS y.2) = true := by
  obtain ⟨m,x⟩ := x
  obtain ⟨m',y⟩ := y
  cases x <;> cases y
  case loc.loc q q' =>
    exact (clearShift IL (borrow_intent m) q [(m',q')]).trans ok
  case loc.param q n fs =>
    obtain ⟨g,_,pl,_,lt,_⟩ := parPlace P c d gs inputs m' n fs vy
    have ne : (rplace IL CS (.loc q)).1 ≠ (subplace g.target fs).1 :=
      Nat.ne_of_gt (Nat.lt_of_lt_of_le lt (localPlaceBound P c d gs q))
    dsimp only
    rw [pl, compatValue, overlapsApart _ _ ne]
    cases m <;> cases m' <;> rfl
  case param.loc n fs q =>
    obtain ⟨g,_,pl,_,lt,_⟩ := parPlace P c d gs inputs m n fs vx
    have ne : (subplace g.target fs).1 ≠ (rplace IL CS (.loc q)).1 :=
      Nat.ne_of_lt (Nat.lt_of_lt_of_le lt (localPlaceBound P c d gs q))
    dsimp only
    rw [pl, compatValue, overlapsApart _ _ ne]
    cases m <;> cases m' <;> rfl
  case param.param n fs k ts =>
    obtain ⟨g,gn,pl,_,_,ux,_⟩ := parPlace P c d gs inputs m n fs vx
    obtain ⟨h,hk,pr,_,_,uy,_⟩ := parPlace P c d gs inputs m' k ts vy
    dsimp only
    rw [pl,pr,compatValue]
    by_cases eq : n = k
    · subst k
      rw [gn] at hk
      cases Option.some.inj (Option.some.inj hk)
      rw [overlapsSub, ← compatValue]
      simpa [compatSource,compat] using ok
    have gc : compat (g.grantMode,g.target) (h.grantMode,h.target) = true := dis n k g h eq gn hk
    rw [compatValue] at gc
    cases m <;> cases m' <;> try rfl
    all_goals
      cases eg : g.grantMode <;> cases eh : h.grantMode <;>
        simp [eg,eh,may_use,borrow_intent] at ux uy gc ⊢ <;> exact noOverlapSub _ _ _ _ gc
end Real
end Core0.GraphForward
