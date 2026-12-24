import Pilot.Witness
import Pilot.BackfillOrigins

namespace Origins.Tests

def borrow := Op.bind 0 (.loan Examples.root)
def write := Op.write Examples.root
def released (e : Env) := e = []

def loop : Graph
  | 0 => some [(borrow,1)]
  | 1 => some [(.pass,1), (.use 0,2)]
  | 2 => some [(.last 0,3)]
  | 3 => some [(write,4)]
  | 4 => some []
  | _ => none

def live : Invariant := fun p e =>
  match p with
  | 0 | 3 | 4 => e = []
  | 1 | 2 => e = [(0,.loan Examples.root)]
  | _ => False

theorem acceptsLoop : Certificate loop 0 released live := by
  refine ⟨rfl,?_⟩
  intro p e h
  rcases p with _ | _ | _ | _ | _ | p
  all_goals simp only [live] at h
  all_goals try contradiction
  all_goals
    subst e
    refine ⟨_,rfl,by simp [released],?_⟩
    intro a q mem
    simp only [List.mem_cons, Prod.mk.injEq, List.not_mem_nil, or_false] at mem
  all_goals
    first
    | (obtain ⟨rfl,rfl⟩ := And.intro mem.left mem.right)
    | rcases mem with ⟨rfl,rfl⟩ | ⟨rfl,rfl⟩
  all_goals exact ⟨_,rfl,rfl⟩

def join : Graph
  | 0 => some [(.bind 0 .scalar,1), (borrow,1)]
  | 1 => some [(write,2)]
  | 2 => some [(.use 0,3)]
  | 3 => some []
  | _ => none

theorem rejectsJoin (i : Invariant) (post : Env → Prop) : ¬ Certificate join 0 post i := by
  intro cert
  have path : Walk join 0 [borrow,write] 2 := by
    apply Walk.follow (q := 1) rfl (List.mem_cons_of_mem _ (List.Mem.head _))
    exact .follow (q := 2) rfl (.head _) .here
  obtain ⟨f,der,_⟩ := walkPrefix cert path [] cert.starts
  have h := (exactCheck _ _ f).mpr der
  contradiction

theorem rejectsMissingExit (i : Invariant) (post : Env → Prop) :
    ¬ Certificate (fun _ => none) 0 post i := by
  intro cert
  obtain ⟨_,h,_⟩ := cert.closed 0 [] cert.starts
  contradiction

def joinOk : Graph
  | 0 => some [(.bind 0 .scalar,1), (borrow,1)]
  | 1 => some [(.use 0,2)]
  | 2 => some [(.last 0,3)]
  | 3 => some [(write,4)]
  | 4 => some []
  | _ => none

def either : Invariant := fun p e =>
  match p with
  | 0 | 3 | 4 => e = []
  | 1 | 2 => e = [(0,.scalar)] ∨ e = [(0,.loan Examples.root)]
  | _ => False

theorem acceptsJoin : Certificate joinOk 0 released either := by
  refine ⟨rfl,?_⟩
  intro p e h
  rcases p with _ | _ | _ | _ | _ | p
  all_goals simp only [either] at h
  all_goals try contradiction
  all_goals
    first | subst e | rcases h with rfl | rfl
  all_goals
    refine ⟨_,rfl,by simp [released],?_⟩
    intro a q mem
    simp only [List.mem_cons, Prod.mk.injEq, List.not_mem_nil, or_false] at mem
  all_goals
    first
    | (obtain ⟨rfl,rfl⟩ := And.intro mem.left mem.right)
    | rcases mem with ⟨rfl,rfl⟩ | ⟨rfl,rfl⟩
  all_goals exact ⟨_,rfl,by first | rfl | left; rfl | right; rfl⟩

end Origins.Tests
