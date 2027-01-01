import Pilot.BackfillGraphCallbackInst

set_option autoImplicit false
namespace Core0.GraphCallback.Contracts
open Pilot.Memory Pilot.Ownership CallGraph Modular GraphForward
open Core1 (Formals Grant)
open Core2 (Definition Scope Argument Expression inputsOk)
open Effects (Effect)

theorem formals_type : ∀ a b, formalsEqb a b = true → a = b := formalsEqbSpec
theorem owned_type : ∀ r t, ownedEqb r t = true → r = .owned t := ownedEqbSpec

variable (g g' : Program) (ifc : Iface)

theorem carry_type : ∀ fn n k j, RSink g ifc k j → RSink g ifc (.carry fn n k) j := RSink.sCarry
theorem argument_type : ∀ d en ps (args : List Argument) slots gs outer k d' en' k',
    sigEq d d' → calleeOk g ifc d en k → args.all (plainArg g ifc) = true → RSink g ifc k k' →
    RSink g ifc (.argument d en ps args slots gs outer k) (.argument d' en' ps args slots gs outer k') := RSink.sArg
theorem public_type : ∀ k, publicSink k = true → RSink g ifc k k := RSink.sPub
theorem compute_type : ∀ e k e' k', rtop g g' ifc e k e' k' →
    RPhase g g' ifc (.compute e k) (.compute e' k') := RPhase.pCompute
theorem deliver_type : ∀ v k k', RSink g ifc k k' →
    RPhase g g' ifc (.deliver v k) (.deliver v k') := RPhase.pDeliver
theorem gather_type : ∀ d en ps (args : List Argument) slots gs outer k d' en' k',
    sigEq d d' → calleeOk g ifc d en k → args.all (plainArg g ifc) = true → RSink g ifc k k' →
    RPhase g g' ifc (.gather d en ps args slots gs outer k) (.gather d' en' ps args slots gs outer k') := RPhase.pGather
theorem free_type : ∀ x, callfree x = true → RPhase g g' ifc x x := RPhase.pFree

theorem r_free_type : ∀ f st x, callfree x = true → R g g' ifc ⟨f,st,x⟩ ⟨f,st,x⟩ := rFree g g' ifc
theorem refl_type : ∀ j op, conts (fun k => R g g' ifc k k) op → effRel g g' ifc j op op := effRefl g g' ifc
theorem same_type : g'.receive = g.receive → ∀ f st x, callfree x = true → (∀ p, x ≠ .atPc p) →
    decode g ⟨f,st,x⟩ = decode g' ⟨f,st,x⟩ := freeSame g g'
theorem conts_type : ∀ f st x, callfree x = true → (∀ p, x ≠ .atPc p) →
    conts (fun k => R g g' ifc k k) (decode g ⟨f,st,x⟩) := freeConts g g' ifc
theorem deliver_rel_type : ∀ f st v k k', RSink g ifc k k' → effRel g g' ifc ⟨f,st,.deliver v k'⟩
    (decode g ⟨f,st,.deliver v k⟩) (decode g' ⟨f,st,.deliver v k'⟩) := deliverRel g g' ifc
theorem call_type : ∀ fn args, plainE g ifc (.call fn args) =
    (plainFn g ifc fn && args.all (plainArg g ifc)) := plainCall g ifc
theorem lookup_type : ∀ fn, plainFn g ifc fn = true →
    ∃ d en, g.functions[fn]? = some (d,en) ∧ ifc en = none := plainLookup g ifc
theorem top_type : (∀ (fn : Nat) x, g.functions[fn]? = some x → g'.functions[fn]? = some x) →
    ∀ e k k', plainE g ifc e = true → RSink g ifc k k' → (match k with | .carry .. => False | _ => True) →
    rtop g g' ifc e k e k' := plainTop g g' ifc
theorem compute_rel_type : ∀ f st e k e' k', rtop g g' ifc e k e' k' →
    effRel g g' ifc ⟨f,st,.compute e' k'⟩ (decode g ⟨f,st,.compute e k⟩)
      (decode g' ⟨f,st,.compute e' k'⟩) := computeRel g g' ifc
theorem gather_rel_type : (∀ (fn : Nat) x, g.functions[fn]? = some x → g'.functions[fn]? = some x) →
    ∀ f st d en ps (args : List Argument) slots gs outer k d' en' k', sigEq d d' → calleeOk g ifc d en k →
    args.all (plainArg g ifc) = true → RSink g ifc k k' →
    effRel g g' ifc ⟨f,st,.gather d' en' ps args slots gs outer k'⟩
      (decode g ⟨f,st,.gather d en ps args slots gs outer k⟩)
      (decode g' ⟨f,st,.gather d' en' ps args slots gs outer k'⟩) := gatherRel g g' ifc

theorem inputs_type : ∀ P C d d' gs, sigEq d d' → inputsOk P C d' gs → inputsOk P C d gs := inputsSig
theorem push_type : ∀ J post exit c d gs sl (kf : Nat → Control) c' d' gs' sl' (kf' : Nat → Control) F,
    (c = c' ∧ sigEq d d' ∧ gs = gs' ∧ sl = sl' ∧ ∀ b, pushRel g ifc d d' (kf b) (kf' b)) →
    obligation g' disj post exit J (.push c' d' gs' sl' kf') F →
    obligation g (D10 g ifc) post exit (lifted g g' ifc J) (.push c d gs sl kf) F := liftPush g g' ifc
theorem lift_type : ∀ (J : Pred) post exit j op op' F, effRel g g' ifc j op op' → J j F →
    obligation g' disj post exit J op' F → obligation g (D10 g ifc) post exit (lifted g g' ifc J) op F :=
  GraphCallback.lift g g' ifc

variable (own : Nat → Option (Nat × Nat)) (ph : List (Definition × Nat))
theorem fun_type : ∀ (n : Nat) x, g.functions[n]? = some x → (inst g own ph).functions[n]? = some x :=
  instFun g own ph
theorem rec_type : (inst g own ph).receive = g.receive := instRec g own ph
theorem lends_type : ∀ (l : List access), (l.map Argument.lend).all (plainArg g ifc) = true := lendsPlain g ifc
theorem forward_type : ∀ n (args : List Argument), args.all (plainArg g ifc) = true →
    (forward n ++ args).all (plainArg g ifc) = true := forwardPlain g ifc
theorem node_type : ∀ f st (op : Node), (match op with
    | .passCallback .. | .applyCallback .. => False
    | .eval e _ => plainE g ifc e = true
    | _ => True) → conts (fun k => R g (inst g own ph) ifc k k) (nodeStep f st op) := nodeConts g ifc own ph
theorem at_type : ∀ f st pc fif, cbrow g ifc own ph fif pc = true → fcb g ifc fif (incoming st) →
    effRel g (inst g own ph) ifc ⟨f,st,.atPc pc⟩ (decode g ⟨f,st,.atPc pc⟩)
      (decode (inst g own ph) ⟨f,st,.atPc pc⟩) := atRel g ifc own ph

end Core0.GraphCallback.Contracts
