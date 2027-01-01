import Pilot.BackfillDeferredExamples

/- These checks keep the translated theorem contracts and every named Rocq
   example available to an independent Lean build. -/

set_option autoImplicit false

example (reached : List (List Core0.Deferred.Action)) (r : Core0.Exit.Region Core0.Deferred.Action) :
    (Core0.Deferred.build r reached).actions = reached.reverse.join ++ r.actions :=
  Core0.Deferred.lifo reached r

example {ls : Pilot.Ownership.loans} {f g : Core0.Facts}
    {a : Core0.Deferred.Action} {m : Pilot.Memory.Store}
    (h : Core0.Deferred.Enabled ls f a g) (hm : Core0.Matches f m) :
    ∃ n, Core0.Deferred.perform m (ls, a) = some n ∧ Core0.Matches g n :=
  Core0.Deferred.actionSound h hm

example {f g : Core0.Facts} {work : Core0.Exit.Jobs Core0.Deferred.Action}
    (h : Core0.Deferred.Checked f work g) (m : Pilot.Memory.Store)
    (hm : Core0.Matches f m) :
    ∃ n, Core0.Deferred.execute m work = some n ∧ Core0.Matches g n :=
  Core0.Deferred.executeSound h m hm

example :
    (∀ reached r, (Core0.Deferred.build r reached).actions = reached.reverse.join ++ r.actions) ∧
    (∀ j s saved work ls t f g m,
      Core0.Exit.route j s saved = some (work, ls, t) →
      Core0.Deferred.Checked f work g → Core0.Matches f m →
      ∃ n, Core0.Deferred.leave j s saved m = some (n, ls, t) ∧ Core0.Matches g n) :=
  Core0.Deferred.deferSafety
