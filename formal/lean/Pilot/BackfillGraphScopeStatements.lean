import Pilot.BackfillGraphScopeNested

set_option autoImplicit false
namespace Core0.GraphScope.Statements
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphForward GraphNested
open Core1 (Grant lookupGrant exclusions subplace)
open Core2 (Scope Definition Argument inputsOk calleeScope calleeLayout protect reserve authorize)

example : ∀ I C ls, (kidlist I C ls).length = live ls := kidlistLength
example : ∀ I C ls, (rscope I C ls).granted.active = C.granted.active ++ kidlist I C ls ∧
    (rscope I C ls).pending = C.pending := rscopeShape
example : ∀ X g n k h, lookupGrant X n = some (k,h) →
    lookupGrant (Core1.extend X g) (n+1) = some (k,h) := lookupExtend
example : ∀ I C ls n n' k h, slook ls n = some (.sPar n') → lookupGrant C.granted n' = some (k,h) →
    lookupGrant (rscope I C ls).granted n = some (k,h) := slookPar
example : ∀ I C ls n j m s ch fp, slook ls n = some (.sKid j m s ch fp) →
    lookupGrant (rscope I C ls).granted n = some (C.granted.active.length+j,kidGrant I C m s ch fp) := slookKid
example : ∀ I C s fs, found C s → rplace I C (sext s fs) = subplace (rplace I C s) fs := rplaceSext
example : ∀ C s fs, rvia C (sext s fs) = rvia C s := rviaSext
example : ∀ m m' mn, may_use (borrow_intent m) m' = true → may_use (borrow_intent m') mn = true →
    may_use (borrow_intent m) mn = true := mayUseTrans
example : ∀ d m m' s fs, may_use (borrow_intent m) m' = true → valid d (m',s) = true →
    valid d (m,sext s fs) = true := validSext
example : ∀ C s r, sameRoot s r → rvia C s = rvia C r := sameRootRvia
example : ∀ s r fs, sameRoot s r → sameRoot (sext s fs) r := sameRootSext
example : ∀ L (ks ks' : List Nat) n i p, (∀ x ∈ ks, x ∈ ks') → clear_of i p (exclusions L ks n) = true →
    clear_of i p (exclusions L ks' n) = true := exclusionsSub
example : ∀ (a j : Nat) (ks : List Nat), (ks.map (a + ·)).any (a+j == ·) = ks.any (j == ·) := existsbShift
example : ∀ d ls n j m s ch fp, wfl d ls → slook ls n = some (.sKid j m s ch fp) →
    valid d (m,s) = true ∧ sameRoot s ch.root := slookWf
example : ∀ d ls, wfl d ls → ∀ y ∈ kfps ls, valid d y = true := wflFps
example : ∀ I C ls g y, g ∈ kidlist I C ls → y ∈ g.footprint →
    ∃ z ∈ kfps ls, y = (z.1,rplace I C z.2) := kidlistFps
example : ∀ gs (n : Nat) x, (proj gs)[n]? = some (some x) → ∃ ch, gs[n]? = some (some (x,ch)) := projNth
example : ∀ gs x ch, some (x,ch) ∈ gs → some x ∈ proj gs := projIn
example : ∀ I C ls Ss, cur I C ls Ss = protect (rscope I C ls) (realL I C Ss.join) := curFlat
example : ∀ I X rs Y, guarded ⟨I,X,rs,Live.empty⟩ Y = Y := guardedEmpty
example : ∀ I C gs g, some g ∈ realG3 I C gs → ∃ x, some x ∈ gs ∧ g = rg3 I C x := realG3Entry

section
variable (P : Facts) (c : Scope) (d0 : Definition) (gs0 : List (Option Grant))
local notation "IL" => calleeLayout P.length d0
local notation "CS" => calleeScope c gs0
local notation "A0" => List.length (Core1.Scope.active (Scope.granted CS))
example : inputsOk P c d0 gs0 → disjointGrants gs0 → ∀ ls x (ks : List Nat), wfl d0 ls →
    valid d0 x = true → kclear ls x ks = true → clear_of (borrow_intent x.1) (rplace IL CS x.2)
      (exclusions (kidlist IL CS ls) (ks.map (A0 + ·)) A0) = true := kclearSound P c d0 gs0
example : inputsOk P c d0 gs0 → disjointGrants gs0 → ∀ ls m s r ks, wfl d0 ls →
    valid d0 (m,s) = true → sameRoot s r → kclear ls (m,s) ks = true →
    clear_of (borrow_intent m) (rplace IL CS s)
      (exclusions (rscope IL CS ls).granted.active (rviaChain CS ⟨ks,r⟩) 0) = true ∧
    clear_of (borrow_intent m) (rplace IL CS s) (rscope IL CS ls).pending = true := permitRscope P c d0 gs0
example : inputsOk P c d0 gs0 → ∀ m s, valid d0 (m,s) = true → found CS s := foundValid P c d0 gs0
example : inputsOk P c d0 gs0 → disjointGrants gs0 → ∀ ls m acc s ch, wfl d0 ls →
    sauth d0 ls m acc = some (s,ch) → authorize IL (rscope IL CS ls) (borrow_intent m) acc =
      some (rplace IL CS s,rviaChain CS ch) ∧ valid d0 (m,s) = true ∧ sameRoot s ch.root := sauthSound P c d0 gs0
example : inputsOk P c d0 gs0 → disjointGrants gs0 → ∀ ls first seen ps args L gs, wfl d0 ls →
    (∀ x ∈ seen, valid d0 x = true) → symReserve3 d0 ls first seen ps args = some (L,gs) →
    reserve IL (rscope IL CS ls) first (realL IL CS seen) ps args = some (realL IL CS L,realG3 IL CS gs) ∧
    (∀ x ∈ L, valid d0 x = true) ∧ ∀ x, some x ∈ gs → entryOk d0 ls x := reserveReal3 P c d0 gs0
example : inputsOk P c d0 gs0 → disjointGrants gs0 → ∀ ls (d : Definition) G gs, wfl d0 ls →
    disjointGrants (realG3 IL CS gs) → aligned2 d0 G d.parameters (proj gs) = true →
    (∀ x, some x ∈ gs → entryOk d0 ls x) → bounded G [kfps ls] = true →
    inputsOk (P ++ G) (rscope IL CS ls) d (realG3 IL CS gs) := symInputs3Sound P c d0 gs0
example : inputsOk P c d0 gs0 → ∀ G m s t, valid d0 (m,s) = true → readySrc d0 G s t = true →
    Core1.readyAt (P ++ G) (rplace IL CS s) t := readySrcSound P c d0 gs0
example : inputsOk P c d0 gs0 → ∀ G m s, valid d0 (m,s) = true → srcReady d0 G s = true →
    available (P ++ G) (rplace IL CS s) := srcReadySound P c d0 gs0
example : inputsOk P c d0 gs0 → disjointGrants gs0 → ∀ ls G e t H, wfl d0 ls →
    symAtom3 d0 ls G e = some (t,H) → Core2.atomType IL (rscope IL CS ls) P G e t H := symAtom3Sound P c d0 gs0
example : inputsOk P c d0 gs0 → disjointGrants gs0 → ∀ ls G a t H, wfl d0 ls →
    symWrite3 d0 ls G a t = some H → Core2.writeType IL (rscope IL CS ls) P G a t H := symWrite3Sound P c d0 gs0
example : inputsOk P c d0 gs0 → disjointGrants gs0 → ∀ ls S G e t H, wfl d0 ls →
    (∀ x ∈ S, valid d0 x = true) → argAtom3 d0 ls S G e = some (t,H) →
    Core2.atomType IL (protect (rscope IL CS ls) (realL IL CS S)) P G e t H := argAtom3Sound P c d0 gs0
example : inputsOk P c d0 gs0 → disjointGrants gs0 → ∀ (Ss : Layers) gs x,
    (∀ y ∈ Ss.join, valid d0 y = true) → some x ∈ gs → (entryOk d0 [] x ∨ True) → valid d0 x.1 = true →
    pendOk Ss (proj gs) = true → clear_of (borrow_intent x.1.1) (rplace IL CS x.1.2)
      (realL IL CS Ss.join) = true := planClear P c d0 gs0
example : inputsOk P c d0 gs0 → disjointGrants gs0 → ∀ ls (Ss : Layers) (d : Definition) (args : List Argument) L gs G,
    wfl d0 ls → (∀ y ∈ Ss.join, valid d0 y = true) →
    symReserve3 d0 ls true [] d.parameters (args.map plain) = some (L,gs) → ready5 d0 ls Ss d gs G = true →
    reserve IL (cur IL CS ls Ss) true [] d.parameters args = some (realL IL CS L,realG3 IL CS gs) ∧
    (∀ y ∈ L, valid d0 y = true) ∧ ∀ x, some x ∈ gs → entryOk d0 ls x := nestedReserve5 P c d0 gs0
example : inputsOk P c d0 gs0 → disjointGrants gs0 → ∀ ls (Ss : Layers) d gs G, wfl d0 ls →
    (∀ y ∈ Ss.join, valid d0 y = true) → (∀ x, some x ∈ gs → entryOk d0 ls x) →
    ready5 d0 ls Ss d gs G = true → disjointGrants (realG3 IL CS gs) →
    inputsOk (P ++ G) (cur IL CS ls Ss) d (realG3 IL CS gs) := nestedInputs5 P c d0 gs0
example : inputsOk P c d0 gs0 → disjointGrants gs0 → ∀ ls (Ss : Layers) G a t H, wfl d0 ls →
    (∀ y ∈ Ss.join, valid d0 y = true) →
    (match (generalizing := false) Ss with | [] => symAtom3 d0 ls G a | _ :: _ => argAtom3 d0 ls Ss.join G a) = some (t,H) →
    Core2.atomType IL (cur IL CS ls Ss) P G a t H := nestedAtom5 P c d0 gs0
end

-- Boundary cases independent of the soundness proofs.
local notation "Q" => ((0,[]) : place)
local notation "D" => mainD intTy
local notation "K" => Level.lChild mode.Exclusive (Source.loc Q) (Chain.mk [] (Source.loc Q)) [(mode.Exclusive,Source.loc Q)]
example : slook [.lHidden,K] 0 = none := rfl
example : slook [.lOpen .block,.lHidden,K] 2 = some (.sPar 0) := rfl
example : sauth D [K] .Shared (.Owner Q) = none := rfl
example : sauth D [K] .Exclusive (.Via 0 []) = some (.loc Q,⟨[0],.loc Q⟩) := rfl
example : sauth D [K,K] .Shared (.Via 0 []) = none := rfl
example : sauth D [] .Shared (.Via 0 []) = none := rfl
example : symReserve3 D [] true [] [(.byMut,intTy)] [.lend (.Owner Q)] =
    some ([(.Shared,.loc Q)],[some ((.Exclusive,.loc Q),⟨[],.loc Q⟩)]) := rfl
example (e) : symReserve3 D [] true [] [(.byTake,intTy)] [.takeExpr e] = some ([],[none]) := rfl
example : symReserve3 D [] true [] [(.byTake,intTy)] [.lend (.Owner Q)] = none := rfl
example (e) : symReserve3 D [] true [] [(.byBorrow,intTy)] [.takeExpr e] = none := rfl
example : symReserve3 D [] true [] [] [.takeMove Q] = none := rfl
example : symReserve3 D [] true [] [(.byBorrow,intTy)] [] = none := rfl
example : symReserve3 D [] true [(.Exclusive,.loc Q)] [(.byBorrow,intTy)] [.lend (.Owner Q)] = none := rfl
example : symAtom3 D [K] [.int true] (.move Q) = none := rfl
example : symAtom3 D [] [.int true] (.copyInt (.Owner Q)) = some (intTy,[.int true]) := rfl
example : argAtom3 D [] [([] : List (mode × Source))].join [.int true] (.copyInt (.Owner Q)) = none := rfl
example : argAtom3 D [] [(.Shared,.loc Q)] [.int true] (.move Q) = none := rfl
example : symWrite3 D [K] [.int true] (.Owner Q) intTy = none := rfl
example : symWrite3 D [K] [.int false] (.Via 0 []) intTy = none := rfl
example : srcReady D [.int false] (.loc Q) = false := rfl
example : ready5 D [K] [] D [] [] = false := rfl
example : ready5 D [] [[(.Shared,.loc Q)]] D [] [] = false := rfl
example : ready5 D [K] [[]] D [] [.int true] = true := rfl

-- Hidden levels consume names and save scopes, but do not allocate grants.
example (I C) : rregions I C [.lOpen (.iter 4 5),.lHidden,K] =
    [⟨.iter 4 5,hideChild (rscope I C [K]),[]⟩,⟨.block,rscope I C [K],[]⟩,⟨.block,C,[]⟩] := rfl
example (I C) : cur I C [K] [[(.Shared,.loc Q)],[ (.Exclusive,.loc (1,[])) ]] =
    protect (rscope I C [K]) (realL I C [(.Shared,.loc Q),(.Exclusive,.loc (1,[]))]) := rfl
example : sauth D [.lChild .Exclusive (.loc Q) ⟨[0],.loc Q⟩ [(.Exclusive,.loc Q)],K]
    .Exclusive (.Via 0 []) = some (.loc Q,⟨[1,0],.loc Q⟩) := rfl
example : sauth Controls.get [] .Exclusive (.Via 0 []) = none := rfl
example : sauth Controls.put [] .Shared (.Via 2 []) = none := rfl
example : sauth Controls.get [] .Shared (.Owner Q) = none := rfl
example : sauth Controls.get [.lHidden] .Shared (.Via 1 []) = some (.param 0 [],⟨[],.param 0 []⟩) := rfl
example : srcReady Controls.get [] (.param 0 []) = true := rfl
example : srcReady Controls.get [] (.param 1 []) = false := rfl
example : symWrite3 D [] [.int false] (.Owner Q) intTy = some [.int true] := rfl
example : symWrite3 D [K] [.int true] (.Via 0 []) intTy = some [.int true] := rfl
example : symReserve3 D [] true [] [(.byMut,intTy),(.byMut,intTy)] [.lend (.Owner Q),.lend (.Owner Q)] = none := rfl
example : ready5 D [] [[(.Exclusive,.loc Q)]] Controls.get
    [some ((.Shared,.loc Q),⟨[],.loc Q⟩)] [.int true] = false := rfl
end Core0.GraphScope.Statements
