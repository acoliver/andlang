import Pilot.BackfillCapturePrefix

set_option autoImplicit false

namespace Core0.CapturePrefix.Statements
open Pilot.Memory Pilot.Ownership CallGraph
open Core1 (Formals)

example : ∀ t u : Ty, shapeEq t u = true ↔ t = u := shapeEqSpec
example (ps qs : Formals) (i : Nat) : agreesAt ps qs i =
    (∃ p t m, ps[i]? = some (p,t) ∧ qs[i]? = some (p,t) ∧ Core1.loanMode p = some m) := rfl
example : ∀ n ps qs, capturePrefix n ps qs = true ↔ ∀ i, i < n → agreesAt ps qs i := capturePrefixSpec
example : ∀ n ps qs, capturePrefix n ps qs = true → n ≤ ps.length ∧ n ≤ qs.length := prefixLengths
example : ∀ n (ps qs xs ys : Formals), n ≤ ps.length → n ≤ qs.length →
    capturePrefix n (ps ++ xs) (qs ++ ys) = capturePrefix n ps qs := prefixSuffixes
example : ∀ n ps qs args, capturePrefix n ps qs = true ↔
    ∀ i, i < n → (forward n ++ args)[i]? = some (.lend (.Via i [])) ∧ agreesAt ps qs i := forwardedSlots
example : ∀ (g : Program) f stack body (recv fn : Nat) caps args dst (d : Core2.Definition) entry
    (lifted : Core2.Definition) target, g.functions[recv]? = some (d,entry) →
    g.functions[fn]? = some (lifted,target) →
    (dispatchNode g f stack (.passCallback body recv fn caps args dst) =
      .next ⟨f, stack, .compute (.call recv (caps.map Core2.Argument.lend ++ args)) (.carry fn caps.length dst)⟩ ↔
    publicSink dst = true ∧ ownedSignature d = true ∧ ownedSignature lifted = true ∧
    (∀ i, i < caps.length → agreesAt d.parameters lifted.parameters i) ∧
    receiverOk g caps.length body entry = true) := passageIff
example : mixed = [(.byBorrow,intTy), (.byMut,.record intTy (.record (.unit ()) intTy))] := rfl
example : capturePrefix 2 (mixed ++ [(.byTake,intTy)])
    (mixed ++ [(.byBorrow,.unit ()), (.byTake,intTy)]) = true := mixedSuffixes
example : capturePrefix 0 [] mixed = true ∧ capturePrefix 2 [(.byBorrow,intTy)] mixed = false ∧
    capturePrefix 2 mixed [(.byBorrow,intTy)] = false ∧ capturePrefix 3 mixed mixed = false ∧
    capturePrefix 3 (mixed ++ [(.byTake,intTy)]) (mixed ++ [(.byTake,intTy)]) = false := boundaryCases
example : let shared : Formals := [(.byBorrow,intTy), (.byBorrow,.record intTy (.record (.unit ()) intTy))]
    capturePrefix 2 mixed shared = false ∧ capturePrefix 2 shared mixed = false ∧
    capturePrefix 2 mixed [(.byBorrow,intTy), (.byMut,.record intTy (.record intTy intTy))] = false := laterMismatch

end Core0.CapturePrefix.Statements
