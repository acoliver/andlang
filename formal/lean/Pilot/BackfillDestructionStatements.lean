import Pilot.BackfillDestruction

set_option autoImplicit false

namespace Core0.Destruction
open Pilot.Memory

example : ∀ t k, ∃ out rest,
    tick (t :: k) = some (out, rest) ∧ cost (t :: k) = cost rest + 1 ∧
      (t :: k).bind meaning = out ++ rest.bind meaning := tickExact

example : ∀ fuel todo, cost todo = fuel →
    execute fuel todo = some (todo.bind meaning) := runExact

example : ∀ bs k,
    (bs.foldl push k).bind meaning = expected bs ++ k.bind meaning := buildOrder

example : ∀ bs,
    execute (cost (schedule bs)) (schedule bs) = some (expected bs) := scopeOrder

example : ∀ old new, legal old = true → full new = true →
    assign (some (old, new)) = some (Event.evaluated :: order old ++ [.install], new) := assignOrder

example : ∀ slots m work n, Deferred.execute m work = some n →
    (slots n).all (fun b => legal b.2) = true →
    closeRegion slots m work = some (expected (slots n)) := afterDefers

example : ∀ slots m work n, Deferred.execute m work = some n →
    (slots n).all (fun b => legal b.2) = true →
    closeRegion slots m work = some (expected (slots n)) := destructionOrder.1

example : ∀ bs,
    execute (cost (schedule bs)) (schedule bs) = some (expected bs) :=
  destructionOrder.2.1

example : ∀ old new, legal old = true → full new = true →
    assign (some (old, new)) = some (Event.evaluated :: order old ++ [.install], new) :=
  destructionOrder.2.2

example : ∀ x, full x = true → Justified true x (order x) := fullTrace
example : ∀ x, legal x = true → Justified false x (order x) := legalTrace

end Core0.Destruction
