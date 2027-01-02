import Pilot.Generated

namespace Pilot
open Outcome Value
set_option maxRecDepth 8192
set_option maxHeartbeats 4000000

-- Two calls go through the recursive link. Leave checks on and off.
theorem windowHit :
    bytes_at_run 120 true bytes_at bytes_at_ensures_0 same_bytes [88,47,90] 1 [47,90] =
      returned true := by rfl

theorem windowMiss :
    bytes_at_run 120 false bytes_at bytes_at_ensures_0 same_bytes [88,47,90] 1 [47,91] =
      returned false := by rfl

theorem emptyWindow :
    bytes_at_run 50 true bytes_at bytes_at_ensures_0 same_bytes [] 0 [] =
      returned true := by rfl

theorem guardSeparatesFailures :
    bytes_at_run 50 true bytes_at bytes_at_ensures_0 same_bytes [] 18446744073709551615 [7] =
      failedRequires ∧
    bytes_at_run 50 false bytes_at bytes_at_ensures_0 same_bytes [] 18446744073709551615 [7] =
      overflow := by constructor <;> rfl

theorem insufficientFuel :
    body_run 1 true byte_is byte_is_ensures_0 [7] 0 7 = timeout := by rfl

theorem missingLink :
    init (runBlock true 20 [] false byte_is) byte_is [lexer [7], num 0, num 7] =
      invalid := by rfl

-- Weaken the byte read guard to admit i == length, retaining every operand.
def badGuard : Code :=
  { byte_is with blocks := byte_is.blocks.map fun block =>
    { block with ops := block.ops.map fun op => match op with
      | .Lt d x y => .Le d x y
      | other => other } }

theorem boundMutation :
    body_run 14 true byte_is byte_is_ensures_0 [7] 1 7 = returned false ∧
    body_run 14 true badGuard byte_is_ensures_0 [7] 1 7 = bounds := by
  constructor <;> rfl

-- A bug in the body is visible to the unchanged actual postcondition.
def badResult : Code :=
  { byte_is with blocks := byte_is.blocks.map fun block =>
    { block with ops := block.ops.map fun op => match op with
      | .Eq d x y => .Ne d x y
      | other => other } }

theorem resultMutation :
    body_run 14 true badResult byte_is_ensures_0 [7] 0 7 = failedEnsures ∧
    body_run 14 false badResult byte_is_ensures_0 [7] 0 7 = returned false := by
  constructor <;> rfl

-- Remove the result constraint by replacing the final equality with true.
def weakClause : Code :=
  { byte_is_ensures_0 with blocks := byte_is_ensures_0.blocks.map fun block =>
    { block with ops := block.ops.map fun op => match op with
      | .Eq 12 11 10 => .ConstBool 12 true
      | other => other } }

theorem clauseMutation :
    predicate_run 3 true weakClause [7] 0 7 true = returned true ∧
    predicate_run 3 true weakClause [7] 0 7 false = returned true ∧
    predicate_run 3 true byte_is_ensures_0 [7] 0 7 false = returned false := by
  repeat first | rfl | constructor
end Pilot
