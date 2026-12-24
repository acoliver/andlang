import Pilot.BackfillCallGraphProofs

/- Coverage: formal/theories/CallGraph.v at 651f78937756ae98d1a56e7e1a6d632ed6378909
   Blob 96f7ccbc4319a56432c5fee13a52285220689e75. Top-level source declarations only.

   Source lines | Source group                         | Pilot module             | Covered
   9-127        | job through start                    | BackfillCallGraph        | 20/20
   131-193      | public_sink through closure_step     | BackfillCallGraph        |  8/8
   194-231      | hide_child through seal              | BackfillCallGraph        |  6/6
   232-386      | node_step through deliver_step       | BackfillCallGraphDecoder |  7/7
   387-463      | return_step through unwind_step      | BackfillCallGraphDecoder |  3/3
   464-522      | capture_prefix through dispatch_node | BackfillCallGraphDecoder | 10/10
   523-607      | decode                               | BackfillCallGraphDecoder |  1/1
   608-end      | certified, graph_safety              | BackfillCallGraphProofs  |  2/2
   Total        |                                      |                          | 57/57

   Names use PascalCase for types and lower camelCase for functions and cases.
   Exceptions: seal → sealScope; Break/Return → brk/ret; Open → openRegion;
   Continue → continueLoop; At → atPc. N uses Nat, Z uses Int. Record constructors
   use .mk (Frame → Activation.mk, State → Control.mk). The decoder covers all
   15 jobs, 5 exits, 12 sinks, 15 nodes and 14 phases. -/

set_option autoImplicit false

namespace Core0.CallGraph.Statements
open Pilot.Memory Pilot.Ownership

example : List (Core2.Definition × Nat) → (Nat → Option Node) →
    (Nat → Option (access × Nat)) → Program := Program.mk
example : loans → Option Captures.Body → List Captures.Use → Nat → Node := Node.withClosure
example : Core2.Definition → Nat → Core1.Formals → List Core2.Argument → Store →
    List (Option Core1.Grant) → Core2.Scope → Sink → Phase := Phase.gather
example : Program → Control → Effects.Effect Control := decode

-- Expand the initial frame and closure condition independently of start and certified.
example (g : Program) (post : Value → Facts → Prop) (pc : Nat) (F : Facts) :
    certified g post pc F ↔ ∃ inv : Control → Facts → Prop,
      inv ⟨⟨Core1.mainLayout, Core2.emptyScope, [], Live.empty⟩, [], .atPc pc⟩ F ∧
      ∀ k A, inv k A → Effects.checks post inv (decode g k) A := Iff.rfl

example : ∀ (g : Program) (post : Value → Facts → Prop) (pc : Nat) (F : Facts),
    certified g post pc F → ∀ (fails : Nat → Bool) (fuel : Nat) (M : Store)
      (out : Effects.Outcome Control), Matches F M →
    Effects.observe fails (decode g) fuel (start pc) M [] = some out →
    match out with
    | .wrong => False
    | .done v N _ => ∃ G, Matches G N ∧ post v G
    | .aborted r _ _ => Panics.defined r
    | .more _ _ _ => True := @graphSafety

example (n : Nat) (b : Captures.Body) : boundb n b = true ↔ Captures.bound n b :=
  boundbExact n b
example (body : List Job) (us : List Captures.Use) :
    (usesOf body us).isSome = true ↔ Captures.Use.saveClosure ∉ us := usesOfExact body us

-- Reduction checks cover both the decoder and the inherited interpreter.
private def literal : Program := ⟨[], fun _ => some (.eval (.atom (.lit (.int 7))) .give), fun _ => none⟩
example : Effects.observe (fun _ => false) (decode literal) 4 (start 0) [] [] =
    some (.done (.int 7) [] []) := rfl
example : Effects.observe (fun _ => false) (decode literal) 3 (start 0) [] [] = none := rfl
example : Effects.observe (fun _ => true)
    (decode {literal with code := fun _ => some (.perform (.hook 3) 0)}) 2 (start 0) [] [] =
    some (.aborted (.hookPanic 3) [] [.user 3]) := rfl
example : decode literal {start 0 with doing := .selectingMut 1 (0, []) 2 9 (.int ())} =
    .panic (.badIndex 2 1) := rfl
example : decode literal {start 0 with doing := .jobs [.touchAt 3] [] (.atPc 1)} = .bad := rfl
example : decode {literal with code := fun _ => some (.withClosure [] (some (.inspect 0 [])) [] 1)}
    (start 0) = .bad := rfl
example : publicSink (.bindScoped (.store (.Owner (0, [.Fst])) 1)) = false := rfl
example : publicSink (.bindScoped (.store (.Owner (0, [])) 1)) = true := rfl
example : publicSink (.carry 0 0 .give) = false := rfl
example : forward 2 = [.lend (.Via 0 []), .lend (.Via 1 [])] := rfl

-- CallCases.v's nested cleanup control. The descriptor tail would return unit.
private def nested : Program :=
  let d : Core2.Definition := ⟨[], .owned (.int ()), [], .skip, .returnOwned (.atom (.lit (.unit ())))⟩
  ⟨[(d, 4)], (fun
    | 0 => some (.openRegion .block 1)
    | 1 => some (.defer [.hook 1] 2)
    | 2 => some (.eval (.call 0 []) .give)
    | 4 => some (.openRegion .block 5)
    | 5 => some (.defer [.hook 2, .hook 3] 6)
    | 6 => some (.eval (.atom (.lit (.int 7))) .give)
    | _ => none), fun _ => none⟩

example : Effects.observe (fun _ => false) (decode nested) 80 (start 0) [] [] =
    some (.done (.int 7) [] [.user 2, .user 3, .user 1]) := rfl
example : Effects.observe (fun n => n == 2) (decode nested) 80 (start 0) [] [] =
    some (.aborted (.hookPanic 2) [] [.user 2]) := rfl

-- A real capture grant must be installed, validated, used and then released.
private def closure : Program :=
  ⟨[], (fun
    | 0 => some (.withClosure [(.Exclusive, (0, []))] (some (.changeTo 0 [] 5)) [.call] 1)
    | 1 => some (.eval (.atom (.copyInt (.Owner (0, [])))) .give)
    | _ => none), fun _ => none⟩

example : Effects.observe (fun _ => false) (decode closure) 32 (start 0) [occupied (.int 1)] [] =
    some (.done (.int 5) [occupied (.int 5)] []) := rfl

end Core0.CallGraph.Statements
