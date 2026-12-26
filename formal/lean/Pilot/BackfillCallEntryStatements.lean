import Pilot.BackfillCallEntry

set_option autoImplicit false

namespace Core0.CallEntry.Contracts
open Pilot.Memory Pilot.Ownership CallGraph Effects
open Core1 (Layout Formals Grant)
open Core2 (Scope Request Definition Argument Expression)

section Entry
variable (g : Program) (I : Layout) (regions0 : List Region) (src : List Core2.Frame)
  (dst : List Saved) (fails : Nat → Bool) (log : Trace)
  (n : Nat) (M : Store) (r : Request) (k : Sink)

theorem channel_eq : channel r k =
    match k with
    | .bindView _ => match r with | .wantView .. => True | _ => False
    | .ignore _ | .store .. | .test .. | .give | .argument .. =>
      match r with | .wantValue _ => True | _ => False
    | _ => False := by cases k <;> cases r <;> rfl

theorem invoke_eq (args : List Argument) : invoke r n args =
    match r with
    | .wantValue u => Core2.Control.compute (.call n args) u
    | .wantView s u => Core2.Control.run (.refCall n args s) u := by cases r <;> rfl

theorem caller_eq (C : Scope) : caller I regions0 C = Activation.mk I C regions0 Live.empty := rfl

theorem left_eq (C : Scope) (c : Core2.Control) : left g I src M C c =
    Core2.advance (.running (g.functions.map Prod.fst) M I C c src) := rfl

theorem right_eq (C : Scope) (p : Phase) : right g I regions0 dst fails log M C p =
    execute fails (decode g ⟨⟨I,C,regions0,Live.empty⟩,dst,p⟩) M log := rfl

theorem rejected_type : Paired g I regions0 src dst log n M r k .wrong .wrong := Paired.rejected

theorem collecting_type : ∀ (C : Scope) (d : Definition) (pc : Nat) (ps : Formals)
    (args : List Argument) (slots : Store) (gs : List (Option Grant)) (outer : Scope),
    g.functions[n]? = some (d,pc) → Paired g I regions0 src dst log n M r k
      (.more (.running (g.functions.map Prod.fst) M I C (.arguments d ps args slots gs outer r) src))
      (.more M log ⟨⟨I,C,regions0,Live.empty⟩,dst,.gather d pc ps args slots gs outer k⟩) :=
  Paired.collecting

theorem suspended_type : ∀ (C : Scope) (d : Definition) (pc : Nat) (ps : Formals)
    (args : List Argument) (slots : Store) (gs : List (Option Grant)) (outer : Scope) (e : Expression),
    g.functions[n]? = some (d,pc) → Paired g I regions0 src dst log n M r k
      (.more (.running (g.functions.map Prod.fst) M I C
        (.compute e (.toArgument d ps args slots gs outer r)) src))
      (.more M log ⟨⟨I,C,regions0,Live.empty⟩,dst,.compute e (.argument d pc ps args slots gs outer k)⟩) :=
  Paired.suspended

theorem entered_type : ∀ (d : Definition) (pc : Nat) (gs : List (Option Grant)) (outer : Scope)
    (dest0 : Core2.Destination) (slots : Store),
    g.functions[n]? = some (d,pc) → Core2.callDestination d gs r = some dest0 →
    Paired g I regions0 src dst log n M r k
      (.more (.running (g.functions.map Prod.fst) (M ++ slots ++ d.locals.map emptyCells)
        (Core2.calleeLayout M.length d) (Core2.calleeScope outer gs) (.run d.body (.endBody d.final))
        (⟨I,outer,dest0⟩ :: src)))
      (.more (M ++ slots ++ d.locals.map emptyCells) log
        ⟨⟨Core2.calleeLayout M.length d,Core2.calleeScope outer gs,[],Live.empty⟩,
          ⟨⟨I,outer,regions0,Live.empty⟩,d,gs,k⟩ :: dst,.atPc pc⟩) := Paired.entered

-- Check the converse as well. An extra way to pair outcomes must fail this proof.
theorem paired_only (a : Core2.Outcome) (b : Effects.Outcome Control)
    (h : Paired g I regions0 src dst log n M r k a b) :
    (a = .wrong ∧ b = .wrong) ∨
    ∃ d pc, g.functions[n]? = some (d,pc) ∧ ∃ slots gs outer,
      (∃ C ps args,
        (a = .more (.running (g.functions.map Prod.fst) M I C (.arguments d ps args slots gs outer r) src) ∧
         b = .more M log ⟨caller I regions0 C,dst,.gather d pc ps args slots gs outer k⟩) ∨
        ∃ e, a = .more (.running (g.functions.map Prod.fst) M I C
          (.compute e (.toArgument d ps args slots gs outer r)) src) ∧
          b = .more M log ⟨caller I regions0 C,dst,.compute e (.argument d pc ps args slots gs outer k)⟩) ∨
      ∃ dest0, Core2.callDestination d gs r = some dest0 ∧
        a = .more (.running (g.functions.map Prod.fst) (M ++ slots ++ d.locals.map emptyCells)
          (Core2.calleeLayout M.length d) (Core2.calleeScope outer gs) (.run d.body (.endBody d.final))
          (⟨I,outer,dest0⟩ :: src)) ∧
        b = .more (M ++ slots ++ d.locals.map emptyCells) log
          ⟨⟨Core2.calleeLayout M.length d,Core2.calleeScope outer gs,[],Live.empty⟩,
            ⟨caller I regions0 outer,d,gs,k⟩ :: dst,.atPc pc⟩ := by
  cases h with
  | rejected => exact .inl ⟨rfl,rfl⟩
  | collecting C d pc ps args slots gs outer row =>
    exact .inr ⟨d,pc,row,slots,gs,outer,.inl ⟨C,ps,args,.inl ⟨rfl,rfl⟩⟩⟩
  | suspended C d pc ps args slots gs outer e row =>
    exact .inr ⟨d,pc,row,slots,gs,outer,.inl ⟨C,ps,args,.inr ⟨e,rfl,rfl⟩⟩⟩
  | entered d pc gs outer dest0 slots row dest =>
    exact .inr ⟨d,pc,row,slots,gs,outer,.inr ⟨dest0,dest,rfl,rfl⟩⟩

theorem reserve_pair_type : ∀ M C n args r k, Paired g I regions0 src dst log n M r k
    (left g I src M C (invoke r n args))
    (right g I regions0 dst fails log M C (.compute (.call n args) k)) :=
  reserve_pair g I regions0 src dst fails log

theorem resume_pair_type : ∀ n M C d pc ps args slots gs outer r k v,
    g.functions[n]? = some (d,pc) → Paired g I regions0 src dst log n M r k
      (left g I src M C (.deliver v (.toArgument d ps args slots gs outer r)))
      (right g I regions0 dst fails log M C (.deliver v (.argument d pc ps args slots gs outer k))) :=
  resume_pair g I regions0 src dst fails log

theorem activate_pair_type : ∀ n M C d pc slots gs outer r k,
    g.functions[n]? = some (d,pc) → channel r k → Paired g I regions0 src dst log n M r k
      (left g I src M C (.arguments d [] [] slots gs outer r))
      (right g I regions0 dst fails log M C (.gather d pc [] [] slots gs outer k)) :=
  activate_pair g I regions0 src dst fails log

theorem gather_pair_type : ∀ n M C d pc ps args slots gs outer r k,
    g.functions[n]? = some (d,pc) → channel r k → Paired g I regions0 src dst log n M r k
      (left g I src M C (.arguments d ps args slots gs outer r))
      (right g I regions0 dst fails log M C (.gather d pc ps args slots gs outer k)) :=
  gather_pair g I regions0 src dst fails log

theorem failure_iff_type : ∀ n M r k a b, Paired g I regions0 src dst log n M r k a b →
    (a = .wrong ↔ b = .wrong) := failure_iff g I regions0 src dst log
end Entry

open Cases

theorem d_eq : d = Definition.mk [(.byMut,intTy)] (.owned intTy) [intTy] .skip
    (.returnOwned (.atom (.lit (.int 7)))) := rfl
theorem g_eq : g = Program.mk [(d,3),(d,9)] (fun _ => none) (fun _ => none) := rfl
theorem M_eq : M = [occupied (.int 4)] := rfl
theorem gs_eq : gs = [some (Core1.lendGrant .Exclusive (0,[]) [])] := rfl
theorem C_eq : C = Core2.protect Core2.emptyScope [(.Shared,(0,[]))] := rfl
theorem r_eq : r = Request.wantValue (.discard .stop) := rfl
theorem k_eq : k = Sink.ignore 2 := rfl
theorem args_eq : args = [Argument.lend (.Owner (0,[]))] := rfl
theorem source_eq : source = left g Core1.mainLayout [] := rfl
theorem target_eq : target = right g Core1.mainLayout [] [] (fun _ => false) [] := rfl
theorem slots_eq : slots = [emptyCells intTy] := rfl
theorem enter_s_eq (N : Store) : enter_s N = source N C (.arguments d [] [] slots gs Core2.emptyScope r) := rfl
theorem enter_g_eq (N : Store) : enter_g N = target N C (.gather d 9 [] [] slots gs Core2.emptyScope k) := rfl

theorem exact_index_type :
    source M Core2.emptyScope (invoke r 1 args) = .more (.running [d,d] M Core1.mainLayout C
      (.arguments d d.parameters args [] gs Core2.emptyScope r) []) ∧
    target M Core2.emptyScope (.compute (.call 1 args) k) = .more M []
      ⟨caller Core1.mainLayout [] C,[],.gather d 9 d.parameters args [] gs Core2.emptyScope k⟩ := exact_index

theorem intact_type : (∃ c, enter_s M = .more c) ∧
    (∃ f stack, enter_g M = .more (M ++ slots ++ slots) [] ⟨f,stack,.atPc 9⟩) := intact

theorem stale_type : enter_s slots = .wrong ∧ enter_g slots = .wrong := stale

theorem wrong_channel_type :
    source M C (.arguments d [] [] slots gs Core2.emptyScope (.wantView .skip .stop)) = .wrong ∧
    target M C (.gather d 9 [] [] slots gs Core2.emptyScope (.bindView 2)) = .wrong := wrong_channel

end Core0.CallEntry.Contracts
