import Pilot.BackfillGraphScopeAuth

set_option autoImplicit false
namespace Core0.GraphScope
open Pilot.Memory Pilot.Ownership GraphForward GraphCheck
open Core1 (Grant readyAt)
open Core2 (Scope Definition calleeLayout calleeScope inputsOk protect)
open CapturePrefix (shapeEqSpec)

variable (P : Facts) (c : Scope) (d : Definition) (gs : List (Option Grant))
local notation "IL" => calleeLayout P.length d
local notation "CS" => calleeScope c gs

theorem readySrcSound (inputs : inputsOk P c d gs) (G : Facts) (m : mode) (s : Source) (t : Ty)
    (v : valid d (m,s) = true) (rd : readySrc d G s t = true) : readyAt (P ++ G) (rplace IL CS s) t := by
  cases s with
  | loc q =>
    simp only [readySrc,GraphCall.readyB] at rd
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
    have vm : valid d (mn,.param n fs) = true := by simp [valid,validSource,formal,lm,GraphCall.mayUseOwn]
    obtain ⟨g,_,pl,_,_,_,field⟩ := parPlace P c d gs inputs mn n fs vm
    rw [auth] at field
    rw [pl, ← (Prod.mk.inj (Option.some.inj field)).1]
    exact ⟨b,reach G⟩

theorem srcReadySound (inputs : inputsOk P c d gs) (G : Facts) (m : mode) (s : Source)
    (v : valid d (m,s) = true) (rd : srcReady d G s = true) : available (P ++ G) (rplace IL CS s) := by
  cases s with
  | loc q =>
    simp only [srcReady] at rd
    split at rd <;> try contradiction
    rename_i a got
    exact ⟨a,(Core1.getLocalBase (I := IL) (P := P) G q rfl).trans got,(readyTreeBSpec _).mp rd⟩
  | param n fs =>
    obtain ⟨pn,tn,mn,f,_,_⟩ := validPar _ _ _ _ v
    simp only [srcReady,f] at rd
    cases pathEq : getFields fs tn with
    | none => simp [pathEq] at rd
    | some t =>
      have r : readySrc d G (.param n fs) t = true := by simp [readySrc,f,pathEq,shapeEqRefl]
      obtain ⟨b,got,ok,_⟩ := readySrcSound P c d gs inputs G m _ t v r
      exact ⟨b,got,ok⟩

theorem symAtom3Sound (inputs : inputsOk P c d gs) (dis : disjointGrants gs) (ls : List Level)
    (G : Facts) (e : Expr) (t : Ty) (H : Facts) (w : wfl d ls) (h : symAtom3 d ls G e = some (t,H)) :
    Core2.atomType IL (rscope IL CS ls) P G e t H := by
  cases e <;> simp only [symAtom3] at h <;> try contradiction
  case lit => cases h; exact ⟨rfl,.literal⟩
  case copyInt a =>
    split at h <;> try contradiction
    rename_i s ch auth
    split at h <;> try contradiction
    rename_i rd
    cases h
    obtain ⟨real,v,_⟩ := sauthSound P c d gs inputs dis ls .Shared a s ch w auth
    change Core2.authorize IL (rscope IL CS ls) .Read a = _ at real
    refine ⟨by simp [Core2.atomAllowed,Core2.copyAllowed,real],.copy (Core2.authorizeParts real).1 ?_⟩
    obtain ⟨b,got,ok,sh⟩ := readySrcSound P c d gs inputs G .Shared s intTy v rd
    cases b <;> try contradiction
    simp only [ready] at ok
    rw [ok] at got
    exact got
  case move q =>
    split at h <;> try contradiction
    rename_i k
    simp only [symAtom] at h
    split at h <;> try contradiction
    rename_i usable
    split at h <;> try contradiction
    split at h <;> try contradiction
    split at h <;> try contradiction
    cases h
    obtain ⟨ex,pn⟩ := permitRscope P c d gs inputs dis ls .Exclusive (.loc q) (.loc q) [] w rfl trivial k
    refine ⟨pn,.move ?_ (by assumption) ((readyTreeBSpec _).mp (by assumption)) (by assumption)⟩
    exact (Bool.and_eq_true _ _).mpr ⟨usable,ex⟩

theorem symWrite3Sound (inputs : inputsOk P c d gs) (dis : disjointGrants gs) (ls : List Level)
    (G : Facts) (a : access) (t : Ty) (H : Facts) (w : wfl d ls) (h : symWrite3 d ls G a t = some H) :
    Core2.writeType IL (rscope IL CS ls) P G a t H := by
  unfold symWrite3 at h
  split at h <;> try contradiction
  rename_i s ch auth
  obtain ⟨real,v,_⟩ := sauthSound P c d gs inputs dis ls .Exclusive a s ch w auth
  have raw := (Core2.authorizeParts real).1
  refine ⟨⟨_,_,real⟩,?_⟩
  cases a with
  | Owner q =>
    simp only [symWrite] at h
    split at h <;> try contradiction
    split at h <;> try contradiction
    rename_i old got
    split at h <;> try contradiction
    rename_i sh
    exact .owner raw got ((shapeEqSpec _ _).mp sh) h
  | Via n fs =>
    simp only at h
    split at h <;> try contradiction
    rename_i rd
    cases h
    exact .via raw (readySrcSound P c d gs inputs G .Exclusive s t v rd)

theorem argAtom3Sound (inputs : inputsOk P c d gs) (dis : disjointGrants gs) (ls : List Level)
    (S : List (mode × Source)) (G : Facts) (e : Expr) (t : Ty) (H : Facts) (w : wfl d ls)
    (v : ∀ x ∈ S, valid d x = true) (arg : argAtom3 d ls S G e = some (t,H)) :
    Core2.atomType IL (protect (rscope IL CS ls) (realL IL CS S)) P G e t H := by
  cases e <;> simp only [argAtom3] at arg <;> try contradiction
  case lit x => exact ⟨rfl,(symAtom3Sound P c d gs inputs dis ls G (.lit x) t H w arg).2⟩
  case move q =>
    split at arg <;> try contradiction
    rename_i clear
    obtain ⟨allowed,typed⟩ := symAtom3Sound P c d gs inputs dis ls G (.move q) t H w arg
    refine ⟨?_,typed⟩
    simp only [Core2.atomAllowed,protect,GraphCall.clearApp,clearRealLocal P c d gs inputs q S v clear,Bool.true_and]
    exact allowed

end Core0.GraphScope
