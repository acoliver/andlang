import Pilot.BackfillExitSort

namespace Core0.Exit.Contracts
open Pilot.Ownership

set_option autoImplicit false
universe u

variable {A : Sort u}

theorem splitExact {j : Core0.Exit.Jump} {s out keep : Core0.Exit.Stack (PLift A)}
    {t : Core0.Exit.Target} :
    Core0.Exit.splitExit j s = some (out,keep,t) ↔ Core0.Exit.Exits j s out keep t :=
  Core0.Exit.Lifted.splitExact

theorem partition {j : Core0.Exit.Jump} {s out keep : Core0.Exit.Stack (PLift A)}
    {t : Core0.Exit.Target} (e : Core0.Exit.Exits j s out keep t) :
    s = out ++ keep :=
  Core0.Exit.Lifted.partition e

theorem drainedOnce (saved : loans) (out keep : Core0.Exit.Stack (PLift A)) :
    (Core0.Exit.drain saved keep out).map Prod.snd =
      out.bind Core0.Exit.Region.actions :=
  Core0.Exit.Lifted.drainedOnce saved out keep

theorem liveAppend (a b : Core0.Exit.Stack (PLift A)) :
    Core0.Exit.liveLoans (a ++ b) = Core0.Exit.liveLoans a ++ Core0.Exit.liveLoans b :=
  Core0.Exit.Lifted.liveAppend a b

theorem retains (saved : loans) (out keep : Core0.Exit.Stack (PLift A))
    (ls : loans) (a : A)
    (h : (ls,PLift.up a) ∈ Core0.Exit.drain saved keep out) :
    ∃ pre, ls = pre ++ (Core0.Exit.liveLoans keep ++ saved) :=
  Core0.Exit.Lifted.retains saved out keep ls a h

theorem exitSafety {j : Core0.Exit.Jump} (s : Core0.Exit.Stack (PLift A))
    (saved : loans) (out keep : Core0.Exit.Stack (PLift A))
    (t : Core0.Exit.Target)
    (h : Core0.Exit.splitExit j s = some (out,keep,t)) :
    Core0.Exit.Exits j s out keep t ∧ s = out ++ keep ∧
    (Core0.Exit.drain saved keep out).map Prod.snd = out.bind Core0.Exit.Region.actions ∧
    ∀ ls (a : A), (ls,PLift.up a) ∈ Core0.Exit.drain saved keep out →
      ∃ pre, ls = pre ++ (Core0.Exit.liveLoans keep ++ saved) :=
  Core0.Exit.Lifted.exitSafety saved h

theorem noIteration (stack : Core0.Exit.Stack (PLift A)) :
    Core0.Exit.nearest stack = none ↔
      ∀ r ∈ stack, r.kind = Core0.Exit.Boundary.block :=
  Core0.Exit.Lifted.noIteration stack

theorem routing (jump : Core0.Exit.Jump) (stack : Core0.Exit.Stack (PLift A)) :
    Core0.Exit.splitExit jump stack = Core0.Exit.destination jump stack :=
  Core0.Exit.Lifted.routing jump stack

theorem exitsExact {j : Core0.Exit.Jump} {s out keep : Core0.Exit.Stack (PLift A)}
    {t : Core0.Exit.Target} :
    Core0.Exit.Exits j s out keep t ↔
      Core0.Exit.destination j s = some (out,keep,t) :=
  Core0.Exit.Lifted.exitsExact

theorem annotated (saved : loans) (keep out : Core0.Exit.Stack (PLift A)) :
    out.foldr Core0.Exit.annotate (Core0.Exit.liveLoans keep ++ saved,[]) =
      (Core0.Exit.liveLoans (out ++ keep) ++ saved,
        Core0.Exit.drain saved keep out) :=
  Core0.Exit.Lifted.annotated saved keep out

theorem routeExact (jump : Core0.Exit.Jump) (stack : Core0.Exit.Stack (PLift A))
    (saved : loans) :
    Core0.Exit.route jump stack saved =
      (Core0.Exit.destination jump stack).map fun (out,keep,dest) =>
        ((out.foldr Core0.Exit.annotate
          (Core0.Exit.liveLoans keep ++ saved,[])).2,
          Core0.Exit.liveLoans keep ++ saved,dest) :=
  Core0.Exit.Lifted.routeExact jump stack saved

end Core0.Exit.Contracts
