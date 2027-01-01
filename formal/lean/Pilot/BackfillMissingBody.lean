import Pilot.BackfillModulesProofs

set_option autoImplicit false

namespace Core0.MissingBody
open Pilot.Memory Pilot.Ownership CallGraph CallCases Modular Modules

def missing_body : Program :=
  ⟨recursive.functions, fun pc => if pc == 2 then none else recursive.code pc, recursive.receive⟩

theorem caller_still_proved : proves missing_body simple output root (CallGraph.start 0) [] := by
  apply segments missing_body simple output root root
  · intro _ _ h
    exact False.elim h
  let main := (CallGraph.start 0).here
  have ok := inputs [] []
  refine ⟨30, ok, [], [], intTy, [], rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  intro v _ hv
  change v = .int 0 at hv
  subst v
  refine ⟨ok, True.intro, slotOk 0, 2, ⟨main, unary, [none], .ignore 1⟩, [],
    List.Mem.head _, ⟨rfl, rfl, rfl⟩, ok, rfl, rfl, rfl, rfl, True.intro, ?_⟩
  intro k F ret
  cases ret with
  | byView _ _ _ _ _ _ _ sig | byScoped _ _ _ _ _ _ _ _ _ sig => cases sig
  | byValue t w sig hw =>
    refine ⟨ok, [], [], intTy, [], rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
    intro z _ hz
    change z = .int 1 at hz
    subst z
    refine ⟨ok, True.intro, slotOk 1, 2, ⟨main, unary, [none], .give⟩, [],
      List.Mem.head _, ⟨rfl, rfl, rfl⟩, ok, rfl, rfl, rfl, rfl, True.intro, ?_⟩
    intro j G back
    cases back with
    | byView _ _ _ _ _ _ _ sig | byScoped _ _ _ _ _ _ _ _ _ sig => cases sig
    | byValue u a sig ha =>
      change Core1.Result.owned intTy = .owned u at sig
      cases sig
      exact ⟨ha, rfl⟩

theorem missing_entry_unprovable : ¬ functionOk missing_body simple unary 2 := by
  intro h
  let saved : Saved := ⟨(CallGraph.start 0).here, unary, [none], .ignore 1⟩
  obtain ⟨_, atEntry, stable⟩ := h [] Core2.emptyScope [none] saved []
    ⟨rfl, rfl, rfl⟩ (inputs [] []) rfl rfl True.intro
  exact stable _ _ atEntry

theorem incomplete_library : ¬ library missing_body simple :=
  fun h => missing_entry_unprovable (h unary 2 (List.Mem.head _))

theorem reaches_missing_entry : run missing_body never [] = some .wrong := rfl

theorem missing_body_has_no_certificate (post : Value → Facts → Prop) :
    ¬ certified missing_body post 0 [] :=
  fun cert => graphSafety _ _ _ _ cert never 80 [] .wrong .nil reaches_missing_entry

end Core0.MissingBody

namespace Core0.MissingBodyAssumptions
open MissingBody

def audited := PProd.mk (PProd.mk (PProd.mk (PProd.mk caller_still_proved
  missing_entry_unprovable) incomplete_library) reaches_missing_entry) missing_body_has_no_certificate

end Core0.MissingBodyAssumptions
