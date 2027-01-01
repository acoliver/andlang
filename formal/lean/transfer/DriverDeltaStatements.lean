import DriverDelta
open DriverDelta
example (d : Option Nat) (name : String) (e : Option Nat) (i : Nat) :
    resolveConst d name e = .noneVariant i ↔ d = none ∧ name = "None" ∧ e = some i :=
  fallback_exact d name e i
example (id : Nat) (name : String) (e : Option Nat) :
    resolveConst (some id) name e = .item id := declared_shadows id name e
example (name : String) (e : Option Nat) (h : name ≠ "None") :
    resolveConst none name e = .unknown := typo_unknown name e h
example : syntaxTrace false true true = [.load, .lex, .parse] := rfl
example : syntaxTrace true true false = [.loadManifests, .loadPackage] := rfl
example (p l x : Bool) :
    Stage.expand ∉ syntaxTrace p l x ∧ Stage.check ∉ syntaxTrace p l x ∧
    Stage.flow ∉ syntaxTrace p l x ∧ Stage.borrow ∉ syntaxTrace p l x ∧
    Stage.emitC ∉ syntaxTrace p l x ∧ Stage.buildExecutable ∉ syntaxTrace p l x :=
  syntax_only_boundary p l x
example : syntaxTrace false true false = [.load, .lex] := standalone_lex_failure
example (x : Bool) : syntaxTrace true false x = [.loadManifests] := package_manifest_failure x
example (s n : Nat) (h : s ≤ n) : n - s + s = n := duration_exact s n h
