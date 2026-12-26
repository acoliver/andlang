import Pilot.BackfillGraphCallbackSim

set_option autoImplicit false
namespace Core0.GraphCallback
open Pilot.Memory Pilot.Ownership CallGraph Modular GraphForward
open Effects (Effect)
open Core1 (Grant Formals)
open Core2 (Scope Definition Argument Expression inputsOk calleeLayout)
variable (g g' : Program) (ifc : Iface)

set_option maxHeartbeats 3000000 in
theorem freeConts (f : Activation) (st : List Saved) (x : Phase)
    (h : callfree x = true) (na : ∀ pc, x ≠ .atPc pc) :
    conts (fun k => R g g' ifc k k) (decode g ⟨f,st,x⟩) := by
  cases x <;> try contradiction
  case atPc pc => exact (na pc rfl).elim
  case' capture todo _ => cases todo
  case' validate todo _ => cases todo
  case' jobs todo _ _ => cases todo
  all_goals
    simp only [callfree] at h
    simp only [decode, unwindStep, handStep, returnStep, select, selectWith]
    repeat' split
    all_goals simp only [conts] <;> intros <;> apply rFree <;> first | exact h | rfl

theorem deliverRel (f : Activation) (st : List Saved) (v : Value) (k k' : Sink)
    (h : RSink g ifc k k') : effRel g g' ifc ⟨f,st,.deliver v k'⟩
    (decode g ⟨f,st,.deliver v k⟩) (decode g' ⟨f,st,.deliver v k'⟩) := by
  cases h with
  | sCarry fn n k k' r => exact .inr (.inl ⟨⟨f,st,.deliver v k⟩,rfl,rfl,rfl,.pDeliver _ _ _ r⟩)
  | sArg d en ps args slots gs outer k d' en' k' s ok pl r =>
    right; right
    exact ⟨rfl,rfl,.pGather _ _ _ _ _ _ _ _ _ _ _ s ok pl r⟩
  | sPub k pub =>
    simp only [decode]
    apply effRefl
    cases k <;> try contradiction
    all_goals
      simp only [deliverStep]
      repeat' split
      all_goals simp only [conts] <;> intros <;> apply rFree <;> rfl

theorem plainCall (fn : Nat) (args : List Argument) : plainE g ifc (.call fn args) =
    (plainFn g ifc fn && args.all (plainArg g ifc)) := by
  have eq : plainArgs g ifc args = args.all (plainArg g ifc) := by
    induction args with
    | nil => rw [plainArgs]; rfl
    | cons a l ih => rw [plainArgs, List.all_cons, ih]
  rw [plainE, eq]

theorem plainLookup (fn : Nat) (h : plainFn g ifc fn = true) :
    ∃ d en, g.functions[fn]? = some (d,en) ∧ ifc en = none := by
  unfold plainFn at h
  split at h
  · rename_i d en he
    exact ⟨d,en,he,Option.isNone_iff_eq_none.mp h⟩
  · contradiction

theorem plainTop (hf : ∀ (fn : Nat) x, g.functions[fn]? = some x → g'.functions[fn]? = some x)
    (e : Expression) (k k' : Sink) (pl : plainE g ifc e = true) (r : RSink g ifc k k')
    (nc : match (generalizing := false) k with | .carry .. => False | _ => True) : rtop g g' ifc e k e k' := by
  cases e with
  | atom a => exact ⟨rfl,r⟩
  | call fn args =>
    rw [plainCall, Bool.and_eq_true] at pl
    obtain ⟨d,en,l,i⟩ := plainLookup g ifc fn pl.1
    refine ⟨rfl,pl.2,d,en,d,en,l,hf _ _ l,⟨rfl,rfl⟩,⟨List.mem_iff_getElem?.mpr ⟨fn,l⟩,?_,?_⟩,r⟩
    · simp [cbdom, i, fcb]
    · cases k <;> first | contradiction | trivial

theorem computeRel (f : Activation) (st : List Saved) (e : Expression) (k : Sink)
    (e' : Expression) (k' : Sink) (h : rtop g g' ifc e k e' k') :
    effRel g g' ifc ⟨f,st,.compute e' k'⟩ (decode g ⟨f,st,.compute e k⟩)
      (decode g' ⟨f,st,.compute e' k'⟩) := by
  cases e <;> cases e' <;> try contradiction
  · obtain ⟨rfl,r⟩ := h
    right; right
    exact ⟨rfl,rfl,rfl,fun v => ⟨rfl,rfl,.pDeliver v _ _ r⟩⟩
  · obtain ⟨rfl,pl,d,en,d',en',l,l',s,ok,r⟩ := h
    simp only [decode, computeStep, l, l', ← s.1]
    split
    · exact .inl rfl
    · right; right
      exact ⟨rfl,s,rfl,rfl,rfl,.pGather _ _ _ _ _ _ _ _ _ _ _ s ok pl r⟩

set_option maxHeartbeats 3000000 in
theorem gatherRel (hf : ∀ (fn : Nat) x, g.functions[fn]? = some x → g'.functions[fn]? = some x)
    (f : Activation) (st : List Saved) (d : Definition) (en : Nat) (ps : Formals) (args : List Argument)
    (slots : Store) (gs : List (Option Grant)) (outer : Scope) (k : Sink) (d' : Definition) (en' : Nat)
    (k' : Sink) (s : sigEq d d') (ok : calleeOk g ifc d en k) (pl : args.all (plainArg g ifc) = true)
    (r : RSink g ifc k k') : effRel g g' ifc ⟨f,st,.gather d' en' ps args slots gs outer k'⟩
      (decode g ⟨f,st,.gather d en ps args slots gs outer k⟩)
      (decode g' ⟨f,st,.gather d' en' ps args slots gs outer k'⟩) := by
  cases ps with
  | nil =>
    cases args with
    | cons => exact .inl rfl
    | nil =>
      simp only [decode, gatherStep, ← s.2]
      have push : ∀ (a b : Sink), calleeOk g ifc d en a → RSink g ifc a b →
          ∀ base, pushRel g ifc d d'
            ⟨⟨calleeLayout base d,Core2.calleeScope (guarded f outer) gs,[],Live.empty⟩,
              ⟨rescope f outer,d,gs,a⟩ :: st,.atPc en⟩
            ⟨⟨calleeLayout base d',Core2.calleeScope (guarded f outer) gs,[],Live.empty⟩,
              ⟨rescope f outer,d',gs,b⟩ :: st,.atPc en'⟩ := by
        intro a b c h base
        exact ⟨_,_,_,_,_,_,_,_,base,rfl,rfl,c,h⟩
      cases r with
      | sCarry fn count a b h =>
        obtain ⟨t,eq⟩ := ok.2.2
        rw [eq]
        cases k' <;> first | left; rfl | right; right; exact ⟨rfl,s,rfl,rfl,push _ _ ok (.sCarry _ _ _ _ h)⟩
      | sArg _ _ _ _ _ _ _ _ _ _ _ u c p h =>
        cases d.returns <;> first | left; rfl | right; right; exact ⟨rfl,s,rfl,rfl,push _ _ ok (.sArg _ _ _ _ _ _ _ _ _ _ _ u c p h)⟩
      | sPub a pub =>
        cases d.returns <;> cases k <;> first | left; rfl | right; right; exact ⟨rfl,s,rfl,rfl,push _ _ ok (.sPub _ pub)⟩
  | cons p ps =>
    obtain ⟨pm,t⟩ := p
    cases args with
    | nil => cases pm <;> exact .inl rfl
    | cons a args =>
      rw [List.all_cons, Bool.and_eq_true] at pl
      have ar := RSink.sArg d en ps args slots gs outer _ _ en' _ s ok pl.2 r
      cases pm <;> cases a <;> first
        | left; rfl
        | right; right; exact ⟨rfl,rfl,.pGather _ _ _ _ _ _ _ _ _ _ _ s ok pl.2 r⟩
        | right; right; refine ⟨rfl,rfl,.pCompute _ _ _ _ (plainTop g g' ifc hf _ _ _ ?_ ar trivial)⟩
          first | rw [plainE] | simpa only [plainArg] using pl.1

end Core0.GraphCallback
