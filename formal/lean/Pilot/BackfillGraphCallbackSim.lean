import Pilot.BackfillGraphCallback
import Pilot.BackfillGraphForwardCheck

set_option autoImplicit false
namespace Core0.GraphCallback
open Pilot.Memory Pilot.Ownership CallGraph Modular GraphForward
open Effects (Effect)
open Core1 (Grant Formals)
open Core2 (Scope Definition Argument Expression inputsOk calleeLayout)

abbrev Iface := Nat → Option (Nat × Formals × Ty)

def fcb (g : Program) (ifc : Iface) (fif : Option (Nat × Formals × Ty)) (inc : Option (Nat × Nat)) : Prop :=
  match fif with
  | none => True
  | some (count,tp,tr) => ∃ fn d tgt, inc = some (fn,count) ∧ g.functions[fn]? = some (d,tgt) ∧
      d.parameters = tp ∧ d.returns = .owned tr ∧ ifc tgt = none

def cbdom (g : Program) (ifc : Iface) (pc : Nat) := fcb g ifc (ifc pc)

def D10 (g : Program) (ifc : Iface) : Domain := fun _ pc _ _ gs inc =>
  disjointGrants gs ∧ cbdom g ifc pc inc

def incomingOf : Sink → Option (Nat × Nat)
  | .carry fn count _ => some (fn,count)
  | _ => none

def sigEq (d d' : Definition) := d.parameters = d'.parameters ∧ d.returns = d'.returns

def callfree : Phase → Bool
  | .compute .. | .deliver .. | .gather .. => false
  | .capture _ a | .validate _ a | .checkPath _ a | .install _ _ _ a | .jobs _ _ a => callfree a
  | _ => true

def conts (Q : Control → Prop) : Effect Control → Prop
  | .next k | .write _ _ _ _ k | .retire _ k | .ready _ k | .reserve _ _ _ k | .emit _ k => Q k
  | .readAtom _ _ _ k => ∀ v, Q (k v)
  | .shapeOf _ k => ∀ t, Q (k t)
  | .push .. => False
  | _ => True

def formalsEqb (xs ys : Formals) := xs.length == ys.length &&
  (xs.zip ys).all fun z => passingEqb z.1.1 z.2.1 && shapeEq z.1.2 z.2.2

theorem formalsEqbSpec (xs ys : Formals) : formalsEqb xs ys = true → xs = ys := by
  induction xs generalizing ys with
  | nil => cases ys <;> simp [formalsEqb]
  | cons a xs ih =>
    cases ys with
    | nil => simp [formalsEqb]
    | cons b ys =>
      simp only [formalsEqb, List.length_cons, beq_iff_eq, Nat.succ.injEq, List.zip_cons_cons,
        List.all_cons, Bool.and_eq_true] at ih ⊢
      rintro ⟨l, ⟨p,t⟩, r⟩
      rw [Prod.ext (passingEqbSpec _ _ p) ((CapturePrefix.shapeEqSpec _ _).mp t), ih ys ⟨l,r⟩]

def instNode (own : Nat → Option (Nat × Nat)) (pc : Nat) : Node → Option Node
  | .passCallback _ r _ caps args dst => some (.eval (.call r (caps.map Argument.lend ++ args)) dst)
  | .applyCallback args dst => match own pc with
    | some (n,phi) => some (.eval (.call phi (forward n ++ args)) dst)
    | none => none
  | op => some op

def inst (g : Program) (own : Nat → Option (Nat × Nat)) (ph : List (Definition × Nat)) : Program :=
  ⟨g.functions ++ ph, fun pc => (g.code pc).bind (instNode own pc), g.receive⟩

variable (g g' : Program) (ifc : Iface)

def plainFn (fn : Nat) : Bool := match g.functions[fn]? with
  | some (_,en) => (ifc en).isNone
  | none => false

mutual
  def plainE : Expression → Bool
    | .atom _ => true
    | .call fn args => plainFn g ifc fn && plainArgs args
  def plainArg : Argument → Bool
    | .takeExpr e => plainE e
    | _ => true
  def plainArgs : List Argument → Bool
    | [] => true
    | a :: args => plainArg a && plainArgs args
end

def calleeOk (d : Definition) (en : Nat) (k : Sink) :=
  (d,en) ∈ g.functions ∧ cbdom g ifc en (incomingOf k) ∧
  match k with | .carry .. => ∃ tr, d.returns = .owned tr | _ => True

inductive RSink : Sink → Sink → Prop where
  | sCarry (fn count k k') : RSink k k' → RSink (.carry fn count k) k'
  | sArg (d en ps args slots gs outer k d' en' k') : sigEq d d' → calleeOk g ifc d en k →
      args.all (plainArg g ifc) = true → RSink k k' →
      RSink (.argument d en ps args slots gs outer k) (.argument d' en' ps args slots gs outer k')
  | sPub (k) : publicSink k = true → RSink k k

def rtop (e : Expression) (k : Sink) (e' : Expression) (k' : Sink) : Prop :=
  match e,e' with
  | .atom a, .atom a' => a = a' ∧ RSink g ifc k k'
  | .call fn args, .call fn' args' => args = args' ∧ args.all (plainArg g ifc) = true ∧
    ∃ d en d' en', g.functions[fn]? = some (d,en) ∧ g'.functions[fn']? = some (d',en') ∧
      sigEq d d' ∧ calleeOk g ifc d en k ∧ RSink g ifc k k'
  | _,_ => False

inductive RPhase : Phase → Phase → Prop where
  | pCompute (e k e' k') : rtop g g' ifc e k e' k' → RPhase (.compute e k) (.compute e' k')
  | pDeliver (v k k') : RSink g ifc k k' → RPhase (.deliver v k) (.deliver v k')
  | pGather (d en ps args slots gs outer k d' en' k') : sigEq d d' → calleeOk g ifc d en k →
      args.all (plainArg g ifc) = true → RSink g ifc k k' →
      RPhase (.gather d en ps args slots gs outer k) (.gather d' en' ps args slots gs outer k')
  | pFree (x) : callfree x = true → RPhase x x

def R (k k' : Control) := k.here = k'.here ∧ k.callers = k'.callers ∧ RPhase g g' ifc k.doing k'.doing

def pushRel (d d' : Definition) (kb kb' : Control) :=
  ∃ cf gs k k' en en' st c0 base,
    kb = ⟨⟨calleeLayout base d,c0,[],Live.empty⟩, ⟨cf,d,gs,k⟩ :: st, .atPc en⟩ ∧
    kb' = ⟨⟨calleeLayout base d',c0,[],Live.empty⟩, ⟨cf,d',gs,k'⟩ :: st, .atPc en'⟩ ∧
    calleeOk g ifc d en k ∧ RSink g ifc k k'

def effRel (now' : Control) (op op' : Effect Control) : Prop :=
  op' = .bad ∨ (∃ k1, op = .next k1 ∧ R g g' ifc k1 now') ∨
  match op, op' with
  | .next k, .next k' => R g g' ifc k k'
  | .readAtom i c e k, .readAtom i' c' e' k' => i = i' ∧ c = c' ∧ e = e' ∧ ∀ v, R g g' ifc (k v) (k' v)
  | .write i c a v k, .write i' c' a' v' k' => i = i' ∧ c = c' ∧ a = a' ∧ v = v' ∧ R g g' ifc k k'
  | .retire p k, .retire p' k' => p = p' ∧ R g g' ifc k k'
  | .shapeOf p k, .shapeOf p' k' => p = p' ∧ ∀ t, R g g' ifc (k t) (k' t)
  | .ready p k, .ready p' k' => p = p' ∧ R g g' ifc k k'
  | .reserve c d gs k, .reserve c' d' gs' k' => c = c' ∧ sigEq d d' ∧ gs = gs' ∧ R g g' ifc k k'
  | .push c d gs sl k, .push c' d' gs' sl' k' => c = c' ∧ sigEq d d' ∧ gs = gs' ∧ sl = sl' ∧
      ∀ b, pushRel g ifc d d' (k b) (k' b)
  | .pop b k, .pop b' k' => b = b' ∧ k = k'
  | .project b c d gs n fs k, .project b' c' d' gs' n' fs' k' =>
      b = b' ∧ c = c' ∧ d = d' ∧ gs = gs' ∧ n = n' ∧ fs = fs' ∧ k = k'
  | .emit e k, .emit e' k' => e = e' ∧ R g g' ifc k k'
  | .panic r, .panic r' => r = r'
  | .finish v, .finish v' => v = v'
  | _,_ => False

theorem rFree (f : Activation) (st : List Saved) (x : Phase) (h : callfree x = true) :
    R g g' ifc ⟨f,st,x⟩ ⟨f,st,x⟩ := ⟨rfl,rfl,.pFree x h⟩

theorem effRefl (now' : Control) (op : Effect Control) (h : conts (fun k => R g g' ifc k k) op) :
    effRel g g' ifc now' op op := by
  cases op <;> simp only [conts] at h
  case bad => exact .inl rfl

  all_goals right; right; simp only [sigEq, true_and, and_true, eq_self_iff_true] <;> exact h

theorem freeSame (hr : g'.receive = g.receive) (f : Activation) (st : List Saved) (x : Phase)
    (h : callfree x = true) (na : ∀ pc, x ≠ .atPc pc) : decode g ⟨f,st,x⟩ = decode g' ⟨f,st,x⟩ := by
  cases x <;> try rfl
  case atPc pc => exact (na pc rfl).elim
  case unwind => simp only [decode, unwindStep, hr]
  case capture todo _ => cases todo <;> rfl
  case validate todo _ => cases todo <;> rfl
  case jobs todo _ _ => cases todo <;> rfl
  all_goals contradiction

end Core0.GraphCallback
