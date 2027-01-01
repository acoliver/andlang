import Pilot.BackfillCallGraphDecoder

set_option autoImplicit false

namespace Core0.CallEntry
open Pilot.Memory Pilot.Ownership CallGraph Effects
open Core1 (Layout Formals Grant)
open Core2 (Scope Request Definition Argument Expression callDestination calleeLayout calleeScope)

-- Entry compares the result channels. The continuations may run unrelated code.
def channel (r : Request) (k : Sink) : Prop :=
  match r, k with
  | .wantView .., .bindView _ => True
  | .wantValue _, .ignore _ | .wantValue _, .store .. | .wantValue _, .test ..
  | .wantValue _, .give | .wantValue _, .argument .. => True
  | _, _ => False

def invoke (r : Request) (n : Nat) (args : List Argument) : Core2.Control :=
  match r with
  | .wantValue u => .compute (.call n args) u
  | .wantView s k => .run (.refCall n args s) k

section Entry
variable (g : Program) (I : Layout) (regions0 : List Region) (src : List Core2.Frame)
  (dst : List Saved) (fails : Nat → Bool) (log : Trace)

def caller (C : Scope) : Activation := ⟨I,C,regions0,Live.empty⟩

def left (M : Store) (C : Scope) (c : Core2.Control) : Core2.Outcome :=
  Core2.advance (.running (g.functions.map Prod.fst) M I C c src)

def right (M : Store) (C : Scope) (p : Phase) : Effects.Outcome Control :=
  execute fails (decode g ⟨caller I regions0 C,dst,p⟩) M log

-- Keep the index through suspension. Two table rows can share a descriptor.
inductive Paired (n : Nat) (M : Store) (r : Request) (k : Sink) :
    Core2.Outcome → Effects.Outcome Control → Prop where
  | rejected : Paired n M r k .wrong .wrong
  | collecting (C : Scope) (d : Definition) (pc : Nat) (ps : Formals) (args : List Argument)
      (slots : Store) (gs : List (Option Grant)) (outer : Scope) :
      g.functions[n]? = some (d,pc) → Paired n M r k
        (.more (.running (g.functions.map Prod.fst) M I C (.arguments d ps args slots gs outer r) src))
        (.more M log ⟨caller I regions0 C,dst,.gather d pc ps args slots gs outer k⟩)
  | suspended (C : Scope) (d : Definition) (pc : Nat) (ps : Formals) (args : List Argument)
      (slots : Store) (gs : List (Option Grant)) (outer : Scope) (e : Expression) :
      g.functions[n]? = some (d,pc) → Paired n M r k
        (.more (.running (g.functions.map Prod.fst) M I C
          (.compute e (.toArgument d ps args slots gs outer r)) src))
        (.more M log ⟨caller I regions0 C,dst,.compute e (.argument d pc ps args slots gs outer k)⟩)
  | entered (d : Definition) (pc : Nat) (gs : List (Option Grant)) (outer : Scope)
      (dest0 : Core2.Destination) (slots : Store) :
      g.functions[n]? = some (d,pc) → callDestination d gs r = some dest0 → Paired n M r k
        (.more (.running (g.functions.map Prod.fst) (M ++ slots ++ d.locals.map emptyCells)
          (calleeLayout M.length d) (calleeScope outer gs) (.run d.body (.endBody d.final))
          (⟨I,outer,dest0⟩ :: src)))
        (.more (M ++ slots ++ d.locals.map emptyCells) log
          ⟨⟨calleeLayout M.length d,calleeScope outer gs,[],Live.empty⟩,
           ⟨caller I regions0 outer,d,gs,k⟩ :: dst,.atPc pc⟩)

theorem reserve_pair (M : Store) (C : Scope) (n : Nat) (args : List Argument) (r : Request) (k : Sink) :
    Paired g I regions0 src dst log n M r k
      (left g I src M C (invoke r n args))
      (right g I regions0 dst fails log M C (.compute (.call n args) k)) := by
  have start : left g I src M C (invoke r n args) =
      Core2.beginCall (g.functions.map Prod.fst) M I C n args r src := by cases r <;> rfl
  have eff : effective (caller I regions0 C) = C := rfl
  rw [start]
  simp only [Core2.beginCall, List.getElem?_map, right, decode, computeStep, eff]
  cases row : g.functions[n]? with
  | none => exact .rejected
  | some pair =>
    obtain ⟨d,pc⟩ := pair
    simp only [Option.map, caller]
    cases Core2.reserve I C true [] d.parameters args with
    | none => exact .rejected
    | some result =>
      obtain ⟨locks,gs⟩ := result
      simp only [execute]
      cases Core2.liveInputs M gs d.parameters 0 with
      | false => exact .rejected
      | true => exact .collecting (Core2.protect C locks) d pc d.parameters args [] gs C row

theorem resume_pair (n : Nat) (M : Store) (C : Scope) (d : Definition) (pc : Nat) (ps : Formals)
    (args : List Argument) (slots : Store) (gs : List (Option Grant)) (outer : Scope)
    (r : Request) (k : Sink) (v : Value) (row : g.functions[n]? = some (d,pc)) :
    Paired g I regions0 src dst log n M r k
      (left g I src M C (.deliver v (.toArgument d ps args slots gs outer r)))
      (right g I regions0 dst fails log M C (.deliver v (.argument d pc ps args slots gs outer k))) :=
  .collecting C d pc ps args (slots ++ [occupied v]) gs outer row

set_option maxHeartbeats 1000000 in
theorem activate_pair (n : Nat) (M : Store) (C : Scope) (d : Definition) (pc : Nat)
    (slots : Store) (gs : List (Option Grant)) (outer : Scope) (r : Request) (k : Sink)
    (row : g.functions[n]? = some (d,pc)) (ok : channel r k) :
    Paired g I regions0 src dst log n M r k
      (left g I src M C (.arguments d [] [] slots gs outer r))
      (right g I regions0 dst fails log M C (.gather d pc [] [] slots gs outer k)) := by
  cases r <;> cases k <;> try contradiction
  all_goals
    cases ret : d.returns <;>
      simp only [left, Core2.advance, Core2.activate, callDestination, right, decode, gatherStep,
        ret, execute, ← List.append_assoc] <;>
      cases Core2.liveInputs M gs d.parameters 0 <;> first
        | exact .rejected
        | exact .entered d pc gs outer _ slots row (by simp only [callDestination, ret])

theorem gather_pair (n : Nat) (M : Store) (C : Scope) (d : Definition) (pc : Nat) (ps : Formals)
    (args : List Argument) (slots : Store) (gs : List (Option Grant)) (outer : Scope)
    (r : Request) (k : Sink) (row : g.functions[n]? = some (d,pc)) (ok : channel r k) :
    Paired g I regions0 src dst log n M r k
      (left g I src M C (.arguments d ps args slots gs outer r))
      (right g I regions0 dst fails log M C (.gather d pc ps args slots gs outer k)) := by
  cases ps with
  | nil =>
    cases args with
    | nil => exact activate_pair g I regions0 src dst fails log n M C d pc slots gs outer r k row ok
    | cons => exact .rejected
  | cons p ps =>
    obtain ⟨m,t⟩ := p
    cases args with
    | nil => cases m <;> exact .rejected
    | cons a args =>
      cases m <;> cases a <;> first
        | exact .rejected
        | exact .collecting C d pc ps args (slots ++ [emptyCells t]) gs outer row
        | exact .suspended C d pc ps args slots gs outer _ row

theorem failure_iff (n : Nat) (M : Store) (r : Request) (k : Sink) (a : Core2.Outcome)
    (b : Effects.Outcome Control) (h : Paired g I regions0 src dst log n M r k a b) :
    a = .wrong ↔ b = .wrong := by
  cases h <;> simp
end Entry

namespace Cases

def d : Definition := ⟨[(.byMut,intTy)],.owned intTy,[intTy],.skip,.returnOwned (.atom (.lit (.int 7)))⟩
def g : Program := ⟨[(d,3),(d,9)],fun _ => none,fun _ => none⟩
def M : Store := [occupied (.int 4)]
def gs := [some (Core1.lendGrant .Exclusive (0,[]) [])]
def C := Core2.protect Core2.emptyScope [(.Shared,(0,[]))]
def r : Request := .wantValue (.discard .stop)
def k : Sink := .ignore 2
def args : List Argument := [.lend (.Owner (0,[]))]
def source := left g Core1.mainLayout []
def target := right g Core1.mainLayout [] [] (fun _ => false) []

theorem exact_index :
    source M Core2.emptyScope (invoke r 1 args) =
      .more (.running [d,d] M Core1.mainLayout C
        (.arguments d d.parameters args [] gs Core2.emptyScope r) []) ∧
    target M Core2.emptyScope (.compute (.call 1 args) k) =
      .more M [] ⟨caller Core1.mainLayout [] C,[],.gather d 9 d.parameters args [] gs Core2.emptyScope k⟩ :=
  ⟨rfl,rfl⟩

def slots := [emptyCells intTy]
def enter_s (N : Store) := source N C (.arguments d [] [] slots gs Core2.emptyScope r)
def enter_g (N : Store) := target N C (.gather d 9 [] [] slots gs Core2.emptyScope k)

theorem intact : (∃ c, enter_s M = .more c) ∧
    (∃ f stack, enter_g M = .more (M ++ slots ++ slots) [] ⟨f,stack,.atPc 9⟩) :=
  ⟨⟨_,rfl⟩,⟨_,_,rfl⟩⟩

theorem stale : enter_s slots = .wrong ∧ enter_g slots = .wrong := ⟨rfl,rfl⟩

theorem wrong_channel :
    source M C (.arguments d [] [] slots gs Core2.emptyScope (.wantView .skip .stop)) = .wrong ∧
    target M C (.gather d 9 [] [] slots gs Core2.emptyScope (.bindView 2)) = .wrong :=
  ⟨rfl,rfl⟩

end Cases
end Core0.CallEntry
