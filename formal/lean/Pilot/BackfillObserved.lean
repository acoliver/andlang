import Pilot.BackfillBytesAt
import Pilot.Observed

-- Pin each concrete goal independently of the generated proof module.
namespace Pilot.Historical

theorem byte_is_false_0_body :
  body_run 14 true byte_is byte_is_ensures_0 [47, 42, 42, 47, 32, 47] 1 47 = .returned false :=
  Pilot.byte_is_false_0_body

theorem byte_is_false_0_actual :
  predicate_run 3 true byte_is_ensures_0 [47, 42, 42, 47, 32, 47] 1 47 false = .returned true :=
  Pilot.byte_is_false_0_actual

theorem byte_is_false_0_alternative :
  predicate_run 3 true byte_is_ensures_0 [47, 42, 42, 47, 32, 47] 1 47 false = .returned true :=
  Pilot.byte_is_false_0_alternative

theorem byte_is_false_1_body :
  body_run 14 true byte_is byte_is_ensures_0 [47, 42, 42, 47, 32, 47] 1 42 = .returned true :=
  Pilot.byte_is_false_1_body

theorem byte_is_false_1_actual :
  predicate_run 3 true byte_is_ensures_0 [47, 42, 42, 47, 32, 47] 1 42 true = .returned true :=
  Pilot.byte_is_false_1_actual

theorem byte_is_false_1_alternative :
  predicate_run 3 true byte_is_ensures_0 [47, 42, 42, 47, 32, 47] 1 42 false = .returned false :=
  Pilot.byte_is_false_1_alternative

theorem byte_is_false_2_body :
  body_run 14 true byte_is byte_is_ensures_0 [47, 42, 42, 47, 32, 47] 3 47 = .returned true :=
  Pilot.byte_is_false_2_body

theorem byte_is_false_2_actual :
  predicate_run 3 true byte_is_ensures_0 [47, 42, 42, 47, 32, 47] 3 47 true = .returned true :=
  Pilot.byte_is_false_2_actual

theorem byte_is_false_2_alternative :
  predicate_run 3 true byte_is_ensures_0 [47, 42, 42, 47, 32, 47] 3 47 false = .returned false :=
  Pilot.byte_is_false_2_alternative

theorem byte_is_false_3_body :
  body_run 14 true byte_is byte_is_ensures_0 [47, 42, 42, 47, 32, 47] 6 47 = .returned false :=
  Pilot.byte_is_false_3_body

theorem byte_is_false_3_actual :
  predicate_run 3 true byte_is_ensures_0 [47, 42, 42, 47, 32, 47] 6 47 false = .returned true :=
  Pilot.byte_is_false_3_actual

theorem byte_is_false_3_alternative :
  predicate_run 3 true byte_is_ensures_0 [47, 42, 42, 47, 32, 47] 6 47 false = .returned true :=
  Pilot.byte_is_false_3_alternative

theorem byte_is_false_4_body :
  body_run 14 true byte_is byte_is_ensures_0 [47, 42, 42, 47, 32, 47] 6 42 = .returned false :=
  Pilot.byte_is_false_4_body

theorem byte_is_false_4_actual :
  predicate_run 3 true byte_is_ensures_0 [47, 42, 42, 47, 32, 47] 6 42 false = .returned true :=
  Pilot.byte_is_false_4_actual

theorem byte_is_false_4_alternative :
  predicate_run 3 true byte_is_ensures_0 [47, 42, 42, 47, 32, 47] 6 42 false = .returned true :=
  Pilot.byte_is_false_4_alternative

theorem byte_is_false_entries :
  (wellFormed [47, 42, 42, 47, 32, 47] 1 47) ∧
  (wellFormed [47, 42, 42, 47, 32, 47] 1 42) ∧
  (wellFormed [47, 42, 42, 47, 32, 47] 3 47) ∧
  (wellFormed [47, 42, 42, 47, 32, 47] 6 47) ∧
  (wellFormed [47, 42, 42, 47, 32, 47] 6 42) :=
  by
  simp [wellFormed, bytesAtWf, bytesAtRequires, bytes64, usize64, usizeMax, limit] <;> decide

theorem byte_is_true_0_body :
  body_run 14 true byte_is byte_is_ensures_0 [47, 42, 42, 47, 32, 47] 1 47 = .returned false :=
  Pilot.byte_is_true_0_body

theorem byte_is_true_0_actual :
  predicate_run 3 true byte_is_ensures_0 [47, 42, 42, 47, 32, 47] 1 47 false = .returned true :=
  Pilot.byte_is_true_0_actual

theorem byte_is_true_0_alternative :
  predicate_run 3 true byte_is_ensures_0 [47, 42, 42, 47, 32, 47] 1 47 true = .returned false :=
  Pilot.byte_is_true_0_alternative

theorem byte_is_true_1_body :
  body_run 14 true byte_is byte_is_ensures_0 [47, 42, 42, 47, 32, 47] 1 42 = .returned true :=
  Pilot.byte_is_true_1_body

theorem byte_is_true_1_actual :
  predicate_run 3 true byte_is_ensures_0 [47, 42, 42, 47, 32, 47] 1 42 true = .returned true :=
  Pilot.byte_is_true_1_actual

theorem byte_is_true_1_alternative :
  predicate_run 3 true byte_is_ensures_0 [47, 42, 42, 47, 32, 47] 1 42 true = .returned true :=
  Pilot.byte_is_true_1_alternative

theorem byte_is_true_2_body :
  body_run 14 true byte_is byte_is_ensures_0 [47, 42, 42, 47, 32, 47] 3 47 = .returned true :=
  Pilot.byte_is_true_2_body

theorem byte_is_true_2_actual :
  predicate_run 3 true byte_is_ensures_0 [47, 42, 42, 47, 32, 47] 3 47 true = .returned true :=
  Pilot.byte_is_true_2_actual

theorem byte_is_true_2_alternative :
  predicate_run 3 true byte_is_ensures_0 [47, 42, 42, 47, 32, 47] 3 47 true = .returned true :=
  Pilot.byte_is_true_2_alternative

theorem byte_is_true_3_body :
  body_run 14 true byte_is byte_is_ensures_0 [47, 42, 42, 47, 32, 47] 6 47 = .returned false :=
  Pilot.byte_is_true_3_body

theorem byte_is_true_3_actual :
  predicate_run 3 true byte_is_ensures_0 [47, 42, 42, 47, 32, 47] 6 47 false = .returned true :=
  Pilot.byte_is_true_3_actual

theorem byte_is_true_3_alternative :
  predicate_run 3 true byte_is_ensures_0 [47, 42, 42, 47, 32, 47] 6 47 true = .returned false :=
  Pilot.byte_is_true_3_alternative

theorem byte_is_true_4_body :
  body_run 14 true byte_is byte_is_ensures_0 [47, 42, 42, 47, 32, 47] 6 42 = .returned false :=
  Pilot.byte_is_true_4_body

theorem byte_is_true_4_actual :
  predicate_run 3 true byte_is_ensures_0 [47, 42, 42, 47, 32, 47] 6 42 false = .returned true :=
  Pilot.byte_is_true_4_actual

theorem byte_is_true_4_alternative :
  predicate_run 3 true byte_is_ensures_0 [47, 42, 42, 47, 32, 47] 6 42 true = .returned false :=
  Pilot.byte_is_true_4_alternative

theorem byte_is_true_entries :
  (wellFormed [47, 42, 42, 47, 32, 47] 1 47) ∧
  (wellFormed [47, 42, 42, 47, 32, 47] 1 42) ∧
  (wellFormed [47, 42, 42, 47, 32, 47] 3 47) ∧
  (wellFormed [47, 42, 42, 47, 32, 47] 6 47) ∧
  (wellFormed [47, 42, 42, 47, 32, 47] 6 42) :=
  by
  simp [wellFormed, bytesAtWf, bytesAtRequires, bytes64, usize64, usizeMax, limit] <;> decide

theorem bytes_at_false_0_body :
  bytes_at_run 77 true bytes_at bytes_at_ensures_0 same_bytes [114, 35, 34, 97, 34, 35] 3 [34, 35] = .returned false :=
  Pilot.bytes_at_false_0_body

theorem bytes_at_false_0_actual :
  bytes_at_predicate_run 47 true bytes_at_ensures_0 same_bytes [114, 35, 34, 97, 34, 35] 3 [34, 35] false = .returned true :=
  Pilot.bytes_at_false_0_actual

theorem bytes_at_false_0_alternative :
  bytes_at_predicate_run 47 true bytes_at_ensures_0 same_bytes [114, 35, 34, 97, 34, 35] 3 [34, 35] false = .returned true :=
  Pilot.bytes_at_false_0_alternative

theorem bytes_at_false_1_body :
  bytes_at_run 77 true bytes_at bytes_at_ensures_0 same_bytes [114, 35, 34, 97, 34, 35] 4 [34, 35] = .returned true :=
  Pilot.bytes_at_false_1_body

theorem bytes_at_false_1_actual :
  bytes_at_predicate_run 47 true bytes_at_ensures_0 same_bytes [114, 35, 34, 97, 34, 35] 4 [34, 35] true = .returned true :=
  Pilot.bytes_at_false_1_actual

theorem bytes_at_false_1_alternative :
  bytes_at_predicate_run 47 true bytes_at_ensures_0 same_bytes [114, 35, 34, 97, 34, 35] 4 [34, 35] false = .returned false :=
  Pilot.bytes_at_false_1_alternative

theorem bytes_at_false_entries :
  (bytesAtWf [114, 35, 34, 97, 34, 35] 3 [34, 35] ∧ bytesAtRequires 3 [34, 35]) ∧
  (bytesAtWf [114, 35, 34, 97, 34, 35] 4 [34, 35] ∧ bytesAtRequires 4 [34, 35]) :=
  by
  simp [wellFormed, bytesAtWf, bytesAtRequires, bytes64, usize64, usizeMax, limit] <;> decide

theorem bytes_at_true_0_body :
  bytes_at_run 77 true bytes_at bytes_at_ensures_0 same_bytes [114, 35, 34, 97, 34, 35] 3 [34, 35] = .returned false :=
  Pilot.bytes_at_true_0_body

theorem bytes_at_true_0_actual :
  bytes_at_predicate_run 47 true bytes_at_ensures_0 same_bytes [114, 35, 34, 97, 34, 35] 3 [34, 35] false = .returned true :=
  Pilot.bytes_at_true_0_actual

theorem bytes_at_true_0_alternative :
  bytes_at_predicate_run 47 true bytes_at_ensures_0 same_bytes [114, 35, 34, 97, 34, 35] 3 [34, 35] true = .returned false :=
  Pilot.bytes_at_true_0_alternative

theorem bytes_at_true_1_body :
  bytes_at_run 77 true bytes_at bytes_at_ensures_0 same_bytes [114, 35, 34, 97, 34, 35] 4 [34, 35] = .returned true :=
  Pilot.bytes_at_true_1_body

theorem bytes_at_true_1_actual :
  bytes_at_predicate_run 47 true bytes_at_ensures_0 same_bytes [114, 35, 34, 97, 34, 35] 4 [34, 35] true = .returned true :=
  Pilot.bytes_at_true_1_actual

theorem bytes_at_true_1_alternative :
  bytes_at_predicate_run 47 true bytes_at_ensures_0 same_bytes [114, 35, 34, 97, 34, 35] 4 [34, 35] true = .returned true :=
  Pilot.bytes_at_true_1_alternative

theorem bytes_at_true_entries :
  (bytesAtWf [114, 35, 34, 97, 34, 35] 3 [34, 35] ∧ bytesAtRequires 3 [34, 35]) ∧
  (bytesAtWf [114, 35, 34, 97, 34, 35] 4 [34, 35] ∧ bytesAtRequires 4 [34, 35]) :=
  by
  simp [wellFormed, bytesAtWf, bytesAtRequires, bytes64, usize64, usizeMax, limit] <;> decide

theorem bytes_at_prefix_false_0_body :
  bytes_at_run 77 true bytes_at bytes_at_ensures_0 same_bytes [114, 35, 34, 34, 97, 34, 35] 3 [34, 35] = .returned false :=
  Pilot.bytes_at_prefix_false_0_body

theorem bytes_at_prefix_false_0_actual :
  bytes_at_predicate_run 47 true bytes_at_ensures_0 same_bytes [114, 35, 34, 34, 97, 34, 35] 3 [34, 35] false = .returned true :=
  Pilot.bytes_at_prefix_false_0_actual

theorem bytes_at_prefix_false_0_alternative :
  bytes_at_predicate_run 47 true bytes_at_ensures_0 same_bytes [114, 35, 34, 34, 97, 34, 35] 3 [34, 35] false = .returned true :=
  Pilot.bytes_at_prefix_false_0_alternative

theorem bytes_at_prefix_false_1_body :
  bytes_at_run 77 true bytes_at bytes_at_ensures_0 same_bytes [114, 35, 34, 34, 97, 34, 35] 4 [34, 35] = .returned false :=
  Pilot.bytes_at_prefix_false_1_body

theorem bytes_at_prefix_false_1_actual :
  bytes_at_predicate_run 47 true bytes_at_ensures_0 same_bytes [114, 35, 34, 34, 97, 34, 35] 4 [34, 35] false = .returned true :=
  Pilot.bytes_at_prefix_false_1_actual

theorem bytes_at_prefix_false_1_alternative :
  bytes_at_predicate_run 47 true bytes_at_ensures_0 same_bytes [114, 35, 34, 34, 97, 34, 35] 4 [34, 35] false = .returned true :=
  Pilot.bytes_at_prefix_false_1_alternative

theorem bytes_at_prefix_false_2_body :
  bytes_at_run 77 true bytes_at bytes_at_ensures_0 same_bytes [114, 35, 34, 34, 97, 34, 35] 5 [34, 35] = .returned true :=
  Pilot.bytes_at_prefix_false_2_body

theorem bytes_at_prefix_false_2_actual :
  bytes_at_predicate_run 47 true bytes_at_ensures_0 same_bytes [114, 35, 34, 34, 97, 34, 35] 5 [34, 35] true = .returned true :=
  Pilot.bytes_at_prefix_false_2_actual

theorem bytes_at_prefix_false_2_alternative :
  bytes_at_predicate_run 47 true bytes_at_ensures_0 same_bytes [114, 35, 34, 34, 97, 34, 35] 5 [34, 35] false = .returned false :=
  Pilot.bytes_at_prefix_false_2_alternative

theorem bytes_at_prefix_false_entries :
  (bytesAtWf [114, 35, 34, 34, 97, 34, 35] 3 [34, 35] ∧ bytesAtRequires 3 [34, 35]) ∧
  (bytesAtWf [114, 35, 34, 34, 97, 34, 35] 4 [34, 35] ∧ bytesAtRequires 4 [34, 35]) ∧
  (bytesAtWf [114, 35, 34, 34, 97, 34, 35] 5 [34, 35] ∧ bytesAtRequires 5 [34, 35]) :=
  by
  simp [wellFormed, bytesAtWf, bytesAtRequires, bytes64, usize64, usizeMax, limit] <;> decide

theorem bytes_at_prefix_true_0_body :
  bytes_at_run 77 true bytes_at bytes_at_ensures_0 same_bytes [114, 35, 34, 34, 97, 34, 35] 3 [34, 35] = .returned false :=
  Pilot.bytes_at_prefix_true_0_body

theorem bytes_at_prefix_true_0_actual :
  bytes_at_predicate_run 47 true bytes_at_ensures_0 same_bytes [114, 35, 34, 34, 97, 34, 35] 3 [34, 35] false = .returned true :=
  Pilot.bytes_at_prefix_true_0_actual

theorem bytes_at_prefix_true_0_alternative :
  bytes_at_predicate_run 47 true bytes_at_ensures_0 same_bytes [114, 35, 34, 34, 97, 34, 35] 3 [34, 35] true = .returned false :=
  Pilot.bytes_at_prefix_true_0_alternative

theorem bytes_at_prefix_true_1_body :
  bytes_at_run 77 true bytes_at bytes_at_ensures_0 same_bytes [114, 35, 34, 34, 97, 34, 35] 4 [34, 35] = .returned false :=
  Pilot.bytes_at_prefix_true_1_body

theorem bytes_at_prefix_true_1_actual :
  bytes_at_predicate_run 47 true bytes_at_ensures_0 same_bytes [114, 35, 34, 34, 97, 34, 35] 4 [34, 35] false = .returned true :=
  Pilot.bytes_at_prefix_true_1_actual

theorem bytes_at_prefix_true_1_alternative :
  bytes_at_predicate_run 47 true bytes_at_ensures_0 same_bytes [114, 35, 34, 34, 97, 34, 35] 4 [34, 35] true = .returned false :=
  Pilot.bytes_at_prefix_true_1_alternative

theorem bytes_at_prefix_true_2_body :
  bytes_at_run 77 true bytes_at bytes_at_ensures_0 same_bytes [114, 35, 34, 34, 97, 34, 35] 5 [34, 35] = .returned true :=
  Pilot.bytes_at_prefix_true_2_body

theorem bytes_at_prefix_true_2_actual :
  bytes_at_predicate_run 47 true bytes_at_ensures_0 same_bytes [114, 35, 34, 34, 97, 34, 35] 5 [34, 35] true = .returned true :=
  Pilot.bytes_at_prefix_true_2_actual

theorem bytes_at_prefix_true_2_alternative :
  bytes_at_predicate_run 47 true bytes_at_ensures_0 same_bytes [114, 35, 34, 34, 97, 34, 35] 5 [34, 35] true = .returned true :=
  Pilot.bytes_at_prefix_true_2_alternative

theorem bytes_at_prefix_true_entries :
  (bytesAtWf [114, 35, 34, 34, 97, 34, 35] 3 [34, 35] ∧ bytesAtRequires 3 [34, 35]) ∧
  (bytesAtWf [114, 35, 34, 34, 97, 34, 35] 4 [34, 35] ∧ bytesAtRequires 4 [34, 35]) ∧
  (bytesAtWf [114, 35, 34, 34, 97, 34, 35] 5 [34, 35] ∧ bytesAtRequires 5 [34, 35]) :=
  by
  simp [wellFormed, bytesAtWf, bytesAtRequires, bytes64, usize64, usizeMax, limit] <;> decide

end Pilot.Historical
