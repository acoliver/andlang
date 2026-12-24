import Pilot.BackfillCallCases

set_option autoImplicit false
namespace Core0
open Pilot.Memory Pilot.Ownership CallGraph

namespace CleanupRuns

-- Each printed receive vector has one None per instruction.
def emitted (fs : List (Core2.Definition × Nat)) (code : List Node) : Program :=
  ⟨fs, code.get?, fun pc => ((List.replicate code.length none).get? pc).getD none⟩

def pair (first second : List Job) : Program :=
  emitted [(⟨[], .owned (.unit ()), [intTy, .unit (), intTy], .skip,
      .returnOwned (.atom CallCases.unit)⟩, 1), (CallCases.plain, 10)]
    [.eval (.call 0 []) .give,
     .openRegion .block 2,
     .declare 2 3,
     .eval (.atom (.lit (.int 0))) (.store (.Owner (2, [])) 4),
     .declare 0 5,
     .eval (.call 1 []) (.store (.Owner (0, [])) 6),
     .perform (.watch 1 (0, []) []) 7,
     .defer first 8,
     .defer second 9,
     .eval (.atom CallCases.unit) .give,
     .eval (.atom (.lit (.int 0))) .give]

def update : List Job := [.inspect (.copyInt (.Owner (0, []))),
    .assign (.Owner (0, [])) (.lit (.int 0))]
def release : List Job := [.touch 1, .last 1]

def run (g : Program) :=
  Effects.observe CallCases.never (decode g) 400 (CallGraph.start 0) [] []

end CleanupRuns

-- Registration order, not execution order.
def OgPairDeferOrder.g := CleanupRuns.pair CleanupRuns.update CleanupRuns.release
def OgPairDeferOrderBad.g := CleanupRuns.pair CleanupRuns.release CleanupRuns.update

namespace OgClosureLoopBad

def g : Program :=
  CleanupRuns.emitted
    [(⟨[], .owned (.unit ()), [intTy, .unit ()], .skip, .returnOwned (.atom CallCases.unit)⟩, 1),
     (CallCases.plain, 18),
     (CallCases.descriptor [(.byBorrow, intTy)] (.owned intTy), 19),
     (CallCases.descriptor [(.byTake, intTy), (.byTake, intTy)] (.owned intTy), 20),
     (CallCases.descriptor [(.byMut, intTy)] (.owned (.unit ())), 21)]
    [.eval (.call 0 []) .give,
     .openRegion .block 2,
     .declare 0 3,
     .eval (.call 1 []) (.store (.Owner (0, [])) 4),
     .perform (.watch 2 (0, []) []) 5,
     .openRegion (.iter 5 5) 6,
     .eval (.call 3 [.takeExpr (.call 2 [.lend (.Owner (0, []))]), .takeLiteral (.int 5)])
       (.test 7 14),
     .openRegion .block 8,
     .openRegion .block 9,
     .eval (.call 2 [.lend (.Owner (0, []))]) (.ignore 10),
     .fallTo 11,
     .eval (.call 4 [.lend (.Owner (0, []))]) (.ignore 12),
     .fallTo 13,
     .continueLoop,
     .fallTo 15,
     .perform (.last 2) 16,
     .perform (.last 2) 17,
     .eval (.atom CallCases.unit) .give,
     .eval (.atom (.lit (.int 0))) .give,
     .eval (.atom (.lit (.int 0))) .give,
     .eval (.atom (.lit (.int 0))) .give,
     .eval (.atom CallCases.unit) .give]

end OgClosureLoopBad

namespace CleanupRuns.Loop
open OgClosureLoopBad

def literal (z : Int) : Node := .eval (.atom (.lit (.int z))) .give

def comparisonEntry := (g.functions.get? 3).map Prod.snd

def withResult (z : Int) : Program :=
  match comparisonEntry with
  | some entry => ⟨g.functions, fun pc => if pc == entry then some (literal z) else g.code pc,
      g.receive⟩
  | none => g

end CleanupRuns.Loop
end Core0
