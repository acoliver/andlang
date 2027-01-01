import Pilot.BackfillGraphCallbackSim

set_option autoImplicit false
namespace Core0.GraphCallback
open Pilot.Memory Pilot.Ownership CallGraph Modular GraphForward
open Effects (Effect)
open Core1 (Grant Formals)
open Core2 (Scope Definition Argument Expression inputsOk calleeLayout)
variable (g g' : Program) (ifc : Iface)

theorem inputsSig (P : Facts) (C : Scope) (d d' : Definition) (gs : List (Option Grant))
    (s : sigEq d d') (h : inputsOk P C d' gs) : inputsOk P C d gs := by
  simpa only [inputsOk, calleeLayout, s.1] using h

def lifted (J' : Pred) : Pred := fun k F => ∃ k', R g g' ifc k k' ∧ J' k' F

theorem liftPush (J' : Pred) (post : Spec) (exit : Pred) (c : Scope) (d : Definition)
    (gs : List (Option Grant)) (sl : Store) (kf : Nat → Control) (c' : Scope) (d' : Definition)
    (gs' : List (Option Grant)) (sl' : Store) (kf' : Nat → Control) (F : Facts)
    (rel : c = c' ∧ sigEq d d' ∧ gs = gs' ∧ sl = sl' ∧ ∀ b, pushRel g ifc d d' (kf b) (kf' b))
    (ob : obligation g' disj post exit J' (.push c' d' gs' sl' kf') F) :
    obligation g (D10 g ifc) post exit (lifted g g' ifc J') (.push c d gs sl kf) F := by
  obtain ⟨rfl,s,rfl,rfl,pr⟩ := rel
  simp only [obligation, Effects.checks, route] at ob ⊢
  obtain ⟨inp,vo,ma,pc',saved,tail,_,dj,_,_,gr,e,_,cmp,resume⟩ := ob
  obtain ⟨cf,gs0,k,k',en,en',st,c0,base,h,h',ok,r⟩ := pr F.length
  rw [h'] at e
  simp only [entry, Control.mk.injEq, Activation.mk.injEq, List.cons.injEq, Phase.atPc.injEq] at e
  obtain ⟨⟨eb,ec,_,_⟩,⟨rfl,rfl⟩,rfl⟩ := e
  change gs0 = gs at gr
  subst gs0
  have i := inputsSig _ _ _ _ _ s inp
  refine ⟨i,by rw [s.1,s.2]; exact vo,by rw [s.1]; exact ma,en,⟨cf,d,gs,k⟩,st,ok.1,
    ⟨dj,?_⟩,i,rfl,rfl,?_,trivial,?_,?_⟩
  · have cb := ok.2.1
    cases k <;> exact cb
  · simp only [h,entry,ec]
    have eq := congrArg Core1.Layout.bottom eb
    change base = F.length at eq
    rw [eq]
  · simp only [compatible, s.2] at cmp ⊢
    cases ret : d'.returns <;> rw [ret] at cmp
    · trivial
    · obtain ⟨⟨q,rfl⟩,iq⟩ := cmp
      refine ⟨?_, inputsSig _ _ _ _ _ s iq⟩
      cases r with
      | sPub => exact ⟨q,rfl⟩
      | sCarry =>
        obtain ⟨t,bad⟩ := ok.2.2
        rw [s.2, ret] at bad
        contradiction
    · obtain ⟨⟨x,q,rfl⟩,iq⟩ := cmp
      refine ⟨?_, inputsSig _ _ _ _ _ s iq⟩
      cases r with
      | sPub => exact ⟨x,q,rfl⟩
      | sCarry =>
        obtain ⟨t,bad⟩ := ok.2.2
        rw [s.2, ret] at bad
        contradiction
  · intro j G res
    cases res with
    | byValue t v ret sv =>
      refine ⟨⟨cf,st,.deliver v k'⟩,⟨rfl,rfl,.pDeliver v _ _ r⟩,resume _ _ (.byValue t v ?_ sv)⟩
      exact s.2.symm.trans ret
    | byView m t o n fs q c1 ret dest sel rs =>
      change k = .bindView q at dest
      subst k
      cases r
      refine ⟨_,rFree g g' ifc _ _ (.atPc q) rfl,resume _ _ (.byView m t o n fs q c1
        (s.2.symm.trans ret) rfl ?_ ?_)⟩
      · simpa only [s.1] using sel
      · simpa only [s.1] using rs
    | byScoped t o n ns u v x q c1 ret dest sv orig sel rs =>
      change k = .bindScoped (.store (.Owner (x,[])) q) at dest
      subst k
      cases r
      refine ⟨_,rFree g g' ifc _ _ _ rfl,resume _ _ (.byScoped t o n ns u v x q c1
        (s.2.symm.trans ret) rfl sv ?_ ?_ ?_)⟩
      · simpa only [s.1] using orig
      · simpa only [s.1] using sel
      · simpa only [s.1] using rs

set_option maxHeartbeats 2000000 in
theorem lift (J' : Pred) (post : Spec) (exit : Pred) (now' : Control) (op op' : Effect Control) (F : Facts)
    (rel : effRel g g' ifc now' op op') (now : J' now' F) (ob : obligation g' disj post exit J' op' F) :
    obligation g (D10 g ifc) post exit (lifted g g' ifc J') op F := by
  rcases rel with rfl | ⟨j,rfl,h⟩ | rel
  · exact False.elim ob
  · exact ⟨now',h,now⟩
  cases op <;> cases op' <;> try contradiction
  case push.push => exact liftPush g g' ifc _ _ _ _ _ _ _ _ _ _ _ _ _ _ rel ob
  all_goals simp only [obligation, Effects.checks, route] at ob ⊢
  case next.next => exact ⟨_,rel,ob⟩
  case readAtom.readAtom =>
    obtain ⟨rfl,rfl,rfl,r⟩ := rel
    obtain ⟨P,A,t,B,e,b,ty,k⟩ := ob
    exact ⟨P,A,t,B,e,b,ty,fun v sv lv => ⟨_,r v,k v sv lv⟩⟩
  case write.write =>
    obtain ⟨rfl,rfl,rfl,rfl,r⟩ := rel
    obtain ⟨P,A,B,e,b,ty,k⟩ := ob
    exact ⟨P,A,B,e,b,ty,_,r,k⟩
  case retire.retire =>
    obtain ⟨rfl,r⟩ := rel
    obtain ⟨G,c,k⟩ := ob
    exact ⟨G,c,_,r,k⟩
  case shapeOf.shapeOf =>
    obtain ⟨rfl,r⟩ := rel
    obtain ⟨t,c,k⟩ := ob
    exact ⟨t,c,_,r (shape t),k⟩
  case ready.ready =>
    obtain ⟨rfl,r⟩ := rel
    exact ⟨ob.1,_,r,ob.2⟩
  case reserve.reserve =>
    obtain ⟨rfl,s,rfl,r⟩ := rel
    exact ⟨inputsSig _ _ _ _ _ s ob.1,_,r,ob.2⟩
  case pop.pop => obtain ⟨rfl,rfl⟩ := rel; exact ob
  case project.project => obtain ⟨rfl,rfl,rfl,rfl,rfl,rfl,rfl⟩ := rel; exact ob
  case emit.emit => obtain ⟨rfl,r⟩ := rel; exact ⟨_,r,ob⟩
  case panic.panic => cases rel; exact ob
  case finish.finish => cases rel; exact ob

end Core0.GraphCallback
