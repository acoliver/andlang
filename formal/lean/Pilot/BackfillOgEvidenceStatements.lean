import Pilot.BackfillOgData

set_option autoImplicit false

namespace Core0.OgData.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphNames GraphJobs GraphCallback GraphHandoff

def row (pc : Nat) (facts : Facts) (levels : List LJ) (names : snm := (([],[]),[])) : Row8 :=
  (((pc,facts),levels),names)

def block (jobs : List Job) : LJ := (.lOpen .block, jobs)
def off : Fact := .int false
def onBit : Fact := .int true
def hole : Fact := .unit false
def emptyPair : Fact := .record off off
def fullPair : Fact := .record onBit onBit

def calleeRows : List Row8 := [row 1 [fullPair] [],row 2 [fullPair] [block []]]

theorem moved_evidence_eq : OgMoved.evidence = [calleeRows,
    [row 3 [emptyPair,off,off] [], row 4 [emptyPair,off,off] [block []],
     row 5 [emptyPair,off,off] [block [.retireLocal 0]], row 6 [fullPair,off,off] [block [.retireLocal 0]],
     row 7 [fullPair,off,off] [block [.retireLocal 1, .retireLocal 0]], row 8 [emptyPair,onBit,off] [block [.retireLocal 1, .retireLocal 0]],
     row 9 [emptyPair,onBit,off] [block [.retireLocal 2, .retireLocal 1, .retireLocal 0]]]] := rfl

def outer : LJ := block [.retireLocal 1, .retireLocal 0]
def iter8 : LJ := (.lOpen (.iter 8 8),[])
def readyPair : Facts := [fullPair,onBit]
def takenPair : Facts := [emptyPair,onBit]

def beforeTest : List Row8 :=
  [row 3 [emptyPair,off] [], row 4 [emptyPair,off] [block []], row 5 [emptyPair,off] [block [.retireLocal 0]],
   row 6 [fullPair,off] [block [.retireLocal 0]], row 7 [fullPair,off] [outer], row 8 readyPair [outer]]

theorem branch_evidence_eq : OgBranchMoved.evidence = [calleeRows,
    beforeTest ++ [row 9 readyPair [outer], row 12 readyPair [outer],
      row 10 readyPair [block [],outer], row 13 takenPair [outer],
      row 11 takenPair [block [],outer], row 12 takenPair [outer]], [row 14 [off,onBit] []]] := rfl

theorem loop_evidence_eq : OgLoopMoved.evidence = [calleeRows,
    beforeTest ++ [row 9 readyPair [iter8,outer], row 10 readyPair [iter8,outer],
      row 14 readyPair [iter8,outer], row 11 readyPair [block [],iter8,outer], row 15 readyPair [outer],
      row 12 takenPair [block [],iter8,outer], row 13 takenPair [iter8,outer], row 8 takenPair [outer],
      row 9 takenPair [iter8,outer], row 10 takenPair [iter8,outer], row 14 takenPair [iter8,outer],
      row 11 takenPair [block [],iter8,outer], row 15 takenPair [outer]], [row 16 [off,onBit] []]] := rfl

def firstView (slot : Nat) : snm := (([(1,.loan (.loc (slot,[])))],[(1,[])]),[])

theorem reassign_evidence_eq : OgPairReassignBad.evidence =
    [[row 1 [off,hole,off] [], row 2 [off,hole,off] [block []], row 3 [off,hole,off] [block [.retireLocal 2]],
      row 4 [off,hole,onBit] [block [.retireLocal 2]], row 5 [off,hole,onBit] [block [.retireLocal 0, .retireLocal 2]],
      row 6 [onBit,hole,onBit] [block [.retireLocal 0, .retireLocal 2]], row 7 [onBit,hole,onBit] [block [.retireLocal 0, .retireLocal 2]] (firstView 2),
      row 8 [onBit,hole,onBit] [block [.retireLocal 0, .retireLocal 2]] (firstView 0)], [row 13 [] []], [row 14 [off] []]] := rfl

theorem alias_evidence_eq : OgPairAliasBad.evidence =
    [[row 1 [off,hole,hole,off] [], row 2 [off,hole,hole,off] [block []],
      row 3 [off,hole,hole,off] [block [.retireLocal 3]], row 4 [off,hole,hole,onBit] [block [.retireLocal 3]],
      row 5 [off,hole,hole,onBit] [block [.retireLocal 0, .retireLocal 3]], row 6 [onBit,hole,hole,onBit] [block [.retireLocal 0, .retireLocal 3]],
      row 7 [onBit,hole,hole,onBit] [block [.retireLocal 0, .retireLocal 3]] (firstView 3),
      row 8 [onBit,hole,hole,onBit] [block [.retireLocal 0, .retireLocal 3]] (firstView 0),
      row 9 [onBit,hole,hole,onBit] [block [.retireLocal 0, .retireLocal 3]]
        (([(1,.loan (.loc (0,[]))),(2,.loan (.loc (0,[])))],[(2,[]),(1,[])]),[]),
      row 10 [onBit,hole,hole,onBit] [block [.retireLocal 0, .retireLocal 3]]
        (([(1,.loan (.loc (3,[]))),(2,.loan (.loc (0,[])))],[(1,[]),(2,[])]),[])],
     [row 18 [] []], [row 19 [off] []]] := rfl

theorem field_evidence_eq : OgPairFieldsBad.evidence =
    [[row 1 [emptyPair,hole,off] [], row 2 [emptyPair,hole,off] [block []],
      row 3 [emptyPair,hole,off] [block [.retireLocal 2]], row 4 [emptyPair,hole,onBit] [block [.retireLocal 2]],
      row 5 [emptyPair,hole,onBit] [block [.retireLocal 0, .retireLocal 2]], row 6 [.record onBit off,hole,onBit] [block [.retireLocal 0, .retireLocal 2]],
      row 7 [fullPair,hole,onBit] [block [.retireLocal 0, .retireLocal 2]], row 8 [fullPair,hole,onBit] [block [.retireLocal 0, .retireLocal 2]]
        (([(1,.loan (.loc (0,[.Fst])))],[(1,[])]),[])], [row 13 [] []], [row 14 [off] []]] := rfl

def tagFact (live : Bool) (payload : Fact) : Fact := .record (.int live) (.record (.unit live) payload)

def tagStart (payload : Fact) : List Row8 :=
  [row 1 [tagFact false payload,hole] [], row 2 [tagFact false payload,hole] [block []],
   row 3 [tagFact false payload,hole] [block [.retireLocal 0]]]

def tagRow (pc : Nat) (payload : Fact) (nested : Bool := false) (names : snm := (([],[]),[])) : Row8 :=
  row pc [tagFact true payload,hole] (if nested then [block [],block [.retireLocal 0]] else [block [.retireLocal 0]]) names

theorem payload_evidence_eq : OgPairCopyPayloadBad.evidence =
    [tagStart off ++ [tagRow 4 onBit, tagRow 5 onBit, tagRow 6 onBit, tagRow 13 onBit,
      tagRow 7 onBit true, tagRow 14 onBit,
      tagRow 8 onBit true (([(2,.loan (.loc (0,[.Snd,.Snd])))],[(2,[])]),[]), tagRow 15 onBit],
     [row 16 [] []], [row 17 [tagFact false off] []]] := rfl

def armRows (otherBlock : Bool) : List Row8 :=
  tagStart emptyPair ++ [tagRow 4 fullPair, tagRow 5 fullPair, tagRow 6 fullPair, tagRow 7 fullPair,
    tagRow 18 fullPair, tagRow 8 fullPair true, tagRow 19 fullPair otherBlock,
    tagRow 9 fullPair true (([(2,.loan (.loc (0,[.Snd,.Snd])))],[(2,[.Fst])]),[]),
    tagRow 20 fullPair, tagRow 10 fullPair true
      (([(2,.loan (.loc (0,[.Snd,.Snd]))),(3,.loan (.loc (0,[.Snd,.Snd])))],[(3,[.Snd]),(2,[.Fst])]),[]),
    tagRow 21 fullPair, tagRow 22 fullPair]

theorem arm_evidence_eq : OgPairMatchArmBad.evidence =
    [armRows true ++ [tagRow 23 fullPair, tagRow 24 fullPair],
     [row 25 [] []], [row 26 [tagFact false emptyPair] []]] := rfl

theorem pattern_evidence_eq : OgPairPatternBad.evidence =
    [armRows false, [row 23 [] []], [row 24 [tagFact false emptyPair] []]] := rfl

-- The emitted requests are separate from the universal validate10 claims.
def request (ifc : Iface) (own : Nat → Option (Nat × Nat)) (ph : List (Core2.Definition × Nat))
    (top : List Row8) (start : Facts) (result : Ty) (after : Facts) : Prop :=
  (ifc,own,ph,top,start,result,after) = (fun _ => none,fun _ => none,[],[row 0 [] []],[],.unit (),[])

theorem moved_request_eq : request OgMoved.ifc OgMoved.own OgMoved.ph OgMoved.main_rows OgMoved.start OgMoved.result OgMoved.after := rfl
theorem moved_verdict_type : validate11 OgMoved.g OgMoved.ifc OgMoved.own OgMoved.ph OgMoved.evidence 0 OgMoved.start OgMoved.main_rows OgMoved.result OgMoved.after = false := OgMoved.verdict

theorem branch_request_eq : request OgBranchMoved.ifc OgBranchMoved.own OgBranchMoved.ph OgBranchMoved.main_rows OgBranchMoved.start OgBranchMoved.result OgBranchMoved.after := rfl
theorem branch_verdict_type : validate11 OgBranchMoved.g OgBranchMoved.ifc OgBranchMoved.own OgBranchMoved.ph OgBranchMoved.evidence 0 OgBranchMoved.start OgBranchMoved.main_rows OgBranchMoved.result OgBranchMoved.after = false := OgBranchMoved.verdict

theorem loop_request_eq : request OgLoopMoved.ifc OgLoopMoved.own OgLoopMoved.ph OgLoopMoved.main_rows OgLoopMoved.start OgLoopMoved.result OgLoopMoved.after := rfl
theorem loop_verdict_type : validate11 OgLoopMoved.g OgLoopMoved.ifc OgLoopMoved.own OgLoopMoved.ph OgLoopMoved.evidence 0 OgLoopMoved.start OgLoopMoved.main_rows OgLoopMoved.result OgLoopMoved.after = false := OgLoopMoved.verdict

theorem reassign_request_eq : request OgPairReassignBad.ifc OgPairReassignBad.own OgPairReassignBad.ph OgPairReassignBad.main_rows OgPairReassignBad.start OgPairReassignBad.result OgPairReassignBad.after := rfl
theorem reassign_verdict_type : validate11 OgPairReassignBad.g OgPairReassignBad.ifc OgPairReassignBad.own OgPairReassignBad.ph OgPairReassignBad.evidence 0 OgPairReassignBad.start OgPairReassignBad.main_rows OgPairReassignBad.result OgPairReassignBad.after = false := OgPairReassignBad.verdict

theorem alias_request_eq : request OgPairAliasBad.ifc OgPairAliasBad.own OgPairAliasBad.ph OgPairAliasBad.main_rows OgPairAliasBad.start OgPairAliasBad.result OgPairAliasBad.after := rfl
theorem alias_verdict_type : validate11 OgPairAliasBad.g OgPairAliasBad.ifc OgPairAliasBad.own OgPairAliasBad.ph OgPairAliasBad.evidence 0 OgPairAliasBad.start OgPairAliasBad.main_rows OgPairAliasBad.result OgPairAliasBad.after = false := OgPairAliasBad.verdict

theorem field_request_eq : request OgPairFieldsBad.ifc OgPairFieldsBad.own OgPairFieldsBad.ph OgPairFieldsBad.main_rows OgPairFieldsBad.start OgPairFieldsBad.result OgPairFieldsBad.after := rfl
theorem field_verdict_type : validate11 OgPairFieldsBad.g OgPairFieldsBad.ifc OgPairFieldsBad.own OgPairFieldsBad.ph OgPairFieldsBad.evidence 0 OgPairFieldsBad.start OgPairFieldsBad.main_rows OgPairFieldsBad.result OgPairFieldsBad.after = false := OgPairFieldsBad.verdict

theorem payload_request_eq : request OgPairCopyPayloadBad.ifc OgPairCopyPayloadBad.own OgPairCopyPayloadBad.ph OgPairCopyPayloadBad.main_rows OgPairCopyPayloadBad.start OgPairCopyPayloadBad.result OgPairCopyPayloadBad.after := rfl
theorem payload_verdict_type : validate11 OgPairCopyPayloadBad.g OgPairCopyPayloadBad.ifc OgPairCopyPayloadBad.own OgPairCopyPayloadBad.ph OgPairCopyPayloadBad.evidence 0 OgPairCopyPayloadBad.start OgPairCopyPayloadBad.main_rows OgPairCopyPayloadBad.result OgPairCopyPayloadBad.after = false := OgPairCopyPayloadBad.verdict

theorem arm_request_eq : request OgPairMatchArmBad.ifc OgPairMatchArmBad.own OgPairMatchArmBad.ph OgPairMatchArmBad.main_rows OgPairMatchArmBad.start OgPairMatchArmBad.result OgPairMatchArmBad.after := rfl
theorem arm_verdict_type : validate11 OgPairMatchArmBad.g OgPairMatchArmBad.ifc OgPairMatchArmBad.own OgPairMatchArmBad.ph OgPairMatchArmBad.evidence 0 OgPairMatchArmBad.start OgPairMatchArmBad.main_rows OgPairMatchArmBad.result OgPairMatchArmBad.after = false := OgPairMatchArmBad.verdict

theorem pattern_request_eq : request OgPairPatternBad.ifc OgPairPatternBad.own OgPairPatternBad.ph OgPairPatternBad.main_rows OgPairPatternBad.start OgPairPatternBad.result OgPairPatternBad.after := rfl
theorem pattern_verdict_type : validate11 OgPairPatternBad.g OgPairPatternBad.ifc OgPairPatternBad.own OgPairPatternBad.ph OgPairPatternBad.evidence 0 OgPairPatternBad.start OgPairPatternBad.main_rows OgPairPatternBad.result OgPairPatternBad.after = false := OgPairPatternBad.verdict

end Core0.OgData.Contracts
