import Pilot.BackfillGraphCallbackSteps
import Pilot.BackfillGraphCallbackLift

set_option autoImplicit false
namespace Core0.GraphCallback
open Pilot.Memory Pilot.Ownership CallGraph Modular GraphForward
open Core1 (Formals)
open Core2 (Definition Argument)
variable (g : Program) (ifc : Iface) (own : Nat → Option (Nat × Nat)) (ph : List (Definition × Nat))

theorem instFun (fn : Nat) (x : Definition × Nat) (l : g.functions[fn]? = some x) :
    (inst g own ph).functions[fn]? = some x := by
  simp only [inst, List.getElem?_append (List.getElem?_eq_some.mp l).1, l]

theorem instRec : (inst g own ph).receive = g.receive := rfl

def cbrow (fif : Option (Nat × Formals × Ty)) (pc : Nat) :=
  match g.code pc with
  | some (.passCallback body r fn caps args dst) => args.all (plainArg g ifc) &&
    match g.functions[r]?, g.functions[fn]? with
    | some (dr,er), some (d,tgt) =>
      publicSink dst && ownedSignature dr && ownedSignature d &&
      capturePrefix caps.length dr.parameters d.parameters && receiverOk g caps.length body er &&
      match ifc er with
      | some (n,tp,tr) => n == caps.length && formalsEqb d.parameters tp &&
          ownedEqb d.returns tr && (ifc tgt).isNone
      | none => false
    | _,_ => false
  | some (.applyCallback args dst) => args.all (plainArg g ifc) && publicSink dst &&
    match fif, own pc with
    | some (n,tp,tr), some (m,phi) => n == m &&
      match (inst g own ph).functions[phi]? with
      | some (d,_) => formalsEqb d.parameters tp && ownedEqb d.returns tr
      | none => false
    | _,_ => false
  | some (.eval e _) => plainE g ifc e
  | _ => true

theorem lendsPlain (l : List access) : (l.map Argument.lend).all (plainArg g ifc) = true := by
  simp [List.all_map, Function.comp_def, plainArg]

theorem forwardPlain (n : Nat) (args : List Argument) (a : args.all (plainArg g ifc) = true) :
    (forward n ++ args).all (plainArg g ifc) = true := by
  simp [forward]
  rintro x (⟨_,_,rfl⟩ | mem)
  · simp [plainArg]
  · exact List.all_eq_true.mp a x mem

set_option maxHeartbeats 1200000 in
theorem nodeConts (f : Activation) (st : List Saved) (op : Node)
    (h : match op with
      | .passCallback .. | .applyCallback .. => False
      | .eval e _ => plainE g ifc e = true
      | _ => True) : conts (fun k => R g (inst g own ph) ifc k k) (nodeStep f st op) := by
  cases op <;> try contradiction
  case eval e dst =>
    simp only [nodeStep]
    split
    · rename_i pub
      refine ⟨rfl,rfl,.pCompute _ _ _ _ (plainTop _ _ _ (instFun g own ph) _ _ _ h (.sPub _ pub) ?_)⟩
      cases dst <;> first | contradiction | trivial
    · trivial
  case readMut =>
    simp only [nodeStep]
    repeat' split
    all_goals simp only [conts] <;> intro v <;> exact ⟨rfl,rfl,.pDeliver _ _ _ (.sPub _ (by assumption))⟩
  case readNamed =>
    simp only [nodeStep]
    repeat' split
    all_goals simp only [conts] <;> exact ⟨rfl,rfl,.pCompute _ _ _ _ ⟨rfl,.sPub _ (by assumption)⟩⟩
  all_goals
    simp only [nodeStep, closureStep]
    repeat' split
    all_goals simp only [conts] <;> apply rFree <;> rfl

set_option maxHeartbeats 1800000 in
theorem atRel (f : Activation) (st : List Saved) (pc : Nat) (fif : Option (Nat × Formals × Ty))
    (row : cbrow g ifc own ph fif pc = true) (fc : fcb g ifc fif (incoming st)) :
    effRel g (inst g own ph) ifc ⟨f,st,.atPc pc⟩ (decode g ⟨f,st,.atPc pc⟩)
      (decode (inst g own ph) ⟨f,st,.atPc pc⟩) := by
  simp only [decode]
  unfold cbrow at row
  have code : (inst g own ph).code pc = (g.code pc).bind (instNode own pc) := rfl
  rw [code]
  cases c : g.code pc with
  | none => left; rfl
  | some op =>
    rw [c] at row
    cases op
    case passCallback body r fn caps args dst =>
      simp only [Option.bind, instNode, dispatchNode, nodeStep]
      obtain ⟨pa,row⟩ := Bool.and_eq_true _ _ |>.mp row
      cases lr : g.functions[r]? with
      | none => simp [lr] at row
      | some pair =>
        obtain ⟨dr,er⟩ := pair
        cases lf : g.functions[fn]? with
        | none => simp [lr,lf] at row
        | some pair =>
          obtain ⟨d,tgt⟩ := pair
          simp only [lr,lf,Bool.and_eq_true] at row
          obtain ⟨⟨⟨⟨⟨pub,od⟩,ol⟩,cap⟩,recv⟩,row⟩ := row
          cases ie : ifc er with
          | none => simp [ie] at row
          | some info =>
            obtain ⟨n,tp,tr⟩ := info
            simp only [ie,Bool.and_eq_true,beq_iff_eq] at row
            obtain ⟨⟨⟨rfl,fe⟩,oe⟩,it⟩ := row
            simp only [lr,lf,pub,od,ol,cap,recv,Bool.and_self,if_true]
            right; right
            refine ⟨rfl,rfl,.pCompute _ _ _ _ ⟨rfl,?_,dr,er,dr,er,lr,instFun g own ph _ _ lr,
              ⟨rfl,rfl⟩,⟨List.mem_iff_getElem?.mpr ⟨r,lr⟩,?_,?_⟩,.sCarry _ _ _ _ (.sPub _ pub)⟩⟩
            · simp
              rintro x (⟨_,_,rfl⟩ | mem)
              · simp [plainArg]
              · exact List.all_eq_true.mp pa x mem
            · unfold cbdom
              rw [ie]
              exact ⟨fn,d,tgt,rfl,lf,formalsEqbSpec _ _ fe,ownedEqbSpec _ _ oe,Option.isNone_iff_eq_none.mp it⟩
            · unfold ownedSignature at od
              split at od
              · exact ⟨_,by assumption⟩
              · contradiction
    case applyCallback args dst =>
      simp only [Bool.and_eq_true] at row
      obtain ⟨⟨pa,pub⟩,row⟩ := row
      split at row
      · rename_i n tp tr m phi fifEq ownEq
        rw [Bool.and_eq_true,beq_iff_eq] at row
        obtain ⟨rfl,row⟩ := row
        split at row
        · rename_i dp ep lp
          rw [Bool.and_eq_true] at row
          obtain ⟨fn,d,tgt,inc,lf,pl,rl,it⟩ := fc
          simp only [Option.bind,instNode,ownEq,dispatchNode,inc,nodeStep,pub,if_true]
          right; right
          refine ⟨rfl,rfl,.pCompute _ _ _ _ ⟨rfl,forwardPlain _ _ _ _ pa,d,tgt,dp,ep,lf,lp,
            ⟨pl.trans (formalsEqbSpec _ _ row.1).symm,rl.trans (ownedEqbSpec _ _ row.2).symm⟩,
            ⟨List.mem_iff_getElem?.mpr ⟨fn,lf⟩,?_,?_⟩,.sPub _ pub⟩⟩
          · simp [cbdom,it,fcb]
          · cases dst <;> first | contradiction | trivial
        · contradiction
      · contradiction
    all_goals
      simp only [Option.bind,instNode,dispatchNode]
      apply effRefl
      apply nodeConts
      first | exact row | trivial

end Core0.GraphCallback
