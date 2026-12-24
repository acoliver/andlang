import Pilot.BackfillGraphJobs

set_option autoImplicit false
namespace Core0.GraphJobs.Statements
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphForward GraphScope GraphRegion
open GraphNested (Kont)
open Core1 (localPlace selector)
open Core2 (Definition Scope inputsOk returnScope)

-- Source contracts, including the arbitrary caller prefix and both continuations.
example : ∀ d0 P c gs0 l js (r : List LJ) Ss,
    frame7 d0 P c gs0 ((l,js) :: r) Ss =
      ⟨I5 d0 P, cur (I5 d0 P) (C5 c gs0) (l :: r.map Prod.fst) Ss,
       ⟨bnd l, rscope (I5 d0 P) (C5 c gs0) (r.map Prod.fst), js⟩ ::
         attach (rregions (I5 d0 P) (C5 c gs0) (r.map Prod.fst)) (r.map Prod.snd),
       Live.empty⟩ := frame7_cons
example : ∀ X, Core2.protect X [] = X := protect_nil
example : ∀ d0 P c gs0 (ls : List LJ) Ss, effective (frame7 d0 P c gs0 ls Ss) =
    cur (I5 d0 P) (C5 c gs0) (ls.map Prod.fst) Ss := eff7
example : ∀ d0 P c gs0 ls Ss Y, guarded (frame7 d0 P c gs0 ls Ss) Y = Y := guarded7
example : ∀ a b, valueEqb a b = true → a = b := valueEqbSpec
example : ∀ a b, accessEqb a b = true → a = b := accessEqbSpec
example : ∀ a b, exprEqb a b = true → a = b := exprEqbSpec
example : ∀ a b, jobEqb a b = true → a = b := jobEqbSpec
example : ∀ a b, ljEqb a b = true → a = b := ljEqbSpec
example : ∀ rows q G ls, present7 rows q G ls = true → ((q,G),ls) ∈ rows := present7In
example : ∀ d0 ls free a rest G K, jobsOk d0 ls free (a :: rest) G K =
    jobsOk d0 ls free [a] G (fun G' => jobsOk d0 ls free rest G' K) := jobsOkCons
example : ∀ d0 ls m q s ch, sauth d0 ls m (.Owner q) = some (s,ch) → s = .loc q := sauthOwner
example : ∀ P c d0 gs0, inputsOk P c d0 gs0 → disjointGrants gs0 →
    ∀ ls G slot s ch G', wfl d0 ls →
    sauth d0 ls .Exclusive (.Owner (slot,[])) = some (s,ch) →
    Effects.clearFacts G (slot,[]) = some G' →
    ∃ via, Core2.authorize (I5 d0 P) (rscope (I5 d0 P) (C5 c gs0) ls) .Change (.Owner (slot,[])) =
      some (localPlace (I5 d0 P) (slot,[]),via) ∧
      Effects.clearFacts (P ++ G) (localPlace (I5 d0 P) (slot,[])) = some (P ++ G') := retireSound
example : ∀ P c d0 gs0, inputsOk P c d0 gs0 →
    ∀ rows (ls : List LJ) (d : Definition) (gsym : List (Option Plan)) G q m t o n fs c',
    d.returns = .view m t o → viewCont7 rows ls d gsym G q = true →
    (∀ x, some x ∈ gsym → entryOk d0 (ls.map Prod.fst) x) → selector d.parameters m t o n fs →
    returnScope (rscope (I5 d0 P) (C5 c gs0) (ls.map Prod.fst))
      (realG3 (I5 d0 P) (C5 c gs0) gsym) d.parameters m o n fs = some c' →
    ∃ sn chn fp, c' = rscope (I5 d0 P) (C5 c gs0) (.lChild m (sext sn fs) chn fp :: ls.map Prod.fst) ∧
      ((q,G),(.lChild m (sext sn fs) chn fp,[]) :: ls) ∈ rows := viewBack7

-- A short job stack leaves the unmatched regions intact.
example (r s : Region) : attach [r,s] [[.hook 3]] = [⟨r.boundary,r.outside,[.hook 3]⟩,s] := rfl

private def comparable : List Job := [
  .watch 3 (0,[.Fst]) [.Snd], .alias 1 2, .last 2, .touch 1,
  .inspect (.lit (.record (.int (-3 : Int)) (.unit ()))), .inspect (.move (2,[.Fst])),
  .assign (.Owner (1,[])) (.copyInt (.Via 1 [.Snd])), .retireLocal 2, .raise, .assert false, .hook 4]
example : present7 [((2,[]),[(.lOpen (.iter 3 4),comparable)])] 2 []
    [(.lOpen (.iter 3 4),comparable)] = true := rfl
example : present7 [((2,[]),[(.lHidden,[.hook 4])])] 2 [] [(.lHidden,[.hook 5])] = false := rfl
example : exprEqb (.viewAsValue (0,[])) (.viewAsValue (0,[])) = false := rfl
example : [Job.watchMut 1 (0,[]) [], .setMut 1 (.int 1), .lastMut 1,
    .watchAt 1 (.Via 0 []) [], .touchAt 1].any (fun j => jobEqb j j) = false := rfl

private def d0 := mainD intTy
private def full : Facts := [.int true]
private def cleared : Facts := [.int false]
private def readX := Job.inspect (.copyInt (.Owner (0,[])))
private def setX := Job.assign (.Owner (0,[])) (.lit (.int 8))
private def reject : Kont := fun _ _ => false
private def loop : LJ := (.lOpen (.iter 1 2),[.retireLocal 0])
private def block : LJ := (.lOpen .block,[.hook 0])
private def prog : Program := ⟨[],fun _ => none,fun n => if n == 2 then some (.Owner (0,[]),3) else none⟩

example : jobsOk d0 [] false [setX,readX,.retireLocal 0] cleared (factsEqB cleared) = true := rfl
example : jobsOk d0 [] false [.retireLocal 0,readX] full (fun _ => true) = false := rfl
example : jobsOk d0 [] false [.retireLocal 1] full (fun _ => true) = false := rfl
example : jobsOk d0 [] true [.hook 0,.assert true,.assert false,readX] full (fun _ => false) = true := rfl
example : jobsOk d0 [] true [.raise] [] (fun _ => false) = true := rfl
example : [readX,setX,.retireLocal 0].any (fun j => jobsOk d0 [] true [j] full (fun _ => true)) = false := rfl
example : jobsOk d0 [] false [.touch 1] full (fun _ => true) = false := rfl
example : symWhy (.brk (.record (.int 1) (.unit ()))) = .wBreak (.record intTy (.unit ())) := rfl
example : unw prog d0 [((4,full),[loop])] reject [block,loop] full (.wFall 4) = true := rfl
example : unw prog d0 [((1,cleared),[])] reject [block,loop] full .wAgain = true := rfl
example : unw prog d0 [((3,full),[])] reject [block,loop] full (.wBreak intTy) = true := rfl
example : unw prog d0 [((3,cleared),[])] reject [loop] full (.wBreak intTy) = false := rfl
example : sink7 prog d0 [] (give3Main intTy cleared) [loop,block] .give intTy full = true := rfl
example : unw prog d0 [] reject [] [] .wAgain = false := rfl

private def atNode (node : Node) (rows : List Row7) (ls : List LJ) :=
  node7Ok {prog with code := fun _ => some node} d0 rows reject ((0,full),ls)
example : atNode (.openRegion (.iter 1 2) 1) [((1,full),[(.lOpen (.iter 1 2),[])])] [] = true := rfl
example : atNode (.declare 1 2) [((2,full),[(.lOpen .block,[.hook 0,.retireLocal 1])])] [block] = true := rfl
example : atNode (.defer [readX] 2) [((2,full),[(loop.1,[readX,.retireLocal 0])])] [loop] = true := rfl
example : atNode (.defer [.retireLocal 0] 2) [((2,full),[(.lOpen .block,[.retireLocal 0,.hook 0])])]
    [block] = false := rfl
example : atNode (.perform readX 2) [((2,full),[])] [] = true := rfl
example : atNode (.perform (.retireLocal 0) 2) [((2,cleared),[])] [] = false := rfl
example : atNode .continueLoop [((1,cleared),[])] [loop] = true := rfl
example : atNode (.fallTo 2) [((2,cleared),[])] [loop] = true := rfl
example : atNode (.eval (.atom (.lit (.int 4))) .leave) [((3,full),[])] [loop] = true := by
  simp only [atNode,node7Ok,GraphRegion.eval5Atom]; rfl

open GraphView.Controls (graph pick init view)
private def selections : List Row7 := [((2,init),[(view .Fst,[]),block]),((2,init),[(view .Snd,[]),block])]
example : node7Ok graph d0 selections reject ((1,init),[block]) = true := by rfl
example : node7Ok graph d0 [((2,init),[(view .Snd,[]),block])] reject
    ((1,init),[block]) = false := by rfl
example : node7Ok graph pick [] reject ((5,[]),[block]) = true := rfl
example : node7Ok graph pick [] reject ((5,[]),[loop]) = false := rfl
example : atNode (.endChild 2) [((2,full),[(.lHidden,[])])] [(view .Snd,[])] = true := rfl
example : atNode (.endChild 2) [((2,full),[(.lHidden,[])])] [(view .Snd,[.hook 1])] = false := rfl

-- The child footprint prevents retirement of its owner while the child is active.
private def child := Level.lChild .Shared (.loc (0,[])) ⟨[],.loc (0,[])⟩ [(.Shared,.loc (0,[]))]
example : atNode (.borrow .Shared (.Owner (0,[])) 2) [((2,full),[(child,[]),block])] [block] = true := rfl
example : atNode (.fallTo 2) [((2,cleared),[])] [(child,[.retireLocal 0])] = false := rfl
example : atNode (.declare 0 2) [] [] = false := rfl
example : atNode (.defer [.hook 0] 2) [] [] = false := rfl
example : sink7 prog d0 [((1,full),[block])] reject [block] (.ignore 1) intTy full = true := rfl
example : sink7 prog d0 [((1,full),[block])] reject [block] (.store (.Owner (0,[])) 1)
    intTy cleared = true := rfl
example : sink7 prog d0 [((1,full),[]),((2,full),[])] reject [] (.test 1 2) intTy full = true := rfl
example : sink7 prog d0 [((1,full),[])] reject [] (.test 1 2) intTy full = false := rfl
example : unw prog d0 [((3,full),[])] reject [(.lOpen (.iter 1 9),[])] full (.wBreak intTy) = false := rfl
example : unw prog d0 [((3,full),[(child,[])])] reject [(.lOpen (.iter 1 2),[]),(child,[])] full (.wBreak intTy) = false := rfl
example : node7Ok graph pick [] reject ((5,[]),[(.lHidden,[.raise])]) = true := rfl
example : node7Ok graph d0 [] reject ((5,[]),[(.lHidden,[.raise])]) = false := rfl

end Core0.GraphJobs.Statements
