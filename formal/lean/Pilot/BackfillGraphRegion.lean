import Pilot.BackfillGraphScopeNested
import Pilot.BackfillGraphNestedMain

set_option autoImplicit false
namespace Core0.GraphRegion
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphForward GraphNested GraphScope
open Core2 (Definition)

/-- A row records local facts and the complete symbolic region stack. -/
abbrev Row5 := (Nat × Facts) × List Level

universe u
def listEqb {α : Type u} (eq : α → α → Bool) : List α → List α → Bool
  | [], [] => true
  | a :: as, b :: bs => eq a b && listEqb eq as bs
  | _, _ => false

def fieldEqb : field → field → Bool
  | .Fst, .Fst | .Snd, .Snd => true
  | _, _ => false

def pathEqb : path → path → Bool := listEqb fieldEqb

def srcEqb : Source → Source → Bool
  | .loc (n, fs), .loc (n', fs') | .param n fs, .param n' fs' => n == n' && pathEqb fs fs'
  | _, _ => false

def msEqb (x y : mode × Source) : Bool := GraphCall.modeEqB x.1 y.1 && srcEqb x.2 y.2

def chainEqb (a b : Chain) : Bool := listEqb Nat.beq a.kids b.kids && srcEqb a.root b.root

def boundaryEqb : Core0.Exit.Boundary → Core0.Exit.Boundary → Bool
  | .block, .block => true
  | .iter h x, .iter h' x' => h == h' && x == x'
  | _, _ => false

def levelEqb : Level → Level → Bool
  | .lOpen a, .lOpen b => boundaryEqb a b
  | .lChild m s ch fp, .lChild m' s' ch' fp' =>
      GraphCall.modeEqB m m' && srcEqb s s' && chainEqb ch ch' && listEqb msEqb fp fp'
  | .lHidden, .lHidden => true
  | _, _ => false

def present5 (rows : List Row5) (pc : Nat) (G : Facts) (ls : List Level) : Bool :=
  rows.any fun row => row.1.1 == pc && factsEqB row.1.2 G && listEqb levelEqb row.2 ls

def sameRootB (s r : Source) : Bool :=
  match s, r with
  | .loc _, .loc _ => true
  | .param n _, .param n' _ => n == n'
  | _, _ => false

def wflb (d0 : Definition) : List Level → Bool
  | [] => true
  | .lChild m s ch fp :: rest =>
      valid d0 (m,s) && fp.all (valid d0) && sameRootB s ch.root && wflb d0 rest
  | _ :: rest => wflb d0 rest

example (d : Definition) : wflb d [] = true := rfl
example (d : Definition) (rest : List Level) :
    wflb d (.lHidden :: rest) = wflb d rest := rfl
example (d : Definition) (m : mode) (s : Source) (ch : Chain)
    (fp : List (mode × Source)) (rest : List Level) :
    wflb d (.lChild m s ch fp :: rest) =
      (valid d (m,s) && fp.all (valid d) && sameRootB s ch.root && wflb d rest) := rfl

theorem listEqbSpec {A : Type u} (e : A → A → Bool) (he : ∀ a b, e a b = true → a = b)
    (x y : List A) (h : listEqb e x y = true) : x = y := by
  induction x generalizing y with
  | nil => cases y <;> first | rfl | contradiction
  | cons a x ih =>
    cases y with
    | nil => contradiction
    | cons b y =>
      rw [listEqb,Bool.and_eq_true] at h
      rw [he a b h.1,ih y h.2]

theorem fieldEqbSpec (a b : field) (h : fieldEqb a b = true) : a = b := by
  cases a <;> cases b <;> first | rfl | contradiction

theorem pathEqbSpec (x y : path) : pathEqb x y = true → x = y :=
  listEqbSpec _ fieldEqbSpec x y

theorem srcEqbSpec (a b : Source) (h : srcEqb a b = true) : a = b := by
  cases a <;> cases b <;> simp only [srcEqb,Bool.and_eq_true,beq_iff_eq] at h <;> try contradiction
  · exact congrArg Source.loc (Prod.ext h.1 (pathEqbSpec _ _ h.2))
  · rw [h.1,pathEqbSpec _ _ h.2]

theorem modeEqBSpec (a b : mode) (h : GraphCall.modeEqB a b = true) : a = b := by
  cases a <;> cases b <;> first | rfl | contradiction

theorem msEqbSpec (x y : mode × Source) (h : msEqb x y = true) : x = y := by
  rw [msEqb,Bool.and_eq_true] at h
  exact Prod.ext (modeEqBSpec _ _ h.1) (srcEqbSpec _ _ h.2)

theorem chainEqbSpec (a b : Chain) (h : chainEqb a b = true) : a = b := by
  cases a; cases b
  simp only [chainEqb,Bool.and_eq_true] at h
  rw [listEqbSpec Nat.beq (fun _ _ e => eq_of_beq e) _ _ h.1,srcEqbSpec _ _ h.2]

theorem boundaryEqbSpec (a b : Core0.Exit.Boundary) (h : boundaryEqb a b = true) : a = b := by
  cases a <;> cases b <;> simp_all [boundaryEqb]

theorem levelEqbSpec (a b : Level) (h : levelEqb a b = true) : a = b := by
  cases a <;> cases b <;> simp only [levelEqb,Bool.and_eq_true] at h <;> try contradiction
  · rw [boundaryEqbSpec _ _ h]
  · obtain ⟨⟨⟨m,s⟩,ch⟩,fp⟩ := h
    rw [modeEqBSpec _ _ m,srcEqbSpec _ _ s,chainEqbSpec _ _ ch,listEqbSpec _ msEqbSpec _ _ fp]
  · rfl

theorem present5In (rows : List Row5) (q : Nat) (G : Facts) (ls : List Level)
    (h : present5 rows q G ls = true) : ((q,G),ls) ∈ rows := by
  obtain ⟨⟨⟨pc,F⟩,levels⟩,mem,eq⟩ := List.any_eq_true.mp h
  simp only [Bool.and_eq_true,beq_iff_eq] at eq
  rw [eq.1.1,factsEqBSpec _ _ eq.1.2,listEqbSpec _ levelEqbSpec _ _ eq.2] at mem
  exact mem

theorem wflbSpec (d0 : Definition) (ls : List Level) (h : wflb d0 ls = true) : wfl d0 ls := by
  induction ls with
  | nil => trivial
  | cons l r ih =>
    cases l with
    | lOpen | lHidden => exact ih h
    | lChild m s ch fp =>
      simp only [wflb,Bool.and_eq_true] at h
      obtain ⟨⟨⟨v,f⟩,root⟩,tail⟩ := h
      refine ⟨v,List.all_eq_true.mp f,?_,ih tail⟩
      cases s <;> cases e : ch.root <;> simp_all [sameRootB,sameRoot]

open Core1 (Formals)
open Core2 (Argument Expression)

def atomIn5 (d0 : Definition) (ls : List Level) (Ss : Layers) (G : Facts) (a : Expr) :=
  match Ss with
  | [] => symAtom3 d0 ls G a
  | _ :: _ => argAtom3 d0 ls Ss.join G a

def atomK5 (d0 : Definition) (ls : List Level) (Ss : Layers) (G : Facts) (a : Expr) (K : Kont) :=
  match atomIn5 d0 ls Ss G a with
  | some (t,H) => K t H
  | none => false

-- The membership proof lets Lean see the strict subexpression in eval5.
private def argsLoop5 (d0 : Definition) (ls : List Level) (Ss : Layers) :
    (ps : Formals) → (args : List Argument) → Facts → (Facts → Bool) →
    (∀ e, Argument.takeExpr e ∈ args → Facts → Kont → Bool) → Bool
  | [], [], G, fin, _ => fin G
  | (.byTake,t) :: ps, a :: args, G, fin, ev =>
    let next := fun u H => shapeEq u t && argsLoop5 d0 ls Ss ps args H fin
      (fun e h => ev e (List.mem_cons_of_mem _ h))
    match a with
    | .takeExpr e => ev e (by simp) G next
    | .takeMove q => atomK5 d0 ls Ss G (.move q) next
    | .takeLiteral v => atomK5 d0 ls Ss G (.lit v) next
    | .lend _ => false
  | (_,_) :: ps, .lend _ :: args, G, fin, ev =>
    argsLoop5 d0 ls Ss ps args G fin (fun e h => ev e (List.mem_cons_of_mem _ h))
  | _, _, _, _, _ => false

def args5 (ev : Facts → Expression → Kont → Bool) (d0 : Definition) (ls : List Level) (Ss : Layers)
    (ps : Formals) (args : List Argument) (G : Facts) (fin : Facts → Bool) :=
  argsLoop5 d0 ls Ss ps args G fin (fun e _ H => ev H e)

def eval5 (g : Program) (d0 : Definition) (ls : List Level) (Ss : Layers) (G : Facts) (e : Expression) (K : Kont) : Bool :=
  match e with
  | .atom a => atomK5 d0 ls Ss G a K
  | .call fn args => match g.functions[fn]? with
    | some (d,_) => match d.returns with
      | .owned tr => match symReserve3 d0 ls true [] d.parameters (args.map plain) with
        | some (L,gsym) => ready5 d0 ls Ss d gsym G &&
          argsLoop5 d0 ls (L :: Ss) d.parameters args G (fun H => ready5 d0 ls Ss d gsym H && K tr H)
            (fun child _ H J => eval5 g d0 ls (L :: Ss) H child J)
        | none => false
      | _ => false
    | none => false
termination_by sizeOf e
decreasing_by
  have lt := List.sizeOf_lt_of_mem (by assumption : Argument.takeExpr child ∈ args)
  change sizeOf child < sizeOf (Expression.call fn args)
  rw [Argument.takeExpr.sizeOf_spec] at lt
  rw [Expression.call.sizeOf_spec]
  omega

theorem eval5Atom (g : Program) (d0 : Definition) (ls : List Level) (Ss : Layers) (G : Facts) (a : Expr) (K : Kont) :
    eval5 g d0 ls Ss G (.atom a) K = atomK5 d0 ls Ss G a K := by rw [eval5]

theorem eval5Call (g : Program) (d0 : Definition) (ls : List Level) (Ss : Layers) (G : Facts) (fn : Nat)
    (args : List Argument) (K : Kont) : eval5 g d0 ls Ss G (.call fn args) K =
    match g.functions[fn]? with
    | some (d,_) => match d.returns with
      | .owned tr => match symReserve3 d0 ls true [] d.parameters (args.map plain) with
        | some (L,gsym) => ready5 d0 ls Ss d gsym G &&
          args5 (eval5 g d0 ls (L :: Ss)) d0 ls (L :: Ss) d.parameters args G
            (fun H => ready5 d0 ls Ss d gsym H && K tr H)
        | none => false
      | _ => false
    | none => false := by
  rw [eval5]
  rfl

def sink5 (give : Kont) (d0 : Definition) (rows : List Row5) (ls : List Level)
    (k : Sink) (t : Ty) (G : Facts) : Bool :=
  match k with
  | .ignore q => present5 rows q G ls
  | .store a q => match symWrite3 d0 ls G a t with
    | some H => present5 rows q H ls
    | none => false
  | .test y n => shapeEq t intTy && present5 rows y G ls && present5 rows n G ls
  | .give => give t G
  | _ => false

def node5Ok (g : Program) (d0 : Definition) (rows : List Row5) (give : Kont) (r : Row5) :=
  let ((pc,G),ls) := r
  wflb d0 ls && match g.code pc with
  | some (.eval e k) => publicSink k && eval5 g d0 ls [] G e (sink5 give d0 rows ls k)
  | some (.openRegion .block q) => present5 rows q G (.lOpen .block :: ls)
  | some (.borrow m a q) => match sauth d0 ls m a with
    | some (s,ch) => srcReady d0 G s && present5 rows q G (.lChild m s ch [(m,s)] :: ls)
    | none => false
  | some (.endChild q) => match ls with
    | .lChild .. :: tail => present5 rows q G (.lHidden :: tail)
    | _ => false
  | some (.fallTo q) => match ls with
    | _ :: tail => present5 rows q G tail
    | [] => false
  | _ => false

end Core0.GraphRegion
