import Pilot.Safety

namespace Core0.Captures
open Pilot.Ownership Pilot.Memory

inductive Body where
  | inspect (n : Nat) (fs : path)
  | changeTo (n : Nat) (fs : path) (z : Int)
  | both (x y : Body)

def invoke : Body → Stmt
  | .inspect n fs => .eval (.copyInt (.Via n fs))
  | .changeTo n fs z => .assign (.Via n fs) (.lit (.int z))
  | .both x y => .seq (invoke x) (invoke y)

inductive Use where
  | call | readOwner (p : place) | writeOwner (p : place) (z : Int) | saveClosure

def lowerUse (b : Body) : Use → Option Stmt
  | .call => some (invoke b)
  | .readOwner p => some (.eval (.copyInt (.Owner p)))
  | .writeOwner p z => some (.assign (.Owner p) (.lit (.int z)))
  | .saveClosure => none

def wrap : loans → Stmt → Stmt
  | [],s => s
  | (m,p)::rest,s => wrap rest (.borrow m p s)

inductive Installs (outer : loans) (f : Facts) : loans → Prop
  | noCaps : Installs outer f []
  | capture {rest m p} : Installs outer f rest → available f p →
      clear_of (borrow_intent m) p (rest ++ outer) = true → Installs outer f ((m,p)::rest)

def bound (count : Nat) : Body → Prop
  | .inspect n _ | .changeTo n _ _ => n < count
  | .both a b => bound count a ∧ bound count b

def lower (b : Body) : List Use → Option Stmt
  | [] => some .skip
  | u::us => do return .seq (← lowerUse b u) (← lower b us)

inductive UsesType (ls : loans) (b : Body) : Facts → List Use → Facts → Prop
  | stop {f} : UsesType ls b f [] f
  | next {f u s g us h} : lowerUse b u = some s → StmtType ls f s g →
      UsesType ls b g us h → UsesType ls b f (u::us) h

def closureType (outer : loans) (f : Facts) (caps : loans) (b : Body) (uses : List Use) (h : Facts) :=
  Installs outer f caps ∧ bound caps.length b ∧
    (∃ g, StmtType (caps ++ outer) f (invoke b) g) ∧ UsesType (caps ++ outer) b f uses h

theorem wrapTyped {outer f caps} (h : Installs outer f caps) {s g}
    (t : StmtType (caps ++ outer) f s g) : StmtType outer f (wrap caps s) g := by
  induction h generalizing s with
  | noCaps => exact t
  | capture _ ready clear ih => exact ih (.borrow clear ready t)

theorem lowerTyped {ls b f uses g} (h : UsesType ls b f uses g) :
    ∃ s, lower b uses = some s ∧ StmtType ls f s g := by
  induction h with
  | stop => exact ⟨_,rfl,.skip⟩
  | next e t _ ih =>
    obtain ⟨k,eq,ok⟩ := ih
    exact ⟨_,by simp [lower,e,eq],.seq t ok⟩

theorem noEscape {ls b f uses g} (h : UsesType ls b f uses g) : Use.saveClosure ∉ uses := by
  induction h with
  | stop => simp
  | next e _ _ ih =>
    intro mem
    rcases List.mem_cons.mp mem with eq|inside
    · rw [← eq] at e
      contradiction
    · exact ih inside

theorem captureSafety {outer f caps b uses h} (ok : closureType outer f caps b uses h) :
    Use.saveClosure ∉ uses ∧
    ∃ s, lower b uses = some s ∧ StmtType outer f (wrap caps s) h ∧
      ∀ m k c, Matches f m → Cont outer h k → Reaches (.run m outer (wrap caps s) k) c →
        wellTyped c ∧ ((∃ n, advance c = .done n) ∨ (∃ d, step c d)) := by
  obtain ⟨installed,_,_,ut⟩ := ok
  obtain ⟨s,e,t⟩ := lowerTyped ut
  have w := wrapTyped installed t
  exact ⟨noEscape ut,s,e,w,fun m k _ hm hk r => core0_safety (initial := .run m outer (wrap caps s) k) ⟨_,_,hm,w,hk⟩ r⟩

inductive Confined (caps : loans) : Stmt → Prop
  | reads {n fs c} : caps[n]? = some c → Confined caps (.eval (.copyInt (.Via n fs)))
  | writes {n fs z c} : caps[n]? = some c → Confined caps (.assign (.Via n fs) (.lit (.int z)))
  | sequence {a b} : Confined caps a → Confined caps b → Confined caps (.seq a b)

theorem footprint (caps : loans) (b : Body) (ok : bound caps.length b) :
    Confined caps (invoke b) := by
  induction b with
  | inspect n fs => exact .reads (List.getElem?_eq_getElem ok)
  | changeTo n fs z => exact .writes (List.getElem?_eq_getElem ok)
  | both a b ia ib => exact .sequence (ia ok.1) (ib ok.2)

namespace Examples
open Pilot.Ownership Pilot.Ownership.mode

def p : place := (0, [])
def F : Facts := [.int true]
def cap : loans := [(Exclusive, p)]
def set : Body := .changeTo 0 [] 7

theorem writer : StmtType cap F (invoke set) F := by
  refine StmtType.assign (ls := cap) (f := F) (a := .Via 0 [])
    (e := .lit (.int 7)) (t := intTy) (g := F) (p := p) (base := some p)
    (old := .int true) (h := F) ?_ ?_ ?_ ?_ ?_ ?_
  · exact .literal
  · rfl
  · exact ⟨.int true, by simp [F, p, Pilot.Memory.get, Pilot.Memory.getFields], rfl⟩
  · rfl
  · rfl
  · rfl

theorem repeatedCall : closureType [] F cap set [.call, .call] F := by
  refine ⟨.capture .noCaps (⟨.int true, by simp [F, p, Pilot.Memory.get, Pilot.Memory.getFields], rfl⟩) (by rfl), ?_, ?_, ?_⟩
  · simp [bound, cap, set]
  · exact ⟨F, writer⟩
  · change UsesType cap set F [.call, .call] F
    exact .next rfl writer (.next rfl writer .stop)

theorem sharedCannotWrite : ∀ G,
    ¬ StmtType [(Shared, p)] F (invoke set) G := by
  intro G typed
  cases typed with
  | assign expression resolved _ _ _ =>
    cases expression
    simp [resolve, select_loan, may_use, p] at resolved

theorem callerCannotWrite : ∀ G,
    ¬ StmtType cap F (.assign (.Owner p) (.lit (.int 8))) G := by
  intro G typed
  cases typed with
  | assign _ resolved _ _ _ =>
    simp [resolve, clear_of, cap, p, overlaps, path_overlap] at resolved

theorem cannotCaptureAmbientByNumber : ¬ bound 1 (.inspect 1 []) := by simp [bound]

theorem cannotSave : ∀ G, ¬ closureType [] F cap set [.saveClosure] G := by
  intro G ⟨_, _, _, uses⟩
  cases uses with
  | next lowered _ _ => simp [lowerUse] at lowered

theorem releasedAfterLastCall :
    advance (.run [.int (some 7)] cap .skip [.endLoan]) =
      .more (.run [.int (some 7)] [] .skip []) := by rfl

theorem unusedIllTyped : ∀ G,
    ¬ closureType [] F [(Shared, p)] set [] G := by
  intro G ⟨_, _, ⟨_, typed⟩, _⟩
  cases typed with
  | assign expression resolved _ _ _ =>
    cases expression
    simp [resolve, select_loan, may_use, p] at resolved

theorem namesAmbient : ∀ G,
    ¬ closureType [(Shared, p)] F [] (.inspect 0 []) [.call] G := by
  intro G ⟨_, bounded, _, _⟩
  simp [bound] at bounded

theorem ambientWouldType : ∃ G,
    StmtType [(Shared, p)] F (invoke (.inspect 0 [])) G := by
  refine ⟨F, .eval (t := intTy) ?_⟩
  exact .copy (by rfl) (by exact ⟨.int true, by simp [F, p, Pilot.Memory.get, Pilot.Memory.getFields], rfl⟩)
    (by rfl)
end Examples
end Core0.Captures
