import Pilot.BackfillGraphScopeLook

set_option autoImplicit false
namespace Core0.GraphScope
open Pilot.Ownership GraphForward
open GraphCall (exclusionsApp clearApp)
open Core1 (Grant exclusions permit localUsable loanMode)
open Core2 (Scope Definition calleeLayout calleeScope inputsOk authorize)

variable (P : Facts) (c : Scope) (d : Definition) (gs : List (Option Grant))
local notation "IL" => calleeLayout P.length d
local notation "CS" => calleeScope c gs
local notation "A0" => List.length (Core1.Scope.active (Scope.granted CS))

theorem kclearSound (inputs : inputsOk P c d gs) (dis : disjointGrants gs) (ls : List Level)
    (x : mode × Source) (ks : List Nat) (w : wfl d ls) (v : valid d x = true) (k : kclear ls x ks = true) :
    clear_of (borrow_intent x.1) (rplace IL CS x.2)
      (exclusions (kidlist IL CS ls) (ks.map (A0 + ·)) A0) = true := by
  induction ls with
  | nil => rfl
  | cons l ls ih =>
    cases l with
    | lOpen | lHidden => exact ih w k
    | lChild m s ch fp =>
      rw [kclear,Bool.and_eq_true] at k
      rw [kidlist,exclusionsApp,clearApp,ih w.2.2.2 k.2,Bool.true_and,exclusions,kidlistLength,existsbShift]
      split
      · rfl
      · rename_i no
        have all := (Bool.or_eq_true _ _).mp k.1 |>.resolve_left no
        rw [exclusions,List.append_nil]
        apply clearEach
        intro y hy
        obtain ⟨z,hz,rfl⟩ := List.mem_map.mp hy
        exact compatReal P c d gs inputs dis x z v (w.2.1 z hz) (List.all_eq_true.mp all z hz)

theorem permitRscope (inputs : inputsOk P c d gs) (dis : disjointGrants gs) (ls : List Level) (m : mode)
    (s r : Source) (ks : List Nat) (w : wfl d ls) (v : valid d (m,s) = true) (same : sameRoot s r)
    (k : kclear ls (m,s) ks = true) : clear_of (borrow_intent m) (rplace IL CS s)
      (exclusions (rscope IL CS ls).granted.active (rviaChain CS ⟨ks,r⟩) 0) = true ∧
    clear_of (borrow_intent m) (rplace IL CS s) (rscope IL CS ls).pending = true := by
  obtain ⟨act,pend⟩ := rscopeShape IL CS ls
  obtain ⟨base,pnd⟩ := sourceClear P c d gs inputs m s v
  rw [act,pend,exclusionsApp,clearApp,Nat.zero_add,Bool.and_eq_true]
  refine ⟨⟨exclusionsSub _ _ _ _ _ _ ?_ base,
    exclusionsSub _ _ _ _ _ _ ?_ (kclearSound P c d gs inputs dis ls (m,s) ks w v k)⟩,pnd⟩
  · intro x hx
    rw [sameRootRvia CS s r same] at hx
    exact List.mem_append.mpr (.inr hx)
  · exact fun _ hx => List.mem_append.mpr (.inl hx)

theorem foundValid (inputs : inputsOk P c d gs) (m : mode) (s : Source) (v : valid d (m,s) = true) : found CS s := by
  cases s with
  | loc => trivial
  | param n fs =>
    obtain ⟨pn,tn,mn,f,lm,_⟩ := validPar _ _ _ _ v
    obtain ⟨_,_,_,look,_⟩ := paramGrant P c d gs n pn tn mn inputs f lm
    simp [found,look]

theorem sauthSound (inputs : inputsOk P c d gs) (dis : disjointGrants gs) (ls : List Level) (m : mode)
    (a : access) (s : Source) (ch : Chain) (w : wfl d ls) (auth : sauth d ls m a = some (s,ch)) :
    authorize IL (rscope IL CS ls) (borrow_intent m) a = some (rplace IL CS s,rviaChain CS ch) ∧
    valid d (m,s) = true ∧ sameRoot s ch.root := by
  unfold sauth at auth
  split at auth <;> try contradiction
  rename_i cap s' ch' res
  split at auth <;> try contradiction
  rename_i ok
  obtain ⟨rfl,rfl⟩ := Prod.mk.inj (Option.some.inj auth)
  simp only [Bool.and_eq_true] at ok
  obtain ⟨⟨use,own⟩,k⟩ := ok
  cases a with
  | Owner q =>
    simp only [sres,Option.some.injEq,Prod.mk.injEq] at res
    obtain ⟨⟨rfl,rfl⟩,rfl⟩ := res
    have v : valid d (m,.loc q) = true := rfl
    obtain ⟨ex,pn⟩ := permitRscope P c d gs inputs dis ls m (.loc q) (.loc q) [] w v trivial k
    refine ⟨?_,v,trivial⟩
    change localUsable IL (borrow_intent m) q = true at own
    simp only [rplace,resolvePlace,rviaChain,rvia,resolveVia,List.map_nil,List.nil_append] at ex pn ⊢
    simp only [authorize,Core1.authorize,permit,own,ex,pn,Bool.true_and,if_true]
  | Via n fs =>
    simp only [sres] at res
    split at res <;> try contradiction
    · rename_i n' look
      split at res <;> try contradiction
      rename_i pn tn formal
      split at res <;> try contradiction
      rename_i mn lm
      obtain ⟨pair,rfl⟩ := Prod.mk.inj (Option.some.inj res)
      obtain ⟨rfl,rfl⟩ := Prod.mk.inj pair
      have v : valid d (m,.param n' fs) = true := by simp only [valid,validSource,formal,lm,use]
      obtain ⟨g,_,gm,base,_⟩ := paramGrant P c d gs n' pn tn mn inputs formal lm
      obtain ⟨ex,pnd⟩ := permitRscope P c d gs inputs dis ls m (.param n' fs) (.param n' fs) [] w v rfl k
      refine ⟨?_,v,rfl⟩
      simp only [rplace,resolvePlace,rviaChain,rvia,resolveVia,List.map_nil,List.nil_append,base] at ex pnd ⊢
      simp only [authorize,Core1.authorize,slookPar IL CS ls n n' _ _ look base,gm,use,permit,ex,pnd,
        Bool.true_and,if_true]
    · rename_i j m' s0 ch0 fp look
      obtain ⟨pair,rfl⟩ := Prod.mk.inj (Option.some.inj res)
      obtain ⟨rfl,rfl⟩ := Prod.mk.inj pair
      obtain ⟨v0,root⟩ := slookWf d ls n j m' s0 ch0 fp w look
      have v := validSext d m m' s0 fs use v0
      have same := sameRootSext s0 ch0.root fs root
      obtain ⟨ex,pn⟩ := permitRscope P c d gs inputs dis ls m _ _ (j :: ch0.kids) w v same k
      refine ⟨?_,v,same⟩
      have ext := rplaceSext IL CS s0 fs (foundValid P c d gs inputs m' s0 v0)
      have chainEq : rviaChain CS ⟨j :: ch0.kids,ch0.root⟩ = (A0+j) :: rviaChain CS ch0 := rfl
      rw [ext,chainEq] at ex ⊢
      rw [ext] at pn
      simp only [authorize,Core1.authorize,slookKid IL CS ls n j m' s0 ch0 fp look,kidGrant,use,permit,
        ex,pn,Bool.true_and,if_true]

end Core0.GraphScope
