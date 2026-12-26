import Pilot.BackfillGraphScoped

set_option autoImplicit false
namespace Core0.GraphScoped.Controls
open Pilot.Memory Pilot.Ownership GraphForward GraphScope GraphNames
open Core1 (Formals lendGrant)
open Core2 (inputsOk protect emptyScope extend authorize atomAllowed)

def ps : Formals := [(.byTake,intTy),(.byBorrow,intTy)]
def pair : ScopedResult := ⟨.record intTy intTy,.default false⟩
def field_source := Source.loc (0,[.Fst])
def plans : List (Option Plan) := [none,some ((.Shared,field_source),⟨[],field_source⟩)]
def G : Facts := [.record (.int true) (.int true)]
def next (pc k : Nat) (s : Source) : ScopedRow :=
  ((((pc,G ++ [mark true pair.payload]),[]),no_names),(k,s))
def check (rows : List ScopedRow) := scoped_cont rows ps pair plans 7 G [] no_names

theorem accepts : check [next 7 1 field_source] = true := rfl
theorem cannot_mix_rows :
    check [next 7 1 (.loc (0,[.Snd])),next 8 1 field_source,next 7 0 field_source] = false := rfl
theorem needs_initialized_result :
    check [((((7,G ++ [mark false pair.payload]),[]),no_names),(1,field_source))] = false := rfl
theorem restricted :
    single_origin ps ⟨intTy,.named []⟩ = none ∧ single_origin ps ⟨intTy,.named [0]⟩ = none ∧
    single_origin ps ⟨intTy,.named [2]⟩ = none ∧ single_origin [(.byMut,intTy)] pair = none ∧
    single_origin [(.byBorrow,intTy),(.byBorrow,intTy)] pair = none ∧
    scoped_cont [next 7 1 field_source] ps pair [none,none] 7 G [] no_names = false :=
  ⟨rfl,rfl,rfl,rfl,rfl,rfl⟩

def layout1 : Core1.Layout := ⟨1,[]⟩
def outer := protect emptyScope [(.Shared,(0,[]))]
def args := realG3 layout1 emptyScope plans
def M : Store := [occupied (.unit ()),occupied (.record (.int 3) (.int 4))]
def v : Value := .record (.int 5) (.int 6)

theorem handoff : bind_scoped ps pair args outer M v =
    some (M ++ [occupied v],protect outer [(.Shared,(2,[])),(.Shared,(1,[.Fst]))]) := rfl
theorem malformed : bind_scoped ps pair args outer M (.unit ()) = none ∧
    bind_scoped ps pair [none,none] outer M v = none ∧
    bind_scoped ps pair [none,some (lendGrant .Exclusive (1,[.Fst]) [])] outer M v = none :=
  ⟨rfl,rfl,rfl⟩
theorem exclusion :
    (match bind_scoped ps pair args outer M v with
    | some (_,X) => authorize layout1 X .Change (.Owner (0,[])) = none ∧
        authorize layout1 X .Change (.Owner (0,[.Snd])) = some ((1,[.Snd]),[]) ∧
        authorize layout1 X .Read (.Owner (0,[.Fst])) = some ((1,[.Fst]),[]) ∧
        authorize layout1 X .Change (.Owner (1,[.Snd])) = none ∧
        atomAllowed layout1 X (.move (0,[.Fst])) = false ∧ atomAllowed layout1 X (.move (1,[])) = false
    | none => False) := by exact ⟨rfl,rfl,rfl,rfl,rfl,rfl⟩

theorem checked_frame : ∃ s, next 7 1 s ∈ [next 7 1 field_source] ∧
    bind_scoped ps pair args outer M v = some (M ++ [occupied v],
      protect outer (realL layout1 emptyScope [(.Shared,.loc (1,[])),(.Shared,s)])) := by
  let d0 := CallCases.descriptor [] (.owned intTy)
  let d := CallCases.descriptor ps (.owned pair.payload)
  have inp : inputsOk [.unit true] outer d0 [] := by
    refine ⟨?_,?_,?_⟩
    · simp [Core1.scopeBounded,Core2.calleeScope,outer,protect,emptyScope,Core1.calleeScope,Core1.install,Core1.emptyScope]
    · simp [outer,protect,emptyScope]
    · intro n pm t m e
      change ([] : Formals)[n]? = _ at e
      simp at e
  have dis : disjointGrants [] := by simp [disjointGrants]
  have store : Matches ([.unit true] ++ G) M :=
    .cons (filled (.unit ())) (.cons (filled (.record (.int 3) (.int 4))) .nil)
  obtain ⟨_,_,s,_,_,row,_,bind,_⟩ := scoped_back_frame d0 [.unit true] outer [] [] [] no_names Live.empty d
    [.takeLiteral (.int 0),.lend (.Owner (0,[.Fst]))] [(.Shared,field_source)] plans G pair
    [next 7 1 field_source] 7 M v inp dis trivial (nrel_empty _ _ _) (by simp [GraphNested.VS])
    rfl rfl store rfl accepts
  exact ⟨s,row,bind⟩

theorem delegated :
    let X := extend outer (lendGrant .Exclusive (1,[]) [])
    authorize layout1 X .Change (.Via 0 [.Fst]) = some ((1,[.Fst]),[0]) ∧
    match bind_scoped ps pair [none,some (lendGrant .Shared (1,[.Fst]) [0])] X M v with
    | some (_,Y) => authorize layout1 Y .Change (.Via 0 [.Fst]) = none ∧
        authorize layout1 Y .Read (.Via 0 [.Fst]) = some ((1,[.Fst]),[0]) ∧
        authorize layout1 Y .Change (.Via 0 [.Snd]) = some ((1,[.Snd]),[0])
    | none => False := by exact ⟨rfl,rfl,rfl,rfl⟩

theorem recovery :
    scoped_cont [next 7 1 field_source] ps pair
      [none,some ((.Exclusive,field_source),⟨[],field_source⟩)] 7 G [] no_names = false ∧
    check [next 7 0 field_source,next 7 1 field_source] = true ∧
    authorize layout1 outer .Change (.Owner (0,[.Fst])) = some ((1,[.Fst]),[]) ∧
    atomAllowed layout1 outer (.move (0,[.Fst])) = true := ⟨rfl,rfl,rfl,rfl⟩

end Core0.GraphScoped.Controls
