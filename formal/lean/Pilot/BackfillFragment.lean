import Pilot.BackfillByteIs

namespace Pilot.Historical

-- Fragment uses an inductive pair for blocks and a separate stop reason.
-- The machine uses a structure and flattens stop reasons into Outcome.
inductive SourceBlock where
  | block (ops : List Op) (exit : Term)

def toBlock : SourceBlock → Block
  | .block ops exit => ⟨ops, exit⟩

def fromBlock (b : Block) := SourceBlock.block b.ops b.exit

theorem blockRoundTrip : (∀ b, toBlock (fromBlock b) = b) ∧ (∀ b, fromBlock (toBlock b) = b) :=
  ⟨fun _ => rfl, fun b => by cases b; rfl⟩

inductive Stop where
  | timeout | invalidCore | outOfBounds | failedEnsures | overflow | failedRequires

inductive SourceOutcome where
  | returned (b : Bool)
  | stopped (why : Stop)
  | atSelfCall (s : List Nat) (i : Nat) (p : List Nat) (k : Nat)

def flatten : SourceOutcome → Outcome
  | .returned b => .returned b
  | .stopped .timeout => .timeout
  | .stopped .invalidCore => .invalid
  | .stopped .outOfBounds => .bounds
  | .stopped .failedEnsures => .failedEnsures
  | .stopped .overflow => .overflow
  | .stopped .failedRequires => .failedRequires
  | .atSelfCall s i p k => .selfEdge s i p k

def expand : Outcome → SourceOutcome
  | .returned b => .returned b
  | .timeout => .stopped .timeout
  | .invalid => .stopped .invalidCore
  | .bounds => .stopped .outOfBounds
  | .failedEnsures => .stopped .failedEnsures
  | .overflow => .stopped .overflow
  | .failedRequires => .stopped .failedRequires
  | .selfEdge s i p k => .atSelfCall s i p k

theorem outcomeRoundTrip : (∀ o, flatten (expand o) = o) ∧ (∀ o, expand (flatten o) = o) := by
  constructor
  · intro o; cases o <;> rfl
  · intro o; cases o with
    | stopped why => cases why <;> rfl
    | _ => rfl

def invalidCore := SourceOutcome.stopped .invalidCore
def intLt (x y : Nat) := decide (x < y)

def run (n : Nat) (c : Bool) (helper : Option Code) (f : Code) :=
  init (runBlock c n (match helper with | some g => [(g,false)] | none => []) false f) f

theorem byteRuns (n : Nat) (c : Bool) (f g : Code) (s : List Nat) (i b : Nat) (r : Bool) :
    body_run n c f g s i b = run n c (some g) f [.lexer s, .num i, .num b] ∧
    predicate_run n c g s i b r = run n c none g [.bit r, .num i, .text s, .num b] := ⟨rfl, rfl⟩

end Pilot.Historical
