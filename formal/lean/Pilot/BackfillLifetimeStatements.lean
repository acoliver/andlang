import Pilot.BackfillLifetimeProofs

set_option autoImplicit false

namespace Core0.Lifetime.Statements
open Pilot.Memory Pilot.Ownership CallGraph
open Effects (typed execute)

example : ∀ L M r, permitted L M r → plan L M r = some (expected L M r) := planExact
example : ∀ fails M log es commit,
    drain fails M log es commit = commit (log ++ es) ∨
    ∃ pre id rest, es = pre ++ .user id :: rest ∧
      (∀ e ∈ pre, failing fails e = none) ∧ fails id = true ∧
      drain fails M log es commit = .aborted (.hookPanic id) M (log ++ pre ++ [.user id]) := drainExact
example : ∀ L fails g post inv, closed L g post inv → ∀ k M log, typed inv k M →
    Effects.safe post inv (advance L fails g k M log) := progressPreservation
example : ∀ L fails g post inv, closed L g post inv → ∀ fuel k M log out, typed inv k M →
    observe fuel L fails g k M log = some out → Effects.safe post inv out := allPrefixes
example : ∀ ids x p, Destruction.legal (project (plain ids) p x) = true := plainTree
example : ∀ ids xs b, ∀ item ∈ bindings (plain ids) b xs, Destruction.legal item.2 = true := plainSlots
example : ∀ ids g post inv, Effects.closed post inv (decode g) → closed (plain ids) g post inv :=
  plainLift
example : ∀ L fails g post inv, closed L g post inv → ∀ k M log, typed inv k M →
    let es := expected L M (requestOf (decode g k))
    advance L fails g k M log = execute fails (decode g k) M (log ++ es) ∨
    ∃ pre id rest, es = pre ++ .user id :: rest ∧
      (∀ e ∈ pre, failing fails e = none) ∧ fails id = true ∧
      advance L fails g k M log = .aborted (.hookPanic id) M (log ++ pre ++ [.user id]) := orderedStep
example : ∀ L g post, closed L g post (finite L g post) := finiteClosed

end Core0.Lifetime.Statements
