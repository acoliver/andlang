import Pilot.BackfillGraphHandoffSteps

set_option autoImplicit false
namespace Core0.GraphHandoff
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphForward GraphNested GraphScope GraphRegion GraphView GraphJobs GraphNames GraphIndex GraphPrivate GraphClosure GraphCapture GraphCallback GraphApply
open Core1 (Grant Formals Origins originIndices originLocks handed selector localPlace paramFact)
open Core2 (Definition Scope Argument Expression inputsOk returnScope protect)
open Modular (Pred Spec obligation route stable)

variable (g : Program) (d0 : Definition) (rows : List Row8)
variable (P : Facts) (c : Scope) (gs0 : List (Option Grant)) (stack : List Saved)
variable (give : Kont) (post : Spec) (exit : Pred)
local notation "IL" => I5 d0 P
local notation "CS" => C5 c gs0
local notation "FR" => frame8 d0 P c gs0
local notation "CU" => Stable11.CU d0 P c gs0
local notation "Rel" => nrel d0 IL CS

local notation "J" => inv11 g d0 rows P c gs0 stack give
local notation "OB" => Stable11.OB g d0 rows P c gs0 stack give post exit

theorem ob_argD (ls d entry tv o L gs done t ps args slots k v G nm ns) :
      wfl d0 (ls.map Prod.fst) → Rel nm ns → (d,entry) ∈ g.functions → d.returns = .scopedTree tv o →
      validOriginB d.parameters d.returns = true → done ++ (.byTake,t) :: ps = d.parameters →
      Matches (done.map paramFact) slots → (∀ y ∈ L, valid d0 y = true) → disjointGrants (realG3 IL CS gs) →
      (∀ x, some x ∈ gs → entryOk d0 (ls.map Prod.fst) x) → shape v = t →
      args5 (atom_ev d0 (ls.map Prod.fst) [L,nl nm]) d0 (ls.map Prod.fst) [L,nl nm] ps args G
        (finS11 g d0 rows give ls nm d gs k) = true →
      OB ⟨FR ls [L] ns,stack,.deliver v
        (.argument d entry ps args slots (realG3 IL CS gs) (CU ls []) (.bindScoped k))⟩ (P ++ G) := by
  unfold Stable11.OB
  intro w r mem ret vo doneEq rel lv dg ent sh ok
  refine inv11.gatherS ls d entry tv o L gs (done ++ [(.byTake,t)]) ps args (slots ++ [occupied v]) k G nm ns
    w r mem ret vo (by simpa using doneEq) ?_ lv dg ent ok
  rw [List.map_append,← sh]
  exact Core1.relatedApp rel (.cons (filled v) .nil)

theorem ob_argS (inputs : inputsOk P c d0 gs0) (dis : disjointGrants gs0)
    (ls d entry tv o L gs done t ps args slots k a G nm ns) :
      wfl d0 (ls.map Prod.fst) → Rel nm ns → (d,entry) ∈ g.functions → d.returns = .scopedTree tv o →
      validOriginB d.parameters d.returns = true → done ++ (.byTake,t) :: ps = d.parameters →
      Matches (done.map paramFact) slots → (∀ y ∈ L, valid d0 y = true) → disjointGrants (realG3 IL CS gs) →
      (∀ x, some x ∈ gs → entryOk d0 (ls.map Prod.fst) x) →
      atomK5 d0 (ls.map Prod.fst) [L,nl nm] G a (fun u H => shapeEq u t &&
        args5 (atom_ev d0 (ls.map Prod.fst) [L,nl nm]) d0 (ls.map Prod.fst) [L,nl nm] ps args H
          (finS11 g d0 rows give ls nm d gs k)) = true →
      OB ⟨FR ls [L] ns,stack,.compute (.atom a)
        (.argument d entry ps args slots (realG3 IL CS gs) (CU ls []) (.bindScoped k))⟩ (P ++ G) := by
  unfold Stable11.OB
  intro w r mem ret vo doneEq rel lv dg ent ok
  unfold atomK5 at ok
  split at ok <;> try contradiction
  rename_i u H aok
  rw [Bool.and_eq_true] at ok
  refine ⟨P,G,u,H,rfl,rfl,atom8 d0 P c gs0 inputs dis ls [L] G a u H nm ns w r (VL11 d0 L lv) aok,?_⟩
  intro v sh _
  exact inv11.argD ls d entry tv o L gs done t ps args slots k v H nm ns w r mem ret vo doneEq rel lv dg ent
    (sh.trans ((CapturePrefix.shapeEqSpec _ _).mp ok.1)) ok.2

theorem ob_gatherS (inputs : inputsOk P c d0 gs0) (dis : disjointGrants gs0)
    (ls d entry tv o L gs done ps args slots k G nm ns) :
      wfl d0 (ls.map Prod.fst) → Rel nm ns → (d,entry) ∈ g.functions → d.returns = .scopedTree tv o →
      validOriginB d.parameters d.returns = true → done ++ ps = d.parameters → Matches (done.map paramFact) slots →
      (∀ y ∈ L, valid d0 y = true) → disjointGrants (realG3 IL CS gs) →
      (∀ x, some x ∈ gs → entryOk d0 (ls.map Prod.fst) x) →
      args5 (atom_ev d0 (ls.map Prod.fst) [L,nl nm]) d0 (ls.map Prod.fst) [L,nl nm] ps args G
        (finS11 g d0 rows give ls nm d gs k) = true →
      OB ⟨FR ls [L] ns,stack,.gather d entry ps args slots (realG3 IL CS gs) (CU ls []) (.bindScoped k)⟩ (P ++ G) := by
  unfold Stable11.OB
  intro w r mem ret vo completed rel lv dg ent gat
  unfold obligation
  simp only [decode]
  cases ps with
  | nil =>
    cases args <;> try contradiction
    change (ready5 d0 (ls.map Prod.fst) [nl nm] d gs G && scoped_cont11 g d0 rows give ls nm d gs G k) = true at gat
    rw [Bool.and_eq_true] at gat
    rw [List.append_nil] at completed
    subst done
    have ok := pushed_inputs d0 P c gs0 inputs dis ls [] d gs G nm ns w r (by simp [VS]) ent gat.1 dg
    have base := nestedInputs5 P c d0 gs0 inputs dis (ls.map Prod.fst) [] d gs G w (by simp [VS]) ent
      (ready5_nil d0 _ _ _ _ _ gat.1) dg
    obtain ⟨x,q,rfl⟩ := cont_store g d0 rows give ls nm d gs G k gat.2
    let saved : Saved := ⟨FR ls [] ns,d,realG3 IL CS gs,.bindScoped (.store (.Owner (x,[])) q)⟩
    have back : Modular.sub (Modular.ResultAt (P ++ G) saved stack) J := by
      intro _ _ res
      cases res with
      | byValue _ _ sig | byView _ _ _ _ _ _ _ sig => simp [saved,ret] at sig
      | byScoped t' o' n tail u v x' q' D sig dst sh oi _ scope =>
        change d.returns = .scopedTree t' o' at sig
        rw [ret] at sig
        cases sig
        change Sink.bindScoped (.store (.Owner (x,[])) q) = .bindScoped (.store (.Owner (x',[])) q') at dst
        cases dst
        obtain ⟨sn,chn,fp,H,rfl,wf,tw,row⟩ := scoped_back11 g d0 rows P c gs0 give inputs ls nm d gs G x q tv o n tail D
          ret gat.2 ent oi scope
        rw [← sh] at tw
        exact inv11.bind ls .Shared (sext sn []) chn fp x v q G H nm ns wf r tw row
    have comp : Modular.compatible (P ++ G) saved := by
      simp only [Modular.compatible,saved,ret]
      exact ⟨⟨x,q,rfl⟩,base⟩
    simp only [gatherStep,ret,guarded8 d0 P c gs0 ls _ nm ns _ r]
    exact ⟨ok,validOriginBSpec _ _ vo,rel,entry,saved,stack,mem,dg,ok,rfl,rfl,rfl,rfl,comp,back⟩
  | cons pt ps =>
    obtain ⟨pm,t⟩ := pt
    cases args with
    | nil => cases pm <;> contradiction
    | cons a args =>
      cases pm with
      | byBorrow =>
        cases a <;> try contradiction
        refine inv11.gatherS ls d entry tv o L gs (done ++ [(.byBorrow,t)]) ps args (slots ++ [emptyCells t]) k G nm ns
          w r mem ret vo (by simpa using completed) ?_ lv dg ent gat
        rw [List.map_append]
        exact Core1.relatedApp rel (.cons (Core0.blank t) .nil)
      | byMut =>
        cases a <;> try contradiction
        refine inv11.gatherS ls d entry tv o L gs (done ++ [(.byMut,t)]) ps args (slots ++ [emptyCells t]) k G nm ns
          w r mem ret vo (by simpa using completed) ?_ lv dg ent gat
        rw [List.map_append]
        exact Core1.relatedApp rel (.cons (Core0.blank t) .nil)
      | byTake =>
        cases a with
        | lend => contradiction
        | takeMove pl =>
          exact inv11.argS ls d entry tv o L gs done t ps args slots k (.move pl) G nm ns
            w r mem ret vo completed rel lv dg ent gat
        | takeLiteral v =>
          exact inv11.argS ls d entry tv o L gs done t ps args slots k (.lit v) G nm ns
            w r mem ret vo completed rel lv dg ent gat
        | takeExpr e =>
          cases e with
          | call => contradiction
          | atom a =>
            exact inv11.argS ls d entry tv o L gs done t ps args slots k a G nm ns
              w r mem ret vo completed rel lv dg ent gat

theorem ob_atS (pc : Nat) (G : Facts) (ls : List LJ) (nm ns) (w : wfl d0 (ls.map Prod.fst)) (r : Rel nm ns)
    (node : (match g.code pc with
    | some (.eval (.call fn args) (.bindScoped k)) =>
      publicSink (.bindScoped k) && scoped_call11 g d0 rows give ls nm G fn args k
    | some (.eval (.atom a) .hand) => hand11 d0 ls nm G a
    | some (.endChild q) => end11 d0 rows ls nm G q
    | _ => false) = true) : OB ⟨FR ls [] ns,stack,.atPc pc⟩ (P ++ G) := by
  split at node <;> try contradiction
  · rename_i fn args k code
    rw [Bool.and_eq_true] at node
    simp only [Stable11.OB,decode,code,dispatchNode,nodeStep,node.1,if_true]
    exact inv11.computeS ls fn args k G nm ns w r node.2
  · rename_i a code
    simp only [Stable11.OB,decode,code,dispatchNode,nodeStep]
    exact inv11.handC ls a G nm ns w r node
  · exact ob_end g d0 rows P c gs0 stack give post exit pc _ G ls nm ns r w (by assumption) node

theorem frame11_stable (inputs : inputsOk P c d0 gs0) (dis : disjointGrants gs0)
    (nodes : rows.all (node11_ok g d0 rows give) = true)
    (retH : ∀ v G X ns, give (shape v) G = true → Effects.checks post
      (route g disj exit X (returnStep (frame8 d0 P c gs0 [] [] ns) stack (.ret v)) (P ++ G))
      (returnStep (frame8 d0 P c gs0 [] [] ns) stack (.ret v)) (P ++ G))
    (viewH : ∀ n fs (G : Facts) X ns, viewOk d0 n fs = true → Effects.checks post
      (route g disj exit X (returnStep (frame8 d0 P c gs0 [] [] ns) stack (.viewResult n fs)) (P ++ G))
      (returnStep (frame8 d0 P c gs0 [] [] ns) stack (.viewResult n fs)) (P ++ G))
    (lockH : ∀ ls ns n fs, viewOk d0 n fs = true → ∃ L,
      nodeStep (frame8 d0 P c gs0 ls [] ns) stack (.returnView n fs) =
        .next ⟨frame8 d0 P c gs0 ls [] ns,stack,.unwind (.viewResult n fs) L⟩)
    (handLock : scopedb d0 = true → ∃ L, L ≠ [] ∧ ∀ f v,
      deliverStep f stack v .hand = .next ⟨f,stack,.unwind (.ret v) L⟩)
    (handRet : ∀ v G X ns, scoped_ret11 d0 (shape v) = true → Effects.checks post
      (route g disj exit X (handStep (FR [] [] ns) stack v) (P ++ G))
      (handStep (FR [] [] ns) stack v) (P ++ G)) : stable g disj post exit J := by
  intro k F inv
  have lift8 := fun k F => GraphClosure.Contracts.obligation_mono g disj post exit _ J (decode g k) F
    (up8 g d0 rows P c gs0 stack give)
  have lift9 := fun k F => GraphClosure.Contracts.obligation_mono g disj post exit _ J (decode g k) F
    (up9 g d0 rows P c gs0 stack give)
  cases inv with
  | e9 k F i9 =>
    cases i9 with
    | e8 k F i8 =>
      cases i8 with
      | atPc pc G ls nm ns mem r =>
        have node := List.all_eq_true.mp nodes _ mem
        rw [node11_ok,Bool.or_eq_true] at node
        rcases node with node | scopedRow
        case inr =>
          simp only [Bool.and_eq_true] at scopedRow
          exact ob_atS g d0 rows P c gs0 stack give post exit pc G ls nm ns (wflbSpec _ _ scopedRow.1) r scopedRow.2
        rw [node9_ok,Bool.or_eq_true] at node
        rcases node with old | clo
        · exact lift8 _ _ (ob_at8 g d0 rows P c gs0 stack give post exit inputs dis lockH pc G ls nm ns old r)
        · simp only [Bool.and_eq_true] at clo
          obtain ⟨wf,clo⟩ := clo
          split at clo <;> try contradiction
          rename_i caps b us q code
          exact lift9 _ _ (ob_clo g d0 rows P c gs0 stack give post exit pc G ls nm ns caps b us q (wflbSpec _ _ wf) r code clo)
      | compute ls Ss e k K G nm ns w r ctx vs ev =>
        exact lift8 _ _ (ob_compute8 g d0 rows P c gs0 stack give post exit inputs dis ls Ss e k K G nm ns w r ctx vs ev)
      | computeI ls z k G nm ns w r ix =>
        exact lift8 _ _ (ob_computeI g d0 rows P c gs0 stack give post exit inputs dis ls z k G nm ns w r ix)
      | computeView ls fn args q G nm ns w r ev =>
        exact lift8 _ _ (ob_computeV8 g d0 rows P c gs0 stack give post exit inputs dis ls fn args q G nm ns w r ev)
      | deliver ls Ss v k K G nm ns w r ctx vs ok =>
        exact lift8 _ _ (ob_deliver8 g d0 rows P c gs0 stack give post exit inputs dis ls Ss v k K G nm ns w r ctx vs ok)
      | deliverI ls z k G nm ns w r ix =>
        exact lift8 _ _ (ob_deliverI g d0 rows P c gs0 stack give post exit inputs dis ls z k G nm ns w r ix)
      | select ls mutb n p z q t G nm ns w r ok =>
        exact lift8 _ _ (ob_select g d0 rows P c gs0 stack give post exit ls mutb n p z q t G nm ns w r ok)
      | unwind ls why locks G nm ns w r lk ok =>
        exact lift8 _ _ (ob_unwind8 g d0 rows P c gs0 stack give post exit retH viewH ls why locks G nm ns w r lk ok)
      | jobs ls js locks after free K G nm ns w r aft ok =>
        exact lift8 _ _ (ob_jobs8 g d0 rows P c gs0 stack give post exit inputs dis ls js locks after free K G nm ns w r aft ok)
      | check ls pl rest after K G nm ns w r aft rd ok =>
        exact lift8 _ _ (ob_check g d0 rows P c gs0 stack give post exit ls pl rest after K G nm ns w r aft rd ok)
      | install ls a v rest after K G nm ns w r aft ok =>
        exact lift8 _ _ (ob_install8 g d0 rows P c gs0 stack give post exit inputs dis ls a v rest after K G nm ns w r aft ok)
      | breaking ls a v q G nm ns w r ok =>
        exact lift8 _ _ (ob_break8 g d0 rows P c gs0 stack give post exit inputs dis ls a v q G nm ns w r ok)
      | gather ls Ss k K d entry tr L gs done ps args slots G nm ns w r ctx vs mem ret eq rel lv dg ent ok =>
        exact lift8 _ _ (ob_gather8 g d0 rows P c gs0 stack give post exit inputs dis ls Ss k K d entry tr L gs
          done ps args slots G nm ns w r ctx vs mem ret eq rel lv dg ent ok)
      | gatherView ls d entry m t o L gs done ps args slots q G nm ns w r mem ret vo eq rel lv dg ent ok =>
        exact lift8 _ _ (ob_gatherV8 g d0 rows P c gs0 stack give post exit inputs dis ls d entry m t o L gs
          done ps args slots q G nm ns w r mem ret vo eq rel lv dg ent ok)
    | cap ls cs rest tests js q G nm ns w w0 r ok =>
      exact lift9 _ _ (ob_cap g d0 rows P c gs0 stack give post exit inputs dis ls cs rest tests js q G nm ns w w0 r ok)
    | val ls cs tests js q G nm ns w w0 r ok =>
      exact lift9 _ _ (ob_val g d0 rows P c gs0 stack give post exit inputs dis ls cs tests js q G nm ns w w0 r ok)
    | jobs ls cs js q G nm ns w w0 r ok =>
      exact lift9 _ _ (ob_jobsc g d0 rows P c gs0 stack give post exit inputs dis ls cs js q G nm ns w w0 r ok)
    | inst ls cs a v js q G nm ns w w0 r ok =>
      exact lift9 _ _ (ob_inst g d0 rows P c gs0 stack give post exit inputs dis ls cs a v js q G nm ns w w0 r ok)
    | rest ls cs q G nm ns r row =>
      exact lift9 _ _ (ob_rest g d0 rows P c gs0 stack give post exit ls cs q G nm ns r row)
  | computeS ls fn args k G nm ns w r ok =>
    exact ob_computeS g d0 rows P c gs0 stack give post exit inputs dis
      ls fn args k G nm ns w r ok
  | gatherS ls d entry tv o L gs done ps args slots k G nm ns w r mem ret vo eq rel lv dg ent ok =>
    exact ob_gatherS g d0 rows P c gs0 stack give post exit inputs dis
      ls d entry tv o L gs done ps args slots k G nm ns w r mem ret vo eq rel lv dg ent ok
  | argS ls d entry tv o L gs done t ps args slots k a G nm ns w r mem ret vo eq rel lv dg ent ok =>
    exact ob_argS g d0 rows P c gs0 stack give post exit inputs dis
      ls d entry tv o L gs done t ps args slots k a G nm ns w r mem ret vo eq rel lv dg ent ok
  | argD ls d entry tv o L gs done t ps args slots k v G nm ns w r mem ret vo eq rel lv dg ent sh ok =>
    exact ob_argD g d0 rows P c gs0 stack give post exit
      ls d entry tv o L gs done t ps args slots k v G nm ns w r mem ret vo eq rel lv dg ent sh ok
  | handC ls a G nm ns w r ok =>
    exact ob_handC g d0 rows P c gs0 stack give post exit inputs dis
      ls a G nm ns w r ok
  | handD ls v G nm ns w r sc ok =>
    exact ob_handD g d0 rows P c gs0 stack give post exit handLock
      ls v G nm ns w r sc ok
  | unwH ls v L G nm ns w r ne ok =>
    exact ob_unwH g d0 rows P c gs0 stack give post exit handRet
      ls v L G nm ns w r ne ok
  | jobsH ls js v L G nm ns w r ne ok =>
    exact ob_jobsH g d0 rows P c gs0 stack give post exit
      ls js v L G nm ns w r ne ok
  | bind ls m s ch fp x v q G H nm ns w r tw row =>
    exact ob_bind g d0 rows P c gs0 stack give post exit inputs dis
      ls m s ch fp x v q G H nm ns w r tw row
  | pin ls m s ch fp x q G nm ns r row =>
    exact ob_pin g d0 rows P c gs0 stack give post exit
      ls m s ch fp x q G nm ns r row

end Core0.GraphHandoff
