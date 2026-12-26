import Pilot.BackfillGraphNamesTop

set_option autoImplicit false
namespace Core0.GraphNames.Statements
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphForward GraphScope
open Core2 (Definition Scope)

-- Do not turn the forward implication into an equivalence for arbitrary grants.
theorem selected_parameter :
    let C : Scope := ⟨⟨[Core1.lendGrant .Shared (7,[.Fst]) []],[some 0]⟩,[]⟩
    let nm := sbind no_names 3 (.param 0 [.Snd]) [.Fst]
    let ns : Live.Names := ⟨renv ⟨5,[]⟩ C (sact nm), fun _ => [.Fst], []⟩
    snamed nm 3 = none ∧ Live.selected ns 3 = some (7,[.Fst,.Snd,.Fst]) ∧
    named ⟨⟨8,[]⟩,C,[],ns⟩ 3 = none ∧
    named ⟨⟨5,[]⟩,C,[],ns⟩ 3 = some (.copyInt (.Owner (2,[.Fst,.Snd,.Fst]))) :=
  ⟨rfl,rfl,rfl,rfl⟩

theorem selected_local :
    let nm := sbind no_names 2 (.loc (0,[.Fst])) [.Snd]
    let ns := Live.bind Live.empty 2 (8,[.Fst]) [.Snd]
    snamed nm 2 = some (.copyInt (.Owner (0,[.Fst,.Snd]))) ∧ snamed nm 3 = none ∧
    snamed (([(2,.scalar)],[(2,[.Snd])]),[]) 2 = none ∧
    named ⟨⟨8,[]⟩,Core2.emptyScope,[],ns⟩ 2 = some (.copyInt (.Owner (0,[.Fst,.Snd]))) :=
  ⟨rfl,rfl,rfl,rfl⟩

theorem stale_suffix (d : Definition) (I : Core1.Layout) (C : Scope) :
    nrel d I C (([(3,.scalar)],[]),[]) ⟨[(3,.scalar)],fun _ => [.Fst],[]⟩ ∧
    ¬ nrel d I C (sbind no_names 3 (.loc (0,[])) [])
      (Live.bind Live.empty 3 (I.bottom,[]) [.Fst]) := by
  constructor
  · refine ⟨rfl,rfl,?_,fun _ h => by cases h⟩
    intro n s h
    simp only [sact, slookup] at h
    split at h <;> cases h
  · intro r
    cases r.2.2.1 3 (.loc (0,[])) rfl

theorem active_layers :
    let c : Scope := ⟨Core1.emptyScope,[(.Shared,(2,[]))]⟩
    let ns : Live.Names := ⟨[(1,.loan (6,[])),(1,.loan (6,[]))],fun _ => [.Fst],[⟨0,(3,[]),[.Snd]⟩]⟩
    let f : Activation := ⟨⟨5,[]⟩,c,[],ns⟩
    (effective f).pending = [(.Shared,(6,[])),(.Shared,(6,[])),(.Exclusive,(8,[])),(.Shared,(2,[]))] ∧
    (guarding f Core2.emptyScope [⟨2,(0,[.Fst]),[.Snd]⟩]).pending =
      [(.Shared,(6,[])),(.Shared,(6,[])),(.Exclusive,(5,[.Fst]))] := ⟨rfl,rfl⟩

theorem membership_only (g : Core1.Scope) (a b : mode × place) :
    same ⟨g,[a,b,a]⟩ ⟨g,[b,a]⟩ := by
  refine ⟨rfl,?_⟩
  intro x
  simp only [List.mem_cons,List.not_mem_nil,or_false]
  exact ⟨fun h => h.elim Or.inr id, fun h => Or.inr h⟩

theorem pending_failure :
    let X := Core2.protect Core2.emptyScope [(.Exclusive,(5,[]))]
    let I : Core1.Layout := ⟨5,[]⟩
    Core2.authorize I X .Read (.Owner (0,[])) = none ∧
    Core2.authorize I Core2.emptyScope .Read (.Owner (0,[])) = some ((5,[]),[]) ∧
    Core2.reserve I X true [] [(.byBorrow,intTy)] [.lend (.Owner (0,[]))] = none ∧
    Core2.reserve I X false [] [] [.takeMove (0,[])] = none := ⟨rfl,rfl,rfl,rfl⟩

private def d := mainD intTy
private def full : Facts := [.int true]
private def accept : snm → Facts → Bool := fun _ _ => true
private def finish : snm → Facts → Bool := fun nm G => snm_eqb nm no_names && factsEqB G full
private def setX := Job.assign (.Owner (0,[])) (.lit (.int 9))
private def watchX := Job.watch 1 (0,[]) []
private def mutX := Job.watchMut 1 (0,[]) []

theorem top_rejection :
    let L : List (mode × Source) := [(.Shared,.loc (0,[]))]
    top_atom d [] L full (.move (0,[])) = none ∧
    top_atom d [] L full (.copyInt (.Owner (0,[]))) = some (intTy,full) ∧
    top_write d [] L full (.Owner (0,[])) intTy = none ∧
    top_atom d [] [] full (.viewAsValue (0,[])) = none ∧
    top_atom d [] [] full (.copyInt (.Via 0 [])) = none ∧
    top_write d [] [] full (.Via 0 []) intTy = none ∧
    top_write d [] [] full (.Owner (0,[])) (.record intTy intTy) = none :=
  ⟨rfl,rfl,rfl,rfl,rfl,rfl,rfl⟩

theorem panic_paths :
    let reject : snm → Facts → Bool := fun _ _ => false
    jobs8 d [] true [.hook 1,.assert true,.assert false,setX] no_names full reject = true ∧
    jobs8 d [] false [.raise,.alias 0 0] no_names full reject = true ∧
    jobs8 d [] true [.hook 1,.assert true] no_names full reject = false ∧
    jobs8 d [] false [.alias 0 0,.raise] no_names full accept = false := ⟨rfl,rfl,rfl,rfl⟩

theorem free_paths :
    let nm := swriters (sbind no_names 1 (.loc (0,[])) []) [⟨3,(0,[]),[]⟩]
    jobs8 d [] true [.alias 2 1,.last 1,.last 2,.lastMut 3] nm full finish = true ∧
    [Job.inspect (.lit (.int 1)),setX,.retireLocal 0,watchX,.watchAt 1 (.Owner (0,[])) [],mutX].any
      (fun j => jobs8 d [] true [j] no_names full accept) = false ∧
    [Job.touch 1,.touchAt 1].any (fun j => jobs8 d [] true [j] (sbind no_names 1 (.loc (0,[])) []) full accept) = false ∧
    jobs8 d [] true [.setMut 3 (.int 8)] (swriters no_names [⟨3,(0,[]),[]⟩]) full accept = false :=
  ⟨rfl,rfl,rfl,rfl⟩

theorem shared_paths :
    jobs8 d [] false [watchX,.alias 2 1,.last 1,.touch 2,.touchAt 2,.last 2,setX] no_names full finish = true ∧
    jobs8 d [] false [watchX,.last 1,.touch 1] no_names full accept = false ∧
    jobs8 d [] false [watchX,.alias 2 1,.last 1,setX] no_names full accept = false ∧
    jobs8 d [] false [watchX,.retireLocal 0] no_names full accept = false ∧
    jobs8 d [] false [.retireLocal 0,setX,.inspect (.copyInt (.Owner (0,[])))] no_names full finish = true ∧
    jobs8 d [] false [.retireLocal 0,watchX] no_names full accept = false := ⟨rfl,rfl,rfl,rfl,rfl,rfl⟩

theorem readiness_paths :
    let partialRoot : Facts := [.record (.int true) (.int false)]
    jobs8 d [] false [.watch 1 (0,[]) [.Fst]] no_names partialRoot accept = false ∧
    jobs8 d [] false [.watch 1 (0,[]) [.Snd]] no_names full accept = false ∧
    jobs8 d [] false [.watchMut 1 (0,[]) [.Fst]] no_names partialRoot accept = false ∧
    jobs8 d [] false [.watchAt 2 (.Owner (0,[])) [.Snd]] no_names full accept = false ∧
    jobs8 d [] false [.touchAt 2] (([(2,.scalar)],[]),[]) full accept = false ∧
    jobs8 d [] false [.touchAt 2] (sbind no_names 2 (.loc (0,[])) [.Fst]) full accept = false :=
  ⟨rfl,rfl,rfl,rfl,rfl,rfl⟩

theorem grant_paths :
    let fn := { d with parameters := [(.byBorrow,.record intTy intTy)] }
    let j := Job.watchAt 2 (.Via 0 []) [.Snd]
    jobs8 fn [] false [j,.touchAt 2,.last 2] no_names [] accept = true ∧
    jobs8 fn [] false [j,.touch 2] no_names [] accept = false ∧
    jobs8 fn [.lHidden] false [j] no_names [] accept = false ∧
    jobs8 fn [] false [.watchAt 2 (.Via 0 [.Fst]) [.Snd]] no_names [] accept = false := ⟨rfl,rfl,rfl,rfl⟩

theorem writer_paths :
    let set := Job.setMut 1 (.int 8)
    jobs8 d [] false [mutX,set,.lastMut 1,watchX,.touch 1,.last 1] no_names full finish = true ∧
    jobs8 d [] false [mutX,mutX] no_names full accept = false ∧
    jobs8 d [] false [mutX,set,setX] no_names full accept = false ∧
    jobs8 d [] false [mutX,watchX] no_names full accept = false ∧
    jobs8 d [] false [mutX,.lastMut 1,set] no_names full accept = false ∧
    jobs8 d [] false [.lastMut 1] no_names full accept = false ∧
    jobs8 d [] false [set] (swriters no_names [⟨1,(0,[]),[]⟩,⟨2,(0,[]),[]⟩]) full accept = false :=
  ⟨rfl,rfl,rfl,rfl,rfl,rfl,rfl⟩

theorem writer_selection :
    let nm := swriters no_names [⟨1,(0,[]),[.Snd]⟩]
    let G : Facts := [.record (.int true) (.int true)]
    jobs8 d [] false [.watchMut 1 (0,[]) [.Snd],.setMut 1 (.int 3)] no_names G
      (fun b H => snm_eqb b nm && factsEqB H G) = true ∧
    jobs8 d [] false [.setMut 1 (.unit ())] nm G accept = false ∧
    jobs8 d [] false [.watch 2 (0,[.Fst]) []] nm G accept = false := ⟨rfl,rfl,rfl⟩

theorem equality_paths :
    let a : snm := (([(0,.loan (.param 1 [])),(0,.scalar)],[(7,[])]),[⟨0,(1,[]),[.Fst]⟩])
    snm_eqb a a = true ∧ snm_eqb a ((a.1.1,[]),a.2) = false ∧
    snm_eqb a ((a.1.1.reverse,a.1.2),a.2) = false ∧
    snm_eqb a (swriters a [⟨0,(1,[]),[.Snd]⟩]) = false ∧
    snm_eqb a (swriters a [⟨0,(1,[.Fst]),[]⟩]) = false ∧
    snm_eqb a (swriters a [⟨1,(1,[]),[.Fst]⟩]) = false := ⟨rfl,rfl,rfl,rfl,rfl,rfl⟩

end Core0.GraphNames.Statements
