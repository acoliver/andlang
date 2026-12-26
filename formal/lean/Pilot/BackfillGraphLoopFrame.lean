import Pilot.BackfillGraphLoopSteps

set_option autoImplicit false

namespace Core0.GraphLoop
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphForward GraphScope GraphRegion GraphView GraphJobs GraphNested
open Core1 (Grant paramFact)
open Core2 (Argument Definition Scope)
open GraphNested (Layers Kont VS)

variable (g : Program) (d0 : Definition) (rows : List GraphJobs.Row7)
variable (P : Facts) (c : Scope) (gs0 : List (Option Grant)) (stack : List Saved)
variable (give : Kont)

def settled7 (k : Sink) : Prop :=
  match k with
  | .ignore _ | .store _ _ | .test _ _ | .give | .leave | .argument .. => True
  | _ => False

namespace Frame7
abbrev I := I5 d0 P
abbrev C := C5 c gs0
abbrev FR (ls : List GraphJobs.LJ) (Ss : Layers) : Activation :=
  GraphJobs.frame7 d0 P c gs0 ls Ss
abbrev CU (ls : List GraphJobs.LJ) (Ss : Layers) : Scope :=
  cur (I5 d0 P) (C5 c gs0) (ls.map Prod.fst) Ss

-- A value argument resumes the remaining arguments with its original layers.
abbrev argumentKont7 (ls : List GraphJobs.LJ) (Ss : Layers) (t : Ty)
    (ps : Core1.Formals) (args : List Argument) (fin : Facts → Bool) : Kont :=
  fun u G => shapeEq u t && args5 (eval5 g d0 (ls.map Prod.fst) Ss) d0
    (ls.map Prod.fst) Ss ps args G fin

abbrev unwindKont7 (ls : List GraphJobs.LJ) (why : Exit) (G : Facts) :=
  GraphJobs.unw g d0 rows give ls G (GraphJobs.symWhy why)

abbrev atKont7 (ls : List GraphJobs.LJ) (q : Nat) (G : Facts) :=
  GraphJobs.present7 rows q G ls

abbrev installWrite7 (ls : List GraphJobs.LJ) (G : Facts) (a : access)
    (t : Ty) (rest : List CallGraph.Job) (K : Facts → Bool) : Bool :=
  match symWrite3 d0 (ls.map Prod.fst) G a t with
  | some G2 => GraphJobs.jobsOk d0 (ls.map Prod.fst) false rest G2 K
  | none => false

abbrev breakingWrite7 (r : List GraphJobs.LJ) (G : Facts) (a : access)
    (t : Ty) (q : Nat) : Bool :=
  match symWrite3 d0 (r.map Prod.fst) G a t with
  | some G' => GraphJobs.present7 rows q G' r
  | none => false

inductive ctx7 (ls : List GraphJobs.LJ) : Layers → Sink → Kont → Prop where
  | top (k) : ctx7 ls [] k (GraphJobs.sink7 g d0 rows give ls k)
  | argument (Ss k K d entry tr L gsym done t ps args slots) :
      ctx7 ls Ss k K → (d,entry) ∈ g.functions → d.returns = .owned tr →
      done ++ (.byTake,t) :: ps = d.parameters → Matches (done.map paramFact) slots →
      (∀ y ∈ L, valid d0 y = true) → disjointGrants (realG3 (I5 d0 P) (C5 c gs0) gsym) →
      (∀ x, some x ∈ gsym → entryOk d0 (ls.map Prod.fst) x) →
      ctx7 ls (L :: Ss) (.argument d entry ps args slots (realG3 (I5 d0 P) (C5 c gs0) gsym) (CU d0 P c gs0 ls Ss) k)
        (argumentKont7 g d0 ls (L :: Ss) t ps args (finK5 d0 (ls.map Prod.fst) Ss d gsym tr K))
  | argumentView (d entry m tv o L gsym done t ps args slots q) :
      (d,entry) ∈ g.functions → d.returns = .view m tv o →
      validOriginB d.parameters d.returns = true →
      done ++ (.byTake,t) :: ps = d.parameters → Matches (done.map paramFact) slots →
      (∀ y ∈ L, valid d0 y = true) → disjointGrants (realG3 (I5 d0 P) (C5 c gs0) gsym) →
      (∀ x, some x ∈ gsym → entryOk d0 (ls.map Prod.fst) x) →
      ctx7 ls [L] (.argument d entry ps args slots (realG3 (I5 d0 P) (C5 c gs0) gsym)
        (CU d0 P c gs0 ls []) (.bindView q))
        (argumentKont7 g d0 ls [L] t ps args (GraphJobs.finV7 d0 rows ls d gsym q))

inductive aft (ls : List GraphJobs.LJ) : loans → Phase → Bool → (Facts → Bool) → Prop where
  | unwind (why : Exit) (locks : loans)
      (condition : GraphJobs.isView (GraphJobs.symWhy why) = false → locks = []) :
      aft ls locks (.unwind why locks) (GraphJobs.isView (GraphJobs.symWhy why))
        (unwindKont7 g d0 rows give ls why)
  | atPc (q : Nat) : aft ls [] (.atPc q) false (atKont7 rows ls q)

inductive inv7 : Control → Facts → Prop where
  | atPc (pc G ls) : ((pc,G),ls) ∈ rows → inv7 ⟨FR d0 P c gs0 ls [],stack,.atPc pc⟩ (P ++ G)
  | compute (ls Ss e k K G) : wfl d0 (ls.map Prod.fst) →
      ctx7 g d0 rows P c gs0 give ls Ss k K → VS d0 Ss → eval5 g d0 (ls.map Prod.fst) Ss G e K = true →
      inv7 ⟨FR d0 P c gs0 ls Ss,stack,.compute e k⟩ (P ++ G)
  | computeView (ls fn args q G) : wfl d0 (ls.map Prod.fst) →
      GraphJobs.viewCall7 g d0 rows ls G fn args q = true →
      inv7 ⟨FR d0 P c gs0 ls [],stack,.compute (.call fn args) (.bindView q)⟩ (P ++ G)
  | deliver (ls Ss v k K G) : wfl d0 (ls.map Prod.fst) →
      ctx7 g d0 rows P c gs0 give ls Ss k K → VS d0 Ss → K (shape v) G = true →
      inv7 ⟨FR d0 P c gs0 ls Ss,stack,.deliver v k⟩ (P ++ G)
  | unwind (ls why locks G) : wfl d0 (ls.map Prod.fst) →
      (GraphJobs.isView (GraphJobs.symWhy why) = false → locks = []) →
      GraphJobs.unw g d0 rows give ls G (GraphJobs.symWhy why) = true →
      inv7 ⟨FR d0 P c gs0 ls [],stack,.unwind why locks⟩ (P ++ G)
  | jobs (ls js locks after free K G) : wfl d0 (ls.map Prod.fst) →
      aft g d0 rows give ls locks after free K →
      GraphJobs.jobsOk d0 (ls.map Prod.fst) free js G K = true →
      inv7 ⟨FR d0 P c gs0 ls [],stack,.jobs js locks after⟩ (P ++ G)
  | install (ls a v rest after K G) : wfl d0 (ls.map Prod.fst) →
      aft g d0 rows give ls [] after false K →
      installWrite7 d0 ls G a (shape v) rest K = true →
      inv7 ⟨FR d0 P c gs0 ls [],stack,.install a v [] (.jobs rest [] after)⟩ (P ++ G)
  | breaking (r a v q G) : wfl d0 (r.map Prod.fst) →
      breakingWrite7 d0 rows r G a (shape v) q = true →
      inv7 ⟨FR d0 P c gs0 r [],stack,.breaking a v q⟩ (P ++ G)
  | gather (ls Ss k K d entry tr L gsym done ps args slots G) :
      wfl d0 (ls.map Prod.fst) → ctx7 g d0 rows P c gs0 give ls Ss k K → VS d0 Ss →
      (d,entry) ∈ g.functions → d.returns = .owned tr → done ++ ps = d.parameters →
      Matches (done.map paramFact) slots → (∀ y ∈ L, valid d0 y = true) →
      disjointGrants (realG3 (I5 d0 P) (C5 c gs0) gsym) →
      (∀ x, some x ∈ gsym → entryOk d0 (ls.map Prod.fst) x) →
      args5 (eval5 g d0 (ls.map Prod.fst) (L :: Ss)) d0 (ls.map Prod.fst) (L :: Ss)
        ps args G (finK5 d0 (ls.map Prod.fst) Ss d gsym tr K) = true →
      inv7 ⟨FR d0 P c gs0 ls (L :: Ss),stack,
        .gather d entry ps args slots (realG3 (I5 d0 P) (C5 c gs0) gsym) (CU d0 P c gs0 ls Ss) k⟩ (P ++ G)
  | gatherView (ls d entry m tv o L gsym done ps args slots q G) :
      wfl d0 (ls.map Prod.fst) → (d,entry) ∈ g.functions → d.returns = .view m tv o →
      validOriginB d.parameters d.returns = true → done ++ ps = d.parameters →
      Matches (done.map paramFact) slots → (∀ y ∈ L, valid d0 y = true) →
      disjointGrants (realG3 (I5 d0 P) (C5 c gs0) gsym) →
      (∀ x, some x ∈ gsym → entryOk d0 (ls.map Prod.fst) x) →
      args5 (eval5 g d0 (ls.map Prod.fst) [L]) d0 (ls.map Prod.fst) [L]
        ps args G (GraphJobs.finV7 d0 rows ls d gsym q) = true →
      inv7 ⟨FR d0 P c gs0 ls [L],stack,
        .gather d entry ps args slots (realG3 (I5 d0 P) (C5 c gs0) gsym) (CU d0 P c gs0 ls []) (.bindView q)⟩ (P ++ G)

end Frame7

namespace Stable7
abbrev CArg' := @Frame7.ctx7.argument g d0 rows P c gs0 give
abbrev CArgV' := @Frame7.ctx7.argumentView g d0 rows P c gs0 give
end Stable7

theorem aft_free {ls : List GraphJobs.LJ} {locks : loans} {after : Phase}
    {free : Bool} {K : Facts → Bool}
    (continuation : Frame7.aft g d0 rows give ls locks after free K)
    (isFree : free = false) : locks = [] := by
  cases continuation with
  | unwind _ _ condition => exact condition isFree
  | atPc _ => rfl

theorem ctx7_settled {ls : List GraphJobs.LJ} {Ss : Layers} {k : Sink} {K : Kont}
    {t : Ty} {G : Facts}
    (context : Frame7.ctx7 g d0 rows P c gs0 give ls Ss k K)
    (evaluated : K t G = true) : settled7 k := by
  cases context with
  | top => cases k <;> simp only [GraphJobs.sink7] at evaluated <;> first | contradiction | trivial
  | argument => exact True.intro
  | argumentView => exact True.intro

end Core0.GraphLoop
