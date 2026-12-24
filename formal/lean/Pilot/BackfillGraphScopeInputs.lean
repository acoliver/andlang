import Pilot.BackfillGraphScopeReserve
import Pilot.BackfillGraphScopeAtoms

set_option autoImplicit false
namespace Core0.GraphScope
open Pilot.Ownership GraphForward GraphCall GraphNested
open Core1 (Grant lookupGrant permit lendGrant)
open Core2 (Scope Definition calleeLayout calleeScope inputsOk authorize)

variable (P : Facts) (c : Scope) (d : Definition) (gs : List (Option Grant))
local notation "IL" => calleeLayout P.length d
local notation "CS" => calleeScope c gs

theorem symInputs3Sound (inputs : inputsOk P c d gs) (dis : disjointGrants gs) (ls : List Level)
    (callee : Definition) (G : Facts) (sym : List (Option Plan)) (w : wfl d ls)
    (dg : disjointGrants (realG3 IL CS sym)) (al : aligned2 d G callee.parameters (proj sym) = true)
    (ok : ∀ x, some x ∈ sym → entryOk d ls x) (bound : bounded G [kfps ls] = true) :
    inputsOk (P ++ G) (rscope IL CS ls) callee (realG3 IL CS sym) := by
  let X := rscope IL CS ls
  let A := X.granted.active
  let R := realG3 IL CS sym
  have installed : (calleeScope X R).granted.active = A ++ somes R :=
    congrArg (A ++ ·) (installLive A.length R)
  have mapped : somes R = (somes sym).map (rg3 IL CS) := somesMap _ _
  obtain ⟨act,pend⟩ := rscopeShape IL CS ls
  refine ⟨?_,?_,?_⟩
  · intro g hg guard mem
    rw [installed,List.mem_append] at hg
    rcases hg with old | new
    · change g ∈ (rscope IL CS ls).granted.active at old
      rw [act,List.mem_append] at old
      rcases old with base | child
      · rw [List.length_append]
        exact Nat.lt_of_lt_of_le (inputs.1 g base guard mem) (Nat.le_add_right _ _)
      obtain ⟨z,hz,rfl⟩ := kidlistFps IL CS ls g guard child mem
      have vk : ∀ y ∈ [kfps ls].join, valid d y = true := by simpa using wflFps d ls w
      apply boundedReal P c d gs inputs G [kfps ls] vk bound
      exact List.mem_map.mpr ⟨z,by simpa using hz,rfl⟩
    rw [mapped] at new
    obtain ⟨⟨⟨m,s⟩,ch⟩,here,rfl⟩ := List.mem_map.mp new
    obtain ⟨v,rd⟩ := aligned2In _ _ _ _ m s al (projIn sym _ ch (somesIn _ _ here))
    simp only [rg3,lendGrant,List.mem_singleton] at mem
    subst guard
    exact rplaceBound P c d gs inputs G m s v rd
  · intro guard mem
    rw [pend] at mem
    rw [List.length_append]
    exact Nat.lt_of_lt_of_le (inputs.2.1 _ mem) (Nat.le_add_right _ _)
  · intro n pm t m formal lm
    obtain ⟨s,sn,v,rd⟩ := aligned2Spec d G _ (proj sym) n pm t m al formal lm
    obtain ⟨⟨ks,r⟩,atPlan⟩ := projNth sym n _ sn
    obtain ⟨_,same,k⟩ := ok _ (List.mem_iff_getElem?.mpr ⟨n,atPlan⟩)
    obtain ⟨outer,pnd⟩ := permitRscope P c d gs inputs dis ls m s r ks w v same k
    let rg := rg3 IL CS ((m,s),⟨ks,r⟩)
    have atN : R[n]? = some (some rg) := by
      rw [show R = sym.map (Option.map (rg3 IL CS)) from rfl,List.getElem?_map,atPlan]
      rfl
    let j := (somes (R.take n)).length
    have self : (somes R)[j]? = some rg := (installName A.length R n rg atN).2
    have look : lookupGrant (calleeScope X R).granted n = some (A.length+j,rg) := lookupInstalled _ _ _ _ atN
    refine ⟨rg,(A.length+j) :: rviaChain CS ⟨ks,r⟩,atN,rfl,?_,readySrcSound P c d gs inputs G m s t v rd⟩
    have permitted : permit (calleeScope X R).granted (borrow_intent m) (rplace IL CS s)
        ((A.length+j) :: rviaChain CS ⟨ks,r⟩) = true := by
      rw [permit,installed,exclusionsApp,clearApp,Nat.zero_add,exclusionsMore _ _ _ _ _ _ outer,Bool.true_and]
      apply exclusionsSkipIn _ _ (A.length+j) _ _ _ (by simp)
      intro i h ne atI
      have gc := disjointSomes R j i rg h dg (by omega) self atI
      -- Only the newly installed grants are known to be singleton lends.
      rw [mapped,List.getElem?_map] at atI
      cases e : (somes sym)[i]? with
      | none => rw [e] at atI; contradiction
      | some y =>
        rw [e] at atI
        cases Option.some.inj atI
        exact gc
    change clear_of (borrow_intent m) (rplace IL CS s) (calleeScope X R).pending = true at pnd
    have gm : rg.grantMode = m := rfl
    have target : rg.target = rplace IL CS s := rfl
    have ancestors : rg.ancestors = rviaChain CS ⟨ks,r⟩ := rfl
    simp only [authorize,Core1.authorize,look,gm,target,ancestors,subplaceNil,mayUseOwn,permitted,pnd,
      Bool.true_and,if_true]

end Core0.GraphScope
