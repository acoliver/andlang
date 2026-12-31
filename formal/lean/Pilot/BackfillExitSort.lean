import Pilot.BackfillExitStatements

namespace Core0.Exit.Lifted
open Pilot.Ownership PLift

set_option autoImplicit false
universe u

-- List and Prod need a Type. Keep the action binder itself in the source sort.
abbrev Region (A : Sort u) := Core0.Exit.Region (PLift A)
abbrev Stack (A : Sort u) := Core0.Exit.Stack (PLift A)
abbrev Jobs (A : Sort u) := Core0.Exit.Jobs (PLift A)

variable {A : Sort u} {j : Jump} {s out keep : Stack A} {t : Target}

theorem splitExact : splitExit j s = some (out,keep,t) ↔ Exits j s out keep t :=
  Core0.Exit.splitExact

theorem partition (e : Exits j s out keep t) : s = out ++ keep :=
  Core0.Exit.partition e

theorem drainedOnce (saved : loans) (out keep : Stack A) :
    (drain saved keep out : Jobs A).map Prod.snd = out.bind Core0.Exit.Region.actions :=
  Core0.Exit.drainedOnce saved out keep

theorem liveAppend (a b : Stack A) : liveLoans (a ++ b) = liveLoans a ++ liveLoans b :=
  Core0.Exit.liveAppend a b

theorem retains (saved : loans) (out keep : Stack A) (ls : loans) (a : A)
    (h : (ls,up a) ∈ drain saved keep out) :
    ∃ pre, ls = pre ++ (liveLoans keep ++ saved) :=
  Core0.Exit.retains saved out keep ls (up a) h

theorem exitSafety (saved : loans) (h : splitExit j s = some (out,keep,t)) :
    Exits j s out keep t ∧ s = out ++ keep ∧
    (drain saved keep out).map Prod.snd = out.bind Core0.Exit.Region.actions ∧
    ∀ ls (a : A), (ls,up a) ∈ drain saved keep out →
      ∃ pre, ls = pre ++ (liveLoans keep ++ saved) := by
  obtain ⟨e, part, once, live⟩ := Core0.Exit.exitSafety saved h
  exact ⟨e, part, once, fun ls a => live ls (up a)⟩

theorem noIteration (stack : Stack A) :
    nearest stack = none ↔ ∀ r ∈ stack, r.kind = .block :=
  Core0.Exit.noIteration stack

theorem routing (jump : Jump) (stack : Stack A) :
    splitExit jump stack = destination jump stack :=
  Core0.Exit.routing jump stack

theorem exitsExact : Exits j s out keep t ↔ destination j s = some (out,keep,t) :=
  Core0.Exit.exitsExact

theorem annotated (saved : loans) (keep out : Stack A) :
    out.foldr annotate (liveLoans keep ++ saved,[]) =
    (liveLoans (out ++ keep) ++ saved,drain saved keep out) :=
  Core0.Exit.annotated saved keep out

theorem routeExact (jump : Jump) (stack : Stack A) (saved : loans) :
    route jump stack saved = (destination jump stack).map fun (o,k,dest) =>
      ((o.foldr annotate (liveLoans k ++ saved,[])).2,liveLoans k ++ saved,dest) :=
  Core0.Exit.routeExact jump stack saved

section
open Examples

private def outer : loans := [(.Shared,(1,[]))]
private def savedLoans : loans := [(.Shared,(2,[]))]
private def block (p : True) : Region True := ⟨.block,loan,[up p,up p]⟩
private def nested (p : True) : Stack True :=
  [block p, ⟨.block,[],[]⟩, ⟨.iter 4 5,[],[up p]⟩, ⟨.iter 8 9,outer,[up p]⟩]

-- The nearest loop drains. The outer loop contributes loans but no jobs.
private def throughLoop (p : True) : Jobs True :=
  [(loan ++ outer ++ savedLoans,up p), (loan ++ outer ++ savedLoans,up p),
   (outer ++ savedLoans,up p)]

theorem proofRoutes (p : True) :
    route .next (nested p) savedLoans =
      some (throughLoop p,outer ++ savedLoans,.go 4) ∧
    route (.brk (intVal 6)) (nested p) savedLoans =
      some (throughLoop p,outer ++ savedLoans,.leaveLoop 5 (intVal 6)) ∧
    route (.ret unitVal) (nested p) savedLoans =
      some (throughLoop p ++ [(outer ++ savedLoans,up p)],savedLoans,.leaveFn unitVal) ∧
    route (.fall 7) (nested p) [] =
      some ([(loan ++ outer,up p),(loan ++ outer,up p)],outer,.go 7) :=
  ⟨rfl,rfl,rfl,rfl⟩

theorem noHandler (p : True) :
    route .next [block p] savedLoans = none ∧
    route (.brk unitVal) [block p] [] = none ∧
    route (.fall 7) ([⟨.block,loan,[]⟩] : Stack False) savedLoans =
      some ([],savedLoans,.go 7) := ⟨rfl,rfl,rfl⟩

-- Distinct ordinary actions make order observable despite proof irrelevance.
theorem ordinaryReturn :
    let lifted : Stack Nat := frames.map fun r => ⟨r.kind,r.held,r.actions.map up⟩
    route (.ret unitVal) lifted [] =
      some ([(loan ++ loan,up 1),(loan,up 2),(loan,up 3)],[],.leaveFn unitVal) := rfl

end
end Core0.Exit.Lifted
