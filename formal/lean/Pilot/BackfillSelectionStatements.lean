import Pilot.BackfillUsize

set_option autoImplicit false

namespace Core0.Selection.Statements
open Pilot.Memory Pilot.Ownership CallGraph CallCases LastCases

example : ∀ (t : Ty) (fs : path), fs ∈ elements t → getFields fs t = some intTy := elementInt

example : ∀ (bind : Nat → place → path → Job) (n : Nat) (p : place) (i q : Nat)
    (t : Ty) (go : Phase → Control),
    match selectWith bind n p i q t go with
    | .panic r => Panics.defined r ∧ r = .badIndex i (elements t).length
    | .next k => i < (elements t).length ∧
        ∃ fs, (elements t)[i]? = some fs ∧ getFields fs t = some intTy ∧
          k = go (.jobs [bind n p fs] [] (.atPc q))
    | _ => False := selectionFor

example : ∀ (n : Nat) (p : place) (i q : Nat) (t : Ty) (go : Phase → Control),
    match select n p i q t go with
    | .panic r => Panics.defined r ∧ r = .badIndex i (elements t).length
    | .next k => i < (elements t).length ∧
        ∃ fs, (elements t)[i]? = some fs ∧ getFields fs t = some intTy ∧
          k = go (.jobs [.watch n p fs] [] (.atPc q))
    | _ => False := selectionExact

example : ∀ (n : Nat) (p : place) (i q : Nat) (t : Ty) (go : Phase → Control),
    select n p i q t go = .panic (.badIndex i (elements t).length) ↔
      (elements t).length ≤ i := Usize.boundsIff

example : certified first (fun v F => v = .int 7 ∧ F = full) 0 full := firstChecks
example : ∀ post : Value → Facts → Prop, ¬ certified conflict post 0 pairFacts := indexedBad
example : run dynamic never (input 1) = some (.done (.int 4) moved [.user 9]) := selectsSecond
example : run dynamic never (input 2) = some (.aborted (.badIndex 2 2) moved []) := atLength
example : run dynamic never (input (-1)) = some .wrong := malformedSigned
example : run dynamic never (input 18446744073709551615) =
    some (.aborted (.badIndex 18446744073709551615 2) moved []) := convertedMax

end Core0.Selection.Statements
