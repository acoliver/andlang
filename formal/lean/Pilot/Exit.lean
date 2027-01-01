import Pilot.Safety

namespace Core0.Exit
open Pilot.Memory Pilot.Ownership

universe u

inductive Jump where
  | fall (pc : Nat) | brk (v : Value) | next | ret (v : Value)
inductive Target where
  | go (pc : Nat) | leaveLoop (pc : Nat) (v : Value) | leaveFn (v : Value)
inductive Boundary where
  | block | iter (header after : Nat)
structure Region (A : Type u) where
  kind : Boundary
  held : loans
  actions : List A

abbrev Stack (A : Type u) := List (Region A)
abbrev Jobs (A : Type u) := List (loans × A)
variable {A : Type u}

def liveLoans : Stack A → loans
  | [] => []
  | r::rs => r.held ++ liveLoans rs

def catches (r : Region A) (j : Jump) : Option Target :=
  match j,r.kind with
  | .fall pc,_ => some (.go pc)
  | .brk v,.iter _ pc => some (.leaveLoop pc v)
  | .next,.iter pc _ => some (.go pc)
  | _,_ => none

def splitExit (j : Jump) : Stack A → Option (Stack A × Stack A × Target)
  | [] => match j with | .ret v => some ([],[],.leaveFn v) | _ => none
  | r::rs =>
    match catches r j with
    | some t => some ([r],rs,t)
    | none => (splitExit j rs).map fun (o,k,t) => (r::o,k,t)

inductive Exits (j : Jump) : Stack A → Stack A → Stack A → Target → Prop
  | atFn {v} : j = .ret v → Exits j [] [] [] (.leaveFn v)
  | atHandler {r rs t} : catches r j = some t → Exits j (r::rs) [r] rs t
  | past {r rs o k t} : catches r j = none → Exits j rs o k t → Exits j (r::rs) (r::o) k t

variable {j : Jump} {s o k : Stack A} {t : Target}
theorem splitExact : splitExit j s = some (o,k,t) ↔ Exits j s o k t := by
  constructor
  · intro h
    induction s generalizing o with
    | nil =>
      cases j <;> simp [splitExit] at h
      obtain ⟨rfl,rfl,rfl⟩ := h
      exact .atFn rfl
    | cons r rs ih =>
      cases e : catches r j with
      | some z =>
        simp [splitExit,e] at h
        obtain ⟨rfl,rfl,rfl⟩ := h
        exact .atHandler e
      | none =>
        cases f : splitExit j rs with
        | none => simp [splitExit,e,f] at h
        | some p =>
          obtain ⟨a,b,c⟩ := p
          simp [splitExit,e,f] at h
          obtain ⟨rfl,rfl,rfl⟩ := h
          exact .past e (ih f)
  · intro h
    induction h with
    | atFn e => subst j; rfl
    | atHandler e => simp [splitExit,e]
    | past e _ ih => simp [splitExit,e,ih]

def drain (saved : loans) (keep : Stack A) : Stack A → Jobs A
  | [] => []
  | r::rs => r.actions.map (fun a => (liveLoans ((r::rs) ++ keep) ++ saved,a)) ++ drain saved keep rs

def route (jump : Jump) (stack : Stack A) (saved : loans) :=
  (splitExit jump stack).map fun (out,keep,dest) =>
    (drain saved keep out, liveLoans keep ++ saved, dest)

theorem partition (e : Exits j s o k t) : s = o ++ k := by
  induction e <;> simp_all

theorem drainedOnce (saved : loans) (out keep : Stack A) :
    (drain saved keep out).map Prod.snd = out.bind Region.actions := by
  induction out <;> simp_all [drain,List.map_map,Function.comp_def,List.bind]

theorem liveAppend (a b : Stack A) : liveLoans (a ++ b) = liveLoans a ++ liveLoans b := by
  induction a <;> simp [liveLoans, *,List.append_assoc]

theorem retains (saved : loans) (out keep : Stack A) (ls : loans) (a : A)
    (h : (ls,a) ∈ drain saved keep out) : ∃ pre, ls = pre ++ (liveLoans keep ++ saved) := by
  induction out with
  | nil => contradiction
  | cons r rs ih =>
    rw [drain,List.mem_append] at h
    rcases h with m|m
    · obtain ⟨_,_,pair⟩ := List.mem_map.mp m
      exact ⟨liveLoans (r::rs), by simpa [liveLoans,liveAppend,List.append_assoc] using
        (congrArg Prod.fst pair).symm⟩
    · exact ih m

theorem exitSafety (saved : loans) (h : splitExit j s = some (o,k,t)) :
    Exits j s o k t ∧ s = o ++ k ∧ (drain saved k o).map Prod.snd = o.bind Region.actions ∧
    ∀ ls a, (ls,a) ∈ drain saved k o → ∃ pre, ls = pre ++ (liveLoans k ++ saved) :=
  ⟨splitExact.mp h, partition (splitExact.mp h), drainedOnce saved o k, retains saved o k⟩

def nearest : Stack A → Option (Stack A × Stack A × Nat × Nat)
  | [] => none
  | r::rs => match r.kind with
    | .iter h k => some ([r],rs,h,k)
    | .block => (nearest rs).map fun (o,k,h,t) => (r::o,k,h,t)

theorem noIteration (stack : Stack A) :
    nearest stack = none ↔ ∀ r ∈ stack, r.kind = .block := by
  induction stack with
  | nil => simp [nearest]
  | cons r rs ih => cases e : r.kind <;> simp [nearest,e,ih]

def destination (jump : Jump) (stack : Stack A) : Option (Stack A × Stack A × Target) :=
  match jump with
  | .ret v => some (stack,[],.leaveFn v)
  | .fall pc => match stack with | [] => none | r::rs => some ([r],rs,.go pc)
  | .brk v => (nearest stack).map fun (o,k,_,t) => (o,k,.leaveLoop t v)
  | .next => (nearest stack).map fun (o,k,h,_) => (o,k,.go h)

theorem routing (jump : Jump) (stack : Stack A) :
    splitExit jump stack = destination jump stack := by
  induction stack with
  | nil => cases jump <;> rfl
  | cons r rs ih =>
    rw [splitExit,ih]
    cases jump <;> cases e : r.kind <;> simp [catches,destination,nearest,e,Option.map_map,Function.comp_def]

theorem exitsExact : Exits j s o k t ↔ destination j s = some (o,k,t) := by
  rw [← routing,splitExact]

def annotate (r : Region A) (acc : loans × Jobs A) :=
  let ls := r.held ++ acc.1
  (ls, r.actions.map (fun a => (ls,a)) ++ acc.2)

theorem annotated (saved : loans) (keep out : Stack A) :
    out.foldr annotate (liveLoans keep ++ saved,[]) =
    (liveLoans (out ++ keep) ++ saved, drain saved keep out) := by
  induction out <;> simp [drain, *,annotate,liveLoans,List.append_assoc]

theorem routeExact (jump : Jump) (stack : Stack A) (saved : loans) :
    route jump stack saved = (destination jump stack).map fun (out,keep,dest) =>
      ((out.foldr annotate (liveLoans keep ++ saved,[])).2,liveLoans keep ++ saved,dest) := by
  simp [route,routing,annotated]

end Core0.Exit
