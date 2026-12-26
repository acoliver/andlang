import Pilot.BackfillCoreBridge

set_option autoImplicit false
namespace Core0.CoreBridge.Contracts
open Pilot.Memory CallGraph LowerCore

theorem resume_cases (g k rs p) (h : Resume g k rs p) (P : Core2.Kont → List Region → Nat → Prop)
    (stop : ∀ i, g.code i = some halt → P .stop [] i)
    (next : ∀ b t r i j, Placed g b i j → Resume g t r j → P (.next b t) r i)
    (leave : ∀ c t r i j, g.code i = some (.fallTo j) → Resume g t r j →
      P (.endScope c t) (⟨.block,c,[]⟩::r) i) : P k rs p := by
  cases h with
  | endAt _ e => exact stop _ e
  | thenRun _ _ _ _ _ b t => exact next _ _ _ _ _ b t
  | leaveScope _ _ _ _ _ e t => exact leave _ _ _ _ _ e t

theorem consumes_cases (g rs u d) (h : Consumes g rs u d) (P : List Region → Core2.Consumer → Sink → Prop)
    (drop : ∀ r k q, Resume g k r q → P r (.discard k) (.ignore q))
    (put : ∀ r k q a, Resume g k r q → P r (.toPlace a k) (.store a q))
    (decide : ∀ r k a b y n q, Placed g a y q → Placed g b n q → Resume g k r q →
      P r (.choose a b k) (.test y n))
    (again : ∀ r k e b p y q, g.code p = some (.eval (.atom e) (.test y q)) →
      Placed g b y p → Resume g k r q → P r (.repeatLoop (.atom e) b k) (.test y q)) : P rs u d := by
  cases h with
  | drop _ _ t => exact drop _ _ _ t
  | put _ _ _ t => exact put _ _ _ _ t
  | decide _ _ _ _ _ _ l r t => exact decide _ _ _ _ _ _ _ l r t
  | againAt _ _ _ _ _ _ e b t => exact again _ _ _ _ _ _ _ e b t

theorem state_eq (C rs ph) : state C rs ph = ⟨⟨Core1.mainLayout,C,rs,Live.empty⟩,[],ph⟩ := rfl
theorem src_eq (M C c) : src M C c = .running [] M Core1.mainLayout C c [] := rfl

theorem aligned_cases (g cfg k M) (h : Aligned g cfg k M) (P : Core2.Config → Control → Store → Prop)
    (stmt : ∀ N C rs s t p q, Placed g s p q → Resume g t rs q →
      P (src N C (.run s t)) (state C rs (.atPc p)) N)
    (expr : ∀ N C rs e u d, Consumes g rs u d →
      P (src N C (.compute (.atom e) u)) (state C rs (.compute (.atom e) d)) N)
    (value : ∀ N C rs v u d, Consumes g rs u d →
      P (src N C (.deliver v u)) (state C rs (.deliver v d)) N) : P cfg k M := by
  cases h with
  | atStmt _ _ _ _ _ _ _ b t => exact stmt _ _ _ _ _ _ _ b t
  | atExpr _ _ _ _ _ _ t => exact expr _ _ _ _ _ _ t
  | atValue _ _ _ _ _ _ t => exact value _ _ _ _ _ _ t

theorem eventually_eq (g out k M) : eventually g out k M =
    (∃ n, Effects.observe (fun _ => false) (decode g) n k M [] = some out) := rfl
theorem follows_eq (g out c) : follows g out c = (∀ k M, Aligned g c k M → eventually g out k M) := rfl
theorem after_eq (g out r) : after g out r = match r with
    | .more c => follows g out c
    | .wrong => Effects.Outcome.wrong = out
    | .done M => Effects.Outcome.done (.unit ()) M [] = out := by cases r <;> rfl

theorem one_type : ∀ g out k M,
    (match Effects.execute (fun _ => false) (decode g k) M [] with
    | .more N log j => log = [] ∧ eventually g out j N
    | terminal => terminal = out) → eventually g out k M := one
theorem backward_type : ∀ g out cfg, after g out (Core2.advance cfg) → follows g out cfg := backward
theorem initial_eq (s M) : initial s M = Core2.start ⟨[],s⟩ M := rfl
theorem simulate_type : ∀ s g pc M cfg out, lower s = some (g,pc) → Core2.Reaches (initial s M) cfg →
    after g out (Core2.advance cfg) → eventually g out (CallGraph.start pc) M := simulate
theorem preserve_failure_type : ∀ s g pc M cfg, lower s = some (g,pc) → Core2.Reaches (initial s M) cfg →
    Core2.advance cfg = .wrong → eventually g .wrong (CallGraph.start pc) M := preserve_failure
theorem preserve_store_type : ∀ s g pc M cfg N, lower s = some (g,pc) → Core2.Reaches (initial s M) cfg →
    Core2.advance cfg = .done N → eventually g (.done (.unit ()) N []) (CallGraph.start pc) M := preserve_store
theorem source_safety_type : ∀ s g pc post F M cfg, lower s = some (g,pc) → certified g post pc F →
    Matches F M → Core2.Reaches (initial s M) cfg →
    match Core2.advance cfg with
    | .wrong => False
    | .done N => ∃ G, Matches G N ∧ post (.unit ()) G
    | .more _ => True := source_safety

end Core0.CoreBridge.Contracts
