import Pilot.BackfillGraphApplyControls

set_option autoImplicit false
namespace Core0.GraphApply.Contracts
open Pilot.Memory Pilot.Ownership CallGraph Modular GraphCheck GraphForward GraphClosure GraphCapture GraphCallback GraphIndex GraphNames
open Core2 (Definition inputsOk)
open Controls

theorem graph_eq (n : Node) : graph n =
    ⟨[(recv,1),(tgt,2)], ([n,.applyCallback [.takeLiteral (.int 7)] .give,
      .eval (.atom (.copyInt (.Owner (1,[])))) (.store (.Via 0 []) 3),
      .eval (.atom (.lit (.int 9))) .give] : List Node).get?, fun _ => none⟩ := by
  unfold Core0.GraphApply.Controls.graph CleanupRuns.emitted
  congr 1
  funext pc
  match pc with
  | 0 | 1 | 2 | 3 | _ + 4 => rfl

theorem shape_type : ∀ g d rows P c gs stack give k F, inv9 g d rows P c gs stack give k F →
    k.callers = stack ∧ ∀ pc, k.doing = .atPc pc → ∃ G ls nm, (((pc,G),ls),nm) ∈ rows := inv9Shape

theorem step_type : ∀ g i o ph fif k j, R g (inst g o ph) i k j →
    (∀ pc, j.doing = .atPc pc → cbrow g i o ph fif pc = true) → fcb g i fif (incoming k.callers) →
    effRel g (inst g o ph) i j (decode g k) (decode (inst g o ph) j) := stepRel

theorem rows_eq : ∀ g i o ph fif rows, rowsCb g i o ph fif rows =
    rows.all (fun (((pc,_),_),_) => cbrow g i o ph fif pc) := by
  intros
  unfold rowsCb
  congr 1

theorem row_type : ∀ g i o ph fif rows pc G ls nm, rowsCb g i o ph fif rows = true →
    (((pc,G),ls),nm) ∈ rows → cbrow g i o ph fif pc = true := rowsCbAt

theorem stable_type : ∀ g i o ph d rows P c gs stack give post exit fif,
    fcb g i fif (incoming stack) → rowsCb g i o ph fif rows = true →
    stable (inst g o ph) disj post exit (inv9 (inst g o ph) d rows P c gs stack give) →
    stable g (D10 g i) post exit (lifted g (inst g o ph) i
      (inv9 (inst g o ph) d rows P c gs stack give)) := liftedStable

theorem frame_type : ∀ g d q rows P c gs (s : Saved) tail, validate9_fn g d q rows = true →
    disjointGrants gs → inputsOk P c d gs → s.signature = d → s.grants = gs → compatible P s →
    stable g disj impossible (ResultAt P s tail) (inv9 g d rows P c gs (s :: tail) (give3Fn d)) := frame9Fn

theorem fn_type : ∀ g i o ph d q rows, validate9_fn (inst g o ph) d q rows = true →
    rowsCb g i o ph (i q) rows = true → ∀ P c gs (s : Saved) tail,
    D10 g i d q P c gs (incoming [s]) → inputsOk P c d gs → s.signature = d → s.grants = gs →
    compatible P s → proves g (D10 g i) impossible (ResultAt P s tail) (Modular.entry d q P c gs s tail)
      (P ++ Core2.entryFacts d) := validated10Fn

theorem validate_eq : ∀ g i o ph evidence pc F rows t G,
    validate10 g i o ph evidence pc F rows t G = (evidence.length == g.functions.length &&
    (List.zip g.functions evidence).all (fun (f,rs) => validate9_fn (inst g o ph) f.1 f.2 rs &&
      rowsCb g i o ph (i f.2) rs) && present8 rows pc F [] no_names &&
    rows.all (node9_ok (inst g o ph) (mainD t) rows (give3Main t G)) &&
    rowsCb g i o ph none rows) := by intros; rfl

theorem certified_type : ∀ g i o ph es pc F rows t G, validate10 g i o ph es pc F rows t G = true →
    ∃ inv : Control → Facts → Prop, inv (CallGraph.start pc) F ∧ Effects.closed (specOf t G) inv (decode g) :=
  validated10Certified

theorem accepted_type : validate10 (graph (pass 1)) ifc own [] evidence 0 F0 mainRows intTy F0 = true :=
  callbackAccepted
theorem certificate_type : certified (graph (pass 1)) (specOf intTy [.int true]) 0 [.int true] := callbackCertified
theorem runs_type : Effects.observe CallCases.never (decode (graph (pass 1))) 80 (CallGraph.start 0)
    [occupied (.int 4)] [] = some (.done (.int 9) [occupied (.int 7)] []) := callbackRuns
theorem boundaries_type :
    v10 (graph (pass 0)) = false ∧ CallCases.run (graph (pass 0)) CallCases.never store0 = some .wrong ∧
    v10 (graph (.eval (.call 0 [.lend (.Owner (0,[]))]) .give)) = false ∧
    CallCases.run (graph (.eval (.call 0 [.lend (.Owner (0,[]))]) .give)) CallCases.never store0 = some .wrong :=
  callbackBoundaries
theorem slice_type : validate9 (graph (pass 1)) evidence 0 F0 mainRows intTy F0 = false := callbackNeedsSlice4c

end Core0.GraphApply.Contracts
