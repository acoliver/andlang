import Pilot.BackfillGraphLoopCompute

set_option autoImplicit false

namespace Core0.GraphLoop
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphForward GraphScope GraphRegion GraphView GraphJobs GraphNested
open Core1 (Grant paramFact)
open Core2 (Argument Definition Scope inputsOk)
open Modular

variable (g : Program) (d0 : Definition) (rows : List GraphJobs.Row7)
  (P : Facts) (c : Scope) (gs0 : List (Option Grant)) (stack : List Saved)
  (give : Kont) (post : Spec) (exit : Pred)

local notation "I" => I5 d0 P
local notation "C" => C5 c gs0
local notation "FR" => GraphJobs.frame7 d0 P c gs0

theorem obGather (inputs : inputsOk P c d0 gs0) (dis : disjointGrants gs0)
    (ls : List GraphJobs.LJ) (Ss : Layers) (k : Sink) (K : Kont) (d : Definition)
    (pc : Nat) (tr : Ty) (L : List (mode × Source)) (gs : List (Option Plan))
    (done ps : Core1.Formals) (args : List Argument) (slots : Store) (G : Facts) :
    wfl d0 (ls.map Prod.fst) → Frame7.ctx7 g d0 rows P c gs0 give ls Ss k K → VS d0 Ss →
    (d,pc) ∈ g.functions → d.returns = .owned tr → done ++ ps = d.parameters →
    Matches (done.map paramFact) slots → (∀ y ∈ L, valid d0 y = true) →
    disjointGrants (realG3 I C gs) → (∀ x, some x ∈ gs → entryOk d0 (ls.map Prod.fst) x) →
    args5 (eval5 g d0 (ls.map Prod.fst) (L :: Ss)) d0 (ls.map Prod.fst) (L :: Ss)
      ps args G (finK5 d0 (ls.map Prod.fst) Ss d gs tr K) = true →
    Modular.obligation g disj post exit (Frame7.inv7 g d0 rows P c gs0 stack give)
      (decode g ⟨FR ls (L :: Ss), stack,
        .gather d pc ps args slots (realG3 I C gs) (cur I C (ls.map Prod.fst) Ss) k⟩) (P ++ G) := by
  intro w ctx vs mem ret completed rel lv dg ent gat
  unfold obligation
  simp only [decode]
  cases ps with
  | nil =>
    cases args <;> try contradiction
    change (ready5 d0 (ls.map Prod.fst) Ss d gs G && K tr G) = true at gat
    rw [Bool.and_eq_true] at gat
    rw [List.append_nil] at completed
    subst done
    have ok := nestedInputs5 P c d0 gs0 inputs dis (ls.map Prod.fst) Ss d gs G w vs ent gat.1 dg
    let saved : Saved := ⟨FR ls Ss,d,realG3 I C gs,k⟩
    have back : sub (ResultAt (P ++ G) saved stack) (Frame7.inv7 g d0 rows P c gs0 stack give) := by
      intro _ _ res
      cases res with
      | byValue t v sig sh =>
        change d.returns = .owned t at sig
        rw [ret] at sig
        cases sig
        exact .deliver ls Ss v k K G w ctx vs (by rw [sh]; exact gat.2)
      | byView _ _ _ _ _ _ _ sig | byScoped _ _ _ _ _ _ _ _ _ sig => simp [saved,ret] at sig
    have valid : Core1.validOrigin d.parameters d.returns := by rw [ret]; trivial
    have comp : compatible (P ++ G) saved := by simp [compatible,saved,ret]
    have kind := ctx7_settled g d0 rows P c gs0 give ctx gat.2
    cases k <;> try contradiction
    all_goals
      simp only [gatherStep,ret,guarded7]
      exact ⟨ok,valid,rel,pc,saved,stack,mem,dg,ok,rfl,rfl,rfl,rfl,comp,back⟩
  | cons pt ps =>
    obtain ⟨pm,t⟩ := pt
    cases args with
    | nil => cases pm <;> contradiction
    | cons a args =>
      cases pm with
      | byBorrow =>
        cases a <;> try contradiction
        refine Frame7.inv7.gather ls Ss k K d pc tr L gs (done ++ [(.byBorrow,t)]) ps args (slots ++ [emptyCells t]) G
          w ctx vs mem ret (by simpa using completed) ?_ lv dg ent gat
        rw [List.map_append]
        exact Core1.relatedApp rel (.cons (Core0.blank t) .nil)
      | byMut =>
        cases a <;> try contradiction
        refine Frame7.inv7.gather ls Ss k K d pc tr L gs (done ++ [(.byMut,t)]) ps args (slots ++ [emptyCells t]) G
          w ctx vs mem ret (by simpa using completed) ?_ lv dg ent gat
        rw [List.map_append]
        exact Core1.relatedApp rel (.cons (Core0.blank t) .nil)
      | byTake =>
        have vl : VS d0 (L :: Ss) := (validApp d0 L Ss.join).mpr ⟨lv,vs⟩
        have arg := @Stable7.CArg' g d0 rows P c gs0 give ls Ss k K d pc tr L gs done t ps args slots ctx mem ret completed rel lv dg ent
        cases a with
        | lend => contradiction
        | takeMove q =>
          refine Frame7.inv7.compute ls (L :: Ss) (.atom (.move q)) _ _ G w arg vl ?_
          rw [eval5Atom]; exact gat
        | takeLiteral v =>
          refine Frame7.inv7.compute ls (L :: Ss) (.atom (.lit v)) _ _ G w arg vl ?_
          rw [eval5Atom]; exact gat
        | takeExpr e => exact Frame7.inv7.compute ls (L :: Ss) e _ _ G w arg vl gat

theorem obGatherView (inputs : inputsOk P c d0 gs0) (dis : disjointGrants gs0)
    (ls : List GraphJobs.LJ) (d : Definition) (pc : Nat) (m : mode) (tv : Ty)
    (o : Core1.Origins) (L : List (mode × Source)) (gs : List (Option Plan))
    (done ps : Core1.Formals) (args : List Argument) (slots : Store) (q : Nat) (G : Facts) :
    wfl d0 (ls.map Prod.fst) → (d,pc) ∈ g.functions → d.returns = .view m tv o →
    validOriginB d.parameters d.returns = true → done ++ ps = d.parameters →
    Matches (done.map paramFact) slots → (∀ y ∈ L, valid d0 y = true) →
    disjointGrants (realG3 I C gs) → (∀ x, some x ∈ gs → entryOk d0 (ls.map Prod.fst) x) →
    args5 (eval5 g d0 (ls.map Prod.fst) [L]) d0 (ls.map Prod.fst) [L]
      ps args G (GraphJobs.finV7 d0 rows ls d gs q) = true →
    Modular.obligation g disj post exit (Frame7.inv7 g d0 rows P c gs0 stack give)
      (decode g ⟨FR ls [L], stack,
        .gather d pc ps args slots (realG3 I C gs) (cur I C (ls.map Prod.fst) []) (.bindView q)⟩) (P ++ G) := by
  intro w mem ret vo completed rel lv dg ent gat
  unfold obligation
  simp only [decode]
  cases ps with
  | nil =>
    cases args <;> try contradiction
    change (ready5 d0 (ls.map Prod.fst) [] d gs G && viewCont7 rows ls d gs G q) = true at gat
    rw [Bool.and_eq_true] at gat
    rw [List.append_nil] at completed
    subst done
    have ok := nestedInputs5 P c d0 gs0 inputs dis (ls.map Prod.fst) [] d gs G w (by simp [VS]) ent gat.1 dg
    let saved : Saved := ⟨FR ls [],d,realG3 I C gs,.bindView q⟩
    -- The caller must resume for every legal selection, independent of the callee body.
    have back : sub (ResultAt (P ++ G) saved stack) (Frame7.inv7 g d0 rows P c gs0 stack give) := by
      intro _ _ res
      cases res with
      | byValue _ _ sig | byScoped _ _ _ _ _ _ _ _ _ sig => simp [saved,ret] at sig
      | byView m' t' o' n fs q' c' sig dst sel scope =>
        change d.returns = .view m' t' o' at sig
        rw [ret] at sig
        cases sig
        change Sink.bindView q = .bindView q' at dst
        cases dst
        obtain ⟨sn,chn,fp,rfl,row⟩ := viewBack7 P c d0 gs0 inputs rows ls d gs G q m tv o n fs c'
          ret gat.2 ent sel scope
        exact Frame7.inv7.atPc q G ((.lChild m (sext sn fs) chn fp,[]) :: ls) row
    have comp : compatible (P ++ G) saved := by
      simp only [compatible,saved,ret]
      exact ⟨⟨q,rfl⟩,ok⟩
    simp only [gatherStep,ret,guarded7]
    exact ⟨ok,validOriginBSpec _ _ vo,rel,pc,saved,stack,mem,dg,ok,rfl,rfl,rfl,rfl,comp,back⟩
  | cons pt ps =>
    obtain ⟨pm,t⟩ := pt
    cases args with
    | nil => cases pm <;> contradiction
    | cons a args =>
      cases pm with
      | byBorrow =>
        cases a <;> try contradiction
        refine Frame7.inv7.gatherView ls d pc m tv o L gs (done ++ [(.byBorrow,t)]) ps args (slots ++ [emptyCells t]) q G
          w mem ret vo (by simpa using completed) ?_ lv dg ent gat
        rw [List.map_append]
        exact Core1.relatedApp rel (.cons (Core0.blank t) .nil)
      | byMut =>
        cases a <;> try contradiction
        refine Frame7.inv7.gatherView ls d pc m tv o L gs (done ++ [(.byMut,t)]) ps args (slots ++ [emptyCells t]) q G
          w mem ret vo (by simpa using completed) ?_ lv dg ent gat
        rw [List.map_append]
        exact Core1.relatedApp rel (.cons (Core0.blank t) .nil)
      | byTake =>
        have vl : VS d0 [L] := by simpa [VS] using lv
        have arg := @Stable7.CArgV' g d0 rows P c gs0 give ls d pc m tv o L gs done t ps args slots q
          mem ret vo completed rel lv dg ent
        cases a with
        | lend => contradiction
        | takeMove q =>
          refine Frame7.inv7.compute ls [L] (.atom (.move q)) _ _ G w arg vl ?_
          rw [eval5Atom]; exact gat
        | takeLiteral v =>
          refine Frame7.inv7.compute ls [L] (.atom (.lit v)) _ _ G w arg vl ?_
          rw [eval5Atom]; exact gat
        | takeExpr e => exact Frame7.inv7.compute ls [L] e _ _ G w arg vl gat

end Core0.GraphLoop
