import Pilot.BackfillModulesProofs

set_option autoImplicit false
namespace Core0.CallbackLink
open Pilot.Memory Pilot.Ownership CallGraph CallCases Modular Modules
open Core2 (Argument inputsOk emptyScope)

def binary := descriptor [(.byTake, intTy), (.byTake, intTy)] (.owned intTy)
def args (a b : Int) : List Argument := [.takeLiteral (.int a), .takeLiteral (.int b)]
def test (i y n : Nat) : Node := .eval (.atom (.copyInt (.Owner (i, [])))) (.test y n)
def answer (z : Int) : Node := .eval (.atom (.lit (.int z))) .give
def compare_graph (a b : Int) : Program :=
  ⟨[(plain, 1), (binary, 3)], ([.passCallback [1, 2] 0 1 [] [] .give,
    .applyCallback (args 1 1) (.ignore 2), .applyCallback (args a b) .give,
    test 0 4 5, test 1 6 7, test 1 8 6, answer 0, answer 1, answer (-1)] : List Node).get?,
    fun _ => none⟩

def admits_call : Domain := fun _ pc P c gs cb =>
  P = [] ∧ c = emptyScope ∧
  if pc == 1 then gs = [] ∧ cb = some (1, 0) else gs = [none, none]

def both : Facts := [.int true, .int true]

set_option maxHeartbeats 6500000 in
theorem comparator (a b : Int) : functionOk (compare_graph a b) admits_call binary 3 := by
  rintro P c G ⟨f, d, grants, dst⟩ tail ⟨rfl, rfl, h⟩ _ hd hg _
  change G = [none, none] at h
  change d = binary at hd
  change grants = G at hg
  subst d grants G
  let saved : Saved := ⟨f, binary, [none, none], dst⟩
  let frame := (entry binary 3 [] emptyScope [none, none] saved tail).here
  apply segments _ _ _ _ root
  · intro _ _ h; cases h
  refine ⟨18, [], both, intTy, both, rfl, rfl, ⟨rfl, .copy (p := x) (via := []) rfl rfl⟩, ?_⟩
  intro v hv _
  obtain ⟨z, rfl⟩ := intForm v hv
  change segment (compare_graph a b) admits_call impossible (ResultAt [] saved tail) root 15 ⟨frame, saved :: tail, .atPc (if z == 0 then 5 else 4)⟩ both
  split
  all_goals
    refine ⟨[], both, intTy, both, rfl, rfl, ⟨rfl, .copy (p := (1, [])) (via := []) rfl rfl⟩, ?_⟩
    intro u hu _
    obtain ⟨w, rfl⟩ := intForm u hu
    rcases w with (_ | _) | _
  all_goals
    refine ⟨[], both, intTy, both, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
    intro v _ he
    first | change v = .int 0 at he | change v = .int 1 at he | change v = .int (-1 : Int) at he
    subst v
    exact ⟨Nat.zero_le _, .byValue intTy _ rfl rfl⟩

theorem binary_inputs : inputsOk [] emptyScope binary [none, none] := by
  refine ⟨?_, ?_, ?_⟩
  · intro g h; cases h
  · intro g h; cases h
  · intro n pm t m hp hm
    match n with
    | 0 | 1 => cases hp; cases hm
    | 2 | _+3 => cases hp

set_option maxHeartbeats 3200000 in
set_option maxRecDepth 8192 in
theorem receiver (a b : Int) : functionOk (compare_graph a b) admits_call plain 1 := by
  rintro P c G ⟨f, d, grants, dst⟩ tail ⟨rfl, rfl, h⟩ _ hd hg _
  change G = [] ∧ incoming [⟨f, d, grants, dst⟩] = some (1, 0) at h
  change d = plain at hd
  change grants = G at hg
  obtain ⟨rfl, target⟩ := h
  subst d grants
  cases dst <;> try (cases target; done)
  case carry fn count after _ =>
    change some (fn, count) = some (1, 0) at target
    cases target
    let saved : Saved := ⟨f, plain, [], .carry 1 0 after⟩
    let frame := (entry plain 1 [] emptyScope [] saved tail).here
    apply segments _ _ _ _ root
    · intro _ _ h; cases h
    refine ⟨40, binary_inputs, [], [], intTy, [], rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
    intro v _ hv
    change v = .int 1 at hv
    subst v
    refine ⟨[], [], intTy, [], rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
    intro u _ hu
    change u = .int 1 at hu
    subst u
    refine ⟨binary_inputs, True.intro,
      All₂.cons (.int (fun _ => ⟨1, rfl⟩)) (.cons (.int (fun _ => ⟨1, rfl⟩)) .nil),
      3, ⟨frame, binary, [none, none], .ignore 2⟩, saved :: tail, List.Mem.tail _ (.head _),
      ⟨rfl, rfl, rfl⟩, binary_inputs, rfl, rfl, rfl, rfl, True.intro, ?_⟩
    intro k F result
    cases result with
    | byView _ _ _ _ _ _ _ sig | byScoped _ _ _ _ _ _ _ _ _ sig => cases sig
    | byValue t v sig hv =>
      cases sig
      obtain ⟨z, rfl⟩ := intForm v hv
      refine ⟨binary_inputs, [], [], intTy, [], rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
      intro v _ hv
      change v = .int a at hv
      subst v
      refine ⟨[], [], intTy, [], rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
      intro u _ hu
      change u = .int b at hu
      subst u
      refine ⟨binary_inputs, True.intro,
        All₂.cons (.int (fun _ => ⟨a, rfl⟩)) (.cons (.int (fun _ => ⟨b, rfl⟩)) .nil),
        3, ⟨frame, binary, [none, none], .give⟩, saved :: tail, List.Mem.tail _ (.head _),
        ⟨rfl, rfl, rfl⟩, binary_inputs, rfl, rfl, rfl, rfl, True.intro, ?_⟩
      intro j A result
      cases result with
      | byView _ _ _ _ _ _ _ sig | byScoped _ _ _ _ _ _ _ _ _ sig => cases sig
      | byValue t w sig hw =>
        cases sig
        obtain ⟨u, rfl⟩ := intForm w hw
        exact ⟨Nat.zero_le _, .byValue intTy _ rfl rfl⟩

theorem linked_comparator (a b : Int) : certified (compare_graph a b) output 0 [] := by
  apply link _ admits_call
  · intro d pc h
    change (d, pc) ∈ [(plain, 1), (binary, 3)] at h
    simp only [List.mem_cons, List.not_mem_nil, or_false, Prod.mk.injEq] at h
    rcases h with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
    · exact receiver a b
    · exact comparator a b
  · apply segments _ _ _ _ root
    · intro _ _ h; cases h
    refine ⟨16, noInputs, noInputs, True.intro, All₂.nil, 1,
      ⟨(CallGraph.start 0).here, plain, [], .carry 1 0 .give⟩, [], .head _,
      ⟨rfl, rfl, rfl, rfl⟩, noInputs, rfl, rfl, rfl, rfl, True.intro, ?_⟩
    intro k F result
    cases result with
    | byView _ _ _ _ _ _ _ sig | byScoped _ _ _ _ _ _ _ _ _ sig => cases sig
    | byValue t v sig hv => cases sig; exact ⟨hv, rfl⟩

theorem compare_less : run (compare_graph 0 1) never [] = some (.done (.int (-1 : Int)) [] []) := rfl
theorem compare_equal : run (compare_graph 1 1) never [] = some (.done (.int 0) [] []) := rfl
theorem compare_greater : run (compare_graph 1 0) never [] = some (.done (.int 1) [] []) := rfl

set_option maxHeartbeats 3000000 in
theorem comparison_result (a b : Int) : run (compare_graph a b) never [] =
    some (.done (.int (if a == 0 then (if b == 0 then 0 else (-1 : Int))
                       else (if b == 0 then 1 else 0))) [] []) := by
  rcases a with (_ | _) | _ <;> rcases b with (_ | _) | _ <;> rfl

end Core0.CallbackLink
