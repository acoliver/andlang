import Pilot.Witness

-- Generate.v: explore successful transfers, then check the original graph.
namespace Generate
open Origins

def nextRow (e : Env) (edge : Op × Nat) : Table :=
  match transfer e edge.1 with
  | some f => [(edge.2,f)]
  | none => []

def successors (g : Code) (r : Nat × Env) : Table :=
  match graphOf g r.1 with
  | some es => es.bind (nextRow r.2)
  | none => []

def frontier (g : Code) (t : Table) :=
  (t.bind (successors g)).find? fun r => !present t r.1 r.2

def explore (fuel : Nat) (g : Code) (t : Table) : Option Table :=
  match frontier g t with
  | none => some t
  | some r => match fuel with
    | 0 => none
    | n+1 => explore n g (r::t)

inductive Answer where
  | accepted (t : Table) | rejected | exhausted

def generate (fuel : Nat) (g : Code) (entry : Nat) (post : Env → Bool) : Answer :=
  match explore fuel g [(entry,[])] with
  | none => .exhausted
  | some t => if validate g entry post t then .accepted t else .rejected

def models (g : Code) (entry : Nat) (post : Env → Bool) (i : Invariant) :=
  Certificate (graphOf g) entry (fun e => post e = true) i

def inside (i : Invariant) (t : Table) := ∀ p e, (p,e) ∈ t → i p e

private theorem frontierInside {g entry post i t r} (cert : models g entry post i)
    (old : inside i t) (h : frontier g t = some r) : i r.1 r.2 := by
  obtain ⟨⟨p,e⟩, mem, step⟩ := List.mem_bind.mp (List.mem_of_find?_eq_some h)
  obtain ⟨es, node, _, edges⟩ := cert.closed p e (old p e mem)
  simp only [successors, node] at step

  obtain ⟨⟨a,q⟩, edge, dest⟩ := List.mem_bind.mp step
  obtain ⟨f, tr, ok⟩ := edges a q edge
  simp [nextRow, tr] at dest
  subst r
  exact ok

private theorem exploreInside {g entry post i fuel t u} (cert : models g entry post i)
    (old : inside i t) (h : explore fuel g t = some u) : inside i u := by
  induction fuel generalizing t with
  | zero =>
    rw [explore] at h
    split at h
    · cases h; exact old
    · contradiction
  | succ fuel ih =>
    rw [explore] at h
    split at h
    · cases h; exact old
    · rename_i r found
      refine ih (t := r::t) ?_ h
      intro p e mem
      rcases List.mem_cons.mp mem with eq | rest
      · subst r; exact frontierInside cert old found
      · exact old p e rest

theorem generated (fuel : Nat) (g : Code) (entry : Nat) (post : Env → Bool) (t : Table)
    (h : generate fuel g entry post = .accepted t) :
    validate g entry post t = true ∧ ∀ i, models g entry post i → inside i t := by
  unfold generate at h
  split at h
  · contradiction
  · rename_i u found
    split at h
    · cases h
      refine ⟨by assumption, ?_⟩
      intro i cert
      apply exploreInside cert _ found
      intro p e mem
      simp at mem
      obtain ⟨rfl,rfl⟩ := mem
      exact cert.starts
    · contradiction

private theorem terminalStep {g : Code} {t : Table} (terminal : frontier g t = none)
    {p : Nat} {e : Env} {a : Op} {q : Nat} {f : Env} {es : List (Op × Nat)}
    (mem : (p,e) ∈ t) (node : graphOf g p = some es) (edge : (a,q) ∈ es)
    (tr : transfer e a = some f) : (q,f) ∈ t := by
  have candidate : (q,f) ∈ t.bind (successors g) := by
    apply List.mem_bind.mpr
    refine ⟨(p,e), mem, ?_⟩
    unfold successors
    rw [node]
    apply List.mem_bind.mpr
    refine ⟨(a,q), edge, ?_⟩
    simp [nextRow, tr]
  have noneFound : (t.bind (successors g)).find? (fun r => !present t r.1 r.2) = none := by
    simpa [frontier] using terminal
  have absent := (List.find?_eq_none.mp noneFound) (q,f) candidate
  have presentRow : present t q f = true := by
    simp only [present] at absent ⊢
    cases h : decide ((q,f) ∈ t) <;> simp [h] at absent ⊢
  exact of_decide_eq_true presentRow

private theorem exploreTerminal {fuel : Nat} {g : Code} {t u : Table}
    (h : explore fuel g t = some u) : frontier g u = none := by
  induction fuel generalizing t with
  | zero =>
    simp only [explore] at h
    split at h
    · cases h; assumption
    · contradiction
  | succ fuel ih =>
    rw [explore] at h
    split at h
    · cases h; assumption
    · rename_i r _
      exact ih h
private theorem exploreRetains {fuel : Nat} {g : Code} {t u : Table} {r : Nat × Env}
    (h : explore fuel g t = some u) (mem : r ∈ t) : r ∈ u := by
  induction fuel generalizing t with
  | zero =>
    simp only [explore] at h
    split at h
    · cases h; exact mem
    · contradiction
  | succ fuel ih =>
    rw [explore] at h
    split at h
    · cases h; exact mem
    · rename_i added _
      exact ih h (List.mem_cons.mpr (Or.inr mem))


theorem rejection (fuel : Nat) (g : Code) (entry : Nat) (post : Env → Bool)
    (h : generate fuel g entry post = .rejected) :
    ∀ i, ¬ models g entry post i := by
  intro i cert
  unfold generate at h
  split at h
  · contradiction
  · rename_i t explored
    split at h
    · contradiction
    · rename_i bad
      have terminal := exploreTerminal explored
      have invariantRows : inside i t := by
        apply exploreInside cert _ explored
        intro p e mem
        simp at mem
        obtain ⟨rfl,rfl⟩ := mem
        exact cert.starts
      have valid : validate g entry post t = true := by
        apply (validateExact g entry post t).mpr
        constructor
        · exact exploreRetains explored (by simp)
        · intro p e mem
          obtain ⟨es,node,done,edges⟩ := cert.closed p e (invariantRows p e mem)
          refine ⟨es,node,done,?_⟩
          intro a q edge
          obtain ⟨f,tr,_⟩ := edges a q edge
          exact ⟨f,tr,terminalStep terminal mem node edge tr⟩
      exact bad valid

def edgeStep (g : Code) (r d : Nat × Env) :=
  ∃ es a, graphOf g r.1 = some es ∧ (a,d.1) ∈ es ∧ transfer r.2 a = some d.2

theorem nextExact (g : Code) (r d : Nat × Env) : d ∈ successors g r ↔ edgeStep g r d := by
  obtain ⟨p,e⟩ := r
  obtain ⟨q,f⟩ := d
  constructor
  · intro h
    cases node : graphOf g p with
    | none => simp [successors,node] at h
    | some es =>
      simp only [successors,node] at h
      obtain ⟨⟨a,k⟩,mem,found⟩ := List.mem_bind.mp h
      cases tr : transfer e a with
      | none => simp [nextRow,tr] at found
      | some b =>
        simp [nextRow,tr] at found
        obtain ⟨rfl,rfl⟩ := found
        exact ⟨es,a,node,mem,tr⟩
  · rintro ⟨es,a,node,mem,tr⟩
    simp only [successors,node]
    exact List.mem_bind.mpr ⟨(a,q),mem,by simp [nextRow,tr]⟩

theorem fresh (g : Code) (t : Table) (d : Nat × Env) (h : frontier g t = some d) :
    d ∉ t ∧ ∃ r, r ∈ t ∧ edgeStep g r d := by
  unfold frontier at h
  obtain ⟨r,mem,found⟩ := List.mem_bind.mp (List.mem_of_find?_eq_some h)
  exact ⟨by simpa [present] using List.find?_some h, r, mem, (nextExact g r d).mp found⟩

theorem saturated (g : Code) (t : Table) (h : frontier g t = none) :
    ∀ r d, r ∈ t → edgeStep g r d → d ∈ t := by
  rintro ⟨p,e⟩ ⟨q,f⟩ mem ⟨es,a,node,edge,tr⟩
  exact terminalStep h mem node edge tr

theorem forward (g : Code) (entry : Nat) (post : Env → Bool) (i : Invariant)
    (cert : models g entry post i) : ∀ p e q f, i p e → edgeStep g (p,e) (q,f) → i q f := by
  rintro p e q f old ⟨es,a,node,mem,tr⟩
  obtain ⟨xs,eqn,_,step⟩ := cert.closed p e old
  rw [show graphOf g p = some es from node] at eqn
  cases eqn
  obtain ⟨b,ok,next⟩ := step a q mem
  rw [show transfer e a = some f from tr] at ok
  cases ok
  exact next

theorem least (fuel : Nat) (g : Code) (t u : Table) (h : explore fuel g t = some u) :
    (∀ r, r ∈ t → r ∈ u) ∧ frontier g u = none ∧
    ∀ entry post i, models g entry post i → inside i t → inside i u :=
  ⟨fun _ => exploreRetains h, exploreTerminal h, fun _ _ _ cert old => exploreInside cert old h⟩

def edges (g : Code) := g.join
def dst (edge : Op × Nat) := match edge.1 with
  | .bind n _ | .assignView n _ => n
  | _ => 0
def literal (edge : Op × Nat) := match edge.1 with
  | .bind _ o => o
  | _ => Origin.scalar
def names (g : Code) := (edges g).map dst
def origins (g : Code) := (edges g).map literal

def NoDup {α : Type u} : List α → Prop
  | [] => True
  | x::xs => x ∉ xs ∧ NoDup xs

def bounded (g : Code) (e : Env) :=
  NoDup (e.map Prod.fst) ∧ ∀ n o, (n,o) ∈ e → n ∈ names g ∧ o ∈ origins g

theorem forgotten (n : Nat) (e : Env) (k : Nat) (o : Origin) :
    (k,o) ∈ forget n e ↔ (k,o) ∈ e ∧ n ≠ k := by
  simp [forget,List.mem_filter]

theorem distinctForget (n : Nat) (e : Env) (h : NoDup (e.map Prod.fst)) :
    NoDup ((forget n e).map Prod.fst) := by
  induction e with
  | nil => exact True.intro
  | cons x xs ih =>
    obtain ⟨k,o⟩ := x
    simp only [List.map_cons,NoDup] at h
    by_cases eq : n = k
    · simpa [forget,eq] using ih h.2
    · have step : forget n ((k,o)::xs) = (k,o)::forget n xs := by simp [forget,eq]
      rw [step,List.map_cons,NoDup]
      refine ⟨?_,ih h.2⟩
      intro mem
      obtain ⟨y,m,rfl⟩ := List.mem_map.mp mem
      exact h.1 (List.mem_map_of_mem Prod.fst (List.mem_filter.mp m).1)

theorem boundedForget (g : Code) (n : Nat) (e : Env) (h : bounded g e) :
    bounded g (forget n e) :=
  ⟨distinctForget n e h.1,fun k o m => h.2 k o ((forgotten n e k o).mp m).1⟩

private theorem insertMem (n : Nat) (o : Origin) (e : Env) (x : Nat × Origin)
    (h : x ∈ Origins.insert n o e) : x = (n,o) ∨ x ∈ e := by
  induction e with
  | nil => exact List.mem_cons.mp h
  | cons y ys ih =>
    obtain ⟨k,b⟩ := y
    rw [Origins.insert] at h
    split at h
    · exact List.mem_cons.mp h
    · rcases List.mem_cons.mp h with eq | tail
      · exact .inr (List.mem_cons.mpr (.inl eq))
      · exact (ih tail).imp_right (List.mem_cons_of_mem _)

private theorem insertDistinct (n : Nat) (o : Origin) (e : Env)
    (h : NoDup (e.map Prod.fst)) (free : n ∉ e.map Prod.fst) :
    NoDup ((Origins.insert n o e).map Prod.fst) := by
  induction e with
  | nil => simp [Origins.insert,NoDup]
  | cons y ys ih =>
    obtain ⟨k,b⟩ := y
    rw [Origins.insert]
    split
    · rw [List.map_cons,NoDup]; exact ⟨free,h⟩
    · simp only [List.map_cons,List.mem_cons,not_or,NoDup] at h free
      rw [List.map_cons,NoDup]
      refine ⟨?_,ih h.2 free.2⟩
      intro mem
      obtain ⟨x,m,eq⟩ := List.mem_map.mp mem
      rcases insertMem n o ys x m with rfl | old
      · exact free.1 eq
      · exact h.1 (List.mem_map.mpr ⟨_,old,eq⟩)

theorem boundedBind (g : Code) (n : Nat) (o : Origin) (e : Env)
    (h : bounded g e) (hn : n ∈ names g) (ho : o ∈ origins g) :
    bounded g (Origins.bind n o e) := by
  have rest := boundedForget g n e h
  refine ⟨insertDistinct n o _ rest.1 (absent n e),?_⟩
  intro k b mem
  rcases insertMem n o _ (k,b) mem with eq | old
  · cases eq; exact ⟨hn,ho⟩
  · exact rest.2 k b old

theorem lookupMember (k : Nat) (e : Env) (o : Origin) (h : lookup k e = some o) :
    (k,o) ∈ e := member h

theorem boundedTransfer (g : Code) (a : Op) (q : Nat) (e f : Env)
    (mem : (a,q) ∈ edges g) (h : bounded g e) (tr : transfer e a = some f) : bounded g f := by
  have hn := List.mem_map_of_mem dst mem
  have ho := List.mem_map_of_mem literal mem
  cases a with
  | bind n o => cases tr; exact boundedBind g n o e h hn ho
  | assignView n k =>
    cases found : lookup k e <;> simp [transfer,found] at tr
    rename_i o
    subst f
    exact boundedBind g n o e h hn (h.2 k o (lookupMember k e o found)).2
  | last n => cases tr; exact boundedForget g n e h
  | use k =>
    cases found : lookup k e <;> simp [transfer,found] at tr
    subst f; exact h
  | write p =>
    simp only [transfer] at tr
    split at tr
    · cases tr; exact h
    · contradiction
  | pass => cases tr; exact h
  | unknown => contradiction

-- The alphabet may repeat symbols. Remove one matching position per distinct item.
private theorem lengthIncl {α : Type u} (xs ys : List α) (d : NoDup xs)
    (sub : ∀ x, x ∈ xs → x ∈ ys) : xs.length ≤ ys.length := by
  induction xs generalizing ys with
  | nil => exact Nat.zero_le _
  | cons x xs ih =>
    rw [NoDup] at d
    obtain ⟨left,right,rfl⟩ := List.append_of_mem (sub x (by simp))
    have rest : ∀ y, y ∈ xs → y ∈ left ++ right := by
      intro y mem
      have ne : y ≠ x := fun eq => d.1 (eq ▸ mem)
      simpa only [List.mem_append,List.mem_cons,ne,false_or] using
        sub y (List.mem_cons_of_mem _ mem)
    have len := ih _ d.2 rest
    simp only [List.length_append,List.length_cons] at len ⊢
    omega

-- Rocq admits propositions as alphabets. Lift each letter so Lean can store it in a list.
def words {α : Sort u} (alphabet : List (PLift α)) : Nat → List (List (PLift α))
  | 0 => [[]]
  | n+1 => [] :: alphabet.bind fun x => (words alphabet n).map (List.cons x)

theorem inWords (α : Sort u) (alphabet : List (PLift α)) (n : Nat) (xs : List (PLift α))
    (len : xs.length ≤ n)
    (sub : ∀ x : α, PLift.up x ∈ xs → PLift.up x ∈ alphabet) :
    xs ∈ words alphabet n := by
  induction n generalizing xs with
  | zero => cases xs <;> simp [words] at len ⊢
  | succ n ih =>
    cases xs with
    | nil => simp [words]
    | cons x xs =>
      have tail := ih xs (Nat.le_of_succ_le_succ len) (fun y m => sub y (List.mem_cons_of_mem x m))
      rw [words]
      exact List.mem_cons_of_mem _ (List.mem_bind.mpr
        ⟨x,sub x.down (List.Mem.head _),List.mem_map_of_mem (List.cons x) tail⟩)

-- Row environments use ordinary lists. Preserve the order and multiplicity of the words.
def listWords {α : Type u} (alphabet : List α) (n : Nat) : List (List α) :=
  (words (alphabet.map PLift.up) n).map (List.map PLift.down)

theorem inListWords (α : Type u) (alphabet : List α) (n : Nat) (xs : List α)
    (len : xs.length ≤ n) (sub : ∀ x, x ∈ xs → x ∈ alphabet) :
    xs ∈ listWords alphabet n := by
  have lifted := inWords α (alphabet.map PLift.up) n (xs.map PLift.up)
    (by rw [List.length_map]; exact len) (by
      intro x hx
      obtain ⟨y, hy, eq⟩ := List.mem_map.mp hx
      rw [← eq]
      exact List.mem_map_of_mem PLift.up (sub y hy))
  unfold listWords
  exact List.mem_map.mpr ⟨_, lifted, by rw [List.map_map]; exact List.map_id xs⟩

private def product {α β : Type} (xs : List α) (ys : List β) :=
  xs.bind fun x => ys.map (Prod.mk x)

private theorem inProduct {α β : Type} {xs : List α} {ys : List β} {x : α} {y : β}
    (hx : x ∈ xs) (hy : y ∈ ys) : (x,y) ∈ product xs ys :=
  List.mem_bind.mpr ⟨x,hx,List.mem_map_of_mem (Prod.mk x) hy⟩

-- This superset is only used to bound exploration, never to select a successor.
def rowUniverse (g : Code) (entry : Nat) : Table :=
  product (entry :: (edges g).map Prod.snd)
    (listWords (product (names g) (origins g)) (names g).length)

def boundedRow (g : Code) (entry : Nat) (r : Nat × Env) :=
  r.1 ∈ entry :: (edges g).map Prod.snd ∧ bounded g r.2

theorem within (g : Code) (entry : Nat) (r : Nat × Env) (h : boundedRow g entry r) :
    r ∈ rowUniverse g entry := by
  obtain ⟨p,e⟩ := r
  obtain ⟨pc,d,b⟩ := h
  refine inProduct pc (inListWords _ _ _ e ?_ ?_)
  · have sub : ∀ k, k ∈ e.map Prod.fst → k ∈ names g := by
      intro k mem
      obtain ⟨⟨n,o⟩,m,rfl⟩ := List.mem_map.mp mem
      exact (b n o m).1
    simpa only [List.length_map] using lengthIncl _ _ d sub
  · rintro ⟨k,o⟩ mem
    exact inProduct (b k o mem).1 (b k o mem).2

theorem stays (g : Code) (entry : Nat) (r d : Nat × Env) (h : boundedRow g entry r)
    (step : edgeStep g r d) : boundedRow g entry d := by
  obtain ⟨es,a,node,edge,tr⟩ := step
  have block : es ∈ g := List.get?_mem (n := r.1) (by rw [List.get?_eq_getElem?]; exact node)
  have mem : (a,d.1) ∈ edges g := List.mem_join.mpr ⟨es,block,edge⟩
  exact ⟨List.mem_cons_of_mem _ (List.mem_map_of_mem Prod.snd mem),
    boundedTransfer g a d.1 r.2 d.2 mem h.2 tr⟩

theorem enough (fuel : Nat) (g : Code) (entry : Nat) (t : Table)
    (distinct : NoDup t) (rows : ∀ r, r ∈ t → boundedRow g entry r)
    (len : (rowUniverse g entry).length ≤ fuel + t.length) :
    ∃ u, explore fuel g t = some u := by
  have extend (u : Table) (d : Nat × Env) (found : frontier g u = some d)
      (du : NoDup u) (bu : ∀ x, x ∈ u → boundedRow g entry x) :
      NoDup (d::u) ∧ ∀ x, x ∈ d::u → boundedRow g entry x := by
    obtain ⟨new,r,old,step⟩ := fresh g u d found
    refine ⟨⟨new,du⟩,?_⟩
    intro x m
    rcases List.mem_cons.mp m with rfl | rest
    · exact stays g entry r x (bu r old) step
    · exact bu x rest
  induction fuel generalizing t with
  | zero =>
    rw [explore]
    cases found : frontier g t with
    | none => exact ⟨t,rfl⟩
    | some d =>
      obtain ⟨more,all⟩ := extend t d found distinct rows
      have cap := lengthIncl (d::t) (rowUniverse g entry) more
        (fun x m => within g entry x (all x m))
      rw [List.length_cons] at cap
      omega
  | succ n ih =>
    rw [explore]
    cases found : frontier g t with
    | none => exact ⟨t,rfl⟩
    | some d =>
      obtain ⟨more,all⟩ := extend t d found distinct rows
      exact ih (d::t) more all (by rw [List.length_cons]; omega)

def bound (g : Code) (entry : Nat) := (rowUniverse g entry).length

theorem terminates (g : Code) (entry : Nat) (post : Env → Bool) :
    generate (bound g entry) g entry post ≠ .exhausted := by
  have init : boundedRow g entry (entry,[]) := by simp [boundedRow,bounded,NoDup]
  obtain ⟨u,done⟩ := enough (bound g entry) g entry [(entry,[])]
    (by simp [NoDup]) (by simpa using init) (by simp [bound]; omega)
  unfold generate
  rw [done]
  simp only; split <;> intro h <;> contradiction

theorem complete (g : Code) (entry : Nat) (post : Env → Bool) :
    (∃ i, models g entry post i) ↔ ∃ t, generate (bound g entry) g entry post = .accepted t := by
  constructor
  · rintro ⟨i,cert⟩
    cases result : generate (bound g entry) g entry post with
    | accepted t => exact ⟨t,rfl⟩
    | rejected => exact False.elim (rejection _ _ _ _ result i cert)
    | exhausted => exact False.elim (terminates g entry post result)
  · rintro ⟨t,result⟩
    exact ⟨tableInv t,(validateExact g entry post t).mp (generated _ _ _ _ _ result).1⟩

namespace Tests

-- Inputs imported by Generate.Tests from Validator.Cases.
private def loan : Origin := .loan (0,[])
private def clean : Env → Bool
  | [] => true
  | _ => false
private def choices : Code :=
  [[(.bind 0 .scalar,1),(.bind 0 loan,1)],
   [(.use 0,1),(.last 0,2)],[(.write (0,[]),3)],[]]

theorem discoversJoinAndLoop :
    (match generate 4 choices 0 clean with
     | .accepted t => validate choices 0 clean t = true ∧ t.length = 5
     | _ => False) := by
  exact ⟨rfl,rfl⟩

theorem budgetIsUnknown : generate 3 choices 0 clean = .exhausted := rfl

theorem closedSelfLoop : generate 0 [[(.pass,0)]] 0 clean = .accepted [(0,[])] := rfl

theorem unreachableUnknown :
    generate 0 [[],[(.unknown,1)]] 0 clean = .accepted [(0,[])] := rfl

theorem reachableUnknown : generate 0 [[(.unknown,0)]] 0 clean = .rejected := rfl

theorem missingNode : generate 1 [[(.pass,1)]] 0 clean = .rejected := rfl

theorem failedExit : generate 1 [[(.bind 0 loan,1)],[]] 0 clean = .rejected := rfl

def badJoin : Code := [[(.bind 0 .scalar,1),(.bind 0 loan,1)],[(.write (0,[]),2)],[]]

theorem oneBadArm : generate 4 badJoin 0 (fun _ => true) = .rejected := rfl

theorem noInvariant : ∀ i, ¬ models badJoin 0 (fun _ => true) i :=
  rejection 4 badJoin 0 (fun _ => true) oneBadArm

end Tests

def auditClaims :
    (∀ fuel g entry post t, generate fuel g entry post = .accepted t →
      validate g entry post t = true ∧ ∀ i, models g entry post i → inside i t) ∧
    (∀ fuel g entry post, generate fuel g entry post = .rejected →
      ∀ i, ¬ models g entry post i) ∧
    (∀ g entry post, generate (bound g entry) g entry post ≠ .exhausted) ∧
    (∀ g entry post, (∃ i, models g entry post i) ↔
      ∃ t, generate (bound g entry) g entry post = .accepted t) :=
  ⟨generated,rejection,terminates,complete⟩


end Generate
