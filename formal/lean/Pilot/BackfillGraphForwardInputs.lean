import Pilot.BackfillGraphForwardAligned

set_option autoImplicit false

namespace Core0.GraphForward
open Pilot.Memory Pilot.Ownership GraphCall GraphCheck
open Core1 (Grant loanMode lookupGrant localPlace subplace install exclusions permit lendGrant readyAt)
open Core2 (Scope Definition calleeLayout calleeScope inputsOk authorize protect)
open CapturePrefix (shapeEqSpec)

section Inputs
variable (P : Facts) (c : Scope) (d : Definition) (gs : List (Option Grant))
local notation "IL" => calleeLayout P.length d
local notation "CS" => calleeScope c gs

theorem rplaceBound (inputs : inputsOk P c d gs) (G : Facts) (m : mode) (s : Source)
    (v : valid d (m,s) = true) (rd : ∃ t, readySrc d G s t = true) :
    (rplace IL CS s).1 < (P ++ G).length := by
  rw [List.length_append]
  obtain ⟨t,r⟩ := rd
  cases s with
  | loc q => exact Nat.add_lt_add_left (readyBBound G q t r) _
  | param n fs =>
    obtain ⟨g,_,pl,_,lt,_⟩ := parPlace P c d gs inputs m n fs v
    rw [pl]
    exact Nat.lt_of_lt_of_le lt (Nat.le_add_right _ _)

theorem sourceClear (inputs : inputsOk P c d gs) (m : mode) (s : Source) (v : valid d (m,s) = true) :
    clear_of (borrow_intent m) (rplace IL CS s) (exclusions (CS).granted.active (rvia CS s) 0) = true ∧
    clear_of (borrow_intent m) (rplace IL CS s) (CS).pending = true := by
  cases s with
  | loc q =>
    have fresh := localPlaceBound P c d gs q
    exact ⟨Core2.freshPending _ (exclusionsBounded _ _ _ _ inputs.1) fresh,
      Core2.freshPending _ inputs.2.1 fresh⟩
  | param n fs =>
    obtain ⟨g,_,pl,_,_,_,auth⟩ := parPlace P c d gs inputs m n fs v
    obtain ⟨raw,pend⟩ := Core2.authorizeParts auth
    obtain ⟨_,_,_,_,pm⟩ := authPermit _ _ _ _ _ _ _ raw
    rw [pl]
    exact ⟨pm,pend⟩

private theorem readyResolved (inputs : inputsOk P c d gs) (G : Facts) (m : mode) (s : Source) (t : Ty)
    (v : valid d (m,s) = true) (rd : readySrc d G s t = true) : readyAt (P ++ G) (rplace IL CS s) t := by
  cases s with
  | loc q =>
    simp only [readySrc,readyB] at rd
    split at rd <;> try contradiction
    rename_i a got
    simp only [Bool.and_eq_true,readyTreeBSpec,shapeEqSpec] at rd
    exact ⟨a,(Core1.getLocalBase (I := IL) (P := P) G q rfl).trans got,rd⟩
  | param n fs =>
    obtain ⟨pn,tn,mn,formal,lm,_⟩ := validPar _ _ _ _ v
    simp only [readySrc,formal] at rd
    split at rd <;> try contradiction
    rename_i u pathEq
    have eq := (shapeEqSpec _ _).mp rd
    subst u
    obtain ⟨p,via,b,auth,reach⟩ := paramAccess P c d gs n fs pn tn mn t inputs formal lm pathEq
    have vm : valid d (mn,.param n fs) = true := by simp [valid,validSource,formal,lm,mayUseOwn]
    obtain ⟨g,_,pl,_,_,_,field⟩ := parPlace P c d gs inputs mn n fs vm
    rw [auth] at field
    rw [pl, ← (Prod.mk.inj (Option.some.inj field)).1]
    exact ⟨b,reach G⟩

theorem symInputs2Sound (inputs : inputsOk P c d gs) (callee : Definition) (G : Facts)
    (sym : List (Option (mode × Source))) (dis : disjointGrants (realG IL CS sym))
    (al : aligned2 d G callee.parameters sym = true) : inputsOk (P ++ G) CS callee (realG IL CS sym) := by
  let A := (CS).granted.active
  let R := realG IL CS sym
  have live : (calleeScope CS R).granted.active = A ++ somes R :=
    congrArg (A ++ ·) (installLive A.length R)
  have mapped : somes R = (somes sym).map (rgrant IL CS) := somesMap _ _
  refine ⟨?_,?_,?_⟩
  · intro g hg guard mem
    rw [live,List.mem_append] at hg
    rcases hg with old | new
    · rw [List.length_append]
      exact Nat.lt_of_lt_of_le (inputs.1 g old guard mem) (Nat.le_add_right _ _)
    rw [mapped] at new
    obtain ⟨⟨m,s⟩,here,rfl⟩ := List.mem_map.mp new
    obtain ⟨v,rd⟩ := aligned2In _ _ _ _ m s al (somesIn _ _ here)
    simp only [rgrant,realGrant,lendGrant,List.mem_singleton] at mem
    subst guard
    exact rplaceBound P c d gs inputs G m s v rd
  · intro guard mem
    rw [List.length_append]
    exact Nat.lt_of_lt_of_le (inputs.2.1 _ mem) (Nat.le_add_right _ _)
  · intro n pm t m formal lm
    obtain ⟨s,found,v,rd⟩ := aligned2Spec d G _ sym n pm t m al formal lm
    let rg := rgrant IL CS (m,s)
    have atN : R[n]? = some (some rg) := by
      rw [show R = sym.map (Option.map (rgrant IL CS)) from rfl, List.getElem?_map, found]
      rfl
    let j := (somes (R.take n)).length
    have self : (somes R)[j]? = some rg := (installName A.length R n rg atN).2
    have look : lookupGrant (calleeScope CS R).granted n = some (A.length+j,rg) := lookupInstalled _ _ _ _ atN
    obtain ⟨outer,pend⟩ := sourceClear P c d gs inputs m s v
    refine ⟨rg,(A.length+j) :: rvia CS s,atN,rfl,?_,readyResolved P c d gs inputs G m s t v rd⟩
    have pm := show permit (calleeScope CS R).granted (borrow_intent m) (rplace IL CS s)
        ((A.length+j) :: rvia CS s) = true from by
      rw [permit,live,exclusionsApp,clearApp,Nat.zero_add,exclusionsMore _ _ _ _ _ _ outer,Bool.true_and]
      apply exclusionsSkipIn _ _ (A.length+j) _ _ _ (by simp)
      intro k h ne atK
      have gc := disjointSomes R j k rg h dis (by omega) self atK
      -- Only mapped lends have singleton footprints. Old grants need not.
      rw [mapped,List.getElem?_map] at atK
      cases e : (somes sym)[k]? with
      | none => rw [e] at atK; contradiction
      | some y =>
        rw [e] at atK
        cases Option.some.inj atK
        exact gc
    change clear_of (borrow_intent m) (rplace IL CS s) (calleeScope CS R).pending = true at pend
    have gm : rg.grantMode = m := rfl
    have target : rg.target = rplace IL CS s := rfl
    have ancestors : rg.ancestors = rvia CS s := rfl
    simp only [authorize,Core1.authorize,look,gm,target,ancestors,subplaceNil,mayUseOwn,pm,pend,
      Bool.true_and,if_true]
end Inputs
end Core0.GraphForward
