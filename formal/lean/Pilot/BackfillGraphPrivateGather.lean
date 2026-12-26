import Pilot.BackfillGraphPrivateObligations

set_option autoImplicit false
namespace Core0.GraphPrivate
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphForward GraphNested GraphScope GraphRegion GraphView GraphJobs GraphNames GraphIndex
open Core1 (Grant subplace localPlace paramFact)
open Core2 (Definition Scope Argument protect authorize inputsOk)
open Modular (Spec Pred obligation route)

variable (g : Program) (d0 : Definition) (rows : List Row8)
variable (P : Facts) (c : Scope) (gs0 : List (Option Grant)) (stack : List Saved)
variable (give : Kont) (post : Spec) (exit : Pred)
local notation "OB" => Stable8.OB g d0 rows P c gs0 stack give post exit
local notation "FR" => Stable8.FR d0 P c gs0
local notation "IL" => Stable8.I d0 P
local notation "CS" => Stable8.C c gs0
local notation "Ctx" => ctx8 g d0 rows P c gs0 give
local notation "Aft" => aft8 g d0 rows give
local notation "Rel" => nrel d0 IL CS
local notation "J" => Stable8.J g d0 rows P c gs0 stack give

open Modular (ResultAt sub compatible)

theorem ob_gather8 (inputs : inputsOk P c d0 gs0) (dis : disjointGrants gs0)
    (ls : List GraphJobs.LJ) (Ss : Layers) (k : Sink) (K : Kont) (d : Definition)
    (pc : Nat) (tr : Ty) (L : List (mode × Source)) (gs : List (Option Plan))
    (done ps : Core1.Formals) (args : List Argument) (slots : Store) (G : Facts) (nm : snm) (ns : Live.Names) :
    wfl d0 (ls.map Prod.fst) → Rel nm ns → ctx8 g d0 rows P c gs0 give ls nm Ss k K → VS d0 Ss →
    (d,pc) ∈ g.functions → d.returns = .owned tr → done ++ ps = d.parameters →
    Matches (done.map paramFact) slots → (∀ y ∈ L, valid d0 y = true) →
    disjointGrants (realG3 IL CS gs) → (∀ x, some x ∈ gs → entryOk d0 (ls.map Prod.fst) x) →
    args5 (eval5 g d0 (ls.map Prod.fst) (L :: (Ss ++ [nl nm]))) d0 (ls.map Prod.fst) (L :: (Ss ++ [nl nm]))
      ps args G (finK5 d0 (ls.map Prod.fst) (Ss ++ [nl nm]) d gs tr K) = true →
    OB ⟨FR ls (L :: Ss) ns, stack,
        .gather d pc ps args slots (realG3 IL CS gs) (Stable8.CU d0 P c gs0 ls Ss) k⟩ (P ++ G) := by
  unfold Stable8.OB
  intro w r ctx vs mem ret completed rel lv dg ent gat
  unfold obligation
  simp only [decode]
  cases ps with
  | nil =>
    cases args <;> try contradiction
    change (ready5 d0 (ls.map Prod.fst) (Ss ++ [nl nm]) d gs G && K tr G) = true at gat
    rw [Bool.and_eq_true] at gat
    rw [List.append_nil] at completed
    subst done
    have ok := pushed_inputs d0 P c gs0 inputs dis ls Ss d gs G nm ns w r vs ent gat.1 dg
    let saved : Saved := ⟨FR ls Ss ns,d,realG3 IL CS gs,k⟩
    have back : sub (ResultAt (P ++ G) saved stack) (inv8 g d0 rows P c gs0 stack give) := by
      intro _ _ res
      cases res with
      | byValue t v sig sh =>
        change d.returns = .owned t at sig
        rw [ret] at sig
        cases sig
        exact .deliver ls Ss v k K G nm ns w r ctx vs (by rw [sh]; exact gat.2)
      | byView _ _ _ _ _ _ _ sig | byScoped _ _ _ _ _ _ _ _ _ sig => simp [saved,ret] at sig
    have valid : Core1.validOrigin d.parameters d.returns := by rw [ret]; trivial
    have comp : compatible (P ++ G) saved := by simp [compatible,saved,ret]
    have kind := ctx8_settled g d0 rows P c gs0 give ls nm Ss k K tr G ctx gat.2
    cases k <;> try contradiction
    all_goals
      simp only [gatherStep,ret,guarded8 d0 P c gs0 ls _ nm ns _ r]
      exact ⟨ok,valid,rel,pc,saved,stack,mem,dg,ok,rfl,rfl,rfl,rfl,comp,back⟩
  | cons pt ps =>
    obtain ⟨pm,t⟩ := pt
    cases args with
    | nil => cases pm <;> contradiction
    | cons a args =>
      cases pm with
      | byBorrow =>
        cases a <;> try contradiction
        refine inv8.gather ls Ss k K d pc tr L gs (done ++ [(.byBorrow,t)]) ps args (slots ++ [emptyCells t]) G nm ns
          w r ctx vs mem ret (by simpa using completed) ?_ lv dg ent gat
        rw [List.map_append]
        exact Core1.relatedApp rel (.cons (Core0.blank t) .nil)
      | byMut =>
        cases a <;> try contradiction
        refine inv8.gather ls Ss k K d pc tr L gs (done ++ [(.byMut,t)]) ps args (slots ++ [emptyCells t]) G nm ns
          w r ctx vs mem ret (by simpa using completed) ?_ lv dg ent gat
        rw [List.map_append]
        exact Core1.relatedApp rel (.cons (Core0.blank t) .nil)
      | byTake =>
        have vl : VS d0 (L :: Ss) := (validApp d0 L Ss.join).mpr ⟨lv,vs⟩
        have arg := @ctx8.argument g d0 rows P c gs0 give ls nm Ss k K d pc tr L gs done t ps args slots ctx mem ret completed rel lv dg ent
        cases a with
        | lend => contradiction
        | takeMove q =>
          refine inv8.compute ls (L :: Ss) (.atom (.move q)) _ _ G nm ns w r arg vl ?_
          simp only [eval8,eval5Atom]; exact gat
        | takeLiteral v =>
          refine inv8.compute ls (L :: Ss) (.atom (.lit v)) _ _ G nm ns w r arg vl ?_
          simp only [eval8,eval5Atom]; exact gat
        | takeExpr e => exact inv8.compute ls (L :: Ss) e _ _ G nm ns w r arg vl gat

theorem ob_gatherV8 (inputs : inputsOk P c d0 gs0) (dis : disjointGrants gs0)
    (ls : List GraphJobs.LJ) (d : Definition) (pc : Nat) (m : mode) (tv : Ty)
    (o : Core1.Origins) (L : List (mode × Source)) (gs : List (Option Plan))
    (done ps : Core1.Formals) (args : List Argument) (slots : Store) (q : Nat) (G : Facts) (nm : snm) (ns : Live.Names) :
    wfl d0 (ls.map Prod.fst) → Rel nm ns → (d,pc) ∈ g.functions → d.returns = .view m tv o →
    validOriginB d.parameters d.returns = true → done ++ ps = d.parameters →
    Matches (done.map paramFact) slots → (∀ y ∈ L, valid d0 y = true) →
    disjointGrants (realG3 IL CS gs) → (∀ x, some x ∈ gs → entryOk d0 (ls.map Prod.fst) x) →
    args5 (eval5 g d0 (ls.map Prod.fst) [L,nl nm]) d0 (ls.map Prod.fst) [L,nl nm]
      ps args G (finV8 d0 rows ls nm d gs q) = true →
    OB ⟨FR ls [L] ns, stack,
        .gather d pc ps args slots (realG3 IL CS gs) (Stable8.CU d0 P c gs0 ls []) (.bindView q)⟩ (P ++ G) := by
  unfold Stable8.OB
  intro w r mem ret vo completed rel lv dg ent gat
  unfold obligation
  simp only [decode]
  cases ps with
  | nil =>
    cases args <;> try contradiction
    change (ready5 d0 (ls.map Prod.fst) [nl nm] d gs G && viewCont8 rows ls nm d gs G q) = true at gat
    rw [Bool.and_eq_true] at gat
    rw [List.append_nil] at completed
    subst done
    have ok := pushed_inputs d0 P c gs0 inputs dis ls [] d gs G nm ns w r (by simp [VS]) ent gat.1 dg
    have base := nestedInputs5 P c d0 gs0 inputs dis (ls.map Prod.fst) [] d gs G w (by simp [VS]) ent
      (ready5_nil d0 _ _ _ _ _ gat.1) dg
    let saved : Saved := ⟨FR ls [] ns,d,realG3 IL CS gs,.bindView q⟩
    -- The caller must resume for every legal selection, independent of the callee body.
    have back : sub (ResultAt (P ++ G) saved stack) (inv8 g d0 rows P c gs0 stack give) := by
      intro _ _ res
      cases res with
      | byValue _ _ sig | byScoped _ _ _ _ _ _ _ _ _ sig => simp [saved,ret] at sig
      | byView m' t' o' n fs q' c' sig dst sel scope =>
        change d.returns = .view m' t' o' at sig
        rw [ret] at sig
        cases sig
        change Sink.bindView q = .bindView q' at dst
        cases dst
        obtain ⟨sn,chn,fp,rfl,row⟩ := view_back8 d0 rows P c gs0 inputs ls nm d gs G q m tv o n fs c'
          ret gat.2 ent sel scope
        exact inv8.atPc q G ((.lChild m (sext sn fs) chn fp,[]) :: ls) nm ns row r
    have comp : compatible (P ++ G) saved := by
      simp only [compatible,saved,ret]
      exact ⟨⟨q,rfl⟩,base⟩
    simp only [gatherStep,ret,guarded8 d0 P c gs0 ls _ nm ns _ r]
    exact ⟨ok,validOriginBSpec _ _ vo,rel,pc,saved,stack,mem,dg,ok,rfl,rfl,rfl,rfl,comp,back⟩
  | cons pt ps =>
    obtain ⟨pm,t⟩ := pt
    cases args with
    | nil => cases pm <;> contradiction
    | cons a args =>
      cases pm with
      | byBorrow =>
        cases a <;> try contradiction
        refine inv8.gatherView ls d pc m tv o L gs (done ++ [(.byBorrow,t)]) ps args (slots ++ [emptyCells t]) q G nm ns
          w r mem ret vo (by simpa using completed) ?_ lv dg ent gat
        rw [List.map_append]
        exact Core1.relatedApp rel (.cons (Core0.blank t) .nil)
      | byMut =>
        cases a <;> try contradiction
        refine inv8.gatherView ls d pc m tv o L gs (done ++ [(.byMut,t)]) ps args (slots ++ [emptyCells t]) q G nm ns
          w r mem ret vo (by simpa using completed) ?_ lv dg ent gat
        rw [List.map_append]
        exact Core1.relatedApp rel (.cons (Core0.blank t) .nil)
      | byTake =>
        have vl : VS d0 [L] := by simpa [VS] using lv
        have arg := @ctx8.argumentView g d0 rows P c gs0 give ls nm d pc m tv o L gs done t ps args slots q
          mem ret vo completed rel lv dg ent
        cases a with
        | lend => contradiction
        | takeMove q =>
          refine inv8.compute ls [L] (.atom (.move q)) _ _ G nm ns w r arg vl ?_
          simp only [eval8,eval5Atom]; exact gat
        | takeLiteral v =>
          refine inv8.compute ls [L] (.atom (.lit v)) _ _ G nm ns w r arg vl ?_
          simp only [eval8,eval5Atom]; exact gat
        | takeExpr e => exact inv8.compute ls [L] e _ _ G nm ns w r arg vl gat

end Core0.GraphPrivate
