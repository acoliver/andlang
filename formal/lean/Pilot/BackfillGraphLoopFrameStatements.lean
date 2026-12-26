import Pilot.BackfillGraphLoopFrame

set_option autoImplicit false

namespace Core0.GraphLoop.Frame7Statements
open Pilot.Memory Pilot.Ownership CallGraph GraphJobs GraphScope GraphRegion GraphView GraphNested
open Core2 (Definition Scope)
open Core1 (paramFact)
open GraphCheck GraphForward

variable (g : Program) (d0 : Definition) (rows : List GraphJobs.Row7)
  (P : Facts) (c : Scope) (gs0 : List (Option Core1.Grant))
  (stack : List Saved) (give : Kont)

-- Spell out the constructor types independently of the continuation abbreviations.
def ctx7_top_contract (ls : List GraphJobs.LJ) (k) : Frame7.ctx7 g d0 rows P c gs0 give ls [] k (GraphJobs.sink7 g d0 rows give ls k) :=
  @Frame7.ctx7.top g d0 rows P c gs0 give ls k

def ctx7_argument_contract (ls : List GraphJobs.LJ) (Ss k K d entry tr L gsym done t ps args slots) :
      Frame7.ctx7 g d0 rows P c gs0 give ls Ss k K → (d,entry) ∈ g.functions → d.returns = .owned tr →
      done ++ (.byTake,t) :: ps = d.parameters → Matches (done.map paramFact) slots →
      (∀ y ∈ L, valid d0 y = true) → disjointGrants (realG3 (I5 d0 P) (C5 c gs0) gsym) →
      (∀ x, some x ∈ gsym → entryOk d0 (ls.map Prod.fst) x) →
      Frame7.ctx7 g d0 rows P c gs0 give ls (L :: Ss) (.argument d entry ps args slots (realG3 (I5 d0 P) (C5 c gs0) gsym) (Frame7.CU d0 P c gs0 ls Ss) k)
        (fun u G => shapeEq u t && args5 (eval5 g d0 (ls.map Prod.fst) (L :: Ss)) d0
          (ls.map Prod.fst) (L :: Ss) ps args G (finK5 d0 (ls.map Prod.fst) Ss d gsym tr K)) :=
  @Frame7.ctx7.argument g d0 rows P c gs0 give ls Ss k K d entry tr L gsym done t ps args slots

def ctx7_argumentView_contract (ls : List GraphJobs.LJ) (d entry m tv o L gsym done t ps args slots q) :
      (d,entry) ∈ g.functions → d.returns = .view m tv o →
      validOriginB d.parameters d.returns = true →
      done ++ (.byTake,t) :: ps = d.parameters → Matches (done.map paramFact) slots →
      (∀ y ∈ L, valid d0 y = true) → disjointGrants (realG3 (I5 d0 P) (C5 c gs0) gsym) →
      (∀ x, some x ∈ gsym → entryOk d0 (ls.map Prod.fst) x) →
      Frame7.ctx7 g d0 rows P c gs0 give ls [L] (.argument d entry ps args slots (realG3 (I5 d0 P) (C5 c gs0) gsym)
        (Frame7.CU d0 P c gs0 ls []) (.bindView q))
        (fun u G => shapeEq u t && args5 (eval5 g d0 (ls.map Prod.fst) [L]) d0
          (ls.map Prod.fst) [L] ps args G (GraphJobs.finV7 d0 rows ls d gsym q)) :=
  @Frame7.ctx7.argumentView g d0 rows P c gs0 give ls d entry m tv o L gsym done t ps args slots q

def aft_unwind_contract (ls : List GraphJobs.LJ) (why : Exit) (locks : loans)
      (condition : GraphJobs.isView (GraphJobs.symWhy why) = false → locks = []) :
      Frame7.aft g d0 rows give ls locks (.unwind why locks) (GraphJobs.isView (GraphJobs.symWhy why))
        (fun G => GraphJobs.unw g d0 rows give ls G (GraphJobs.symWhy why)) :=
  @Frame7.aft.unwind g d0 rows give ls why locks condition

def aft_atPc_contract (ls : List GraphJobs.LJ) (q : Nat) : Frame7.aft g d0 rows give ls [] (.atPc q) false (fun G => GraphJobs.present7 rows q G ls) :=
  @Frame7.aft.atPc g d0 rows give ls q

def inv7_atPc_contract (pc G ls) : ((pc,G),ls) ∈ rows → Frame7.inv7 g d0 rows P c gs0 stack give ⟨Frame7.FR d0 P c gs0 ls [],stack,.atPc pc⟩ (P ++ G) :=
  @Frame7.inv7.atPc g d0 rows P c gs0 stack give pc G ls

def inv7_compute_contract (ls Ss e k K G) : wfl d0 (ls.map Prod.fst) →
      Frame7.ctx7 g d0 rows P c gs0 give ls Ss k K → VS d0 Ss → eval5 g d0 (ls.map Prod.fst) Ss G e K = true →
      Frame7.inv7 g d0 rows P c gs0 stack give ⟨Frame7.FR d0 P c gs0 ls Ss,stack,.compute e k⟩ (P ++ G) :=
  @Frame7.inv7.compute g d0 rows P c gs0 stack give ls Ss e k K G

def inv7_computeView_contract (ls fn args q G) : wfl d0 (ls.map Prod.fst) →
      GraphJobs.viewCall7 g d0 rows ls G fn args q = true →
      Frame7.inv7 g d0 rows P c gs0 stack give ⟨Frame7.FR d0 P c gs0 ls [],stack,.compute (.call fn args) (.bindView q)⟩ (P ++ G) :=
  @Frame7.inv7.computeView g d0 rows P c gs0 stack give ls fn args q G

def inv7_deliver_contract (ls Ss v k K G) : wfl d0 (ls.map Prod.fst) →
      Frame7.ctx7 g d0 rows P c gs0 give ls Ss k K → VS d0 Ss → K (shape v) G = true →
      Frame7.inv7 g d0 rows P c gs0 stack give ⟨Frame7.FR d0 P c gs0 ls Ss,stack,.deliver v k⟩ (P ++ G) :=
  @Frame7.inv7.deliver g d0 rows P c gs0 stack give ls Ss v k K G

def inv7_unwind_contract (ls why locks G) : wfl d0 (ls.map Prod.fst) →
      (GraphJobs.isView (GraphJobs.symWhy why) = false → locks = []) →
      GraphJobs.unw g d0 rows give ls G (GraphJobs.symWhy why) = true →
      Frame7.inv7 g d0 rows P c gs0 stack give ⟨Frame7.FR d0 P c gs0 ls [],stack,.unwind why locks⟩ (P ++ G) :=
  @Frame7.inv7.unwind g d0 rows P c gs0 stack give ls why locks G

def inv7_jobs_contract (ls js locks after free K G) : wfl d0 (ls.map Prod.fst) →
      Frame7.aft g d0 rows give ls locks after free K →
      GraphJobs.jobsOk d0 (ls.map Prod.fst) free js G K = true →
      Frame7.inv7 g d0 rows P c gs0 stack give ⟨Frame7.FR d0 P c gs0 ls [],stack,.jobs js locks after⟩ (P ++ G) :=
  @Frame7.inv7.jobs g d0 rows P c gs0 stack give ls js locks after free K G

def inv7_install_contract (ls a v rest after K G) : wfl d0 (ls.map Prod.fst) →
      Frame7.aft g d0 rows give ls [] after false K →
      (match symWrite3 d0 (ls.map Prod.fst) G a (shape v) with
       | some G2 => GraphJobs.jobsOk d0 (ls.map Prod.fst) false rest G2 K
       | none => false) = true →
      Frame7.inv7 g d0 rows P c gs0 stack give ⟨Frame7.FR d0 P c gs0 ls [],stack,.install a v [] (.jobs rest [] after)⟩ (P ++ G) :=
  @Frame7.inv7.install g d0 rows P c gs0 stack give ls a v rest after K G

def inv7_breaking_contract (r a v q G) : wfl d0 (r.map Prod.fst) →
      (match symWrite3 d0 (r.map Prod.fst) G a (shape v) with
       | some G' => GraphJobs.present7 rows q G' r
       | none => false) = true →
      Frame7.inv7 g d0 rows P c gs0 stack give ⟨Frame7.FR d0 P c gs0 r [],stack,.breaking a v q⟩ (P ++ G) :=
  @Frame7.inv7.breaking g d0 rows P c gs0 stack give r a v q G

def inv7_gather_contract (ls Ss k K d entry tr L gsym done ps args slots G) :
      wfl d0 (ls.map Prod.fst) → Frame7.ctx7 g d0 rows P c gs0 give ls Ss k K → VS d0 Ss →
      (d,entry) ∈ g.functions → d.returns = .owned tr → done ++ ps = d.parameters →
      Matches (done.map paramFact) slots → (∀ y ∈ L, valid d0 y = true) →
      disjointGrants (realG3 (I5 d0 P) (C5 c gs0) gsym) →
      (∀ x, some x ∈ gsym → entryOk d0 (ls.map Prod.fst) x) →
      args5 (eval5 g d0 (ls.map Prod.fst) (L :: Ss)) d0 (ls.map Prod.fst) (L :: Ss)
        ps args G (finK5 d0 (ls.map Prod.fst) Ss d gsym tr K) = true →
      Frame7.inv7 g d0 rows P c gs0 stack give ⟨Frame7.FR d0 P c gs0 ls (L :: Ss),stack,
        .gather d entry ps args slots (realG3 (I5 d0 P) (C5 c gs0) gsym) (Frame7.CU d0 P c gs0 ls Ss) k⟩ (P ++ G) :=
  @Frame7.inv7.gather g d0 rows P c gs0 stack give ls Ss k K d entry tr L gsym done ps args slots G

def inv7_gatherView_contract (ls d entry m tv o L gsym done ps args slots q G) :
      wfl d0 (ls.map Prod.fst) → (d,entry) ∈ g.functions → d.returns = .view m tv o →
      validOriginB d.parameters d.returns = true → done ++ ps = d.parameters →
      Matches (done.map paramFact) slots → (∀ y ∈ L, valid d0 y = true) →
      disjointGrants (realG3 (I5 d0 P) (C5 c gs0) gsym) →
      (∀ x, some x ∈ gsym → entryOk d0 (ls.map Prod.fst) x) →
      args5 (eval5 g d0 (ls.map Prod.fst) [L]) d0 (ls.map Prod.fst) [L]
        ps args G (GraphJobs.finV7 d0 rows ls d gsym q) = true →
      Frame7.inv7 g d0 rows P c gs0 stack give ⟨Frame7.FR d0 P c gs0 ls [L],stack,
        .gather d entry ps args slots (realG3 (I5 d0 P) (C5 c gs0) gsym) (Frame7.CU d0 P c gs0 ls []) (.bindView q)⟩ (P ++ G) :=
  @Frame7.inv7.gatherView g d0 rows P c gs0 stack give ls d entry m tv o L gsym done ps args slots q G

theorem aft_free_contract {ls : List GraphJobs.LJ} {locks : loans} {after : Phase}
    {free : Bool} {K : Facts → Bool}
    (continuation : Frame7.aft g d0 rows give ls locks after free K)
    (isFree : free = false) : locks = [] :=
  aft_free g d0 rows give continuation isFree

theorem ctx7_settled_contract {ls : List GraphJobs.LJ} {Ss : Layers} {k : Sink} {K : Kont}
    {t : Ty} {G : Facts}
    (context : Frame7.ctx7 g d0 rows P c gs0 give ls Ss k K)
    (evaluated : K t G = true) : settled7 k :=
  ctx7_settled g d0 rows P c gs0 give context evaluated

end Core0.GraphLoop.Frame7Statements
