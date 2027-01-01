import Std

/- Restricted reference contracts for the d93fd88d driver and constant-name delta.
   Not a compiler, parser or runtime refinement theorem. -/
namespace DriverDelta

inductive Resolved where
  | item (id : Nat)
  | noneVariant (enumId : Nat)
  | unknown
  deriving DecidableEq

-- The expected Option instance (if any) comes from type checking.
def resolveConst (declared : Option Nat) (spelling : String)
    (expectedOption : Option Nat) : Resolved :=
  match declared with
  | some id => .item id
  | none => if spelling = "None" then
      match expectedOption with
      | some id => .noneVariant id
      | none => .unknown
    else .unknown

theorem declared_shadows (id : Nat) (name : String) (e : Option Nat) :
    resolveConst (some id) name e = .item id := rfl

theorem fallback_exact (d : Option Nat) (name : String) (e : Option Nat) (id : Nat) :
    resolveConst d name e = .noneVariant id ↔ d = none ∧ name = "None" ∧ e = some id := by
  cases d <;> cases e <;> by_cases h : name = "None" <;> simp [resolveConst, h]

theorem typo_unknown (name : String) (e : Option Nat) (h : name ≠ "None") :
    resolveConst none name e = .unknown := by
  simp [resolveConst, h]

inductive Stage where
  | load | lex | parse | loadManifests | loadPackage
  | expand | check | flow | borrow | emitC | buildExecutable
  deriving DecidableEq

-- Attempted stages only; failing a stage still records that stage.
-- For packages, the load-package stage aggregates module loading and lex/parse.
def syntaxTrace (package loaded lexed : Bool) : List Stage :=
  if package then
    if loaded then [.loadManifests, .loadPackage] else [.loadManifests]
  else
    if loaded then
      if lexed then [.load, .lex, .parse] else [.load, .lex]
    else [.load]

theorem syntax_only_boundary (p l x : Bool) :
    Stage.expand ∉ syntaxTrace p l x ∧ Stage.check ∉ syntaxTrace p l x ∧
    Stage.flow ∉ syntaxTrace p l x ∧ Stage.borrow ∉ syntaxTrace p l x ∧
    Stage.emitC ∉ syntaxTrace p l x ∧ Stage.buildExecutable ∉ syntaxTrace p l x := by
  cases p <;> cases l <;> cases x <;> simp [syntaxTrace]

theorem standalone_lex_failure :
    syntaxTrace false true false = [.load, .lex] := rfl

theorem package_manifest_failure (lexed : Bool) :
    syntaxTrace true false lexed = [.loadManifests] := rfl

-- Mathematical duration assuming unwrapped monotonic readings, not a
-- proof of the POSIX/Windows clock implementation or u64 conversion.
theorem duration_exact (since now : Nat) (h : since ≤ now) :
    now - since + since = now := Nat.sub_add_cancel h

end DriverDelta
