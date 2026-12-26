import Pilot.BackfillLowerCore

set_option autoImplicit false
set_option maxHeartbeats 1000000
namespace Core0.CoreBridge
open Pilot.Memory Pilot.Ownership CallGraph LowerCore Effects
open Core2 (Statement Scope Kont Consumer)

section Simulation
variable (g : Program)
inductive Resume : Kont → List Region → Nat → Prop
  | endAt (p) : g.code p = some halt → Resume .stop [] p
  | thenRun (b k rs p q) : Placed g b p q → Resume k rs q → Resume (.next b k) rs p
  | leaveScope (outer k rs p q) : g.code p = some (.fallTo q) → Resume k rs q →
      Resume (.endScope outer k) (⟨.block,outer,[]⟩::rs) p

inductive Consumes : List Region → Consumer → Sink → Prop
  | drop (rs k q) : Resume g k rs q → Consumes rs (.discard k) (.ignore q)
  | put (rs k q a) : Resume g k rs q → Consumes rs (.toPlace a k) (.store a q)
  | decide (rs k a b y n q) : Placed g a y q → Placed g b n q → Resume g k rs q →
      Consumes rs (.choose a b k) (.test y n)
  | againAt (rs k e b p y q) : g.code p = some (.eval (.atom e) (.test y q)) →
      Placed g b y p → Resume g k rs q → Consumes rs (.repeatLoop (.atom e) b k) (.test y q)

def state (C : Scope) (rs : List Region) (ph : Phase) : Control :=
  ⟨⟨Core1.mainLayout,C,rs,Live.empty⟩,[],ph⟩
def src (M : Store) (C : Scope) (c : Core2.Control) := Core2.Config.running [] M Core1.mainLayout C c []

inductive Aligned : Core2.Config → Control → Store → Prop
  | atStmt (M C rs s k p q) : Placed g s p q → Resume g k rs q →
      Aligned (src M C (.run s k)) (state C rs (.atPc p)) M
  | atExpr (M C rs e u d) : Consumes g rs u d →
      Aligned (src M C (.compute (.atom e) u)) (state C rs (.compute (.atom e) d)) M
  | atValue (M C rs v u d) : Consumes g rs u d →
      Aligned (src M C (.deliver v u)) (state C rs (.deliver v d)) M

variable (out : Effects.Outcome Control)
def eventually (k : Control) (M : Store) :=
  ∃ fuel, observe (fun _ => false) (decode g) fuel k M [] = some out
def follows (cfg : Core2.Config) := ∀ k M, Aligned g cfg k M → eventually g out k M
def after : Core2.Outcome → Prop
  | .more cfg => follows g out cfg
  | .wrong => Effects.Outcome.wrong = out
  | .done M => Effects.Outcome.done (.unit ()) M [] = out

theorem one (k M) (h : match execute (fun _ => false) (decode g k) M [] with
    | .more N log j => log = [] ∧ eventually g out j N
    | terminal => terminal = out) : eventually g out k M := by
  cases e : execute (fun _ => false) (decode g k) M [] <;> rw [e] at h
  case more =>
    obtain ⟨rfl,n,t⟩ := h
    exact ⟨n+1, by rw [observe,e]; exact t⟩
  all_goals exact ⟨1, by rw [observe,e]; exact congrArg some h⟩

theorem backward (cfg) (h : after g out (Core2.advance cfg)) : follows g out cfg := by
  intro ctrl mem a
  cases a with
  | atStmt M C rs s k p q placed resume =>
    cases placed with
    | empty =>
      cases resume with
      | endAt p code =>
        refine ⟨4, ?_⟩
        rw [observe]
        dsimp only [state,decode]
        rw [code]
        exact congrArg some h
      | thenRun b k rs p q body rest => exact h _ _ (.atStmt _ _ _ _ _ _ _ body rest)
      | leaveScope outer k rs p q code rest =>
        apply one
        dsimp only [state,decode]
        rw [code]
        exact ⟨rfl, one g out _ _ ⟨rfl,h _ _ (.atStmt _ _ _ _ _ _ _ (.empty _) rest)⟩⟩
    | sequence a b p m q l r =>
      exact h _ _ (.atStmt _ _ _ _ _ _ _ l (.thenRun _ _ _ _ _ r resume))
    | discarded e p q code =>
      apply one
      dsimp only [state,decode]
      rw [code]
      exact ⟨rfl,h _ _ (.atExpr _ _ _ _ _ _ (.drop _ _ _ resume))⟩
    | stored a e p q code =>
      apply one
      dsimp only [state,decode]
      rw [code]
      exact ⟨rfl,h _ _ (.atExpr _ _ _ _ _ _ (.put _ _ _ _ resume))⟩
    | branch e a b p y n q code l r =>
      apply one
      dsimp only [state,decode]
      rw [code]
      exact ⟨rfl,h _ _ (.atExpr _ _ _ _ _ _ (.decide _ _ _ _ _ _ _ l r resume))⟩
    | loop e b p y q code body =>
      apply one
      dsimp only [state,decode]
      rw [code]
      exact ⟨rfl,h _ _ (.atExpr _ _ _ _ _ _ (.againAt _ _ _ _ _ _ _ code body resume))⟩
    | «scoped» m a b p y z q code body leave =>
      apply one
      dsimp only [state,decode]
      rw [code]
      cases C
      simp only [src, Core2.advance, dispatchNode, nodeStep, effective, guarded, guarding,
        Core2.protect, writerLocks, Live.empty, Live.locks, List.map_nil, List.nil_append] at h ⊢
      split at h <;> rename_i eq <;> rw [eq]
      · simp only [execute]
        split at h <;> rename_i eq <;> rw [eq]
        · exact ⟨rfl,h _ _ (.atStmt _ _ _ _ _ _ _ body (.leaveScope _ _ _ _ _ leave resume))⟩
        · exact h
      · exact h
  | atExpr M C rs e u d use =>
    apply one
    cases C
    simp only [src, Core2.advance, state, decode, computeStep, effective, guarded, guarding,
      Core2.protect, writerLocks, Live.empty, Live.locks, List.map_nil, List.nil_append, execute] at h ⊢
    split at h <;> rename_i eq <;> rw [eq]
    · exact ⟨rfl,h _ _ (.atValue _ _ _ _ _ _ use)⟩
    · exact h
  | atValue M C rs v u d use =>
    apply one
    cases use with
    | drop k q rest => exact ⟨rfl,h _ _ (.atStmt _ _ _ _ _ _ _ (.empty _) rest)⟩
    | put k q a rest =>
      cases C
      simp only [src, Core2.advance, state, decode, deliverStep, effective, guarded, guarding,
        Core2.protect, writerLocks, Live.empty, Live.locks, List.map_nil, List.nil_append, execute] at h ⊢
      split at h <;> rename_i eq <;> rw [eq]
      · exact ⟨rfl,h _ _ (.atStmt _ _ _ _ _ _ _ (.empty _) rest)⟩
      · exact h
    | decide k a b y n q l r rest =>
      cases v <;> try exact h
      rename_i z
      simp only [src, Core2.advance, state, decode, deliverStep, execute] at h ⊢
      split at h <;> rename_i eq
      · rw [if_pos eq]
        exact ⟨True.intro,h _ _ (.atStmt _ _ _ _ _ _ _ r rest)⟩
      · rw [if_neg eq]
        exact ⟨True.intro,h _ _ (.atStmt _ _ _ _ _ _ _ l rest)⟩
    | againAt k e b p y q code body rest =>
      cases v <;> try exact h
      rename_i z
      simp only [src, Core2.advance, state, decode, deliverStep, execute] at h ⊢
      split at h <;> rename_i eq
      · rw [if_pos eq]
        exact ⟨True.intro,h _ _ (.atStmt _ _ _ _ _ _ _ (.empty _) rest)⟩
      · rw [if_neg eq]
        exact ⟨True.intro,h _ _ (.atStmt _ _ _ _ _ _ _ body
          (.thenRun _ _ _ _ _ (.loop _ _ _ _ _ code body) rest))⟩
end Simulation

def initial (s : Statement) (M : Store) := Core2.start ⟨[],s⟩ M

theorem simulate (s g pc M cfg out) (l : lower s = some (g,pc)) (r : Core2.Reaches (initial s M) cfg)
    (a : after g out (Core2.advance cfg)) : eventually g out (CallGraph.start pc) M := by
  have back (c d) (reach : Core2.Reaches c d) : after g out (Core2.advance d) → follows g out c := by
    induction reach with
    | refl => exact backward _ _ _
    | step step _ ih =>
      intro t
      apply backward
      unfold Core2.step at step
      rw [step]
      exact ih t
  obtain ⟨stop,body⟩ := layout_ok _ _ _ l
  exact back _ _ r a _ _ (.atStmt M Core2.emptyScope [] s .stop pc 0 body (.endAt _ stop))

theorem preserve_failure (s g pc M cfg) (l : lower s = some (g,pc))
    (r : Core2.Reaches (initial s M) cfg) (e : Core2.advance cfg = .wrong) : eventually g .wrong (CallGraph.start pc) M :=
  simulate _ _ _ _ _ _ l r (by rw [e]; rfl)

theorem preserve_store (s g pc M cfg N) (l : lower s = some (g,pc))
    (r : Core2.Reaches (initial s M) cfg) (e : Core2.advance cfg = .done N) :
    eventually g (.done (.unit ()) N []) (CallGraph.start pc) M := simulate _ _ _ _ _ _ l r (by rw [e]; rfl)

theorem source_safety (s g pc post F M cfg) (l : lower s = some (g,pc))
    (cert : certified g post pc F) (h : Matches F M) (r : Core2.Reaches (initial s M) cfg) :
    match Core2.advance cfg with
    | .wrong => False
    | .done N => ∃ G, Matches G N ∧ post (.unit ()) G
    | .more _ => True := by
  cases e : Core2.advance cfg with
  | more => trivial
  | done N =>
    obtain ⟨n,t⟩ := preserve_store _ _ _ _ _ _ l r e
    exact graphSafety _ _ _ _ cert _ n _ _ h t
  | wrong =>
    obtain ⟨n,t⟩ := preserve_failure _ _ _ _ _ l r e
    exact graphSafety _ _ _ _ cert _ n _ _ h t

end Core0.CoreBridge
