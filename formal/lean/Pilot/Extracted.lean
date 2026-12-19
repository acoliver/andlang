-- Generated from the Rocq extraction by formal/lean/transfer.
import Std

namespace Machine
set_option linter.unusedVariables false
set_option maxRecDepth 8192
set_option maxHeartbeats 2000000

set_option autoImplicit false
def r_negb (x_r_b0 : Bool) : Bool :=
  (match x_r_b0 with | true => false | false => true)
def r_option_map {A1 : Type} {A2 : Type} (x_r_f10 : (A1 → A2)) (x_r_o : (Option A1)) : (Option A2) :=
  (match x_r_o with | (Option.some x_r_a0) => (Option.some (x_r_f10 x_r_a0)) | Option.none => Option.none)
def r_fst {A1 : Type} {A2 : Type} (x_r_p3 : (Prod A1 A2)) : A1 :=
  (match x_r_p3 with | (Prod.mk x_r_x15 _) => x_r_x15)
def r_snd {A1 : Type} {A2 : Type} (x_r_p3 : (Prod A1 A2)) : A2 :=
  (match x_r_p3 with | (Prod.mk _ x_r_y8) => x_r_y8)
def r_length {A1 : Type} (x_r_l : (List A1)) : Nat :=
  (match x_r_l with | List.nil => 0 | (List.cons _ x_r_l') => (Nat.add (r_length x_r_l') 1))
def r_app {A1 : Type} (x_r_l : (List A1)) (x_r_m2 : (List A1)) : (List A1) :=
  (match x_r_l with | List.nil => x_r_m2 | (List.cons x_r_a0 x_r_l1) => (List.cons x_r_a0 (r_app x_r_l1 x_r_m2)))
inductive r_comparison  : Type where
  | r_Eq : r_comparison
  | r_Lt : r_comparison
  | r_Gt : r_comparison
def r_compOpp (x_r_r1 : r_comparison) : r_comparison :=
  (match x_r_r1 with | r_comparison.r_Eq => r_comparison.r_Eq | r_comparison.r_Lt => r_comparison.r_Gt | r_comparison.r_Gt => r_comparison.r_Lt)
inductive r_sumbool  : Type where
  | r_Left : r_sumbool
  | r_Right : r_sumbool
def r_add (x_r_n0 : Nat) (x_r_m2 : Nat) : Nat :=
  (match x_r_n0 with | Nat.zero => x_r_m2 | (Nat.succ x_r_p3) => (Nat.add (r_add x_r_p3 x_r_m2) 1))
def r_mul (x_r_n0 : Nat) (x_r_m2 : Nat) : Nat :=
  (match x_r_n0 with | Nat.zero => 0 | (Nat.succ x_r_p3) => (r_add x_r_m2 (r_mul x_r_p3 x_r_m2)))
def r_sub (x_r_n0 : Nat) (x_r_m2 : Nat) : Nat :=
  (match x_r_n0 with | Nat.zero => x_r_n0 | (Nat.succ x_r_k0) => (match x_r_m2 with | Nat.zero => x_r_n0 | (Nat.succ x_r_l) => (r_sub x_r_k0 x_r_l)))
def r_eqb (x_r_b1 : Bool) (x_r_b2 : Bool) : Bool :=
  (match x_r_b1 with | true => x_r_b2 | false => (match x_r_b2 with | true => false | false => true))
def r_eqb0 (x_r_n0 : Nat) (x_r_m2 : Nat) : Bool :=
  (match x_r_n0 with | Nat.zero => (match x_r_m2 with | Nat.zero => true | (Nat.succ _) => false) | (Nat.succ x_r_n') => (match x_r_m2 with | Nat.zero => false | (Nat.succ x_r_m') => (r_eqb0 x_r_n' x_r_m')))
def r_leb (x_r_n0 : Nat) (x_r_m2 : Nat) : Bool :=
  (match x_r_n0 with | Nat.zero => true | (Nat.succ x_r_n') => (match x_r_m2 with | Nat.zero => false | (Nat.succ x_r_m') => (r_leb x_r_n' x_r_m')))
def r_ltb (x_r_n0 : Nat) (x_r_m2 : Nat) : Bool :=
  (r_leb (Nat.add x_r_n0 1) x_r_m2)
def r_eq_dec (x_r_n0 : Nat) (x_r_m2 : Nat) : r_sumbool :=
  (match x_r_n0 with | Nat.zero => (match x_r_m2 with | Nat.zero => r_sumbool.r_Left | (Nat.succ _) => r_sumbool.r_Right) | (Nat.succ x_r_n1) => (match x_r_m2 with | Nat.zero => r_sumbool.r_Right | (Nat.succ x_r_n2) => (r_eq_dec x_r_n1 x_r_n2)))
def r_map {A1 : Type} {A2 : Type} (x_r_f10 : (A1 → A2)) (x_r_l : (List A1)) : (List A2) :=
  (match x_r_l with | List.nil => List.nil | (List.cons x_r_a0 x_r_l0) => (List.cons (x_r_f10 x_r_a0) (r_map x_r_f10 x_r_l0)))
def r_seq (x_r_start6 : Nat) (x_r_len0 : Nat) : (List Nat) :=
  (match x_r_len0 with | Nat.zero => List.nil | (Nat.succ x_r_len1) => (List.cons x_r_start6 (r_seq (Nat.add x_r_start6 1) x_r_len1)))
def r_firstn {A1 : Type} (x_r_n0 : Nat) (x_r_l : (List A1)) : (List A1) :=
  (match x_r_n0 with | Nat.zero => List.nil | (Nat.succ x_r_n1) => (match x_r_l with | List.nil => List.nil | (List.cons x_r_a0 x_r_l0) => (List.cons x_r_a0 (r_firstn x_r_n1 x_r_l0))))
def r_skipn {A1 : Type} (x_r_n0 : Nat) (x_r_l : (List A1)) : (List A1) :=
  (match x_r_n0 with | Nat.zero => x_r_l | (Nat.succ x_r_n1) => (match x_r_l with | List.nil => List.nil | (List.cons _ x_r_l0) => (r_skipn x_r_n1 x_r_l0)))
def r_in_dec {A1 : Type} (x_r_h : (A1 → (A1 → r_sumbool))) (x_r_a0 : A1) (x_r_l : (List A1)) : r_sumbool :=
  (match x_r_l with | List.nil => r_sumbool.r_Right | (List.cons x_r_a1 x_r_l0) => (let x_r_s0 := (x_r_h x_r_a1 x_r_a0); (match x_r_s0 with | r_sumbool.r_Left => r_sumbool.r_Left | r_sumbool.r_Right => (r_in_dec x_r_h x_r_a0 x_r_l0))))
def r_nth_error {A1 : Type} (x_r_l : (List A1)) (x_r_n0 : Nat) : (Option A1) :=
  (match x_r_n0 with | Nat.zero => (match x_r_l with | List.nil => Option.none | (List.cons x_r_x15 _) => (Option.some x_r_x15)) | (Nat.succ x_r_n1) => (match x_r_l with | List.nil => Option.none | (List.cons _ x_r_l') => (r_nth_error x_r_l' x_r_n1)))
def r_rev {A1 : Type} (x_r_l : (List A1)) : (List A1) :=
  (match x_r_l with | List.nil => List.nil | (List.cons x_r_x15 x_r_l') => (r_app (r_rev x_r_l') (List.cons x_r_x15 List.nil)))
def r_concat {A1 : Type} (x_r_l : (List (List A1))) : (List A1) :=
  (match x_r_l with | List.nil => List.nil | (List.cons x_r_x15 x_r_l0) => (r_app x_r_x15 (r_concat x_r_l0)))
def r_list_eq_dec {A1 : Type} (x_r_eq_dec0 : (A1 → (A1 → r_sumbool))) (x_r_l : (List A1)) (x_r_l' : (List A1)) : r_sumbool :=
  (match x_r_l with | List.nil => (match x_r_l' with | List.nil => r_sumbool.r_Left | (List.cons _ _) => r_sumbool.r_Right) | (List.cons x_r_a0 x_r_l0) => (match x_r_l' with | List.nil => r_sumbool.r_Right | (List.cons x_r_a1 x_r_l1) => (match (x_r_eq_dec0 x_r_a0 x_r_a1) with | r_sumbool.r_Left => (r_list_eq_dec x_r_eq_dec0 x_r_l0 x_r_l1) | r_sumbool.r_Right => r_sumbool.r_Right)))
def r_flat_map {A1 : Type} {A2 : Type} (x_r_f10 : (A1 → (List A2))) (x_r_l : (List A1)) : (List A2) :=
  (match x_r_l with | List.nil => List.nil | (List.cons x_r_x15 x_r_l0) => (r_app (x_r_f10 x_r_x15) (r_flat_map x_r_f10 x_r_l0)))
def r_fold_left {A1 : Type} {A2 : Type} (x_r_f10 : (A1 → (A2 → A1))) (x_r_l : (List A2)) (x_r_a0 : A1) : A1 :=
  (match x_r_l with | List.nil => x_r_a0 | (List.cons x_r_b0 x_r_l0) => (r_fold_left x_r_f10 x_r_l0 (x_r_f10 x_r_a0 x_r_b0)))
def r_existsb {A1 : Type} (x_r_f10 : (A1 → Bool)) (x_r_l : (List A1)) : Bool :=
  (match x_r_l with | List.nil => false | (List.cons x_r_a0 x_r_l0) => (match (x_r_f10 x_r_a0) with | true => true | false => (r_existsb x_r_f10 x_r_l0)))
def r_forallb {A1 : Type} (x_r_f10 : (A1 → Bool)) (x_r_l : (List A1)) : Bool :=
  (match x_r_l with | List.nil => true | (List.cons x_r_a0 x_r_l0) => (match (x_r_f10 x_r_a0) with | true => (r_forallb x_r_f10 x_r_l0) | false => false))
def r_filter {A1 : Type} (x_r_f10 : (A1 → Bool)) (x_r_l : (List A1)) : (List A1) :=
  (match x_r_l with | List.nil => List.nil | (List.cons x_r_x15 x_r_l0) => (match (x_r_f10 x_r_x15) with | true => (List.cons x_r_x15 (r_filter x_r_f10 x_r_l0)) | false => (r_filter x_r_f10 x_r_l0)))
def r_find {A1 : Type} (x_r_f10 : (A1 → Bool)) (x_r_l : (List A1)) : (Option A1) :=
  (match x_r_l with | List.nil => Option.none | (List.cons x_r_x15 x_r_tl) => (match (x_r_f10 x_r_x15) with | true => (Option.some x_r_x15) | false => (r_find x_r_f10 x_r_tl)))
def r_combine {A1 : Type} {A2 : Type} (x_r_l : (List A1)) (x_r_l' : (List A2)) : (List (Prod A1 A2)) :=
  (match x_r_l with | List.nil => List.nil | (List.cons x_r_x15 x_r_tl) => (match x_r_l' with | List.nil => List.nil | (List.cons x_r_y8 x_r_tl') => (List.cons (Prod.mk x_r_x15 x_r_y8) (r_combine x_r_tl x_r_tl'))))
inductive r_positive  : Type where
  | r_XI : r_positive → r_positive
  | r_XO : r_positive → r_positive
  | r_XH : r_positive
inductive r_n  : Type where
  | r_N0 : r_n
  | r_Npos : r_positive → r_n
inductive r_z  : Type where
  | r_Z0 : r_z
  | r_Zpos : r_positive → r_z
  | r_Zneg : r_positive → r_z
def r_succ (x_r_x15 : r_positive) : r_positive :=
  (match x_r_x15 with | (r_positive.r_XI x_r_p3) => (r_positive.r_XO (r_succ x_r_p3)) | (r_positive.r_XO x_r_p3) => (r_positive.r_XI x_r_p3) | r_positive.r_XH => (r_positive.r_XO r_positive.r_XH))
def r_compare_cont (x_r_r1 : r_comparison) (x_r_x15 : r_positive) (x_r_y8 : r_positive) : r_comparison :=
  (match x_r_x15 with | (r_positive.r_XI x_r_p3) => (match x_r_y8 with | (r_positive.r_XI x_r_q) => (r_compare_cont x_r_r1 x_r_p3 x_r_q) | (r_positive.r_XO x_r_q) => (r_compare_cont r_comparison.r_Gt x_r_p3 x_r_q) | r_positive.r_XH => r_comparison.r_Gt) | (r_positive.r_XO x_r_p3) => (match x_r_y8 with | (r_positive.r_XI x_r_q) => (r_compare_cont r_comparison.r_Lt x_r_p3 x_r_q) | (r_positive.r_XO x_r_q) => (r_compare_cont x_r_r1 x_r_p3 x_r_q) | r_positive.r_XH => r_comparison.r_Gt) | r_positive.r_XH => (match x_r_y8 with | r_positive.r_XH => x_r_r1 | _ => r_comparison.r_Lt))
def r_compare : (r_positive → (r_positive → r_comparison)) :=
  (r_compare_cont r_comparison.r_Eq)
def r_eqb1 (x_r_p3 : r_positive) (x_r_q : r_positive) : Bool :=
  (match x_r_p3 with | (r_positive.r_XI x_r_p4) => (match x_r_q with | (r_positive.r_XI x_r_q0) => (r_eqb1 x_r_p4 x_r_q0) | _ => false) | (r_positive.r_XO x_r_p4) => (match x_r_q with | (r_positive.r_XO x_r_q0) => (r_eqb1 x_r_p4 x_r_q0) | _ => false) | r_positive.r_XH => (match x_r_q with | r_positive.r_XH => true | _ => false))
def r_iter_op {A1 : Type} (x_r_op1 : (A1 → (A1 → A1))) (x_r_p3 : r_positive) (x_r_a0 : A1) : A1 :=
  (match x_r_p3 with | (r_positive.r_XI x_r_p4) => (x_r_op1 x_r_a0 (r_iter_op x_r_op1 x_r_p4 (x_r_op1 x_r_a0 x_r_a0))) | (r_positive.r_XO x_r_p4) => (r_iter_op x_r_op1 x_r_p4 (x_r_op1 x_r_a0 x_r_a0)) | r_positive.r_XH => x_r_a0)
def r_to_nat (x_r_x15 : r_positive) : Nat :=
  (r_iter_op r_add x_r_x15 1)
def r_of_succ_nat (x_r_n0 : Nat) : r_positive :=
  (match x_r_n0 with | Nat.zero => r_positive.r_XH | (Nat.succ x_r_x15) => (r_succ (r_of_succ_nat x_r_x15)))
def r_compare0 (x_r_n0 : r_n) (x_r_m2 : r_n) : r_comparison :=
  (match x_r_n0 with | r_n.r_N0 => (match x_r_m2 with | r_n.r_N0 => r_comparison.r_Eq | (r_n.r_Npos _) => r_comparison.r_Lt) | (r_n.r_Npos x_r_n') => (match x_r_m2 with | r_n.r_N0 => r_comparison.r_Gt | (r_n.r_Npos x_r_m') => (r_compare x_r_n' x_r_m')))
def r_ltb0 (x_r_x15 : r_n) (x_r_y8 : r_n) : Bool :=
  (match (r_compare0 x_r_x15 x_r_y8) with | r_comparison.r_Lt => true | _ => false)
def r_to_nat0 (x_r_a0 : r_n) : Nat :=
  (match x_r_a0 with | r_n.r_N0 => 0 | (r_n.r_Npos x_r_p3) => (r_to_nat x_r_p3))
def r_of_nat (x_r_n0 : Nat) : r_n :=
  (match x_r_n0 with | Nat.zero => r_n.r_N0 | (Nat.succ x_r_n') => (r_n.r_Npos (r_of_succ_nat x_r_n')))
def r_compare1 (x_r_x15 : r_z) (x_r_y8 : r_z) : r_comparison :=
  (match x_r_x15 with | r_z.r_Z0 => (match x_r_y8 with | r_z.r_Z0 => r_comparison.r_Eq | (r_z.r_Zpos _) => r_comparison.r_Lt | (r_z.r_Zneg _) => r_comparison.r_Gt) | (r_z.r_Zpos x_r_x') => (match x_r_y8 with | (r_z.r_Zpos x_r_y') => (r_compare x_r_x' x_r_y') | _ => r_comparison.r_Gt) | (r_z.r_Zneg x_r_x') => (match x_r_y8 with | (r_z.r_Zneg x_r_y') => (r_compOpp (r_compare x_r_x' x_r_y')) | _ => r_comparison.r_Lt))
def r_leb0 (x_r_x15 : r_z) (x_r_y8 : r_z) : Bool :=
  (match (r_compare1 x_r_x15 x_r_y8) with | r_comparison.r_Gt => false | _ => true)
def r_ltb1 (x_r_x15 : r_z) (x_r_y8 : r_z) : Bool :=
  (match (r_compare1 x_r_x15 x_r_y8) with | r_comparison.r_Lt => true | _ => false)
def r_eqb2 (x_r_x15 : r_z) (x_r_y8 : r_z) : Bool :=
  (match x_r_x15 with | r_z.r_Z0 => (match x_r_y8 with | r_z.r_Z0 => true | _ => false) | (r_z.r_Zpos x_r_p3) => (match x_r_y8 with | (r_z.r_Zpos x_r_q) => (r_eqb1 x_r_p3 x_r_q) | _ => false) | (r_z.r_Zneg x_r_p3) => (match x_r_y8 with | (r_z.r_Zneg x_r_q) => (r_eqb1 x_r_p3 x_r_q) | _ => false))
def r_to_N (x_r_z4 : r_z) : r_n :=
  (match x_r_z4 with | (r_z.r_Zpos x_r_p3) => (r_n.r_Npos x_r_p3) | _ => r_n.r_N0)
inductive r_tree  (x_r_F : Type → Type) : Type where
  | r_Int : (x_r_F r_z) → (r_tree x_r_F)
  | r_Unit : (x_r_F Unit) → (r_tree x_r_F)
  | r_Record : (r_tree x_r_F) → (r_tree x_r_F) → (r_tree x_r_F)
abbrev r_carrier  (x_r_A : Type) := x_r_A
abbrev r_erased  (x_r_x : Type) := Unit
abbrev r_bit  (x_r_x : Type) := Bool
abbrev r_value  := (r_tree r_carrier)
abbrev r_ty  := (r_tree r_erased)
abbrev r_facts  := (List (r_tree r_bit))
abbrev r_store  := (List (r_tree Option))
def r_int_ty : r_ty :=
  (r_tree.r_Int Unit.unit)
def r_int_val (x_r_z4 : r_z) : r_value :=
  (r_tree.r_Int x_r_z4)
def r_unit_val : r_value :=
  (r_tree.r_Unit Unit.unit)
inductive r_field  : Type where
  | r_Fst : r_field
  | r_Snd : r_field
  deriving DecidableEq
abbrev r_path  := (List r_field)
abbrev r_place  := (Prod Nat r_path)
def r_path_overlap (x_r_p3 : r_path) (x_r_q : r_path) : Bool :=
  (match x_r_p3 with | List.nil => true | (List.cons x_r_f10 x_r_p') => (match x_r_f10 with | r_field.r_Fst => (match x_r_q with | List.nil => true | (List.cons x_r_f11 x_r_q') => (match x_r_f11 with | r_field.r_Fst => (r_path_overlap x_r_p' x_r_q') | r_field.r_Snd => false)) | r_field.r_Snd => (match x_r_q with | List.nil => true | (List.cons x_r_f11 x_r_q') => (match x_r_f11 with | r_field.r_Fst => false | r_field.r_Snd => (r_path_overlap x_r_p' x_r_q')))))
def r_overlaps (x_r_p3 : r_place) (x_r_q : r_place) : Bool :=
  (match (r_eqb0 (r_fst x_r_p3) (r_fst x_r_q)) with | true => (r_path_overlap (r_snd x_r_p3) (r_snd x_r_q)) | false => false)
inductive r_mode  : Type where
  | r_Shared : r_mode
  | r_Exclusive : r_mode
abbrev r_loans  := (List (Prod r_mode r_place))
inductive r_access  : Type where
  | r_Owner : r_place → r_access
  | r_Via : Nat → r_path → r_access
inductive r_intent  : Type where
  | r_Read : r_intent
  | r_Change : r_intent
def r_clear_of (x_r_i : r_intent) (x_r_p3 : r_place) (x_r_l : r_loans) : Bool :=
  (r_forallb (fun x_r_pat => (match x_r_pat with | (Prod.mk x_r_m2 x_r_q) => (match x_r_i with | r_intent.r_Read => (match x_r_m2 with | r_mode.r_Shared => true | r_mode.r_Exclusive => (r_negb (r_overlaps x_r_p3 x_r_q))) | r_intent.r_Change => (r_negb (r_overlaps x_r_p3 x_r_q))))) x_r_l)
def r_select_loan (x_r_n0 : Nat) (x_r_l : r_loans) : (Option (Prod (Prod r_mode r_place) r_loans)) :=
  (match x_r_n0 with | Nat.zero => (match x_r_l with | List.nil => Option.none | (List.cons x_r_l0 x_r_rest) => (Option.some (Prod.mk x_r_l0 x_r_rest))) | (Nat.succ x_r_n') => (match x_r_l with | List.nil => Option.none | (List.cons x_r_l0 x_r_rest) => (match (r_select_loan x_r_n' x_r_rest) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_picked x_r_others) => (Option.some (Prod.mk x_r_picked (List.cons x_r_l0 x_r_others)))) | Option.none => Option.none)))
def r_may_use (x_r_i : r_intent) (x_r_m2 : r_mode) : Bool :=
  (match x_r_i with | r_intent.r_Read => true | r_intent.r_Change => (match x_r_m2 with | r_mode.r_Shared => false | r_mode.r_Exclusive => true))
def r_resolve (x_r_l : r_loans) (x_r_i : r_intent) (x_r_a0 : r_access) : (Option (Prod r_place (Option r_place))) :=
  (match x_r_a0 with | (r_access.r_Owner x_r_p3) => (match (r_clear_of x_r_i x_r_p3 x_r_l) with | true => (Option.some (Prod.mk x_r_p3 Option.none)) | false => Option.none) | (r_access.r_Via x_r_n0 x_r_fs) => (match (r_select_loan x_r_n0 x_r_l) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_p4 x_r_others) => (match x_r_p4 with | (Prod.mk x_r_m2 x_r_p5) => (match x_r_p5 with | (Prod.mk x_r_x15 x_r_base0) => (let x_r_p6 := (Prod.mk x_r_x15 (r_app x_r_base0 x_r_fs)); (match (match (r_may_use x_r_i x_r_m2) with | true => (r_clear_of x_r_i x_r_p6 x_r_others) | false => false) with | true => (Option.some (Prod.mk x_r_p6 (Option.some (Prod.mk x_r_x15 x_r_base0)))) | false => Option.none))))) | Option.none => Option.none))
def r_borrow_intent (x_r_m2 : r_mode) : r_intent :=
  (match x_r_m2 with | r_mode.r_Shared => r_intent.r_Read | r_mode.r_Exclusive => r_intent.r_Change)
inductive r_expr  : Type where
  | r_Lit : r_value → r_expr
  | r_CopyInt : r_access → r_expr
  | r_Move : r_place → r_expr
  | r_ViewAsValue : r_place → r_expr
inductive r_stmt  : Type where
  | r_Skip : r_stmt
  | r_Eval : r_expr → r_stmt
  | r_Assign : r_access → r_expr → r_stmt
  | r_Seq : r_stmt → r_stmt → r_stmt
  | r_If : r_expr → r_stmt → r_stmt → r_stmt
  | r_While : r_expr → r_stmt → r_stmt
  | r_Borrow : r_mode → r_place → r_stmt → r_stmt
def r_tree_map {F G : Type → Type} (f : (A : Type) → F A → G A) (t : r_tree F) : r_tree G :=
  match t with
  | .r_Int x => .r_Int (f r_z x)
  | .r_Unit x => .r_Unit (f Unit x)
  | .r_Record a b => .r_Record (r_tree_map f a) (r_tree_map f b)
def r_shape {A1 : Type → Type} : ((r_tree A1) → r_ty) :=
  (r_tree_map (fun _ _ => Unit.unit))
def r_mark (x_r_b0 : Bool) : (r_ty → (r_tree r_bit)) :=
  (r_tree_map (fun _ _ => x_r_b0))
def r_empty_cells : (r_ty → (r_tree Option)) :=
  (r_tree_map (fun _ _ => Option.none))
def r_occupied : (r_value → (r_tree Option)) :=
  (r_tree_map (fun _ x_r_x15 => (Option.some x_r_x15)))
def r_shape_eqb (x_r_a0 : r_ty) (x_r_b0 : r_ty) : Bool :=
  (match x_r_a0 with | (r_tree.r_Int _) => (match x_r_b0 with | (r_tree.r_Int _) => true | _ => false) | (r_tree.r_Unit _) => (match x_r_b0 with | (r_tree.r_Unit _) => true | _ => false) | (r_tree.r_Record x_r_l x_r_r1) => (match x_r_b0 with | (r_tree.r_Record x_r_l' x_r_r') => (match (r_shape_eqb x_r_l x_r_l') with | true => (r_shape_eqb x_r_r1 x_r_r') | false => false) | _ => false))
def r_get_fields {A1 : Type → Type} (x_r_t : (r_tree A1)) (x_r_p3 : r_path) : (Option (r_tree A1)) :=
  (match x_r_p3 with | List.nil => (Option.some x_r_t) | (List.cons x_r_f10 x_r_p') => (match x_r_f10 with | r_field.r_Fst => (match x_r_t with | (r_tree.r_Record x_r_l _) => (r_get_fields x_r_l x_r_p') | _ => Option.none) | r_field.r_Snd => (match x_r_t with | (r_tree.r_Record _ x_r_r1) => (r_get_fields x_r_r1 x_r_p') | _ => Option.none)))
def r_set_fields {A1 : Type → Type} (x_r_p3 : r_path) (x_r_t : (r_tree A1)) (x_r_new : (r_tree A1)) : (Option (r_tree A1)) :=
  (match x_r_p3 with | List.nil => (Option.some x_r_new) | (List.cons x_r_f10 x_r_p') => (match x_r_f10 with | r_field.r_Fst => (match x_r_t with | (r_tree.r_Record x_r_l x_r_r1) => (r_option_map (fun x_r_l' => (r_tree.r_Record x_r_l' x_r_r1)) (r_set_fields x_r_p' x_r_l x_r_new)) | _ => Option.none) | r_field.r_Snd => (match x_r_t with | (r_tree.r_Record x_r_l x_r_r1) => (r_option_map (fun x_r_x15 => (r_tree.r_Record x_r_l x_r_x15)) (r_set_fields x_r_p' x_r_r1 x_r_new)) | _ => Option.none)))
def r_replace_local {A1 : Type} (x_r_n0 : Nat) (x_r_xs1 : (List A1)) (x_r_new : A1) : (Option (List A1)) :=
  (match x_r_n0 with | Nat.zero => (match x_r_xs1 with | List.nil => Option.none | (List.cons _ x_r_rest) => (Option.some (List.cons x_r_new x_r_rest))) | (Nat.succ x_r_n') => (match x_r_xs1 with | List.nil => Option.none | (List.cons x_r_x15 x_r_rest) => (r_option_map (fun x_r_x16 => (List.cons x_r_x15 x_r_x16)) (r_replace_local x_r_n' x_r_rest x_r_new))))
def r_get {A1 : Type → Type} (x_r_mem : (List (r_tree A1))) (x_r_p3 : r_place) : (Option (r_tree A1)) :=
  (match (r_nth_error x_r_mem (r_fst x_r_p3)) with | (Option.some x_r_t) => (r_get_fields x_r_t (r_snd x_r_p3)) | Option.none => Option.none)
def r_put {A1 : Type → Type} (x_r_mem : (List (r_tree A1))) (x_r_p3 : r_place) (x_r_new : (r_tree A1)) : (Option (List (r_tree A1))) :=
  (match (r_nth_error x_r_mem (r_fst x_r_p3)) with | (Option.some x_r_t) => (match (r_set_fields (r_snd x_r_p3) x_r_t x_r_new) with | (Option.some x_r_t') => (r_replace_local (r_fst x_r_p3) x_r_mem x_r_t') | Option.none => Option.none) | Option.none => Option.none)
def r_load_tree (x_r_t : (r_tree Option)) : (Option r_value) :=
  (match x_r_t with | (r_tree.r_Int x_r_x15) => (r_option_map (fun x_r_x16 => (r_tree.r_Int x_r_x16)) x_r_x15) | (r_tree.r_Unit x_r_x15) => (r_option_map (fun x_r_x16 => (r_tree.r_Unit x_r_x16)) x_r_x15) | (r_tree.r_Record x_r_l x_r_r1) => (match (r_load_tree x_r_l) with | (Option.some x_r_vl) => (match (r_load_tree x_r_r1) with | (Option.some x_r_vr) => (Option.some (r_tree.r_Record x_r_vl x_r_vr)) | Option.none => Option.none) | Option.none => Option.none))
def r_load (x_r_m2 : r_store) (x_r_p3 : r_place) : (Option r_value) :=
  (match (r_get x_r_m2 x_r_p3) with | (Option.some x_r_t) => (r_load_tree x_r_t) | Option.none => Option.none)
def r_anchor_live (x_r_m2 : r_store) (x_r_base0 : (Option r_place)) : Bool :=
  (match x_r_base0 with | (Option.some x_r_p3) => (match (r_load x_r_m2 x_r_p3) with | (Option.some _) => true | Option.none => false) | Option.none => true)
def r_eval (x_r_m2 : r_store) (x_r_l : r_loans) (x_r_e : r_expr) : (Option (Prod r_value r_store)) :=
  (match x_r_e with | (r_expr.r_Lit x_r_v2) => (Option.some (Prod.mk x_r_v2 x_r_m2)) | (r_expr.r_CopyInt x_r_a0) => (match (r_resolve x_r_l r_intent.r_Read x_r_a0) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_p4 x_r_base0) => (match (r_anchor_live x_r_m2 x_r_base0) with | true => (match (r_load x_r_m2 x_r_p4) with | (Option.some x_r_v2) => (match x_r_v2 with | (r_tree.r_Int x_r_z4) => (Option.some (Prod.mk (r_int_val x_r_z4) x_r_m2)) | _ => Option.none) | Option.none => Option.none) | false => Option.none)) | Option.none => Option.none) | (r_expr.r_Move x_r_p3) => (match (r_clear_of r_intent.r_Change x_r_p3 x_r_l) with | true => (match (r_load x_r_m2 x_r_p3) with | (Option.some x_r_v2) => (r_option_map (fun x_r_n0 => (Prod.mk x_r_v2 x_r_n0)) (r_put x_r_m2 x_r_p3 (r_empty_cells (r_shape x_r_v2)))) | Option.none => Option.none) | false => Option.none) | (r_expr.r_ViewAsValue _) => Option.none)
def r_write (x_r_m2 : r_store) (x_r_l : r_loans) (x_r_a0 : r_access) (x_r_v2 : r_value) : (Option r_store) :=
  (match (r_resolve x_r_l r_intent.r_Change x_r_a0) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_p4 x_r_base0) => (match (r_anchor_live x_r_m2 x_r_base0) with | true => (match (r_get x_r_m2 x_r_p4) with | (Option.some x_r_t) => (match (r_shape_eqb (r_shape x_r_t) (r_shape x_r_v2)) with | true => (r_put x_r_m2 x_r_p4 (r_occupied x_r_v2)) | false => Option.none) | Option.none => Option.none) | false => Option.none)) | Option.none => Option.none)
inductive r_frame  : Type where
  | r_Next : r_stmt → r_frame
  | r_EndLoan : r_frame
inductive r_config  : Type where
  | r_Run : r_store → r_loans → r_stmt → (List r_frame) → r_config
inductive r_outcome  : Type where
  | r_More : r_config → r_outcome
  | r_Done : r_store → r_outcome
  | r_Wrong : r_outcome
def r_start (x_r_m2 : r_store) (x_r_s0 : r_stmt) : r_config :=
  (r_config.r_Run x_r_m2 List.nil x_r_s0 List.nil)
def r_resume (x_r_m2 : r_store) (x_r_l : r_loans) (x_r_k0 : (List r_frame)) : r_outcome :=
  (match x_r_k0 with | List.nil => (match x_r_l with | List.nil => (r_outcome.r_Done x_r_m2) | (List.cons _ _) => r_outcome.r_Wrong) | (List.cons x_r_f10 x_r_k') => (match x_r_f10 with | (r_frame.r_Next x_r_s0) => (r_outcome.r_More (r_config.r_Run x_r_m2 x_r_l x_r_s0 x_r_k')) | r_frame.r_EndLoan => (match x_r_l with | List.nil => r_outcome.r_Wrong | (List.cons _ x_r_l') => (r_outcome.r_More (r_config.r_Run x_r_m2 x_r_l' r_stmt.r_Skip x_r_k')))))
def r_choose (x_r_m2 : r_store) (x_r_l : r_loans) (x_r_test1 : r_expr) (x_r_yes : (r_store → r_outcome)) (x_r_no : (r_store → r_outcome)) : r_outcome :=
  (match (r_eval x_r_m2 x_r_l x_r_test1) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_v2 x_r_n0) => (match x_r_v2 with | (r_tree.r_Int x_r_z4) => (match (r_eqb2 x_r_z4 r_z.r_Z0) with | true => (x_r_no x_r_n0) | false => (x_r_yes x_r_n0)) | _ => r_outcome.r_Wrong)) | Option.none => r_outcome.r_Wrong)
def r_advance (x_r_c1 : r_config) : r_outcome :=
  (match x_r_c1 with | (r_config.r_Run x_r_m2 x_r_l x_r_s0 x_r_k0) => (match x_r_s0 with | r_stmt.r_Skip => (r_resume x_r_m2 x_r_l x_r_k0) | (r_stmt.r_Eval x_r_e) => (match (r_eval x_r_m2 x_r_l x_r_e) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk _ x_r_n0) => (r_outcome.r_More (r_config.r_Run x_r_n0 x_r_l r_stmt.r_Skip x_r_k0))) | Option.none => r_outcome.r_Wrong) | (r_stmt.r_Assign x_r_a0 x_r_e) => (match (r_eval x_r_m2 x_r_l x_r_e) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_v2 x_r_n0) => (match (r_write x_r_n0 x_r_l x_r_a0 x_r_v2) with | (Option.some x_r_n') => (r_outcome.r_More (r_config.r_Run x_r_n' x_r_l r_stmt.r_Skip x_r_k0)) | Option.none => r_outcome.r_Wrong)) | Option.none => r_outcome.r_Wrong) | (r_stmt.r_Seq x_r_s1 x_r_s2) => (r_outcome.r_More (r_config.r_Run x_r_m2 x_r_l x_r_s1 (List.cons (r_frame.r_Next x_r_s2) x_r_k0))) | (r_stmt.r_If x_r_test1 x_r_yes x_r_no) => (r_choose x_r_m2 x_r_l x_r_test1 (fun x_r_n0 => (r_outcome.r_More (r_config.r_Run x_r_n0 x_r_l x_r_yes x_r_k0))) (fun x_r_n0 => (r_outcome.r_More (r_config.r_Run x_r_n0 x_r_l x_r_no x_r_k0)))) | (r_stmt.r_While x_r_test1 x_r_body6) => (r_choose x_r_m2 x_r_l x_r_test1 (fun x_r_n0 => (r_outcome.r_More (r_config.r_Run x_r_n0 x_r_l x_r_body6 (List.cons (r_frame.r_Next (r_stmt.r_While x_r_test1 x_r_body6)) x_r_k0)))) (fun x_r_n0 => (r_outcome.r_More (r_config.r_Run x_r_n0 x_r_l r_stmt.r_Skip x_r_k0)))) | (r_stmt.r_Borrow x_r_m3 x_r_p3 x_r_body6) => (match (r_clear_of (r_borrow_intent x_r_m3) x_r_p3 x_r_l) with | true => (match (r_load x_r_m2 x_r_p3) with | (Option.some _) => (r_outcome.r_More (r_config.r_Run x_r_m2 (List.cons (Prod.mk x_r_m3 x_r_p3) x_r_l) x_r_body6 (List.cons r_frame.r_EndLoan x_r_k0))) | Option.none => r_outcome.r_Wrong) | false => r_outcome.r_Wrong)))
def r_s : r_place :=
  (Prod.mk 0 List.nil)
def r_head_field : r_place :=
  (Prod.mk 0 (List.cons r_field.r_Fst List.nil))
def r_buffer (x_r_x15 : r_z) (x_r_y8 : r_z) : r_value :=
  (r_tree.r_Record (r_int_val x_r_x15) (r_int_val x_r_y8))
def r_clear_s : r_stmt :=
  (r_stmt.r_Assign (r_access.r_Owner r_s) (r_expr.r_Lit (r_buffer r_z.r_Z0 r_z.r_Z0)))
def r_view_read : r_expr :=
  (r_expr.r_CopyInt (r_access.r_Via 0 (List.cons r_field.r_Fst List.nil)))
def r_entry_store : r_store :=
  (List.cons (r_occupied (r_buffer (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XI r_positive.r_XH))) (r_z.r_Zpos (r_positive.r_XO (r_positive.r_XO (r_positive.r_XO r_positive.r_XH)))))) (List.cons (r_tree.r_Int Option.none) List.nil))
inductive r_passing  : Type where
  | r_ByBorrow : r_passing
  | r_ByMut : r_passing
  | r_ByTake : r_passing
abbrev r_formals  := (List (Prod r_passing r_ty))
def r_loan_mode (x_r_p3 : r_passing) : (Option r_mode) :=
  (match x_r_p3 with | r_passing.r_ByBorrow => (Option.some r_mode.r_Shared) | r_passing.r_ByMut => (Option.some r_mode.r_Exclusive) | r_passing.r_ByTake => Option.none)
inductive r_origins  : Type where
  | r_Default : Bool → r_origins
  | r_Named : (List Nat) → r_origins
def r_borrowed_indices (x_r_ps1 : r_formals) (x_r_i : Nat) : (List Nat) :=
  (match x_r_ps1 with | List.nil => List.nil | (List.cons x_r_p3 x_r_rest) => (match x_r_p3 with | (Prod.mk x_r_p4 _) => (match x_r_p4 with | r_passing.r_ByTake => (r_borrowed_indices x_r_rest (Nat.add x_r_i 1)) | _ => (List.cons x_r_i (r_borrowed_indices x_r_rest (Nat.add x_r_i 1))))))
def r_origin_indices (x_r_ps1 : r_formals) (x_r_o : r_origins) : (List Nat) :=
  (match x_r_o with | (r_origins.r_Default x_r_has_self) => (match x_r_has_self with | true => (List.cons 0 List.nil) | false => (r_borrowed_indices x_r_ps1 0)) | (r_origins.r_Named x_r_ns) => x_r_ns)
inductive r_result  : Type where
  | r_Owned : r_ty → r_result
  | r_View : r_mode → r_ty → r_origins → r_result
  | r_Scoped : r_ty → r_origins → r_result
def r_handed (x_r_ps1 : r_formals) (x_r_r1 : r_result) (x_r_n0 : Nat) : (Option (Prod (Prod r_mode r_ty) r_origins)) :=
  (match x_r_r1 with | (r_result.r_Owned _) => Option.none | (r_result.r_View x_r_m2 x_r_t x_r_o) => (Option.some (Prod.mk (Prod.mk x_r_m2 x_r_t) x_r_o)) | (r_result.r_Scoped _ x_r_o) => (match (r_nth_error x_r_ps1 x_r_n0) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk _ x_r_u) => (Option.some (Prod.mk (Prod.mk r_mode.r_Shared x_r_u) x_r_o))) | Option.none => Option.none))
inductive r_argument  : Type where
  | r_Lend : r_access → r_argument
  | r_TakeMove : r_place → r_argument
  | r_TakeLiteral : r_value → r_argument
inductive r_expression  : Type where
  | r_Atom : r_expr → r_expression
  | r_Call : Nat → (List r_argument) → r_expression
inductive r_statement  : Type where
  | r_Skip1 : r_statement
  | r_Eval1 : r_expression → r_statement
  | r_Assign1 : r_access → r_expression → r_statement
  | r_Seq1 : r_statement → r_statement → r_statement
  | r_If1 : r_expression → r_statement → r_statement → r_statement
  | r_While1 : r_expression → r_statement → r_statement
  | r_Borrow1 : r_mode → r_access → r_statement → r_statement
  | r_RefCall : Nat → (List r_argument) → r_statement → r_statement
inductive r_tail  : Type where
  | r_ReturnOwned : r_expression → r_tail
  | r_ReturnView : r_access → r_tail
  | r_ReturnIf : r_expression → r_tail → r_tail → r_tail
inductive r_definition  : Type where
  | r_Def : r_formals → r_result → (List r_ty) → r_statement → r_tail → r_definition
abbrev r_table  := (List r_definition)
inductive r_program  : Type where
  | r_Program : r_table → r_statement → r_program
inductive r_grant  : Type where
  | r_Grant : r_mode → r_place → (List Nat) → r_loans → r_grant
inductive r_scope  : Type where
  | r_Scope : (List r_grant) → (List (Option Nat)) → r_scope
inductive r_layout  : Type where
  | r_Layout : Nat → (List r_passing) → r_layout
def r_empty_scope : r_scope :=
  (r_scope.r_Scope List.nil List.nil)
def r_main_layout : r_layout :=
  (r_layout.r_Layout 0 List.nil)
def r_local (x_r_i : r_layout) (x_r_p3 : r_place) : r_place :=
  (Prod.mk (r_add (match x_r_i with | (r_layout.r_Layout x_r_bottom _) => x_r_bottom) (r_fst x_r_p3)) (r_snd x_r_p3))
def r_local_usable (x_r_i : r_layout) (x_r_i0 : r_intent) (x_r_p3 : r_place) : Bool :=
  (match (r_nth_error (match x_r_i with | (r_layout.r_Layout _ x_r_modes) => x_r_modes) (r_fst x_r_p3)) with | (Option.some x_r_p4) => (match x_r_p4 with | r_passing.r_ByTake => (match x_r_i0 with | r_intent.r_Read => true | r_intent.r_Change => false) | _ => false) | Option.none => true)
def r_subplace (x_r_p3 : r_place) (x_r_fs : r_path) : r_place :=
  (Prod.mk (r_fst x_r_p3) (r_app (r_snd x_r_p3) x_r_fs))
def r_exclusions (x_r_l : (List r_grant)) (x_r_skip : (List Nat)) (x_r_n0 : Nat) : r_loans :=
  (match x_r_l with | List.nil => List.nil | (List.cons x_r_g6 x_r_rest) => (r_app (match (r_existsb (r_eqb0 x_r_n0) x_r_skip) with | true => List.nil | false => (match x_r_g6 with | (r_grant.r_Grant _ _ _ x_r_footprint) => x_r_footprint)) (r_exclusions x_r_rest x_r_skip (Nat.add x_r_n0 1))))
def r_permit (x_r_c1 : r_scope) (x_r_i : r_intent) (x_r_p3 : r_place) (x_r_via2 : (List Nat)) : Bool :=
  (r_clear_of x_r_i x_r_p3 (r_exclusions (match x_r_c1 with | (r_scope.r_Scope x_r_active _) => x_r_active) x_r_via2 0))
def r_lookup_grant (x_r_c1 : r_scope) (x_r_n0 : Nat) : (Option (Prod Nat r_grant)) :=
  (match (r_nth_error (match x_r_c1 with | (r_scope.r_Scope _ x_r_names0) => x_r_names0) x_r_n0) with | (Option.some x_r_o) => (match x_r_o with | (Option.some x_r_k0) => (r_option_map (fun x_r_x15 => (Prod.mk x_r_k0 x_r_x15)) (r_nth_error (match x_r_c1 with | (r_scope.r_Scope x_r_active _) => x_r_active) x_r_k0)) | Option.none => Option.none) | Option.none => Option.none)
def r_authorize (x_r_i : r_layout) (x_r_c1 : r_scope) (x_r_i0 : r_intent) (x_r_a0 : r_access) : (Option (Prod r_place (List Nat))) :=
  (match x_r_a0 with | (r_access.r_Owner x_r_p3) => (match (match (r_local_usable x_r_i x_r_i0 x_r_p3) with | true => (r_permit x_r_c1 x_r_i0 (r_local x_r_i x_r_p3) List.nil) | false => false) with | true => (Option.some (Prod.mk (r_local x_r_i x_r_p3) List.nil)) | false => Option.none) | (r_access.r_Via x_r_n0 x_r_fs) => (match (r_lookup_grant x_r_c1 x_r_n0) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_k0 x_r_g6) => (let x_r_p4 := (r_subplace (match x_r_g6 with | (r_grant.r_Grant _ x_r_target2 _ _) => x_r_target2) x_r_fs); (let x_r_via2 := (List.cons x_r_k0 (match x_r_g6 with | (r_grant.r_Grant _ _ x_r_ancestors _) => x_r_ancestors)); (match (match (r_may_use x_r_i0 (match x_r_g6 with | (r_grant.r_Grant x_r_grant_mode _ _ _) => x_r_grant_mode)) with | true => (r_permit x_r_c1 x_r_i0 x_r_p4 x_r_via2) | false => false) with | true => (Option.some (Prod.mk x_r_p4 x_r_via2)) | false => Option.none)))) | Option.none => Option.none))
def r_owner_move_ok (x_r_i : r_layout) (x_r_c1 : r_scope) (x_r_p3 : r_place) : Bool :=
  (match (r_local_usable x_r_i r_intent.r_Read x_r_p3) with | true => (r_permit x_r_c1 r_intent.r_Change (r_local x_r_i x_r_p3) List.nil) | false => false)
def r_lend_grant (x_r_m2 : r_mode) (x_r_p3 : r_place) (x_r_via2 : (List Nat)) : r_grant :=
  (r_grant.r_Grant x_r_m2 x_r_p3 x_r_via2 (List.cons (Prod.mk x_r_m2 x_r_p3) List.nil))
def r_extend (x_r_c1 : r_scope) (x_r_g6 : r_grant) : r_scope :=
  (r_scope.r_Scope (r_app (match x_r_c1 with | (r_scope.r_Scope x_r_active _) => x_r_active) (List.cons x_r_g6 List.nil)) (List.cons (Option.some (r_length (match x_r_c1 with | (r_scope.r_Scope x_r_active _) => x_r_active))) (match x_r_c1 with | (r_scope.r_Scope _ x_r_names0) => x_r_names0)))
def r_install (x_r_base0 : Nat) (x_r_gs1 : (List (Option r_grant))) : (Prod (List r_grant) (List (Option Nat))) :=
  (match x_r_gs1 with | List.nil => (Prod.mk List.nil List.nil) | (List.cons x_r_o x_r_rest) => (match x_r_o with | (Option.some x_r_g6) => (match (r_install (Nat.add x_r_base0 1) x_r_rest) with | (Prod.mk x_r_l x_r_b0) => (Prod.mk (List.cons x_r_g6 x_r_l) (List.cons (Option.some x_r_base0) x_r_b0))) | Option.none => (match (r_install x_r_base0 x_r_rest) with | (Prod.mk x_r_l x_r_b0) => (Prod.mk x_r_l (List.cons Option.none x_r_b0)))))
def r_callee_scope (x_r_c1 : r_scope) (x_r_gs1 : (List (Option r_grant))) : r_scope :=
  (match (r_install (r_length (match x_r_c1 with | (r_scope.r_Scope x_r_active _) => x_r_active)) x_r_gs1) with | (Prod.mk x_r_l x_r_b0) => (r_scope.r_Scope (r_app (match x_r_c1 with | (r_scope.r_Scope x_r_active _) => x_r_active) x_r_l) x_r_b0))
def r_callee_layout (x_r_base0 : Nat) (x_r_d2 : r_definition) : r_layout :=
  (r_layout.r_Layout x_r_base0 (r_map r_fst (match x_r_d2 with | (r_definition.r_Def x_r_parameters _ _ _ _) => x_r_parameters)))
def r_origin_locks (x_r_gs1 : (List (Option r_grant))) (x_r_m2 : r_mode) (x_r_ns : (List Nat)) : (Option r_loans) :=
  (match x_r_ns with | List.nil => (Option.some List.nil) | (List.cons x_r_n0 x_r_rest) => (match (r_nth_error x_r_gs1 x_r_n0) with | (Option.some x_r_o) => (match x_r_o with | (Option.some x_r_g6) => (match (r_origin_locks x_r_gs1 x_r_m2 x_r_rest) with | (Option.some x_r_l) => (Option.some (List.cons (Prod.mk x_r_m2 (match x_r_g6 with | (r_grant.r_Grant _ x_r_target2 _ _) => x_r_target2)) x_r_l)) | Option.none => Option.none) | Option.none => Option.none) | Option.none => Option.none))
def r_return_scope (x_r_c1 : r_scope) (x_r_gs1 : (List (Option r_grant))) (x_r_ps1 : r_formals) (x_r_m2 : r_mode) (x_r_o : r_origins) (x_r_n0 : Nat) (x_r_fs : r_path) : (Option r_scope) :=
  (let x_r_ns := (r_origin_indices x_r_ps1 x_r_o); (match (r_nth_error x_r_gs1 x_r_n0) with | (Option.some x_r_o0) => (match x_r_o0 with | (Option.some x_r_g6) => (match (r_origin_locks x_r_gs1 x_r_m2 x_r_ns) with | (Option.some x_r_l) => (match (match (r_existsb (r_eqb0 x_r_n0) x_r_ns) with | true => (r_may_use (r_borrow_intent x_r_m2) (match x_r_g6 with | (r_grant.r_Grant x_r_grant_mode _ _ _) => x_r_grant_mode)) | false => false) with | true => (Option.some (r_extend x_r_c1 (r_grant.r_Grant x_r_m2 (r_subplace (match x_r_g6 with | (r_grant.r_Grant _ x_r_target2 _ _) => x_r_target2) x_r_fs) (match x_r_g6 with | (r_grant.r_Grant _ _ x_r_ancestors _) => x_r_ancestors) x_r_l))) | false => Option.none) | Option.none => Option.none) | Option.none => Option.none) | Option.none => Option.none))
def r_return_live (x_r_m2 : r_store) (x_r_gs1 : (List (Option r_grant))) (x_r_n0 : Nat) (x_r_fs : r_path) (x_r_t : r_ty) : Bool :=
  (match (r_nth_error x_r_gs1 x_r_n0) with | (Option.some x_r_y8) => (match x_r_y8 with | (Option.some x_r_g6) => (match (r_load x_r_m2 (r_subplace (match x_r_g6 with | (r_grant.r_Grant _ x_r_target2 _ _) => x_r_target2) x_r_fs)) with | (Option.some x_r_v2) => (r_shape_eqb (r_shape x_r_v2) x_r_t) | Option.none => false) | Option.none => false) | Option.none => false)
def r_atom_eval (x_r_i : r_layout) (x_r_c1 : r_scope) (x_r_m2 : r_store) (x_r_e : r_expr) : (Option (Prod r_value r_store)) :=
  (match x_r_e with | (r_expr.r_Lit x_r_v2) => (Option.some (Prod.mk x_r_v2 x_r_m2)) | (r_expr.r_CopyInt x_r_a0) => (match (r_authorize x_r_i x_r_c1 r_intent.r_Read x_r_a0) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_p4 _) => (r_eval x_r_m2 List.nil (r_expr.r_CopyInt (r_access.r_Owner x_r_p4)))) | Option.none => Option.none) | (r_expr.r_Move x_r_p3) => (match (r_owner_move_ok x_r_i x_r_c1 x_r_p3) with | true => (r_eval x_r_m2 List.nil (r_expr.r_Move (r_local x_r_i x_r_p3))) | false => Option.none) | (r_expr.r_ViewAsValue _) => Option.none)
def r_assign_value (x_r_i : r_layout) (x_r_c1 : r_scope) (x_r_m2 : r_store) (x_r_a0 : r_access) (x_r_v2 : r_value) : (Option r_store) :=
  (match (r_authorize x_r_i x_r_c1 r_intent.r_Change x_r_a0) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_p4 _) => (r_write x_r_m2 List.nil (r_access.r_Owner x_r_p4) x_r_v2)) | Option.none => Option.none)
def r_next_argument (x_r_i : r_layout) (x_r_c1 : r_scope) (x_r_m2 : r_store) (x_r_seen : r_loans) (x_r_param : (Prod r_passing r_ty)) (x_r_a0 : r_argument) : (Option (Prod (Prod (Prod r_store (r_tree Option)) (Option r_grant)) r_loans)) :=
  (match x_r_param with | (Prod.mk x_r_p3 x_r_t) => (match x_r_p3 with | r_passing.r_ByTake => (match x_r_a0 with | (r_argument.r_Lend x_r_a1) => (match (r_loan_mode x_r_p3) with | (Option.some x_r_m3) => (match (r_authorize x_r_i x_r_c1 (r_borrow_intent x_r_m3) x_r_a1) with | (Option.some x_r_p4) => (match x_r_p4 with | (Prod.mk x_r_q x_r_via2) => (match (r_clear_of (r_borrow_intent x_r_m3) x_r_q x_r_seen) with | true => (match (r_load x_r_m2 x_r_q) with | (Option.some x_r_v2) => (match (r_shape_eqb (r_shape x_r_v2) x_r_t) with | true => (Option.some (Prod.mk (Prod.mk (Prod.mk x_r_m2 (r_empty_cells x_r_t)) (Option.some (r_lend_grant x_r_m3 x_r_q x_r_via2))) (List.cons (Prod.mk x_r_m3 x_r_q) x_r_seen))) | false => Option.none) | Option.none => Option.none) | false => Option.none)) | Option.none => Option.none) | Option.none => Option.none) | (r_argument.r_TakeMove x_r_q) => (match (r_clear_of r_intent.r_Change (r_local x_r_i x_r_q) x_r_seen) with | true => (match (r_atom_eval x_r_i x_r_c1 x_r_m2 (r_expr.r_Move x_r_q)) with | (Option.some x_r_p4) => (match x_r_p4 with | (Prod.mk x_r_v2 x_r_n0) => (match (r_shape_eqb (r_shape x_r_v2) x_r_t) with | true => (Option.some (Prod.mk (Prod.mk (Prod.mk x_r_n0 (r_occupied x_r_v2)) Option.none) (List.cons (Prod.mk r_mode.r_Exclusive (r_local x_r_i x_r_q)) x_r_seen))) | false => Option.none)) | Option.none => Option.none) | false => Option.none) | (r_argument.r_TakeLiteral x_r_v2) => (match (r_shape_eqb (r_shape x_r_v2) x_r_t) with | true => (Option.some (Prod.mk (Prod.mk (Prod.mk x_r_m2 (r_occupied x_r_v2)) Option.none) x_r_seen)) | false => Option.none)) | _ => (match x_r_a0 with | (r_argument.r_Lend x_r_a1) => (match (r_loan_mode x_r_p3) with | (Option.some x_r_m3) => (match (r_authorize x_r_i x_r_c1 (r_borrow_intent x_r_m3) x_r_a1) with | (Option.some x_r_p4) => (match x_r_p4 with | (Prod.mk x_r_q x_r_via2) => (match (r_clear_of (r_borrow_intent x_r_m3) x_r_q x_r_seen) with | true => (match (r_load x_r_m2 x_r_q) with | (Option.some x_r_v2) => (match (r_shape_eqb (r_shape x_r_v2) x_r_t) with | true => (Option.some (Prod.mk (Prod.mk (Prod.mk x_r_m2 (r_empty_cells x_r_t)) (Option.some (r_lend_grant x_r_m3 x_r_q x_r_via2))) (List.cons (Prod.mk x_r_m3 x_r_q) x_r_seen))) | false => Option.none) | Option.none => Option.none) | false => Option.none)) | Option.none => Option.none) | Option.none => Option.none) | _ => Option.none)))
def r_prepare (x_r_i : r_layout) (x_r_c1 : r_scope) (x_r_m2 : r_store) (x_r_seen : r_loans) (x_r_ps1 : (List (Prod r_passing r_ty))) (x_r_args3 : (List r_argument)) : (Option (Prod (Prod r_store r_store) (List (Option r_grant)))) :=
  (match x_r_ps1 with | List.nil => (match x_r_args3 with | List.nil => (Option.some (Prod.mk (Prod.mk x_r_m2 List.nil) List.nil)) | (List.cons _ _) => Option.none) | (List.cons x_r_p3 x_r_ps') => (match x_r_args3 with | List.nil => Option.none | (List.cons x_r_a0 x_r_as') => (match (r_next_argument x_r_i x_r_c1 x_r_m2 x_r_seen x_r_p3 x_r_a0) with | (Option.some x_r_p4) => (match x_r_p4 with | (Prod.mk x_r_p5 x_r_seen') => (match x_r_p5 with | (Prod.mk x_r_p6 x_r_g6) => (match x_r_p6 with | (Prod.mk x_r_n0 x_r_c2) => (match (r_prepare x_r_i x_r_c1 x_r_n0 x_r_seen' x_r_ps' x_r_as') with | (Option.some x_r_p7) => (match x_r_p7 with | (Prod.mk x_r_p8 x_r_gs1) => (match x_r_p8 with | (Prod.mk x_r_k0 x_r_cs) => (Option.some (Prod.mk (Prod.mk x_r_k0 (List.cons x_r_c2 x_r_cs)) (List.cons x_r_g6 x_r_gs1))))) | Option.none => Option.none)))) | Option.none => Option.none)))
inductive r_kont  : Type where
  | r_Stop : r_kont
  | r_Next0 : r_statement → r_kont → r_kont
  | r_EndScope : r_scope → r_kont → r_kont
  | r_EndBody : r_tail → r_kont
inductive r_consumer  : Type where
  | r_Discard : r_kont → r_consumer
  | r_ToPlace : r_access → r_kont → r_consumer
  | r_Choose : r_statement → r_statement → r_kont → r_consumer
  | r_Repeat : r_expression → r_statement → r_kont → r_consumer
  | r_ToCaller : r_consumer
  | r_ChooseReturn : r_tail → r_tail → r_consumer
inductive r_control  : Type where
  | r_Run0 : r_statement → r_kont → r_control
  | r_Compute : r_expression → r_consumer → r_control
  | r_Deliver : r_value → r_consumer → r_control
  | r_Finish : r_tail → r_control
inductive r_destination  : Type where
  | r_ValueDest : r_consumer → r_destination
  | r_ViewDest : r_definition → (List (Option r_grant)) → r_statement → r_kont → r_destination
inductive r_frame0  : Type where
  | r_Frame : r_layout → r_scope → r_destination → r_frame0
inductive r_config0  : Type where
  | r_Running : r_table → r_store → r_layout → r_scope → r_control → (List r_frame0) → r_config0
inductive r_outcome0  : Type where
  | r_More0 : r_config0 → r_outcome0
  | r_Done0 : r_store → r_outcome0
  | r_Wrong0 : r_outcome0
def r_start0 (x_r_p3 : r_program) (x_r_m2 : r_store) : r_config0 :=
  (r_config0.r_Running (match x_r_p3 with | (r_program.r_Program x_r_functions _) => x_r_functions) x_r_m2 r_main_layout r_empty_scope (r_control.r_Run0 (match x_r_p3 with | (r_program.r_Program _ x_r_main0) => x_r_main0) r_kont.r_Stop) List.nil)
def r_enter (x_r_t : (List r_definition)) (x_r_m2 : r_store) (x_r_i : r_layout) (x_r_c1 : r_scope) (x_r_f10 : Nat) (x_r_args3 : (List r_argument)) (x_r_dst : (r_definition → ((List (Option r_grant)) → (Option r_destination)))) (x_r_k0 : (List r_frame0)) : r_outcome0 :=
  (match (r_nth_error x_r_t x_r_f10) with | (Option.some x_r_d2) => (match (r_prepare x_r_i x_r_c1 x_r_m2 List.nil (match x_r_d2 with | (r_definition.r_Def x_r_parameters _ _ _ _) => x_r_parameters) x_r_args3) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_p4 x_r_gs1) => (match x_r_p4 with | (Prod.mk x_r_n0 x_r_slots2) => (match (x_r_dst x_r_d2 x_r_gs1) with | (Option.some x_r_dst') => (r_outcome0.r_More0 (r_config0.r_Running x_r_t (r_app x_r_n0 (r_app x_r_slots2 (r_map r_empty_cells (match x_r_d2 with | (r_definition.r_Def _ _ x_r_locals _ _) => x_r_locals)))) (r_callee_layout (r_length x_r_n0) x_r_d2) (r_callee_scope x_r_c1 x_r_gs1) (r_control.r_Run0 (match x_r_d2 with | (r_definition.r_Def _ _ _ x_r_body6 _) => x_r_body6) (r_kont.r_EndBody (match x_r_d2 with | (r_definition.r_Def _ _ _ _ x_r_final0) => x_r_final0))) (List.cons (r_frame0.r_Frame x_r_i x_r_c1 x_r_dst') x_r_k0))) | Option.none => r_outcome0.r_Wrong0))) | Option.none => r_outcome0.r_Wrong0) | Option.none => r_outcome0.r_Wrong0)
def r_do_owned_call (x_r_u : r_consumer) (x_r_d2 : r_definition) (_ : (List (Option r_grant))) : (Option r_destination) :=
  (match (match x_r_d2 with | (r_definition.r_Def _ x_r_returns _ _ _) => x_r_returns) with | (r_result.r_Owned _) => (Option.some (r_destination.r_ValueDest x_r_u)) | _ => Option.none)
def r_do_view_call (x_r_s0 : r_statement) (x_r_k0 : r_kont) (x_r_d2 : r_definition) (x_r_gs1 : (List (Option r_grant))) : (Option r_destination) :=
  (match (match x_r_d2 with | (r_definition.r_Def _ x_r_returns _ _ _) => x_r_returns) with | (r_result.r_View _ _ _) => (Option.some (r_destination.r_ViewDest x_r_d2 x_r_gs1 x_r_s0 x_r_k0)) | _ => Option.none)
def r_advance0 (x_r_cfg : r_config0) : r_outcome0 :=
  (match x_r_cfg with | (r_config0.r_Running x_r_t x_r_m2 x_r_j x_r_c1 x_r_c2 x_r_stack0) => (let x_r_go := (fun x_r_n0 x_r_d2 x_r_code0 => (r_outcome0.r_More0 (r_config0.r_Running x_r_t x_r_n0 x_r_j x_r_d2 x_r_code0 x_r_stack0))); (match x_r_c2 with | (r_control.r_Run0 x_r_s0 x_r_k0) => (match x_r_s0 with | r_statement.r_Skip1 => (match x_r_k0 with | r_kont.r_Stop => (match x_r_stack0 with | List.nil => (r_outcome0.r_Done0 x_r_m2) | (List.cons _ _) => r_outcome0.r_Wrong0) | (r_kont.r_Next0 x_r_s1 x_r_k') => (x_r_go x_r_m2 x_r_c1 (r_control.r_Run0 x_r_s1 x_r_k')) | (r_kont.r_EndScope x_r_outer2 x_r_k') => (x_r_go x_r_m2 x_r_outer2 (r_control.r_Run0 r_statement.r_Skip1 x_r_k')) | (r_kont.r_EndBody x_r_r1) => (x_r_go x_r_m2 x_r_c1 (r_control.r_Finish x_r_r1))) | (r_statement.r_Eval1 x_r_e) => (x_r_go x_r_m2 x_r_c1 (r_control.r_Compute x_r_e (r_consumer.r_Discard x_r_k0))) | (r_statement.r_Assign1 x_r_a0 x_r_e) => (x_r_go x_r_m2 x_r_c1 (r_control.r_Compute x_r_e (r_consumer.r_ToPlace x_r_a0 x_r_k0))) | (r_statement.r_Seq1 x_r_a0 x_r_b0) => (x_r_go x_r_m2 x_r_c1 (r_control.r_Run0 x_r_a0 (r_kont.r_Next0 x_r_b0 x_r_k0))) | (r_statement.r_If1 x_r_e x_r_y8 x_r_n0) => (x_r_go x_r_m2 x_r_c1 (r_control.r_Compute x_r_e (r_consumer.r_Choose x_r_y8 x_r_n0 x_r_k0))) | (r_statement.r_While1 x_r_e x_r_b0) => (x_r_go x_r_m2 x_r_c1 (r_control.r_Compute x_r_e (r_consumer.r_Repeat x_r_e x_r_b0 x_r_k0))) | (r_statement.r_Borrow1 x_r_m3 x_r_a0 x_r_s1) => (match (r_authorize x_r_j x_r_c1 (r_borrow_intent x_r_m3) x_r_a0) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_p4 x_r_via2) => (match (r_load x_r_m2 x_r_p4) with | (Option.some _) => (x_r_go x_r_m2 (r_extend x_r_c1 (r_lend_grant x_r_m3 x_r_p4 x_r_via2)) (r_control.r_Run0 x_r_s1 (r_kont.r_EndScope x_r_c1 x_r_k0))) | Option.none => r_outcome0.r_Wrong0)) | Option.none => r_outcome0.r_Wrong0) | (r_statement.r_RefCall x_r_f10 x_r_args3 x_r_s1) => (r_enter x_r_t x_r_m2 x_r_j x_r_c1 x_r_f10 x_r_args3 (r_do_view_call x_r_s1 x_r_k0) x_r_stack0)) | (r_control.r_Compute x_r_e0 x_r_u) => (match x_r_e0 with | (r_expression.r_Atom x_r_e) => (match (r_atom_eval x_r_j x_r_c1 x_r_m2 x_r_e) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_v2 x_r_n0) => (x_r_go x_r_n0 x_r_c1 (r_control.r_Deliver x_r_v2 x_r_u))) | Option.none => r_outcome0.r_Wrong0) | (r_expression.r_Call x_r_f10 x_r_args3) => (r_enter x_r_t x_r_m2 x_r_j x_r_c1 x_r_f10 x_r_args3 (r_do_owned_call x_r_u) x_r_stack0)) | (r_control.r_Deliver x_r_v2 x_r_u) => (match x_r_u with | (r_consumer.r_Discard x_r_k0) => (x_r_go x_r_m2 x_r_c1 (r_control.r_Run0 r_statement.r_Skip1 x_r_k0)) | (r_consumer.r_ToPlace x_r_a0 x_r_k0) => (match (r_assign_value x_r_j x_r_c1 x_r_m2 x_r_a0 x_r_v2) with | (Option.some x_r_n0) => (x_r_go x_r_n0 x_r_c1 (r_control.r_Run0 r_statement.r_Skip1 x_r_k0)) | Option.none => r_outcome0.r_Wrong0) | (r_consumer.r_Choose x_r_y8 x_r_n0 x_r_k0) => (match x_r_v2 with | (r_tree.r_Int x_r_z4) => (x_r_go x_r_m2 x_r_c1 (r_control.r_Run0 (match (r_eqb2 x_r_z4 r_z.r_Z0) with | true => x_r_n0 | false => x_r_y8) x_r_k0)) | _ => r_outcome0.r_Wrong0) | (r_consumer.r_Repeat x_r_e x_r_b0 x_r_k0) => (match x_r_v2 with | (r_tree.r_Int x_r_z4) => (match (r_eqb2 x_r_z4 r_z.r_Z0) with | true => (x_r_go x_r_m2 x_r_c1 (r_control.r_Run0 r_statement.r_Skip1 x_r_k0)) | false => (x_r_go x_r_m2 x_r_c1 (r_control.r_Run0 x_r_b0 (r_kont.r_Next0 (r_statement.r_While1 x_r_e x_r_b0) x_r_k0)))) | _ => r_outcome0.r_Wrong0) | r_consumer.r_ToCaller => (match x_r_stack0 with | List.nil => r_outcome0.r_Wrong0 | (List.cons x_r_f10 x_r_rest) => (match x_r_f10 with | (r_frame0.r_Frame x_r_parent x_r_d2 x_r_dest) => (match x_r_dest with | (r_destination.r_ValueDest x_r_u0) => (r_outcome0.r_More0 (r_config0.r_Running x_r_t (r_firstn (match x_r_j with | (r_layout.r_Layout x_r_bottom _) => x_r_bottom) x_r_m2) x_r_parent x_r_d2 (r_control.r_Deliver x_r_v2 x_r_u0) x_r_rest)) | (r_destination.r_ViewDest _ _ _ _) => r_outcome0.r_Wrong0))) | (r_consumer.r_ChooseReturn x_r_y8 x_r_n0) => (match x_r_v2 with | (r_tree.r_Int x_r_z4) => (x_r_go x_r_m2 x_r_c1 (r_control.r_Finish (match (r_eqb2 x_r_z4 r_z.r_Z0) with | true => x_r_n0 | false => x_r_y8))) | _ => r_outcome0.r_Wrong0)) | (r_control.r_Finish x_r_r1) => (match x_r_r1 with | (r_tail.r_ReturnOwned x_r_e) => (x_r_go x_r_m2 x_r_c1 (r_control.r_Compute x_r_e r_consumer.r_ToCaller)) | (r_tail.r_ReturnView x_r_a0) => (match x_r_a0 with | (r_access.r_Owner _) => r_outcome0.r_Wrong0 | (r_access.r_Via x_r_n0 x_r_fs) => (match x_r_stack0 with | List.nil => r_outcome0.r_Wrong0 | (List.cons x_r_f10 x_r_rest) => (match x_r_f10 with | (r_frame0.r_Frame x_r_parent x_r_d2 x_r_dest) => (match x_r_dest with | (r_destination.r_ValueDest _) => r_outcome0.r_Wrong0 | (r_destination.r_ViewDest x_r_d3 x_r_gs1 x_r_s0 x_r_k0) => (match (match x_r_d3 with | (r_definition.r_Def _ x_r_returns _ _ _) => x_r_returns) with | (r_result.r_View x_r_m3 x_r_t0 x_r_o) => (let x_r_n1 := (r_firstn (match x_r_j with | (r_layout.r_Layout x_r_bottom _) => x_r_bottom) x_r_m2); (match (r_return_live x_r_n1 x_r_gs1 x_r_n0 x_r_fs x_r_t0) with | true => (match (r_return_scope x_r_d2 x_r_gs1 (match x_r_d3 with | (r_definition.r_Def x_r_parameters _ _ _ _) => x_r_parameters) x_r_m3 x_r_o x_r_n0 x_r_fs) with | (Option.some x_r_d') => (r_outcome0.r_More0 (r_config0.r_Running x_r_t x_r_n1 x_r_parent x_r_d' (r_control.r_Run0 x_r_s0 (r_kont.r_EndScope x_r_d2 x_r_k0)) x_r_rest)) | Option.none => r_outcome0.r_Wrong0) | false => r_outcome0.r_Wrong0)) | _ => r_outcome0.r_Wrong0))))) | (r_tail.r_ReturnIf x_r_e x_r_y8 x_r_n0) => (x_r_go x_r_m2 x_r_c1 (r_control.r_Compute x_r_e (r_consumer.r_ChooseReturn x_r_y8 x_r_n0)))))))
def r_param_fact (x_r_pat : (Prod r_passing r_ty)) : (r_tree r_bit) :=
  (match x_r_pat with | (Prod.mk x_r_p3 x_r_t) => (r_mark (match x_r_p3 with | r_passing.r_ByTake => true | _ => false) x_r_t))
def r_table_place : r_place :=
  (Prod.mk 0 List.nil)
def r_key_place : r_place :=
  (Prod.mk 1 List.nil)
def r_pair_ty : r_ty :=
  (r_tree.r_Record r_int_ty r_int_ty)
def r_lookup_params : r_formals :=
  (List.cons (Prod.mk r_passing.r_ByBorrow r_pair_ty) (List.cons (Prod.mk r_passing.r_ByBorrow r_int_ty) List.nil))
def r_lookup_result : r_result :=
  (r_result.r_View r_mode.r_Shared r_int_ty (r_origins.r_Named (List.cons 0 List.nil)))
def r_lookup : r_definition :=
  (r_definition.r_Def r_lookup_params r_lookup_result List.nil r_statement.r_Skip1 (r_tail.r_ReturnView (r_access.r_Via 0 (List.cons r_field.r_Fst List.nil))))
def r_lookup_args : (List r_argument) :=
  (List.cons (r_argument.r_Lend (r_access.r_Owner r_table_place)) (List.cons (r_argument.r_Lend (r_access.r_Owner r_key_place)) List.nil))
def r_lookup_store : r_store :=
  (List.cons (r_occupied (r_tree.r_Record (r_int_val (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XI r_positive.r_XH)))) (r_int_val (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XO (r_positive.r_XO r_positive.r_XH))))))) (List.cons (r_occupied (r_int_val (r_z.r_Zpos (r_positive.r_XI r_positive.r_XH)))) List.nil))
def r_set_key : r_statement :=
  (r_statement.r_Assign1 (r_access.r_Owner r_key_place) (r_expression.r_Atom (r_expr.r_Lit (r_int_val (r_z.r_Zpos (r_positive.r_XO (r_positive.r_XO r_positive.r_XH)))))))
def r_read_result : r_statement :=
  (r_statement.r_Eval1 (r_expression.r_Atom (r_expr.r_CopyInt (r_access.r_Via 0 List.nil))))
def r_good_lookup : r_statement :=
  (r_statement.r_RefCall 0 r_lookup_args (r_statement.r_Seq1 r_set_key r_read_result))
def r_take_identity : r_definition :=
  (r_definition.r_Def (List.cons (Prod.mk r_passing.r_ByTake r_int_ty) List.nil) (r_result.r_Owned r_int_ty) List.nil r_statement.r_Skip1 (r_tail.r_ReturnOwned (r_expression.r_Atom (r_expr.r_Move r_table_place))))
def r_call_take : r_statement :=
  (r_statement.r_Eval1 (r_expression.r_Call 0 (List.cons (r_argument.r_TakeMove r_table_place) List.nil)))
def r_replay (x_r_fuel : Nat) (x_r_c1 : r_config0) : r_outcome0 :=
  (match x_r_fuel with | Nat.zero => (r_outcome0.r_More0 x_r_c1) | (Nat.succ x_r_n0) => (match (r_advance0 x_r_c1) with | (r_outcome0.r_More0 x_r_next0) => (r_replay x_r_n0 x_r_next0) | x_r_x15 => x_r_x15))
mutual
inductive r_expression0  : Type where
  | r_Atom0 : r_expr → r_expression0
  | r_Call0 : Nat → (List r_argument0) → r_expression0
inductive r_argument0  : Type where
  | r_Lend0 : r_access → r_argument0
  | r_TakeMove0 : r_place → r_argument0
  | r_TakeLiteral0 : r_value → r_argument0
  | r_TakeExpr : r_expression0 → r_argument0
end
inductive r_statement0  : Type where
  | r_Skip0 : r_statement0
  | r_Eval0 : r_expression0 → r_statement0
  | r_Assign0 : r_access → r_expression0 → r_statement0
  | r_Seq0 : r_statement0 → r_statement0 → r_statement0
  | r_If0 : r_expression0 → r_statement0 → r_statement0 → r_statement0
  | r_While0 : r_expression0 → r_statement0 → r_statement0
  | r_Borrow0 : r_mode → r_access → r_statement0 → r_statement0
  | r_RefCall0 : Nat → (List r_argument0) → r_statement0 → r_statement0
inductive r_tail0  : Type where
  | r_ReturnOwned0 : r_expression0 → r_tail0
  | r_ReturnView0 : r_access → r_tail0
  | r_ReturnIf0 : r_expression0 → r_tail0 → r_tail0 → r_tail0
inductive r_definition0  : Type where
  | r_Def0 : r_formals → r_result → (List r_ty) → r_statement0 → r_tail0 → r_definition0
abbrev r_table0  := (List r_definition0)
inductive r_program0  : Type where
  | r_Program0 : r_table0 → r_statement0 → r_program0
inductive r_scope0  : Type where
  | r_Scope0 : r_scope → r_loans → r_scope0
def r_empty_scope0 : r_scope0 :=
  (r_scope0.r_Scope0 r_empty_scope List.nil)
def r_protect (x_r_c1 : r_scope0) (x_r_l : (List (Prod r_mode r_place))) : r_scope0 :=
  (r_scope0.r_Scope0 (match x_r_c1 with | (r_scope0.r_Scope0 x_r_granted _) => x_r_granted) (r_app x_r_l (match x_r_c1 with | (r_scope0.r_Scope0 _ x_r_pending2) => x_r_pending2)))
def r_extend0 (x_r_c1 : r_scope0) (x_r_g6 : r_grant) : r_scope0 :=
  (r_scope0.r_Scope0 (r_extend (match x_r_c1 with | (r_scope0.r_Scope0 x_r_granted _) => x_r_granted) x_r_g6) (match x_r_c1 with | (r_scope0.r_Scope0 _ x_r_pending2) => x_r_pending2))
def r_callee_scope0 (x_r_c1 : r_scope0) (x_r_gs1 : (List (Option r_grant))) : r_scope0 :=
  (r_scope0.r_Scope0 (r_callee_scope (match x_r_c1 with | (r_scope0.r_Scope0 x_r_granted _) => x_r_granted) x_r_gs1) (match x_r_c1 with | (r_scope0.r_Scope0 _ x_r_pending2) => x_r_pending2))
def r_callee_layout0 (x_r_base0 : Nat) (x_r_d2 : r_definition0) : r_layout :=
  (r_layout.r_Layout x_r_base0 (r_map r_fst (match x_r_d2 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters)))
def r_return_scope0 (x_r_c1 : r_scope0) (x_r_gs1 : (List (Option r_grant))) (x_r_ps1 : r_formals) (x_r_m2 : r_mode) (x_r_o : r_origins) (x_r_n0 : Nat) (x_r_fs : r_path) : (Option r_scope0) :=
  (r_option_map (fun x_r_d2 => (r_scope0.r_Scope0 x_r_d2 (match x_r_c1 with | (r_scope0.r_Scope0 _ x_r_pending2) => x_r_pending2))) (r_return_scope (match x_r_c1 with | (r_scope0.r_Scope0 x_r_granted _) => x_r_granted) x_r_gs1 x_r_ps1 x_r_m2 x_r_o x_r_n0 x_r_fs))
def r_authorize0 (x_r_i : r_layout) (x_r_c1 : r_scope0) (x_r_i0 : r_intent) (x_r_a0 : r_access) : (Option (Prod r_place (List Nat))) :=
  (match (r_authorize x_r_i (match x_r_c1 with | (r_scope0.r_Scope0 x_r_granted _) => x_r_granted) x_r_i0 x_r_a0) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_p4 x_r_via2) => (match (r_clear_of x_r_i0 x_r_p4 (match x_r_c1 with | (r_scope0.r_Scope0 _ x_r_pending2) => x_r_pending2)) with | true => (Option.some (Prod.mk x_r_p4 x_r_via2)) | false => Option.none)) | Option.none => Option.none)
def r_copy_allowed (x_r_i : r_layout) (x_r_c1 : r_scope0) (x_r_a0 : r_access) : Bool :=
  (match (r_authorize0 x_r_i x_r_c1 r_intent.r_Read x_r_a0) with | (Option.some _) => true | Option.none => false)
def r_atom_allowed (x_r_i : r_layout) (x_r_c1 : r_scope0) (x_r_e : r_expr) : Bool :=
  (match x_r_e with | (r_expr.r_CopyInt x_r_a0) => (r_copy_allowed x_r_i x_r_c1 x_r_a0) | (r_expr.r_Move x_r_p3) => (r_clear_of r_intent.r_Change (r_local x_r_i x_r_p3) (match x_r_c1 with | (r_scope0.r_Scope0 _ x_r_pending2) => x_r_pending2)) | _ => true)
def r_atom_eval0 (x_r_i : r_layout) (x_r_c1 : r_scope0) (x_r_m2 : r_store) (x_r_e : r_expr) : (Option (Prod r_value r_store)) :=
  (match (r_atom_allowed x_r_i x_r_c1 x_r_e) with | true => (r_atom_eval x_r_i (match x_r_c1 with | (r_scope0.r_Scope0 x_r_granted _) => x_r_granted) x_r_m2 x_r_e) | false => Option.none)
def r_assign_value0 (x_r_i : r_layout) (x_r_c1 : r_scope0) (x_r_m2 : r_store) (x_r_a0 : r_access) (x_r_v2 : r_value) : (Option r_store) :=
  (match (r_authorize0 x_r_i x_r_c1 r_intent.r_Change x_r_a0) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_p4 _) => (r_write x_r_m2 List.nil (r_access.r_Owner x_r_p4) x_r_v2)) | Option.none => Option.none)
def r_pending_mode (x_r_first : Bool) (x_r_m2 : r_mode) : r_mode :=
  (match x_r_first with | true => r_mode.r_Shared | false => x_r_m2)
def r_reserve (x_r_i : r_layout) (x_r_c1 : r_scope0) (x_r_first : Bool) (x_r_seen : r_loans) (x_r_ps1 : r_formals) (x_r_args3 : (List r_argument0)) : (Option (Prod r_loans (List (Option r_grant)))) :=
  (match x_r_ps1 with | List.nil => (match x_r_args3 with | List.nil => (Option.some (Prod.mk List.nil List.nil)) | (List.cons _ _) => Option.none) | (List.cons x_r_p3 x_r_ps') => (match x_r_p3 with | (Prod.mk x_r_pm _) => (match x_r_args3 with | List.nil => Option.none | (List.cons x_r_a0 x_r_args') => (match (r_loan_mode x_r_pm) with | (Option.some x_r_m2) => (match x_r_a0 with | (r_argument0.r_Lend0 x_r_a') => (match (r_authorize0 x_r_i x_r_c1 (r_borrow_intent x_r_m2) x_r_a') with | (Option.some x_r_p4) => (match x_r_p4 with | (Prod.mk x_r_p5 x_r_via2) => (match (r_clear_of (r_borrow_intent x_r_m2) x_r_p5 x_r_seen) with | true => (match (r_reserve x_r_i x_r_c1 false (List.cons (Prod.mk x_r_m2 x_r_p5) x_r_seen) x_r_ps' x_r_args') with | (Option.some x_r_p6) => (match x_r_p6 with | (Prod.mk x_r_l x_r_gs1) => (Option.some (Prod.mk (List.cons (Prod.mk (r_pending_mode x_r_first x_r_m2) x_r_p5) x_r_l) (List.cons (Option.some (r_lend_grant x_r_m2 x_r_p5 x_r_via2)) x_r_gs1)))) | Option.none => Option.none) | false => Option.none)) | Option.none => Option.none) | _ => Option.none) | Option.none => (match x_r_a0 with | (r_argument0.r_Lend0 _) => Option.none | _ => (match (r_reserve x_r_i x_r_c1 false x_r_seen x_r_ps' x_r_args') with | (Option.some x_r_p4) => (match x_r_p4 with | (Prod.mk x_r_l x_r_gs1) => (Option.some (Prod.mk x_r_l (List.cons Option.none x_r_gs1)))) | Option.none => Option.none))))))
def r_live_inputs (x_r_m2 : r_store) (x_r_gs1 : (List (Option r_grant))) (x_r_ps1 : (List (Prod r_passing r_ty))) (x_r_n0 : Nat) : Bool :=
  (match x_r_ps1 with | List.nil => true | (List.cons x_r_y8 x_r_ps') => (match x_r_y8 with | (Prod.mk x_r_pm x_r_t) => (match (match (r_loan_mode x_r_pm) with | (Option.some _) => (r_return_live x_r_m2 x_r_gs1 x_r_n0 List.nil x_r_t) | Option.none => true) with | true => (r_live_inputs x_r_m2 x_r_gs1 x_r_ps' (Nat.add x_r_n0 1)) | false => false)))
def r_owned_argument (x_r_a0 : r_argument0) : (Option r_expression0) :=
  (match x_r_a0 with | (r_argument0.r_Lend0 _) => Option.none | (r_argument0.r_TakeMove0 x_r_p3) => (Option.some (r_expression0.r_Atom0 (r_expr.r_Move x_r_p3))) | (r_argument0.r_TakeLiteral0 x_r_v2) => (Option.some (r_expression0.r_Atom0 (r_expr.r_Lit x_r_v2))) | (r_argument0.r_TakeExpr x_r_e) => (Option.some x_r_e))
inductive r_kont0  : Type where
  | r_Stop0 : r_kont0
  | r_Next1 : r_statement0 → r_kont0 → r_kont0
  | r_EndScope0 : r_scope0 → r_kont0 → r_kont0
  | r_EndBody0 : r_tail0 → r_kont0
mutual
inductive r_consumer0  : Type where
  | r_Discard0 : r_kont0 → r_consumer0
  | r_ToPlace0 : r_access → r_kont0 → r_consumer0
  | r_Choose0 : r_statement0 → r_statement0 → r_kont0 → r_consumer0
  | r_Repeat0 : r_expression0 → r_statement0 → r_kont0 → r_consumer0
  | r_ToCaller0 : r_consumer0
  | r_ChooseReturn0 : r_tail0 → r_tail0 → r_consumer0
  | r_ToArgument : r_definition0 → r_formals → (List r_argument0) → r_store → (List (Option r_grant)) → r_scope0 → r_request → r_consumer0
inductive r_request  : Type where
  | r_WantValue : r_consumer0 → r_request
  | r_WantView : r_statement0 → r_kont0 → r_request
end
inductive r_control0  : Type where
  | r_Run1 : r_statement0 → r_kont0 → r_control0
  | r_Compute0 : r_expression0 → r_consumer0 → r_control0
  | r_Deliver0 : r_value → r_consumer0 → r_control0
  | r_Finish0 : r_tail0 → r_control0
  | r_Arguments : r_definition0 → r_formals → (List r_argument0) → r_store → (List (Option r_grant)) → r_scope0 → r_request → r_control0
inductive r_destination0  : Type where
  | r_ValueDest0 : r_consumer0 → r_destination0
  | r_ViewDest0 : r_definition0 → (List (Option r_grant)) → r_statement0 → r_kont0 → r_destination0
inductive r_frame1  : Type where
  | r_Frame0 : r_layout → r_scope0 → r_destination0 → r_frame1
inductive r_config1  : Type where
  | r_Running0 : r_table0 → r_store → r_layout → r_scope0 → r_control0 → (List r_frame1) → r_config1
inductive r_outcome1  : Type where
  | r_More1 : r_config1 → r_outcome1
  | r_Done1 : r_store → r_outcome1
  | r_Wrong1 : r_outcome1
def r_start1 (x_r_p3 : r_program0) (x_r_m2 : r_store) : r_config1 :=
  (r_config1.r_Running0 (match x_r_p3 with | (r_program0.r_Program0 x_r_functions _) => x_r_functions) x_r_m2 r_main_layout r_empty_scope0 (r_control0.r_Run1 (match x_r_p3 with | (r_program0.r_Program0 _ x_r_main0) => x_r_main0) r_kont0.r_Stop0) List.nil)
def r_begin_call (x_r_t : (List r_definition0)) (x_r_m2 : r_store) (x_r_i : r_layout) (x_r_c1 : r_scope0) (x_r_f10 : Nat) (x_r_args3 : (List r_argument0)) (x_r_dst : r_request) (x_r_stack0 : (List r_frame1)) : r_outcome1 :=
  (match (r_nth_error x_r_t x_r_f10) with | (Option.some x_r_d2) => (match (r_reserve x_r_i x_r_c1 true List.nil (match x_r_d2 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) x_r_args3) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_l x_r_gs1) => (match (r_live_inputs x_r_m2 x_r_gs1 (match x_r_d2 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) 0) with | true => (r_outcome1.r_More1 (r_config1.r_Running0 x_r_t x_r_m2 x_r_i (r_protect x_r_c1 x_r_l) (r_control0.r_Arguments x_r_d2 (match x_r_d2 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) x_r_args3 List.nil x_r_gs1 x_r_c1 x_r_dst) x_r_stack0)) | false => r_outcome1.r_Wrong1)) | Option.none => r_outcome1.r_Wrong1) | Option.none => r_outcome1.r_Wrong1)
def r_call_destination (x_r_d2 : r_definition0) (x_r_gs1 : (List (Option r_grant))) (x_r_dst : r_request) : (Option r_destination0) :=
  (match x_r_dst with | (r_request.r_WantValue x_r_u) => (match (match x_r_d2 with | (r_definition0.r_Def0 _ x_r_returns _ _ _) => x_r_returns) with | (r_result.r_Owned _) => (Option.some (r_destination0.r_ValueDest0 x_r_u)) | _ => Option.none) | (r_request.r_WantView x_r_s0 x_r_k0) => (match (match x_r_d2 with | (r_definition0.r_Def0 _ x_r_returns _ _ _) => x_r_returns) with | (r_result.r_View _ _ _) => (Option.some (r_destination0.r_ViewDest0 x_r_d2 x_r_gs1 x_r_s0 x_r_k0)) | _ => Option.none))
def r_activate (x_r_t : r_table0) (x_r_m2 : r_store) (x_r_i : r_layout) (x_r_outer2 : r_scope0) (x_r_d2 : r_definition0) (x_r_slots2 : (List (r_tree Option))) (x_r_gs1 : (List (Option r_grant))) (x_r_dst : r_request) (x_r_stack0 : (List r_frame1)) : r_outcome1 :=
  (match (r_live_inputs x_r_m2 x_r_gs1 (match x_r_d2 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) 0) with | true => (match (r_call_destination x_r_d2 x_r_gs1 x_r_dst) with | (Option.some x_r_dst') => (r_outcome1.r_More1 (r_config1.r_Running0 x_r_t (r_app x_r_m2 (r_app x_r_slots2 (r_map r_empty_cells (match x_r_d2 with | (r_definition0.r_Def0 _ _ x_r_locals _ _) => x_r_locals)))) (r_callee_layout0 (r_length x_r_m2) x_r_d2) (r_callee_scope0 x_r_outer2 x_r_gs1) (r_control0.r_Run1 (match x_r_d2 with | (r_definition0.r_Def0 _ _ _ x_r_body6 _) => x_r_body6) (r_kont0.r_EndBody0 (match x_r_d2 with | (r_definition0.r_Def0 _ _ _ _ x_r_final0) => x_r_final0))) (List.cons (r_frame1.r_Frame0 x_r_i x_r_outer2 x_r_dst') x_r_stack0))) | Option.none => r_outcome1.r_Wrong1) | false => r_outcome1.r_Wrong1)
def r_advance1 (x_r_cfg : r_config1) : r_outcome1 :=
  (match x_r_cfg with | (r_config1.r_Running0 x_r_t x_r_m2 x_r_j x_r_c1 x_r_c2 x_r_stack0) => (let x_r_go := (fun x_r_n0 x_r_d2 x_r_code0 => (r_outcome1.r_More1 (r_config1.r_Running0 x_r_t x_r_n0 x_r_j x_r_d2 x_r_code0 x_r_stack0))); (match x_r_c2 with | (r_control0.r_Run1 x_r_s0 x_r_k0) => (match x_r_s0 with | r_statement0.r_Skip0 => (match x_r_k0 with | r_kont0.r_Stop0 => (match x_r_stack0 with | List.nil => (r_outcome1.r_Done1 x_r_m2) | (List.cons _ _) => r_outcome1.r_Wrong1) | (r_kont0.r_Next1 x_r_s1 x_r_k') => (x_r_go x_r_m2 x_r_c1 (r_control0.r_Run1 x_r_s1 x_r_k')) | (r_kont0.r_EndScope0 x_r_outer2 x_r_k') => (x_r_go x_r_m2 x_r_outer2 (r_control0.r_Run1 r_statement0.r_Skip0 x_r_k')) | (r_kont0.r_EndBody0 x_r_r1) => (x_r_go x_r_m2 x_r_c1 (r_control0.r_Finish0 x_r_r1))) | (r_statement0.r_Eval0 x_r_e) => (x_r_go x_r_m2 x_r_c1 (r_control0.r_Compute0 x_r_e (r_consumer0.r_Discard0 x_r_k0))) | (r_statement0.r_Assign0 x_r_a0 x_r_e) => (x_r_go x_r_m2 x_r_c1 (r_control0.r_Compute0 x_r_e (r_consumer0.r_ToPlace0 x_r_a0 x_r_k0))) | (r_statement0.r_Seq0 x_r_a0 x_r_b0) => (x_r_go x_r_m2 x_r_c1 (r_control0.r_Run1 x_r_a0 (r_kont0.r_Next1 x_r_b0 x_r_k0))) | (r_statement0.r_If0 x_r_e x_r_y8 x_r_n0) => (x_r_go x_r_m2 x_r_c1 (r_control0.r_Compute0 x_r_e (r_consumer0.r_Choose0 x_r_y8 x_r_n0 x_r_k0))) | (r_statement0.r_While0 x_r_e x_r_b0) => (x_r_go x_r_m2 x_r_c1 (r_control0.r_Compute0 x_r_e (r_consumer0.r_Repeat0 x_r_e x_r_b0 x_r_k0))) | (r_statement0.r_Borrow0 x_r_m3 x_r_a0 x_r_s1) => (match (r_authorize0 x_r_j x_r_c1 (r_borrow_intent x_r_m3) x_r_a0) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_p4 x_r_via2) => (match (r_load x_r_m2 x_r_p4) with | (Option.some _) => (x_r_go x_r_m2 (r_extend0 x_r_c1 (r_lend_grant x_r_m3 x_r_p4 x_r_via2)) (r_control0.r_Run1 x_r_s1 (r_kont0.r_EndScope0 x_r_c1 x_r_k0))) | Option.none => r_outcome1.r_Wrong1)) | Option.none => r_outcome1.r_Wrong1) | (r_statement0.r_RefCall0 x_r_f10 x_r_args3 x_r_s1) => (r_begin_call x_r_t x_r_m2 x_r_j x_r_c1 x_r_f10 x_r_args3 (r_request.r_WantView x_r_s1 x_r_k0) x_r_stack0)) | (r_control0.r_Compute0 x_r_e0 x_r_u) => (match x_r_e0 with | (r_expression0.r_Atom0 x_r_e) => (match (r_atom_eval0 x_r_j x_r_c1 x_r_m2 x_r_e) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_v2 x_r_n0) => (x_r_go x_r_n0 x_r_c1 (r_control0.r_Deliver0 x_r_v2 x_r_u))) | Option.none => r_outcome1.r_Wrong1) | (r_expression0.r_Call0 x_r_f10 x_r_args3) => (r_begin_call x_r_t x_r_m2 x_r_j x_r_c1 x_r_f10 x_r_args3 (r_request.r_WantValue x_r_u) x_r_stack0)) | (r_control0.r_Deliver0 x_r_v2 x_r_u) => (match x_r_u with | (r_consumer0.r_Discard0 x_r_k0) => (x_r_go x_r_m2 x_r_c1 (r_control0.r_Run1 r_statement0.r_Skip0 x_r_k0)) | (r_consumer0.r_ToPlace0 x_r_a0 x_r_k0) => (match (r_assign_value0 x_r_j x_r_c1 x_r_m2 x_r_a0 x_r_v2) with | (Option.some x_r_n0) => (x_r_go x_r_n0 x_r_c1 (r_control0.r_Run1 r_statement0.r_Skip0 x_r_k0)) | Option.none => r_outcome1.r_Wrong1) | (r_consumer0.r_Choose0 x_r_y8 x_r_n0 x_r_k0) => (match x_r_v2 with | (r_tree.r_Int x_r_z4) => (x_r_go x_r_m2 x_r_c1 (r_control0.r_Run1 (match (r_eqb2 x_r_z4 r_z.r_Z0) with | true => x_r_n0 | false => x_r_y8) x_r_k0)) | _ => r_outcome1.r_Wrong1) | (r_consumer0.r_Repeat0 x_r_e x_r_b0 x_r_k0) => (match x_r_v2 with | (r_tree.r_Int x_r_z4) => (match (r_eqb2 x_r_z4 r_z.r_Z0) with | true => (x_r_go x_r_m2 x_r_c1 (r_control0.r_Run1 r_statement0.r_Skip0 x_r_k0)) | false => (x_r_go x_r_m2 x_r_c1 (r_control0.r_Run1 x_r_b0 (r_kont0.r_Next1 (r_statement0.r_While0 x_r_e x_r_b0) x_r_k0)))) | _ => r_outcome1.r_Wrong1) | r_consumer0.r_ToCaller0 => (match x_r_stack0 with | List.nil => r_outcome1.r_Wrong1 | (List.cons x_r_f10 x_r_rest) => (match x_r_f10 with | (r_frame1.r_Frame0 x_r_parent x_r_d2 x_r_dest) => (match x_r_dest with | (r_destination0.r_ValueDest0 x_r_u0) => (r_outcome1.r_More1 (r_config1.r_Running0 x_r_t (r_firstn (match x_r_j with | (r_layout.r_Layout x_r_bottom _) => x_r_bottom) x_r_m2) x_r_parent x_r_d2 (r_control0.r_Deliver0 x_r_v2 x_r_u0) x_r_rest)) | (r_destination0.r_ViewDest0 _ _ _ _) => r_outcome1.r_Wrong1))) | (r_consumer0.r_ChooseReturn0 x_r_y8 x_r_n0) => (match x_r_v2 with | (r_tree.r_Int x_r_z4) => (x_r_go x_r_m2 x_r_c1 (r_control0.r_Finish0 (match (r_eqb2 x_r_z4 r_z.r_Z0) with | true => x_r_n0 | false => x_r_y8))) | _ => r_outcome1.r_Wrong1) | (r_consumer0.r_ToArgument x_r_d2 x_r_ps1 x_r_args3 x_r_slots2 x_r_gs1 x_r_outer2 x_r_dst) => (x_r_go x_r_m2 x_r_c1 (r_control0.r_Arguments x_r_d2 x_r_ps1 x_r_args3 (r_app x_r_slots2 (List.cons (r_occupied x_r_v2) List.nil)) x_r_gs1 x_r_outer2 x_r_dst))) | (r_control0.r_Finish0 x_r_r1) => (match x_r_r1 with | (r_tail0.r_ReturnOwned0 x_r_e) => (x_r_go x_r_m2 x_r_c1 (r_control0.r_Compute0 x_r_e r_consumer0.r_ToCaller0)) | (r_tail0.r_ReturnView0 x_r_a0) => (match x_r_a0 with | (r_access.r_Owner _) => r_outcome1.r_Wrong1 | (r_access.r_Via x_r_n0 x_r_fs) => (match x_r_stack0 with | List.nil => r_outcome1.r_Wrong1 | (List.cons x_r_f10 x_r_rest) => (match x_r_f10 with | (r_frame1.r_Frame0 x_r_parent x_r_d2 x_r_dest) => (match x_r_dest with | (r_destination0.r_ValueDest0 _) => r_outcome1.r_Wrong1 | (r_destination0.r_ViewDest0 x_r_d3 x_r_gs1 x_r_s0 x_r_k0) => (match (match x_r_d3 with | (r_definition0.r_Def0 _ x_r_returns _ _ _) => x_r_returns) with | (r_result.r_View x_r_m3 x_r_t0 x_r_o) => (let x_r_n1 := (r_firstn (match x_r_j with | (r_layout.r_Layout x_r_bottom _) => x_r_bottom) x_r_m2); (match (r_return_live x_r_n1 x_r_gs1 x_r_n0 x_r_fs x_r_t0) with | true => (match (r_return_scope0 x_r_d2 x_r_gs1 (match x_r_d3 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) x_r_m3 x_r_o x_r_n0 x_r_fs) with | (Option.some x_r_d') => (r_outcome1.r_More1 (r_config1.r_Running0 x_r_t x_r_n1 x_r_parent x_r_d' (r_control0.r_Run1 x_r_s0 (r_kont0.r_EndScope0 x_r_d2 x_r_k0)) x_r_rest)) | Option.none => r_outcome1.r_Wrong1) | false => r_outcome1.r_Wrong1)) | _ => r_outcome1.r_Wrong1))))) | (r_tail0.r_ReturnIf0 x_r_e x_r_y8 x_r_n0) => (x_r_go x_r_m2 x_r_c1 (r_control0.r_Compute0 x_r_e (r_consumer0.r_ChooseReturn0 x_r_y8 x_r_n0)))) | (r_control0.r_Arguments x_r_d2 x_r_ps1 x_r_args3 x_r_slots2 x_r_gs1 x_r_outer2 x_r_dst) => (match x_r_ps1 with | List.nil => (match x_r_args3 with | List.nil => (r_activate x_r_t x_r_m2 x_r_j x_r_outer2 x_r_d2 x_r_slots2 x_r_gs1 x_r_dst x_r_stack0) | (List.cons _ _) => r_outcome1.r_Wrong1) | (List.cons x_r_p3 x_r_ps') => (match x_r_p3 with | (Prod.mk x_r_p4 x_r_t0) => (match x_r_p4 with | r_passing.r_ByTake => (match x_r_args3 with | List.nil => r_outcome1.r_Wrong1 | (List.cons x_r_a0 x_r_args') => (match (r_owned_argument x_r_a0) with | (Option.some x_r_e) => (x_r_go x_r_m2 x_r_c1 (r_control0.r_Compute0 x_r_e (r_consumer0.r_ToArgument x_r_d2 x_r_ps' x_r_args' x_r_slots2 x_r_gs1 x_r_outer2 x_r_dst))) | Option.none => r_outcome1.r_Wrong1)) | _ => (match x_r_args3 with | List.nil => r_outcome1.r_Wrong1 | (List.cons x_r_a0 x_r_args') => (match x_r_a0 with | (r_argument0.r_Lend0 _) => (x_r_go x_r_m2 x_r_c1 (r_control0.r_Arguments x_r_d2 x_r_ps' x_r_args' (r_app x_r_slots2 (List.cons (r_empty_cells x_r_t0) List.nil)) x_r_gs1 x_r_outer2 x_r_dst)) | _ => r_outcome1.r_Wrong1))))))))
def r_entry_facts (x_r_d2 : r_definition0) : (List (r_tree r_bit)) :=
  (r_app (r_map r_param_fact (match x_r_d2 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters)) (r_map (r_mark false) (match x_r_d2 with | (r_definition0.r_Def0 _ _ x_r_locals _ _) => x_r_locals)))
def r_xs : r_place :=
  (Prod.mk 0 List.nil)
def r_xs_first : r_place :=
  (Prod.mk 0 (List.cons r_field.r_Fst List.nil))
def r_pair_ty0 : r_ty :=
  (r_tree.r_Record r_int_ty r_int_ty)
def r_pair_val (x_r_l : r_z) (x_r_r1 : r_z) : r_value :=
  (r_tree.r_Record (r_int_val x_r_l) (r_int_val x_r_r1))
def r_initial_store : r_store :=
  (List.cons (r_occupied (r_pair_val (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XI r_positive.r_XH))) (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XO (r_positive.r_XO r_positive.r_XH)))))) List.nil)
def r_name_xs : r_access :=
  (r_access.r_Owner r_xs)
def r_push : r_definition0 :=
  (r_definition0.r_Def0 (List.cons (Prod.mk r_passing.r_ByMut r_pair_ty0) (List.cons (Prod.mk r_passing.r_ByTake r_int_ty) List.nil)) (r_result.r_Owned (r_shape r_unit_val)) List.nil (r_statement0.r_Assign0 (r_access.r_Via 0 (List.cons r_field.r_Snd List.nil)) (r_expression0.r_Atom0 (r_expr.r_CopyInt (r_access.r_Owner (Prod.mk 1 List.nil))))) (r_tail0.r_ReturnOwned0 (r_expression0.r_Atom0 (r_expr.r_Lit r_unit_val))))
def r_len : r_definition0 :=
  (r_definition0.r_Def0 (List.cons (Prod.mk r_passing.r_ByBorrow r_pair_ty0) List.nil) (r_result.r_Owned r_int_ty) List.nil r_statement0.r_Skip0 (r_tail0.r_ReturnOwned0 (r_expression0.r_Atom0 (r_expr.r_CopyInt (r_access.r_Via 0 (List.cons r_field.r_Fst List.nil))))))
def r_writer : r_definition0 :=
  (r_definition0.r_Def0 (List.cons (Prod.mk r_passing.r_ByMut r_pair_ty0) List.nil) (r_result.r_Owned r_int_ty) List.nil (r_statement0.r_Assign0 (r_access.r_Via 0 List.nil) (r_expression0.r_Atom0 (r_expr.r_Lit (r_pair_val (r_z.r_Zpos (r_positive.r_XO (r_positive.r_XI (r_positive.r_XO r_positive.r_XH)))) (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XI (r_positive.r_XO r_positive.r_XH)))))))) (r_tail0.r_ReturnOwned0 (r_expression0.r_Atom0 (r_expr.r_Lit (r_int_val r_z.r_Z0)))))
def r_late_mut : r_definition0 :=
  (r_definition0.r_Def0 (List.cons (Prod.mk r_passing.r_ByTake r_int_ty) (List.cons (Prod.mk r_passing.r_ByMut r_pair_ty0) (List.cons (Prod.mk r_passing.r_ByTake r_int_ty) List.nil))) (r_result.r_Owned (r_shape r_unit_val)) List.nil r_statement0.r_Skip0 (r_tail0.r_ReturnOwned0 (r_expression0.r_Atom0 (r_expr.r_Lit r_unit_val))))
def r_push_lend (x_r_mode0 : r_passing) : r_definition0 :=
  (r_definition0.r_Def0 (List.cons (Prod.mk r_passing.r_ByMut r_pair_ty0) (List.cons (Prod.mk x_r_mode0 r_int_ty) List.nil)) (r_result.r_Owned (r_shape r_unit_val)) List.nil r_statement0.r_Skip0 (r_tail0.r_ReturnOwned0 (r_expression0.r_Atom0 (r_expr.r_Lit r_unit_val))))
def r_defs : r_table0 :=
  (List.cons r_push (List.cons r_len (List.cons r_writer (List.cons r_late_mut (List.cons (r_push_lend r_passing.r_ByBorrow) (List.cons (r_push_lend r_passing.r_ByMut) List.nil))))))
def r_len_xs : r_expression0 :=
  (r_expression0.r_Call0 1 (List.cons (r_argument0.r_Lend0 r_name_xs) List.nil))
def r_push_arg (x_r_a0 : r_argument0) : r_expression0 :=
  (r_expression0.r_Call0 0 (List.cons (r_argument0.r_Lend0 r_name_xs) (List.cons x_r_a0 List.nil)))
def r_set_copy : r_expression0 :=
  (r_push_arg (r_argument0.r_TakeExpr (r_expression0.r_Atom0 (r_expr.r_CopyInt (r_access.r_Owner r_xs_first)))))
def r_replay0 (x_r_fuel : Nat) (x_r_cfg : r_config1) : r_outcome1 :=
  (match x_r_fuel with | Nat.zero => (r_outcome1.r_More1 x_r_cfg) | (Nat.succ x_r_n0) => (match (r_advance1 x_r_cfg) with | (r_outcome1.r_More1 x_r_next0) => (r_replay0 x_r_n0 x_r_next0) | x_r_x15 => x_r_x15))
abbrev r_heap  := (r_place → (List r_z))
abbrev r_inputs  := (Nat → Nat)
abbrev r_address  := (Prod (Prod r_mode r_place) Nat)
def r_mask (x_r_l : (List r_address)) : r_loans :=
  (r_map r_fst x_r_l)
def r_protected (x_r_c1 : r_scope0) (x_r_l : (List r_address)) : r_scope0 :=
  (r_protect x_r_c1 (r_mask x_r_l))
def r_same_place (x_r_p3 : r_place) (x_r_q : r_place) : r_sumbool :=
  (match x_r_p3 with | (Prod.mk x_r_a0 x_r_b0) => (match x_r_q with | (Prod.mk x_r_n0 x_r_p4) => (match (r_eq_dec x_r_a0 x_r_n0) with | r_sumbool.r_Left => (r_list_eq_dec (fun x_r_x15 x_r_y8 => (match x_r_x15 with | r_field.r_Fst => (match x_r_y8 with | r_field.r_Fst => r_sumbool.r_Left | r_field.r_Snd => r_sumbool.r_Right) | r_field.r_Snd => (match x_r_y8 with | r_field.r_Fst => r_sumbool.r_Right | r_field.r_Snd => r_sumbool.r_Left))) x_r_b0 x_r_p4) | r_sumbool.r_Right => r_sumbool.r_Right)))
def r_put0 : (r_heap → (r_place → ((List r_z) → r_heap))) := (fun x_r_m2 x_r_p3 x_r_xs1 x_r_q => (match (r_same_place x_r_p3 x_r_q) with | r_sumbool.r_Left => x_r_xs1 | r_sumbool.r_Right => (x_r_m2 x_r_q)))
def r_set_at (x_r_xs1 : (List r_z)) (x_r_k0 : Nat) (x_r_z4 : r_z) : (List r_z) :=
  (match x_r_xs1 with | List.nil => List.nil | (List.cons x_r_x15 x_r_rest) => (match x_r_k0 with | Nat.zero => (List.cons x_r_z4 x_r_rest) | (Nat.succ x_r_j) => (List.cons x_r_x15 (r_set_at x_r_rest x_r_j x_r_z4))))
inductive r_op  : Type where
  | r_Bind : r_mode → r_place → Nat → r_op
  | r_End : r_op
  | r_Copy : Nat → r_op
  | r_Store : Nat → r_z → r_op
  | r_Replace : r_place → (List r_z) → r_op
def r_member (x_r_d2 : (List r_place)) (x_r_p3 : r_place) : Bool :=
  (match (r_in_dec r_same_place x_r_p3 x_r_d2) with | r_sumbool.r_Left => true | r_sumbool.r_Right => false)
inductive r_context  : Type where
  | r_Context : (List r_place) → r_scope0 → r_context
def r_allowed (x_r_d2 : r_context) (x_r_l : (List (Prod r_mode r_place))) (x_r_i : r_intent) (x_r_p3 : r_place) : Bool :=
  (match (r_authorize0 r_main_layout (r_protect (match x_r_d2 with | (r_context.r_Context _ x_r_ambient) => x_r_ambient) x_r_l) x_r_i (r_access.r_Owner x_r_p3)) with | (Option.some _) => true | Option.none => false)
def r_check (x_r_d2 : r_context) (x_r_l : r_loans) (x_r_code0 : (List r_op)) : Bool :=
  (match x_r_code0 with | List.nil => (match x_r_l with | List.nil => true | (List.cons _ _) => false) | (List.cons x_r_o x_r_k0) => (match x_r_o with | (r_op.r_Bind x_r_m2 x_r_p3 _) => (match (match (r_member (match x_r_d2 with | (r_context.r_Context x_r_leaves _) => x_r_leaves) x_r_p3) with | true => (r_allowed x_r_d2 x_r_l (r_borrow_intent x_r_m2) x_r_p3) | false => false) with | true => (r_check x_r_d2 (List.cons (Prod.mk x_r_m2 x_r_p3) x_r_l) x_r_k0) | false => false) | r_op.r_End => (match x_r_l with | List.nil => false | (List.cons _ x_r_r1) => (r_check x_r_d2 x_r_r1 x_r_k0)) | (r_op.r_Copy x_r_n0) => (match (r_nth_error x_r_l x_r_n0) with | (Option.some _) => (r_check x_r_d2 x_r_l x_r_k0) | Option.none => false) | (r_op.r_Store x_r_n0 _) => (match (r_nth_error x_r_l x_r_n0) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_m2 _) => (match x_r_m2 with | r_mode.r_Shared => false | r_mode.r_Exclusive => (r_check x_r_d2 x_r_l x_r_k0))) | Option.none => false) | (r_op.r_Replace x_r_p3 _) => (match (match (r_member (match x_r_d2 with | (r_context.r_Context x_r_leaves _) => x_r_leaves) x_r_p3) with | true => (r_allowed x_r_d2 x_r_l r_intent.r_Change x_r_p3) | false => false) with | true => (r_check x_r_d2 x_r_l x_r_k0) | false => false)))
inductive r_config2  : Type where
  | r_Run2 : r_heap → (List r_address) → (List r_op) → (List r_z) → r_config2
inductive r_outcome2  : Type where
  | r_More2 : r_config2 → r_outcome2
  | r_Done2 : r_heap → (List r_z) → r_outcome2
  | r_Bounds : r_place → Nat → Nat → (List r_z) → r_outcome2
  | r_Wrong2 : r_outcome2
def r_advance2 (x_r_args3 : r_inputs) (x_r_c1 : r_config2) : r_outcome2 :=
  (match x_r_c1 with | (r_config2.r_Run2 x_r_m2 x_r_l x_r_todo x_r_log) => (match x_r_todo with | List.nil => (match x_r_l with | List.nil => (r_outcome2.r_Done2 x_r_m2 x_r_log) | (List.cons _ _) => r_outcome2.r_Wrong2) | (List.cons x_r_o x_r_k0) => (match x_r_o with | (r_op.r_Bind x_r_m3 x_r_p3 x_r_slot0) => (let x_r_i := (x_r_args3 x_r_slot0); (match (r_nth_error (x_r_m2 x_r_p3) x_r_i) with | (Option.some _) => (r_outcome2.r_More2 (r_config2.r_Run2 x_r_m2 (List.cons (Prod.mk (Prod.mk x_r_m3 x_r_p3) x_r_i) x_r_l) x_r_k0 x_r_log)) | Option.none => (r_outcome2.r_Bounds x_r_p3 x_r_i (r_length (x_r_m2 x_r_p3)) x_r_log))) | r_op.r_End => (match x_r_l with | List.nil => r_outcome2.r_Wrong2 | (List.cons _ x_r_r1) => (r_outcome2.r_More2 (r_config2.r_Run2 x_r_m2 x_r_r1 x_r_k0 x_r_log))) | (r_op.r_Copy x_r_n0) => (match (r_nth_error x_r_l x_r_n0) with | (Option.some x_r_a0) => (match x_r_a0 with | (Prod.mk x_r_p3 x_r_i) => (match x_r_p3 with | (Prod.mk _ x_r_p4) => (match (r_nth_error (x_r_m2 x_r_p4) x_r_i) with | (Option.some x_r_z4) => (r_outcome2.r_More2 (r_config2.r_Run2 x_r_m2 x_r_l x_r_k0 (List.cons x_r_z4 x_r_log))) | Option.none => r_outcome2.r_Wrong2))) | Option.none => r_outcome2.r_Wrong2) | (r_op.r_Store x_r_n0 x_r_z4) => (match (r_nth_error x_r_l x_r_n0) with | (Option.some x_r_a0) => (match x_r_a0 with | (Prod.mk x_r_p3 x_r_i) => (match x_r_p3 with | (Prod.mk x_r_m3 x_r_p4) => (match x_r_m3 with | r_mode.r_Shared => r_outcome2.r_Wrong2 | r_mode.r_Exclusive => (match (r_nth_error (x_r_m2 x_r_p4) x_r_i) with | (Option.some _) => (r_outcome2.r_More2 (r_config2.r_Run2 (r_put0 x_r_m2 x_r_p4 (r_set_at (x_r_m2 x_r_p4) x_r_i x_r_z4)) x_r_l x_r_k0 x_r_log)) | Option.none => r_outcome2.r_Wrong2)))) | Option.none => r_outcome2.r_Wrong2) | (r_op.r_Replace x_r_p3 x_r_xs1) => (r_outcome2.r_More2 (r_config2.r_Run2 (r_put0 x_r_m2 x_r_p3 x_r_xs1) x_r_l x_r_k0 x_r_log)))))
def r_run (x_r_fuel : Nat) (x_r_args3 : r_inputs) (x_r_c1 : r_config2) : r_outcome2 :=
  (match x_r_fuel with | Nat.zero => (r_outcome2.r_More2 x_r_c1) | (Nat.succ x_r_n0) => (match (r_advance2 x_r_args3 x_r_c1) with | (r_outcome2.r_More2 x_r_d2) => (r_run x_r_n0 x_r_args3 x_r_d2) | x_r_x15 => x_r_x15))
def r_root : r_place :=
  (Prod.mk 0 List.nil)
def r_xs0 : r_place :=
  (Prod.mk 0 (List.cons r_field.r_Fst List.nil))
def r_ys : r_place :=
  (Prod.mk 0 (List.cons r_field.r_Snd List.nil))
def r_d : r_context :=
  (r_context.r_Context (List.cons r_xs0 (List.cons r_ys List.nil)) r_empty_scope0)
def r_initial : r_heap := (fun _ => (List.cons (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XI r_positive.r_XH))) (List.cons (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XO (r_positive.r_XO r_positive.r_XH)))) List.nil)))
def r_execute (x_r_args3 : r_inputs) (x_r_ops : (List r_op)) : r_outcome2 :=
  (r_run (Nat.add (r_length x_r_ops) 1) x_r_args3 (r_config2.r_Run2 r_initial List.nil x_r_ops List.nil))
def r_two_reads : (List r_op) :=
  (List.cons (r_op.r_Bind r_mode.r_Shared r_xs0 0) (List.cons (r_op.r_Bind r_mode.r_Shared r_xs0 1) (List.cons (r_op.r_Copy 1) (List.cons (r_op.r_Copy 0) (List.cons r_op.r_End (List.cons r_op.r_End List.nil))))))
def r_stale : (List r_op) :=
  (List.cons (r_op.r_Bind r_mode.r_Shared r_xs0 0) (List.cons (r_op.r_Replace r_xs0 List.nil) (List.cons (r_op.r_Copy 0) (List.cons r_op.r_End List.nil))))
def r_siblings : (List r_op) :=
  (List.cons (r_op.r_Bind r_mode.r_Shared r_ys 0) (List.cons (r_op.r_Bind r_mode.r_Exclusive r_xs0 1) (List.cons (r_op.r_Store 0 (r_z.r_Zpos (r_positive.r_XO (r_positive.r_XI (r_positive.r_XO (r_positive.r_XI (r_positive.r_XO r_positive.r_XH))))))) (List.cons (r_op.r_Copy 0) (List.cons r_op.r_End (List.cons (r_op.r_Bind r_mode.r_Shared r_xs0 0) (List.cons (r_op.r_Copy 0) (List.cons r_op.r_End (List.cons (r_op.r_Replace r_xs0 List.nil) (List.cons (r_op.r_Copy 0) (List.cons r_op.r_End List.nil)))))))))))
def r_old : r_scope0 :=
  (r_extend0 r_empty_scope0 (r_lend_grant r_mode.r_Exclusive r_root List.nil))
def r_held : r_scope0 :=
  (r_protected r_empty_scope0 (List.cons (Prod.mk (Prod.mk r_mode.r_Shared r_xs0) 1) List.nil))
inductive r_jump  : Type where
  | r_Fall : Nat → r_jump
  | r_Break : r_value → r_jump
  | r_Continue : r_jump
  | r_Return : r_value → r_jump
inductive r_target  : Type where
  | r_Go : Nat → r_target
  | r_LeaveLoop : Nat → r_value → r_target
  | r_LeaveFn : r_value → r_target
inductive r_boundary  : Type where
  | r_Block : r_boundary
  | r_Iter : Nat → Nat → r_boundary
inductive r_region  (x_r_A : Type) : Type where
  | r_Region : r_boundary → r_loans → (List x_r_A) → (r_region x_r_A)
abbrev r_stack  (x_r_A : Type) := (List (r_region x_r_A))
def r_live {A1 : Type} (x_r_s0 : (r_stack A1)) : r_loans :=
  (match x_r_s0 with | List.nil => List.nil | (List.cons x_r_r1 x_r_rs) => (r_app (match x_r_r1 with | (r_region.r_Region _ x_r_held0 _) => x_r_held0) (r_live x_r_rs)))
def r_catches {A1 : Type} (x_r_r1 : (r_region A1)) (x_r_j : r_jump) : (Option r_target) :=
  (match x_r_j with | (r_jump.r_Fall x_r_pc) => (Option.some (r_target.r_Go x_r_pc)) | (r_jump.r_Break x_r_v2) => (match (match x_r_r1 with | (r_region.r_Region x_r_kind _ _) => x_r_kind) with | r_boundary.r_Block => Option.none | (r_boundary.r_Iter _ x_r_pc) => (Option.some (r_target.r_LeaveLoop x_r_pc x_r_v2))) | r_jump.r_Continue => (match (match x_r_r1 with | (r_region.r_Region x_r_kind _ _) => x_r_kind) with | r_boundary.r_Block => Option.none | (r_boundary.r_Iter x_r_pc _) => (Option.some (r_target.r_Go x_r_pc))) | (r_jump.r_Return _) => Option.none)
def r_split_exit {A1 : Type} (x_r_j : r_jump) (x_r_s0 : (r_stack A1)) : (Option (Prod (Prod (r_stack A1) (r_stack A1)) r_target)) :=
  (match x_r_s0 with | List.nil => (match x_r_j with | (r_jump.r_Return x_r_v2) => (Option.some (Prod.mk (Prod.mk List.nil List.nil) (r_target.r_LeaveFn x_r_v2))) | _ => Option.none) | (List.cons x_r_r1 x_r_rs) => (match (r_catches x_r_r1 x_r_j) with | (Option.some x_r_t) => (Option.some (Prod.mk (Prod.mk (List.cons x_r_r1 List.nil) x_r_rs) x_r_t)) | Option.none => (match (r_split_exit x_r_j x_r_rs) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_p4 x_r_t) => (match x_r_p4 with | (Prod.mk x_r_out x_r_keep) => (Option.some (Prod.mk (Prod.mk (List.cons x_r_r1 x_r_out) x_r_keep) x_r_t)))) | Option.none => Option.none)))
abbrev r_jobs  (x_r_A : Type) := (List (Prod r_loans x_r_A))
def r_drain {A1 : Type} (x_r_saved0 : r_loans) (x_r_out : (r_stack A1)) (x_r_keep : (r_stack A1)) : (r_jobs A1) :=
  (match x_r_out with | List.nil => List.nil | (List.cons x_r_r1 x_r_rs) => (r_app (r_map (fun x_r_a0 => (Prod.mk (r_app (r_live (r_app (List.cons x_r_r1 x_r_rs) x_r_keep)) x_r_saved0) x_r_a0)) (match x_r_r1 with | (r_region.r_Region _ _ x_r_actions) => x_r_actions)) (r_drain x_r_saved0 x_r_rs x_r_keep)))
def r_route {A1 : Type} (x_r_j : r_jump) (x_r_s0 : (r_stack A1)) (x_r_saved0 : r_loans) : (Option (Prod (Prod (r_jobs A1) (List (Prod r_mode r_place))) r_target)) :=
  (match (r_split_exit x_r_j x_r_s0) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_p4 x_r_t) => (match x_r_p4 with | (Prod.mk x_r_out x_r_keep) => (Option.some (Prod.mk (Prod.mk (r_drain x_r_saved0 x_r_out x_r_keep) (r_app (r_live x_r_keep) x_r_saved0)) x_r_t)))) | Option.none => Option.none)
def r_loan : r_loans :=
  (List.cons (Prod.mk r_mode.r_Shared (Prod.mk 0 List.nil)) List.nil)
def r_frames : (List (r_region Nat)) :=
  (List.cons (r_region.r_Region r_boundary.r_Block r_loan (List.cons 1 List.nil)) (List.cons (r_region.r_Region (r_boundary.r_Iter 4 5) List.nil (List.cons 2 List.nil)) (List.cons (r_region.r_Region (r_boundary.r_Iter 8 9) r_loan (List.cons 3 List.nil)) List.nil)))
inductive r_action  : Type where
  | r_ReadAt : r_place → r_action
  | r_TakeAt : r_place → r_action
  | r_SetInt : r_place → r_z → r_action
def r_register (x_r_body6 : (List r_action)) (x_r_r1 : (r_region r_action)) : (r_region r_action) :=
  (r_region.r_Region (match x_r_r1 with | (r_region.r_Region x_r_kind _ _) => x_r_kind) (match x_r_r1 with | (r_region.r_Region _ x_r_held0 _) => x_r_held0) (r_app x_r_body6 (match x_r_r1 with | (r_region.r_Region _ _ x_r_actions) => x_r_actions)))
def r_build (x_r_r1 : (r_region r_action)) (x_r_reached : (List (List r_action))) : (r_region r_action) :=
  (r_fold_left (fun x_r_acc x_r_body6 => (r_register x_r_body6 x_r_acc)) x_r_reached x_r_r1)
def r_perform (x_r_m2 : r_store) (x_r_job1 : (Prod r_loans r_action)) : (Option r_store) :=
  (match x_r_job1 with | (Prod.mk x_r_l x_r_a0) => (match x_r_a0 with | (r_action.r_ReadAt x_r_p3) => (r_option_map r_snd (r_eval x_r_m2 x_r_l (r_expr.r_CopyInt (r_access.r_Owner x_r_p3)))) | (r_action.r_TakeAt x_r_p3) => (r_option_map r_snd (r_eval x_r_m2 x_r_l (r_expr.r_Move x_r_p3))) | (r_action.r_SetInt x_r_p3 x_r_z4) => (r_write x_r_m2 x_r_l (r_access.r_Owner x_r_p3) (r_int_val x_r_z4))))
def r_execute0 (x_r_m2 : r_store) (x_r_work : (List (Prod r_loans r_action))) : (Option r_store) :=
  (match x_r_work with | List.nil => (Option.some x_r_m2) | (List.cons x_r_job1 x_r_rest) => (match (r_perform x_r_m2 x_r_job1) with | (Option.some x_r_n0) => (r_execute0 x_r_n0 x_r_rest) | Option.none => Option.none))
def r_leave (x_r_j : r_jump) (x_r_s0 : (r_stack r_action)) (x_r_saved0 : r_loans) (x_r_m2 : r_store) : (Option (Prod (Prod r_store (List (Prod r_mode r_place))) r_target)) :=
  (match (r_route x_r_j x_r_s0 x_r_saved0) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_p4 x_r_t) => (match x_r_p4 with | (Prod.mk x_r_work x_r_l) => (r_option_map (fun x_r_n0 => (Prod.mk (Prod.mk x_r_n0 x_r_l) x_r_t)) (r_execute0 x_r_m2 x_r_work)))) | Option.none => Option.none)
def r_p : r_place :=
  (Prod.mk 0 List.nil)
def r_m : r_store :=
  (List.cons (r_tree.r_Int (Option.some r_z.r_Z0)) List.nil)
def r_r : (r_region r_action) :=
  (r_build (r_region.r_Region (r_boundary.r_Iter 1 2) List.nil List.nil) (List.cons (List.cons (r_action.r_SetInt r_p (r_z.r_Zpos r_positive.r_XH)) List.nil) (List.cons (List.cons (r_action.r_SetInt r_p (r_z.r_Zpos (r_positive.r_XO r_positive.r_XH))) List.nil) List.nil)))
def r_writes (x_r_l : r_loans) : (r_region r_action) :=
  (r_register (List.cons (r_action.r_SetInt r_p (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XI r_positive.r_XH)))) List.nil) (r_region.r_Region r_boundary.r_Block x_r_l List.nil))
inductive r_cell  : Type where
  | r_Absent : r_cell
  | r_Leaf : Nat → r_cell
  | r_Pair0 : (Option Nat) → r_cell → r_cell → r_cell
def r_full (x_r_x15 : r_cell) : Bool :=
  (match x_r_x15 with | r_cell.r_Absent => false | (r_cell.r_Leaf _) => true | (r_cell.r_Pair0 _ x_r_l x_r_r1) => (match (r_full x_r_l) with | true => (r_full x_r_r1) | false => false))
def r_legal (x_r_x15 : r_cell) : Bool :=
  (match x_r_x15 with | (r_cell.r_Pair0 x_r_hook x_r_l x_r_r1) => (match x_r_hook with | (Option.some _) => (match (r_full x_r_l) with | true => (r_full x_r_r1) | false => false) | Option.none => (match (r_legal x_r_l) with | true => (r_legal x_r_r1) | false => false)) | _ => true)
inductive r_event  : Type where
  | r_User : Nat → r_event
  | r_Destroy : Nat → r_event
  | r_Retire : Nat → r_event
  | r_Evaluated : r_event
  | r_Install : r_event
def r_hook_events (x_r_h : (Option Nat)) : (List r_event) :=
  (match x_r_h with | (Option.some x_r_n0) => (List.cons (r_event.r_User x_r_n0) List.nil) | Option.none => List.nil)
def r_order (x_r_x15 : r_cell) : (List r_event) :=
  (match x_r_x15 with | r_cell.r_Absent => List.nil | (r_cell.r_Leaf x_r_n0) => (List.cons (r_event.r_Destroy x_r_n0) List.nil) | (r_cell.r_Pair0 x_r_h x_r_l x_r_r1) => (r_app (r_hook_events x_r_h) (r_app (r_order x_r_l) (r_order x_r_r1))))
abbrev r_binding  := (Prod Nat r_cell)
def r_binding_order (x_r_b0 : r_binding) : (List r_event) :=
  (r_app (r_order (r_snd x_r_b0)) (List.cons (r_event.r_Retire (r_fst x_r_b0)) List.nil))
def r_expected (x_r_bs : (List r_binding)) : (List r_event) :=
  (r_flat_map r_binding_order (r_rev x_r_bs))
inductive r_task  : Type where
  | r_Visit : r_cell → r_task
  | r_Emit : r_event → r_task
def r_push_binding (x_r_k0 : (List r_task)) (x_r_b0 : r_binding) : (List r_task) :=
  (List.cons (r_task.r_Visit (r_snd x_r_b0)) (List.cons (r_task.r_Emit (r_event.r_Retire (r_fst x_r_b0))) x_r_k0))
def r_schedule (x_r_bs : (List r_binding)) : (List r_task) :=
  (r_fold_left r_push_binding x_r_bs List.nil)
def r_tick (x_r_todo : (List r_task)) : (Option (Prod (List r_event) (List r_task))) :=
  (match x_r_todo with | List.nil => Option.none | (List.cons x_r_t x_r_k0) => (match x_r_t with | (r_task.r_Visit x_r_x15) => (match x_r_x15 with | r_cell.r_Absent => (Option.some (Prod.mk List.nil x_r_k0)) | (r_cell.r_Leaf x_r_n0) => (Option.some (Prod.mk (List.cons (r_event.r_Destroy x_r_n0) List.nil) x_r_k0)) | (r_cell.r_Pair0 x_r_h x_r_l x_r_r1) => (Option.some (Prod.mk (r_hook_events x_r_h) (List.cons (r_task.r_Visit x_r_l) (List.cons (r_task.r_Visit x_r_r1) x_r_k0))))) | (r_task.r_Emit x_r_e) => (Option.some (Prod.mk (List.cons x_r_e List.nil) x_r_k0))))
def r_nodes (x_r_x15 : r_cell) : Nat :=
  (match x_r_x15 with | (r_cell.r_Pair0 _ x_r_l x_r_r1) => (Nat.add (r_add (r_nodes x_r_l) (r_nodes x_r_r1)) 1) | _ => 1)
def r_cost (x_r_todo : (List r_task)) : Nat :=
  (match x_r_todo with | List.nil => 0 | (List.cons x_r_y8 x_r_k0) => (match x_r_y8 with | (r_task.r_Visit x_r_x15) => (r_add (r_nodes x_r_x15) (r_cost x_r_k0)) | (r_task.r_Emit _) => (Nat.add (r_cost x_r_k0) 1)))
def r_execute1 (x_r_fuel : Nat) (x_r_todo : (List r_task)) : (Option (List r_event)) :=
  (match x_r_todo with | List.nil => (Option.some List.nil) | (List.cons _ _) => (match x_r_fuel with | Nat.zero => Option.none | (Nat.succ x_r_n0) => (match (r_tick x_r_todo) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_out x_r_k0) => (r_option_map (r_app x_r_out) (r_execute1 x_r_n0 x_r_k0))) | Option.none => Option.none)))
def r_assign (x_r_rhs : (Option (Prod r_cell r_cell))) : (Option (Prod (List r_event) r_cell)) :=
  (match x_r_rhs with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_old1 x_r_new) => (match (match (r_legal x_r_old1) with | true => (r_full x_r_new) | false => false) with | true => (r_option_map (fun x_r_events => (Prod.mk (List.cons r_event.r_Evaluated (r_app x_r_events (List.cons r_event.r_Install List.nil))) x_r_new)) (r_execute1 (r_nodes x_r_old1) (List.cons (r_task.r_Visit x_r_old1) List.nil))) | false => Option.none)) | Option.none => Option.none)
def r_close_region (x_r_slots2 : (r_store → (List r_binding))) (x_r_m2 : r_store) (x_r_work : (List (Prod r_loans r_action))) : (Option (List r_event)) :=
  (match (r_execute0 x_r_m2 x_r_work) with | (Option.some x_r_n0) => (let x_r_bs := (x_r_slots2 x_r_n0); (match (r_forallb (fun x_r_b0 => (r_legal (r_snd x_r_b0))) x_r_bs) with | true => (r_execute1 (r_cost (r_schedule x_r_bs)) (r_schedule x_r_bs)) | false => Option.none)) | Option.none => Option.none)
def r_slots : (List (Prod Nat r_cell)) :=
  (List.cons (Prod.mk 0 (r_cell.r_Pair0 Option.none r_cell.r_Absent (r_cell.r_Leaf 3))) (List.cons (Prod.mk 1 (r_cell.r_Pair0 (Option.some 4) (r_cell.r_Leaf 5) (r_cell.r_Leaf 6))) List.nil))
def r_observe (x_r_m2 : r_store) : (List (Prod Nat r_cell)) :=
  (List.cons (Prod.mk 0 (match x_r_m2 with | List.nil => r_cell.r_Absent | (List.cons x_r_t _) => (match x_r_t with | (r_tree.r_Int x_r_o) => (match x_r_o with | (Option.some _) => (r_cell.r_Leaf 9) | Option.none => r_cell.r_Absent) | _ => r_cell.r_Absent))) List.nil)
inductive r_body  : Type where
  | r_Inspect : Nat → r_path → r_body
  | r_ChangeTo : Nat → r_path → r_z → r_body
  | r_Both : r_body → r_body → r_body
inductive r_use  : Type where
  | r_Call1 : r_use
  | r_ReadOwner : r_place → r_use
  | r_WriteOwner : r_place → r_z → r_use
  | r_SaveClosure : r_use
def r_p0 : r_place :=
  (Prod.mk 0 List.nil)
def r_cap : (List (Prod r_mode r_place)) :=
  (List.cons (Prod.mk r_mode.r_Exclusive r_p0) List.nil)
inductive r_reason  : Type where
  | r_Explicit : r_reason
  | r_Assertion : r_reason
  | r_BadIndex : r_n → Nat → r_reason
  | r_HookPanic : Nat → r_reason
inductive r_instruction  : Type where
  | r_Raise : r_instruction
  | r_Assert : Bool → r_instruction
  | r_CheckIndex : Nat → Nat → r_instruction
  | r_Cleanup : r_loans → r_action → r_instruction
  | r_DropEvent : r_event → r_instruction
inductive r_result0  : Type where
  | r_Resume : r_store → (List r_event) → r_result0
  | r_Aborted : r_reason → (List r_event) → r_result0
  | r_Stuck : r_result0
def r_one (x_r_fails : (Nat → Bool)) (x_r_m2 : r_store) (x_r_log : (List r_event)) (x_r_op1 : r_instruction) : r_result0 :=
  (match x_r_op1 with | r_instruction.r_Raise => (r_result0.r_Aborted r_reason.r_Explicit x_r_log) | (r_instruction.r_Assert x_r_condition) => (match x_r_condition with | true => (r_result0.r_Resume x_r_m2 x_r_log) | false => (r_result0.r_Aborted r_reason.r_Assertion x_r_log)) | (r_instruction.r_CheckIndex x_r_i x_r_n0) => (match (r_ltb x_r_i x_r_n0) with | true => (r_result0.r_Resume x_r_m2 x_r_log) | false => (r_result0.r_Aborted (r_reason.r_BadIndex (r_of_nat x_r_i) x_r_n0) x_r_log)) | (r_instruction.r_Cleanup x_r_l x_r_a0) => (match (r_perform x_r_m2 (Prod.mk x_r_l x_r_a0)) with | (Option.some x_r_n0) => (r_result0.r_Resume x_r_n0 x_r_log) | Option.none => r_result0.r_Stuck) | (r_instruction.r_DropEvent x_r_e) => (let x_r_next0 := (r_app x_r_log (List.cons x_r_e List.nil)); (match x_r_e with | (r_event.r_User x_r_id) => (match (x_r_fails x_r_id) with | true => (r_result0.r_Aborted (r_reason.r_HookPanic x_r_id) x_r_next0) | false => (r_result0.r_Resume x_r_m2 x_r_next0)) | _ => (r_result0.r_Resume x_r_m2 x_r_next0))))
def r_execute2 (x_r_fails : (Nat → Bool)) (x_r_ops : (List r_instruction)) (x_r_state0 : r_result0) : r_result0 :=
  (match x_r_ops with | List.nil => x_r_state0 | (List.cons x_r_op1 x_r_rest) => (match x_r_state0 with | (r_result0.r_Resume x_r_m2 x_r_log) => (r_execute2 x_r_fails x_r_rest (r_one x_r_fails x_r_m2 x_r_log x_r_op1)) | _ => x_r_state0))
def r_index_exit (x_r_m2 : r_store) (x_r_log : (List r_event)) (x_r_r1 : r_outcome2) : r_result0 :=
  (match x_r_r1 with | (r_outcome2.r_Done2 _ _) => (r_result0.r_Resume x_r_m2 x_r_log) | (r_outcome2.r_Bounds _ x_r_i x_r_n0 _) => (r_result0.r_Aborted (r_reason.r_BadIndex (r_of_nat x_r_i) x_r_n0) x_r_log) | _ => r_result0.r_Stuck)
def r_start2 : r_result0 :=
  (r_result0.r_Resume List.nil List.nil)
def r_pending : r_instruction :=
  (r_instruction.r_Cleanup List.nil (r_action.r_TakeAt (Prod.mk 0 List.nil)))
def r_slots0 : (List (Prod Nat r_cell)) :=
  (List.cons (Prod.mk 0 (r_cell.r_Leaf 1)) (List.cons (Prod.mk 1 (r_cell.r_Pair0 (Option.some 2) (r_cell.r_Leaf 3) (r_cell.r_Leaf 4))) List.nil))
def r_clean : (List r_instruction) :=
  (r_map (fun x_r_x15 => (r_instruction.r_DropEvent x_r_x15)) (r_expected r_slots0))
inductive r_job  : Type where
  | r_OwnerOp : r_action → r_job
  | r_Fail : r_job
  | r_Assert0 : Bool → r_job
  | r_Bounds0 : Nat → Nat → r_job
  | r_Hook : Nat → r_job
abbrev r_frames0  := (r_stack r_job)
def r_instruction0 (x_r_l : r_loans) (x_r_a0 : r_job) : r_instruction :=
  (match x_r_a0 with | (r_job.r_OwnerOp x_r_op1) => (r_instruction.r_Cleanup x_r_l x_r_op1) | r_job.r_Fail => r_instruction.r_Raise | (r_job.r_Assert0 x_r_b0) => (r_instruction.r_Assert x_r_b0) | (r_job.r_Bounds0 x_r_i x_r_n0) => (r_instruction.r_CheckIndex x_r_i x_r_n0) | (r_job.r_Hook x_r_id) => (r_instruction.r_DropEvent (r_event.r_User x_r_id)))
def r_pending0 (x_r_out : (r_stack r_job)) (x_r_keep : (r_stack r_job)) : (List r_instruction) :=
  (r_map (fun x_r_j => (r_instruction0 (r_fst x_r_j) (r_snd x_r_j))) (r_drain List.nil x_r_out x_r_keep))
inductive r_edge  : Type where
  | r_FallTo : Nat → r_edge
  | r_Again : r_edge
  | r_Give : r_expr → r_edge
  | r_StopLoop : r_expr → r_edge
def r_operand (x_r_j : r_edge) : r_expr :=
  (match x_r_j with | (r_edge.r_Give x_r_e) => x_r_e | (r_edge.r_StopLoop x_r_e) => x_r_e | _ => (r_expr.r_Lit r_unit_val))
def r_signal (x_r_j : r_edge) (x_r_v2 : r_value) : r_jump :=
  (match x_r_j with | (r_edge.r_FallTo x_r_p3) => (r_jump.r_Fall x_r_p3) | r_edge.r_Again => r_jump.r_Continue | (r_edge.r_Give _) => (r_jump.r_Return x_r_v2) | (r_edge.r_StopLoop _) => (r_jump.r_Break x_r_v2))
inductive r_node  : Type where
  | r_Discard1 : r_expr → Nat → r_node
  | r_StoreAt : r_access → r_expr → Nat → r_node
  | r_Branch : r_expr → Nat → Nat → r_node
  | r_Enter : r_boundary → Nat → r_node
  | r_Lend1 : r_mode → r_place → Nat → r_node
  | r_Defer : (List r_job) → Nat → r_node
  | r_Perform : r_job → Nat → r_node
  | r_Jump : r_edge → r_node
inductive r_program1  : Type where
  | r_Program1 : (Nat → (Option r_node)) → (Nat → (Option (Prod r_access Nat))) → r_program1
def r_push0 (x_r_body6 : (List r_job)) (x_r_r1 : (r_region r_job)) : (r_region r_job) :=
  (r_region.r_Region (match x_r_r1 with | (r_region.r_Region x_r_kind _ _) => x_r_kind) (match x_r_r1 with | (r_region.r_Region _ x_r_held0 _) => x_r_held0) (r_app x_r_body6 (match x_r_r1 with | (r_region.r_Region _ _ x_r_actions) => x_r_actions)))
abbrev r_trace  := (List r_event)
inductive r_control1  : Type where
  | r_At : Nat → r_frames0 → r_control1
  | r_Drain : (List r_instruction) → r_frames0 → r_target → r_control1
inductive r_state  : Type where
  | r_State : r_store → r_trace → r_control1 → r_state
inductive r_outcome3  : Type where
  | r_More3 : r_state → r_outcome3
  | r_Done3 : r_value → r_store → r_trace → r_outcome3
  | r_Abort : r_reason → r_store → r_trace → r_outcome3
  | r_Wrong3 : r_outcome3
def r_resume_job (x_r_fails : (Nat → Bool)) (x_r_op1 : r_instruction) (x_r_m2 : r_store) (x_r_log : (List r_event)) (x_r_k0 : r_control1) : r_outcome3 :=
  (match (r_one x_r_fails x_r_m2 x_r_log x_r_op1) with | (r_result0.r_Resume x_r_n0 x_r_t) => (r_outcome3.r_More3 (r_state.r_State x_r_n0 x_r_t x_r_k0)) | (r_result0.r_Aborted x_r_r1 x_r_t) => (r_outcome3.r_Abort x_r_r1 x_r_m2 x_r_t) | r_result0.r_Stuck => r_outcome3.r_Wrong3)
def r_deliver (x_r_g6 : r_program1) (x_r_m2 : r_store) (x_r_log : r_trace) (x_r_s0 : r_frames0) (x_r_t : r_target) : r_outcome3 :=
  (match x_r_t with | (r_target.r_Go x_r_p3) => (r_outcome3.r_More3 (r_state.r_State x_r_m2 x_r_log (r_control1.r_At x_r_p3 x_r_s0))) | (r_target.r_LeaveLoop x_r_p3 x_r_v2) => (match (match x_r_g6 with | (r_program1.r_Program1 _ x_r_receive) => (x_r_receive x_r_p3)) with | (Option.some x_r_p4) => (match x_r_p4 with | (Prod.mk x_r_a0 x_r_q) => (match (r_write x_r_m2 (r_live x_r_s0) x_r_a0 x_r_v2) with | (Option.some x_r_n0) => (r_outcome3.r_More3 (r_state.r_State x_r_n0 x_r_log (r_control1.r_At x_r_q x_r_s0))) | Option.none => r_outcome3.r_Wrong3)) | Option.none => r_outcome3.r_Wrong3) | (r_target.r_LeaveFn x_r_v2) => (match x_r_s0 with | List.nil => (r_outcome3.r_Done3 x_r_v2 x_r_m2 x_r_log) | (List.cons _ _) => r_outcome3.r_Wrong3))
def r_dispatch (x_r_fails : (Nat → Bool)) (x_r_op1 : r_node) (x_r_m2 : r_store) (x_r_log : r_trace) (x_r_s0 : r_frames0) : r_outcome3 :=
  (let x_r_l := (r_live x_r_s0); (let x_r_go := (fun x_r_n0 x_r_p3 x_r_rs => (r_outcome3.r_More3 (r_state.r_State x_r_n0 x_r_log (r_control1.r_At x_r_p3 x_r_rs)))); (match x_r_op1 with | (r_node.r_Discard1 x_r_e x_r_q) => (match (r_eval x_r_m2 x_r_l x_r_e) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk _ x_r_n0) => (x_r_go x_r_n0 x_r_q x_r_s0)) | Option.none => r_outcome3.r_Wrong3) | (r_node.r_StoreAt x_r_a0 x_r_e x_r_q) => (match (r_eval x_r_m2 x_r_l x_r_e) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_v2 x_r_n0) => (match (r_write x_r_n0 x_r_l x_r_a0 x_r_v2) with | (Option.some x_r_p4) => (x_r_go x_r_p4 x_r_q x_r_s0) | Option.none => r_outcome3.r_Wrong3)) | Option.none => r_outcome3.r_Wrong3) | (r_node.r_Branch x_r_e x_r_y8 x_r_n0) => (match (r_eval x_r_m2 x_r_l x_r_e) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_v2 x_r_n1) => (match x_r_v2 with | (r_tree.r_Int x_r_z4) => (x_r_go x_r_n1 (match (r_eqb2 x_r_z4 r_z.r_Z0) with | true => x_r_n0 | false => x_r_y8) x_r_s0) | _ => r_outcome3.r_Wrong3)) | Option.none => r_outcome3.r_Wrong3) | (r_node.r_Enter x_r_b0 x_r_q) => (x_r_go x_r_m2 x_r_q (List.cons (r_region.r_Region x_r_b0 List.nil List.nil) x_r_s0)) | (r_node.r_Lend1 x_r_m3 x_r_p3 x_r_q) => (match (r_clear_of (r_borrow_intent x_r_m3) x_r_p3 x_r_l) with | true => (match (r_load x_r_m2 x_r_p3) with | (Option.some _) => (x_r_go x_r_m2 x_r_q (List.cons (r_region.r_Region r_boundary.r_Block (List.cons (Prod.mk x_r_m3 x_r_p3) List.nil) List.nil) x_r_s0)) | Option.none => r_outcome3.r_Wrong3) | false => r_outcome3.r_Wrong3) | (r_node.r_Defer x_r_body6 x_r_q) => (match x_r_s0 with | List.nil => r_outcome3.r_Wrong3 | (List.cons x_r_r1 x_r_rs) => (x_r_go x_r_m2 x_r_q (List.cons (r_push0 x_r_body6 x_r_r1) x_r_rs))) | (r_node.r_Perform x_r_a0 x_r_q) => (r_resume_job x_r_fails (r_instruction0 x_r_l x_r_a0) x_r_m2 x_r_log (r_control1.r_At x_r_q x_r_s0)) | (r_node.r_Jump x_r_j) => (match (r_eval x_r_m2 x_r_l (r_operand x_r_j)) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_v2 x_r_n0) => (match (r_split_exit (r_signal x_r_j x_r_v2) x_r_s0) with | (Option.some x_r_p4) => (match x_r_p4 with | (Prod.mk x_r_p5 x_r_t) => (match x_r_p5 with | (Prod.mk x_r_out x_r_keep) => (r_outcome3.r_More3 (r_state.r_State x_r_n0 x_r_log (r_control1.r_Drain (r_pending0 x_r_out x_r_keep) x_r_keep x_r_t))))) | Option.none => r_outcome3.r_Wrong3)) | Option.none => r_outcome3.r_Wrong3))))
def r_advance3 (x_r_g6 : r_program1) (x_r_fails : (Nat → Bool)) (x_r_c1 : r_state) : r_outcome3 :=
  (let x_r_m2 := (match x_r_c1 with | (r_state.r_State x_r_cells0 _ _) => x_r_cells0); (let x_r_log := (match x_r_c1 with | (r_state.r_State _ x_r_events _) => x_r_events); (match (match x_r_c1 with | (r_state.r_State _ _ x_r_point) => x_r_point) with | (r_control1.r_At x_r_p3 x_r_s0) => (match (match x_r_g6 with | (r_program1.r_Program1 x_r_code0 _) => (x_r_code0 x_r_p3)) with | (Option.some x_r_op1) => (r_dispatch x_r_fails x_r_op1 x_r_m2 x_r_log x_r_s0) | Option.none => r_outcome3.r_Wrong3) | (r_control1.r_Drain x_r_work x_r_keep x_r_t) => (match x_r_work with | List.nil => (r_deliver x_r_g6 x_r_m2 x_r_log x_r_keep x_r_t) | (List.cons x_r_op1 x_r_rest) => (r_resume_job x_r_fails x_r_op1 x_r_m2 x_r_log (r_control1.r_Drain x_r_rest x_r_keep x_r_t))))))
def r_observe0 (x_r_fuel : Nat) (x_r_g6 : r_program1) (x_r_fails : (Nat → Bool)) (x_r_c1 : r_state) : (Option r_outcome3) :=
  (match x_r_fuel with | Nat.zero => Option.none | (Nat.succ x_r_n0) => (match (r_advance3 x_r_g6 x_r_fails x_r_c1) with | (r_outcome3.r_More3 x_r_d2) => (r_observe0 x_r_n0 x_r_g6 x_r_fails x_r_d2) | x_r_x15 => (Option.some x_r_x15)))
def r_p1 : r_place :=
  (Prod.mk 0 List.nil)
def r_owner : r_access :=
  (r_access.r_Owner r_p1)
def r_view : r_expr :=
  (r_expr.r_CopyInt (r_access.r_Via 0 List.nil))
def r_set_to (x_r_z4 : r_z) : r_job :=
  (r_job.r_OwnerOp (r_action.r_SetInt r_p1 x_r_z4))
def r_read : r_job :=
  (r_job.r_OwnerOp (r_action.r_ReadAt r_p1))
def r_loop : r_boundary :=
  (r_boundary.r_Iter 0 6)
def r_sample (x_r_inner1 : r_job) : r_program1 :=
  (r_program1.r_Program1 (fun x_r_pc => (match x_r_pc with | Nat.zero => (Option.some (r_node.r_Enter r_loop 1)) | (Nat.succ x_r_n0) => (match x_r_n0 with | Nat.zero => (Option.some (r_node.r_Defer (List.cons (r_set_to (r_z.r_Zpos (r_positive.r_XO r_positive.r_XH))) List.nil) 2)) | (Nat.succ x_r_n1) => (match x_r_n1 with | Nat.zero => (Option.some (r_node.r_Lend1 r_mode.r_Shared r_p1 3)) | (Nat.succ x_r_n2) => (match x_r_n2 with | Nat.zero => (Option.some (r_node.r_Defer (List.cons x_r_inner1 List.nil) 4)) | (Nat.succ x_r_n3) => (match x_r_n3 with | Nat.zero => (Option.some (r_node.r_Branch r_view 6 5)) | (Nat.succ x_r_n4) => (match x_r_n4 with | Nat.zero => (Option.some (r_node.r_Jump r_edge.r_Again)) | (Nat.succ x_r_n5) => (match x_r_n5 with | Nat.zero => (Option.some (r_node.r_Jump (r_edge.r_StopLoop r_view))) | (Nat.succ x_r_n6) => (match x_r_n6 with | Nat.zero => (Option.some (r_node.r_Enter r_boundary.r_Block 8)) | (Nat.succ x_r_n7) => (match x_r_n7 with | Nat.zero => (Option.some (r_node.r_Defer (List.cons (r_set_to (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XO (r_positive.r_XO r_positive.r_XH))))) List.nil) 9)) | (Nat.succ x_r_n8) => (match x_r_n8 with | Nat.zero => (Option.some (r_node.r_Defer (List.cons (r_job.r_Hook 3) List.nil) 10)) | (Nat.succ x_r_n9) => (match x_r_n9 with | Nat.zero => (Option.some (r_node.r_Jump (r_edge.r_Give (r_expr.r_Move r_p1)))) | (Nat.succ _) => Option.none)))))))))))) (fun x_r_pc => (match x_r_pc with | Nat.zero => Option.none | (Nat.succ x_r_n0) => (match x_r_n0 with | Nat.zero => Option.none | (Nat.succ x_r_n1) => (match x_r_n1 with | Nat.zero => Option.none | (Nat.succ x_r_n2) => (match x_r_n2 with | Nat.zero => Option.none | (Nat.succ x_r_n3) => (match x_r_n3 with | Nat.zero => Option.none | (Nat.succ x_r_n4) => (match x_r_n4 with | Nat.zero => Option.none | (Nat.succ x_r_n5) => (match x_r_n5 with | Nat.zero => (Option.some (Prod.mk r_owner 7)) | (Nat.succ _) => Option.none)))))))))
def r_cell0 (x_r_z4 : r_z) : r_store :=
  (List.cons (r_tree.r_Int (Option.some x_r_z4)) List.nil)
def r_start3 (x_r_z4 : r_z) : r_state :=
  (r_state.r_State (r_cell0 x_r_z4) List.nil (r_control1.r_At 0 List.nil))
def r_conditional : r_program1 :=
  (r_program1.r_Program1 (fun x_r_pc => (match x_r_pc with | Nat.zero => (Option.some (r_node.r_Enter r_boundary.r_Block 1)) | (Nat.succ x_r_n0) => (match x_r_n0 with | Nat.zero => (Option.some (r_node.r_Branch (r_expr.r_CopyInt r_owner) 2 3)) | (Nat.succ x_r_n1) => (match x_r_n1 with | Nat.zero => (Option.some (r_node.r_Defer (List.cons (r_set_to (r_z.r_Zpos (r_positive.r_XO (r_positive.r_XO (r_positive.r_XO r_positive.r_XH))))) List.nil) 3)) | (Nat.succ x_r_n2) => (match x_r_n2 with | Nat.zero => (Option.some (r_node.r_Jump (r_edge.r_FallTo 4))) | (Nat.succ x_r_n3) => (match x_r_n3 with | Nat.zero => (Option.some (r_node.r_Jump (r_edge.r_Give (r_expr.r_CopyInt r_owner)))) | (Nat.succ _) => Option.none)))))) (fun _ => Option.none))
def r_stale0 : r_program1 :=
  (r_program1.r_Program1 (fun x_r_pc => (match x_r_pc with | Nat.zero => (Option.some (r_node.r_Enter r_boundary.r_Block 1)) | (Nat.succ x_r_n0) => (match x_r_n0 with | Nat.zero => (Option.some (r_node.r_Defer (List.cons r_read List.nil) 2)) | (Nat.succ x_r_n1) => (match x_r_n1 with | Nat.zero => (Option.some (r_node.r_Jump (r_edge.r_Give (r_expr.r_Move r_p1)))) | (Nat.succ _) => Option.none)))) (fun _ => Option.none))
def r_none (_ : Nat) : Bool :=
  false
def r_prog (x_r_c1 : (Nat → (Option r_node))) : r_program1 :=
  (r_program1.r_Program1 x_r_c1 (fun _ => Option.none))
inductive r_origin  : Type where
  | r_Scalar : r_origin
  | r_Loan : r_place → r_origin
  deriving DecidableEq
inductive r_op0  : Type where
  | r_Bind0 : Nat → r_origin → r_op0
  | r_AssignView : Nat → Nat → r_op0
  | r_Last : Nat → r_op0
  | r_Use : Nat → r_op0
  | r_Write : r_place → r_op0
  | r_Pass : r_op0
  | r_Unknown : r_op0
abbrev r_env  := (List (Prod Nat r_origin))
def r_lookup0 (x_r_n0 : Nat) (x_r_e : r_env) : (Option r_origin) :=
  (match x_r_e with | List.nil => Option.none | (List.cons x_r_p3 x_r_rest) => (match x_r_p3 with | (Prod.mk x_r_k0 x_r_o) => (match (r_eqb0 x_r_n0 x_r_k0) with | true => (Option.some x_r_o) | false => (r_lookup0 x_r_n0 x_r_rest))))
def r_forget (x_r_n0 : Nat) (x_r_e : r_env) : (List (Prod Nat r_origin)) :=
  (r_filter (fun x_r_b0 => (r_negb (r_eqb0 x_r_n0 (r_fst x_r_b0)))) x_r_e)
def r_insert (x_r_n0 : Nat) (x_r_o : r_origin) (x_r_e : r_env) : r_env :=
  (match x_r_e with | List.nil => (List.cons (Prod.mk x_r_n0 x_r_o) List.nil) | (List.cons x_r_p3 x_r_rest) => (match x_r_p3 with | (Prod.mk x_r_k0 x_r_v2) => (match (r_ltb x_r_n0 x_r_k0) with | true => (List.cons (Prod.mk x_r_n0 x_r_o) x_r_e) | false => (List.cons (Prod.mk x_r_k0 x_r_v2) (r_insert x_r_n0 x_r_o x_r_rest)))))
def r_bind (x_r_n0 : Nat) (x_r_o : r_origin) (x_r_e : r_env) : r_env :=
  (r_insert x_r_n0 x_r_o (r_forget x_r_n0 x_r_e))
def r_excludes (x_r_p3 : r_place) (x_r_o : r_origin) : Bool :=
  (match x_r_o with | r_origin.r_Scalar => true | (r_origin.r_Loan x_r_q) => (r_negb (r_overlaps x_r_p3 x_r_q)))
def r_transfer (x_r_e : r_env) (x_r_op1 : r_op0) : (Option r_env) :=
  (match x_r_op1 with | (r_op0.r_Bind0 x_r_n0 x_r_o) => (Option.some (r_bind x_r_n0 x_r_o x_r_e)) | (r_op0.r_AssignView x_r_n0 x_r_k0) => (r_option_map (fun x_r_o => (r_bind x_r_n0 x_r_o x_r_e)) (r_lookup0 x_r_k0 x_r_e)) | (r_op0.r_Last x_r_n0) => (Option.some (r_forget x_r_n0 x_r_e)) | (r_op0.r_Use x_r_n0) => (match (r_lookup0 x_r_n0 x_r_e) with | (Option.some _) => (Option.some x_r_e) | Option.none => Option.none) | (r_op0.r_Write x_r_p3) => (match (r_forallb (fun x_r_b0 => (r_excludes x_r_p3 (r_snd x_r_b0))) x_r_e) with | true => (Option.some x_r_e) | false => Option.none) | r_op0.r_Pass => (Option.some x_r_e) | r_op0.r_Unknown => Option.none)
abbrev r_clock  := (r_place → Nat)
abbrev r_values  := (Nat → (Option (Prod r_origin Nat)))
def r_stamp (x_r_c1 : r_clock) (x_r_o : r_origin) : Nat :=
  (match x_r_o with | r_origin.r_Scalar => 0 | (r_origin.r_Loan x_r_p3) => (x_r_c1 x_r_p3))
def r_bump : (r_clock → (r_place → r_clock)) := (fun x_r_c1 x_r_p3 x_r_q => (match (r_overlaps x_r_p3 x_r_q) with | true => (Nat.add (x_r_c1 x_r_q) 1) | false => (x_r_c1 x_r_q)))
def r_set : (r_values → (Nat → ((Prod r_origin Nat) → r_values))) := (fun x_r_v2 x_r_n0 x_r_v3 x_r_k0 => (match (r_eqb0 x_r_k0 x_r_n0) with | true => (Option.some x_r_v3) | false => (x_r_v2 x_r_k0)))
def r_run_edge (x_r_c1 : r_clock) (x_r_v2 : r_values) (x_r_a0 : r_op0) : (Option (Prod r_clock r_values)) :=
  (match x_r_a0 with | (r_op0.r_Bind0 x_r_n0 x_r_o) => (Option.some (Prod.mk x_r_c1 (r_set x_r_v2 x_r_n0 (Prod.mk x_r_o (r_stamp x_r_c1 x_r_o))))) | (r_op0.r_AssignView x_r_n0 x_r_k0) => (r_option_map (fun x_r_v3 => (Prod.mk x_r_c1 (r_set x_r_v2 x_r_n0 x_r_v3))) (x_r_v2 x_r_k0)) | (r_op0.r_Use x_r_n0) => (match (x_r_v2 x_r_n0) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_o x_r_t) => (match (r_eqb0 x_r_t (r_stamp x_r_c1 x_r_o)) with | true => (Option.some (Prod.mk x_r_c1 x_r_v2)) | false => Option.none)) | Option.none => Option.none) | (r_op0.r_Write x_r_p3) => (Option.some (Prod.mk (r_bump x_r_c1 x_r_p3) x_r_v2)) | r_op0.r_Unknown => Option.none | _ => (Option.some (Prod.mk x_r_c1 x_r_v2)))
def r_run0 (x_r_c1 : r_clock) (x_r_v2 : r_values) (x_r_xs1 : (List r_op0)) : (Option (Prod r_clock r_values)) :=
  (match x_r_xs1 with | List.nil => (Option.some (Prod.mk x_r_c1 x_r_v2)) | (List.cons x_r_a0 x_r_rest) => (match (r_run_edge x_r_c1 x_r_v2 x_r_a0) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_d2 x_r_w) => (r_run0 x_r_d2 x_r_w x_r_rest)) | Option.none => Option.none))
def r_root0 : r_place :=
  (Prod.mk 0 List.nil)
def r_field0 : r_place :=
  (Prod.mk 0 (List.cons r_field.r_Fst List.nil))
abbrev r_graph  := (Nat → (Option (List (Prod r_op0 Nat))))
def r_x : r_place :=
  (Prod.mk 0 List.nil)
def r_slot (x_r_o : r_origin) : r_env :=
  (List.cons (Prod.mk 0 x_r_o) List.nil)
abbrev r_code  := (List (List (Prod r_op0 Nat)))
def r_graph_of : (r_code → r_graph) :=
  r_nth_error
abbrev r_row  := (Prod Nat r_env)
abbrev r_table1  := (List r_row)
def r_row_eq (x y : r_row) : r_sumbool :=
  if x = y then .r_Left else .r_Right
def r_present (x_r_t : r_table1) (x_r_p3 : Nat) (x_r_e : r_env) : Bool :=
  (match (r_in_dec r_row_eq (Prod.mk x_r_p3 x_r_e) x_r_t) with | r_sumbool.r_Left => true | r_sumbool.r_Right => false)
def r_edge_ok (x_r_t : r_table1) (x_r_e : r_env) (x_r_e0 : (Prod r_op0 Nat)) : Bool :=
  (match (r_transfer x_r_e (r_fst x_r_e0)) with | (Option.some x_r_f10) => (r_present x_r_t (r_snd x_r_e0) x_r_f10) | Option.none => false)
def r_row_ok (x_r_g6 : r_code) (x_r_post : (r_env → Bool)) (x_r_t : r_table1) (x_r_r1 : r_row) : Bool :=
  (match (r_graph_of x_r_g6 (r_fst x_r_r1)) with | (Option.some x_r_es) => (match x_r_es with | List.nil => (x_r_post (r_snd x_r_r1)) | (List.cons _ _) => (r_forallb (r_edge_ok x_r_t (r_snd x_r_r1)) x_r_es)) | Option.none => false)
def r_validate (x_r_g6 : r_code) (x_r_entry : Nat) (x_r_post : (r_env → Bool)) (x_r_t : r_table1) : Bool :=
  (match (r_present x_r_t x_r_entry List.nil) with | true => (r_forallb (r_row_ok x_r_g6 x_r_post x_r_t) x_r_t) | false => false)
def r_p2 : r_place :=
  (Prod.mk 0 List.nil)
def r_loan0 : r_origin :=
  (r_origin.r_Loan r_p2)
def r_clean0 (x_r_e : r_env) : Bool :=
  (match x_r_e with | List.nil => true | (List.cons _ _) => false)
def r_choices : r_code :=
  (List.cons (List.cons (Prod.mk (r_op0.r_Bind0 0 r_origin.r_Scalar) 1) (List.cons (Prod.mk (r_op0.r_Bind0 0 r_loan0) 1) List.nil)) (List.cons (List.cons (Prod.mk (r_op0.r_Use 0) 1) (List.cons (Prod.mk (r_op0.r_Last 0) 2) List.nil)) (List.cons (List.cons (Prod.mk (r_op0.r_Write r_p2) 3) List.nil) (List.cons List.nil List.nil))))
def r_rows : r_table1 :=
  (List.cons (Prod.mk 0 List.nil) (List.cons (Prod.mk 1 (List.cons (Prod.mk 0 r_origin.r_Scalar) List.nil)) (List.cons (Prod.mk 1 (List.cons (Prod.mk 0 r_loan0) List.nil)) (List.cons (Prod.mk 2 List.nil) (List.cons (Prod.mk 3 List.nil) List.nil)))))
def r_next_row (x_r_e : r_env) (x_r_edge0 : (Prod r_op0 Nat)) : r_table1 :=
  (match (r_transfer x_r_e (r_fst x_r_edge0)) with | (Option.some x_r_f10) => (List.cons (Prod.mk (r_snd x_r_edge0) x_r_f10) List.nil) | Option.none => List.nil)
def r_successors (x_r_g6 : r_code) (x_r_r1 : r_row) : (List r_row) :=
  (match (r_graph_of x_r_g6 (r_fst x_r_r1)) with | (Option.some x_r_es) => (r_flat_map (r_next_row (r_snd x_r_r1)) x_r_es) | Option.none => List.nil)
def r_frontier (x_r_g6 : r_code) (x_r_t : r_table1) : (Option (Prod Nat r_env)) :=
  (r_find (fun x_r_r1 => (r_negb (r_present x_r_t (r_fst x_r_r1) (r_snd x_r_r1)))) (r_flat_map (r_successors x_r_g6) x_r_t))
def r_explore (x_r_fuel : Nat) (x_r_g6 : r_code) (x_r_t : r_table1) : (Option r_table1) :=
  (match (r_frontier x_r_g6 x_r_t) with | (Option.some x_r_r1) => (match x_r_fuel with | Nat.zero => Option.none | (Nat.succ x_r_n0) => (r_explore x_r_n0 x_r_g6 (List.cons x_r_r1 x_r_t))) | Option.none => (Option.some x_r_t))
inductive r_answer  : Type where
  | r_Accepted : r_table1 → r_answer
  | r_Rejected : r_answer
  | r_Exhausted : r_answer
def r_generate (x_r_fuel : Nat) (x_r_g6 : r_code) (x_r_entry : Nat) (x_r_post : (r_env → Bool)) : r_answer :=
  (match (r_explore x_r_fuel x_r_g6 (List.cons (Prod.mk x_r_entry List.nil) List.nil)) with | (Option.some x_r_t) => (match (r_validate x_r_g6 x_r_entry x_r_post x_r_t) with | true => (r_answer.r_Accepted x_r_t) | false => r_answer.r_Rejected) | Option.none => r_answer.r_Exhausted)
def r_bad_join : r_code :=
  (List.cons (List.cons (Prod.mk (r_op0.r_Bind0 0 r_origin.r_Scalar) 1) (List.cons (Prod.mk (r_op0.r_Bind0 0 r_loan0) 1) List.nil)) (List.cons (List.cons (Prod.mk (r_op0.r_Write r_p2) 2) List.nil) (List.cons List.nil List.nil)))
def r_diamonds (x_r_n0 : Nat) (x_r_p3 : Nat) : r_code :=
  (match x_r_n0 with | Nat.zero => (List.cons List.nil List.nil) | (Nat.succ x_r_k0) => (let x_r_a0 := (r_op0.r_Bind0 x_r_p3 r_origin.r_Scalar); (let x_r_b0 := (r_op0.r_Bind0 (Nat.add x_r_p3 1) r_origin.r_Scalar); (List.cons (List.cons (Prod.mk x_r_a0 (r_add x_r_p3 1)) (List.cons (Prod.mk x_r_b0 (r_add x_r_p3 2)) List.nil)) (List.cons (List.cons (Prod.mk x_r_b0 (r_add x_r_p3 3)) List.nil) (List.cons (List.cons (Prod.mk x_r_a0 (r_add x_r_p3 3)) List.nil) (List.cons (List.cons (Prod.mk r_op0.r_Pass (r_add x_r_p3 4)) List.nil) (r_diamonds x_r_k0 (r_add x_r_p3 4)))))))))
def r_count (x_r_n0 : Nat) : (Option Nat) :=
  (match (r_generate (r_mul 4 x_r_n0) (r_diamonds x_r_n0 0) 0 (fun _ => true)) with | (r_answer.r_Accepted x_r_t) => (Option.some (r_length x_r_t)) | _ => Option.none)
inductive r_effect  (x_r_K : Type) : Type where
  | r_Bad : (r_effect x_r_K)
  | r_Next2 : x_r_K → (r_effect x_r_K)
  | r_ReadAtom : r_layout → r_scope0 → r_expr → (r_value → x_r_K) → (r_effect x_r_K)
  | r_Write0 : r_layout → r_scope0 → r_access → r_value → x_r_K → (r_effect x_r_K)
  | r_Retire0 : r_place → x_r_K → (r_effect x_r_K)
  | r_ShapeOf : r_place → (r_ty → x_r_K) → (r_effect x_r_K)
  | r_Ready : r_place → x_r_K → (r_effect x_r_K)
  | r_Reserve : r_scope0 → r_definition0 → (List (Option r_grant)) → x_r_K → (r_effect x_r_K)
  | r_Push : r_scope0 → r_definition0 → (List (Option r_grant)) → r_store → (Nat → x_r_K) → (r_effect x_r_K)
  | r_Pop : Nat → x_r_K → (r_effect x_r_K)
  | r_Project : Nat → r_scope0 → r_definition0 → (List (Option r_grant)) → Nat → r_path → (r_scope0 → x_r_K) → (r_effect x_r_K)
  | r_Emit0 : r_event → x_r_K → (r_effect x_r_K)
  | r_Panic : r_reason → (r_effect x_r_K)
  | r_Finish1 : r_value → (r_effect x_r_K)
abbrev r_trace0  := (List r_event)
inductive r_outcome4  (x_r_K : Type) : Type where
  | r_Wrong4 : (r_outcome4 x_r_K)
  | r_More4 : r_store → r_trace0 → x_r_K → (r_outcome4 x_r_K)
  | r_Aborted0 : r_reason → r_store → r_trace0 → (r_outcome4 x_r_K)
  | r_Done4 : r_value → r_store → r_trace0 → (r_outcome4 x_r_K)
def r_clear_slot (x_r_m2 : r_store) (x_r_p3 : r_place) : (Option (List (r_tree Option))) :=
  (match (r_get x_r_m2 x_r_p3) with | (Option.some x_r_x15) => (r_put x_r_m2 x_r_p3 (r_empty_cells (r_shape x_r_x15))) | Option.none => Option.none)
def r_clear_facts (x_r_f10 : r_facts) (x_r_p3 : r_place) : (Option (List (r_tree r_bit))) :=
  (match (r_get x_r_f10 x_r_p3) with | (Option.some x_r_x15) => (r_put x_r_f10 x_r_p3 (r_mark false (r_shape x_r_x15))) | Option.none => Option.none)
def r_execute3 {A1 : Type} (x_r_fails : (Nat → Bool)) (x_r_op1 : (r_effect A1)) (x_r_m2 : r_store) (x_r_log : r_trace0) : (r_outcome4 A1) :=
  (match x_r_op1 with | r_effect.r_Bad => r_outcome4.r_Wrong4 | (r_effect.r_Next2 x_r_k0) => (r_outcome4.r_More4 x_r_m2 x_r_log x_r_k0) | (r_effect.r_ReadAtom x_r_i x_r_c1 x_r_e x_r_k0) => (match (r_atom_eval0 x_r_i x_r_c1 x_r_m2 x_r_e) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_v2 x_r_n0) => (r_outcome4.r_More4 x_r_n0 x_r_log (x_r_k0 x_r_v2))) | Option.none => r_outcome4.r_Wrong4) | (r_effect.r_Write0 x_r_i x_r_c1 x_r_a0 x_r_v2 x_r_k0) => (match (r_assign_value0 x_r_i x_r_c1 x_r_m2 x_r_a0 x_r_v2) with | (Option.some x_r_n0) => (r_outcome4.r_More4 x_r_n0 x_r_log x_r_k0) | Option.none => r_outcome4.r_Wrong4) | (r_effect.r_Retire0 x_r_p3 x_r_k0) => (match (r_clear_slot x_r_m2 x_r_p3) with | (Option.some x_r_n0) => (r_outcome4.r_More4 x_r_n0 x_r_log x_r_k0) | Option.none => r_outcome4.r_Wrong4) | (r_effect.r_ShapeOf x_r_p3 x_r_k0) => (match (r_get x_r_m2 x_r_p3) with | (Option.some x_r_v2) => (r_outcome4.r_More4 x_r_m2 x_r_log (x_r_k0 (r_shape x_r_v2))) | Option.none => r_outcome4.r_Wrong4) | (r_effect.r_Ready x_r_p3 x_r_k0) => (match (r_load x_r_m2 x_r_p3) with | (Option.some _) => (r_outcome4.r_More4 x_r_m2 x_r_log x_r_k0) | Option.none => r_outcome4.r_Wrong4) | (r_effect.r_Reserve _ x_r_d2 x_r_gs1 x_r_k0) => (match (r_live_inputs x_r_m2 x_r_gs1 (match x_r_d2 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) 0) with | true => (r_outcome4.r_More4 x_r_m2 x_r_log x_r_k0) | false => r_outcome4.r_Wrong4) | (r_effect.r_Push _ x_r_d2 x_r_gs1 x_r_slots2 x_r_k0) => (match (r_live_inputs x_r_m2 x_r_gs1 (match x_r_d2 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) 0) with | true => (r_outcome4.r_More4 (r_app x_r_m2 (r_app x_r_slots2 (r_map r_empty_cells (match x_r_d2 with | (r_definition0.r_Def0 _ _ x_r_locals _ _) => x_r_locals)))) x_r_log (x_r_k0 (r_length x_r_m2))) | false => r_outcome4.r_Wrong4) | (r_effect.r_Pop x_r_b0 x_r_k0) => (r_outcome4.r_More4 (r_firstn x_r_b0 x_r_m2) x_r_log x_r_k0) | (r_effect.r_Project x_r_b0 x_r_c1 x_r_d2 x_r_gs1 x_r_n0 x_r_fs x_r_k0) => (let x_r_n1 := (r_firstn x_r_b0 x_r_m2); (match (r_handed (match x_r_d2 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) (match x_r_d2 with | (r_definition0.r_Def0 _ x_r_returns _ _ _) => x_r_returns) x_r_n0) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_p4 x_r_o) => (match x_r_p4 with | (Prod.mk x_r_m3 x_r_t) => (match (r_return_live x_r_n1 x_r_gs1 x_r_n0 x_r_fs x_r_t) with | true => (match (r_return_scope0 x_r_c1 x_r_gs1 (match x_r_d2 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) x_r_m3 x_r_o x_r_n0 x_r_fs) with | (Option.some x_r_d3) => (r_outcome4.r_More4 x_r_n1 x_r_log (x_r_k0 x_r_d3)) | Option.none => r_outcome4.r_Wrong4) | false => r_outcome4.r_Wrong4))) | Option.none => r_outcome4.r_Wrong4)) | (r_effect.r_Emit0 x_r_e x_r_k0) => (let x_r_l := (r_app x_r_log (List.cons x_r_e List.nil)); (match x_r_e with | (r_event.r_User x_r_n0) => (match (x_r_fails x_r_n0) with | true => (r_outcome4.r_Aborted0 (r_reason.r_HookPanic x_r_n0) x_r_m2 x_r_l) | false => (r_outcome4.r_More4 x_r_m2 x_r_l x_r_k0)) | _ => (r_outcome4.r_More4 x_r_m2 x_r_l x_r_k0))) | (r_effect.r_Panic x_r_r1) => (r_outcome4.r_Aborted0 x_r_r1 x_r_m2 x_r_log) | (r_effect.r_Finish1 x_r_v2) => (r_outcome4.r_Done4 x_r_v2 x_r_m2 x_r_log))
def r_observe1 {A1 : Type} (x_r_fails : (Nat → Bool)) (x_r_decode0 : (A1 → (r_effect A1))) (x_r_fuel : Nat) (x_r_k0 : A1) (x_r_m2 : r_store) (x_r_log : r_trace0) : (Option (r_outcome4 A1)) :=
  (match x_r_fuel with | Nat.zero => Option.none | (Nat.succ x_r_n0) => (match (r_execute3 x_r_fails (x_r_decode0 x_r_k0) x_r_m2 x_r_log) with | (r_outcome4.r_More4 x_r_n1 x_r_l x_r_j) => (r_observe1 x_r_fails x_r_decode0 x_r_n0 x_r_j x_r_n1 x_r_l) | x_r_x15 => (Option.some x_r_x15)))
inductive r_writer0  : Type where
  | r_Writer : Nat → r_place → r_path → r_writer0
def r_extract (x_r_n0 : Nat) (x_r_ws : (List r_writer0)) : (Option (Prod r_writer0 (List r_writer0))) :=
  (match x_r_ws with | List.nil => Option.none | (List.cons x_r_w x_r_rest) => (match (r_eqb0 x_r_n0 (match x_r_w with | (r_writer0.r_Writer x_r_key _ _) => x_r_key)) with | true => (Option.some (Prod.mk x_r_w x_r_rest)) | false => (match (r_extract x_r_n0 x_r_rest) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_v2 x_r_others) => (Option.some (Prod.mk x_r_v2 (List.cons x_r_w x_r_others)))) | Option.none => Option.none)))
inductive r_names  : Type where
  | r_Names : r_env → (Nat → r_path) → (List r_writer0) → r_names
def r_replace (x_r_s0 : r_names) (x_r_ws : (List r_writer0)) : r_names :=
  (r_names.r_Names (match x_r_s0 with | (r_names.r_Names x_r_active _ _) => x_r_active) (match x_r_s0 with | (r_names.r_Names _ x_r_suffix _) => x_r_suffix) x_r_ws)
def r_empty : r_names :=
  (r_names.r_Names List.nil (fun _ => List.nil) List.nil)
def r_change (x_r_s0 : r_names) (x_r_a0 : r_op0) : (Option r_names) :=
  (match (r_transfer (match x_r_s0 with | (r_names.r_Names x_r_active _ _) => x_r_active) x_r_a0) with | (Option.some x_r_e) => (let x_r_old1 := (match x_r_s0 with | (r_names.r_Names _ x_r_suffix _) => x_r_suffix); (Option.some (r_names.r_Names x_r_e (match x_r_a0 with | (r_op0.r_AssignView x_r_dst x_r_src0) => (fun x_r_n0 => (match (r_eqb0 x_r_n0 x_r_dst) with | true => (x_r_old1 x_r_src0) | false => (x_r_old1 x_r_n0))) | _ => x_r_old1) (match x_r_s0 with | (r_names.r_Names _ _ x_r_writers) => x_r_writers)))) | Option.none => Option.none)
def r_bind0 (x_r_s0 : r_names) (x_r_n0 : Nat) (x_r_p3 : r_place) (x_r_fs : r_path) : r_names :=
  (r_names.r_Names (r_bind x_r_n0 (r_origin.r_Loan x_r_p3) (match x_r_s0 with | (r_names.r_Names x_r_active _ _) => x_r_active)) (fun x_r_k0 => (match (r_eqb0 x_r_k0 x_r_n0) with | true => x_r_fs | false => (match x_r_s0 with | (r_names.r_Names _ x_r_suffix _) => (x_r_suffix x_r_k0)))) (match x_r_s0 with | (r_names.r_Names _ _ x_r_writers) => x_r_writers))
def r_selected (x_r_s0 : r_names) (x_r_n0 : Nat) : (Option (Prod Nat (List r_field))) :=
  (match (r_lookup0 x_r_n0 (match x_r_s0 with | (r_names.r_Names x_r_active _ _) => x_r_active)) with | (Option.some x_r_o) => (match x_r_o with | r_origin.r_Scalar => Option.none | (r_origin.r_Loan x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_x15 x_r_path0) => (Option.some (Prod.mk x_r_x15 (r_app x_r_path0 (match x_r_s0 with | (r_names.r_Names _ x_r_suffix _) => (x_r_suffix x_r_n0))))))) | Option.none => Option.none)
def r_locks (x_r_e : r_env) : r_loans :=
  (match x_r_e with | List.nil => List.nil | (List.cons x_r_p3 x_r_rest) => (match x_r_p3 with | (Prod.mk _ x_r_o) => (match x_r_o with | r_origin.r_Scalar => (r_locks x_r_rest) | (r_origin.r_Loan x_r_p4) => (List.cons (Prod.mk r_mode.r_Shared x_r_p4) (r_locks x_r_rest)))))
inductive r_job0  : Type where
  | r_WatchMut : Nat → r_place → r_path → r_job0
  | r_SetMut : Nat → r_value → r_job0
  | r_LastMut : Nat → r_job0
  | r_Watch : Nat → r_place → r_path → r_job0
  | r_WatchAt : Nat → r_access → r_path → r_job0
  | r_TouchAt : Nat → r_job0
  | r_Alias : Nat → Nat → r_job0
  | r_Last0 : Nat → r_job0
  | r_Touch : Nat → r_job0
  | r_Inspect0 : r_expr → r_job0
  | r_Assign2 : r_access → r_expr → r_job0
  | r_RetireLocal : Nat → r_job0
  | r_Raise0 : r_job0
  | r_Assert1 : Bool → r_job0
  | r_Hook0 : Nat → r_job0
inductive r_exit  : Type where
  | r_Fall0 : Nat → r_exit
  | r_Again0 : r_exit
  | r_Break0 : r_value → r_exit
  | r_Return0 : r_value → r_exit
  | r_ViewResult : Nat → r_path → r_exit
inductive r_sink  : Type where
  | r_Carry : Nat → Nat → r_sink → r_sink
  | r_IndexMut : Nat → r_place → Nat → r_sink
  | r_IndexInto : Nat → r_place → Nat → r_sink
  | r_Ignore : Nat → r_sink
  | r_Store0 : r_access → Nat → r_sink
  | r_Test : Nat → Nat → r_sink
  | r_Give0 : r_sink
  | r_Leave : r_sink
  | r_BindView : Nat → r_sink
  | r_BindScoped : r_sink → r_sink
  | r_Argument : r_definition0 → Nat → r_formals → (List r_argument0) → r_store → (List (Option r_grant)) → r_scope0 → r_sink → r_sink
  | r_Hand : r_sink
inductive r_node0  : Type where
  | r_PassCallback : (List Nat) → Nat → Nat → (List r_access) → (List r_argument0) → r_sink → r_node0
  | r_ApplyCallback : (List r_argument0) → r_sink → r_node0
  | r_WithClosure : r_loans → (Option r_body) → (List r_use) → Nat → r_node0
  | r_ReadMut : Nat → r_sink → r_node0
  | r_ReadNamed : Nat → r_sink → r_node0
  | r_Eval2 : r_expression0 → r_sink → r_node0
  | r_Open : r_boundary → Nat → r_node0
  | r_Borrow2 : r_mode → r_access → Nat → r_node0
  | r_EndChild : Nat → r_node0
  | r_Declare : Nat → Nat → r_node0
  | r_Defer0 : (List r_job0) → Nat → r_node0
  | r_Perform0 : r_job0 → Nat → r_node0
  | r_FallTo0 : Nat → r_node0
  | r_Continue0 : r_node0
  | r_ReturnView1 : Nat → r_path → r_node0
inductive r_program2  : Type where
  | r_Program2 : (List (Prod r_definition0 Nat)) → (Nat → (Option r_node0)) → (Nat → (Option (Prod r_access Nat))) → r_program2
inductive r_region0  : Type where
  | r_Region0 : r_boundary → r_scope0 → (List r_job0) → r_region0
inductive r_activation  : Type where
  | r_Frame1 : r_layout → r_scope0 → (List r_region0) → r_names → r_activation
def r_open_region (x_r_f10 : r_activation) (x_r_b0 : r_boundary) (x_r_c1 : r_scope0) : r_activation :=
  (r_activation.r_Frame1 (match x_r_f10 with | (r_activation.r_Frame1 x_r_layout_of _ _ _) => x_r_layout_of) x_r_c1 (List.cons (r_region0.r_Region0 x_r_b0 (match x_r_f10 with | (r_activation.r_Frame1 _ x_r_current _ _) => x_r_current) List.nil) (match x_r_f10 with | (r_activation.r_Frame1 _ _ x_r_regions _) => x_r_regions)) (match x_r_f10 with | (r_activation.r_Frame1 _ _ _ x_r_names_of) => x_r_names_of))
def r_rescope (x_r_f10 : r_activation) (x_r_c1 : r_scope0) : r_activation :=
  (r_activation.r_Frame1 (match x_r_f10 with | (r_activation.r_Frame1 x_r_layout_of _ _ _) => x_r_layout_of) x_r_c1 (match x_r_f10 with | (r_activation.r_Frame1 _ _ x_r_regions _) => x_r_regions) (match x_r_f10 with | (r_activation.r_Frame1 _ _ _ x_r_names_of) => x_r_names_of))
def r_rename (x_r_f10 : r_activation) (x_r_ns : r_names) : r_activation :=
  (r_activation.r_Frame1 (match x_r_f10 with | (r_activation.r_Frame1 x_r_layout_of _ _ _) => x_r_layout_of) (match x_r_f10 with | (r_activation.r_Frame1 _ x_r_current _ _) => x_r_current) (match x_r_f10 with | (r_activation.r_Frame1 _ _ x_r_regions _) => x_r_regions) x_r_ns)
def r_writer_locks (x_r_i : r_layout) (x_r_ws : (List r_writer0)) : (List (Prod r_mode r_place)) :=
  (r_map (fun x_r_w => (Prod.mk r_mode.r_Exclusive (r_local x_r_i (match x_r_w with | (r_writer0.r_Writer _ x_r_root1 _) => x_r_root1)))) x_r_ws)
def r_guarding (x_r_f10 : r_activation) (x_r_c1 : r_scope0) (x_r_ws : (List r_writer0)) : r_scope0 :=
  (r_protect (r_protect x_r_c1 (r_writer_locks (match x_r_f10 with | (r_activation.r_Frame1 x_r_layout_of _ _ _) => x_r_layout_of) x_r_ws)) (r_locks (match (match x_r_f10 with | (r_activation.r_Frame1 _ _ _ x_r_names_of) => x_r_names_of) with | (r_names.r_Names x_r_active _ _) => x_r_active)))
def r_guarded (x_r_f10 : r_activation) (x_r_c1 : r_scope0) : r_scope0 :=
  (r_guarding x_r_f10 x_r_c1 (match (match x_r_f10 with | (r_activation.r_Frame1 _ _ _ x_r_names_of) => x_r_names_of) with | (r_names.r_Names _ _ x_r_writers) => x_r_writers))
def r_private_access (x_r_f10 : r_activation) (x_r_n0 : Nat) : (Option (Prod r_scope0 r_access)) :=
  (match (r_extract x_r_n0 (match (match x_r_f10 with | (r_activation.r_Frame1 _ _ _ x_r_names_of) => x_r_names_of) with | (r_names.r_Names _ _ x_r_writers) => x_r_writers)) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_w x_r_others) => (Option.some (Prod.mk (r_guarding x_r_f10 (match x_r_f10 with | (r_activation.r_Frame1 _ x_r_current _ _) => x_r_current) x_r_others) (r_access.r_Owner (r_subplace (match x_r_w with | (r_writer0.r_Writer _ x_r_root1 _) => x_r_root1) (match x_r_w with | (r_writer0.r_Writer _ _ x_r_fields) => x_r_fields)))))) | Option.none => Option.none)
def r_effective (x_r_f10 : r_activation) : r_scope0 :=
  (r_guarded x_r_f10 (match x_r_f10 with | (r_activation.r_Frame1 _ x_r_current _ _) => x_r_current))
def r_named (x_r_f10 : r_activation) (x_r_n0 : Nat) : (Option r_expr) :=
  (match (r_selected (match x_r_f10 with | (r_activation.r_Frame1 _ _ _ x_r_names_of) => x_r_names_of) x_r_n0) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_x15 x_r_fs) => (let x_r_b0 := (match (match x_r_f10 with | (r_activation.r_Frame1 x_r_layout_of _ _ _) => x_r_layout_of) with | (r_layout.r_Layout x_r_bottom _) => x_r_bottom); (match (r_leb x_r_b0 x_r_x15) with | true => (Option.some (r_expr.r_CopyInt (r_access.r_Owner (Prod.mk (r_sub x_r_x15 x_r_b0) x_r_fs)))) | false => Option.none))) | Option.none => Option.none)
inductive r_saved  : Type where
  | r_Saved : r_activation → r_definition0 → (List (Option r_grant)) → r_sink → r_saved
inductive r_phase  : Type where
  | r_At0 : Nat → r_phase
  | r_Compute1 : r_expression0 → r_sink → r_phase
  | r_Deliver1 : r_value → r_sink → r_phase
  | r_Gather : r_definition0 → Nat → r_formals → (List r_argument0) → r_store → (List (Option r_grant)) → r_scope0 → r_sink → r_phase
  | r_Unwind : r_exit → r_loans → r_phase
  | r_Capture : r_loans → r_phase → r_phase
  | r_Validate : (List (Prod r_access Bool)) → r_phase → r_phase
  | r_Restore : r_scope0 → Nat → r_phase
  | r_SelectingMut : Nat → r_place → r_n → Nat → r_ty → r_phase
  | r_Selecting : Nat → r_place → r_n → Nat → r_ty → r_phase
  | r_CheckPath : r_place → r_phase → r_phase
  | r_Breaking : r_access → r_value → Nat → r_phase
  | r_Jobs : (List r_job0) → r_loans → r_phase → r_phase
  | r_Install0 : r_access → r_value → r_loans → r_phase → r_phase
inductive r_control2  : Type where
  | r_State0 : r_activation → (List r_saved) → r_phase → r_control2
def r_start4 (x_r_pc : Nat) : r_control2 :=
  (r_control2.r_State0 (r_activation.r_Frame1 r_main_layout r_empty_scope0 List.nil r_empty) List.nil (r_phase.r_At0 x_r_pc))
def r_public_sink (x_r_k0 : r_sink) : Bool :=
  (match x_r_k0 with | (r_sink.r_Carry _ _ _) => false | (r_sink.r_BindScoped x_r_k1) => (match x_r_k1 with | (r_sink.r_Store0 x_r_a0 _) => (match x_r_a0 with | (r_access.r_Owner x_r_p3) => (match x_r_p3 with | (Prod.mk _ x_r_p4) => (match x_r_p4 with | List.nil => true | (List.cons _ _) => false)) | (r_access.r_Via _ _) => false) | _ => false) | (r_sink.r_Argument _ _ _ _ _ _ _ _) => false | _ => true)
def r_declare (x_r_slot0 : Nat) (x_r_work : (List r_job0)) : (List r_job0) :=
  (match x_r_work with | List.nil => (List.cons (r_job0.r_RetireLocal x_r_slot0) List.nil) | (List.cons x_r_a0 x_r_rest) => (match x_r_a0 with | (r_job0.r_RetireLocal _) => (List.cons (r_job0.r_RetireLocal x_r_slot0) x_r_work) | _ => (List.cons x_r_a0 (r_declare x_r_slot0 x_r_rest))))
def r_ordinary (x_r_j : r_job0) : Bool :=
  (match x_r_j with | (r_job0.r_RetireLocal _) => false | _ => true)
def r_boundb (x_r_count0 : Nat) (x_r_b0 : r_body) : Bool :=
  (match x_r_b0 with | (r_body.r_Inspect x_r_n0 _) => (r_ltb x_r_n0 x_r_count0) | (r_body.r_ChangeTo x_r_n0 _ _) => (r_ltb x_r_n0 x_r_count0) | (r_body.r_Both x_r_a0 x_r_b1) => (match (r_boundb x_r_count0 x_r_a0) with | true => (r_boundb x_r_count0 x_r_b1) | false => false))
def r_accesses (x_r_b0 : r_body) : (List (Prod r_access Bool)) :=
  (match x_r_b0 with | (r_body.r_Inspect x_r_n0 x_r_fs) => (List.cons (Prod.mk (r_access.r_Via x_r_n0 x_r_fs) false) List.nil) | (r_body.r_ChangeTo x_r_n0 x_r_fs _) => (List.cons (Prod.mk (r_access.r_Via x_r_n0 x_r_fs) true) List.nil) | (r_body.r_Both x_r_a0 x_r_b1) => (r_app (r_accesses x_r_a0) (r_accesses x_r_b1)))
def r_invoke (x_r_b0 : r_body) : (List r_job0) :=
  (match x_r_b0 with | (r_body.r_Inspect x_r_n0 x_r_fs) => (List.cons (r_job0.r_Inspect0 (r_expr.r_CopyInt (r_access.r_Via x_r_n0 x_r_fs))) List.nil) | (r_body.r_ChangeTo x_r_n0 x_r_fs x_r_z4) => (List.cons (r_job0.r_Assign2 (r_access.r_Via x_r_n0 x_r_fs) (r_expr.r_Lit (r_int_val x_r_z4))) List.nil) | (r_body.r_Both x_r_a0 x_r_b1) => (r_app (r_invoke x_r_a0) (r_invoke x_r_b1)))
def r_uses_of (x_r_body6 : (List r_job0)) (x_r_us : (List r_use)) : (Option (List r_job0)) :=
  (match x_r_us with | List.nil => (Option.some List.nil) | (List.cons x_r_u x_r_rest) => (match (r_uses_of x_r_body6 x_r_rest) with | (Option.some x_r_tail1) => (match x_r_u with | r_use.r_Call1 => (Option.some (r_app x_r_body6 x_r_tail1)) | (r_use.r_ReadOwner x_r_p3) => (Option.some (List.cons (r_job0.r_Inspect0 (r_expr.r_CopyInt (r_access.r_Owner x_r_p3))) x_r_tail1)) | (r_use.r_WriteOwner x_r_p3 x_r_z4) => (Option.some (List.cons (r_job0.r_Assign2 (r_access.r_Owner x_r_p3) (r_expr.r_Lit (r_int_val x_r_z4))) x_r_tail1)) | r_use.r_SaveClosure => Option.none) | Option.none => Option.none))
def r_closure_step (x_r_f10 : r_activation) (x_r_stack0 : (List r_saved)) (x_r_caps0 : (List (Prod r_mode r_place))) (x_r_b0 : (Option r_body)) (x_r_us : (List r_use)) (x_r_q : Nat) : (r_effect r_control2) :=
  (match x_r_b0 with | (Option.some x_r_a0) => (let x_r_p3 := (Prod.mk (r_boundb (r_length x_r_caps0) x_r_a0) (r_accesses x_r_a0)); (let x_r_body6 := (r_invoke x_r_a0); (match x_r_p3 with | (Prod.mk x_r_ok x_r_tests) => (match x_r_ok with | true => (match (r_uses_of x_r_body6 x_r_us) with | (Option.some x_r_js) => (r_effect.r_Next2 (r_control2.r_State0 x_r_f10 x_r_stack0 (r_phase.r_Capture (r_rev x_r_caps0) (r_phase.r_Validate x_r_tests (r_phase.r_Jobs x_r_js List.nil (r_phase.r_Restore (match x_r_f10 with | (r_activation.r_Frame1 _ x_r_current _ _) => x_r_current) x_r_q)))))) | Option.none => r_effect.r_Bad) | false => r_effect.r_Bad)))) | Option.none => (let x_r_p3 := (Prod.mk true List.nil); (let x_r_body6 := List.nil; (match x_r_p3 with | (Prod.mk x_r_ok x_r_tests) => (match x_r_ok with | true => (match (r_uses_of x_r_body6 x_r_us) with | (Option.some x_r_js) => (r_effect.r_Next2 (r_control2.r_State0 x_r_f10 x_r_stack0 (r_phase.r_Capture (r_rev x_r_caps0) (r_phase.r_Validate x_r_tests (r_phase.r_Jobs x_r_js List.nil (r_phase.r_Restore (match x_r_f10 with | (r_activation.r_Frame1 _ x_r_current _ _) => x_r_current) x_r_q)))))) | Option.none => r_effect.r_Bad) | false => r_effect.r_Bad)))))
def r_hide_child (x_r_outer2 : r_scope0) : r_scope0 :=
  (let x_r_c1 := (match x_r_outer2 with | (r_scope0.r_Scope0 x_r_granted _) => x_r_granted); (r_scope0.r_Scope0 (r_scope.r_Scope (match x_r_c1 with | (r_scope.r_Scope x_r_active _) => x_r_active) (List.cons Option.none (match x_r_c1 with | (r_scope.r_Scope _ x_r_names0) => x_r_names0))) (match x_r_outer2 with | (r_scope0.r_Scope0 _ x_r_pending2) => x_r_pending2)))
def r_end_child (x_r_f10 : r_activation) : (Option r_activation) :=
  (match (match x_r_f10 with | (r_activation.r_Frame1 _ _ x_r_regions _) => x_r_regions) with | List.nil => Option.none | (List.cons x_r_r1 _) => (match x_r_r1 with | (r_region0.r_Region0 x_r_boundary0 x_r_outer2 x_r_jobs0) => (match x_r_boundary0 with | r_boundary.r_Block => (match x_r_jobs0 with | List.nil => (match (match (match (match x_r_f10 with | (r_activation.r_Frame1 _ x_r_current _ _) => x_r_current) with | (r_scope0.r_Scope0 x_r_granted _) => x_r_granted) with | (r_scope.r_Scope _ x_r_names0) => x_r_names0) with | List.nil => Option.none | (List.cons x_r_o _) => (match x_r_o with | (Option.some x_r_n0) => (match (match (r_eqb0 x_r_n0 (r_length (match (match x_r_outer2 with | (r_scope0.r_Scope0 x_r_granted _) => x_r_granted) with | (r_scope.r_Scope x_r_active _) => x_r_active))) with | true => (r_eqb0 (r_length (match (match (match x_r_f10 with | (r_activation.r_Frame1 _ x_r_current _ _) => x_r_current) with | (r_scope0.r_Scope0 x_r_granted _) => x_r_granted) with | (r_scope.r_Scope x_r_active _) => x_r_active)) (Nat.add x_r_n0 1)) | false => false) with | true => (Option.some (r_rescope x_r_f10 (r_hide_child x_r_outer2))) | false => Option.none) | Option.none => Option.none)) | (List.cons _ _) => Option.none) | (r_boundary.r_Iter _ _) => Option.none)))
def r_end_block (x_r_f10 : r_activation) : (Option (Prod r_activation (List r_job0))) :=
  (match (match x_r_f10 with | (r_activation.r_Frame1 _ _ x_r_regions _) => x_r_regions) with | List.nil => Option.none | (List.cons x_r_r1 x_r_rs) => (match x_r_r1 with | (r_region0.r_Region0 x_r_boundary0 x_r_outer2 x_r_js) => (match x_r_boundary0 with | r_boundary.r_Block => (match (match (match (match x_r_f10 with | (r_activation.r_Frame1 _ x_r_current _ _) => x_r_current) with | (r_scope0.r_Scope0 x_r_granted _) => x_r_granted) with | (r_scope.r_Scope _ x_r_names0) => x_r_names0) with | List.nil => Option.none | (List.cons x_r_o _) => (match x_r_o with | (Option.some x_r_n0) => (match (match (match (r_eqb0 x_r_n0 (r_length (match (match x_r_outer2 with | (r_scope0.r_Scope0 x_r_granted _) => x_r_granted) with | (r_scope.r_Scope x_r_active _) => x_r_active))) with | true => (r_eqb0 (r_length (match (match (match x_r_f10 with | (r_activation.r_Frame1 _ x_r_current _ _) => x_r_current) with | (r_scope0.r_Scope0 x_r_granted _) => x_r_granted) with | (r_scope.r_Scope x_r_active _) => x_r_active)) (Nat.add x_r_n0 1)) | false => false) with | true => (r_forallb (fun x_r_j => (r_negb (r_ordinary x_r_j))) x_r_js) | false => false) with | true => (Option.some (Prod.mk (r_activation.r_Frame1 (match x_r_f10 with | (r_activation.r_Frame1 x_r_layout_of _ _ _) => x_r_layout_of) (r_hide_child x_r_outer2) (List.cons (r_region0.r_Region0 r_boundary.r_Block x_r_outer2 List.nil) x_r_rs) (match x_r_f10 with | (r_activation.r_Frame1 _ _ _ x_r_names_of) => x_r_names_of)) x_r_js)) | false => Option.none) | Option.none => Option.none)) | (r_boundary.r_Iter _ _) => Option.none)))
def r_bind_block (x_r_f10 : r_activation) (x_r_c1 : r_scope0) (x_r_slot0 : Nat) : r_activation :=
  (r_activation.r_Frame1 (match x_r_f10 with | (r_activation.r_Frame1 x_r_layout_of _ _ _) => x_r_layout_of) x_r_c1 (List.cons (r_region0.r_Region0 r_boundary.r_Block (match x_r_f10 with | (r_activation.r_Frame1 _ x_r_current _ _) => x_r_current) (List.cons (r_job0.r_RetireLocal x_r_slot0) List.nil)) (match x_r_f10 with | (r_activation.r_Frame1 _ _ x_r_regions _) => x_r_regions)) (match x_r_f10 with | (r_activation.r_Frame1 _ _ _ x_r_names_of) => x_r_names_of))
def r_seal_last (x_r_q : r_place) (x_r_gs1 : (List r_grant)) : (List r_grant) :=
  (match (r_rev x_r_gs1) with | List.nil => List.nil | (List.cons x_r_g6 x_r_r1) => (r_app (r_rev x_r_r1) (List.cons (r_grant.r_Grant (match x_r_g6 with | (r_grant.r_Grant x_r_grant_mode _ _ _) => x_r_grant_mode) (match x_r_g6 with | (r_grant.r_Grant _ x_r_target2 _ _) => x_r_target2) (match x_r_g6 with | (r_grant.r_Grant _ _ x_r_ancestors _) => x_r_ancestors) (List.cons (Prod.mk r_mode.r_Shared x_r_q) (match x_r_g6 with | (r_grant.r_Grant _ _ _ x_r_footprint) => x_r_footprint))) List.nil)))
def r_seal (x_r_q : r_place) (x_r_c1 : r_scope0) : r_scope0 :=
  (r_scope0.r_Scope0 (r_scope.r_Scope (r_seal_last x_r_q (match (match x_r_c1 with | (r_scope0.r_Scope0 x_r_granted _) => x_r_granted) with | (r_scope.r_Scope x_r_active _) => x_r_active)) (match (match x_r_c1 with | (r_scope0.r_Scope0 x_r_granted _) => x_r_granted) with | (r_scope.r_Scope _ x_r_names0) => x_r_names0)) (match x_r_c1 with | (r_scope0.r_Scope0 _ x_r_pending2) => x_r_pending2))
def r_node_step (x_r_f10 : r_activation) (x_r_stack0 : (List r_saved)) (x_r_op1 : r_node0) : (r_effect r_control2) :=
  (let x_r_go := (fun x_r_x15 => (r_control2.r_State0 x_r_f10 x_r_stack0 x_r_x15)); (match x_r_op1 with | (r_node0.r_WithClosure x_r_caps0 x_r_b0 x_r_us x_r_q) => (r_closure_step x_r_f10 x_r_stack0 x_r_caps0 x_r_b0 x_r_us x_r_q) | (r_node0.r_ReadMut x_r_n0 x_r_k0) => (match (r_private_access x_r_f10 x_r_n0) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_c1 x_r_a0) => (match (r_public_sink x_r_k0) with | true => (r_effect.r_ReadAtom (match x_r_f10 with | (r_activation.r_Frame1 x_r_layout_of _ _ _) => x_r_layout_of) x_r_c1 (r_expr.r_CopyInt x_r_a0) (fun x_r_v2 => (x_r_go (r_phase.r_Deliver1 x_r_v2 x_r_k0)))) | false => r_effect.r_Bad)) | Option.none => r_effect.r_Bad) | (r_node0.r_ReadNamed x_r_n0 x_r_k0) => (match (r_named x_r_f10 x_r_n0) with | (Option.some x_r_e) => (match (r_public_sink x_r_k0) with | true => (r_effect.r_Next2 (x_r_go (r_phase.r_Compute1 (r_expression0.r_Atom0 x_r_e) x_r_k0))) | false => r_effect.r_Bad) | Option.none => r_effect.r_Bad) | (r_node0.r_Eval2 x_r_e x_r_k0) => (match (r_public_sink x_r_k0) with | true => (r_effect.r_Next2 (x_r_go (r_phase.r_Compute1 x_r_e x_r_k0))) | false => r_effect.r_Bad) | (r_node0.r_Open x_r_b0 x_r_q) => (r_effect.r_Next2 (r_control2.r_State0 (r_open_region x_r_f10 x_r_b0 (match x_r_f10 with | (r_activation.r_Frame1 _ x_r_current _ _) => x_r_current)) x_r_stack0 (r_phase.r_At0 x_r_q))) | (r_node0.r_Borrow2 x_r_m2 x_r_a0 x_r_q) => (match (r_authorize0 (match x_r_f10 with | (r_activation.r_Frame1 x_r_layout_of _ _ _) => x_r_layout_of) (r_effective x_r_f10) (r_borrow_intent x_r_m2) x_r_a0) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_p4 x_r_via2) => (r_effect.r_Ready x_r_p4 (r_control2.r_State0 (r_open_region x_r_f10 r_boundary.r_Block (r_extend0 (match x_r_f10 with | (r_activation.r_Frame1 _ x_r_current _ _) => x_r_current) (r_lend_grant x_r_m2 x_r_p4 x_r_via2))) x_r_stack0 (r_phase.r_At0 x_r_q)))) | Option.none => r_effect.r_Bad) | (r_node0.r_EndChild x_r_q) => (match (r_end_child x_r_f10) with | (Option.some x_r_parent) => (r_effect.r_Next2 (r_control2.r_State0 x_r_parent x_r_stack0 (r_phase.r_At0 x_r_q))) | Option.none => (match (r_end_block x_r_f10) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_parent x_r_js) => (r_effect.r_Next2 (r_control2.r_State0 x_r_parent x_r_stack0 (r_phase.r_Jobs x_r_js List.nil (r_phase.r_At0 x_r_q))))) | Option.none => r_effect.r_Bad)) | (r_node0.r_Declare x_r_slot0 x_r_q) => (match (match x_r_f10 with | (r_activation.r_Frame1 _ _ x_r_regions _) => x_r_regions) with | List.nil => r_effect.r_Bad | (List.cons x_r_r1 x_r_rs) => (r_effect.r_Next2 (r_control2.r_State0 (r_activation.r_Frame1 (match x_r_f10 with | (r_activation.r_Frame1 x_r_layout_of _ _ _) => x_r_layout_of) (match x_r_f10 with | (r_activation.r_Frame1 _ x_r_current _ _) => x_r_current) (List.cons (r_region0.r_Region0 (match x_r_r1 with | (r_region0.r_Region0 x_r_boundary0 _ _) => x_r_boundary0) (match x_r_r1 with | (r_region0.r_Region0 _ x_r_outside0 _) => x_r_outside0) (r_declare x_r_slot0 (match x_r_r1 with | (r_region0.r_Region0 _ _ x_r_jobs0) => x_r_jobs0))) x_r_rs) (match x_r_f10 with | (r_activation.r_Frame1 _ _ _ x_r_names_of) => x_r_names_of)) x_r_stack0 (r_phase.r_At0 x_r_q)))) | (r_node0.r_Defer0 x_r_body6 x_r_q) => (match (r_forallb r_ordinary x_r_body6) with | true => (match (match x_r_f10 with | (r_activation.r_Frame1 _ _ x_r_regions _) => x_r_regions) with | List.nil => r_effect.r_Bad | (List.cons x_r_r1 x_r_rs) => (r_effect.r_Next2 (r_control2.r_State0 (r_activation.r_Frame1 (match x_r_f10 with | (r_activation.r_Frame1 x_r_layout_of _ _ _) => x_r_layout_of) (match x_r_f10 with | (r_activation.r_Frame1 _ x_r_current _ _) => x_r_current) (List.cons (r_region0.r_Region0 (match x_r_r1 with | (r_region0.r_Region0 x_r_boundary0 _ _) => x_r_boundary0) (match x_r_r1 with | (r_region0.r_Region0 _ x_r_outside0 _) => x_r_outside0) (r_app x_r_body6 (match x_r_r1 with | (r_region0.r_Region0 _ _ x_r_jobs0) => x_r_jobs0))) x_r_rs) (match x_r_f10 with | (r_activation.r_Frame1 _ _ _ x_r_names_of) => x_r_names_of)) x_r_stack0 (r_phase.r_At0 x_r_q)))) | false => r_effect.r_Bad) | (r_node0.r_Perform0 x_r_a0 x_r_q) => (match (r_ordinary x_r_a0) with | true => (r_effect.r_Next2 (x_r_go (r_phase.r_Jobs (List.cons x_r_a0 List.nil) List.nil (r_phase.r_At0 x_r_q)))) | false => r_effect.r_Bad) | (r_node0.r_FallTo0 x_r_q) => (r_effect.r_Next2 (x_r_go (r_phase.r_Unwind (r_exit.r_Fall0 x_r_q) List.nil))) | r_node0.r_Continue0 => (r_effect.r_Next2 (x_r_go (r_phase.r_Unwind r_exit.r_Again0 List.nil))) | (r_node0.r_ReturnView1 x_r_n0 x_r_fs) => (match x_r_stack0 with | List.nil => r_effect.r_Bad | (List.cons x_r_s0 _) => (let x_r_d2 := (match x_r_s0 with | (r_saved.r_Saved _ x_r_signature _ _) => x_r_signature); (match (match x_r_d2 with | (r_definition0.r_Def0 _ x_r_returns _ _ _) => x_r_returns) with | (r_result.r_View x_r_m2 _ x_r_o) => (match (r_origin_locks (match x_r_s0 with | (r_saved.r_Saved _ _ x_r_grants _) => x_r_grants) x_r_m2 (r_origin_indices (match x_r_d2 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) x_r_o)) with | (Option.some x_r_l) => (r_effect.r_Next2 (x_r_go (r_phase.r_Unwind (r_exit.r_ViewResult x_r_n0 x_r_fs) x_r_l))) | Option.none => r_effect.r_Bad) | _ => r_effect.r_Bad))) | _ => r_effect.r_Bad))
def r_compute_step (x_r_g6 : r_program2) (x_r_f10 : r_activation) (x_r_stack0 : (List r_saved)) (x_r_e : r_expression0) (x_r_k0 : r_sink) : (r_effect r_control2) :=
  (let x_r_i := (match x_r_f10 with | (r_activation.r_Frame1 x_r_layout_of _ _ _) => x_r_layout_of); (let x_r_c1 := (r_effective x_r_f10); (match x_r_e with | (r_expression0.r_Atom0 x_r_a0) => (r_effect.r_ReadAtom x_r_i x_r_c1 x_r_a0 (fun x_r_v2 => (r_control2.r_State0 x_r_f10 x_r_stack0 (r_phase.r_Deliver1 x_r_v2 x_r_k0)))) | (r_expression0.r_Call0 x_r_fn x_r_args3) => (match (r_nth_error (match x_r_g6 with | (r_program2.r_Program2 x_r_functions _ _) => x_r_functions) x_r_fn) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_d2 x_r_entry) => (match (r_reserve x_r_i x_r_c1 true List.nil (match x_r_d2 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) x_r_args3) with | (Option.some x_r_p4) => (match x_r_p4 with | (Prod.mk x_r_l x_r_gs1) => (r_effect.r_Reserve x_r_c1 x_r_d2 x_r_gs1 (r_control2.r_State0 (r_rescope x_r_f10 (r_protect (match x_r_f10 with | (r_activation.r_Frame1 _ x_r_current _ _) => x_r_current) x_r_l)) x_r_stack0 (r_phase.r_Gather x_r_d2 x_r_entry (match x_r_d2 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) x_r_args3 List.nil x_r_gs1 (match x_r_f10 with | (r_activation.r_Frame1 _ x_r_current _ _) => x_r_current) x_r_k0)))) | Option.none => r_effect.r_Bad)) | Option.none => r_effect.r_Bad))))
def r_gather_step (x_r_f10 : r_activation) (x_r_stack0 : (List r_saved)) (x_r_d2 : r_definition0) (x_r_entry : Nat) (x_r_ps1 : (List (Prod r_passing r_ty))) (x_r_args3 : (List r_argument0)) (x_r_slots2 : r_store) (x_r_gs1 : (List (Option r_grant))) (x_r_outer2 : r_scope0) (x_r_dst : r_sink) : (r_effect r_control2) :=
  (match x_r_ps1 with | List.nil => (match x_r_args3 with | List.nil => (match (match x_r_d2 with | (r_definition0.r_Def0 _ x_r_returns _ _ _) => x_r_returns) with | (r_result.r_Owned _) => (match x_r_dst with | (r_sink.r_BindView _) => r_effect.r_Bad | (r_sink.r_BindScoped _) => r_effect.r_Bad | r_sink.r_Hand => r_effect.r_Bad | _ => (r_effect.r_Push (r_guarded x_r_f10 x_r_outer2) x_r_d2 x_r_gs1 x_r_slots2 (fun x_r_base0 => (r_control2.r_State0 (r_activation.r_Frame1 (r_callee_layout0 x_r_base0 x_r_d2) (r_callee_scope0 (r_guarded x_r_f10 x_r_outer2) x_r_gs1) List.nil r_empty) (List.cons (r_saved.r_Saved (r_rescope x_r_f10 x_r_outer2) x_r_d2 x_r_gs1 x_r_dst) x_r_stack0) (r_phase.r_At0 x_r_entry))))) | (r_result.r_View _ _ _) => (match x_r_dst with | (r_sink.r_BindView _) => (r_effect.r_Push (r_guarded x_r_f10 x_r_outer2) x_r_d2 x_r_gs1 x_r_slots2 (fun x_r_base0 => (r_control2.r_State0 (r_activation.r_Frame1 (r_callee_layout0 x_r_base0 x_r_d2) (r_callee_scope0 (r_guarded x_r_f10 x_r_outer2) x_r_gs1) List.nil r_empty) (List.cons (r_saved.r_Saved (r_rescope x_r_f10 x_r_outer2) x_r_d2 x_r_gs1 x_r_dst) x_r_stack0) (r_phase.r_At0 x_r_entry)))) | _ => r_effect.r_Bad) | (r_result.r_Scoped _ _) => (match x_r_dst with | (r_sink.r_BindScoped _) => (r_effect.r_Push (r_guarded x_r_f10 x_r_outer2) x_r_d2 x_r_gs1 x_r_slots2 (fun x_r_base0 => (r_control2.r_State0 (r_activation.r_Frame1 (r_callee_layout0 x_r_base0 x_r_d2) (r_callee_scope0 (r_guarded x_r_f10 x_r_outer2) x_r_gs1) List.nil r_empty) (List.cons (r_saved.r_Saved (r_rescope x_r_f10 x_r_outer2) x_r_d2 x_r_gs1 x_r_dst) x_r_stack0) (r_phase.r_At0 x_r_entry)))) | _ => r_effect.r_Bad)) | (List.cons _ _) => r_effect.r_Bad) | (List.cons x_r_y8 x_r_rest) => (match x_r_y8 with | (Prod.mk x_r_y9 x_r_t) => (match x_r_y9 with | r_passing.r_ByBorrow => (match x_r_args3 with | List.nil => r_effect.r_Bad | (List.cons x_r_y10 x_r_more) => (match x_r_y10 with | (r_argument0.r_Lend0 _) => (r_effect.r_Next2 (r_control2.r_State0 x_r_f10 x_r_stack0 (r_phase.r_Gather x_r_d2 x_r_entry x_r_rest x_r_more (r_app x_r_slots2 (List.cons (r_empty_cells x_r_t) List.nil)) x_r_gs1 x_r_outer2 x_r_dst))) | _ => r_effect.r_Bad)) | r_passing.r_ByMut => (match x_r_args3 with | List.nil => r_effect.r_Bad | (List.cons x_r_a0 x_r_more) => (match x_r_a0 with | (r_argument0.r_Lend0 _) => (r_effect.r_Next2 (r_control2.r_State0 x_r_f10 x_r_stack0 (r_phase.r_Gather x_r_d2 x_r_entry x_r_rest x_r_more (r_app x_r_slots2 (List.cons (r_empty_cells x_r_t) List.nil)) x_r_gs1 x_r_outer2 x_r_dst))) | _ => r_effect.r_Bad)) | r_passing.r_ByTake => (match x_r_args3 with | List.nil => r_effect.r_Bad | (List.cons x_r_a0 x_r_more) => (match (r_owned_argument x_r_a0) with | (Option.some x_r_e) => (r_effect.r_Next2 (r_control2.r_State0 x_r_f10 x_r_stack0 (r_phase.r_Compute1 x_r_e (r_sink.r_Argument x_r_d2 x_r_entry x_r_rest x_r_more x_r_slots2 x_r_gs1 x_r_outer2 x_r_dst)))) | Option.none => r_effect.r_Bad)))))
def r_elements (x_r_t : r_ty) : (List r_path) :=
  (match x_r_t with | (r_tree.r_Int _) => (List.cons List.nil List.nil) | (r_tree.r_Unit _) => List.nil | (r_tree.r_Record x_r_l x_r_r1) => (r_app (r_map (fun x_r_x15 => (List.cons r_field.r_Fst x_r_x15)) (r_elements x_r_l)) (r_map (fun x_r_x15 => (List.cons r_field.r_Snd x_r_x15)) (r_elements x_r_r1))))
def r_select_with (x_r_bind2 : (Nat → (r_place → (r_path → r_job0)))) (x_r_n0 : Nat) (x_r_p3 : r_place) (x_r_i : r_n) (x_r_q : Nat) (x_r_t : r_ty) (x_r_go : (r_phase → r_control2)) : (r_effect r_control2) :=
  (let x_r_ps1 := (r_elements x_r_t); (match (r_ltb0 x_r_i (r_of_nat (r_length x_r_ps1))) with | true => (match (r_nth_error x_r_ps1 (r_to_nat0 x_r_i)) with | (Option.some x_r_fs) => (r_effect.r_Next2 (x_r_go (r_phase.r_Jobs (List.cons (x_r_bind2 x_r_n0 x_r_p3 x_r_fs) List.nil) List.nil (r_phase.r_At0 x_r_q)))) | Option.none => r_effect.r_Bad) | false => (r_effect.r_Panic (r_reason.r_BadIndex x_r_i (r_length x_r_ps1)))))
def r_select : (Nat → (r_place → (r_n → (Nat → (r_ty → ((r_phase → r_control2) → (r_effect r_control2))))))) :=
  (r_select_with (fun x_r_x15 x_r_x16 x_r_x17 => (r_job0.r_Watch x_r_x15 x_r_x16 x_r_x17)))
def r_deliver_step (x_r_f10 : r_activation) (x_r_stack0 : (List r_saved)) (x_r_v2 : r_value) (x_r_k0 : r_sink) : (r_effect r_control2) :=
  (let x_r_go := (fun x_r_x15 => (r_control2.r_State0 x_r_f10 x_r_stack0 x_r_x15)); (match x_r_k0 with | (r_sink.r_Carry _ _ x_r_after1) => (r_effect.r_Next2 (x_r_go (r_phase.r_Deliver1 x_r_v2 x_r_after1))) | (r_sink.r_IndexMut x_r_n0 x_r_p3 x_r_q) => (match x_r_v2 with | (r_tree.r_Int x_r_z4) => (match (r_authorize0 (match x_r_f10 with | (r_activation.r_Frame1 x_r_layout_of _ _ _) => x_r_layout_of) (r_effective x_r_f10) r_intent.r_Change (r_access.r_Owner x_r_p3)) with | (Option.some x_r_p4) => (match x_r_p4 with | (Prod.mk x_r_root1 _) => (match (r_ltb1 x_r_z4 r_z.r_Z0) with | true => r_effect.r_Bad | false => (r_effect.r_ShapeOf x_r_root1 (fun x_r_t => (x_r_go (r_phase.r_SelectingMut x_r_n0 x_r_p3 (r_to_N x_r_z4) x_r_q x_r_t)))))) | Option.none => r_effect.r_Bad) | _ => r_effect.r_Bad) | (r_sink.r_IndexInto x_r_n0 x_r_p3 x_r_q) => (match x_r_v2 with | (r_tree.r_Int x_r_z4) => (match (r_authorize0 (match x_r_f10 with | (r_activation.r_Frame1 x_r_layout_of _ _ _) => x_r_layout_of) (r_effective x_r_f10) r_intent.r_Read (r_access.r_Owner x_r_p3)) with | (Option.some x_r_p4) => (match x_r_p4 with | (Prod.mk x_r_root1 _) => (match (r_ltb1 x_r_z4 r_z.r_Z0) with | true => r_effect.r_Bad | false => (r_effect.r_ShapeOf x_r_root1 (fun x_r_t => (x_r_go (r_phase.r_Selecting x_r_n0 x_r_p3 (r_to_N x_r_z4) x_r_q x_r_t)))))) | Option.none => r_effect.r_Bad) | _ => r_effect.r_Bad) | (r_sink.r_Ignore x_r_q) => (r_effect.r_Next2 (x_r_go (r_phase.r_At0 x_r_q))) | (r_sink.r_Store0 x_r_a0 x_r_q) => (r_effect.r_Write0 (match x_r_f10 with | (r_activation.r_Frame1 x_r_layout_of _ _ _) => x_r_layout_of) (r_effective x_r_f10) x_r_a0 x_r_v2 (x_r_go (r_phase.r_At0 x_r_q))) | (r_sink.r_Test x_r_y8 x_r_n0) => (match x_r_v2 with | (r_tree.r_Int x_r_z4) => (r_effect.r_Next2 (x_r_go (r_phase.r_At0 (match (r_eqb2 x_r_z4 r_z.r_Z0) with | true => x_r_n0 | false => x_r_y8)))) | _ => r_effect.r_Bad) | r_sink.r_Give0 => (r_effect.r_Next2 (x_r_go (r_phase.r_Unwind (r_exit.r_Return0 x_r_v2) List.nil))) | r_sink.r_Leave => (r_effect.r_Next2 (x_r_go (r_phase.r_Unwind (r_exit.r_Break0 x_r_v2) List.nil))) | (r_sink.r_Argument x_r_d2 x_r_entry x_r_ps1 x_r_args3 x_r_slots2 x_r_gs1 x_r_outer2 x_r_dst) => (r_effect.r_Next2 (x_r_go (r_phase.r_Gather x_r_d2 x_r_entry x_r_ps1 x_r_args3 (r_app x_r_slots2 (List.cons (r_occupied x_r_v2) List.nil)) x_r_gs1 x_r_outer2 x_r_dst))) | r_sink.r_Hand => (match x_r_stack0 with | List.nil => r_effect.r_Bad | (List.cons x_r_s0 _) => (let x_r_d2 := (match x_r_s0 with | (r_saved.r_Saved _ x_r_signature _ _) => x_r_signature); (match (match x_r_d2 with | (r_definition0.r_Def0 _ x_r_returns _ _ _) => x_r_returns) with | (r_result.r_Scoped _ x_r_o) => (match (r_origin_locks (match x_r_s0 with | (r_saved.r_Saved _ _ x_r_grants _) => x_r_grants) r_mode.r_Shared (r_origin_indices (match x_r_d2 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) x_r_o)) with | (Option.some x_r_l) => (r_effect.r_Next2 (x_r_go (r_phase.r_Unwind (r_exit.r_Return0 x_r_v2) x_r_l))) | Option.none => r_effect.r_Bad) | _ => r_effect.r_Bad))) | _ => r_effect.r_Bad))
def r_return_step (x_r_f10 : r_activation) (x_r_stack0 : (List r_saved)) (x_r_why : r_exit) : (r_effect r_control2) :=
  (let x_r_b0 := (match (match x_r_f10 with | (r_activation.r_Frame1 x_r_layout_of _ _ _) => x_r_layout_of) with | (r_layout.r_Layout x_r_bottom _) => x_r_bottom); (match x_r_why with | (r_exit.r_Return0 x_r_v2) => (match x_r_stack0 with | List.nil => (r_effect.r_Finish1 x_r_v2) | (List.cons x_r_s0 x_r_rest) => (match (match (match x_r_s0 with | (r_saved.r_Saved _ x_r_signature _ _) => x_r_signature) with | (r_definition0.r_Def0 _ x_r_returns _ _ _) => x_r_returns) with | (r_result.r_Owned x_r_t) => (match (r_shape_eqb (r_shape x_r_v2) x_r_t) with | true => (r_effect.r_Pop x_r_b0 (r_control2.r_State0 (match x_r_s0 with | (r_saved.r_Saved x_r_caller1 _ _ _) => x_r_caller1) x_r_rest (r_phase.r_Deliver1 x_r_v2 (match x_r_s0 with | (r_saved.r_Saved _ _ _ x_r_destination1) => x_r_destination1)))) | false => r_effect.r_Bad) | _ => r_effect.r_Bad)) | (r_exit.r_ViewResult x_r_n0 x_r_fs) => (match x_r_stack0 with | List.nil => r_effect.r_Bad | (List.cons x_r_s0 x_r_rest) => (match (match x_r_s0 with | (r_saved.r_Saved _ _ _ x_r_destination1) => x_r_destination1) with | (r_sink.r_BindView x_r_q) => (match (match (match x_r_s0 with | (r_saved.r_Saved _ x_r_signature _ _) => x_r_signature) with | (r_definition0.r_Def0 _ x_r_returns _ _ _) => x_r_returns) with | (r_result.r_View _ _ _) => (r_effect.r_Project x_r_b0 (match (match x_r_s0 with | (r_saved.r_Saved x_r_caller1 _ _ _) => x_r_caller1) with | (r_activation.r_Frame1 _ x_r_current _ _) => x_r_current) (match x_r_s0 with | (r_saved.r_Saved _ x_r_signature _ _) => x_r_signature) (match x_r_s0 with | (r_saved.r_Saved _ _ x_r_grants _) => x_r_grants) x_r_n0 x_r_fs (fun x_r_c1 => (r_control2.r_State0 (r_open_region (match x_r_s0 with | (r_saved.r_Saved x_r_caller1 _ _ _) => x_r_caller1) r_boundary.r_Block x_r_c1) x_r_rest (r_phase.r_At0 x_r_q)))) | _ => r_effect.r_Bad) | _ => r_effect.r_Bad)) | _ => r_effect.r_Bad))
def r_hand_step (x_r_f10 : r_activation) (x_r_stack0 : (List r_saved)) (x_r_v2 : (r_tree r_carrier)) : (r_effect r_control2) :=
  (let x_r_b0 := (match (match x_r_f10 with | (r_activation.r_Frame1 x_r_layout_of _ _ _) => x_r_layout_of) with | (r_layout.r_Layout x_r_bottom _) => x_r_bottom); (match x_r_stack0 with | List.nil => r_effect.r_Bad | (List.cons x_r_s0 x_r_rest) => (match (match (match x_r_s0 with | (r_saved.r_Saved _ x_r_signature _ _) => x_r_signature) with | (r_definition0.r_Def0 _ x_r_returns _ _ _) => x_r_returns) with | (r_result.r_Scoped x_r_t x_r_o) => (match (match x_r_s0 with | (r_saved.r_Saved _ _ _ x_r_destination1) => x_r_destination1) with | (r_sink.r_BindScoped x_r_k0) => (match x_r_k0 with | (r_sink.r_Store0 x_r_a0 x_r_q) => (match x_r_a0 with | (r_access.r_Owner x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_x15 x_r_p4) => (match x_r_p4 with | List.nil => (match (r_origin_indices (match (match x_r_s0 with | (r_saved.r_Saved _ x_r_signature _ _) => x_r_signature) with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) x_r_o) with | List.nil => r_effect.r_Bad | (List.cons x_r_n0 _) => (match (r_shape_eqb (r_shape x_r_v2) x_r_t) with | true => (r_effect.r_Project x_r_b0 (match (match x_r_s0 with | (r_saved.r_Saved x_r_caller1 _ _ _) => x_r_caller1) with | (r_activation.r_Frame1 _ x_r_current _ _) => x_r_current) (match x_r_s0 with | (r_saved.r_Saved _ x_r_signature _ _) => x_r_signature) (match x_r_s0 with | (r_saved.r_Saved _ _ x_r_grants _) => x_r_grants) x_r_n0 List.nil (fun x_r_c1 => (r_control2.r_State0 (r_bind_block (match x_r_s0 with | (r_saved.r_Saved x_r_caller1 _ _ _) => x_r_caller1) x_r_c1 x_r_x15) x_r_rest (r_phase.r_Install0 (r_access.r_Owner (Prod.mk x_r_x15 List.nil)) x_r_v2 List.nil (r_phase.r_Restore (r_seal (r_local (match (match x_r_s0 with | (r_saved.r_Saved x_r_caller1 _ _ _) => x_r_caller1) with | (r_activation.r_Frame1 x_r_layout_of _ _ _) => x_r_layout_of) (Prod.mk x_r_x15 List.nil)) x_r_c1) x_r_q))))) | false => r_effect.r_Bad)) | (List.cons _ _) => r_effect.r_Bad)) | (r_access.r_Via _ _) => r_effect.r_Bad) | _ => r_effect.r_Bad) | _ => r_effect.r_Bad) | _ => r_effect.r_Bad)))
def r_unwind_step (x_r_g6 : r_program2) (x_r_f10 : r_activation) (x_r_stack0 : (List r_saved)) (x_r_why : r_exit) (x_r_locks1 : (List (Prod r_mode r_place))) : (r_effect r_control2) :=
  (match (match x_r_f10 with | (r_activation.r_Frame1 _ _ x_r_regions _) => x_r_regions) with | List.nil => (match x_r_why with | (r_exit.r_Return0 x_r_v2) => (match x_r_locks1 with | List.nil => (r_return_step x_r_f10 x_r_stack0 x_r_why) | (List.cons _ _) => (r_hand_step x_r_f10 x_r_stack0 x_r_v2)) | _ => (r_return_step x_r_f10 x_r_stack0 x_r_why)) | (List.cons x_r_r1 x_r_rs) => (match (match x_r_r1 with | (r_region0.r_Region0 _ _ x_r_jobs0) => x_r_jobs0) with | List.nil => (let x_r_go := (fun x_r_x15 => (r_control2.r_State0 (r_activation.r_Frame1 (match x_r_f10 with | (r_activation.r_Frame1 x_r_layout_of _ _ _) => x_r_layout_of) (match x_r_r1 with | (r_region0.r_Region0 _ x_r_outside0 _) => x_r_outside0) x_r_rs (match x_r_f10 with | (r_activation.r_Frame1 _ _ _ x_r_names_of) => x_r_names_of)) x_r_stack0 x_r_x15)); (match x_r_why with | (r_exit.r_Fall0 x_r_q) => (r_effect.r_Next2 (x_r_go (r_phase.r_At0 x_r_q))) | r_exit.r_Again0 => (match (match x_r_r1 with | (r_region0.r_Region0 x_r_boundary0 _ _) => x_r_boundary0) with | r_boundary.r_Block => (r_effect.r_Next2 (x_r_go (r_phase.r_Unwind x_r_why x_r_locks1))) | (r_boundary.r_Iter x_r_h _) => (r_effect.r_Next2 (x_r_go (r_phase.r_At0 x_r_h)))) | (r_exit.r_Break0 x_r_v2) => (match (match x_r_r1 with | (r_region0.r_Region0 x_r_boundary0 _ _) => x_r_boundary0) with | r_boundary.r_Block => (r_effect.r_Next2 (x_r_go (r_phase.r_Unwind x_r_why x_r_locks1))) | (r_boundary.r_Iter _ x_r_dest) => (match (match x_r_g6 with | (r_program2.r_Program2 _ _ x_r_receive) => (x_r_receive x_r_dest)) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_a0 x_r_q) => (r_effect.r_Next2 (x_r_go (r_phase.r_Breaking x_r_a0 x_r_v2 x_r_q)))) | Option.none => r_effect.r_Bad)) | _ => (r_effect.r_Next2 (x_r_go (r_phase.r_Unwind x_r_why x_r_locks1))))) | (List.cons x_r_a0 x_r_rest) => (let x_r_r' := (r_region0.r_Region0 (match x_r_r1 with | (r_region0.r_Region0 x_r_boundary0 _ _) => x_r_boundary0) (match x_r_r1 with | (r_region0.r_Region0 _ x_r_outside0 _) => x_r_outside0) x_r_rest); (r_effect.r_Next2 (r_control2.r_State0 (r_activation.r_Frame1 (match x_r_f10 with | (r_activation.r_Frame1 x_r_layout_of _ _ _) => x_r_layout_of) (match x_r_f10 with | (r_activation.r_Frame1 _ x_r_current _ _) => x_r_current) (List.cons x_r_r' x_r_rs) (match x_r_f10 with | (r_activation.r_Frame1 _ _ _ x_r_names_of) => x_r_names_of)) x_r_stack0 (r_phase.r_Jobs (List.cons x_r_a0 List.nil) x_r_locks1 (r_phase.r_Unwind x_r_why x_r_locks1)))))))
def r_capture_prefix (x_r_count0 : Nat) (x_r_ps1 : r_formals) (x_r_qs0 : r_formals) : Bool :=
  (match x_r_count0 with | Nat.zero => true | (Nat.succ x_r_n0) => (match x_r_ps1 with | List.nil => false | (List.cons x_r_p3 x_r_a0) => (match x_r_p3 with | (Prod.mk x_r_p4 x_r_t) => (match x_r_p4 with | r_passing.r_ByBorrow => (match x_r_qs0 with | List.nil => false | (List.cons x_r_p5 x_r_b0) => (match x_r_p5 with | (Prod.mk x_r_p6 x_r_u) => (match x_r_p6 with | r_passing.r_ByBorrow => (match (r_shape_eqb x_r_t x_r_u) with | true => (r_capture_prefix x_r_n0 x_r_a0 x_r_b0) | false => false) | _ => false))) | r_passing.r_ByMut => (match x_r_qs0 with | List.nil => false | (List.cons x_r_p5 x_r_b0) => (match x_r_p5 with | (Prod.mk x_r_p6 x_r_u) => (match x_r_p6 with | r_passing.r_ByMut => (match (r_shape_eqb x_r_t x_r_u) with | true => (r_capture_prefix x_r_n0 x_r_a0 x_r_b0) | false => false) | _ => false))) | r_passing.r_ByTake => false))))
def r_owned_signature (x_r_d2 : r_definition0) : Bool :=
  (match (match x_r_d2 with | (r_definition0.r_Def0 _ x_r_returns _ _ _) => x_r_returns) with | (r_result.r_Owned _) => true | _ => false)
def r_callback_arg (x_r_count0 : Nat) (x_r_a0 : r_argument0) : Bool :=
  (match x_r_a0 with | (r_argument0.r_Lend0 x_r_a1) => (match x_r_a1 with | (r_access.r_Owner x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_i _) => (r_leb x_r_count0 x_r_i)) | (r_access.r_Via x_r_i _) => (r_leb x_r_count0 x_r_i)) | (r_argument0.r_TakeMove0 x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_i _) => (r_leb x_r_count0 x_r_i)) | (r_argument0.r_TakeLiteral0 _) => true | (r_argument0.r_TakeExpr _) => false)
def r_listed (x_r_body6 : (List Nat)) (x_r_pc : Nat) : Bool :=
  (r_existsb (r_eqb0 x_r_pc) x_r_body6)
def r_callback_sink (x_r_body6 : (List Nat)) (x_r_k0 : r_sink) : Bool :=
  (match x_r_k0 with | (r_sink.r_Ignore x_r_q) => (r_listed x_r_body6 x_r_q) | (r_sink.r_Test x_r_y8 x_r_n0) => (match (r_listed x_r_body6 x_r_y8) with | true => (r_listed x_r_body6 x_r_n0) | false => false) | r_sink.r_Give0 => true | _ => false)
def r_receiver_node (x_r_g6 : r_program2) (x_r_count0 : Nat) (x_r_body6 : (List Nat)) (x_r_pc : Nat) : Bool :=
  (match (match x_r_g6 with | (r_program2.r_Program2 _ x_r_code0 _) => (x_r_code0 x_r_pc)) with | (Option.some x_r_n0) => (match x_r_n0 with | (r_node0.r_ApplyCallback x_r_args3 x_r_dst) => (match (r_forallb (r_callback_arg x_r_count0) x_r_args3) with | true => (r_callback_sink x_r_body6 x_r_dst) | false => false) | (r_node0.r_Eval2 x_r_e x_r_dst) => (match x_r_e with | (r_expression0.r_Atom0 x_r_e0) => (match x_r_e0 with | (r_expr.r_Lit _) => (match x_r_dst with | r_sink.r_Give0 => true | _ => false) | _ => false) | (r_expression0.r_Call0 _ _) => false) | _ => false) | Option.none => false)
def r_receiver_ok (x_r_g6 : r_program2) (x_r_count0 : Nat) (x_r_body6 : (List Nat)) (x_r_entry : Nat) : Bool :=
  (match (r_listed x_r_body6 x_r_entry) with | true => (r_forallb (r_receiver_node x_r_g6 x_r_count0 x_r_body6) x_r_body6) | false => false)
def r_forward (x_r_count0 : Nat) : (List r_argument0) :=
  (r_map (fun x_r_n0 => (r_argument0.r_Lend0 (r_access.r_Via x_r_n0 List.nil))) (r_seq 0 x_r_count0))
def r_incoming (x_r_stack0 : (List r_saved)) : (Option (Prod Nat Nat)) :=
  (match x_r_stack0 with | List.nil => Option.none | (List.cons x_r_s0 _) => (match (match x_r_s0 with | (r_saved.r_Saved _ _ _ x_r_destination1) => x_r_destination1) with | (r_sink.r_Carry x_r_fn x_r_count0 _) => (Option.some (Prod.mk x_r_fn x_r_count0)) | _ => Option.none))
def r_dispatch_node (x_r_g6 : r_program2) (x_r_f10 : r_activation) (x_r_stack0 : (List r_saved)) (x_r_op1 : r_node0) : (r_effect r_control2) :=
  (let x_r_go := (fun x_r_x15 => (r_control2.r_State0 x_r_f10 x_r_stack0 x_r_x15)); (match x_r_op1 with | (r_node0.r_PassCallback x_r_body6 x_r_receiver0 x_r_fn x_r_caps0 x_r_args3 x_r_dst) => (match (r_nth_error (match x_r_g6 with | (r_program2.r_Program2 x_r_functions _ _) => x_r_functions) x_r_receiver0) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_d2 x_r_entry) => (match (r_nth_error (match x_r_g6 with | (r_program2.r_Program2 x_r_functions _ _) => x_r_functions) x_r_fn) with | (Option.some x_r_p4) => (match x_r_p4 with | (Prod.mk x_r_lifted _) => (match (match (match (match (match (r_public_sink x_r_dst) with | true => (r_owned_signature x_r_d2) | false => false) with | true => (r_owned_signature x_r_lifted) | false => false) with | true => (r_capture_prefix (r_length x_r_caps0) (match x_r_d2 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) (match x_r_lifted with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters)) | false => false) with | true => (r_receiver_ok x_r_g6 (r_length x_r_caps0) x_r_body6 x_r_entry) | false => false) with | true => (r_effect.r_Next2 (x_r_go (r_phase.r_Compute1 (r_expression0.r_Call0 x_r_receiver0 (r_app (r_map (fun x_r_x15 => (r_argument0.r_Lend0 x_r_x15)) x_r_caps0) x_r_args3)) (r_sink.r_Carry x_r_fn (r_length x_r_caps0) x_r_dst)))) | false => r_effect.r_Bad)) | Option.none => r_effect.r_Bad)) | Option.none => r_effect.r_Bad) | (r_node0.r_ApplyCallback x_r_args3 x_r_dst) => (match (r_incoming x_r_stack0) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_fn x_r_count0) => (r_effect.r_Next2 (x_r_go (r_phase.r_Compute1 (r_expression0.r_Call0 x_r_fn (r_app (r_forward x_r_count0) x_r_args3)) x_r_dst)))) | Option.none => r_effect.r_Bad) | _ => (r_node_step x_r_f10 x_r_stack0 x_r_op1)))
def r_decode (x_r_g6 : r_program2) (x_r_k0 : r_control2) : (r_effect r_control2) :=
  (let x_r_f10 := (match x_r_k0 with | (r_control2.r_State0 x_r_here _ _) => x_r_here); (let x_r_stack0 := (match x_r_k0 with | (r_control2.r_State0 _ x_r_callers _) => x_r_callers); (let x_r_go := (fun x_r_x15 => (r_control2.r_State0 x_r_f10 x_r_stack0 x_r_x15)); (let x_r_i := (match x_r_f10 with | (r_activation.r_Frame1 x_r_layout_of _ _ _) => x_r_layout_of); (let x_r_c1 := (r_effective x_r_f10); (match (match x_r_k0 with | (r_control2.r_State0 _ _ x_r_doing) => x_r_doing) with | (r_phase.r_At0 x_r_p3) => (match (match x_r_g6 with | (r_program2.r_Program2 _ x_r_code0 _) => (x_r_code0 x_r_p3)) with | (Option.some x_r_op1) => (r_dispatch_node x_r_g6 x_r_f10 x_r_stack0 x_r_op1) | Option.none => r_effect.r_Bad) | (r_phase.r_Compute1 x_r_e x_r_dst) => (r_compute_step x_r_g6 x_r_f10 x_r_stack0 x_r_e x_r_dst) | (r_phase.r_Deliver1 x_r_v2 x_r_dst) => (r_deliver_step x_r_f10 x_r_stack0 x_r_v2 x_r_dst) | (r_phase.r_Gather x_r_d2 x_r_entry x_r_ps1 x_r_args3 x_r_slots2 x_r_gs1 x_r_outer2 x_r_dst) => (r_gather_step x_r_f10 x_r_stack0 x_r_d2 x_r_entry x_r_ps1 x_r_args3 x_r_slots2 x_r_gs1 x_r_outer2 x_r_dst) | (r_phase.r_Unwind x_r_why x_r_locks1) => (r_unwind_step x_r_g6 x_r_f10 x_r_stack0 x_r_why x_r_locks1) | (r_phase.r_Capture x_r_todo x_r_after1) => (match x_r_todo with | List.nil => (r_effect.r_Next2 (x_r_go x_r_after1)) | (List.cons x_r_p3 x_r_rest) => (match x_r_p3 with | (Prod.mk x_r_m2 x_r_p4) => (match (r_authorize0 x_r_i x_r_c1 (r_borrow_intent x_r_m2) (r_access.r_Owner x_r_p4)) with | (Option.some x_r_p5) => (match x_r_p5 with | (Prod.mk x_r_root1 x_r_via2) => (r_effect.r_Ready x_r_root1 (r_control2.r_State0 (r_rescope x_r_f10 (r_extend0 (match x_r_f10 with | (r_activation.r_Frame1 _ x_r_current _ _) => x_r_current) (r_lend_grant x_r_m2 x_r_root1 x_r_via2))) x_r_stack0 (r_phase.r_Capture x_r_rest x_r_after1)))) | Option.none => r_effect.r_Bad))) | (r_phase.r_Validate x_r_todo x_r_after1) => (match x_r_todo with | List.nil => (r_effect.r_Next2 (x_r_go x_r_after1)) | (List.cons x_r_p3 x_r_rest) => (match x_r_p3 with | (Prod.mk x_r_a0 x_r_mut0) => (match (r_authorize0 x_r_i x_r_c1 (match x_r_mut0 with | true => r_intent.r_Change | false => r_intent.r_Read) x_r_a0) with | (Option.some _) => (r_effect.r_ReadAtom x_r_i x_r_c1 (r_expr.r_CopyInt x_r_a0) (fun _ => (x_r_go (r_phase.r_Validate x_r_rest x_r_after1)))) | Option.none => r_effect.r_Bad))) | (r_phase.r_Restore x_r_outer2 x_r_q) => (r_effect.r_Next2 (r_control2.r_State0 (r_rescope x_r_f10 x_r_outer2) x_r_stack0 (r_phase.r_At0 x_r_q))) | (r_phase.r_SelectingMut x_r_n0 x_r_p3 x_r_z4 x_r_q x_r_t) => (r_select_with (fun x_r_x15 x_r_x16 x_r_x17 => (r_job0.r_WatchMut x_r_x15 x_r_x16 x_r_x17)) x_r_n0 x_r_p3 x_r_z4 x_r_q x_r_t x_r_go) | (r_phase.r_Selecting x_r_n0 x_r_p3 x_r_z4 x_r_q x_r_t) => (r_select x_r_n0 x_r_p3 x_r_z4 x_r_q x_r_t x_r_go) | (r_phase.r_CheckPath x_r_p3 x_r_after1) => (r_effect.r_Ready x_r_p3 (x_r_go x_r_after1)) | (r_phase.r_Breaking x_r_a0 x_r_v2 x_r_q) => (r_effect.r_Write0 x_r_i x_r_c1 x_r_a0 x_r_v2 (x_r_go (r_phase.r_At0 x_r_q))) | (r_phase.r_Jobs x_r_todo x_r_locks1 x_r_after1) => (match x_r_todo with | List.nil => (r_effect.r_Next2 (x_r_go x_r_after1)) | (List.cons x_r_a0 x_r_rest) => (let x_r_tail1 := (r_phase.r_Jobs x_r_rest x_r_locks1 x_r_after1); (match x_r_a0 with | (r_job0.r_WatchMut x_r_n0 x_r_p3 x_r_fs) => (let x_r_ns := (match x_r_f10 with | (r_activation.r_Frame1 _ _ _ x_r_names_of) => x_r_names_of); (match (r_extract x_r_n0 (match x_r_ns with | (r_names.r_Names _ _ x_r_writers) => x_r_writers)) with | (Option.some _) => r_effect.r_Bad | Option.none => (match (r_authorize0 x_r_i (r_protect x_r_c1 x_r_locks1) r_intent.r_Change (r_access.r_Owner x_r_p3)) with | (Option.some x_r_p4) => (match x_r_p4 with | (Prod.mk x_r_anchor _) => (let x_r_fresh := (r_replace x_r_ns (List.cons (r_writer0.r_Writer x_r_n0 x_r_p3 x_r_fs) (match x_r_ns with | (r_names.r_Names _ _ x_r_writers) => x_r_writers))); (r_effect.r_Ready x_r_anchor (r_control2.r_State0 (r_rename x_r_f10 x_r_fresh) x_r_stack0 (r_phase.r_CheckPath (r_subplace x_r_anchor x_r_fs) x_r_tail1))))) | Option.none => r_effect.r_Bad))) | (r_job0.r_SetMut x_r_n0 x_r_v2) => (match (r_private_access x_r_f10 x_r_n0) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_private0 x_r_a1) => (r_effect.r_Write0 x_r_i (r_protect x_r_private0 x_r_locks1) x_r_a1 x_r_v2 (x_r_go x_r_tail1))) | Option.none => r_effect.r_Bad) | (r_job0.r_LastMut x_r_n0) => (match (r_extract x_r_n0 (match (match x_r_f10 with | (r_activation.r_Frame1 _ _ _ x_r_names_of) => x_r_names_of) with | (r_names.r_Names _ _ x_r_writers) => x_r_writers)) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk _ x_r_rest') => (r_effect.r_Next2 (r_control2.r_State0 (r_rename x_r_f10 (r_replace (match x_r_f10 with | (r_activation.r_Frame1 _ _ _ x_r_names_of) => x_r_names_of) x_r_rest')) x_r_stack0 x_r_tail1))) | Option.none => r_effect.r_Bad) | (r_job0.r_Watch x_r_n0 x_r_p3 x_r_fs) => (match (r_authorize0 x_r_i (r_protect x_r_c1 x_r_locks1) r_intent.r_Read (r_access.r_Owner x_r_p3)) with | (Option.some x_r_p4) => (match x_r_p4 with | (Prod.mk x_r_anchor _) => (r_effect.r_Ready x_r_anchor (r_control2.r_State0 (r_rename x_r_f10 (r_bind0 (match x_r_f10 with | (r_activation.r_Frame1 _ _ _ x_r_names_of) => x_r_names_of) x_r_n0 x_r_anchor x_r_fs)) x_r_stack0 (r_phase.r_CheckPath (r_subplace x_r_anchor x_r_fs) x_r_tail1)))) | Option.none => r_effect.r_Bad) | (r_job0.r_WatchAt x_r_n0 x_r_a1 x_r_fs) => (match (r_authorize0 x_r_i (r_protect x_r_c1 x_r_locks1) r_intent.r_Read x_r_a1) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_anchor _) => (r_effect.r_Ready x_r_anchor (r_control2.r_State0 (r_rename x_r_f10 (r_bind0 (match x_r_f10 with | (r_activation.r_Frame1 _ _ _ x_r_names_of) => x_r_names_of) x_r_n0 x_r_anchor x_r_fs)) x_r_stack0 (r_phase.r_CheckPath (r_subplace x_r_anchor x_r_fs) x_r_tail1)))) | Option.none => r_effect.r_Bad) | (r_job0.r_TouchAt x_r_n0) => (match (r_selected (match x_r_f10 with | (r_activation.r_Frame1 _ _ _ x_r_names_of) => x_r_names_of) x_r_n0) with | (Option.some x_r_p3) => (r_effect.r_Ready x_r_p3 (x_r_go x_r_tail1)) | Option.none => r_effect.r_Bad) | (r_job0.r_Alias x_r_dst x_r_src0) => (match (r_change (match x_r_f10 with | (r_activation.r_Frame1 _ _ _ x_r_names_of) => x_r_names_of) (r_op0.r_AssignView x_r_dst x_r_src0)) with | (Option.some x_r_ns) => (r_effect.r_Next2 (r_control2.r_State0 (r_rename x_r_f10 x_r_ns) x_r_stack0 x_r_tail1)) | Option.none => r_effect.r_Bad) | (r_job0.r_Last0 x_r_n0) => (match (r_change (match x_r_f10 with | (r_activation.r_Frame1 _ _ _ x_r_names_of) => x_r_names_of) (r_op0.r_Last x_r_n0)) with | (Option.some x_r_ns) => (r_effect.r_Next2 (r_control2.r_State0 (r_rename x_r_f10 x_r_ns) x_r_stack0 x_r_tail1)) | Option.none => r_effect.r_Bad) | (r_job0.r_Touch x_r_n0) => (match (r_named x_r_f10 x_r_n0) with | (Option.some x_r_e) => (r_effect.r_ReadAtom x_r_i (r_protect x_r_c1 x_r_locks1) x_r_e (fun _ => (x_r_go x_r_tail1))) | Option.none => r_effect.r_Bad) | (r_job0.r_Inspect0 x_r_e) => (r_effect.r_ReadAtom x_r_i (r_protect x_r_c1 x_r_locks1) x_r_e (fun _ => (x_r_go x_r_tail1))) | (r_job0.r_Assign2 x_r_dst x_r_e) => (r_effect.r_ReadAtom x_r_i (r_protect x_r_c1 x_r_locks1) x_r_e (fun x_r_v2 => (x_r_go (r_phase.r_Install0 x_r_dst x_r_v2 x_r_locks1 x_r_tail1)))) | (r_job0.r_RetireLocal x_r_slot0) => (match (r_authorize0 x_r_i (r_protect x_r_c1 x_r_locks1) r_intent.r_Change (r_access.r_Owner (Prod.mk x_r_slot0 List.nil))) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_p4 _) => (r_effect.r_Retire0 x_r_p4 (x_r_go x_r_tail1))) | Option.none => r_effect.r_Bad) | r_job0.r_Raise0 => (r_effect.r_Panic r_reason.r_Explicit) | (r_job0.r_Assert1 x_r_b0) => (match x_r_b0 with | true => (r_effect.r_Next2 (x_r_go x_r_tail1)) | false => (r_effect.r_Panic r_reason.r_Assertion)) | (r_job0.r_Hook0 x_r_n0) => (r_effect.r_Emit0 (r_event.r_User x_r_n0) (x_r_go x_r_tail1))))) | (r_phase.r_Install0 x_r_a0 x_r_v2 x_r_locks1 x_r_after1) => (r_effect.r_Write0 x_r_i (r_protect x_r_c1 x_r_locks1) x_r_a0 x_r_v2 (x_r_go x_r_after1))))))))
def r_callee (x_r_t : r_ty) : r_definition0 :=
  (r_definition0.r_Def0 List.nil (r_result.r_Owned x_r_t) List.nil r_statement0.r_Skip0 (r_tail0.r_ReturnOwned0 (r_expression0.r_Atom0 (r_expr.r_Lit r_unit_val))))
def r_example_graph (x_r_t : r_ty) : r_program2 :=
  (r_program2.r_Program2 (List.cons (Prod.mk (r_callee x_r_t) 2) List.nil) (fun x_r_p3 => (match x_r_p3 with | Nat.zero => (Option.some (r_node0.r_Eval2 (r_expression0.r_Call0 0 List.nil) (r_sink.r_Ignore 1))) | (Nat.succ x_r_n0) => (match x_r_n0 with | Nat.zero => (Option.some (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit r_unit_val)) r_sink.r_Give0)) | (Nat.succ x_r_n1) => (match x_r_n1 with | Nat.zero => (Option.some (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit r_unit_val)) r_sink.r_Give0)) | (Nat.succ _) => Option.none)))) (fun _ => Option.none))
def r_unit0 : r_expr :=
  (r_expr.r_Lit r_unit_val)
def r_descriptor (x_r_ps1 : r_formals) (x_r_r1 : r_result) : r_definition0 :=
  (r_definition0.r_Def0 x_r_ps1 x_r_r1 List.nil r_statement0.r_Skip0 (r_tail0.r_ReturnOwned0 (r_expression0.r_Atom0 r_unit0)))
def r_plain : r_definition0 :=
  (r_descriptor List.nil (r_result.r_Owned r_int_ty))
def r_nested : r_program2 :=
  (r_program2.r_Program2 (List.cons (Prod.mk r_plain 4) List.nil) (fun x_r_p3 => (match x_r_p3 with | Nat.zero => (Option.some (r_node0.r_Open r_boundary.r_Block 1)) | (Nat.succ x_r_n0) => (match x_r_n0 with | Nat.zero => (Option.some (r_node0.r_Defer0 (List.cons (r_job0.r_Hook0 1) List.nil) 2)) | (Nat.succ x_r_n1) => (match x_r_n1 with | Nat.zero => (Option.some (r_node0.r_Eval2 (r_expression0.r_Call0 0 List.nil) r_sink.r_Give0)) | (Nat.succ x_r_n2) => (match x_r_n2 with | Nat.zero => Option.none | (Nat.succ x_r_n3) => (match x_r_n3 with | Nat.zero => (Option.some (r_node0.r_Open r_boundary.r_Block 5)) | (Nat.succ x_r_n4) => (match x_r_n4 with | Nat.zero => (Option.some (r_node0.r_Defer0 (List.cons (r_job0.r_Hook0 2) (List.cons (r_job0.r_Hook0 3) List.nil)) 6)) | (Nat.succ x_r_n5) => (match x_r_n5 with | Nat.zero => (Option.some (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_int_val (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XI r_positive.r_XH)))))) r_sink.r_Give0)) | (Nat.succ _) => Option.none)))))))) (fun _ => Option.none))
def r_never (_ : Nat) : Bool :=
  false
def r_run1 (x_r_g6 : r_program2) (x_r_fails : (Nat → Bool)) (x_r_m2 : r_store) : (Option (r_outcome4 r_control2)) :=
  (r_observe1 x_r_fails (r_decode x_r_g6) 80 (r_start4 0) x_r_m2 List.nil)
def r_x0 : r_place :=
  (Prod.mk 0 List.nil)
def r_initial0 : r_store :=
  (List.cons (r_occupied (r_int_val (r_z.r_Zpos (r_positive.r_XO (r_positive.r_XO r_positive.r_XH))))) List.nil)
def r_view0 : r_definition0 :=
  (r_descriptor (List.cons (Prod.mk r_passing.r_ByMut r_int_ty) List.nil) (r_result.r_View r_mode.r_Shared r_int_ty (r_origins.r_Named (List.cons 0 List.nil))))
def r_via : r_access :=
  (r_access.r_Via 0 List.nil)
def r_lend : r_argument0 :=
  (r_argument0.r_Lend0 (r_access.r_Owner r_x0))
def r_returning (x_r_cleanup0 : (List r_job0)) : r_program2 :=
  (r_program2.r_Program2 (List.cons (Prod.mk r_view0 3) List.nil) (fun x_r_p3 => (match x_r_p3 with | Nat.zero => (Option.some (r_node0.r_Eval2 (r_expression0.r_Call0 0 (List.cons r_lend List.nil)) (r_sink.r_BindView 1))) | (Nat.succ x_r_n0) => (match x_r_n0 with | Nat.zero => (Option.some (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt r_via)) r_sink.r_Give0)) | (Nat.succ x_r_n1) => (match x_r_n1 with | Nat.zero => Option.none | (Nat.succ x_r_n2) => (match x_r_n2 with | Nat.zero => (Option.some (r_node0.r_Open r_boundary.r_Block 4)) | (Nat.succ x_r_n3) => (match x_r_n3 with | Nat.zero => (Option.some (r_node0.r_Defer0 x_r_cleanup0 5)) | (Nat.succ x_r_n4) => (match x_r_n4 with | Nat.zero => (Option.some (r_node0.r_ReturnView1 0 List.nil)) | (Nat.succ _) => Option.none))))))) (fun _ => Option.none))
def r_overwrite : r_job0 :=
  (r_job0.r_Assign2 r_via (r_expr.r_Lit (r_int_val (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XO (r_positive.r_XO r_positive.r_XH)))))))
def r_receiver : r_definition0 :=
  (r_descriptor (List.cons (Prod.mk r_passing.r_ByMut r_int_ty) (List.cons (Prod.mk r_passing.r_ByTake r_int_ty) List.nil)) (r_result.r_Owned r_int_ty))
def r_argument_reader (x_r_m2 : r_passing) : r_definition0 :=
  (r_descriptor (List.cons (Prod.mk x_r_m2 r_int_ty) List.nil) (r_result.r_Owned r_int_ty))
def r_two_phase (x_r_m2 : r_passing) : r_program2 :=
  (r_program2.r_Program2 (List.cons (Prod.mk r_receiver 1) (List.cons (Prod.mk (r_argument_reader x_r_m2) 2) List.nil)) (fun x_r_p3 => (match x_r_p3 with | Nat.zero => (Option.some (r_node0.r_Eval2 (r_expression0.r_Call0 0 (List.cons r_lend (List.cons (r_argument0.r_TakeExpr (r_expression0.r_Call0 1 (List.cons r_lend List.nil))) List.nil))) r_sink.r_Give0)) | (Nat.succ x_r_n0) => (match x_r_n0 with | Nat.zero => (Option.some (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt (r_access.r_Owner (Prod.mk 1 List.nil)))) r_sink.r_Give0)) | (Nat.succ x_r_n1) => (match x_r_n1 with | Nat.zero => (Option.some (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt r_via)) r_sink.r_Give0)) | (Nat.succ _) => Option.none)))) (fun _ => Option.none))
def r_loops : r_program2 :=
  (r_program2.r_Program2 (List.cons (Prod.mk (r_definition0.r_Def0 List.nil (r_result.r_Owned r_int_ty) (List.cons r_int_ty List.nil) r_statement0.r_Skip0 (r_tail0.r_ReturnOwned0 (r_expression0.r_Atom0 r_unit0))) 3) List.nil) (fun x_r_p3 => (match x_r_p3 with | Nat.zero => (Option.some (r_node0.r_Open r_boundary.r_Block 1)) | (Nat.succ x_r_n0) => (match x_r_n0 with | Nat.zero => (Option.some (r_node0.r_Defer0 (List.cons (r_job0.r_Hook0 1) List.nil) 2)) | (Nat.succ x_r_n1) => (match x_r_n1 with | Nat.zero => (Option.some (r_node0.r_Eval2 (r_expression0.r_Call0 0 List.nil) r_sink.r_Give0)) | (Nat.succ x_r_n2) => (match x_r_n2 with | Nat.zero => (Option.some (r_node0.r_Open r_boundary.r_Block 4)) | (Nat.succ x_r_n3) => (match x_r_n3 with | Nat.zero => (Option.some (r_node0.r_Defer0 (List.cons (r_job0.r_Hook0 2) List.nil) 5)) | (Nat.succ x_r_n4) => (match x_r_n4 with | Nat.zero => (Option.some (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_int_val r_z.r_Z0))) (r_sink.r_Store0 (r_access.r_Owner r_x0) 6))) | (Nat.succ x_r_n5) => (match x_r_n5 with | Nat.zero => (Option.some (r_node0.r_Open (r_boundary.r_Iter 6 10) 7)) | (Nat.succ x_r_n6) => (match x_r_n6 with | Nat.zero => (Option.some (r_node0.r_Defer0 (List.cons (r_job0.r_Hook0 3) (List.cons (r_job0.r_Assign2 (r_access.r_Owner r_x0) (r_expr.r_Lit (r_int_val (r_z.r_Zpos r_positive.r_XH)))) List.nil)) 8)) | (Nat.succ x_r_n7) => (match x_r_n7 with | Nat.zero => (Option.some (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt (r_access.r_Owner r_x0))) (r_sink.r_Test 9 11))) | (Nat.succ x_r_n8) => (match x_r_n8 with | Nat.zero => (Option.some (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_int_val (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XI r_positive.r_XH)))))) r_sink.r_Leave)) | (Nat.succ x_r_n9) => (match x_r_n9 with | Nat.zero => (Option.some (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt (r_access.r_Owner r_x0))) r_sink.r_Give0)) | (Nat.succ x_r_n10) => (match x_r_n10 with | Nat.zero => (Option.some r_node0.r_Continue0) | (Nat.succ _) => Option.none))))))))))))) (fun _ => (Option.some (Prod.mk (r_access.r_Owner r_x0) 10))))
def r_drive (x_r_g6 : r_program2) (x_r_fuel : Nat) (x_r_r1 : (r_outcome4 r_control2)) : (r_outcome4 r_control2) :=
  (match x_r_fuel with | Nat.zero => x_r_r1 | (Nat.succ x_r_n0) => (match x_r_r1 with | (r_outcome4.r_More4 x_r_m2 x_r_log x_r_k0) => (r_drive x_r_g6 x_r_n0 (r_execute3 (fun _ => false) (r_decode x_r_g6 x_r_k0) x_r_m2 x_r_log)) | _ => x_r_r1))
def r_cells : (List (r_tree Option)) :=
  (List.cons (r_occupied (r_int_val (r_z.r_Zpos (r_positive.r_XO (r_positive.r_XO r_positive.r_XH))))) List.nil)
def r_grants0 : (List (Option r_grant)) :=
  (List.cons (Option.some (r_lend_grant r_mode.r_Exclusive (Prod.mk 0 List.nil) List.nil)) List.nil)
def r_sig0 (x_r_names0 : (List Nat)) : r_definition0 :=
  (r_definition0.r_Def0 (r_map (fun _ => (Prod.mk r_passing.r_ByMut r_int_ty)) x_r_names0) (r_result.r_View r_mode.r_Shared r_int_ty (r_origins.r_Named x_r_names0)) List.nil r_statement0.r_Skip0 (r_tail0.r_ReturnView0 (r_access.r_Via 0 List.nil)))
def r_graph0 : r_program2 :=
  (r_program2.r_Program2 List.nil (fun _ => (Option.some (r_node0.r_ReturnView1 0 List.nil))) (fun _ => Option.none))
def r_before (x_r_b0 : Nat) (x_r_names0 : (List Nat)) : r_config1 :=
  (r_config1.r_Running0 List.nil r_cells (r_layout.r_Layout x_r_b0 List.nil) r_empty_scope0 (r_control0.r_Finish0 (r_tail0.r_ReturnView0 (r_access.r_Via 0 List.nil))) (List.cons (r_frame1.r_Frame0 r_main_layout r_empty_scope0 (r_destination0.r_ViewDest0 (r_sig0 x_r_names0) r_grants0 r_statement0.r_Skip0 r_kont0.r_Stop0)) List.nil))
def r_caller : r_activation :=
  (r_activation.r_Frame1 r_main_layout r_empty_scope0 List.nil r_empty)
def r_run2 (x_r_b0 : Nat) (x_r_names0 : (List Nat)) (x_r_work : (List r_job0)) : (r_outcome4 r_control2) :=
  (r_drive r_graph0 4 (r_outcome4.r_More4 r_cells List.nil (r_control2.r_State0 (r_activation.r_Frame1 (r_layout.r_Layout x_r_b0 List.nil) r_empty_scope0 (List.cons (r_region0.r_Region0 r_boundary.r_Block r_empty_scope0 x_r_work) (List.cons (r_region0.r_Region0 (r_boundary.r_Iter 2 3) r_empty_scope0 List.nil) List.nil)) r_empty) (List.cons (r_saved.r_Saved r_caller (r_sig0 x_r_names0) r_grants0 (r_sink.r_BindView 1)) List.nil) (r_phase.r_At0 0))))
def r_invoke0 (x_r_r1 : r_request) (x_r_n0 : Nat) (x_r_args3 : (List r_argument0)) : r_control0 :=
  (match x_r_r1 with | (r_request.r_WantValue x_r_u) => (r_control0.r_Compute0 (r_expression0.r_Call0 x_r_n0 x_r_args3) x_r_u) | (r_request.r_WantView x_r_s0 x_r_k0) => (r_control0.r_Run1 (r_statement0.r_RefCall0 x_r_n0 x_r_args3 x_r_s0) x_r_k0))
def r_caller0 (x_r_i : r_layout) (x_r_regions0 : (List r_region0)) (x_r_c1 : r_scope0) : r_activation :=
  (r_activation.r_Frame1 x_r_i x_r_c1 x_r_regions0 r_empty)
def r_left (x_r_g6 : r_program2) : (r_layout → ((List r_frame1) → (r_store → (r_scope0 → (r_control0 → r_outcome1))))) :=
  (let x_r_t := (r_map r_fst (match x_r_g6 with | (r_program2.r_Program2 x_r_functions _ _) => x_r_functions)); (fun x_r_i x_r_src0 x_r_m2 x_r_c1 x_r_c2 => (r_advance1 (r_config1.r_Running0 x_r_t x_r_m2 x_r_i x_r_c1 x_r_c2 x_r_src0))))
def r_right (x_r_g6 : r_program2) (x_r_i : r_layout) (x_r_regions0 : (List r_region0)) (x_r_dst : (List r_saved)) (x_r_fails : (Nat → Bool)) (x_r_log : r_trace0) (x_r_m2 : r_store) (x_r_c1 : r_scope0) (x_r_p3 : r_phase) : (r_outcome4 r_control2) :=
  (r_execute3 x_r_fails (r_decode x_r_g6 (r_control2.r_State0 (r_caller0 x_r_i x_r_regions0 x_r_c1) x_r_dst x_r_p3)) x_r_m2 x_r_log)
def r_d0 : r_definition0 :=
  (r_definition0.r_Def0 (List.cons (Prod.mk r_passing.r_ByMut r_int_ty) List.nil) (r_result.r_Owned r_int_ty) (List.cons r_int_ty List.nil) r_statement0.r_Skip0 (r_tail0.r_ReturnOwned0 (r_expression0.r_Atom0 (r_expr.r_Lit (r_int_val (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XI r_positive.r_XH))))))))
def r_g : r_program2 :=
  (r_program2.r_Program2 (List.cons (Prod.mk r_d0 3) (List.cons (Prod.mk r_d0 9) List.nil)) (fun _ => Option.none) (fun _ => Option.none))
def r_m0 : (List (r_tree Option)) :=
  (List.cons (r_occupied (r_int_val (r_z.r_Zpos (r_positive.r_XO (r_positive.r_XO r_positive.r_XH))))) List.nil)
def r_gs : (List (Option r_grant)) :=
  (List.cons (Option.some (r_lend_grant r_mode.r_Exclusive (Prod.mk 0 List.nil) List.nil)) List.nil)
def r_c : r_scope0 :=
  (r_protect r_empty_scope0 (List.cons (Prod.mk r_mode.r_Shared (Prod.mk 0 List.nil)) List.nil))
def r_r0 : r_request :=
  (r_request.r_WantValue (r_consumer0.r_Discard0 r_kont0.r_Stop0))
def r_k : r_sink :=
  (r_sink.r_Ignore 2)
def r_args : (List r_argument0) :=
  (List.cons (r_argument0.r_Lend0 (r_access.r_Owner (Prod.mk 0 List.nil))) List.nil)
def r_source : (r_store → (r_scope0 → (r_control0 → r_outcome1))) :=
  (r_left r_g r_main_layout List.nil)
def r_target0 : (r_store → (r_scope0 → (r_phase → (r_outcome4 r_control2)))) :=
  (r_right r_g r_main_layout List.nil List.nil (fun _ => false) List.nil)
def r_slots1 : (List (r_tree Option)) :=
  (List.cons (r_empty_cells r_int_ty) List.nil)
def r_enter_s (x_r_n0 : r_store) : r_outcome1 :=
  (r_source x_r_n0 r_c (r_control0.r_Arguments r_d0 List.nil List.nil r_slots1 r_gs r_empty_scope0 r_r0))
def r_enter_g (x_r_n0 : r_store) : (r_outcome4 r_control2) :=
  (r_target0 x_r_n0 r_c (r_phase.r_Gather r_d0 9 List.nil List.nil r_slots1 r_gs r_empty_scope0 r_k))
def r_watch : r_job0 :=
  (r_job0.r_Watch 0 r_x0 List.nil)
def r_clear : r_job0 :=
  (r_job0.r_Assign2 (r_access.r_Owner r_x0) (r_expr.r_Lit (r_int_val r_z.r_Z0)))
def r_ret : r_node0 :=
  (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_int_val (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XI r_positive.r_XH)))))) r_sink.r_Give0)
def r_graph1 (x_r_nodes1 : (List r_node0)) : r_program2 :=
  (r_program2.r_Program2 List.nil (r_nth_error x_r_nodes1) (fun _ => Option.none))
def r_last_use : r_program2 :=
  (r_graph1 (List.cons (r_node0.r_Open r_boundary.r_Block 1) (List.cons (r_node0.r_Perform0 r_watch 2) (List.cons (r_node0.r_Defer0 (List.cons r_clear List.nil) 3) (List.cons (r_node0.r_Perform0 (r_job0.r_Touch 0) 4) (List.cons (r_node0.r_Perform0 (r_job0.r_Last0 0) 5) (List.cons r_ret List.nil)))))))
def x_r_build1 (x_r_p3 : Nat) (x_r_js : List r_job0) : List r_node0 := (match x_r_js with | List.nil => (List.cons r_ret List.nil) | (List.cons x_r_a0 x_r_rest) => (List.cons (r_node0.r_Perform0 x_r_a0 (Nat.add x_r_p3 1)) (x_r_build1 (Nat.add x_r_p3 1) x_r_rest)))
def r_chain (x_r_xs1 : List r_job0) : r_program2 := (r_graph1 (x_r_build1 0 x_r_xs1))
def r_pair : (r_tree r_erased) :=
  (r_tree.r_Record r_int_ty r_int_ty)
def r_pair_value : (r_tree r_carrier) :=
  (r_tree.r_Record (r_int_val (r_z.r_Zpos (r_positive.r_XI r_positive.r_XH))) (r_int_val (r_z.r_Zpos (r_positive.r_XO (r_positive.r_XO r_positive.r_XH)))))
def r_pair_store : r_store :=
  (List.cons (r_occupied r_pair_value) List.nil)
def r_field1 (x_r_f10 : r_field) : r_place :=
  (Prod.mk 0 (List.cons x_r_f10 List.nil))
def r_replace_pair : r_job0 :=
  (r_job0.r_Assign2 (r_access.r_Owner r_x0) (r_expr.r_Lit r_pair_value))
def r_change_other : r_job0 :=
  (r_job0.r_Assign2 (r_access.r_Owner (r_field1 r_field.r_Snd)) (r_expr.r_Lit (r_int_val (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XO (r_positive.r_XO r_positive.r_XH)))))))
inductive r_payload  : Type where
  | r_Number : r_payload
  | r_OwnedToken : r_payload
inductive r_order0  : Type where
  | r_ReadFirst : r_order0
  | r_ReplaceFirst : r_order0
inductive r_arm  : Type where
  | r_Arm : r_payload → r_order0 → (Option r_z) → r_arm
def r_encode (x_r_v2 : (Option r_z)) : r_value :=
  (match x_r_v2 with | (Option.some x_r_z4) => (r_tree.r_Record (r_int_val (r_z.r_Zpos r_positive.r_XH)) (r_int_val x_r_z4)) | Option.none => (r_tree.r_Record (r_int_val r_z.r_Z0) (r_int_val r_z.r_Z0)))
def r_memory (x_r_tag : (Option r_z)) (x_r_scratch : r_z) (x_r_output : r_z) : r_store :=
  (List.cons (r_occupied (r_encode x_r_tag)) (List.cons (r_occupied (r_int_val x_r_scratch)) (List.cons (r_occupied (r_int_val x_r_output)) List.nil)))
def r_tmp : r_place :=
  (Prod.mk 1 List.nil)
def r_result_slot : r_place :=
  (Prod.mk 2 List.nil)
def r_copy (x_r_p3 : r_place) (x_r_dst : r_sink) : r_node0 :=
  (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt (r_access.r_Owner x_r_p3))) x_r_dst)
def r_bind1 (x_r_k0 : r_payload) (x_r_q : Nat) : r_node0 :=
  (match x_r_k0 with | r_payload.r_Number => (r_copy (r_field1 r_field.r_Snd) (r_sink.r_Store0 (r_access.r_Owner r_tmp) x_r_q)) | r_payload.r_OwnedToken => (r_node0.r_Perform0 (r_job0.r_Watch 0 r_x0 (List.cons r_field.r_Snd List.nil)) x_r_q))
def r_read_binding (x_r_k0 : r_payload) (x_r_q : Nat) : r_node0 :=
  (let x_r_dst := (r_sink.r_Store0 (r_access.r_Owner r_result_slot) x_r_q); (match x_r_k0 with | r_payload.r_Number => (r_copy r_tmp x_r_dst) | r_payload.r_OwnedToken => (r_node0.r_ReadNamed 0 x_r_dst)))
def r_replace0 (x_r_v2 : (Option r_z)) (x_r_q : Nat) : r_node0 :=
  (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_encode x_r_v2))) (r_sink.r_Store0 (r_access.r_Owner r_x0) x_r_q))
def r_lower (x_r_a0 : r_arm) : r_program2 :=
  (let x_r_k0 := (match x_r_a0 with | (r_arm.r_Arm x_r_kind _ _) => x_r_kind); (let x_r_first := (match (match x_r_a0 with | (r_arm.r_Arm _ x_r_sequence _) => x_r_sequence) with | r_order0.r_ReadFirst => 2 | r_order0.r_ReplaceFirst => 4); (let x_r_after_read := (match (match x_r_a0 with | (r_arm.r_Arm _ x_r_sequence _) => x_r_sequence) with | r_order0.r_ReadFirst => 4 | r_order0.r_ReplaceFirst => 5); (let x_r_after_write := (match (match x_r_a0 with | (r_arm.r_Arm _ x_r_sequence _) => x_r_sequence) with | r_order0.r_ReadFirst => 5 | r_order0.r_ReplaceFirst => 2); (r_graph1 (List.cons (r_copy (r_field1 r_field.r_Fst) (r_sink.r_Test 1 6)) (List.cons (r_bind1 x_r_k0 x_r_first) (List.cons (r_read_binding x_r_k0 (match x_r_k0 with | r_payload.r_Number => x_r_after_read | r_payload.r_OwnedToken => 3)) (List.cons (r_node0.r_Perform0 (r_job0.r_Last0 0) x_r_after_read) (List.cons (r_replace0 (match x_r_a0 with | (r_arm.r_Arm _ _ x_r_replacement0) => x_r_replacement0) x_r_after_write) (List.cons (r_copy r_result_slot r_sink.r_Give0) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_int_val (r_z.r_Zneg r_positive.r_XH)))) r_sink.r_Give0) List.nil))))))))))))
def r_tag_write (x_r_anchor : r_place) (x_r_fs : r_path) : r_program2 :=
  (r_graph1 (List.cons (r_node0.r_Perform0 (r_job0.r_Watch 0 x_r_anchor x_r_fs) 1) (List.cons (r_node0.r_Perform0 (r_job0.r_Assign2 (r_access.r_Owner (r_field1 r_field.r_Fst)) (r_expr.r_Lit (r_int_val r_z.r_Z0))) 2) (List.cons (r_node0.r_ReadNamed 0 r_sink.r_Give0) List.nil))))
def r_mut_call (x_r_release : Bool) : r_program2 :=
  (r_program2.r_Program2 (List.cons (Prod.mk (r_descriptor (List.cons (Prod.mk r_passing.r_ByMut r_pair) List.nil) (r_result.r_Owned r_int_ty)) 5) List.nil) (r_nth_error (List.cons (r_node0.r_Perform0 (r_job0.r_Watch 0 r_x0 (List.cons r_field.r_Snd List.nil)) 1) (List.cons (match x_r_release with | true => (r_node0.r_Perform0 (r_job0.r_Touch 0) 2) | false => (r_node0.r_Eval2 (r_expression0.r_Call0 0 (List.cons r_lend List.nil)) (r_sink.r_Ignore 4))) (List.cons (r_node0.r_Perform0 (r_job0.r_Last0 0) 3) (List.cons (r_node0.r_Eval2 (r_expression0.r_Call0 0 (List.cons r_lend List.nil)) r_sink.r_Give0) (List.cons (r_node0.r_ReadNamed 0 r_sink.r_Give0) (List.cons r_ret List.nil))))))) (fun _ => Option.none))
def r_halt : r_node0 :=
  (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit r_unit_val)) r_sink.r_Give0)
def r_build0 (x_r_s0 : r_statement0) (x_r_base0 : Nat) (x_r_out : Nat) : (Option (Prod Nat (List r_node0))) :=
  (match x_r_s0 with | r_statement0.r_Skip0 => (Option.some (Prod.mk x_r_out List.nil)) | (r_statement0.r_Eval0 x_r_e0) => (match x_r_e0 with | (r_expression0.r_Atom0 x_r_e) => (Option.some (Prod.mk x_r_base0 (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 x_r_e) (r_sink.r_Ignore x_r_out)) List.nil))) | (r_expression0.r_Call0 _ _) => Option.none) | (r_statement0.r_Assign0 x_r_a0 x_r_e0) => (match x_r_e0 with | (r_expression0.r_Atom0 x_r_e) => (Option.some (Prod.mk x_r_base0 (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 x_r_e) (r_sink.r_Store0 x_r_a0 x_r_out)) List.nil))) | (r_expression0.r_Call0 _ _) => Option.none) | (r_statement0.r_Seq0 x_r_l x_r_r1) => (match (r_build0 x_r_r1 x_r_base0 x_r_out) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_mid x_r_b0) => (match (r_build0 x_r_l (r_add x_r_base0 (r_length x_r_b0)) x_r_mid) with | (Option.some x_r_p4) => (match x_r_p4 with | (Prod.mk x_r_pc x_r_a0) => (Option.some (Prod.mk x_r_pc (r_app x_r_b0 x_r_a0)))) | Option.none => Option.none)) | Option.none => Option.none) | (r_statement0.r_If0 x_r_e0 x_r_l x_r_r1) => (match x_r_e0 with | (r_expression0.r_Atom0 x_r_e) => (match (r_build0 x_r_l (Nat.add x_r_base0 1) x_r_out) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_y8 x_r_a0) => (match (r_build0 x_r_r1 (r_add (Nat.add x_r_base0 1) (r_length x_r_a0)) x_r_out) with | (Option.some x_r_p4) => (match x_r_p4 with | (Prod.mk x_r_n0 x_r_b0) => (Option.some (Prod.mk x_r_base0 (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 x_r_e) (r_sink.r_Test x_r_y8 x_r_n0)) (r_app x_r_a0 x_r_b0))))) | Option.none => Option.none)) | Option.none => Option.none) | (r_expression0.r_Call0 _ _) => Option.none) | (r_statement0.r_While0 x_r_e0 x_r_b0) => (match x_r_e0 with | (r_expression0.r_Atom0 x_r_e) => (match (r_build0 x_r_b0 (Nat.add x_r_base0 1) x_r_base0) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_pc x_r_a0) => (Option.some (Prod.mk x_r_base0 (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 x_r_e) (r_sink.r_Test x_r_pc x_r_out)) x_r_a0)))) | Option.none => Option.none) | (r_expression0.r_Call0 _ _) => Option.none) | (r_statement0.r_Borrow0 x_r_m2 x_r_src0 x_r_b0) => (match (r_build0 x_r_b0 (Nat.add x_r_base0 1) x_r_base0) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_pc x_r_a0) => (Option.some (Prod.mk (r_add (Nat.add x_r_base0 1) (r_length x_r_a0)) (List.cons (r_node0.r_FallTo0 x_r_out) (r_app x_r_a0 (List.cons (r_node0.r_Borrow2 x_r_m2 x_r_src0 x_r_pc) List.nil)))))) | Option.none => Option.none) | (r_statement0.r_RefCall0 _ _ _) => Option.none)
def r_lower0 (x_r_s0 : r_statement0) : (Option (Prod r_program2 Nat)) :=
  (match (r_build0 x_r_s0 1 0) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_pc x_r_nodes1) => (Option.some (Prod.mk (r_program2.r_Program2 List.nil (r_nth_error (List.cons r_halt x_r_nodes1)) (fun _ => Option.none)) x_r_pc))) | Option.none => Option.none)
def r_test : r_expression0 :=
  (r_expression0.r_Atom0 (r_expr.r_CopyInt (r_access.r_Owner r_x0)))
def r_set0 (x_r_a0 : r_access) (x_r_z4 : r_z) : r_statement0 :=
  (r_statement0.r_Assign0 x_r_a0 (r_expression0.r_Atom0 (r_expr.r_Lit (r_int_val x_r_z4))))
def r_loop0 : r_statement0 :=
  (r_statement0.r_While0 r_test (r_statement0.r_Borrow0 r_mode.r_Exclusive (r_access.r_Owner r_x0) (r_set0 r_via r_z.r_Z0)))
def r_good : r_statement0 :=
  (r_statement0.r_Seq0 r_loop0 (r_statement0.r_If0 r_test r_statement0.r_Skip0 (r_set0 (r_access.r_Owner r_x0) (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XI r_positive.r_XH))))))
def r_target1 : r_program2 :=
  (r_graph1 (List.cons r_halt (List.cons (r_node0.r_Eval2 r_test (r_sink.r_Test 0 2)) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_int_val (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XI r_positive.r_XH)))))) (r_sink.r_Store0 (r_access.r_Owner r_x0) 0)) (List.cons (r_node0.r_Eval2 r_test (r_sink.r_Test 6 1)) (List.cons (r_node0.r_FallTo0 3) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_int_val r_z.r_Z0))) (r_sink.r_Store0 r_via 4)) (List.cons (r_node0.r_Borrow2 r_mode.r_Exclusive (r_access.r_Owner r_x0) 5) List.nil))))))))
def r_spin : r_statement0 :=
  (r_statement0.r_While0 (r_expression0.r_Atom0 (r_expr.r_Lit (r_int_val (r_z.r_Zpos r_positive.r_XH)))) (r_statement0.r_Seq0 r_statement0.r_Skip0 r_statement0.r_Skip0))
def r_spinning : r_program2 :=
  (r_program2.r_Program2 List.nil (r_nth_error (List.cons r_halt (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_int_val (r_z.r_Zpos r_positive.r_XH)))) (r_sink.r_Test 1 0)) List.nil))) (fun _ => Option.none))
inductive r_layout0  : Type where
  | r_Layout0 : (r_place → Nat) → (r_place → (Option Nat)) → r_layout0
def r_child (x_r_p3 : r_place) (x_r_f10 : r_field) : (Prod Nat (List r_field)) :=
  (Prod.mk (r_fst x_r_p3) (r_app (r_snd x_r_p3) (List.cons x_r_f10 List.nil)))
def r_pair0 (x_r_h : (Option Nat)) (x_r_a0 : r_cell) (x_r_b0 : r_cell) : r_cell :=
  (match x_r_a0 with | r_cell.r_Absent => (match x_r_b0 with | r_cell.r_Absent => r_cell.r_Absent | _ => (r_cell.r_Pair0 x_r_h x_r_a0 x_r_b0)) | _ => (r_cell.r_Pair0 x_r_h x_r_a0 x_r_b0))
def r_project (x_r_l : r_layout0) (x_r_p3 : r_place) (x_r_x15 : (r_tree Option)) : r_cell :=
  (match x_r_x15 with | (r_tree.r_Int x_r_o) => (match x_r_o with | (Option.some _) => (r_cell.r_Leaf (match x_r_l with | (r_layout0.r_Layout0 x_r_leaf _) => (x_r_leaf x_r_p3))) | Option.none => r_cell.r_Absent) | (r_tree.r_Unit x_r_o) => (match x_r_o with | (Option.some _) => (r_cell.r_Leaf (match x_r_l with | (r_layout0.r_Layout0 x_r_leaf _) => (x_r_leaf x_r_p3))) | Option.none => r_cell.r_Absent) | (r_tree.r_Record x_r_a0 x_r_b0) => (r_pair0 (match x_r_l with | (r_layout0.r_Layout0 _ x_r_hook) => (x_r_hook x_r_p3)) (r_project x_r_l (r_child x_r_p3 r_field.r_Fst) x_r_a0) (r_project x_r_l (r_child x_r_p3 r_field.r_Snd) x_r_b0)))
def r_old0 (x_r_l : r_layout0) (x_r_m2 : (List (r_tree Option))) (x_r_p3 : r_place) : r_cell :=
  (match (r_get x_r_m2 x_r_p3) with | (Option.some x_r_x15) => (r_project x_r_l x_r_p3 x_r_x15) | Option.none => r_cell.r_Absent)
def r_bindings (x_r_l : r_layout0) (x_r_base0 : Nat) (x_r_xs1 : r_store) : (List r_binding) :=
  (match x_r_xs1 with | List.nil => List.nil | (List.cons x_r_x15 x_r_rest) => (let x_r_tail1 := (r_bindings x_r_l (Nat.add x_r_base0 1) x_r_rest); (match (r_project x_r_l (Prod.mk x_r_base0 List.nil) x_r_x15) with | r_cell.r_Absent => x_r_tail1 | x_r_x16 => (List.cons (Prod.mk x_r_base0 x_r_x16) x_r_tail1))))
def r_movable (x_r_l : r_layout0) (x_r_p3 : r_place) (x_r_fs : (List r_field)) : Bool :=
  (match x_r_fs with | List.nil => true | (List.cons x_r_f10 x_r_rest) => (match (match x_r_l with | (r_layout0.r_Layout0 _ x_r_hook) => (x_r_hook x_r_p3)) with | (Option.some _) => false | Option.none => (r_movable x_r_l (r_child x_r_p3 x_r_f10) x_r_rest)))
inductive r_request0  : Type where
  | r_Plain : r_request0
  | r_Moving : r_place → r_request0
  | r_Replacing : r_place → r_request0
  | r_Leaving : r_place → r_request0
  | r_Popping : Nat → r_request0
def r_request_of (x_r_op1 : (r_effect r_control2)) : r_request0 :=
  (match x_r_op1 with | (r_effect.r_ReadAtom x_r_i _ x_r_e _) => (match x_r_e with | (r_expr.r_Move x_r_p3) => (r_request0.r_Moving (r_local x_r_i x_r_p3)) | _ => r_request0.r_Plain) | (r_effect.r_Write0 x_r_i x_r_c1 x_r_a0 _ _) => (match (r_authorize0 x_r_i x_r_c1 r_intent.r_Change x_r_a0) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_p4 _) => (r_request0.r_Replacing x_r_p4)) | Option.none => r_request0.r_Plain) | (r_effect.r_Retire0 x_r_p3 _) => (r_request0.r_Leaving x_r_p3) | (r_effect.r_Pop x_r_b0 _) => (r_request0.r_Popping x_r_b0) | (r_effect.r_Project x_r_b0 _ _ _ _ _ _) => (r_request0.r_Popping x_r_b0) | (r_effect.r_Finish1 _) => (r_request0.r_Popping 0) | _ => r_request0.r_Plain)
def r_departing (x_r_l : r_layout0) (x_r_m2 : (List (r_tree Option))) (x_r_b0 : Nat) : (List r_binding) :=
  (r_bindings x_r_l x_r_b0 (r_skipn x_r_b0 x_r_m2))
def r_plan (x_r_l : r_layout0) (x_r_m2 : (List (r_tree Option))) (x_r_r1 : r_request0) : (Option (List r_event)) :=
  (match x_r_r1 with | r_request0.r_Plain => (Option.some List.nil) | (r_request0.r_Moving x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_x15 x_r_fs) => (match (r_movable x_r_l (Prod.mk x_r_x15 List.nil) x_r_fs) with | true => (Option.some List.nil) | false => Option.none)) | (r_request0.r_Replacing x_r_p3) => (let x_r_x15 := (r_old0 x_r_l x_r_m2 x_r_p3); (match (r_legal x_r_x15) with | true => (r_option_map (fun x_r_es => (List.cons r_event.r_Evaluated (r_app x_r_es (List.cons r_event.r_Install List.nil)))) (r_execute1 (r_nodes x_r_x15) (List.cons (r_task.r_Visit x_r_x15) List.nil))) | false => Option.none)) | (r_request0.r_Leaving x_r_p3) => (let x_r_x15 := (r_old0 x_r_l x_r_m2 x_r_p3); (match (r_legal x_r_x15) with | true => (r_execute1 (r_cost (r_schedule (List.cons (Prod.mk (r_fst x_r_p3) x_r_x15) List.nil))) (r_schedule (List.cons (Prod.mk (r_fst x_r_p3) x_r_x15) List.nil))) | false => Option.none)) | (r_request0.r_Popping x_r_b0) => (let x_r_bs := (r_departing x_r_l x_r_m2 x_r_b0); (match (r_forallb (fun x_r_item => (r_legal (r_snd x_r_item))) x_r_bs) with | true => (r_execute1 (r_cost (r_schedule x_r_bs)) (r_schedule x_r_bs)) | false => Option.none)))
def r_failing (x_r_fails : (Nat → Bool)) (x_r_e : r_event) : (Option Nat) :=
  (match x_r_e with | (r_event.r_User x_r_n0) => (match (x_r_fails x_r_n0) with | true => (Option.some x_r_n0) | false => Option.none) | _ => Option.none)
def r_drain0 (x_r_fails : (Nat → Bool)) (x_r_m2 : r_store) (x_r_log : r_trace0) (x_r_es : (List r_event)) (x_r_commit : (r_trace0 → (r_outcome4 r_control2))) : (r_outcome4 r_control2) :=
  (match x_r_es with | List.nil => (x_r_commit x_r_log) | (List.cons x_r_e x_r_rest) => (let x_r_next0 := (r_app x_r_log (List.cons x_r_e List.nil)); (match (r_failing x_r_fails x_r_e) with | (Option.some x_r_n0) => (r_outcome4.r_Aborted0 (r_reason.r_HookPanic x_r_n0) x_r_m2 x_r_next0) | Option.none => (r_drain0 x_r_fails x_r_m2 x_r_next0 x_r_rest x_r_commit))))
def r_advance4 (x_r_l : r_layout0) (x_r_fails : (Nat → Bool)) (x_r_g6 : r_program2) (x_r_k0 : r_control2) (x_r_m2 : (List (r_tree Option))) (x_r_log : r_trace0) : (r_outcome4 r_control2) :=
  (let x_r_op1 := (r_decode x_r_g6 x_r_k0); (match (r_plan x_r_l x_r_m2 (r_request_of x_r_op1)) with | (Option.some x_r_es) => (match (r_execute3 x_r_fails x_r_op1 x_r_m2 x_r_log) with | r_outcome4.r_Wrong4 => r_outcome4.r_Wrong4 | _ => (r_drain0 x_r_fails x_r_m2 x_r_log x_r_es (r_execute3 x_r_fails x_r_op1 x_r_m2))) | Option.none => r_outcome4.r_Wrong4))
def r_observe2 (x_r_fuel : Nat) (x_r_l : r_layout0) (x_r_fails : (Nat → Bool)) (x_r_g6 : r_program2) (x_r_k0 : r_control2) (x_r_m2 : (List (r_tree Option))) (x_r_log : r_trace0) : (Option (r_outcome4 r_control2)) :=
  (match x_r_fuel with | Nat.zero => Option.none | (Nat.succ x_r_n0) => (match (r_advance4 x_r_l x_r_fails x_r_g6 x_r_k0 x_r_m2 x_r_log) with | (r_outcome4.r_More4 x_r_n1 x_r_t x_r_j) => (r_observe2 x_r_n0 x_r_l x_r_fails x_r_g6 x_r_j x_r_n1 x_r_t) | x_r_x15 => (Option.some x_r_x15)))
def r_plain0 (x_r_ids0 : (r_place → Nat)) : r_layout0 :=
  (r_layout0.r_Layout0 x_r_ids0 (fun _ => Option.none))
def r_ids (x_r_p3 : r_place) : Nat :=
  (match (r_snd x_r_p3) with | List.nil => (r_fst x_r_p3) | (List.cons x_r_f10 _) => (match x_r_f10 with | r_field.r_Fst => 10 | r_field.r_Snd => 11))
def r_ordinary_layout : r_layout0 :=
  (r_plain0 r_ids)
def r_hooked : r_layout0 :=
  (r_layout0.r_Layout0 r_ids (fun x_r_p3 => (match (r_snd x_r_p3) with | List.nil => (Option.some 8) | (List.cons _ _) => Option.none)))
def r_run3 (x_r_l : r_layout0) (x_r_fails : (Nat → Bool)) (x_r_g6 : r_program2) (x_r_m2 : (List (r_tree Option))) : (Option (r_outcome4 r_control2)) :=
  (r_observe2 100 x_r_l x_r_fails x_r_g6 (r_start4 0) x_r_m2 List.nil)
def r_block : r_program2 :=
  (r_graph1 (List.cons (r_node0.r_Open r_boundary.r_Block 1) (List.cons (r_node0.r_Declare 0 2) (List.cons (r_node0.r_Defer0 (List.cons (r_job0.r_Inspect0 (r_expr.r_Move r_x0)) List.nil) 3) (List.cons (r_node0.r_Declare 1 4) (List.cons r_ret List.nil))))))
def r_self_move : r_program2 :=
  (r_graph1 (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Move r_x0)) (r_sink.r_Store0 (r_access.r_Owner r_x0) 1)) (List.cons r_ret List.nil)))
def r_replacement : r_program2 :=
  (r_graph1 (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit r_pair_value)) (r_sink.r_Store0 (r_access.r_Owner r_x0) 1)) (List.cons r_ret List.nil)))
def r_partial : r_program2 :=
  (r_graph1 (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Move (r_field1 r_field.r_Fst))) (r_sink.r_Ignore 1)) (List.cons r_ret List.nil)))
def r_local_call : r_program2 :=
  (r_program2.r_Program2 (List.cons (Prod.mk (r_definition0.r_Def0 List.nil (r_result.r_Owned r_int_ty) (List.cons r_int_ty List.nil) r_statement0.r_Skip0 (r_tail0.r_ReturnOwned0 (r_expression0.r_Atom0 r_unit0))) 1) List.nil) (fun x_r_pc => (match x_r_pc with | Nat.zero => (Option.some (r_node0.r_Eval2 (r_expression0.r_Call0 0 List.nil) r_sink.r_Give0)) | (Nat.succ x_r_n0) => (match x_r_n0 with | Nat.zero => (Option.some (r_node0.r_Open r_boundary.r_Block 2)) | (Nat.succ x_r_n1) => (match x_r_n1 with | Nat.zero => (Option.some (r_node0.r_Defer0 (List.cons (r_job0.r_Hook0 5) List.nil) 3)) | (Nat.succ x_r_n2) => (match x_r_n2 with | Nat.zero => (Option.some (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_int_val (r_z.r_Zpos (r_positive.r_XO r_positive.r_XH))))) (r_sink.r_Store0 (r_access.r_Owner r_x0) 4))) | (Nat.succ x_r_n3) => (match x_r_n3 with | Nat.zero => (Option.some r_ret) | (Nat.succ _) => Option.none)))))) (fun _ => Option.none))
def r_dynamic : r_program2 :=
  (r_graph1 (List.cons (r_node0.r_Open r_boundary.r_Block 1) (List.cons (r_node0.r_Defer0 (List.cons (r_job0.r_Hook0 9) List.nil) 2) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Move (Prod.mk 1 List.nil))) (r_sink.r_IndexInto 0 r_x0 3)) (List.cons (r_node0.r_ReadNamed 0 r_sink.r_Give0) List.nil)))))
def r_input (x_r_z4 : r_z) : (List (r_tree Option)) :=
  (r_app r_pair_store (List.cons (r_occupied (r_int_val x_r_z4)) List.nil))
def r_moved : r_store :=
  (r_app r_pair_store (List.cons (r_tree.r_Int Option.none) List.nil))
def r_change0 : (Option r_body) :=
  (Option.some (r_body.r_ChangeTo 0 List.nil (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XO (r_positive.r_XO r_positive.r_XH))))))
def r_closure (x_r_m2 : r_mode) (x_r_us : (List r_use)) : r_program2 :=
  (r_graph1 (List.cons (r_node0.r_WithClosure (List.cons (Prod.mk x_r_m2 r_x0) List.nil) r_change0 x_r_us 1) (List.cons r_ret List.nil)))
def r_twice : r_program2 :=
  (r_closure r_mode.r_Exclusive (List.cons r_use.r_Call1 (List.cons r_use.r_Call1 List.nil)))
def r_combined : r_program2 :=
  (r_graph1 (List.cons (r_node0.r_Open r_boundary.r_Block 1) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_int_val r_z.r_Z0))) (r_sink.r_IndexInto 0 r_x0 2)) (List.cons (r_node0.r_Defer0 (List.cons r_replace_pair List.nil) 3) (List.cons (r_node0.r_WithClosure (List.cons (Prod.mk r_mode.r_Shared (r_field1 r_field.r_Snd)) List.nil) (Option.some (r_body.r_Inspect 0 List.nil)) (List.cons r_use.r_Call1 List.nil) 4) (List.cons (r_node0.r_Perform0 (r_job0.r_Touch 0) 5) (List.cons (r_node0.r_Perform0 (r_job0.r_Last0 0) 6) (List.cons r_ret List.nil))))))))
def r_copied : r_program2 :=
  (r_graph1 (List.cons (r_node0.r_Open r_boundary.r_Block 1) (List.cons (r_node0.r_Defer0 (List.cons r_replace_pair List.nil) 2) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt (r_access.r_Owner (r_field1 r_field.r_Fst)))) r_sink.r_Give0) List.nil))))
def r_owned_break : r_program2 :=
  (r_program2.r_Program2 List.nil (r_nth_error (List.cons (r_node0.r_Open (r_boundary.r_Iter 0 3) 1) (List.cons (r_node0.r_Perform0 r_watch 2) (List.cons (r_node0.r_Defer0 (List.cons (r_job0.r_Last0 0) (List.cons r_clear List.nil)) 3) (List.cons (r_node0.r_ReadNamed 0 r_sink.r_Leave) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt (r_access.r_Owner r_x0))) r_sink.r_Give0) List.nil)))))) (fun _ => (Option.some (Prod.mk (r_access.r_Owner r_x0) 4))))
def r_saved_copy : r_program2 :=
  (r_graph1 (List.cons (r_node0.r_Open r_boundary.r_Block 1) (List.cons (r_node0.r_Perform0 r_watch 2) (List.cons (r_node0.r_Defer0 (List.cons (r_job0.r_Last0 0) (List.cons r_clear List.nil)) 3) (List.cons (r_node0.r_ReadNamed 0 (r_sink.r_Store0 (r_access.r_Owner (Prod.mk 1 List.nil)) 4)) (List.cons (r_node0.r_FallTo0 5) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt (r_access.r_Owner (Prod.mk 1 List.nil)))) r_sink.r_Give0) List.nil)))))))
def r_unary : r_definition0 :=
  (r_descriptor (List.cons (Prod.mk r_passing.r_ByTake r_int_ty) List.nil) (r_result.r_Owned r_int_ty))
def r_invoke1 (x_r_z4 : r_z) (x_r_dst : r_sink) : r_node0 :=
  (r_node0.r_Eval2 (r_expression0.r_Call0 0 (List.cons (r_argument0.r_TakeLiteral0 (r_int_val x_r_z4)) List.nil)) x_r_dst)
def r_recursive : r_program2 :=
  (r_program2.r_Program2 (List.cons (Prod.mk r_unary 2) List.nil) (r_nth_error (List.cons (r_invoke1 r_z.r_Z0 (r_sink.r_Ignore 1)) (List.cons (r_invoke1 (r_z.r_Zpos r_positive.r_XH) r_sink.r_Give0) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt (r_access.r_Owner r_x0))) (r_sink.r_Test 3 4)) (List.cons (r_invoke1 r_z.r_Z0 r_sink.r_Give0) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_int_val (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XI r_positive.r_XH)))))) r_sink.r_Give0) List.nil)))))) (fun _ => Option.none))
def r_missing_body : r_program2 :=
  (r_program2.r_Program2 (match r_recursive with | (r_program2.r_Program2 x_r_functions _ _) => x_r_functions) (fun x_r_pc => (match (r_eqb0 x_r_pc 2) with | true => Option.none | false => (match r_recursive with | (r_program2.r_Program2 _ x_r_code0 _) => (x_r_code0 x_r_pc)))) (match r_recursive with | (r_program2.r_Program2 _ _ x_r_receive) => x_r_receive))
def r_live0 (x_r_a0 : r_z) (x_r_b0 : r_z) : r_store :=
  (List.cons (r_tree.r_Record (r_tree.r_Int (Option.some x_r_a0)) (r_tree.r_Int (Option.some x_r_b0))) List.nil)
def r_vacant : r_store :=
  (List.cons (r_tree.r_Record (r_tree.r_Int Option.none) (r_tree.r_Int Option.none)) List.nil)
def r_take : r_node0 :=
  (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Move r_x0)) r_sink.r_Give0)
def r_conditional0 : r_program2 :=
  (r_graph1 (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt (r_access.r_Owner (r_field1 r_field.r_Fst)))) (r_sink.r_Test 1 2)) (List.cons r_take (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit r_pair_value)) r_sink.r_Give0) List.nil))))
def r_lit (x_r_z4 : r_z) : r_expression0 :=
  (r_expression0.r_Atom0 (r_expr.r_Lit (r_int_val x_r_z4)))
def r_only (x_r_c1 : (Nat → (Option r_node0))) : r_program2 :=
  (r_program2.r_Program2 List.nil x_r_c1 (fun _ => Option.none))
def r_projection (x_r_fs : r_path) : r_program2 :=
  (r_program2.r_Program2 (List.cons (Prod.mk r_view0 2) List.nil) (r_nth_error (List.cons (r_node0.r_Eval2 (r_expression0.r_Call0 0 (List.cons r_lend List.nil)) (r_sink.r_BindView 1)) (List.cons r_ret (List.cons (r_node0.r_ReturnView1 0 x_r_fs) List.nil)))) (fun _ => Option.none))
def r_child0 : r_definition0 :=
  (r_definition0.r_Def0 List.nil (r_result.r_Owned r_int_ty) (List.cons r_int_ty List.nil) r_statement0.r_Skip0 (r_tail0.r_ReturnOwned0 (r_expression0.r_Atom0 r_unit0)))
def r_frame_case (x_r_bind2 : Bool) : r_program2 :=
  (r_program2.r_Program2 (List.cons (Prod.mk r_child0 2) List.nil) (r_nth_error (List.cons (r_node0.r_Perform0 r_watch 1) (List.cons (r_node0.r_Eval2 (r_expression0.r_Call0 0 List.nil) r_sink.r_Give0) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_int_val (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XO (r_positive.r_XO r_positive.r_XH))))))) (r_sink.r_Store0 (r_access.r_Owner r_x0) 3)) (List.cons (match x_r_bind2 with | true => (r_node0.r_Perform0 r_watch 4) | false => (r_node0.r_ReadNamed 0 r_sink.r_Give0)) (List.cons (r_node0.r_ReadNamed 0 r_sink.r_Give0) List.nil)))))) (fun _ => Option.none))
def r_zero : r_expression0 :=
  (r_expression0.r_Atom0 (r_expr.r_Lit (r_int_val r_z.r_Z0)))
def r_index_at (x_r_z4 : r_z) (x_r_q : Nat) : r_node0 :=
  (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_int_val x_r_z4))) (r_sink.r_IndexInto 0 r_x0 x_r_q))
def r_borrowed (x_r_z4 : r_z) : r_program2 :=
  (r_graph1 (List.cons (r_node0.r_Borrow2 r_mode.r_Exclusive (r_access.r_Owner r_x0) 1) (List.cons (r_index_at x_r_z4 2) (List.cons r_ret List.nil))))
def r_direct (x_r_z4 : r_z) : r_program2 :=
  (r_graph1 (List.cons (r_index_at x_r_z4 1) (List.cons r_ret List.nil)))
def r_look : (Option r_body) :=
  (Option.some (r_body.r_Inspect 0 List.nil))
def r_two_captures : (List (Prod r_mode r_place)) :=
  (List.cons (Prod.mk r_mode.r_Exclusive (r_field1 r_field.r_Fst)) (List.cons (Prod.mk r_mode.r_Shared (r_field1 r_field.r_Snd)) List.nil))
def r_acquire : r_job0 :=
  (r_job0.r_WatchMut 0 r_x0 List.nil)
def r_set9 : r_job0 :=
  (r_job0.r_SetMut 0 (r_int_val (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XO (r_positive.r_XO r_positive.r_XH))))))
def r_indexed : r_program2 :=
  (r_graph1 (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_int_val (r_z.r_Zpos r_positive.r_XH)))) (r_sink.r_IndexMut 0 r_x0 1)) (List.cons (r_node0.r_Perform0 r_set9 2) (List.cons (r_node0.r_ReadMut 0 (r_sink.r_Ignore 3)) (List.cons (r_node0.r_Perform0 (r_job0.r_LastMut 0) 4) (List.cons (r_node0.r_Perform0 (r_job0.r_Assign2 (r_access.r_Owner (r_field1 r_field.r_Fst)) (r_expr.r_Lit (r_int_val (r_z.r_Zpos (r_positive.r_XO (r_positive.r_XO (r_positive.r_XO r_positive.r_XH))))))) 5) (List.cons r_ret List.nil)))))))
def r_reuse (x_r_release : Bool) : r_program2 :=
  (r_program2.r_Program2 (List.cons (Prod.mk r_view0 6) List.nil) (r_nth_error (List.cons (r_node0.r_Perform0 r_acquire 1) (List.cons (r_node0.r_Perform0 r_set9 2) (List.cons (r_node0.r_ReadMut 0 (r_sink.r_Ignore 3)) (List.cons (match x_r_release with | true => (r_node0.r_Perform0 (r_job0.r_LastMut 0) 4) | false => (r_node0.r_Eval2 (r_expression0.r_Call0 0 (List.cons r_lend List.nil)) (r_sink.r_BindView 5))) (List.cons (r_node0.r_Eval2 (r_expression0.r_Call0 0 (List.cons r_lend List.nil)) (r_sink.r_BindView 5)) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt r_via)) r_sink.r_Give0) (List.cons (r_node0.r_ReturnView1 0 List.nil) List.nil)))))))) (fun _ => Option.none))
def r_mut : r_definition0 :=
  (r_descriptor (List.cons (Prod.mk r_passing.r_ByMut r_int_ty) List.nil) (r_result.r_Owned r_int_ty))
def r_send (x_r_fn : Nat) : r_node0 :=
  (r_node0.r_PassCallback (List.cons 1 (List.cons 2 List.nil)) 0 x_r_fn (List.cons (r_access.r_Owner r_x0) List.nil) List.nil r_sink.r_Give0)
def r_twice0 (x_r_fn : Nat) : r_program2 :=
  (r_program2.r_Program2 (List.cons (Prod.mk r_mut 1) (List.cons (Prod.mk r_mut 3) (List.cons (Prod.mk r_mut 5) List.nil))) (r_nth_error (List.cons (r_send x_r_fn) (List.cons (r_node0.r_ApplyCallback List.nil (r_sink.r_Ignore 2)) (List.cons (r_node0.r_ApplyCallback List.nil r_sink.r_Give0) (List.cons (r_node0.r_Perform0 (r_job0.r_Assign2 r_via (r_expr.r_Lit (r_int_val (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XO (r_positive.r_XO r_positive.r_XH))))))) 4) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt r_via)) r_sink.r_Give0) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt r_via)) r_sink.r_Give0) List.nil))))))) (fun _ => Option.none))
def r_aborting : r_program2 :=
  (r_program2.r_Program2 (List.cons (Prod.mk r_mut 1) (List.cons (Prod.mk r_mut 2) List.nil)) (r_nth_error (List.cons (r_node0.r_Open r_boundary.r_Block 3) (List.cons (r_node0.r_ApplyCallback List.nil r_sink.r_Give0) (List.cons (r_node0.r_Perform0 r_job0.r_Raise0 5) (List.cons (r_node0.r_Defer0 (List.cons (r_job0.r_Hook0 9) List.nil) 4) (List.cons (r_node0.r_PassCallback (List.cons 1 List.nil) 0 1 (List.cons (r_access.r_Owner r_x0) List.nil) List.nil r_sink.r_Give0) (List.cons r_ret List.nil))))))) (fun _ => Option.none))
def r_binary : r_definition0 :=
  (r_descriptor (List.cons (Prod.mk r_passing.r_ByTake r_int_ty) (List.cons (Prod.mk r_passing.r_ByTake r_int_ty) List.nil)) (r_result.r_Owned r_int_ty))
def r_args0 (x_r_a0 : r_z) (x_r_b0 : r_z) : (List r_argument0) :=
  (List.cons (r_argument0.r_TakeLiteral0 (r_int_val x_r_a0)) (List.cons (r_argument0.r_TakeLiteral0 (r_int_val x_r_b0)) List.nil))
def r_test0 (x_r_i : Nat) (x_r_y8 : Nat) (x_r_n0 : Nat) : r_node0 :=
  (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt (r_access.r_Owner (Prod.mk x_r_i List.nil)))) (r_sink.r_Test x_r_y8 x_r_n0))
def r_answer0 (x_r_z4 : r_z) : r_node0 :=
  (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_int_val x_r_z4))) r_sink.r_Give0)
def r_compare_graph (x_r_a0 : r_z) (x_r_b0 : r_z) : r_program2 :=
  (r_program2.r_Program2 (List.cons (Prod.mk r_plain 1) (List.cons (Prod.mk r_binary 3) List.nil)) (r_nth_error (List.cons (r_node0.r_PassCallback (List.cons 1 (List.cons 2 List.nil)) 0 1 List.nil List.nil r_sink.r_Give0) (List.cons (r_node0.r_ApplyCallback (r_args0 (r_z.r_Zpos r_positive.r_XH) (r_z.r_Zpos r_positive.r_XH)) (r_sink.r_Ignore 2)) (List.cons (r_node0.r_ApplyCallback (r_args0 x_r_a0 x_r_b0) r_sink.r_Give0) (List.cons (r_test0 0 4 5) (List.cons (r_test0 1 6 7) (List.cons (r_test0 1 8 6) (List.cons (r_answer0 r_z.r_Z0) (List.cons (r_answer0 (r_z.r_Zpos r_positive.r_XH)) (List.cons (r_answer0 (r_z.r_Zneg r_positive.r_XH)) List.nil)))))))))) (fun _ => Option.none))
def r_d1 : r_definition0 :=
  (r_descriptor (List.cons (Prod.mk r_passing.r_ByTake r_pair) List.nil) (r_result.r_Owned r_int_ty))
def r_g0 : r_program2 :=
  (r_program2.r_Program2 (List.cons (Prod.mk r_d1 1) List.nil) (r_nth_error (List.cons (r_node0.r_Eval2 (r_expression0.r_Call0 0 (List.cons (r_argument0.r_TakeMove0 r_x0) List.nil)) r_sink.r_Give0) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_int_val (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XI r_positive.r_XH)))))) r_sink.r_Give0) List.nil))) (fun _ => Option.none))
def r_put_int (x_r_dst : r_access) (x_r_z4 : r_z) : r_job0 :=
  (r_job0.r_Assign2 x_r_dst (r_expr.r_Lit (r_int_val x_r_z4)))
def r_retirement (x_r_release : Bool) : r_program2 :=
  (r_graph1 (List.cons (r_node0.r_Open r_boundary.r_Block 1) (List.cons (r_node0.r_Declare 0 2) (List.cons (r_node0.r_Perform0 (r_job0.r_WatchMut 0 r_x0 List.nil) 3) (List.cons (match x_r_release with | true => (r_node0.r_Perform0 (r_job0.r_LastMut 0) 4) | false => r_ret) (List.cons r_ret List.nil))))))
def r_outer : r_scope0 :=
  (r_extend0 r_empty_scope0 (r_lend_grant r_mode.r_Exclusive r_x0 List.nil))
def r_base : r_activation :=
  (r_activation.r_Frame1 r_main_layout r_outer List.nil r_empty)
def r_inner : r_activation :=
  (r_open_region r_base r_boundary.r_Block (r_extend0 r_outer (r_lend_grant r_mode.r_Exclusive (r_field1 r_field.r_Snd) (List.cons 0 List.nil))))
def r_after : r_activation :=
  (r_rescope r_inner (r_hide_child r_outer))
def r_projected (x_r_release : Bool) : r_program2 :=
  (r_graph1 (List.cons (r_node0.r_Borrow2 r_mode.r_Exclusive (r_access.r_Owner r_x0) 1) (List.cons (r_node0.r_Borrow2 r_mode.r_Exclusive (r_access.r_Via 0 (List.cons r_field.r_Snd List.nil)) 2) (List.cons (r_node0.r_Perform0 (r_put_int r_via (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XO (r_positive.r_XO r_positive.r_XH))))) 3) (List.cons (match x_r_release with | true => (r_node0.r_EndChild 4) | false => (r_node0.r_Perform0 (r_put_int (r_access.r_Via 1 (List.cons r_field.r_Snd List.nil)) (r_z.r_Zpos (r_positive.r_XO (r_positive.r_XO (r_positive.r_XO r_positive.r_XH))))) 5)) (List.cons (r_node0.r_Perform0 (r_put_int (r_access.r_Via 1 (List.cons r_field.r_Snd List.nil)) (r_z.r_Zpos (r_positive.r_XO (r_positive.r_XO (r_positive.r_XO r_positive.r_XH))))) 5) (List.cons r_ret List.nil)))))))
def r_mixed : r_formals :=
  (List.cons (Prod.mk r_passing.r_ByBorrow r_int_ty) (List.cons (Prod.mk r_passing.r_ByMut (r_tree.r_Record r_int_ty (r_tree.r_Record (r_tree.r_Unit Unit.unit) r_int_ty))) List.nil))
def r_x1 : r_place :=
  (Prod.mk 0 List.nil)
def r_y : r_place :=
  (Prod.mk 1 List.nil)
def r_outer0 : r_scope0 :=
  (r_extend0 r_empty_scope0 (r_lend_grant r_mode.r_Exclusive r_y List.nil))
def r_caps : (List r_access) :=
  (List.cons (r_access.r_Owner r_x1) (List.cons (r_access.r_Via 0 List.nil) List.nil))
def r_ps : (List (Prod r_passing r_ty)) :=
  (List.cons (Prod.mk r_passing.r_ByBorrow r_int_ty) (List.cons (Prod.mk r_passing.r_ByMut r_int_ty) List.nil))
def r_qs : (List (Prod r_passing r_ty)) :=
  (r_app r_ps (List.cons (Prod.mk r_passing.r_ByTake r_int_ty) List.nil))
def r_gs0 : (List (Option r_grant)) :=
  (List.cons (Option.some (r_lend_grant r_mode.r_Shared r_x1 List.nil)) (List.cons (Option.some (r_lend_grant r_mode.r_Exclusive r_y (List.cons 0 List.nil))) List.nil))
def r_inner0 : r_scope0 :=
  (r_callee_scope0 r_outer0 r_gs0)
def r_args1 : (List r_argument0) :=
  (r_app (r_forward 2) (List.cons (r_argument0.r_TakeLiteral0 (r_int_val (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XO (r_positive.r_XO r_positive.r_XH)))))) List.nil))
def r_locks0 : (List (Prod r_mode r_place)) :=
  (List.cons (Prod.mk r_mode.r_Shared r_x1) (List.cons (Prod.mk r_mode.r_Exclusive r_y) List.nil))
def r_ready_treeb (x_r_t : (r_tree r_bit)) : Bool :=
  (match x_r_t with | (r_tree.r_Int x_r_b0) => x_r_b0 | (r_tree.r_Unit x_r_b0) => x_r_b0 | (r_tree.r_Record x_r_l x_r_r1) => (match (r_ready_treeb x_r_l) with | true => (r_ready_treeb x_r_r1) | false => false))
def r_sym_atom (x_r_d2 : r_definition0) (x_r_g6 : r_facts) (x_r_e : r_expr) : (Option (Prod r_ty r_facts)) :=
  (let x_r_i := (r_callee_layout0 0 x_r_d2); (match x_r_e with | (r_expr.r_Lit x_r_v2) => (Option.some (Prod.mk (r_shape x_r_v2) x_r_g6)) | (r_expr.r_CopyInt x_r_a0) => (match x_r_a0 with | (r_access.r_Owner x_r_q) => (match (r_local_usable x_r_i r_intent.r_Read x_r_q) with | true => (match (r_get x_r_g6 x_r_q) with | (Option.some x_r_t) => (match x_r_t with | (r_tree.r_Int x_r_b0) => (match x_r_b0 with | true => (Option.some (Prod.mk r_int_ty x_r_g6)) | false => Option.none) | _ => Option.none) | Option.none => Option.none) | false => Option.none) | (r_access.r_Via x_r_n0 x_r_fs) => (match (r_nth_error (match x_r_d2 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) x_r_n0) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_pm x_r_t) => (match (r_loan_mode x_r_pm) with | (Option.some _) => (match (r_get_fields x_r_t x_r_fs) with | (Option.some x_r_u) => (match (r_shape_eqb x_r_u r_int_ty) with | true => (Option.some (Prod.mk r_int_ty x_r_g6)) | false => Option.none) | Option.none => Option.none) | Option.none => Option.none)) | Option.none => Option.none)) | (r_expr.r_Move x_r_q) => (match (r_local_usable x_r_i r_intent.r_Read x_r_q) with | true => (match (r_get x_r_g6 x_r_q) with | (Option.some x_r_old1) => (match (r_ready_treeb x_r_old1) with | true => (match (r_put x_r_g6 x_r_q (r_mark false (r_shape x_r_old1))) with | (Option.some x_r_g') => (Option.some (Prod.mk (r_shape x_r_old1) x_r_g')) | Option.none => Option.none) | false => Option.none) | Option.none => Option.none) | false => Option.none) | (r_expr.r_ViewAsValue _) => Option.none))
def r_sym_write (x_r_d2 : r_definition0) (x_r_g6 : r_facts) (x_r_a0 : r_access) (x_r_t : r_ty) : (Option r_facts) :=
  (let x_r_i := (r_callee_layout0 0 x_r_d2); (match x_r_a0 with | (r_access.r_Owner x_r_q) => (match (r_local_usable x_r_i r_intent.r_Change x_r_q) with | true => (match (r_get x_r_g6 x_r_q) with | (Option.some x_r_old1) => (match (r_shape_eqb (r_shape x_r_old1) x_r_t) with | true => (r_put x_r_g6 x_r_q (r_mark true x_r_t)) | false => Option.none) | Option.none => Option.none) | false => Option.none) | (r_access.r_Via x_r_n0 x_r_fs) => (match (r_nth_error (match x_r_d2 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) x_r_n0) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_pm x_r_t0) => (match (r_loan_mode x_r_pm) with | (Option.some x_r_m2) => (match x_r_m2 with | r_mode.r_Shared => Option.none | r_mode.r_Exclusive => (match (r_get_fields x_r_t0 x_r_fs) with | (Option.some x_r_u) => (match (r_shape_eqb x_r_u x_r_t) with | true => (Option.some x_r_g6) | false => Option.none) | Option.none => Option.none)) | Option.none => Option.none)) | Option.none => Option.none)))
def r_fact_eqb (x_r_a0 : (r_tree r_bit)) (x_r_b0 : (r_tree r_bit)) : Bool :=
  (match x_r_a0 with | (r_tree.r_Int x_r_x15) => (match x_r_b0 with | (r_tree.r_Int x_r_y8) => (r_eqb x_r_x15 x_r_y8) | _ => false) | (r_tree.r_Unit x_r_x15) => (match x_r_b0 with | (r_tree.r_Unit x_r_y8) => (r_eqb x_r_x15 x_r_y8) | _ => false) | (r_tree.r_Record x_r_l x_r_r1) => (match x_r_b0 with | (r_tree.r_Record x_r_l' x_r_r') => (match (r_fact_eqb x_r_l x_r_l') with | true => (r_fact_eqb x_r_r1 x_r_r') | false => false) | _ => false))
def r_facts_eqb (x_r_f10 : r_facts) (x_r_g6 : r_facts) : Bool :=
  (match x_r_f10 with | List.nil => (match x_r_g6 with | List.nil => true | (List.cons _ _) => false) | (List.cons x_r_a0 x_r_f') => (match x_r_g6 with | List.nil => false | (List.cons x_r_b0 x_r_g') => (match (r_fact_eqb x_r_a0 x_r_b0) with | true => (r_facts_eqb x_r_f' x_r_g') | false => false)))
abbrev r_row0  := (Prod Nat r_facts)
def r_present0 (x_r_rows3 : (List r_row0)) (x_r_q : Nat) (x_r_g6 : r_facts) : Bool :=
  (r_existsb (fun x_r_r1 => (match (r_eqb0 (r_fst x_r_r1) x_r_q) with | true => (r_facts_eqb (r_snd x_r_r1) x_r_g6) | false => false)) x_r_rows3)
def r_sink_ok (x_r_d2 : r_definition0) (x_r_rows3 : (List r_row0)) (x_r_k0 : r_sink) (x_r_t : r_ty) (x_r_g6 : r_facts) : Bool :=
  (match x_r_k0 with | (r_sink.r_Ignore x_r_q) => (r_present0 x_r_rows3 x_r_q x_r_g6) | (r_sink.r_Store0 x_r_a0 x_r_q) => (match (r_sym_write x_r_d2 x_r_g6 x_r_a0 x_r_t) with | (Option.some x_r_g') => (r_present0 x_r_rows3 x_r_q x_r_g') | Option.none => false) | (r_sink.r_Test x_r_y8 x_r_n0) => (match (match (r_shape_eqb x_r_t r_int_ty) with | true => (r_present0 x_r_rows3 x_r_y8 x_r_g6) | false => false) with | true => (r_present0 x_r_rows3 x_r_n0 x_r_g6) | false => false) | r_sink.r_Give0 => (match (match x_r_d2 with | (r_definition0.r_Def0 _ x_r_returns _ _ _) => x_r_returns) with | (r_result.r_Owned x_r_u) => (r_shape_eqb x_r_t x_r_u) | _ => false) | _ => false)
def r_node_ok (x_r_g6 : r_program2) (x_r_d2 : r_definition0) (x_r_rows3 : (List r_row0)) (x_r_r1 : r_row0) : Bool :=
  (match x_r_r1 with | (Prod.mk x_r_pc x_r_g7) => (match (match x_r_g6 with | (r_program2.r_Program2 _ x_r_code0 _) => (x_r_code0 x_r_pc)) with | (Option.some x_r_n0) => (match x_r_n0 with | (r_node0.r_Eval2 x_r_e0 x_r_k0) => (match x_r_e0 with | (r_expression0.r_Atom0 x_r_e) => (match (r_sym_atom x_r_d2 x_r_g7 x_r_e) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_t x_r_g') => (r_sink_ok x_r_d2 x_r_rows3 x_r_k0 x_r_t x_r_g')) | Option.none => false) | (r_expression0.r_Call0 _ _) => false) | _ => false) | Option.none => false))
def r_validate_fn (x_r_g6 : r_program2) (x_r_d2 : r_definition0) (x_r_entry : Nat) (x_r_rows3 : (List r_row0)) : Bool :=
  (match (r_present0 x_r_rows3 x_r_entry (r_entry_facts x_r_d2)) with | true => (r_forallb (r_node_ok x_r_g6 x_r_d2 x_r_rows3) x_r_rows3) | false => false)
def r_main_d (x_r_t0 : r_ty) : r_definition0 :=
  (r_definition0.r_Def0 List.nil (r_result.r_Owned x_r_t0) List.nil r_statement0.r_Skip0 (r_tail0.r_ReturnOwned0 (r_expression0.r_Atom0 (r_expr.r_Lit r_unit_val))))
def r_main_sink_ok (x_r_t0 : r_ty) (x_r_g6 : r_facts) (x_r_rows3 : (List r_row0)) (x_r_k0 : r_sink) (x_r_t : r_ty) (x_r_g7 : r_facts) : Bool :=
  (match x_r_k0 with | r_sink.r_Give0 => (match (r_shape_eqb x_r_t x_r_t0) with | true => (r_facts_eqb x_r_g7 x_r_g6) | false => false) | _ => (r_sink_ok (r_main_d x_r_t0) x_r_rows3 x_r_k0 x_r_t x_r_g7))
def r_main_node_ok (x_r_g6 : r_program2) (x_r_t0 : r_ty) (x_r_g7 : r_facts) (x_r_rows3 : (List r_row0)) (x_r_r1 : r_row0) : Bool :=
  (match x_r_r1 with | (Prod.mk x_r_pc x_r_g8) => (match (match x_r_g6 with | (r_program2.r_Program2 _ x_r_code0 _) => (x_r_code0 x_r_pc)) with | (Option.some x_r_n0) => (match x_r_n0 with | (r_node0.r_Eval2 x_r_e0 x_r_k0) => (match x_r_e0 with | (r_expression0.r_Atom0 x_r_e) => (match (r_sym_atom (r_main_d x_r_t0) x_r_g8 x_r_e) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_t x_r_g') => (r_main_sink_ok x_r_t0 x_r_g7 x_r_rows3 x_r_k0 x_r_t x_r_g')) | Option.none => false) | (r_expression0.r_Call0 _ _) => false) | _ => false) | Option.none => false))
def r_validate0 (x_r_g6 : r_program2) (x_r_evidence10 : (List (List r_row0))) (x_r_pc : Nat) (x_r_f10 : r_facts) (x_r_main_rows10 : (List r_row0)) (x_r_t0 : r_ty) (x_r_g7 : r_facts) : Bool :=
  (match (match (match (r_eqb0 (r_length x_r_evidence10) (r_length (match x_r_g6 with | (r_program2.r_Program2 x_r_functions _ _) => x_r_functions))) with | true => (r_forallb (fun x_r_x15 => (match x_r_x15 with | (Prod.mk x_r_y8 x_r_rows3) => (match x_r_y8 with | (Prod.mk x_r_d2 x_r_entry) => (r_validate_fn x_r_g6 x_r_d2 x_r_entry x_r_rows3)))) (r_combine (match x_r_g6 with | (r_program2.r_Program2 x_r_functions _ _) => x_r_functions) x_r_evidence10)) | false => false) with | true => (r_present0 x_r_main_rows10 x_r_pc x_r_f10) | false => false) with | true => (r_forallb (r_main_node_ok x_r_g6 x_r_t0 x_r_g7 x_r_main_rows10) x_r_main_rows10) | false => false)
def r_bump0 : r_definition0 :=
  (r_descriptor (List.cons (Prod.mk r_passing.r_ByMut r_int_ty) List.nil) (r_result.r_Owned r_int_ty))
def r_x2 : r_place :=
  (Prod.mk 0 List.nil)
def r_nodes0 : (List r_node0) :=
  (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_int_val (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XO r_positive.r_XH)))))) (r_sink.r_Store0 (r_access.r_Owner r_x2) 1)) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt (r_access.r_Owner r_x2))) (r_sink.r_Test 2 3)) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Move r_x2)) r_sink.r_Give0) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Move r_x2)) r_sink.r_Give0) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt (r_access.r_Via 0 List.nil))) (r_sink.r_Store0 (r_access.r_Via 0 List.nil) 5)) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_int_val (r_z.r_Zpos r_positive.r_XH)))) r_sink.r_Give0) List.nil))))))
def r_graph2 : r_program2 :=
  (r_program2.r_Program2 (List.cons (Prod.mk r_bump0 4) List.nil) (r_nth_error r_nodes0) (fun _ => Option.none))
def r_fn_rows : (List r_row0) :=
  (List.cons (Prod.mk 4 (List.cons (r_tree.r_Int false) List.nil)) (List.cons (Prod.mk 5 (List.cons (r_tree.r_Int false) List.nil)) List.nil))
def r_main_rows : (List r_row0) :=
  (List.cons (Prod.mk 0 (List.cons (r_tree.r_Int false) List.nil)) (List.cons (Prod.mk 1 (List.cons (r_tree.r_Int true) List.nil)) (List.cons (Prod.mk 2 (List.cons (r_tree.r_Int true) List.nil)) (List.cons (Prod.mk 3 (List.cons (r_tree.r_Int true) List.nil)) List.nil))))
def r_somes {A1 : Type} (x_r_l : (List (Option A1))) : (List A1) :=
  (match x_r_l with | List.nil => List.nil | (List.cons x_r_o x_r_r1) => (match x_r_o with | (Option.some x_r_x15) => (List.cons x_r_x15 (r_somes x_r_r1)) | Option.none => (r_somes x_r_r1)))
def r_sym_reserve (x_r_i0 : r_layout) (x_r_first : Bool) (x_r_seen : r_loans) (x_r_ps1 : r_formals) (x_r_args3 : (List r_argument0)) : (Option (Prod r_loans (List (Option (Prod r_mode r_place))))) :=
  (match x_r_ps1 with | List.nil => (match x_r_args3 with | List.nil => (Option.some (Prod.mk List.nil List.nil)) | (List.cons _ _) => Option.none) | (List.cons x_r_p3 x_r_ps') => (match x_r_p3 with | (Prod.mk x_r_pm _) => (match x_r_args3 with | List.nil => Option.none | (List.cons x_r_a0 x_r_args') => (match (r_loan_mode x_r_pm) with | (Option.some x_r_m2) => (match x_r_a0 with | (r_argument0.r_Lend0 x_r_a1) => (match x_r_a1 with | (r_access.r_Owner x_r_q) => (match (match (r_local_usable x_r_i0 (r_borrow_intent x_r_m2) x_r_q) with | true => (r_clear_of (r_borrow_intent x_r_m2) x_r_q x_r_seen) | false => false) with | true => (match (r_sym_reserve x_r_i0 false (List.cons (Prod.mk x_r_m2 x_r_q) x_r_seen) x_r_ps' x_r_args') with | (Option.some x_r_p4) => (match x_r_p4 with | (Prod.mk x_r_l x_r_gs1) => (Option.some (Prod.mk (List.cons (Prod.mk (r_pending_mode x_r_first x_r_m2) x_r_q) x_r_l) (List.cons (Option.some (Prod.mk x_r_m2 x_r_q)) x_r_gs1)))) | Option.none => Option.none) | false => Option.none) | (r_access.r_Via _ _) => Option.none) | _ => Option.none) | Option.none => (match x_r_a0 with | (r_argument0.r_Lend0 _) => Option.none | (r_argument0.r_TakeExpr _) => Option.none | _ => (match (r_sym_reserve x_r_i0 false x_r_seen x_r_ps' x_r_args') with | (Option.some x_r_p4) => (match x_r_p4 with | (Prod.mk x_r_l x_r_gs1) => (Option.some (Prod.mk x_r_l (List.cons Option.none x_r_gs1)))) | Option.none => Option.none))))))
def r_compat (x_r_x15 : (Prod r_mode r_place)) (x_r_y8 : (Prod r_mode r_place)) : Bool :=
  (r_clear_of (r_borrow_intent (r_fst x_r_x15)) (r_snd x_r_x15) (List.cons x_r_y8 List.nil))
def r_pairwise (x_r_s0 : (List (Prod r_mode r_place))) : Bool :=
  (match x_r_s0 with | List.nil => true | (List.cons x_r_x15 x_r_r1) => (match (r_forallb (fun x_r_y8 => (match (r_compat x_r_x15 x_r_y8) with | true => (r_compat x_r_y8 x_r_x15) | false => false)) x_r_r1) with | true => (r_pairwise x_r_r1) | false => false))
def r_ready_b (x_r_g6 : r_facts) (x_r_q : r_place) (x_r_t : r_ty) : Bool :=
  (match (r_get x_r_g6 x_r_q) with | (Option.some x_r_x15) => (match (r_ready_treeb x_r_x15) with | true => (r_shape_eqb (r_shape x_r_x15) x_r_t) | false => false) | Option.none => false)
def r_mode_eqb (x_r_a0 : r_mode) (x_r_b0 : r_mode) : Bool :=
  (match x_r_a0 with | r_mode.r_Shared => (match x_r_b0 with | r_mode.r_Shared => true | r_mode.r_Exclusive => false) | r_mode.r_Exclusive => (match x_r_b0 with | r_mode.r_Shared => false | r_mode.r_Exclusive => true))
def r_aligned (x_r_g6 : r_facts) (x_r_ps1 : r_formals) (x_r_gs1 : (List (Option (Prod r_mode r_place)))) : Bool :=
  (match x_r_ps1 with | List.nil => (match x_r_gs1 with | List.nil => true | (List.cons _ _) => false) | (List.cons x_r_p3 x_r_ps') => (match x_r_p3 with | (Prod.mk x_r_pm x_r_t) => (match x_r_gs1 with | List.nil => false | (List.cons x_r_o x_r_gs') => (match (match (r_loan_mode x_r_pm) with | (Option.some x_r_m2) => (match x_r_o with | (Option.some x_r_p4) => (match x_r_p4 with | (Prod.mk x_r_m' x_r_q) => (match (r_mode_eqb x_r_m2 x_r_m') with | true => (r_ready_b x_r_g6 x_r_q x_r_t) | false => false)) | Option.none => false) | Option.none => (match x_r_o with | (Option.some _) => false | Option.none => true)) with | true => (r_aligned x_r_g6 x_r_ps' x_r_gs') | false => false))))
def r_sym_inputs (x_r_d2 : r_definition0) (x_r_g6 : r_facts) (x_r_gs1 : (List (Option (Prod r_mode r_place)))) : Bool :=
  (match (match (r_aligned x_r_g6 (match x_r_d2 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) x_r_gs1) with | true => (r_pairwise (r_somes x_r_gs1)) | false => false) with | true => (r_forallb (fun x_r_mq => (r_ltb (r_fst (r_snd x_r_mq)) (r_length x_r_g6))) (r_somes x_r_gs1)) | false => false)
def r_arg_atom (x_r_d2 : r_definition0) (x_r_s0 : r_loans) (x_r_g6 : r_facts) (x_r_e : r_expr) : (Option (Prod r_ty r_facts)) :=
  (match x_r_e with | (r_expr.r_Lit _) => (r_sym_atom x_r_d2 x_r_g6 x_r_e) | (r_expr.r_Move x_r_q) => (match (r_clear_of r_intent.r_Change x_r_q x_r_s0) with | true => (r_sym_atom x_r_d2 x_r_g6 x_r_e) | false => Option.none) | _ => Option.none)
def r_gather_ok (x_r_d2 : r_definition0) (x_r_s0 : r_loans) (x_r_g6 : r_facts) (x_r_ps1 : r_formals) (x_r_args3 : (List r_argument0)) (x_r_final0 : (r_facts → Bool)) : Bool :=
  (match x_r_ps1 with | List.nil => (match x_r_args3 with | List.nil => (x_r_final0 x_r_g6) | (List.cons _ _) => false) | (List.cons x_r_p3 x_r_ps') => (match x_r_p3 with | (Prod.mk x_r_p4 x_r_t) => (match x_r_p4 with | r_passing.r_ByTake => (match x_r_args3 with | List.nil => false | (List.cons x_r_a0 x_r_args') => (match (r_owned_argument x_r_a0) with | (Option.some x_r_e0) => (match x_r_e0 with | (r_expression0.r_Atom0 x_r_e) => (match (r_arg_atom x_r_d2 x_r_s0 x_r_g6 x_r_e) with | (Option.some x_r_p5) => (match x_r_p5 with | (Prod.mk x_r_u x_r_g') => (match (r_shape_eqb x_r_u x_r_t) with | true => (r_gather_ok x_r_d2 x_r_s0 x_r_g' x_r_ps' x_r_args' x_r_final0) | false => false)) | Option.none => false) | (r_expression0.r_Call0 _ _) => false) | Option.none => false)) | _ => (match x_r_args3 with | List.nil => false | (List.cons x_r_a0 x_r_args') => (match x_r_a0 with | (r_argument0.r_Lend0 _) => (r_gather_ok x_r_d2 x_r_s0 x_r_g6 x_r_ps' x_r_args' x_r_final0) | _ => false)))))
def r_sinkG (x_r_give : (r_ty → (r_facts → Bool))) (x_r_d2 : r_definition0) (x_r_rows3 : (List r_row0)) (x_r_k0 : r_sink) (x_r_t : r_ty) (x_r_g6 : r_facts) : Bool :=
  (match x_r_k0 with | r_sink.r_Give0 => (x_r_give x_r_t x_r_g6) | _ => (r_sink_ok x_r_d2 x_r_rows3 x_r_k0 x_r_t x_r_g6))
def r_call_ok (x_r_g6 : r_program2) (x_r_d2 : r_definition0) (x_r_rows3 : (List r_row0)) (x_r_give : (r_ty → (r_facts → Bool))) (x_r_g7 : r_facts) (x_r_fn : Nat) (x_r_args3 : (List r_argument0)) (x_r_k0 : r_sink) : Bool :=
  (match (r_nth_error (match x_r_g6 with | (r_program2.r_Program2 x_r_functions _ _) => x_r_functions) x_r_fn) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_d3 _) => (match (match x_r_d3 with | (r_definition0.r_Def0 _ x_r_returns _ _ _) => x_r_returns) with | (r_result.r_Owned x_r_tr) => (match (r_sym_reserve (r_callee_layout0 0 x_r_d2) true List.nil (match x_r_d3 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) x_r_args3) with | (Option.some x_r_p4) => (match x_r_p4 with | (Prod.mk x_r_l x_r_gsym) => (match (r_sym_inputs x_r_d3 x_r_g7 x_r_gsym) with | true => (r_gather_ok x_r_d2 x_r_l x_r_g7 (match x_r_d3 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) x_r_args3 (fun x_r_g' => (match (r_sym_inputs x_r_d3 x_r_g' x_r_gsym) with | true => (r_sinkG x_r_give x_r_d2 x_r_rows3 x_r_k0 x_r_tr x_r_g') | false => false))) | false => false)) | Option.none => false) | _ => false)) | Option.none => false)
def r_node2_ok (x_r_g6 : r_program2) (x_r_d2 : r_definition0) (x_r_rows3 : (List r_row0)) (x_r_give : (r_ty → (r_facts → Bool))) (x_r_r1 : r_row0) : Bool :=
  (match x_r_r1 with | (Prod.mk x_r_pc x_r_g7) => (match (match x_r_g6 with | (r_program2.r_Program2 _ x_r_code0 _) => (x_r_code0 x_r_pc)) with | (Option.some x_r_n0) => (match x_r_n0 with | (r_node0.r_Eval2 x_r_e0 x_r_k0) => (match x_r_e0 with | (r_expression0.r_Atom0 x_r_e) => (match (r_sym_atom x_r_d2 x_r_g7 x_r_e) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_t x_r_g') => (r_sinkG x_r_give x_r_d2 x_r_rows3 x_r_k0 x_r_t x_r_g')) | Option.none => false) | (r_expression0.r_Call0 x_r_fn x_r_args3) => (match (r_public_sink x_r_k0) with | true => (r_call_ok x_r_g6 x_r_d2 x_r_rows3 x_r_give x_r_g7 x_r_fn x_r_args3 x_r_k0) | false => false)) | _ => false) | Option.none => false))
def r_give_fn (x_r_d2 : r_definition0) (x_r_t : r_ty) (_ : r_facts) : Bool :=
  (match (match x_r_d2 with | (r_definition0.r_Def0 _ x_r_returns _ _ _) => x_r_returns) with | (r_result.r_Owned x_r_u) => (r_shape_eqb x_r_t x_r_u) | _ => false)
def r_validate_fn2 (x_r_g6 : r_program2) (x_r_d2 : r_definition0) (x_r_entry : Nat) (x_r_rows3 : (List r_row0)) : Bool :=
  (match (r_present0 x_r_rows3 x_r_entry (r_entry_facts x_r_d2)) with | true => (r_forallb (r_node2_ok x_r_g6 x_r_d2 x_r_rows3 (r_give_fn x_r_d2)) x_r_rows3) | false => false)
def r_give_main (x_r_t0 : r_ty) (x_r_g6 : r_facts) (x_r_t : r_ty) (x_r_g7 : r_facts) : Bool :=
  (match (r_shape_eqb x_r_t x_r_t0) with | true => (r_facts_eqb x_r_g7 x_r_g6) | false => false)
def r_validate2 (x_r_g6 : r_program2) (x_r_evidence10 : (List (List r_row0))) (x_r_pc : Nat) (x_r_f10 : r_facts) (x_r_main_rows10 : (List r_row0)) (x_r_t0 : r_ty) (x_r_g7 : r_facts) : Bool :=
  (match (match (match (r_eqb0 (r_length x_r_evidence10) (r_length (match x_r_g6 with | (r_program2.r_Program2 x_r_functions _ _) => x_r_functions))) with | true => (r_forallb (fun x_r_x15 => (match x_r_x15 with | (Prod.mk x_r_y8 x_r_rows3) => (match x_r_y8 with | (Prod.mk x_r_d2 x_r_entry) => (r_validate_fn2 x_r_g6 x_r_d2 x_r_entry x_r_rows3)))) (r_combine (match x_r_g6 with | (r_program2.r_Program2 x_r_functions _ _) => x_r_functions) x_r_evidence10)) | false => false) with | true => (r_present0 x_r_main_rows10 x_r_pc x_r_f10) | false => false) with | true => (r_forallb (r_node2_ok x_r_g6 (r_main_d x_r_t0) x_r_main_rows10 (r_give_main x_r_t0 x_r_g7)) x_r_main_rows10) | false => false)
def r_bump1 : r_definition0 :=
  (r_descriptor (List.cons (Prod.mk r_passing.r_ByMut r_int_ty) (List.cons (Prod.mk r_passing.r_ByTake r_int_ty) List.nil)) (r_result.r_Owned r_int_ty))
def r_pair1 : r_definition0 :=
  (r_descriptor (List.cons (Prod.mk r_passing.r_ByMut r_int_ty) (List.cons (Prod.mk r_passing.r_ByMut r_int_ty) List.nil)) (r_result.r_Owned r_int_ty))
def r_x3 : r_place :=
  (Prod.mk 0 List.nil)
def r_y0 : r_place :=
  (Prod.mk 1 List.nil)
def r_call0 : r_node0 :=
  (r_node0.r_Eval2 (r_expression0.r_Call0 0 (List.cons (r_argument0.r_Lend0 (r_access.r_Owner r_x3)) (List.cons (r_argument0.r_TakeLiteral0 (r_int_val (r_z.r_Zpos (r_positive.r_XI r_positive.r_XH)))) List.nil))) (r_sink.r_Store0 (r_access.r_Owner r_y0) 2))
def r_body0 (x_r_at1 : r_node0) : (List r_node0) :=
  (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_int_val (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XO r_positive.r_XH)))))) (r_sink.r_Store0 (r_access.r_Owner r_x3) 1)) (List.cons x_r_at1 (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt (r_access.r_Owner r_y0))) r_sink.r_Give0) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Move (Prod.mk 1 List.nil))) (r_sink.r_Store0 (r_access.r_Via 0 List.nil) 4)) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_int_val (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XI r_positive.r_XH)))))) r_sink.r_Give0) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_int_val r_z.r_Z0))) r_sink.r_Give0) List.nil))))))
def r_graph_with (x_r_fns0 : (List (Prod r_definition0 Nat))) (x_r_at1 : r_node0) : r_program2 :=
  (r_program2.r_Program2 x_r_fns0 (r_nth_error (r_body0 x_r_at1)) (fun _ => Option.none))
def r_fns : (List (Prod r_definition0 Nat)) :=
  (List.cons (Prod.mk r_bump1 3) (List.cons (Prod.mk r_pair1 5) List.nil))
def r_graph3 : r_program2 :=
  (r_graph_with r_fns r_call0)
def r_evidence : (List (List r_row0)) :=
  (List.cons (List.cons (Prod.mk 3 (List.cons (r_tree.r_Int false) (List.cons (r_tree.r_Int true) List.nil))) (List.cons (Prod.mk 4 (List.cons (r_tree.r_Int false) (List.cons (r_tree.r_Int false) List.nil))) List.nil)) (List.cons (List.cons (Prod.mk 5 (List.cons (r_tree.r_Int false) (List.cons (r_tree.r_Int false) List.nil))) List.nil) List.nil))
def r_main_rows0 : (List r_row0) :=
  (List.cons (Prod.mk 0 (List.cons (r_tree.r_Int false) (List.cons (r_tree.r_Int false) List.nil))) (List.cons (Prod.mk 1 (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Int false) List.nil))) (List.cons (Prod.mk 2 (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Int true) List.nil))) List.nil)))
def r_check0 (x_r_g6 : r_program2) : Bool :=
  (r_validate2 x_r_g6 r_evidence 0 (List.cons (r_tree.r_Int false) (List.cons (r_tree.r_Int false) List.nil)) r_main_rows0 r_int_ty (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Int true) List.nil)))
def r_rows_y : (List r_row0) :=
  (List.cons (Prod.mk 0 (List.cons (r_tree.r_Int false) (List.cons (r_tree.r_Int true) List.nil))) (List.cons (Prod.mk 1 (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Int true) List.nil))) (List.cons (Prod.mk 2 (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Int true) List.nil))) List.nil)))
def r_check_y (x_r_g6 : r_program2) : Bool :=
  (r_validate2 x_r_g6 r_evidence 0 (List.cons (r_tree.r_Int false) (List.cons (r_tree.r_Int true) List.nil)) r_rows_y r_int_ty (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Int true) List.nil)))
inductive r_src  : Type where
  | r_Loc : r_place → r_src
  | r_Par : Nat → r_path → r_src
def r_rplace (x_r_i : r_layout) (x_r_c1 : r_scope0) (x_r_s0 : r_src) : r_place :=
  (match x_r_s0 with | (r_src.r_Loc x_r_q) => (r_local x_r_i x_r_q) | (r_src.r_Par x_r_n0 x_r_fs) => (match (r_lookup_grant (match x_r_c1 with | (r_scope0.r_Scope0 x_r_granted _) => x_r_granted) x_r_n0) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk _ x_r_g6) => (r_subplace (match x_r_g6 with | (r_grant.r_Grant _ x_r_target2 _ _) => x_r_target2) x_r_fs)) | Option.none => (Prod.mk 0 List.nil)))
def r_rvia (x_r_c1 : r_scope0) (x_r_s0 : r_src) : (List Nat) :=
  (match x_r_s0 with | (r_src.r_Loc _) => List.nil | (r_src.r_Par x_r_n0 _) => (match (r_lookup_grant (match x_r_c1 with | (r_scope0.r_Scope0 x_r_granted _) => x_r_granted) x_r_n0) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_k0 x_r_g6) => (List.cons x_r_k0 (match x_r_g6 with | (r_grant.r_Grant _ _ x_r_ancestors _) => x_r_ancestors))) | Option.none => List.nil))
def r_valid (x_r_d2 : r_definition0) (x_r_x15 : (Prod r_mode r_src)) : Bool :=
  (match (r_snd x_r_x15) with | (r_src.r_Loc _) => true | (r_src.r_Par x_r_n0 _) => (match (r_nth_error (match x_r_d2 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) x_r_n0) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_pn _) => (match (r_loan_mode x_r_pn) with | (Option.some x_r_mn) => (r_may_use (r_borrow_intent (r_fst x_r_x15)) x_r_mn) | Option.none => false)) | Option.none => false))
def r_compat_src (x_r_x15 : (Prod r_mode r_src)) (x_r_y8 : (Prod r_mode r_src)) : Bool :=
  (match (r_snd x_r_x15) with | (r_src.r_Loc x_r_q) => (match (r_snd x_r_y8) with | (r_src.r_Loc x_r_q') => (r_compat (Prod.mk (r_fst x_r_x15) x_r_q) (Prod.mk (r_fst x_r_y8) x_r_q')) | (r_src.r_Par _ _) => true) | (r_src.r_Par x_r_n0 x_r_fs) => (match (r_snd x_r_y8) with | (r_src.r_Loc _) => true | (r_src.r_Par x_r_n' x_r_fs') => (match (r_eqb0 x_r_n0 x_r_n') with | true => (r_compat (Prod.mk (r_fst x_r_x15) (Prod.mk 0 x_r_fs)) (Prod.mk (r_fst x_r_y8) (Prod.mk 0 x_r_fs'))) | false => true)))
def r_source0 (x_r_a0 : r_access) : r_src :=
  (match x_r_a0 with | (r_access.r_Owner x_r_q) => (r_src.r_Loc x_r_q) | (r_access.r_Via x_r_n0 x_r_fs) => (r_src.r_Par x_r_n0 x_r_fs))
def r_lend_ok (x_r_d2 : r_definition0) (x_r_m2 : r_mode) (x_r_a0 : r_access) : Bool :=
  (match x_r_a0 with | (r_access.r_Owner x_r_q) => (r_local_usable (r_callee_layout0 0 x_r_d2) (r_borrow_intent x_r_m2) x_r_q) | (r_access.r_Via _ _) => true)
def r_sym_reserve2 (x_r_d2 : r_definition0) (x_r_first : Bool) (x_r_seen : (List (Prod r_mode r_src))) (x_r_ps1 : r_formals) (x_r_args3 : (List r_argument0)) : (Option (Prod (List (Prod r_mode r_src)) (List (Option (Prod r_mode r_src))))) :=
  (match x_r_ps1 with | List.nil => (match x_r_args3 with | List.nil => (Option.some (Prod.mk List.nil List.nil)) | (List.cons _ _) => Option.none) | (List.cons x_r_p3 x_r_ps') => (match x_r_p3 with | (Prod.mk x_r_pm _) => (match x_r_args3 with | List.nil => Option.none | (List.cons x_r_a0 x_r_args') => (match (r_loan_mode x_r_pm) with | (Option.some x_r_m2) => (match x_r_a0 with | (r_argument0.r_Lend0 x_r_acc) => (match (match (match (r_lend_ok x_r_d2 x_r_m2 x_r_acc) with | true => (r_valid x_r_d2 (Prod.mk x_r_m2 (r_source0 x_r_acc))) | false => false) with | true => (r_forallb (r_compat_src (Prod.mk x_r_m2 (r_source0 x_r_acc))) x_r_seen) | false => false) with | true => (match (r_sym_reserve2 x_r_d2 false (List.cons (Prod.mk x_r_m2 (r_source0 x_r_acc)) x_r_seen) x_r_ps' x_r_args') with | (Option.some x_r_p4) => (match x_r_p4 with | (Prod.mk x_r_l x_r_gs1) => (Option.some (Prod.mk (List.cons (Prod.mk (r_pending_mode x_r_first x_r_m2) (r_source0 x_r_acc)) x_r_l) (List.cons (Option.some (Prod.mk x_r_m2 (r_source0 x_r_acc))) x_r_gs1)))) | Option.none => Option.none) | false => Option.none) | _ => Option.none) | Option.none => (match x_r_a0 with | (r_argument0.r_Lend0 _) => Option.none | (r_argument0.r_TakeExpr _) => Option.none | _ => (match (r_sym_reserve2 x_r_d2 false x_r_seen x_r_ps' x_r_args') with | (Option.some x_r_p4) => (match x_r_p4 with | (Prod.mk x_r_l x_r_gs1) => (Option.some (Prod.mk x_r_l (List.cons Option.none x_r_gs1)))) | Option.none => Option.none))))))
def r_ready_src (x_r_d2 : r_definition0) (x_r_g6 : r_facts) (x_r_s0 : r_src) (x_r_t : r_ty) : Bool :=
  (match x_r_s0 with | (r_src.r_Loc x_r_q) => (r_ready_b x_r_g6 x_r_q x_r_t) | (r_src.r_Par x_r_n0 x_r_fs) => (match (r_nth_error (match x_r_d2 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) x_r_n0) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk _ x_r_tn) => (match (r_get_fields x_r_tn x_r_fs) with | (Option.some x_r_u) => (r_shape_eqb x_r_u x_r_t) | Option.none => false)) | Option.none => false))
def r_aligned2 (x_r_d2 : r_definition0) (x_r_g6 : r_facts) (x_r_ps1 : r_formals) (x_r_gs1 : (List (Option (Prod r_mode r_src)))) : Bool :=
  (match x_r_ps1 with | List.nil => (match x_r_gs1 with | List.nil => true | (List.cons _ _) => false) | (List.cons x_r_p3 x_r_ps') => (match x_r_p3 with | (Prod.mk x_r_pm x_r_t) => (match x_r_gs1 with | List.nil => false | (List.cons x_r_o x_r_gs') => (match (match (r_loan_mode x_r_pm) with | (Option.some x_r_m2) => (match x_r_o with | (Option.some x_r_p4) => (match x_r_p4 with | (Prod.mk x_r_m' x_r_s0) => (match (match (r_mode_eqb x_r_m2 x_r_m') with | true => (r_valid x_r_d2 (Prod.mk x_r_m' x_r_s0)) | false => false) with | true => (r_ready_src x_r_d2 x_r_g6 x_r_s0 x_r_t) | false => false)) | Option.none => false) | Option.none => (match x_r_o with | (Option.some _) => false | Option.none => true)) with | true => (r_aligned2 x_r_d2 x_r_g6 x_r_ps' x_r_gs') | false => false))))
def r_locs (x_r_l : (List (Prod r_mode r_src))) : r_loans :=
  (r_flat_map (fun x_r_x15 => (match (r_snd x_r_x15) with | (r_src.r_Loc x_r_q) => (List.cons (Prod.mk (r_fst x_r_x15) x_r_q) List.nil) | (r_src.r_Par _ _) => List.nil)) x_r_l)
def r_arg_atom2 (x_r_d2 : r_definition0) (x_r_s0 : (List (Prod r_mode r_src))) (x_r_g6 : r_facts) (x_r_e : r_expr) : (Option (Prod r_ty r_facts)) :=
  (match x_r_e with | (r_expr.r_Lit _) => (r_sym_atom x_r_d2 x_r_g6 x_r_e) | (r_expr.r_Move x_r_q) => (match (r_clear_of r_intent.r_Change x_r_q (r_locs x_r_s0)) with | true => (r_sym_atom x_r_d2 x_r_g6 x_r_e) | false => Option.none) | _ => Option.none)
def r_gather_ok2 (x_r_d2 : r_definition0) (x_r_s0 : (List (Prod r_mode r_src))) (x_r_g6 : r_facts) (x_r_ps1 : r_formals) (x_r_args3 : (List r_argument0)) (x_r_final0 : (r_facts → Bool)) : Bool :=
  (match x_r_ps1 with | List.nil => (match x_r_args3 with | List.nil => (x_r_final0 x_r_g6) | (List.cons _ _) => false) | (List.cons x_r_p3 x_r_ps') => (match x_r_p3 with | (Prod.mk x_r_p4 x_r_t) => (match x_r_p4 with | r_passing.r_ByTake => (match x_r_args3 with | List.nil => false | (List.cons x_r_a0 x_r_args') => (match (r_owned_argument x_r_a0) with | (Option.some x_r_e0) => (match x_r_e0 with | (r_expression0.r_Atom0 x_r_e) => (match (r_arg_atom2 x_r_d2 x_r_s0 x_r_g6 x_r_e) with | (Option.some x_r_p5) => (match x_r_p5 with | (Prod.mk x_r_u x_r_g') => (match (r_shape_eqb x_r_u x_r_t) with | true => (r_gather_ok2 x_r_d2 x_r_s0 x_r_g' x_r_ps' x_r_args' x_r_final0) | false => false)) | Option.none => false) | (r_expression0.r_Call0 _ _) => false) | Option.none => false)) | _ => (match x_r_args3 with | List.nil => false | (List.cons x_r_a0 x_r_args') => (match x_r_a0 with | (r_argument0.r_Lend0 _) => (r_gather_ok2 x_r_d2 x_r_s0 x_r_g6 x_r_ps' x_r_args' x_r_final0) | _ => false)))))
def r_call3_ok (x_r_g6 : r_program2) (x_r_d2 : r_definition0) (x_r_rows3 : (List r_row0)) (x_r_give : (r_ty → (r_facts → Bool))) (x_r_g7 : r_facts) (x_r_fn : Nat) (x_r_args3 : (List r_argument0)) (x_r_k0 : r_sink) : Bool :=
  (match (r_nth_error (match x_r_g6 with | (r_program2.r_Program2 x_r_functions _ _) => x_r_functions) x_r_fn) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_d3 _) => (match (match x_r_d3 with | (r_definition0.r_Def0 _ x_r_returns _ _ _) => x_r_returns) with | (r_result.r_Owned x_r_tr) => (match (r_sym_reserve2 x_r_d2 true List.nil (match x_r_d3 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) x_r_args3) with | (Option.some x_r_p4) => (match x_r_p4 with | (Prod.mk x_r_l x_r_gsym) => (match (r_aligned2 x_r_d2 x_r_g7 (match x_r_d3 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) x_r_gsym) with | true => (r_gather_ok2 x_r_d2 x_r_l x_r_g7 (match x_r_d3 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) x_r_args3 (fun x_r_g' => (match (r_aligned2 x_r_d2 x_r_g' (match x_r_d3 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) x_r_gsym) with | true => (r_sinkG x_r_give x_r_d2 x_r_rows3 x_r_k0 x_r_tr x_r_g') | false => false))) | false => false)) | Option.none => false) | _ => false)) | Option.none => false)
def r_node3_ok (x_r_g6 : r_program2) (x_r_d2 : r_definition0) (x_r_rows3 : (List r_row0)) (x_r_give : (r_ty → (r_facts → Bool))) (x_r_r1 : r_row0) : Bool :=
  (match x_r_r1 with | (Prod.mk x_r_pc x_r_g7) => (match (match x_r_g6 with | (r_program2.r_Program2 _ x_r_code0 _) => (x_r_code0 x_r_pc)) with | (Option.some x_r_n0) => (match x_r_n0 with | (r_node0.r_Eval2 x_r_e0 x_r_k0) => (match x_r_e0 with | (r_expression0.r_Atom0 x_r_e) => (match (r_sym_atom x_r_d2 x_r_g7 x_r_e) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_t x_r_g') => (r_sinkG x_r_give x_r_d2 x_r_rows3 x_r_k0 x_r_t x_r_g')) | Option.none => false) | (r_expression0.r_Call0 x_r_fn x_r_args3) => (match (r_public_sink x_r_k0) with | true => (r_call3_ok x_r_g6 x_r_d2 x_r_rows3 x_r_give x_r_g7 x_r_fn x_r_args3 x_r_k0) | false => false)) | _ => false) | Option.none => false))
def r_give3_fn (x_r_d2 : r_definition0) (x_r_t : r_ty) (_ : r_facts) : Bool :=
  (match (match x_r_d2 with | (r_definition0.r_Def0 _ x_r_returns _ _ _) => x_r_returns) with | (r_result.r_Owned x_r_u) => (r_shape_eqb x_r_t x_r_u) | _ => false)
def r_validate3_fn (x_r_g6 : r_program2) (x_r_d2 : r_definition0) (x_r_entry : Nat) (x_r_rows3 : (List r_row0)) : Bool :=
  (match (r_present0 x_r_rows3 x_r_entry (r_entry_facts x_r_d2)) with | true => (r_forallb (r_node3_ok x_r_g6 x_r_d2 x_r_rows3 (r_give3_fn x_r_d2)) x_r_rows3) | false => false)
def r_give3_main (x_r_t0 : r_ty) (x_r_g6 : r_facts) (x_r_t : r_ty) (x_r_g7 : r_facts) : Bool :=
  (match (r_shape_eqb x_r_t x_r_t0) with | true => (r_facts_eqb x_r_g7 x_r_g6) | false => false)
def r_validate3 (x_r_g6 : r_program2) (x_r_evidence10 : (List (List r_row0))) (x_r_pc : Nat) (x_r_f10 : r_facts) (x_r_main_rows10 : (List r_row0)) (x_r_t0 : r_ty) (x_r_g7 : r_facts) : Bool :=
  (match (match (match (r_eqb0 (r_length x_r_evidence10) (r_length (match x_r_g6 with | (r_program2.r_Program2 x_r_functions _ _) => x_r_functions))) with | true => (r_forallb (fun x_r_x15 => (match x_r_x15 with | (Prod.mk x_r_y8 x_r_rows3) => (match x_r_y8 with | (Prod.mk x_r_d2 x_r_entry) => (r_validate3_fn x_r_g6 x_r_d2 x_r_entry x_r_rows3)))) (r_combine (match x_r_g6 with | (r_program2.r_Program2 x_r_functions _ _) => x_r_functions) x_r_evidence10)) | false => false) with | true => (r_present0 x_r_main_rows10 x_r_pc x_r_f10) | false => false) with | true => (r_forallb (r_node3_ok x_r_g6 (r_main_d x_r_t0) x_r_main_rows10 (r_give3_main x_r_t0 x_r_g7)) x_r_main_rows10) | false => false)
def r_two (x_r_m2 : r_passing) : r_definition0 :=
  (r_descriptor (List.cons (Prod.mk x_r_m2 r_int_ty) (List.cons (Prod.mk x_r_m2 r_int_ty) List.nil)) (r_result.r_Owned r_int_ty))
def r_x4 : r_place :=
  (Prod.mk 0 List.nil)
def r_y1 : r_place :=
  (Prod.mk 1 List.nil)
def r_z0 : r_place :=
  (Prod.mk 2 List.nil)
def r_body1 (x_r_at4 : r_node0) : (List r_node0) :=
  (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_int_val (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XO r_positive.r_XH)))))) (r_sink.r_Store0 (r_access.r_Owner r_x4) 1)) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_int_val (r_z.r_Zpos (r_positive.r_XO (r_positive.r_XI r_positive.r_XH)))))) (r_sink.r_Store0 (r_access.r_Owner r_y1) 2)) (List.cons (r_node0.r_Eval2 (r_expression0.r_Call0 0 (List.cons (r_argument0.r_Lend0 (r_access.r_Owner r_x4)) (List.cons (r_argument0.r_Lend0 (r_access.r_Owner r_y1)) List.nil))) (r_sink.r_Store0 (r_access.r_Owner r_z0) 3)) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt (r_access.r_Owner r_x4))) r_sink.r_Give0) (List.cons x_r_at4 (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_int_val (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XI r_positive.r_XH)))))) (r_sink.r_Store0 (r_access.r_Via 0 List.nil) 6)) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_int_val (r_z.r_Zpos (r_positive.r_XO (r_positive.r_XO (r_positive.r_XO r_positive.r_XH))))))) (r_sink.r_Store0 (r_access.r_Via 1 List.nil) 7)) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_int_val (r_z.r_Zpos r_positive.r_XH)))) r_sink.r_Give0) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt (r_access.r_Via 0 List.nil))) r_sink.r_Give0) List.nil)))))))))
def r_graph_with0 (x_r_outer2 : r_passing) (x_r_at4 : r_node0) : r_program2 :=
  (r_program2.r_Program2 (List.cons (Prod.mk (r_two x_r_outer2) 4) (List.cons (Prod.mk (r_two r_passing.r_ByMut) 5) (List.cons (Prod.mk (r_two r_passing.r_ByBorrow) 8) List.nil))) (r_nth_error (r_body1 x_r_at4)) (fun _ => Option.none))
def r_forward_to (x_r_fn : Nat) (x_r_a0 : r_access) (x_r_b0 : r_access) : r_node0 :=
  (r_node0.r_Eval2 (r_expression0.r_Call0 x_r_fn (List.cons (r_argument0.r_Lend0 x_r_a0) (List.cons (r_argument0.r_Lend0 x_r_b0) List.nil))) r_sink.r_Give0)
def r_graph4 : r_program2 :=
  (r_graph_with0 r_passing.r_ByMut (r_forward_to 1 (r_access.r_Via 0 List.nil) (r_access.r_Via 1 List.nil)))
def r_two_rows (x_r_pc : Nat) : (List r_row0) :=
  (List.cons (Prod.mk x_r_pc (List.cons (r_tree.r_Int false) (List.cons (r_tree.r_Int false) List.nil))) List.nil)
def r_evidence0 : (List (List r_row0)) :=
  (List.cons (r_two_rows 4) (List.cons (r_app (r_two_rows 5) (r_app (r_two_rows 6) (r_two_rows 7))) (List.cons (r_two_rows 8) List.nil)))
def r_main_rows1 : (List r_row0) :=
  (List.cons (Prod.mk 0 (List.cons (r_tree.r_Int false) (List.cons (r_tree.r_Int false) (List.cons (r_tree.r_Int false) List.nil)))) (List.cons (Prod.mk 1 (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Int false) (List.cons (r_tree.r_Int false) List.nil)))) (List.cons (Prod.mk 2 (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Int false) List.nil)))) (List.cons (Prod.mk 3 (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Int true) List.nil)))) List.nil))))
def r_check1 (x_r_g6 : r_program2) : Bool :=
  (r_validate3 x_r_g6 r_evidence0 0 (List.cons (r_tree.r_Int false) (List.cons (r_tree.r_Int false) (List.cons (r_tree.r_Int false) List.nil))) r_main_rows1 r_int_ty (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Int true) List.nil))))
def r_plain1 (x_r_a0 : r_argument0) : r_argument0 :=
  (match x_r_a0 with | (r_argument0.r_TakeExpr _) => (r_argument0.r_TakeLiteral0 (r_int_val r_z.r_Z0)) | _ => x_r_a0)
def r_pend_ok (x_r_ss : (List (List (Prod r_mode r_src)))) (x_r_gsym : (List (Option (Prod r_mode r_src)))) : Bool :=
  (r_forallb (fun x_r_x15 => (r_forallb (r_compat_src x_r_x15) (r_concat x_r_ss))) (r_somes x_r_gsym))
def r_bounded (x_r_g6 : r_facts) (x_r_ss : (List (List (Prod r_mode r_src)))) : Bool :=
  (r_forallb (fun x_r_y8 => (match (r_snd x_r_y8) with | (r_src.r_Loc x_r_q) => (r_ltb (r_fst x_r_q) (r_length x_r_g6)) | (r_src.r_Par _ _) => true)) (r_concat x_r_ss))
def r_ready (x_r_d2 : r_definition0) (x_r_ss : (List (List (Prod r_mode r_src)))) (x_r_d3 : r_definition0) (x_r_gsym : (List (Option (Prod r_mode r_src)))) (x_r_g6 : r_facts) : Bool :=
  (match (match (r_aligned2 x_r_d2 x_r_g6 (match x_r_d3 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) x_r_gsym) with | true => (r_pend_ok x_r_ss x_r_gsym) | false => false) with | true => (r_bounded x_r_g6 x_r_ss) | false => false)
def r_atom_in (x_r_d2 : r_definition0) (x_r_ss : (List (List (Prod r_mode r_src)))) (x_r_g6 : r_facts) (x_r_a0 : r_expr) : (Option (Prod r_ty r_facts)) :=
  (match x_r_ss with | List.nil => (r_sym_atom x_r_d2 x_r_g6 x_r_a0) | (List.cons _ _) => (r_arg_atom2 x_r_d2 (r_concat x_r_ss) x_r_g6 x_r_a0))
def r_atomK (x_r_d2 : r_definition0) (x_r_ss : (List (List (Prod r_mode r_src)))) (x_r_g6 : r_facts) (x_r_a0 : r_expr) (x_r_k0 : (r_ty → (r_facts → Bool))) : Bool :=
  (match (r_atom_in x_r_d2 x_r_ss x_r_g6 x_r_a0) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_t x_r_g') => (x_r_k0 x_r_t x_r_g')) | Option.none => false)
def r_args_with (x_r_ev : (r_facts → (r_expression0 → ((r_ty → (r_facts → Bool)) → Bool)))) (x_r_d0 : r_definition0) (x_r_ss : (List (List (Prod r_mode r_src)))) (x_r_ps1 : r_formals) (x_r_args : (List r_argument0)) (x_r_g : r_facts) (x_r_fin : (r_facts → Bool)) : Bool :=
  (match x_r_ps1 with | List.nil => (match x_r_args with | List.nil => (x_r_fin x_r_g) | (List.cons _ _) => false) | (List.cons x_r_p3 x_r_ps') => (match x_r_p3 with | (Prod.mk x_r_p4 x_r_t) => (match x_r_p4 with | r_passing.r_ByTake => (match x_r_args with | List.nil => false | (List.cons x_r_a0 x_r_args') => (match x_r_a0 with | (r_argument0.r_Lend0 _) => false | (r_argument0.r_TakeMove0 x_r_q) => (r_atomK x_r_d0 x_r_ss x_r_g (r_expr.r_Move x_r_q) (fun x_r_u x_r_g' => (match (r_shape_eqb x_r_u x_r_t) with | true => (r_args_with x_r_ev x_r_d0 x_r_ss x_r_ps' x_r_args' x_r_g' x_r_fin) | false => false))) | (r_argument0.r_TakeLiteral0 x_r_v2) => (r_atomK x_r_d0 x_r_ss x_r_g (r_expr.r_Lit x_r_v2) (fun x_r_u x_r_g' => (match (r_shape_eqb x_r_u x_r_t) with | true => (r_args_with x_r_ev x_r_d0 x_r_ss x_r_ps' x_r_args' x_r_g' x_r_fin) | false => false))) | (r_argument0.r_TakeExpr x_r_e) => (x_r_ev x_r_g x_r_e (fun x_r_u x_r_g' => (match (r_shape_eqb x_r_u x_r_t) with | true => (r_args_with x_r_ev x_r_d0 x_r_ss x_r_ps' x_r_args' x_r_g' x_r_fin) | false => false))))) | _ => (match x_r_args with | List.nil => false | (List.cons x_r_a0 x_r_args') => (match x_r_a0 with | (r_argument0.r_Lend0 _) => (r_args_with x_r_ev x_r_d0 x_r_ss x_r_ps' x_r_args' x_r_g x_r_fin) | _ => false)))))
mutual
def r_eval_ok (x_r_g : r_program2) (x_r_d0 : r_definition0) (x_r_ss : (List (List (Prod r_mode r_src)))) (x_r_g7 : r_facts) (x_r_e : r_expression0) (x_r_k0 : (r_ty → (r_facts → Bool))) : Bool :=
  (match x_r_e with | (r_expression0.r_Atom0 x_r_a0) => (r_atomK x_r_d0 x_r_ss x_r_g7 x_r_a0 x_r_k0) | (r_expression0.r_Call0 x_r_fn x_r_args) => (match (r_nth_error (match x_r_g with | (r_program2.r_Program2 x_r_functions _ _) => x_r_functions) x_r_fn) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_d3 _) => (match (match x_r_d3 with | (r_definition0.r_Def0 _ x_r_returns _ _ _) => x_r_returns) with | (r_result.r_Owned x_r_tr) => (match (r_sym_reserve2 x_r_d0 true List.nil (match x_r_d3 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) (r_map r_plain1 x_r_args)) with | (Option.some x_r_p4) => (match x_r_p4 with | (Prod.mk x_r_l x_r_gsym) => (match (r_ready x_r_d0 x_r_ss x_r_d3 x_r_gsym x_r_g7) with | true => (firstArgs x_r_g x_r_d0 (List.cons x_r_l x_r_ss) (match x_r_d3 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) x_r_args x_r_g7 (fun x_r_g' => (match (r_ready x_r_d0 x_r_ss x_r_d3 x_r_gsym x_r_g') with | true => (x_r_k0 x_r_tr x_r_g') | false => false))) | false => false)) | Option.none => false) | _ => false)) | Option.none => false))
termination_by sizeOf x_r_e
decreasing_by simp_wf; omega
def firstArgs (prog : r_program2) (x_r_d0 : r_definition0) (x_r_ss : (List (List (Prod r_mode r_src)))) (x_r_ps1 : r_formals) (x_r_args : (List r_argument0)) (x_r_g : r_facts) (x_r_fin : (r_facts → Bool)) : Bool :=
  (match x_r_ps1 with | List.nil => (match x_r_args with | List.nil => (x_r_fin x_r_g) | (List.cons _ _) => false) | (List.cons x_r_p3 x_r_ps') => (match x_r_p3 with | (Prod.mk x_r_p4 x_r_t) => (match x_r_p4 with | r_passing.r_ByTake => (match x_r_args with | List.nil => false | (List.cons x_r_a0 x_r_args') => (match x_r_a0 with | (r_argument0.r_Lend0 _) => false | (r_argument0.r_TakeMove0 x_r_q) => (r_atomK x_r_d0 x_r_ss x_r_g (r_expr.r_Move x_r_q) (fun x_r_u x_r_g' => (match (r_shape_eqb x_r_u x_r_t) with | true => (firstArgs prog x_r_d0 x_r_ss x_r_ps' x_r_args' x_r_g' x_r_fin) | false => false))) | (r_argument0.r_TakeLiteral0 x_r_v2) => (r_atomK x_r_d0 x_r_ss x_r_g (r_expr.r_Lit x_r_v2) (fun x_r_u x_r_g' => (match (r_shape_eqb x_r_u x_r_t) with | true => (firstArgs prog x_r_d0 x_r_ss x_r_ps' x_r_args' x_r_g' x_r_fin) | false => false))) | (r_argument0.r_TakeExpr x_r_e) => (r_eval_ok prog x_r_d0 x_r_ss x_r_g x_r_e (fun x_r_u x_r_g' => (match (r_shape_eqb x_r_u x_r_t) with | true => (firstArgs prog x_r_d0 x_r_ss x_r_ps' x_r_args' x_r_g' x_r_fin) | false => false))))) | _ => (match x_r_args with | List.nil => false | (List.cons x_r_a0 x_r_args') => (match x_r_a0 with | (r_argument0.r_Lend0 _) => (firstArgs prog x_r_d0 x_r_ss x_r_ps' x_r_args' x_r_g x_r_fin) | _ => false)))))
termination_by sizeOf x_r_args
decreasing_by all_goals simp_wf; omega
end
def r_node4_ok (x_r_g6 : r_program2) (x_r_d2 : r_definition0) (x_r_rows3 : (List r_row0)) (x_r_give : (r_ty → (r_facts → Bool))) (x_r_r1 : r_row0) : Bool :=
  (match x_r_r1 with | (Prod.mk x_r_pc x_r_g7) => (match (match x_r_g6 with | (r_program2.r_Program2 _ x_r_code0 _) => (x_r_code0 x_r_pc)) with | (Option.some x_r_n0) => (match x_r_n0 with | (r_node0.r_Eval2 x_r_e x_r_k0) => (match (r_public_sink x_r_k0) with | true => (r_eval_ok x_r_g6 x_r_d2 List.nil x_r_g7 x_r_e (fun x_r_t x_r_g' => (r_sinkG x_r_give x_r_d2 x_r_rows3 x_r_k0 x_r_t x_r_g'))) | false => false) | _ => false) | Option.none => false))
def r_validate4_fn (x_r_g6 : r_program2) (x_r_d2 : r_definition0) (x_r_entry : Nat) (x_r_rows3 : (List r_row0)) : Bool :=
  (match (r_present0 x_r_rows3 x_r_entry (r_entry_facts x_r_d2)) with | true => (r_forallb (r_node4_ok x_r_g6 x_r_d2 x_r_rows3 (r_give3_fn x_r_d2)) x_r_rows3) | false => false)
def r_validate4 (x_r_g6 : r_program2) (x_r_evidence10 : (List (List r_row0))) (x_r_pc : Nat) (x_r_f10 : r_facts) (x_r_main_rows10 : (List r_row0)) (x_r_t0 : r_ty) (x_r_g7 : r_facts) : Bool :=
  (match (match (match (r_eqb0 (r_length x_r_evidence10) (r_length (match x_r_g6 with | (r_program2.r_Program2 x_r_functions _ _) => x_r_functions))) with | true => (r_forallb (fun x_r_x15 => (match x_r_x15 with | (Prod.mk x_r_y8 x_r_rows3) => (match x_r_y8 with | (Prod.mk x_r_d2 x_r_entry) => (r_validate4_fn x_r_g6 x_r_d2 x_r_entry x_r_rows3)))) (r_combine (match x_r_g6 with | (r_program2.r_Program2 x_r_functions _ _) => x_r_functions) x_r_evidence10)) | false => false) with | true => (r_present0 x_r_main_rows10 x_r_pc x_r_f10) | false => false) with | true => (r_forallb (r_node4_ok x_r_g6 (r_main_d x_r_t0) x_r_main_rows10 (r_give3_main x_r_t0 x_r_g7)) x_r_main_rows10) | false => false)
def r_put1 : r_definition0 :=
  (r_descriptor (List.cons (Prod.mk r_passing.r_ByMut r_int_ty) (List.cons (Prod.mk r_passing.r_ByMut r_int_ty) (List.cons (Prod.mk r_passing.r_ByTake r_int_ty) List.nil))) (r_result.r_Owned r_int_ty))
def r_get0 : r_definition0 :=
  (r_descriptor (List.cons (Prod.mk r_passing.r_ByBorrow r_int_ty) List.nil) (r_result.r_Owned r_int_ty))
def r_x5 : r_place :=
  (Prod.mk 0 List.nil)
def r_y2 : r_place :=
  (Prod.mk 1 List.nil)
def r_z1 : r_place :=
  (Prod.mk 2 List.nil)
def r_body2 (x_r_w : r_place) : (List r_node0) :=
  (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_int_val (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XO r_positive.r_XH)))))) (r_sink.r_Store0 (r_access.r_Owner r_x5) 1)) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_int_val (r_z.r_Zpos (r_positive.r_XO (r_positive.r_XI r_positive.r_XH)))))) (r_sink.r_Store0 (r_access.r_Owner r_y2) 2)) (List.cons (r_node0.r_Eval2 (r_expression0.r_Call0 0 (List.cons (r_argument0.r_Lend0 (r_access.r_Owner r_y2)) (List.cons (r_argument0.r_Lend0 (r_access.r_Owner r_x5)) (List.cons (r_argument0.r_TakeExpr (r_expression0.r_Call0 1 (List.cons (r_argument0.r_Lend0 (r_access.r_Owner x_r_w)) List.nil))) List.nil)))) (r_sink.r_Store0 (r_access.r_Owner r_z1) 3)) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt (r_access.r_Owner r_x5))) r_sink.r_Give0) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt (r_access.r_Owner (Prod.mk 2 List.nil)))) (r_sink.r_Store0 (r_access.r_Via 1 List.nil) 5)) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt (r_access.r_Via 0 List.nil))) r_sink.r_Give0) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt (r_access.r_Via 0 List.nil))) r_sink.r_Give0) List.nil)))))))
def r_graph_with1 (x_r_w : r_place) : r_program2 :=
  (r_program2.r_Program2 (List.cons (Prod.mk r_put1 4) (List.cons (Prod.mk r_get0 6) List.nil)) (r_nth_error (r_body2 x_r_w)) (fun _ => Option.none))
def r_graph5 : r_program2 :=
  (r_graph_with1 r_y2)
def r_evidence1 : (List (List r_row0)) :=
  (List.cons (List.cons (Prod.mk 4 (r_entry_facts r_put1)) (List.cons (Prod.mk 5 (r_entry_facts r_put1)) List.nil)) (List.cons (List.cons (Prod.mk 6 (r_entry_facts r_get0)) List.nil) List.nil))
def r_main_rows2 : (List r_row0) :=
  (List.cons (Prod.mk 0 (List.cons (r_tree.r_Int false) (List.cons (r_tree.r_Int false) (List.cons (r_tree.r_Int false) List.nil)))) (List.cons (Prod.mk 1 (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Int false) (List.cons (r_tree.r_Int false) List.nil)))) (List.cons (Prod.mk 2 (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Int false) List.nil)))) (List.cons (Prod.mk 3 (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Int true) List.nil)))) List.nil))))
def r_check2 (x_r_g6 : r_program2) : Bool :=
  (r_validate4 x_r_g6 r_evidence1 0 (List.cons (r_tree.r_Int false) (List.cons (r_tree.r_Int false) (List.cons (r_tree.r_Int false) List.nil))) r_main_rows2 r_int_ty (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Int true) List.nil))))
inductive r_chain0  : Type where
  | r_Chain : (List Nat) → r_src → r_chain0
inductive r_level  : Type where
  | r_LOpen : r_boundary → r_level
  | r_LChild : r_mode → r_src → r_chain0 → (List (Prod r_mode r_src)) → r_level
  | r_LHidden : r_level
def r_live1 (x_r_ls : (List r_level)) : Nat :=
  (match x_r_ls with | List.nil => 0 | (List.cons x_r_l x_r_r1) => (match x_r_l with | (r_level.r_LChild _ _ _ _) => (Nat.add (r_live1 x_r_r1) 1) | _ => (r_live1 x_r_r1)))
def r_rvia_chain (x_r_c1 : r_scope0) (x_r_ch : r_chain0) : (List Nat) :=
  (r_app (r_map (fun x_r_j => (r_add (r_length (match (match x_r_c1 with | (r_scope0.r_Scope0 x_r_granted _) => x_r_granted) with | (r_scope.r_Scope x_r_active _) => x_r_active)) x_r_j)) (match x_r_ch with | (r_chain0.r_Chain x_r_kids _) => x_r_kids)) (r_rvia x_r_c1 (match x_r_ch with | (r_chain0.r_Chain _ x_r_root1) => x_r_root1)))
inductive r_sname  : Type where
  | r_SPar : Nat → r_sname
  | r_SKid : Nat → r_mode → r_src → r_chain0 → (List (Prod r_mode r_src)) → r_sname
def r_slook (x_r_ls : (List r_level)) (x_r_n0 : Nat) : (Option r_sname) :=
  (match x_r_ls with | List.nil => (Option.some (r_sname.r_SPar x_r_n0)) | (List.cons x_r_l x_r_r1) => (match x_r_l with | (r_level.r_LOpen _) => (r_slook x_r_r1 x_r_n0) | (r_level.r_LChild x_r_m2 x_r_s0 x_r_ch x_r_fp) => (match x_r_n0 with | Nat.zero => (Option.some (r_sname.r_SKid (r_live1 x_r_r1) x_r_m2 x_r_s0 x_r_ch x_r_fp)) | (Nat.succ x_r_n') => (r_slook x_r_r1 x_r_n')) | r_level.r_LHidden => (match x_r_n0 with | Nat.zero => Option.none | (Nat.succ x_r_n') => (r_slook x_r_r1 x_r_n'))))
def r_sext (x_r_s0 : r_src) (x_r_fs : r_path) : r_src :=
  (match x_r_s0 with | (r_src.r_Loc x_r_q) => (r_src.r_Loc (r_subplace x_r_q x_r_fs)) | (r_src.r_Par x_r_n0 x_r_fs0) => (r_src.r_Par x_r_n0 (r_app x_r_fs0 x_r_fs)))
def r_kclear (x_r_ls : (List r_level)) (x_r_x15 : (Prod r_mode r_src)) (x_r_ks : (List Nat)) : Bool :=
  (match x_r_ls with | List.nil => true | (List.cons x_r_l x_r_r1) => (match x_r_l with | (r_level.r_LChild _ _ _ x_r_fp) => (match (match (r_existsb (r_eqb0 (r_live1 x_r_r1)) x_r_ks) with | true => true | false => (r_forallb (r_compat_src x_r_x15) x_r_fp)) with | true => (r_kclear x_r_r1 x_r_x15 x_r_ks) | false => false) | _ => (r_kclear x_r_r1 x_r_x15 x_r_ks)))
def r_sres (x_r_d2 : r_definition0) (x_r_ls : (List r_level)) (x_r_acc : r_access) : (Option (Prod (Prod r_mode r_src) r_chain0)) :=
  (match x_r_acc with | (r_access.r_Owner x_r_q) => (Option.some (Prod.mk (Prod.mk r_mode.r_Exclusive (r_src.r_Loc x_r_q)) (r_chain0.r_Chain List.nil (r_src.r_Loc x_r_q)))) | (r_access.r_Via x_r_n0 x_r_fs) => (match (r_slook x_r_ls x_r_n0) with | (Option.some x_r_s0) => (match x_r_s0 with | (r_sname.r_SPar x_r_n') => (match (r_nth_error (match x_r_d2 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) x_r_n') with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_pn _) => (match (r_loan_mode x_r_pn) with | (Option.some x_r_mn) => (Option.some (Prod.mk (Prod.mk x_r_mn (r_src.r_Par x_r_n' x_r_fs)) (r_chain0.r_Chain List.nil (r_src.r_Par x_r_n' x_r_fs)))) | Option.none => Option.none)) | Option.none => Option.none) | (r_sname.r_SKid x_r_j x_r_m' x_r_s1 x_r_ch _) => (Option.some (Prod.mk (Prod.mk x_r_m' (r_sext x_r_s1 x_r_fs)) (r_chain0.r_Chain (List.cons x_r_j (match x_r_ch with | (r_chain0.r_Chain x_r_kids _) => x_r_kids)) (match x_r_ch with | (r_chain0.r_Chain _ x_r_root1) => x_r_root1))))) | Option.none => Option.none))
def r_owner_ok (x_r_d2 : r_definition0) (x_r_m2 : r_mode) (x_r_acc : r_access) : Bool :=
  (match x_r_acc with | (r_access.r_Owner x_r_q) => (r_local_usable (r_callee_layout0 0 x_r_d2) (r_borrow_intent x_r_m2) x_r_q) | (r_access.r_Via _ _) => true)
def r_sauth (x_r_d2 : r_definition0) (x_r_ls : (List r_level)) (x_r_m2 : r_mode) (x_r_acc : r_access) : (Option (Prod r_src r_chain0)) :=
  (match (r_sres x_r_d2 x_r_ls x_r_acc) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_p4 x_r_ch) => (match x_r_p4 with | (Prod.mk x_r_cap0 x_r_s0) => (match (match (match (r_may_use (r_borrow_intent x_r_m2) x_r_cap0) with | true => (r_owner_ok x_r_d2 x_r_m2 x_r_acc) | false => false) with | true => (r_kclear x_r_ls (Prod.mk x_r_m2 x_r_s0) (match x_r_ch with | (r_chain0.r_Chain x_r_kids _) => x_r_kids)) | false => false) with | true => (Option.some (Prod.mk x_r_s0 x_r_ch)) | false => Option.none))) | Option.none => Option.none)
abbrev r_plan0  := (Prod (Prod r_mode r_src) r_chain0)
def r_rg3 (x_r_i : r_layout) (x_r_c1 : r_scope0) (x_r_x15 : r_plan0) : r_grant :=
  (r_lend_grant (r_fst (r_fst x_r_x15)) (r_rplace x_r_i x_r_c1 (r_snd (r_fst x_r_x15))) (r_rvia_chain x_r_c1 (r_snd x_r_x15)))
def r_realG3 (x_r_i : r_layout) (x_r_c1 : r_scope0) (x_r_gs1 : (List (Option r_plan0))) : (List (Option r_grant)) :=
  (r_map (r_option_map (r_rg3 x_r_i x_r_c1)) x_r_gs1)
def r_proj (x_r_gs1 : (List (Option r_plan0))) : (List (Option (Prod r_mode r_src))) :=
  (r_map (r_option_map r_fst) x_r_gs1)
def r_sym_reserve3 (x_r_d2 : r_definition0) (x_r_ls : (List r_level)) (x_r_first : Bool) (x_r_seen : (List (Prod r_mode r_src))) (x_r_ps1 : r_formals) (x_r_args3 : (List r_argument0)) : (Option (Prod (List (Prod r_mode r_src)) (List (Option r_plan0)))) :=
  (match x_r_ps1 with | List.nil => (match x_r_args3 with | List.nil => (Option.some (Prod.mk List.nil List.nil)) | (List.cons _ _) => Option.none) | (List.cons x_r_p3 x_r_ps') => (match x_r_p3 with | (Prod.mk x_r_pm _) => (match x_r_args3 with | List.nil => Option.none | (List.cons x_r_a0 x_r_args') => (match (r_loan_mode x_r_pm) with | (Option.some x_r_m2) => (match x_r_a0 with | (r_argument0.r_Lend0 x_r_acc) => (match (r_sauth x_r_d2 x_r_ls x_r_m2 x_r_acc) with | (Option.some x_r_p4) => (match x_r_p4 with | (Prod.mk x_r_s0 x_r_ch) => (match (r_forallb (r_compat_src (Prod.mk x_r_m2 x_r_s0)) x_r_seen) with | true => (match (r_sym_reserve3 x_r_d2 x_r_ls false (List.cons (Prod.mk x_r_m2 x_r_s0) x_r_seen) x_r_ps' x_r_args') with | (Option.some x_r_p5) => (match x_r_p5 with | (Prod.mk x_r_l x_r_gs1) => (Option.some (Prod.mk (List.cons (Prod.mk (r_pending_mode x_r_first x_r_m2) x_r_s0) x_r_l) (List.cons (Option.some (Prod.mk (Prod.mk x_r_m2 x_r_s0) x_r_ch)) x_r_gs1)))) | Option.none => Option.none) | false => Option.none)) | Option.none => Option.none) | _ => Option.none) | Option.none => (match x_r_a0 with | (r_argument0.r_Lend0 _) => Option.none | _ => (match (r_sym_reserve3 x_r_d2 x_r_ls false x_r_seen x_r_ps' x_r_args') with | (Option.some x_r_p4) => (match x_r_p4 with | (Prod.mk x_r_l x_r_gs1) => (Option.some (Prod.mk x_r_l (List.cons Option.none x_r_gs1)))) | Option.none => Option.none))))))
def r_kfps (x_r_ls : (List r_level)) : (List (Prod r_mode r_src)) :=
  (match x_r_ls with | List.nil => List.nil | (List.cons x_r_l x_r_r1) => (match x_r_l with | (r_level.r_LChild _ _ _ x_r_fp) => (r_app x_r_fp (r_kfps x_r_r1)) | _ => (r_kfps x_r_r1)))
def r_src_ready (x_r_d2 : r_definition0) (x_r_g6 : (List (r_tree r_bit))) (x_r_s0 : r_src) : Bool :=
  (match x_r_s0 with | (r_src.r_Loc x_r_q) => (match (r_get x_r_g6 x_r_q) with | (Option.some x_r_x15) => (r_ready_treeb x_r_x15) | Option.none => false) | (r_src.r_Par x_r_n0 x_r_fs) => (match (r_nth_error (match x_r_d2 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) x_r_n0) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk _ x_r_tn) => (match (r_get_fields x_r_tn x_r_fs) with | (Option.some _) => true | Option.none => false)) | Option.none => false))
def r_sym_atom3 (x_r_d2 : r_definition0) (x_r_ls : (List r_level)) (x_r_g6 : r_facts) (x_r_e : r_expr) : (Option (Prod r_ty r_facts)) :=
  (match x_r_e with | (r_expr.r_Lit x_r_v2) => (Option.some (Prod.mk (r_shape x_r_v2) x_r_g6)) | (r_expr.r_CopyInt x_r_acc) => (match (r_sauth x_r_d2 x_r_ls r_mode.r_Shared x_r_acc) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_s0 _) => (match (r_ready_src x_r_d2 x_r_g6 x_r_s0 r_int_ty) with | true => (Option.some (Prod.mk r_int_ty x_r_g6)) | false => Option.none)) | Option.none => Option.none) | (r_expr.r_Move x_r_q) => (match (r_kclear x_r_ls (Prod.mk r_mode.r_Exclusive (r_src.r_Loc x_r_q)) List.nil) with | true => (r_sym_atom x_r_d2 x_r_g6 (r_expr.r_Move x_r_q)) | false => Option.none) | (r_expr.r_ViewAsValue _) => Option.none)
def r_sym_write3 (x_r_d2 : r_definition0) (x_r_ls : (List r_level)) (x_r_g6 : r_facts) (x_r_a0 : r_access) (x_r_t : r_ty) : (Option r_facts) :=
  (match (r_sauth x_r_d2 x_r_ls r_mode.r_Exclusive x_r_a0) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_s0 _) => (match x_r_a0 with | (r_access.r_Owner x_r_q) => (r_sym_write x_r_d2 x_r_g6 (r_access.r_Owner x_r_q) x_r_t) | (r_access.r_Via _ _) => (match (r_ready_src x_r_d2 x_r_g6 x_r_s0 x_r_t) with | true => (Option.some x_r_g6) | false => Option.none))) | Option.none => Option.none)
def r_arg_atom3 (x_r_d2 : r_definition0) (x_r_ls : (List r_level)) (x_r_s0 : (List (Prod r_mode r_src))) (x_r_g6 : r_facts) (x_r_e : r_expr) : (Option (Prod r_ty r_facts)) :=
  (match x_r_e with | (r_expr.r_Lit _) => (r_sym_atom3 x_r_d2 x_r_ls x_r_g6 x_r_e) | (r_expr.r_Move x_r_q) => (match (r_clear_of r_intent.r_Change x_r_q (r_locs x_r_s0)) with | true => (r_sym_atom3 x_r_d2 x_r_ls x_r_g6 x_r_e) | false => Option.none) | _ => Option.none)
def r_ready5 (x_r_d2 : r_definition0) (x_r_ls : (List r_level)) (x_r_ss : (List (List (Prod r_mode r_src)))) (x_r_d3 : r_definition0) (x_r_gsym : (List (Option r_plan0))) (x_r_g6 : r_facts) : Bool :=
  (match (match (match (r_aligned2 x_r_d2 x_r_g6 (match x_r_d3 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) (r_proj x_r_gsym)) with | true => (r_pend_ok x_r_ss (r_proj x_r_gsym)) | false => false) with | true => (r_bounded x_r_g6 x_r_ss) | false => false) with | true => (r_bounded x_r_g6 (List.cons (r_kfps x_r_ls) List.nil)) | false => false)
def r_list_eqb {A1 : Type} (x_r_e : (A1 → (A1 → Bool))) (x_r_x15 : (List A1)) (x_r_y8 : (List A1)) : Bool :=
  (match x_r_x15 with | List.nil => (match x_r_y8 with | List.nil => true | (List.cons _ _) => false) | (List.cons x_r_a0 x_r_x') => (match x_r_y8 with | List.nil => false | (List.cons x_r_b0 x_r_y') => (match (x_r_e x_r_a0 x_r_b0) with | true => (r_list_eqb x_r_e x_r_x' x_r_y') | false => false)))
def r_field_eqb (x_r_a0 : r_field) (x_r_b0 : r_field) : Bool :=
  (match x_r_a0 with | r_field.r_Fst => (match x_r_b0 with | r_field.r_Fst => true | r_field.r_Snd => false) | r_field.r_Snd => (match x_r_b0 with | r_field.r_Fst => false | r_field.r_Snd => true))
def r_path_eqb : ((List r_field) → ((List r_field) → Bool)) :=
  (r_list_eqb r_field_eqb)
def r_src_eqb (x_r_a0 : r_src) (x_r_b0 : r_src) : Bool :=
  (match x_r_a0 with | (r_src.r_Loc x_r_q) => (match x_r_q with | (Prod.mk x_r_n0 x_r_fs) => (match x_r_b0 with | (r_src.r_Loc x_r_q0) => (match x_r_q0 with | (Prod.mk x_r_n' x_r_fs') => (match (r_eqb0 x_r_n0 x_r_n') with | true => (r_path_eqb x_r_fs x_r_fs') | false => false)) | (r_src.r_Par _ _) => false)) | (r_src.r_Par x_r_n0 x_r_fs) => (match x_r_b0 with | (r_src.r_Loc _) => false | (r_src.r_Par x_r_n' x_r_fs') => (match (r_eqb0 x_r_n0 x_r_n') with | true => (r_path_eqb x_r_fs x_r_fs') | false => false)))
def r_ms_eqb (x_r_x15 : (Prod r_mode r_src)) (x_r_y8 : (Prod r_mode r_src)) : Bool :=
  (match (r_mode_eqb (r_fst x_r_x15) (r_fst x_r_y8)) with | true => (r_src_eqb (r_snd x_r_x15) (r_snd x_r_y8)) | false => false)
def r_chain_eqb (x_r_a0 : r_chain0) (x_r_b0 : r_chain0) : Bool :=
  (match (r_list_eqb r_eqb0 (match x_r_a0 with | (r_chain0.r_Chain x_r_kids _) => x_r_kids) (match x_r_b0 with | (r_chain0.r_Chain x_r_kids _) => x_r_kids)) with | true => (r_src_eqb (match x_r_a0 with | (r_chain0.r_Chain _ x_r_root1) => x_r_root1) (match x_r_b0 with | (r_chain0.r_Chain _ x_r_root1) => x_r_root1)) | false => false)
def r_boundary_eqb (x_r_a0 : r_boundary) (x_r_b0 : r_boundary) : Bool :=
  (match x_r_a0 with | r_boundary.r_Block => (match x_r_b0 with | r_boundary.r_Block => true | (r_boundary.r_Iter _ _) => false) | (r_boundary.r_Iter x_r_h x_r_x15) => (match x_r_b0 with | r_boundary.r_Block => false | (r_boundary.r_Iter x_r_h' x_r_x') => (match (r_eqb0 x_r_h x_r_h') with | true => (r_eqb0 x_r_x15 x_r_x') | false => false)))
def r_level_eqb (x_r_a0 : r_level) (x_r_b0 : r_level) : Bool :=
  (match x_r_a0 with | (r_level.r_LOpen x_r_x15) => (match x_r_b0 with | (r_level.r_LOpen x_r_y8) => (r_boundary_eqb x_r_x15 x_r_y8) | _ => false) | (r_level.r_LChild x_r_m2 x_r_s0 x_r_ch x_r_fp) => (match x_r_b0 with | (r_level.r_LChild x_r_m' x_r_s' x_r_ch' x_r_fp') => (match (match (match (r_mode_eqb x_r_m2 x_r_m') with | true => (r_src_eqb x_r_s0 x_r_s') | false => false) with | true => (r_chain_eqb x_r_ch x_r_ch') | false => false) with | true => (r_list_eqb r_ms_eqb x_r_fp x_r_fp') | false => false) | _ => false) | r_level.r_LHidden => (match x_r_b0 with | r_level.r_LHidden => true | _ => false))
abbrev r_row5  := (Prod (Prod Nat r_facts) (List r_level))
def r_present5 (x_r_rows3 : (List r_row5)) (x_r_q : Nat) (x_r_g6 : r_facts) (x_r_ls : (List r_level)) : Bool :=
  (r_existsb (fun x_r_r1 => (match (match (r_eqb0 (r_fst (r_fst x_r_r1)) x_r_q) with | true => (r_facts_eqb (r_snd (r_fst x_r_r1)) x_r_g6) | false => false) with | true => (r_list_eqb r_level_eqb (r_snd x_r_r1) x_r_ls) | false => false)) x_r_rows3)
def r_same_rootb (x_r_s0 : r_src) (x_r_r1 : r_src) : Bool :=
  (match x_r_s0 with | (r_src.r_Loc _) => (match x_r_r1 with | (r_src.r_Loc _) => true | (r_src.r_Par _ _) => false) | (r_src.r_Par x_r_n0 _) => (match x_r_r1 with | (r_src.r_Loc _) => false | (r_src.r_Par x_r_n' _) => (r_eqb0 x_r_n0 x_r_n')))
def r_wflb (x_r_d2 : r_definition0) (x_r_ls : (List r_level)) : Bool :=
  (match x_r_ls with | List.nil => true | (List.cons x_r_l x_r_r1) => (match x_r_l with | (r_level.r_LChild x_r_m2 x_r_s0 x_r_ch x_r_fp) => (match (match (match (r_valid x_r_d2 (Prod.mk x_r_m2 x_r_s0)) with | true => (r_forallb (r_valid x_r_d2) x_r_fp) | false => false) with | true => (r_same_rootb x_r_s0 (match x_r_ch with | (r_chain0.r_Chain _ x_r_root1) => x_r_root1)) | false => false) with | true => (r_wflb x_r_d2 x_r_r1) | false => false) | _ => (r_wflb x_r_d2 x_r_r1)))
def r_atom_in5 (x_r_d2 : r_definition0) (x_r_ls : (List r_level)) (x_r_ss : (List (List (Prod r_mode r_src)))) (x_r_g6 : r_facts) (x_r_a0 : r_expr) : (Option (Prod r_ty r_facts)) :=
  (match x_r_ss with | List.nil => (r_sym_atom3 x_r_d2 x_r_ls x_r_g6 x_r_a0) | (List.cons _ _) => (r_arg_atom3 x_r_d2 x_r_ls (r_concat x_r_ss) x_r_g6 x_r_a0))
def r_atomK5 (x_r_d2 : r_definition0) (x_r_ls : (List r_level)) (x_r_ss : (List (List (Prod r_mode r_src)))) (x_r_g6 : r_facts) (x_r_a0 : r_expr) (x_r_k0 : (r_ty → (r_facts → Bool))) : Bool :=
  (match (r_atom_in5 x_r_d2 x_r_ls x_r_ss x_r_g6 x_r_a0) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_t x_r_g') => (x_r_k0 x_r_t x_r_g')) | Option.none => false)
def r_args5 (x_r_ev : (r_facts → (r_expression0 → ((r_ty → (r_facts → Bool)) → Bool)))) (x_r_d0 : r_definition0) (x_r_ls : (List r_level)) (x_r_ss : (List (List (Prod r_mode r_src)))) (x_r_ps1 : r_formals) (x_r_args : (List r_argument0)) (x_r_g : r_facts) (x_r_fin : (r_facts → Bool)) : Bool :=
  (match x_r_ps1 with | List.nil => (match x_r_args with | List.nil => (x_r_fin x_r_g) | (List.cons _ _) => false) | (List.cons x_r_p3 x_r_ps') => (match x_r_p3 with | (Prod.mk x_r_p4 x_r_t) => (match x_r_p4 with | r_passing.r_ByTake => (match x_r_args with | List.nil => false | (List.cons x_r_a0 x_r_args') => (match x_r_a0 with | (r_argument0.r_Lend0 _) => false | (r_argument0.r_TakeMove0 x_r_q) => (r_atomK5 x_r_d0 x_r_ls x_r_ss x_r_g (r_expr.r_Move x_r_q) (fun x_r_u x_r_g' => (match (r_shape_eqb x_r_u x_r_t) with | true => (r_args5 x_r_ev x_r_d0 x_r_ls x_r_ss x_r_ps' x_r_args' x_r_g' x_r_fin) | false => false))) | (r_argument0.r_TakeLiteral0 x_r_v2) => (r_atomK5 x_r_d0 x_r_ls x_r_ss x_r_g (r_expr.r_Lit x_r_v2) (fun x_r_u x_r_g' => (match (r_shape_eqb x_r_u x_r_t) with | true => (r_args5 x_r_ev x_r_d0 x_r_ls x_r_ss x_r_ps' x_r_args' x_r_g' x_r_fin) | false => false))) | (r_argument0.r_TakeExpr x_r_e) => (x_r_ev x_r_g x_r_e (fun x_r_u x_r_g' => (match (r_shape_eqb x_r_u x_r_t) with | true => (r_args5 x_r_ev x_r_d0 x_r_ls x_r_ss x_r_ps' x_r_args' x_r_g' x_r_fin) | false => false))))) | _ => (match x_r_args with | List.nil => false | (List.cons x_r_a0 x_r_args') => (match x_r_a0 with | (r_argument0.r_Lend0 _) => (r_args5 x_r_ev x_r_d0 x_r_ls x_r_ss x_r_ps' x_r_args' x_r_g x_r_fin) | _ => false)))))
mutual
def r_eval5 (x_r_g : r_program2) (x_r_d0 : r_definition0) (x_r_ls : (List r_level)) (x_r_ss : (List (List (Prod r_mode r_src)))) (x_r_g7 : r_facts) (x_r_e : r_expression0) (x_r_k0 : (r_ty → (r_facts → Bool))) : Bool :=
  (match x_r_e with | (r_expression0.r_Atom0 x_r_a0) => (r_atomK5 x_r_d0 x_r_ls x_r_ss x_r_g7 x_r_a0 x_r_k0) | (r_expression0.r_Call0 x_r_fn x_r_args) => (match (r_nth_error (match x_r_g with | (r_program2.r_Program2 x_r_functions _ _) => x_r_functions) x_r_fn) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_d3 _) => (match (match x_r_d3 with | (r_definition0.r_Def0 _ x_r_returns _ _ _) => x_r_returns) with | (r_result.r_Owned x_r_tr) => (match (r_sym_reserve3 x_r_d0 x_r_ls true List.nil (match x_r_d3 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) (r_map r_plain1 x_r_args)) with | (Option.some x_r_p4) => (match x_r_p4 with | (Prod.mk x_r_l x_r_gsym) => (match (r_ready5 x_r_d0 x_r_ls x_r_ss x_r_d3 x_r_gsym x_r_g7) with | true => (nestedArgs x_r_g x_r_d0 x_r_ls (List.cons x_r_l x_r_ss) (match x_r_d3 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) x_r_args x_r_g7 (fun x_r_g' => (match (r_ready5 x_r_d0 x_r_ls x_r_ss x_r_d3 x_r_gsym x_r_g') with | true => (x_r_k0 x_r_tr x_r_g') | false => false))) | false => false)) | Option.none => false) | _ => false)) | Option.none => false))
termination_by sizeOf x_r_e
decreasing_by simp_wf; omega
def nestedArgs (prog : r_program2) (x_r_d0 : r_definition0) (x_r_ls : (List r_level)) (x_r_ss : (List (List (Prod r_mode r_src)))) (x_r_ps1 : r_formals) (x_r_args : (List r_argument0)) (x_r_g : r_facts) (x_r_fin : (r_facts → Bool)) : Bool :=
  (match x_r_ps1 with | List.nil => (match x_r_args with | List.nil => (x_r_fin x_r_g) | (List.cons _ _) => false) | (List.cons x_r_p3 x_r_ps') => (match x_r_p3 with | (Prod.mk x_r_p4 x_r_t) => (match x_r_p4 with | r_passing.r_ByTake => (match x_r_args with | List.nil => false | (List.cons x_r_a0 x_r_args') => (match x_r_a0 with | (r_argument0.r_Lend0 _) => false | (r_argument0.r_TakeMove0 x_r_q) => (r_atomK5 x_r_d0 x_r_ls x_r_ss x_r_g (r_expr.r_Move x_r_q) (fun x_r_u x_r_g' => (match (r_shape_eqb x_r_u x_r_t) with | true => (nestedArgs prog x_r_d0 x_r_ls x_r_ss x_r_ps' x_r_args' x_r_g' x_r_fin) | false => false))) | (r_argument0.r_TakeLiteral0 x_r_v2) => (r_atomK5 x_r_d0 x_r_ls x_r_ss x_r_g (r_expr.r_Lit x_r_v2) (fun x_r_u x_r_g' => (match (r_shape_eqb x_r_u x_r_t) with | true => (nestedArgs prog x_r_d0 x_r_ls x_r_ss x_r_ps' x_r_args' x_r_g' x_r_fin) | false => false))) | (r_argument0.r_TakeExpr x_r_e) => (r_eval5 prog x_r_d0 x_r_ls x_r_ss x_r_g x_r_e (fun x_r_u x_r_g' => (match (r_shape_eqb x_r_u x_r_t) with | true => (nestedArgs prog x_r_d0 x_r_ls x_r_ss x_r_ps' x_r_args' x_r_g' x_r_fin) | false => false))))) | _ => (match x_r_args with | List.nil => false | (List.cons x_r_a0 x_r_args') => (match x_r_a0 with | (r_argument0.r_Lend0 _) => (nestedArgs prog x_r_d0 x_r_ls x_r_ss x_r_ps' x_r_args' x_r_g x_r_fin) | _ => false)))))
termination_by sizeOf x_r_args
decreasing_by all_goals simp_wf; omega
end
def r_sink5 (x_r_give : (r_ty → (r_facts → Bool))) (x_r_d2 : r_definition0) (x_r_rows3 : (List r_row5)) (x_r_ls : (List r_level)) (x_r_k0 : r_sink) (x_r_t : r_ty) (x_r_g6 : r_facts) : Bool :=
  (match x_r_k0 with | (r_sink.r_Ignore x_r_q) => (r_present5 x_r_rows3 x_r_q x_r_g6 x_r_ls) | (r_sink.r_Store0 x_r_a0 x_r_q) => (match (r_sym_write3 x_r_d2 x_r_ls x_r_g6 x_r_a0 x_r_t) with | (Option.some x_r_g') => (r_present5 x_r_rows3 x_r_q x_r_g' x_r_ls) | Option.none => false) | (r_sink.r_Test x_r_y8 x_r_n0) => (match (match (r_shape_eqb x_r_t r_int_ty) with | true => (r_present5 x_r_rows3 x_r_y8 x_r_g6 x_r_ls) | false => false) with | true => (r_present5 x_r_rows3 x_r_n0 x_r_g6 x_r_ls) | false => false) | r_sink.r_Give0 => (x_r_give x_r_t x_r_g6) | _ => false)
def r_node5_ok (x_r_g6 : r_program2) (x_r_d2 : r_definition0) (x_r_rows3 : (List r_row5)) (x_r_give : (r_ty → (r_facts → Bool))) (x_r_r1 : r_row5) : Bool :=
  (match x_r_r1 with | (Prod.mk x_r_p3 x_r_ls) => (match x_r_p3 with | (Prod.mk x_r_pc x_r_g7) => (match (r_wflb x_r_d2 x_r_ls) with | true => (match (match x_r_g6 with | (r_program2.r_Program2 _ x_r_code0 _) => (x_r_code0 x_r_pc)) with | (Option.some x_r_n0) => (match x_r_n0 with | (r_node0.r_Eval2 x_r_e x_r_k0) => (match (r_public_sink x_r_k0) with | true => (r_eval5 x_r_g6 x_r_d2 x_r_ls List.nil x_r_g7 x_r_e (fun x_r_t x_r_g' => (r_sink5 x_r_give x_r_d2 x_r_rows3 x_r_ls x_r_k0 x_r_t x_r_g'))) | false => false) | (r_node0.r_Open x_r_b0 x_r_q) => (match x_r_b0 with | r_boundary.r_Block => (r_present5 x_r_rows3 x_r_q x_r_g7 (List.cons (r_level.r_LOpen r_boundary.r_Block) x_r_ls)) | (r_boundary.r_Iter _ _) => false) | (r_node0.r_Borrow2 x_r_m2 x_r_a0 x_r_q) => (match (r_sauth x_r_d2 x_r_ls x_r_m2 x_r_a0) with | (Option.some x_r_p4) => (match x_r_p4 with | (Prod.mk x_r_s0 x_r_ch) => (match (r_src_ready x_r_d2 x_r_g7 x_r_s0) with | true => (r_present5 x_r_rows3 x_r_q x_r_g7 (List.cons (r_level.r_LChild x_r_m2 x_r_s0 x_r_ch (List.cons (Prod.mk x_r_m2 x_r_s0) List.nil)) x_r_ls)) | false => false)) | Option.none => false) | (r_node0.r_EndChild x_r_q) => (match x_r_ls with | List.nil => false | (List.cons x_r_l x_r_r2) => (match x_r_l with | (r_level.r_LChild _ _ _ _) => (r_present5 x_r_rows3 x_r_q x_r_g7 (List.cons r_level.r_LHidden x_r_r2)) | _ => false)) | (r_node0.r_FallTo0 x_r_q) => (match x_r_ls with | List.nil => false | (List.cons _ x_r_r2) => (r_present5 x_r_rows3 x_r_q x_r_g7 x_r_r2)) | _ => false) | Option.none => false) | false => false)))
def r_validate5_fn (x_r_g6 : r_program2) (x_r_d2 : r_definition0) (x_r_entry : Nat) (x_r_rows3 : (List r_row5)) : Bool :=
  (match (r_present5 x_r_rows3 x_r_entry (r_entry_facts x_r_d2) List.nil) with | true => (r_forallb (r_node5_ok x_r_g6 x_r_d2 x_r_rows3 (r_give3_fn x_r_d2)) x_r_rows3) | false => false)
def r_validate5 (x_r_g6 : r_program2) (x_r_evidence10 : (List (List r_row5))) (x_r_pc : Nat) (x_r_f10 : r_facts) (x_r_main_rows10 : (List r_row5)) (x_r_t0 : r_ty) (x_r_g7 : r_facts) : Bool :=
  (match (match (match (r_eqb0 (r_length x_r_evidence10) (r_length (match x_r_g6 with | (r_program2.r_Program2 x_r_functions _ _) => x_r_functions))) with | true => (r_forallb (fun x_r_x15 => (match x_r_x15 with | (Prod.mk x_r_y8 x_r_rows3) => (match x_r_y8 with | (Prod.mk x_r_d2 x_r_entry) => (r_validate5_fn x_r_g6 x_r_d2 x_r_entry x_r_rows3)))) (r_combine (match x_r_g6 with | (r_program2.r_Program2 x_r_functions _ _) => x_r_functions) x_r_evidence10)) | false => false) with | true => (r_present5 x_r_main_rows10 x_r_pc x_r_f10 List.nil) | false => false) with | true => (r_forallb (r_node5_ok x_r_g6 (r_main_d x_r_t0) x_r_main_rows10 (r_give3_main x_r_t0 x_r_g7)) x_r_main_rows10) | false => false)
def r_inc : r_definition0 :=
  (r_descriptor (List.cons (Prod.mk r_passing.r_ByMut r_int_ty) (List.cons (Prod.mk r_passing.r_ByTake r_int_ty) List.nil)) (r_result.r_Owned r_int_ty))
def r_x6 : r_place :=
  (Prod.mk 0 List.nil)
def r_y3 : r_place :=
  (Prod.mk 1 List.nil)
def r_body3 (x_r_lend0 : r_access) : (List r_node0) :=
  (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_int_val (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XO r_positive.r_XH)))))) (r_sink.r_Store0 (r_access.r_Owner r_x6) 1)) (List.cons (r_node0.r_Open r_boundary.r_Block 2) (List.cons (r_node0.r_Borrow2 r_mode.r_Exclusive (r_access.r_Owner r_x6) 3) (List.cons (r_node0.r_Eval2 (r_expression0.r_Call0 0 (List.cons (r_argument0.r_Lend0 x_r_lend0) (List.cons (r_argument0.r_TakeLiteral0 (r_int_val (r_z.r_Zpos (r_positive.r_XO (r_positive.r_XO r_positive.r_XH))))) List.nil))) (r_sink.r_Store0 (r_access.r_Owner r_y3) 4)) (List.cons (r_node0.r_EndChild 5) (List.cons (r_node0.r_FallTo0 6) (List.cons (r_node0.r_FallTo0 7) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt (r_access.r_Owner r_x6))) r_sink.r_Give0) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt (r_access.r_Owner (Prod.mk 1 List.nil)))) (r_sink.r_Store0 (r_access.r_Via 0 List.nil) 9)) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt (r_access.r_Via 0 List.nil))) r_sink.r_Give0) List.nil))))))))))
def r_graph_with2 (x_r_lend0 : r_access) : r_program2 :=
  (r_program2.r_Program2 (List.cons (Prod.mk r_inc 8) List.nil) (r_nth_error (r_body3 x_r_lend0)) (fun _ => Option.none))
def r_graph6 : r_program2 :=
  (r_graph_with2 (r_access.r_Via 0 List.nil))
def r_child1 : r_level :=
  (r_level.r_LChild r_mode.r_Exclusive (r_src.r_Loc r_x6) (r_chain0.r_Chain List.nil (r_src.r_Loc r_x6)) (List.cons (Prod.mk r_mode.r_Exclusive (r_src.r_Loc r_x6)) List.nil))
def r_evidence2 : (List (List r_row5)) :=
  (List.cons (List.cons (Prod.mk (Prod.mk 8 (r_entry_facts r_inc)) List.nil) (List.cons (Prod.mk (Prod.mk 9 (r_entry_facts r_inc)) List.nil) List.nil)) List.nil)
def r_main_rows3 : (List r_row5) :=
  (List.cons (Prod.mk (Prod.mk 0 (List.cons (r_tree.r_Int false) (List.cons (r_tree.r_Int false) List.nil))) List.nil) (List.cons (Prod.mk (Prod.mk 1 (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Int false) List.nil))) List.nil) (List.cons (Prod.mk (Prod.mk 2 (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Int false) List.nil))) (List.cons (r_level.r_LOpen r_boundary.r_Block) List.nil)) (List.cons (Prod.mk (Prod.mk 3 (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Int false) List.nil))) (List.cons r_child1 (List.cons (r_level.r_LOpen r_boundary.r_Block) List.nil))) (List.cons (Prod.mk (Prod.mk 4 (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Int true) List.nil))) (List.cons r_child1 (List.cons (r_level.r_LOpen r_boundary.r_Block) List.nil))) (List.cons (Prod.mk (Prod.mk 5 (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Int true) List.nil))) (List.cons r_level.r_LHidden (List.cons (r_level.r_LOpen r_boundary.r_Block) List.nil))) (List.cons (Prod.mk (Prod.mk 6 (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Int true) List.nil))) (List.cons (r_level.r_LOpen r_boundary.r_Block) List.nil)) (List.cons (Prod.mk (Prod.mk 7 (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Int true) List.nil))) List.nil) List.nil))))))))
def r_check3 (x_r_g6 : r_program2) (x_r_rows3 : (List r_row5)) : Bool :=
  (r_validate5 x_r_g6 r_evidence2 0 (List.cons (r_tree.r_Int false) (List.cons (r_tree.r_Int false) List.nil)) x_r_rows3 r_int_ty (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Int true) List.nil)))
def r_paths_of (x_r_t : r_ty) : (List r_path) :=
  (List.cons List.nil (match x_r_t with | (r_tree.r_Record x_r_l x_r_r1) => (r_app (r_map (fun x_r_x15 => (List.cons r_field.r_Fst x_r_x15)) (r_paths_of x_r_l)) (r_map (fun x_r_x15 => (List.cons r_field.r_Snd x_r_x15)) (r_paths_of x_r_r1))) | _ => List.nil))
def r_selectorb (x_r_ps1 : r_formals) (x_r_m2 : r_mode) (x_r_t : r_ty) (x_r_o : r_origins) (x_r_n0 : Nat) (x_r_fs : r_path) : Bool :=
  (match (r_existsb (r_eqb0 x_r_n0) (r_origin_indices x_r_ps1 x_r_o)) with | true => (match (r_nth_error x_r_ps1 x_r_n0) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_pm x_r_input1) => (match (r_loan_mode x_r_pm) with | (Option.some x_r_source1) => (match (r_may_use (r_borrow_intent x_r_m2) x_r_source1) with | true => (match (r_get_fields x_r_input1 x_r_fs) with | (Option.some x_r_u) => (r_shape_eqb x_r_u x_r_t) | Option.none => false) | false => false) | Option.none => false)) | Option.none => false) | false => false)
def r_nodupb (x_r_ns : (List Nat)) : Bool :=
  (match x_r_ns with | List.nil => true | (List.cons x_r_n0 x_r_r1) => (match (r_negb (r_existsb (r_eqb0 x_r_n0) x_r_r1)) with | true => (r_nodupb x_r_r1) | false => false))
def r_borrowed_with (x_r_ps1 : r_formals) (x_r_m2 : r_mode) (x_r_i : Nat) : Bool :=
  (match (r_nth_error x_r_ps1 x_r_i) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_pm _) => (match (r_loan_mode x_r_pm) with | (Option.some x_r_source1) => (r_may_use (r_borrow_intent x_r_m2) x_r_source1) | Option.none => false)) | Option.none => false)
def r_valid_originb (x_r_ps1 : r_formals) (x_r_r1 : r_result) : Bool :=
  (match x_r_r1 with | (r_result.r_Owned _) => true | (r_result.r_View x_r_m2 _ x_r_o) => (let x_r_ns := (r_origin_indices x_r_ps1 x_r_o); (match (match (r_negb (r_eqb0 (r_length x_r_ns) 0)) with | true => (r_nodupb x_r_ns) | false => false) with | true => (r_forallb (r_borrowed_with x_r_ps1 x_r_m2) x_r_ns) | false => false)) | (r_result.r_Scoped _ x_r_o) => (let x_r_ns := (r_origin_indices x_r_ps1 x_r_o); (match (match (r_negb (r_eqb0 (r_length x_r_ns) 0)) with | true => (r_nodupb x_r_ns) | false => false) with | true => (r_forallb (r_borrowed_with x_r_ps1 r_mode.r_Shared) x_r_ns) | false => false)))
def r_vfp (x_r_gsym : (List (Option r_plan0))) (x_r_m2 : r_mode) (x_r_ns : (List Nat)) : (Option (List (Prod r_mode r_src))) :=
  (match x_r_ns with | List.nil => (Option.some List.nil) | (List.cons x_r_n0 x_r_r1) => (match (r_nth_error x_r_gsym x_r_n0) with | (Option.some x_r_o) => (match x_r_o with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_p4 _) => (match x_r_p4 with | (Prod.mk _ x_r_s0) => (match (r_vfp x_r_gsym x_r_m2 x_r_r1) with | (Option.some x_r_l) => (Option.some (List.cons (Prod.mk x_r_m2 x_r_s0) x_r_l)) | Option.none => Option.none))) | Option.none => Option.none) | Option.none => Option.none))
def r_view_ok (x_r_d2 : r_definition0) (x_r_n0 : Nat) (x_r_fs : r_path) : Bool :=
  (match (match x_r_d2 with | (r_definition0.r_Def0 _ x_r_returns _ _ _) => x_r_returns) with | (r_result.r_View x_r_m2 x_r_t x_r_o) => (match (r_selectorb (match x_r_d2 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) x_r_m2 x_r_t x_r_o x_r_n0 x_r_fs) with | true => (r_valid_originb (match x_r_d2 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) (match x_r_d2 with | (r_definition0.r_Def0 _ x_r_returns _ _ _) => x_r_returns)) | false => false) | _ => false)
def r_view_cont (x_r_rows3 : (List r_row5)) (x_r_ls : (List r_level)) (x_r_d2 : r_definition0) (x_r_gsym : (List (Option r_plan0))) (x_r_g6 : r_facts) (x_r_q : Nat) : Bool :=
  (match (match x_r_d2 with | (r_definition0.r_Def0 _ x_r_returns _ _ _) => x_r_returns) with | (r_result.r_View x_r_m2 x_r_t x_r_o) => (let x_r_ns := (r_origin_indices (match x_r_d2 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) x_r_o); (match (r_vfp x_r_gsym x_r_m2 x_r_ns) with | (Option.some x_r_fp) => (r_forallb (fun x_r_n0 => (match (r_nth_error (match x_r_d2 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) x_r_n0) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk _ x_r_input1) => (match (r_nth_error x_r_gsym x_r_n0) with | (Option.some x_r_o0) => (match x_r_o0 with | (Option.some x_r_p4) => (match x_r_p4 with | (Prod.mk x_r_p5 x_r_chn) => (match x_r_p5 with | (Prod.mk _ x_r_sn) => (r_forallb (fun x_r_fs => (match (r_negb (r_selectorb (match x_r_d2 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) x_r_m2 x_r_t x_r_o x_r_n0 x_r_fs)) with | true => true | false => (r_present5 x_r_rows3 x_r_q x_r_g6 (List.cons (r_level.r_LChild x_r_m2 (r_sext x_r_sn x_r_fs) x_r_chn x_r_fp) x_r_ls)))) (r_paths_of x_r_input1)))) | Option.none => false) | Option.none => false)) | Option.none => false)) x_r_ns) | Option.none => false)) | _ => false)
def r_finV (x_r_d2 : r_definition0) (x_r_rows3 : (List r_row5)) (x_r_ls : (List r_level)) (x_r_d3 : r_definition0) (x_r_gsym : (List (Option r_plan0))) (x_r_q : Nat) (x_r_g' : r_facts) : Bool :=
  (match (r_ready5 x_r_d2 x_r_ls List.nil x_r_d3 x_r_gsym x_r_g') with | true => (r_view_cont x_r_rows3 x_r_ls x_r_d3 x_r_gsym x_r_g' x_r_q) | false => false)
def r_view_call (x_r_g6 : r_program2) (x_r_d2 : r_definition0) (x_r_rows3 : (List r_row5)) (x_r_ls : (List r_level)) (x_r_g7 : r_facts) (x_r_fn : Nat) (x_r_args3 : (List r_argument0)) (x_r_q : Nat) : Bool :=
  (match (r_nth_error (match x_r_g6 with | (r_program2.r_Program2 x_r_functions _ _) => x_r_functions) x_r_fn) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_d3 _) => (match (match x_r_d3 with | (r_definition0.r_Def0 _ x_r_returns _ _ _) => x_r_returns) with | (r_result.r_View _ _ _) => (match (r_valid_originb (match x_r_d3 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) (match x_r_d3 with | (r_definition0.r_Def0 _ x_r_returns _ _ _) => x_r_returns)) with | true => (match (r_sym_reserve3 x_r_d2 x_r_ls true List.nil (match x_r_d3 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) (r_map r_plain1 x_r_args3)) with | (Option.some x_r_p4) => (match x_r_p4 with | (Prod.mk x_r_l x_r_gsym) => (match (r_ready5 x_r_d2 x_r_ls List.nil x_r_d3 x_r_gsym x_r_g7) with | true => (r_args5 (fun x_r_g' x_r_e' x_r_k' => (r_eval5 x_r_g6 x_r_d2 x_r_ls (List.cons x_r_l List.nil) x_r_g' x_r_e' x_r_k')) x_r_d2 x_r_ls (List.cons x_r_l List.nil) (match x_r_d3 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) x_r_args3 x_r_g7 (r_finV x_r_d2 x_r_rows3 x_r_ls x_r_d3 x_r_gsym x_r_q)) | false => false)) | Option.none => false) | false => false) | _ => false)) | Option.none => false)
def r_node6_ok (x_r_g6 : r_program2) (x_r_d2 : r_definition0) (x_r_rows3 : (List r_row5)) (x_r_give : (r_ty → (r_facts → Bool))) (x_r_r1 : r_row5) : Bool :=
  (match x_r_r1 with | (Prod.mk x_r_p3 x_r_ls) => (match x_r_p3 with | (Prod.mk x_r_pc x_r_g7) => (match (r_wflb x_r_d2 x_r_ls) with | true => (match (match x_r_g6 with | (r_program2.r_Program2 _ x_r_code0 _) => (x_r_code0 x_r_pc)) with | (Option.some x_r_n0) => (match x_r_n0 with | (r_node0.r_Eval2 x_r_e x_r_k0) => (match x_r_k0 with | (r_sink.r_BindView x_r_q) => (match x_r_e with | (r_expression0.r_Atom0 _) => false | (r_expression0.r_Call0 x_r_fn x_r_args3) => (r_view_call x_r_g6 x_r_d2 x_r_rows3 x_r_ls x_r_g7 x_r_fn x_r_args3 x_r_q)) | _ => (match (r_public_sink x_r_k0) with | true => (r_eval5 x_r_g6 x_r_d2 x_r_ls List.nil x_r_g7 x_r_e (fun x_r_t x_r_g' => (r_sink5 x_r_give x_r_d2 x_r_rows3 x_r_ls x_r_k0 x_r_t x_r_g'))) | false => false)) | (r_node0.r_Open x_r_b0 x_r_q) => (match x_r_b0 with | r_boundary.r_Block => (r_present5 x_r_rows3 x_r_q x_r_g7 (List.cons (r_level.r_LOpen r_boundary.r_Block) x_r_ls)) | (r_boundary.r_Iter _ _) => false) | (r_node0.r_Borrow2 x_r_m2 x_r_a0 x_r_q) => (match (r_sauth x_r_d2 x_r_ls x_r_m2 x_r_a0) with | (Option.some x_r_p4) => (match x_r_p4 with | (Prod.mk x_r_s0 x_r_ch) => (match (r_src_ready x_r_d2 x_r_g7 x_r_s0) with | true => (r_present5 x_r_rows3 x_r_q x_r_g7 (List.cons (r_level.r_LChild x_r_m2 x_r_s0 x_r_ch (List.cons (Prod.mk x_r_m2 x_r_s0) List.nil)) x_r_ls)) | false => false)) | Option.none => false) | (r_node0.r_EndChild x_r_q) => (match x_r_ls with | List.nil => false | (List.cons x_r_l x_r_r2) => (match x_r_l with | (r_level.r_LChild _ _ _ _) => (r_present5 x_r_rows3 x_r_q x_r_g7 (List.cons r_level.r_LHidden x_r_r2)) | _ => false)) | (r_node0.r_FallTo0 x_r_q) => (match x_r_ls with | List.nil => false | (List.cons _ x_r_r2) => (r_present5 x_r_rows3 x_r_q x_r_g7 x_r_r2)) | (r_node0.r_ReturnView1 x_r_n1 x_r_fs) => (r_view_ok x_r_d2 x_r_n1 x_r_fs) | _ => false) | Option.none => false) | false => false)))
def r_validate6_fn (x_r_g6 : r_program2) (x_r_d2 : r_definition0) (x_r_entry : Nat) (x_r_rows3 : (List r_row5)) : Bool :=
  (match (r_present5 x_r_rows3 x_r_entry (r_entry_facts x_r_d2) List.nil) with | true => (r_forallb (r_node6_ok x_r_g6 x_r_d2 x_r_rows3 (r_give3_fn x_r_d2)) x_r_rows3) | false => false)
def r_validate6 (x_r_g6 : r_program2) (x_r_evidence10 : (List (List r_row5))) (x_r_pc : Nat) (x_r_f10 : r_facts) (x_r_main_rows10 : (List r_row5)) (x_r_t0 : r_ty) (x_r_g7 : r_facts) : Bool :=
  (match (match (match (r_eqb0 (r_length x_r_evidence10) (r_length (match x_r_g6 with | (r_program2.r_Program2 x_r_functions _ _) => x_r_functions))) with | true => (r_forallb (fun x_r_x15 => (match x_r_x15 with | (Prod.mk x_r_y8 x_r_rows3) => (match x_r_y8 with | (Prod.mk x_r_d2 x_r_entry) => (r_validate6_fn x_r_g6 x_r_d2 x_r_entry x_r_rows3)))) (r_combine (match x_r_g6 with | (r_program2.r_Program2 x_r_functions _ _) => x_r_functions) x_r_evidence10)) | false => false) with | true => (r_present5 x_r_main_rows10 x_r_pc x_r_f10 List.nil) | false => false) with | true => (r_forallb (r_node6_ok x_r_g6 (r_main_d x_r_t0) x_r_main_rows10 (r_give3_main x_r_t0 x_r_g7)) x_r_main_rows10) | false => false)
def r_pair_ty1 : r_ty :=
  (r_tree.r_Record r_int_ty r_int_ty)
def r_pick : r_definition0 :=
  (r_descriptor (List.cons (Prod.mk r_passing.r_ByMut r_pair_ty1) List.nil) (r_result.r_View r_mode.r_Exclusive r_int_ty (r_origins.r_Default false)))
def r_x7 : r_place :=
  (Prod.mk 0 List.nil)
def r_body4 (x_r_dst : r_access) (x_r_sel : r_path) : (List r_node0) :=
  (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_tree.r_Record (r_int_val (r_z.r_Zpos (r_positive.r_XI r_positive.r_XH))) (r_int_val (r_z.r_Zpos (r_positive.r_XO (r_positive.r_XO r_positive.r_XH))))))) (r_sink.r_Store0 (r_access.r_Owner r_x7) 1)) (List.cons (r_node0.r_Eval2 (r_expression0.r_Call0 0 (List.cons (r_argument0.r_Lend0 (r_access.r_Owner r_x7)) List.nil)) (r_sink.r_BindView 2)) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_int_val (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XI r_positive.r_XH)))))) (r_sink.r_Store0 x_r_dst 3)) (List.cons (r_node0.r_FallTo0 4) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt (r_access.r_Owner (Prod.mk 0 (List.cons r_field.r_Snd List.nil))))) r_sink.r_Give0) (List.cons (r_node0.r_ReturnView1 0 x_r_sel) List.nil))))))
def r_graph_with3 (x_r_dst : r_access) (x_r_sel : r_path) : r_program2 :=
  (r_program2.r_Program2 (List.cons (Prod.mk r_pick 5) List.nil) (r_nth_error (r_body4 x_r_dst x_r_sel)) (fun _ => Option.none))
def r_graph7 : r_program2 :=
  (r_graph_with3 (r_access.r_Via 0 List.nil) (List.cons r_field.r_Snd List.nil))
def r_view1 (x_r_f10 : r_field) : r_level :=
  (r_level.r_LChild r_mode.r_Exclusive (r_src.r_Loc (Prod.mk 0 (List.cons x_r_f10 List.nil))) (r_chain0.r_Chain List.nil (r_src.r_Loc r_x7)) (List.cons (Prod.mk r_mode.r_Exclusive (r_src.r_Loc r_x7)) List.nil))
def r_evidence3 : (List (List r_row5)) :=
  (List.cons (List.cons (Prod.mk (Prod.mk 5 (r_entry_facts r_pick)) List.nil) List.nil) List.nil)
def r_init : r_facts :=
  (List.cons (r_tree.r_Record (r_tree.r_Int true) (r_tree.r_Int true)) List.nil)
def r_main_rows4 : (List r_row5) :=
  (List.cons (Prod.mk (Prod.mk 0 (List.cons (r_tree.r_Record (r_tree.r_Int false) (r_tree.r_Int false)) List.nil)) List.nil) (List.cons (Prod.mk (Prod.mk 1 r_init) List.nil) (List.cons (Prod.mk (Prod.mk 2 r_init) (List.cons (r_view1 r_field.r_Fst) List.nil)) (List.cons (Prod.mk (Prod.mk 2 r_init) (List.cons (r_view1 r_field.r_Snd) List.nil)) (List.cons (Prod.mk (Prod.mk 3 r_init) (List.cons (r_view1 r_field.r_Fst) List.nil)) (List.cons (Prod.mk (Prod.mk 3 r_init) (List.cons (r_view1 r_field.r_Snd) List.nil)) (List.cons (Prod.mk (Prod.mk 4 r_init) List.nil) List.nil)))))))
def r_check4 (x_r_g6 : r_program2) (x_r_rows3 : (List r_row5)) : Bool :=
  (r_validate6 x_r_g6 r_evidence3 0 (List.cons (r_tree.r_Record (r_tree.r_Int false) (r_tree.r_Int false)) List.nil) x_r_rows3 r_int_ty r_init)
abbrev r_lj  := (Prod r_level (List r_job0))
def r_bnd (x_r_l : r_level) : r_boundary :=
  (match x_r_l with | (r_level.r_LOpen x_r_b0) => x_r_b0 | _ => r_boundary.r_Block)
def r_value_eqb (x_r_a0 : r_value) (x_r_b0 : r_value) : Bool :=
  (match x_r_a0 with | (r_tree.r_Int x_r_x15) => (match x_r_b0 with | (r_tree.r_Int x_r_y8) => (r_eqb2 x_r_x15 x_r_y8) | _ => false) | (r_tree.r_Unit _) => (match x_r_b0 with | (r_tree.r_Unit _) => true | _ => false) | (r_tree.r_Record x_r_l x_r_r1) => (match x_r_b0 with | (r_tree.r_Record x_r_l' x_r_r') => (match (r_value_eqb x_r_l x_r_l') with | true => (r_value_eqb x_r_r1 x_r_r') | false => false) | _ => false))
def r_access_eqb (x_r_a0 : r_access) (x_r_b0 : r_access) : Bool :=
  (match x_r_a0 with | (r_access.r_Owner x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_n0 x_r_fs) => (match x_r_b0 with | (r_access.r_Owner x_r_p4) => (match x_r_p4 with | (Prod.mk x_r_n' x_r_fs') => (match (r_eqb0 x_r_n0 x_r_n') with | true => (r_path_eqb x_r_fs x_r_fs') | false => false)) | (r_access.r_Via _ _) => false)) | (r_access.r_Via x_r_n0 x_r_fs) => (match x_r_b0 with | (r_access.r_Owner _) => false | (r_access.r_Via x_r_n' x_r_fs') => (match (r_eqb0 x_r_n0 x_r_n') with | true => (r_path_eqb x_r_fs x_r_fs') | false => false)))
def r_expr_eqb (x_r_a0 : r_expr) (x_r_b0 : r_expr) : Bool :=
  (match x_r_a0 with | (r_expr.r_Lit x_r_v2) => (match x_r_b0 with | (r_expr.r_Lit x_r_w) => (r_value_eqb x_r_v2 x_r_w) | _ => false) | (r_expr.r_CopyInt x_r_x15) => (match x_r_b0 with | (r_expr.r_CopyInt x_r_y8) => (r_access_eqb x_r_x15 x_r_y8) | _ => false) | (r_expr.r_Move x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_n0 x_r_fs) => (match x_r_b0 with | (r_expr.r_Move x_r_p4) => (match x_r_p4 with | (Prod.mk x_r_n' x_r_fs') => (match (r_eqb0 x_r_n0 x_r_n') with | true => (r_path_eqb x_r_fs x_r_fs') | false => false)) | _ => false)) | (r_expr.r_ViewAsValue _) => false)
def r_job_eqb (x_r_a0 : r_job0) (x_r_b0 : r_job0) : Bool :=
  (match x_r_a0 with | (r_job0.r_Watch x_r_n0 x_r_q x_r_fs) => (match x_r_b0 with | (r_job0.r_Watch x_r_n' x_r_q' x_r_fs') => (match (match (match (r_eqb0 x_r_n0 x_r_n') with | true => (r_eqb0 (r_fst x_r_q) (r_fst x_r_q')) | false => false) with | true => (r_path_eqb (r_snd x_r_q) (r_snd x_r_q')) | false => false) with | true => (r_path_eqb x_r_fs x_r_fs') | false => false) | _ => false) | (r_job0.r_Alias x_r_d2 x_r_s0) => (match x_r_b0 with | (r_job0.r_Alias x_r_d' x_r_s') => (match (r_eqb0 x_r_d2 x_r_d') with | true => (r_eqb0 x_r_s0 x_r_s') | false => false) | _ => false) | (r_job0.r_Last0 x_r_n0) => (match x_r_b0 with | (r_job0.r_Last0 x_r_n') => (r_eqb0 x_r_n0 x_r_n') | _ => false) | (r_job0.r_Touch x_r_n0) => (match x_r_b0 with | (r_job0.r_Touch x_r_n') => (r_eqb0 x_r_n0 x_r_n') | _ => false) | (r_job0.r_Inspect0 x_r_e) => (match x_r_b0 with | (r_job0.r_Inspect0 x_r_e') => (r_expr_eqb x_r_e x_r_e') | _ => false) | (r_job0.r_Assign2 x_r_x15 x_r_e) => (match x_r_b0 with | (r_job0.r_Assign2 x_r_x' x_r_e') => (match (r_access_eqb x_r_x15 x_r_x') with | true => (r_expr_eqb x_r_e x_r_e') | false => false) | _ => false) | (r_job0.r_RetireLocal x_r_n0) => (match x_r_b0 with | (r_job0.r_RetireLocal x_r_n') => (r_eqb0 x_r_n0 x_r_n') | _ => false) | r_job0.r_Raise0 => (match x_r_b0 with | r_job0.r_Raise0 => true | _ => false) | (r_job0.r_Assert1 x_r_x15) => (match x_r_b0 with | (r_job0.r_Assert1 x_r_y8) => (r_eqb x_r_x15 x_r_y8) | _ => false) | (r_job0.r_Hook0 x_r_n0) => (match x_r_b0 with | (r_job0.r_Hook0 x_r_n') => (r_eqb0 x_r_n0 x_r_n') | _ => false) | _ => false)
def r_lj_eqb (x_r_a0 : r_lj) (x_r_b0 : r_lj) : Bool :=
  (match (r_level_eqb (r_fst x_r_a0) (r_fst x_r_b0)) with | true => (r_list_eqb r_job_eqb (r_snd x_r_a0) (r_snd x_r_b0)) | false => false)
abbrev r_row7  := (Prod (Prod Nat r_facts) (List r_lj))
def r_present7 (x_r_rows3 : (List r_row7)) (x_r_q : Nat) (x_r_g6 : r_facts) (x_r_ls : (List r_lj)) : Bool :=
  (r_existsb (fun x_r_r1 => (match (match (r_eqb0 (r_fst (r_fst x_r_r1)) x_r_q) with | true => (r_facts_eqb (r_snd (r_fst x_r_r1)) x_r_g6) | false => false) with | true => (r_list_eqb r_lj_eqb (r_snd x_r_r1) x_r_ls) | false => false)) x_r_rows3)
def r_jobs_ok (x_r_d2 : r_definition0) (x_r_ls : (List r_level)) (x_r_free : Bool) (x_r_js : (List r_job0)) (x_r_g6 : r_facts) (x_r_k0 : (r_facts → Bool)) : Bool :=
  (match x_r_js with | List.nil => (x_r_k0 x_r_g6) | (List.cons x_r_a0 x_r_rest) => (match x_r_a0 with | (r_job0.r_Inspect0 x_r_e) => (match x_r_free with | true => false | false => (match (r_sym_atom3 x_r_d2 x_r_ls x_r_g6 x_r_e) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk _ x_r_g') => (r_jobs_ok x_r_d2 x_r_ls x_r_free x_r_rest x_r_g' x_r_k0)) | Option.none => false)) | (r_job0.r_Assign2 x_r_a1 x_r_e) => (match x_r_free with | true => false | false => (match (r_sym_atom3 x_r_d2 x_r_ls x_r_g6 x_r_e) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_t x_r_g7) => (match (r_sym_write3 x_r_d2 x_r_ls x_r_g7 x_r_a1 x_r_t) with | (Option.some x_r_g8) => (r_jobs_ok x_r_d2 x_r_ls x_r_free x_r_rest x_r_g8 x_r_k0) | Option.none => false)) | Option.none => false)) | (r_job0.r_RetireLocal x_r_slot0) => (match x_r_free with | true => false | false => (match (r_sauth x_r_d2 x_r_ls r_mode.r_Exclusive (r_access.r_Owner (Prod.mk x_r_slot0 List.nil))) with | (Option.some _) => (match (r_clear_facts x_r_g6 (Prod.mk x_r_slot0 List.nil)) with | (Option.some x_r_g') => (r_jobs_ok x_r_d2 x_r_ls x_r_free x_r_rest x_r_g' x_r_k0) | Option.none => false) | Option.none => false)) | r_job0.r_Raise0 => true | (r_job0.r_Assert1 x_r_b0) => (match x_r_b0 with | true => (r_jobs_ok x_r_d2 x_r_ls x_r_free x_r_rest x_r_g6 x_r_k0) | false => true) | (r_job0.r_Hook0 _) => (r_jobs_ok x_r_d2 x_r_ls x_r_free x_r_rest x_r_g6 x_r_k0) | _ => false))
inductive r_swhy  : Type where
  | r_WFall : Nat → r_swhy
  | r_WAgain : r_swhy
  | r_WBreak : r_ty → r_swhy
  | r_WReturn : r_ty → r_swhy
  | r_WView : Nat → r_path → r_swhy
def r_is_view (x_r_w : r_swhy) : Bool :=
  (match x_r_w with | (r_swhy.r_WView _ _) => true | _ => false)
def r_unw (x_r_g6 : r_program2) (x_r_d2 : r_definition0) (x_r_rows3 : (List r_row7)) (x_r_give : (r_ty → (r_facts → Bool))) (x_r_ls : (List r_lj)) (x_r_g7 : r_facts) (x_r_w : r_swhy) : Bool :=
  (match x_r_ls with | List.nil => (match x_r_w with | (r_swhy.r_WReturn x_r_t) => (x_r_give x_r_t x_r_g7) | (r_swhy.r_WView x_r_n0 x_r_fs) => (r_view_ok x_r_d2 x_r_n0 x_r_fs) | _ => false) | (List.cons x_r_l0 x_r_r1) => (match x_r_l0 with | (Prod.mk x_r_l x_r_js) => (r_jobs_ok x_r_d2 (r_map r_fst x_r_ls) (r_is_view x_r_w) x_r_js x_r_g7 (fun x_r_g' => (match x_r_w with | (r_swhy.r_WFall x_r_q) => (r_present7 x_r_rows3 x_r_q x_r_g' x_r_r1) | r_swhy.r_WAgain => (match (r_bnd x_r_l) with | r_boundary.r_Block => (r_unw x_r_g6 x_r_d2 x_r_rows3 x_r_give x_r_r1 x_r_g' x_r_w) | (r_boundary.r_Iter x_r_h _) => (r_present7 x_r_rows3 x_r_h x_r_g' x_r_r1)) | (r_swhy.r_WBreak x_r_t) => (match (r_bnd x_r_l) with | r_boundary.r_Block => (r_unw x_r_g6 x_r_d2 x_r_rows3 x_r_give x_r_r1 x_r_g' x_r_w) | (r_boundary.r_Iter _ x_r_dest) => (match (match x_r_g6 with | (r_program2.r_Program2 _ _ x_r_receive) => (x_r_receive x_r_dest)) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_a0 x_r_q) => (match (r_sym_write3 x_r_d2 (r_map r_fst x_r_r1) x_r_g' x_r_a0 x_r_t) with | (Option.some x_r_g'') => (r_present7 x_r_rows3 x_r_q x_r_g'' x_r_r1) | Option.none => false)) | Option.none => false)) | _ => (r_unw x_r_g6 x_r_d2 x_r_rows3 x_r_give x_r_r1 x_r_g' x_r_w))))))
def r_view_cont7 (x_r_rows3 : (List r_row7)) (x_r_ls : (List r_lj)) (x_r_d2 : r_definition0) (x_r_gsym : (List (Option r_plan0))) (x_r_g6 : r_facts) (x_r_q : Nat) : Bool :=
  (match (match x_r_d2 with | (r_definition0.r_Def0 _ x_r_returns _ _ _) => x_r_returns) with | (r_result.r_View x_r_m2 x_r_t x_r_o) => (let x_r_ns := (r_origin_indices (match x_r_d2 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) x_r_o); (match (r_vfp x_r_gsym x_r_m2 x_r_ns) with | (Option.some x_r_fp) => (r_forallb (fun x_r_n0 => (match (r_nth_error (match x_r_d2 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) x_r_n0) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk _ x_r_input1) => (match (r_nth_error x_r_gsym x_r_n0) with | (Option.some x_r_o0) => (match x_r_o0 with | (Option.some x_r_p4) => (match x_r_p4 with | (Prod.mk x_r_p5 x_r_chn) => (match x_r_p5 with | (Prod.mk _ x_r_sn) => (r_forallb (fun x_r_fs => (match (r_negb (r_selectorb (match x_r_d2 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) x_r_m2 x_r_t x_r_o x_r_n0 x_r_fs)) with | true => true | false => (r_present7 x_r_rows3 x_r_q x_r_g6 (List.cons (Prod.mk (r_level.r_LChild x_r_m2 (r_sext x_r_sn x_r_fs) x_r_chn x_r_fp) List.nil) x_r_ls)))) (r_paths_of x_r_input1)))) | Option.none => false) | Option.none => false)) | Option.none => false)) x_r_ns) | Option.none => false)) | _ => false)
def r_sink7 (x_r_g6 : r_program2) (x_r_d2 : r_definition0) (x_r_rows3 : (List r_row7)) (x_r_give : (r_ty → (r_facts → Bool))) (x_r_ls : (List r_lj)) (x_r_k0 : r_sink) (x_r_t : r_ty) (x_r_g7 : r_facts) : Bool :=
  (match x_r_k0 with | (r_sink.r_Ignore x_r_q) => (r_present7 x_r_rows3 x_r_q x_r_g7 x_r_ls) | (r_sink.r_Store0 x_r_a0 x_r_q) => (match (r_sym_write3 x_r_d2 (r_map r_fst x_r_ls) x_r_g7 x_r_a0 x_r_t) with | (Option.some x_r_g') => (r_present7 x_r_rows3 x_r_q x_r_g' x_r_ls) | Option.none => false) | (r_sink.r_Test x_r_y8 x_r_n0) => (match (match (r_shape_eqb x_r_t r_int_ty) with | true => (r_present7 x_r_rows3 x_r_y8 x_r_g7 x_r_ls) | false => false) with | true => (r_present7 x_r_rows3 x_r_n0 x_r_g7 x_r_ls) | false => false) | r_sink.r_Give0 => (r_unw x_r_g6 x_r_d2 x_r_rows3 x_r_give x_r_ls x_r_g7 (r_swhy.r_WReturn x_r_t)) | r_sink.r_Leave => (r_unw x_r_g6 x_r_d2 x_r_rows3 x_r_give x_r_ls x_r_g7 (r_swhy.r_WBreak x_r_t)) | _ => false)
def r_finV7 (x_r_d2 : r_definition0) (x_r_rows3 : (List r_row7)) (x_r_ls : (List (Prod r_level (List r_job0)))) (x_r_d3 : r_definition0) (x_r_gsym : (List (Option r_plan0))) (x_r_q : Nat) (x_r_g' : r_facts) : Bool :=
  (match (r_ready5 x_r_d2 (r_map r_fst x_r_ls) List.nil x_r_d3 x_r_gsym x_r_g') with | true => (r_view_cont7 x_r_rows3 x_r_ls x_r_d3 x_r_gsym x_r_g' x_r_q) | false => false)
def r_view_call7 (x_r_g6 : r_program2) (x_r_d2 : r_definition0) (x_r_rows3 : (List r_row7)) (x_r_ls : (List r_lj)) (x_r_g7 : r_facts) (x_r_fn : Nat) (x_r_args3 : (List r_argument0)) (x_r_q : Nat) : Bool :=
  (match (r_nth_error (match x_r_g6 with | (r_program2.r_Program2 x_r_functions _ _) => x_r_functions) x_r_fn) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_d3 _) => (match (match x_r_d3 with | (r_definition0.r_Def0 _ x_r_returns _ _ _) => x_r_returns) with | (r_result.r_View _ _ _) => (match (r_valid_originb (match x_r_d3 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) (match x_r_d3 with | (r_definition0.r_Def0 _ x_r_returns _ _ _) => x_r_returns)) with | true => (match (r_sym_reserve3 x_r_d2 (r_map r_fst x_r_ls) true List.nil (match x_r_d3 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) (r_map r_plain1 x_r_args3)) with | (Option.some x_r_p4) => (match x_r_p4 with | (Prod.mk x_r_l x_r_gsym) => (match (r_ready5 x_r_d2 (r_map r_fst x_r_ls) List.nil x_r_d3 x_r_gsym x_r_g7) with | true => (r_args5 (fun x_r_g' x_r_e' x_r_k' => (r_eval5 x_r_g6 x_r_d2 (r_map r_fst x_r_ls) (List.cons x_r_l List.nil) x_r_g' x_r_e' x_r_k')) x_r_d2 (r_map r_fst x_r_ls) (List.cons x_r_l List.nil) (match x_r_d3 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) x_r_args3 x_r_g7 (r_finV7 x_r_d2 x_r_rows3 x_r_ls x_r_d3 x_r_gsym x_r_q)) | false => false)) | Option.none => false) | false => false) | _ => false)) | Option.none => false)
def r_node7_ok (x_r_g6 : r_program2) (x_r_d2 : r_definition0) (x_r_rows3 : (List r_row7)) (x_r_give : (r_ty → (r_facts → Bool))) (x_r_r1 : r_row7) : Bool :=
  (match x_r_r1 with | (Prod.mk x_r_p3 x_r_ls) => (match x_r_p3 with | (Prod.mk x_r_pc x_r_g7) => (match (r_wflb x_r_d2 (r_map r_fst x_r_ls)) with | true => (match (match x_r_g6 with | (r_program2.r_Program2 _ x_r_code0 _) => (x_r_code0 x_r_pc)) with | (Option.some x_r_n0) => (match x_r_n0 with | (r_node0.r_Eval2 x_r_e x_r_k0) => (match x_r_k0 with | (r_sink.r_BindView x_r_q) => (match x_r_e with | (r_expression0.r_Atom0 _) => false | (r_expression0.r_Call0 x_r_fn x_r_args3) => (r_view_call7 x_r_g6 x_r_d2 x_r_rows3 x_r_ls x_r_g7 x_r_fn x_r_args3 x_r_q)) | _ => (match (r_public_sink x_r_k0) with | true => (r_eval5 x_r_g6 x_r_d2 (r_map r_fst x_r_ls) List.nil x_r_g7 x_r_e (fun x_r_t x_r_g' => (r_sink7 x_r_g6 x_r_d2 x_r_rows3 x_r_give x_r_ls x_r_k0 x_r_t x_r_g'))) | false => false)) | (r_node0.r_Open x_r_b0 x_r_q) => (r_present7 x_r_rows3 x_r_q x_r_g7 (List.cons (Prod.mk (r_level.r_LOpen x_r_b0) List.nil) x_r_ls)) | (r_node0.r_Borrow2 x_r_m2 x_r_a0 x_r_q) => (match (r_sauth x_r_d2 (r_map r_fst x_r_ls) x_r_m2 x_r_a0) with | (Option.some x_r_p4) => (match x_r_p4 with | (Prod.mk x_r_s0 x_r_ch) => (match (r_src_ready x_r_d2 x_r_g7 x_r_s0) with | true => (r_present7 x_r_rows3 x_r_q x_r_g7 (List.cons (Prod.mk (r_level.r_LChild x_r_m2 x_r_s0 x_r_ch (List.cons (Prod.mk x_r_m2 x_r_s0) List.nil)) List.nil) x_r_ls)) | false => false)) | Option.none => false) | (r_node0.r_EndChild x_r_q) => (match x_r_ls with | List.nil => false | (List.cons x_r_l x_r_r2) => (match x_r_l with | (Prod.mk x_r_l0 x_r_l1) => (match x_r_l0 with | (r_level.r_LChild _ _ _ _) => (match x_r_l1 with | List.nil => (r_present7 x_r_rows3 x_r_q x_r_g7 (List.cons (Prod.mk r_level.r_LHidden List.nil) x_r_r2)) | (List.cons _ _) => false) | _ => false))) | (r_node0.r_Declare x_r_slot0 x_r_q) => (match x_r_ls with | List.nil => false | (List.cons x_r_l0 x_r_r2) => (match x_r_l0 with | (Prod.mk x_r_l x_r_js) => (r_present7 x_r_rows3 x_r_q x_r_g7 (List.cons (Prod.mk x_r_l (r_declare x_r_slot0 x_r_js)) x_r_r2)))) | (r_node0.r_Defer0 x_r_body6 x_r_q) => (match (r_forallb r_ordinary x_r_body6) with | true => (match x_r_ls with | List.nil => false | (List.cons x_r_l0 x_r_r2) => (match x_r_l0 with | (Prod.mk x_r_l x_r_js) => (r_present7 x_r_rows3 x_r_q x_r_g7 (List.cons (Prod.mk x_r_l (r_app x_r_body6 x_r_js)) x_r_r2)))) | false => false) | (r_node0.r_Perform0 x_r_a0 x_r_q) => (match (r_ordinary x_r_a0) with | true => (r_jobs_ok x_r_d2 (r_map r_fst x_r_ls) false (List.cons x_r_a0 List.nil) x_r_g7 (fun x_r_g' => (r_present7 x_r_rows3 x_r_q x_r_g' x_r_ls))) | false => false) | (r_node0.r_FallTo0 x_r_q) => (r_unw x_r_g6 x_r_d2 x_r_rows3 x_r_give x_r_ls x_r_g7 (r_swhy.r_WFall x_r_q)) | r_node0.r_Continue0 => (r_unw x_r_g6 x_r_d2 x_r_rows3 x_r_give x_r_ls x_r_g7 r_swhy.r_WAgain) | (r_node0.r_ReturnView1 x_r_n1 x_r_fs) => (match (r_view_ok x_r_d2 x_r_n1 x_r_fs) with | true => (r_unw x_r_g6 x_r_d2 x_r_rows3 x_r_give x_r_ls x_r_g7 (r_swhy.r_WView x_r_n1 x_r_fs)) | false => false) | _ => false) | Option.none => false) | false => false)))
def r_validate7_fn (x_r_g6 : r_program2) (x_r_d2 : r_definition0) (x_r_entry : Nat) (x_r_rows3 : (List r_row7)) : Bool :=
  (match (r_present7 x_r_rows3 x_r_entry (r_entry_facts x_r_d2) List.nil) with | true => (r_forallb (r_node7_ok x_r_g6 x_r_d2 x_r_rows3 (r_give3_fn x_r_d2)) x_r_rows3) | false => false)
def r_validate7 (x_r_g6 : r_program2) (x_r_evidence10 : (List (List r_row7))) (x_r_pc : Nat) (x_r_f10 : r_facts) (x_r_main_rows10 : (List r_row7)) (x_r_t0 : r_ty) (x_r_g7 : r_facts) : Bool :=
  (match (match (match (r_eqb0 (r_length x_r_evidence10) (r_length (match x_r_g6 with | (r_program2.r_Program2 x_r_functions _ _) => x_r_functions))) with | true => (r_forallb (fun x_r_x15 => (match x_r_x15 with | (Prod.mk x_r_y8 x_r_rows3) => (match x_r_y8 with | (Prod.mk x_r_d2 x_r_entry) => (r_validate7_fn x_r_g6 x_r_d2 x_r_entry x_r_rows3)))) (r_combine (match x_r_g6 with | (r_program2.r_Program2 x_r_functions _ _) => x_r_functions) x_r_evidence10)) | false => false) with | true => (r_present7 x_r_main_rows10 x_r_pc x_r_f10 List.nil) | false => false) with | true => (r_forallb (r_node7_ok x_r_g6 (r_main_d x_r_t0) x_r_main_rows10 (r_give3_main x_r_t0 x_r_g7)) x_r_main_rows10) | false => false)
def r_x8 : r_place :=
  (Prod.mk 0 List.nil)
def r_y4 : r_place :=
  (Prod.mk 1 List.nil)
def r_loop_body : (List r_node0) :=
  (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_int_val (r_z.r_Zpos r_positive.r_XH)))) (r_sink.r_Store0 (r_access.r_Owner r_x8) 1)) (List.cons (r_node0.r_Open (r_boundary.r_Iter 1 8) 2) (List.cons (r_node0.r_Defer0 (List.cons (r_job0.r_Hook0 42) List.nil) 3) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt (r_access.r_Owner r_x8))) (r_sink.r_Test 4 6)) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_int_val r_z.r_Z0))) (r_sink.r_Store0 (r_access.r_Owner r_x8) 5)) (List.cons r_node0.r_Continue0 (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_int_val (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XO (r_positive.r_XO r_positive.r_XH))))))) r_sink.r_Leave) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt (r_access.r_Owner r_y4))) r_sink.r_Give0) List.nil))))))))
def r_loop1 : r_program2 :=
  (r_program2.r_Program2 List.nil (r_nth_error r_loop_body) (fun x_r_n0 => (match (r_eqb0 x_r_n0 8) with | true => (Option.some (Prod.mk (r_access.r_Owner r_y4) 7)) | false => Option.none)))
def r_it : r_level :=
  (r_level.r_LOpen (r_boundary.r_Iter 1 8))
def r_f0 : r_facts :=
  (List.cons (r_tree.r_Int false) (List.cons (r_tree.r_Int false) List.nil))
def r_a : r_facts :=
  (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Int false) List.nil))
def r_b : r_facts :=
  (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Int true) List.nil))
def r_loop_rows (x_r_js : (List r_job0)) : (List r_row7) :=
  (List.cons (Prod.mk (Prod.mk 0 r_f0) List.nil) (List.cons (Prod.mk (Prod.mk 1 r_a) List.nil) (List.cons (Prod.mk (Prod.mk 2 r_a) (List.cons (Prod.mk r_it List.nil) List.nil)) (List.cons (Prod.mk (Prod.mk 3 r_a) (List.cons (Prod.mk r_it x_r_js) List.nil)) (List.cons (Prod.mk (Prod.mk 4 r_a) (List.cons (Prod.mk r_it x_r_js) List.nil)) (List.cons (Prod.mk (Prod.mk 5 r_a) (List.cons (Prod.mk r_it x_r_js) List.nil)) (List.cons (Prod.mk (Prod.mk 6 r_a) (List.cons (Prod.mk r_it x_r_js) List.nil)) (List.cons (Prod.mk (Prod.mk 7 r_b) List.nil) List.nil))))))))
def r_decl_body (x_r_rd : r_access) : (List r_node0) :=
  (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_int_val (r_z.r_Zpos (r_positive.r_XO r_positive.r_XH))))) (r_sink.r_Store0 (r_access.r_Owner r_y4) 1)) (List.cons (r_node0.r_Open r_boundary.r_Block 2) (List.cons (r_node0.r_Declare 0 3) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_int_val (r_z.r_Zpos (r_positive.r_XO (r_positive.r_XO r_positive.r_XH)))))) (r_sink.r_Store0 (r_access.r_Owner r_x8) 4)) (List.cons (r_node0.r_FallTo0 5) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt x_r_rd)) r_sink.r_Give0) List.nil))))))
def r_decl (x_r_rd : r_access) : r_program2 :=
  (r_program2.r_Program2 List.nil (r_nth_error (r_decl_body x_r_rd)) (fun _ => Option.none))
def r_c0 : r_facts :=
  (List.cons (r_tree.r_Int false) (List.cons (r_tree.r_Int true) List.nil))
def r_blk : r_level :=
  (r_level.r_LOpen r_boundary.r_Block)
def r_decl_rows : (List r_row7) :=
  (List.cons (Prod.mk (Prod.mk 0 r_f0) List.nil) (List.cons (Prod.mk (Prod.mk 1 r_c0) List.nil) (List.cons (Prod.mk (Prod.mk 2 r_c0) (List.cons (Prod.mk r_blk List.nil) List.nil)) (List.cons (Prod.mk (Prod.mk 3 r_c0) (List.cons (Prod.mk r_blk (List.cons (r_job0.r_RetireLocal 0) List.nil)) List.nil)) (List.cons (Prod.mk (Prod.mk 4 r_b) (List.cons (Prod.mk r_blk (List.cons (r_job0.r_RetireLocal 0) List.nil)) List.nil)) (List.cons (Prod.mk (Prod.mk 5 r_c0) List.nil) List.nil))))))
def r_kid : r_level :=
  (r_level.r_LChild r_mode.r_Exclusive (r_src.r_Loc r_x8) (r_chain0.r_Chain List.nil (r_src.r_Loc r_x8)) (List.cons (Prod.mk r_mode.r_Exclusive (r_src.r_Loc r_x8)) List.nil))
def r_perform_body (x_r_dst : r_access) : (List r_node0) :=
  (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_int_val (r_z.r_Zpos r_positive.r_XH)))) (r_sink.r_Store0 (r_access.r_Owner r_x8) 1)) (List.cons (r_node0.r_Borrow2 r_mode.r_Exclusive (r_access.r_Owner r_x8) 2) (List.cons (r_node0.r_Perform0 (r_job0.r_Assign2 x_r_dst (r_expr.r_Lit (r_int_val (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XO r_positive.r_XH)))))) 3) (List.cons (r_node0.r_FallTo0 4) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt (r_access.r_Owner r_x8))) r_sink.r_Give0) List.nil)))))
def r_perform0 (x_r_dst : r_access) : r_program2 :=
  (r_program2.r_Program2 List.nil (r_nth_error (r_perform_body x_r_dst)) (fun _ => Option.none))
def r_perform_rows : (List r_row7) :=
  (List.cons (Prod.mk (Prod.mk 0 r_f0) List.nil) (List.cons (Prod.mk (Prod.mk 1 r_a) List.nil) (List.cons (Prod.mk (Prod.mk 2 r_a) (List.cons (Prod.mk r_kid List.nil) List.nil)) (List.cons (Prod.mk (Prod.mk 3 r_a) (List.cons (Prod.mk r_kid List.nil) List.nil)) (List.cons (Prod.mk (Prod.mk 4 r_a) List.nil) List.nil)))))
inductive r_input0  : Type where
  | r_Whole : r_input0
  | r_Projected : r_input0
def r_arg (x_r_i : r_input0) : r_place :=
  (match x_r_i with | r_input0.r_Whole => (Prod.mk 0 List.nil) | r_input0.r_Projected => (Prod.mk 0 (List.cons r_field.r_Fst List.nil)))
def r_reader (x_r_i : r_input0) : r_definition0 :=
  (r_descriptor (List.cons (Prod.mk r_passing.r_ByBorrow (match x_r_i with | r_input0.r_Whole => (r_tree.r_Record r_int_ty r_int_ty) | r_input0.r_Projected => r_int_ty)) List.nil) (r_result.r_View r_mode.r_Shared r_int_ty (r_origins.r_Default false)))
def r_graph8 (x_r_i : r_input0) (x_r_dst : r_field) : r_program2 :=
  (r_program2.r_Program2 (List.cons (Prod.mk (r_reader x_r_i) 3) List.nil) (r_nth_error (List.cons (r_node0.r_Eval2 (r_expression0.r_Call0 0 (List.cons (r_argument0.r_Lend0 (r_access.r_Owner (r_arg x_r_i))) List.nil)) (r_sink.r_BindView 1)) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_int_val (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XI r_positive.r_XH)))))) (r_sink.r_Store0 (r_access.r_Owner (Prod.mk 0 (List.cons x_r_dst List.nil))) 2)) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt (r_access.r_Via 0 List.nil))) r_sink.r_Give0) (List.cons (r_node0.r_ReturnView1 0 (match x_r_i with | r_input0.r_Whole => (List.cons r_field.r_Fst List.nil) | r_input0.r_Projected => List.nil)) List.nil))))) (fun _ => Option.none))
def r_live2 : r_facts :=
  (List.cons (r_tree.r_Record (r_tree.r_Int true) (r_tree.r_Int true)) List.nil)
def r_bound (x_r_i : r_input0) (x_r_f10 : r_field) : (List r_lj) :=
  (List.cons (Prod.mk (r_level.r_LChild r_mode.r_Shared (r_src.r_Loc (Prod.mk 0 (List.cons x_r_f10 List.nil))) (r_chain0.r_Chain List.nil (r_src.r_Loc (r_arg x_r_i))) (List.cons (Prod.mk r_mode.r_Shared (r_src.r_Loc (r_arg x_r_i))) List.nil)) List.nil) List.nil)
def r_tables : (List (List r_row7)) :=
  (List.cons (List.cons (Prod.mk (Prod.mk 3 (r_entry_facts (r_reader r_input0.r_Projected))) List.nil) List.nil) List.nil)
def r_witness : (List r_row7) :=
  (List.cons (Prod.mk (Prod.mk 0 r_live2) List.nil) (List.cons (Prod.mk (Prod.mk 1 r_live2) (r_bound r_input0.r_Projected r_field.r_Fst)) (List.cons (Prod.mk (Prod.mk 2 r_live2) (r_bound r_input0.r_Projected r_field.r_Fst)) List.nil)))
inductive r_sorigin  : Type where
  | r_SScalar : r_sorigin
  | r_SLoan : r_src → r_sorigin
abbrev r_senv  := (List (Prod Nat r_sorigin))
def r_slookup (x_r_n0 : Nat) (x_r_e : r_senv) : (Option r_sorigin) :=
  (match x_r_e with | List.nil => Option.none | (List.cons x_r_p3 x_r_rest) => (match x_r_p3 with | (Prod.mk x_r_k0 x_r_o) => (match (r_eqb0 x_r_n0 x_r_k0) with | true => (Option.some x_r_o) | false => (r_slookup x_r_n0 x_r_rest))))
def r_sforget (x_r_n0 : Nat) (x_r_e : r_senv) : (List (Prod Nat r_sorigin)) :=
  (r_filter (fun x_r_b0 => (r_negb (r_eqb0 x_r_n0 (r_fst x_r_b0)))) x_r_e)
def r_sinsert (x_r_n0 : Nat) (x_r_o : r_sorigin) (x_r_e : r_senv) : r_senv :=
  (match x_r_e with | List.nil => (List.cons (Prod.mk x_r_n0 x_r_o) List.nil) | (List.cons x_r_p3 x_r_rest) => (match x_r_p3 with | (Prod.mk x_r_k0 x_r_v2) => (match (r_ltb x_r_n0 x_r_k0) with | true => (List.cons (Prod.mk x_r_n0 x_r_o) x_r_e) | false => (List.cons (Prod.mk x_r_k0 x_r_v2) (r_sinsert x_r_n0 x_r_o x_r_rest)))))
def r_senv_bind (x_r_n0 : Nat) (x_r_o : r_sorigin) (x_r_e : r_senv) : r_senv :=
  (r_sinsert x_r_n0 x_r_o (r_sforget x_r_n0 x_r_e))
abbrev r_snm  := (Prod (Prod r_senv (List (Prod Nat r_path))) (List r_writer0))
def r_sact (x_r_nm : r_snm) : r_senv :=
  (r_fst (r_fst x_r_nm))
def r_ssx (x_r_nm : r_snm) : (List (Prod Nat r_path)) :=
  (r_snd (r_fst x_r_nm))
def r_sws : (r_snm → (List r_writer0)) :=
  r_snd
def r_no_names : r_snm :=
  (Prod.mk (Prod.mk List.nil List.nil) List.nil)
def r_sfx (x_r_sx : (List (Prod Nat r_path))) (x_r_k0 : Nat) : r_path :=
  (match x_r_sx with | List.nil => List.nil | (List.cons x_r_p3 x_r_r1) => (match x_r_p3 with | (Prod.mk x_r_m2 x_r_p4) => (match (r_eqb0 x_r_k0 x_r_m2) with | true => x_r_p4 | false => (r_sfx x_r_r1 x_r_k0))))
def r_sdel (x_r_n0 : Nat) (x_r_sx : (List (Prod Nat r_path))) : (List (Prod Nat r_path)) :=
  (r_filter (fun x_r_e => (r_negb (r_eqb0 (r_fst x_r_e) x_r_n0))) x_r_sx)
def r_sput (x_r_n0 : Nat) (x_r_fs : r_path) (x_r_sx : (List (Prod Nat r_path))) : (List (Prod Nat r_path)) :=
  (List.cons (Prod.mk x_r_n0 x_r_fs) (r_sdel x_r_n0 x_r_sx))
def r_nlocks (x_r_e : r_senv) (x_r_ws : (List r_writer0)) : (List (Prod r_mode r_src)) :=
  (r_app (r_flat_map (fun x_r_b0 => (match (r_snd x_r_b0) with | r_sorigin.r_SScalar => List.nil | (r_sorigin.r_SLoan x_r_s0) => (List.cons (Prod.mk r_mode.r_Shared x_r_s0) List.nil))) x_r_e) (r_map (fun x_r_w => (Prod.mk r_mode.r_Exclusive (r_src.r_Loc (match x_r_w with | (r_writer0.r_Writer _ x_r_root1 _) => x_r_root1)))) x_r_ws))
def r_nl (x_r_nm : r_snm) : (List (Prod r_mode r_src)) :=
  (r_nlocks (r_sact x_r_nm) (r_sws x_r_nm))
def r_sbind (x_r_nm : r_snm) (x_r_n0 : Nat) (x_r_s0 : r_src) (x_r_fs : r_path) : r_snm :=
  (Prod.mk (Prod.mk (r_senv_bind x_r_n0 (r_sorigin.r_SLoan x_r_s0) (r_sact x_r_nm)) (r_sput x_r_n0 x_r_fs (r_ssx x_r_nm))) (r_sws x_r_nm))
def r_schange (x_r_nm : r_snm) (x_r_a0 : r_op0) : (Option r_snm) :=
  (match x_r_a0 with | (r_op0.r_AssignView x_r_dst x_r_src0) => (match (r_slookup x_r_src0 (r_sact x_r_nm)) with | (Option.some x_r_o) => (Option.some (Prod.mk (Prod.mk (r_senv_bind x_r_dst x_r_o (r_sact x_r_nm)) (r_sput x_r_dst (r_sfx (r_ssx x_r_nm) x_r_src0) (r_ssx x_r_nm))) (r_sws x_r_nm))) | Option.none => Option.none) | (r_op0.r_Last x_r_n0) => (Option.some (Prod.mk (Prod.mk (r_sforget x_r_n0 (r_sact x_r_nm)) (r_sdel x_r_n0 (r_ssx x_r_nm))) (r_sws x_r_nm))) | _ => Option.none)
def r_swriters (x_r_nm : r_snm) (x_r_ws : (List r_writer0)) : r_snm :=
  (Prod.mk (Prod.mk (r_sact x_r_nm) (r_ssx x_r_nm)) x_r_ws)
def r_snamed (x_r_nm : r_snm) (x_r_n0 : Nat) : (Option r_expr) :=
  (match (r_slookup x_r_n0 (r_sact x_r_nm)) with | (Option.some x_r_s0) => (match x_r_s0 with | r_sorigin.r_SScalar => Option.none | (r_sorigin.r_SLoan x_r_s1) => (match x_r_s1 with | (r_src.r_Loc x_r_q) => (Option.some (r_expr.r_CopyInt (r_access.r_Owner (Prod.mk (r_fst x_r_q) (r_app (r_snd x_r_q) (r_sfx (r_ssx x_r_nm) x_r_n0)))))) | (r_src.r_Par _ _) => Option.none)) | Option.none => Option.none)
def r_nclear (x_r_m2 : r_mode) (x_r_s0 : r_src) (x_r_n0 : (List (Prod r_mode r_src))) : Bool :=
  (r_forallb (r_compat_src (Prod.mk x_r_m2 x_r_s0)) x_r_n0)
def r_top_atom (x_r_d2 : r_definition0) (x_r_ls : (List r_level)) (x_r_n0 : (List (Prod r_mode r_src))) (x_r_g6 : r_facts) (x_r_e : r_expr) : (Option (Prod r_ty r_facts)) :=
  (match x_r_e with | (r_expr.r_Lit _) => (r_sym_atom3 x_r_d2 x_r_ls x_r_g6 x_r_e) | (r_expr.r_CopyInt x_r_acc) => (match (r_sauth x_r_d2 x_r_ls r_mode.r_Shared x_r_acc) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_s0 _) => (match (r_nclear r_mode.r_Shared x_r_s0 x_r_n0) with | true => (r_sym_atom3 x_r_d2 x_r_ls x_r_g6 x_r_e) | false => Option.none)) | Option.none => Option.none) | (r_expr.r_Move x_r_q) => (match (r_nclear r_mode.r_Exclusive (r_src.r_Loc x_r_q) x_r_n0) with | true => (r_sym_atom3 x_r_d2 x_r_ls x_r_g6 x_r_e) | false => Option.none) | (r_expr.r_ViewAsValue _) => Option.none)
def r_top_write (x_r_d2 : r_definition0) (x_r_ls : (List r_level)) (x_r_n0 : (List (Prod r_mode r_src))) (x_r_g6 : r_facts) (x_r_a0 : r_access) (x_r_t : r_ty) : (Option r_facts) :=
  (match (r_sauth x_r_d2 x_r_ls r_mode.r_Exclusive x_r_a0) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_s0 _) => (match (r_nclear r_mode.r_Exclusive x_r_s0 x_r_n0) with | true => (r_sym_write3 x_r_d2 x_r_ls x_r_g6 x_r_a0 x_r_t) | false => Option.none)) | Option.none => Option.none)
def r_place_readyb (x_r_g6 : r_facts) (x_r_q : r_place) : Bool :=
  (match (r_get x_r_g6 x_r_q) with | (Option.some x_r_x15) => (r_ready_treeb x_r_x15) | Option.none => false)
def r_jobs8 (x_r_d2 : r_definition0) (x_r_ls : (List r_level)) (x_r_free : Bool) (x_r_js : (List r_job0)) (x_r_nm : r_snm) (x_r_g6 : r_facts) (x_r_k0 : (r_snm → (r_facts → Bool))) : Bool :=
  (match x_r_js with | List.nil => (x_r_k0 x_r_nm x_r_g6) | (List.cons x_r_a0 x_r_rest) => (match x_r_a0 with | (r_job0.r_WatchMut x_r_n0 x_r_p3 x_r_fs) => (match x_r_free with | true => false | false => (match (r_extract x_r_n0 (r_sws x_r_nm)) with | (Option.some _) => false | Option.none => (match (r_sauth x_r_d2 x_r_ls r_mode.r_Exclusive (r_access.r_Owner x_r_p3)) with | (Option.some _) => (match (match (match (r_nclear r_mode.r_Exclusive (r_src.r_Loc x_r_p3) (r_nl x_r_nm)) with | true => (r_place_readyb x_r_g6 x_r_p3) | false => false) with | true => (r_place_readyb x_r_g6 (Prod.mk (r_fst x_r_p3) (r_app (r_snd x_r_p3) x_r_fs))) | false => false) with | true => (r_jobs8 x_r_d2 x_r_ls x_r_free x_r_rest (r_swriters x_r_nm (List.cons (r_writer0.r_Writer x_r_n0 x_r_p3 x_r_fs) (r_sws x_r_nm))) x_r_g6 x_r_k0) | false => false) | Option.none => false))) | (r_job0.r_SetMut x_r_n0 x_r_v2) => (match x_r_free with | true => false | false => (match (r_extract x_r_n0 (r_sws x_r_nm)) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_w x_r_others) => (match (r_top_write x_r_d2 x_r_ls (r_nlocks (r_sact x_r_nm) x_r_others) x_r_g6 (r_access.r_Owner (r_subplace (match x_r_w with | (r_writer0.r_Writer _ x_r_root1 _) => x_r_root1) (match x_r_w with | (r_writer0.r_Writer _ _ x_r_fields) => x_r_fields))) (r_shape x_r_v2)) with | (Option.some x_r_g') => (r_jobs8 x_r_d2 x_r_ls x_r_free x_r_rest x_r_nm x_r_g' x_r_k0) | Option.none => false)) | Option.none => false)) | (r_job0.r_LastMut x_r_n0) => (match (r_extract x_r_n0 (r_sws x_r_nm)) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk _ x_r_others) => (r_jobs8 x_r_d2 x_r_ls x_r_free x_r_rest (r_swriters x_r_nm x_r_others) x_r_g6 x_r_k0)) | Option.none => false) | (r_job0.r_Watch x_r_n0 x_r_p3 x_r_fs) => (match x_r_free with | true => false | false => (match (r_sauth x_r_d2 x_r_ls r_mode.r_Shared (r_access.r_Owner x_r_p3)) with | (Option.some _) => (match (match (match (r_nclear r_mode.r_Shared (r_src.r_Loc x_r_p3) (r_nl x_r_nm)) with | true => (r_place_readyb x_r_g6 x_r_p3) | false => false) with | true => (r_place_readyb x_r_g6 (Prod.mk (r_fst x_r_p3) (r_app (r_snd x_r_p3) x_r_fs))) | false => false) with | true => (r_jobs8 x_r_d2 x_r_ls x_r_free x_r_rest (r_sbind x_r_nm x_r_n0 (r_src.r_Loc x_r_p3) x_r_fs) x_r_g6 x_r_k0) | false => false) | Option.none => false)) | (r_job0.r_WatchAt x_r_n0 x_r_a1 x_r_fs) => (match x_r_free with | true => false | false => (match (r_sauth x_r_d2 x_r_ls r_mode.r_Shared x_r_a1) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_s0 _) => (match (match (match (r_nclear r_mode.r_Shared x_r_s0 (r_nl x_r_nm)) with | true => (r_src_ready x_r_d2 x_r_g6 x_r_s0) | false => false) with | true => (r_src_ready x_r_d2 x_r_g6 (r_sext x_r_s0 x_r_fs)) | false => false) with | true => (r_jobs8 x_r_d2 x_r_ls x_r_free x_r_rest (r_sbind x_r_nm x_r_n0 x_r_s0 x_r_fs) x_r_g6 x_r_k0) | false => false)) | Option.none => false)) | (r_job0.r_TouchAt x_r_n0) => (match x_r_free with | true => false | false => (match (r_slookup x_r_n0 (r_sact x_r_nm)) with | (Option.some x_r_s0) => (match x_r_s0 with | r_sorigin.r_SScalar => false | (r_sorigin.r_SLoan x_r_s1) => (match (r_src_ready x_r_d2 x_r_g6 (r_sext x_r_s1 (r_sfx (r_ssx x_r_nm) x_r_n0))) with | true => (r_jobs8 x_r_d2 x_r_ls x_r_free x_r_rest x_r_nm x_r_g6 x_r_k0) | false => false)) | Option.none => false)) | (r_job0.r_Alias x_r_dst x_r_src0) => (match (r_schange x_r_nm (r_op0.r_AssignView x_r_dst x_r_src0)) with | (Option.some x_r_nm') => (r_jobs8 x_r_d2 x_r_ls x_r_free x_r_rest x_r_nm' x_r_g6 x_r_k0) | Option.none => false) | (r_job0.r_Last0 x_r_n0) => (match (r_schange x_r_nm (r_op0.r_Last x_r_n0)) with | (Option.some x_r_nm') => (r_jobs8 x_r_d2 x_r_ls x_r_free x_r_rest x_r_nm' x_r_g6 x_r_k0) | Option.none => false) | (r_job0.r_Touch x_r_n0) => (match x_r_free with | true => false | false => (match (r_snamed x_r_nm x_r_n0) with | (Option.some x_r_e) => (match (r_top_atom x_r_d2 x_r_ls (r_nl x_r_nm) x_r_g6 x_r_e) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk _ x_r_g') => (r_jobs8 x_r_d2 x_r_ls x_r_free x_r_rest x_r_nm x_r_g' x_r_k0)) | Option.none => false) | Option.none => false)) | (r_job0.r_Inspect0 x_r_e) => (match x_r_free with | true => false | false => (match (r_top_atom x_r_d2 x_r_ls (r_nl x_r_nm) x_r_g6 x_r_e) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk _ x_r_g') => (r_jobs8 x_r_d2 x_r_ls x_r_free x_r_rest x_r_nm x_r_g' x_r_k0)) | Option.none => false)) | (r_job0.r_Assign2 x_r_x15 x_r_e) => (match x_r_free with | true => false | false => (match (r_top_atom x_r_d2 x_r_ls (r_nl x_r_nm) x_r_g6 x_r_e) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_t x_r_g7) => (match (r_top_write x_r_d2 x_r_ls (r_nl x_r_nm) x_r_g7 x_r_x15 x_r_t) with | (Option.some x_r_g8) => (r_jobs8 x_r_d2 x_r_ls x_r_free x_r_rest x_r_nm x_r_g8 x_r_k0) | Option.none => false)) | Option.none => false)) | (r_job0.r_RetireLocal x_r_slot0) => (match x_r_free with | true => false | false => (match (r_sauth x_r_d2 x_r_ls r_mode.r_Exclusive (r_access.r_Owner (Prod.mk x_r_slot0 List.nil))) with | (Option.some _) => (match (r_clear_facts x_r_g6 (Prod.mk x_r_slot0 List.nil)) with | (Option.some x_r_g') => (match (r_nclear r_mode.r_Exclusive (r_src.r_Loc (Prod.mk x_r_slot0 List.nil)) (r_nl x_r_nm)) with | true => (r_jobs8 x_r_d2 x_r_ls x_r_free x_r_rest x_r_nm x_r_g' x_r_k0) | false => false) | Option.none => false) | Option.none => false)) | r_job0.r_Raise0 => true | (r_job0.r_Assert1 x_r_b0) => (match x_r_b0 with | true => (r_jobs8 x_r_d2 x_r_ls x_r_free x_r_rest x_r_nm x_r_g6 x_r_k0) | false => true) | (r_job0.r_Hook0 _) => (r_jobs8 x_r_d2 x_r_ls x_r_free x_r_rest x_r_nm x_r_g6 x_r_k0)))
def r_origin_eqb (x_r_a0 : r_sorigin) (x_r_b0 : r_sorigin) : Bool :=
  (match x_r_a0 with | r_sorigin.r_SScalar => (match x_r_b0 with | r_sorigin.r_SScalar => true | (r_sorigin.r_SLoan _) => false) | (r_sorigin.r_SLoan x_r_s0) => (match x_r_b0 with | r_sorigin.r_SScalar => false | (r_sorigin.r_SLoan x_r_s') => (r_src_eqb x_r_s0 x_r_s')))
def r_pair_eqb {A1 : Type} {A2 : Type} (x_r_ea : (A1 → (A1 → Bool))) (x_r_eb : (A2 → (A2 → Bool))) (x_r_x15 : (Prod A1 A2)) (x_r_y8 : (Prod A1 A2)) : Bool :=
  (match (x_r_ea (r_fst x_r_x15) (r_fst x_r_y8)) with | true => (x_r_eb (r_snd x_r_x15) (r_snd x_r_y8)) | false => false)
def r_writer_eqb (x_r_a0 : r_writer0) (x_r_b0 : r_writer0) : Bool :=
  (match (match (match (r_eqb0 (match x_r_a0 with | (r_writer0.r_Writer x_r_key _ _) => x_r_key) (match x_r_b0 with | (r_writer0.r_Writer x_r_key _ _) => x_r_key)) with | true => (r_eqb0 (r_fst (match x_r_a0 with | (r_writer0.r_Writer _ x_r_root1 _) => x_r_root1)) (r_fst (match x_r_b0 with | (r_writer0.r_Writer _ x_r_root1 _) => x_r_root1))) | false => false) with | true => (r_path_eqb (r_snd (match x_r_a0 with | (r_writer0.r_Writer _ x_r_root1 _) => x_r_root1)) (r_snd (match x_r_b0 with | (r_writer0.r_Writer _ x_r_root1 _) => x_r_root1))) | false => false) with | true => (r_path_eqb (match x_r_a0 with | (r_writer0.r_Writer _ _ x_r_fields) => x_r_fields) (match x_r_b0 with | (r_writer0.r_Writer _ _ x_r_fields) => x_r_fields)) | false => false)
def r_snm_eqb (x_r_a0 : r_snm) (x_r_b0 : r_snm) : Bool :=
  (match (match (r_list_eqb (r_pair_eqb r_eqb0 r_origin_eqb) (r_sact x_r_a0) (r_sact x_r_b0)) with | true => (r_list_eqb (r_pair_eqb r_eqb0 r_path_eqb) (r_ssx x_r_a0) (r_ssx x_r_b0)) | false => false) with | true => (r_list_eqb r_writer_eqb (r_sws x_r_a0) (r_sws x_r_b0)) | false => false)
abbrev r_row8  := (Prod (Prod (Prod Nat r_facts) (List r_lj)) r_snm)
def r_present8 (x_r_rows3 : (List r_row8)) (x_r_q : Nat) (x_r_g6 : r_facts) (x_r_ls : (List r_lj)) (x_r_nm : r_snm) : Bool :=
  (r_existsb (fun x_r_r1 => (match (match (match (r_eqb0 (r_fst (r_fst (r_fst x_r_r1))) x_r_q) with | true => (r_facts_eqb (r_snd (r_fst (r_fst x_r_r1))) x_r_g6) | false => false) with | true => (r_list_eqb r_lj_eqb (r_snd (r_fst x_r_r1)) x_r_ls) | false => false) with | true => (r_snm_eqb (r_snd x_r_r1) x_r_nm) | false => false)) x_r_rows3)
def r_eval8 (x_r_g6 : r_program2) (x_r_d2 : r_definition0) (x_r_ls : (List r_level)) (x_r_n0 : (List (Prod r_mode r_src))) (x_r_ss : (List (List (Prod r_mode r_src)))) (x_r_g7 : r_facts) (x_r_e : r_expression0) (x_r_k0 : (r_ty → (r_facts → Bool))) : Bool :=
  (match x_r_ss with | List.nil => (match x_r_e with | (r_expression0.r_Atom0 x_r_a0) => (match (r_top_atom x_r_d2 x_r_ls x_r_n0 x_r_g7 x_r_a0) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_t x_r_g') => (x_r_k0 x_r_t x_r_g')) | Option.none => false) | (r_expression0.r_Call0 _ _) => (r_eval5 x_r_g6 x_r_d2 x_r_ls (r_app x_r_ss (List.cons x_r_n0 List.nil)) x_r_g7 x_r_e x_r_k0)) | (List.cons _ _) => (r_eval5 x_r_g6 x_r_d2 x_r_ls (r_app x_r_ss (List.cons x_r_n0 List.nil)) x_r_g7 x_r_e x_r_k0))
def r_unw8 (x_r_g6 : r_program2) (x_r_d2 : r_definition0) (x_r_rows3 : (List r_row8)) (x_r_give : (r_ty → (r_facts → Bool))) (x_r_ls : (List r_lj)) (x_r_nm : r_snm) (x_r_g7 : r_facts) (x_r_w : r_swhy) : Bool :=
  (match x_r_ls with | List.nil => (match x_r_w with | (r_swhy.r_WReturn x_r_t) => (x_r_give x_r_t x_r_g7) | (r_swhy.r_WView x_r_n0 x_r_fs) => (r_view_ok x_r_d2 x_r_n0 x_r_fs) | _ => false) | (List.cons x_r_l0 x_r_r1) => (match x_r_l0 with | (Prod.mk x_r_l x_r_js) => (r_jobs8 x_r_d2 (r_map r_fst x_r_ls) (r_is_view x_r_w) x_r_js x_r_nm x_r_g7 (fun x_r_nm' x_r_g' => (match x_r_w with | (r_swhy.r_WFall x_r_q) => (r_present8 x_r_rows3 x_r_q x_r_g' x_r_r1 x_r_nm') | r_swhy.r_WAgain => (match (r_bnd x_r_l) with | r_boundary.r_Block => (r_unw8 x_r_g6 x_r_d2 x_r_rows3 x_r_give x_r_r1 x_r_nm' x_r_g' x_r_w) | (r_boundary.r_Iter x_r_h _) => (r_present8 x_r_rows3 x_r_h x_r_g' x_r_r1 x_r_nm')) | (r_swhy.r_WBreak x_r_t) => (match (r_bnd x_r_l) with | r_boundary.r_Block => (r_unw8 x_r_g6 x_r_d2 x_r_rows3 x_r_give x_r_r1 x_r_nm' x_r_g' x_r_w) | (r_boundary.r_Iter _ x_r_dest) => (match (match x_r_g6 with | (r_program2.r_Program2 _ _ x_r_receive) => (x_r_receive x_r_dest)) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_a0 x_r_q) => (match (r_top_write x_r_d2 (r_map r_fst x_r_r1) (r_nl x_r_nm') x_r_g' x_r_a0 x_r_t) with | (Option.some x_r_g'') => (r_present8 x_r_rows3 x_r_q x_r_g'' x_r_r1 x_r_nm') | Option.none => false)) | Option.none => false)) | _ => (r_unw8 x_r_g6 x_r_d2 x_r_rows3 x_r_give x_r_r1 x_r_nm' x_r_g' x_r_w))))))
def r_sink8 (x_r_g6 : r_program2) (x_r_d2 : r_definition0) (x_r_rows3 : (List r_row8)) (x_r_give : (r_ty → (r_facts → Bool))) (x_r_ls : (List r_lj)) (x_r_nm : r_snm) (x_r_k0 : r_sink) (x_r_t : r_ty) (x_r_g7 : r_facts) : Bool :=
  (match x_r_k0 with | (r_sink.r_Ignore x_r_q) => (r_present8 x_r_rows3 x_r_q x_r_g7 x_r_ls x_r_nm) | (r_sink.r_Store0 x_r_a0 x_r_q) => (match (r_top_write x_r_d2 (r_map r_fst x_r_ls) (r_nl x_r_nm) x_r_g7 x_r_a0 x_r_t) with | (Option.some x_r_g') => (r_present8 x_r_rows3 x_r_q x_r_g' x_r_ls x_r_nm) | Option.none => false) | (r_sink.r_Test x_r_y8 x_r_n0) => (match (match (r_shape_eqb x_r_t r_int_ty) with | true => (r_present8 x_r_rows3 x_r_y8 x_r_g7 x_r_ls x_r_nm) | false => false) with | true => (r_present8 x_r_rows3 x_r_n0 x_r_g7 x_r_ls x_r_nm) | false => false) | r_sink.r_Give0 => (r_unw8 x_r_g6 x_r_d2 x_r_rows3 x_r_give x_r_ls x_r_nm x_r_g7 (r_swhy.r_WReturn x_r_t)) | r_sink.r_Leave => (r_unw8 x_r_g6 x_r_d2 x_r_rows3 x_r_give x_r_ls x_r_nm x_r_g7 (r_swhy.r_WBreak x_r_t)) | _ => false)
def r_sel_check (x_r_d2 : r_definition0) (x_r_rows3 : (List r_row8)) (x_r_ls : (List r_lj)) (x_r_nm : r_snm) (x_r_g6 : r_facts) (x_r_mutb : Bool) (x_r_n0 : Nat) (x_r_p3 : r_place) (x_r_q : Nat) (x_r_zN : r_n) (x_r_t : r_ty) : Bool :=
  (match (r_ltb0 x_r_zN (r_of_nat (r_length (r_elements x_r_t)))) with | true => (match (r_nth_error (r_elements x_r_t) (r_to_nat0 x_r_zN)) with | (Option.some x_r_fs) => (r_jobs8 x_r_d2 (r_map r_fst x_r_ls) false (List.cons (match x_r_mutb with | true => (r_job0.r_WatchMut x_r_n0 x_r_p3 x_r_fs) | false => (r_job0.r_Watch x_r_n0 x_r_p3 x_r_fs)) List.nil) x_r_nm x_r_g6 (fun x_r_nm' x_r_g' => (r_present8 x_r_rows3 x_r_q x_r_g' x_r_ls x_r_nm'))) | Option.none => false) | false => true)
def r_idx_check (x_r_d2 : r_definition0) (x_r_rows3 : (List r_row8)) (x_r_ls : (List r_lj)) (x_r_nm : r_snm) (x_r_g6 : (List (r_tree r_bit))) (x_r_mutb : Bool) (x_r_n0 : Nat) (x_r_p3 : r_place) (x_r_q : Nat) (x_r_z4 : r_z) : Bool :=
  (let x_r_m2 := (match x_r_mutb with | true => r_mode.r_Exclusive | false => r_mode.r_Shared); (match (r_leb0 r_z.r_Z0 x_r_z4) with | true => (match (r_sauth x_r_d2 (r_map r_fst x_r_ls) x_r_m2 (r_access.r_Owner x_r_p3)) with | (Option.some _) => (match (r_nclear x_r_m2 (r_src.r_Loc x_r_p3) (r_nl x_r_nm)) with | true => (match (r_get x_r_g6 x_r_p3) with | (Option.some x_r_x15) => (r_sel_check x_r_d2 x_r_rows3 x_r_ls x_r_nm x_r_g6 x_r_mutb x_r_n0 x_r_p3 x_r_q (r_to_N x_r_z4) (r_shape x_r_x15)) | Option.none => false) | false => false) | Option.none => false) | false => false))
def r_view_cont8 (x_r_rows3 : (List r_row8)) (x_r_ls : (List r_lj)) (x_r_nm : r_snm) (x_r_d2 : r_definition0) (x_r_gsym : (List (Option r_plan0))) (x_r_g6 : r_facts) (x_r_q : Nat) : Bool :=
  (match (match x_r_d2 with | (r_definition0.r_Def0 _ x_r_returns _ _ _) => x_r_returns) with | (r_result.r_View x_r_m2 x_r_t x_r_o) => (let x_r_ns := (r_origin_indices (match x_r_d2 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) x_r_o); (match (r_vfp x_r_gsym x_r_m2 x_r_ns) with | (Option.some x_r_fp) => (r_forallb (fun x_r_n0 => (match (r_nth_error (match x_r_d2 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) x_r_n0) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk _ x_r_input1) => (match (r_nth_error x_r_gsym x_r_n0) with | (Option.some x_r_o0) => (match x_r_o0 with | (Option.some x_r_p4) => (match x_r_p4 with | (Prod.mk x_r_p5 x_r_chn) => (match x_r_p5 with | (Prod.mk _ x_r_sn) => (r_forallb (fun x_r_fs => (match (r_negb (r_selectorb (match x_r_d2 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) x_r_m2 x_r_t x_r_o x_r_n0 x_r_fs)) with | true => true | false => (r_present8 x_r_rows3 x_r_q x_r_g6 (List.cons (Prod.mk (r_level.r_LChild x_r_m2 (r_sext x_r_sn x_r_fs) x_r_chn x_r_fp) List.nil) x_r_ls) x_r_nm))) (r_paths_of x_r_input1)))) | Option.none => false) | Option.none => false)) | Option.none => false)) x_r_ns) | Option.none => false)) | _ => false)
def r_finV8 (x_r_d2 : r_definition0) (x_r_rows3 : (List r_row8)) (x_r_ls : (List (Prod r_level (List r_job0)))) (x_r_nm : r_snm) (x_r_d3 : r_definition0) (x_r_gsym : (List (Option r_plan0))) (x_r_q : Nat) (x_r_g' : r_facts) : Bool :=
  (match (r_ready5 x_r_d2 (r_map r_fst x_r_ls) (List.cons (r_nl x_r_nm) List.nil) x_r_d3 x_r_gsym x_r_g') with | true => (r_view_cont8 x_r_rows3 x_r_ls x_r_nm x_r_d3 x_r_gsym x_r_g' x_r_q) | false => false)
def r_view_call8 (x_r_g6 : r_program2) (x_r_d2 : r_definition0) (x_r_rows3 : (List r_row8)) (x_r_ls : (List r_lj)) (x_r_nm : r_snm) (x_r_g7 : r_facts) (x_r_fn : Nat) (x_r_args3 : (List r_argument0)) (x_r_q : Nat) : Bool :=
  (match (r_nth_error (match x_r_g6 with | (r_program2.r_Program2 x_r_functions _ _) => x_r_functions) x_r_fn) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_d3 _) => (match (match x_r_d3 with | (r_definition0.r_Def0 _ x_r_returns _ _ _) => x_r_returns) with | (r_result.r_View _ _ _) => (match (r_valid_originb (match x_r_d3 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) (match x_r_d3 with | (r_definition0.r_Def0 _ x_r_returns _ _ _) => x_r_returns)) with | true => (match (r_sym_reserve3 x_r_d2 (r_map r_fst x_r_ls) true List.nil (match x_r_d3 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) (r_map r_plain1 x_r_args3)) with | (Option.some x_r_p4) => (match x_r_p4 with | (Prod.mk x_r_l x_r_gsym) => (match (r_ready5 x_r_d2 (r_map r_fst x_r_ls) (List.cons (r_nl x_r_nm) List.nil) x_r_d3 x_r_gsym x_r_g7) with | true => (r_args5 (fun x_r_g' x_r_e' x_r_k' => (r_eval5 x_r_g6 x_r_d2 (r_map r_fst x_r_ls) (List.cons x_r_l (List.cons (r_nl x_r_nm) List.nil)) x_r_g' x_r_e' x_r_k')) x_r_d2 (r_map r_fst x_r_ls) (List.cons x_r_l (List.cons (r_nl x_r_nm) List.nil)) (match x_r_d3 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) x_r_args3 x_r_g7 (r_finV8 x_r_d2 x_r_rows3 x_r_ls x_r_nm x_r_d3 x_r_gsym x_r_q)) | false => false)) | Option.none => false) | false => false) | _ => false)) | Option.none => false)
def r_node8_ok (x_r_g6 : r_program2) (x_r_d2 : r_definition0) (x_r_rows3 : (List r_row8)) (x_r_give : (r_ty → (r_facts → Bool))) (x_r_r1 : r_row8) : Bool :=
  (match x_r_r1 with | (Prod.mk x_r_p3 x_r_nm) => (match x_r_p3 with | (Prod.mk x_r_p4 x_r_ls) => (match x_r_p4 with | (Prod.mk x_r_pc x_r_g7) => (let x_r_n0 := (r_nl x_r_nm); (match (r_wflb x_r_d2 (r_map r_fst x_r_ls)) with | true => (match (match x_r_g6 with | (r_program2.r_Program2 _ x_r_code0 _) => (x_r_code0 x_r_pc)) with | (Option.some x_r_n1) => (match x_r_n1 with | (r_node0.r_ReadMut x_r_n2 x_r_k0) => (match (r_extract x_r_n2 (r_sws x_r_nm)) with | (Option.some x_r_p5) => (match x_r_p5 with | (Prod.mk x_r_w x_r_others) => (match (r_public_sink x_r_k0) with | true => (match (r_top_atom x_r_d2 (r_map r_fst x_r_ls) (r_nlocks (r_sact x_r_nm) x_r_others) x_r_g7 (r_expr.r_CopyInt (r_access.r_Owner (r_subplace (match x_r_w with | (r_writer0.r_Writer _ x_r_root1 _) => x_r_root1) (match x_r_w with | (r_writer0.r_Writer _ _ x_r_fields) => x_r_fields))))) with | (Option.some x_r_p6) => (match x_r_p6 with | (Prod.mk x_r_t x_r_g') => (r_sink8 x_r_g6 x_r_d2 x_r_rows3 x_r_give x_r_ls x_r_nm x_r_k0 x_r_t x_r_g')) | Option.none => false) | false => false)) | Option.none => false) | (r_node0.r_ReadNamed x_r_n2 x_r_k0) => (match (r_snamed x_r_nm x_r_n2) with | (Option.some x_r_e) => (match (r_public_sink x_r_k0) with | true => (r_eval8 x_r_g6 x_r_d2 (r_map r_fst x_r_ls) x_r_n0 List.nil x_r_g7 (r_expression0.r_Atom0 x_r_e) (fun x_r_t x_r_g' => (r_sink8 x_r_g6 x_r_d2 x_r_rows3 x_r_give x_r_ls x_r_nm x_r_k0 x_r_t x_r_g'))) | false => false) | Option.none => false) | (r_node0.r_Eval2 x_r_e x_r_k0) => (match x_r_k0 with | (r_sink.r_IndexMut x_r_n2 x_r_p5 x_r_q) => (match x_r_e with | (r_expression0.r_Atom0 x_r_e0) => (match x_r_e0 with | (r_expr.r_Lit x_r_v2) => (match x_r_v2 with | (r_tree.r_Int x_r_z4) => (r_idx_check x_r_d2 x_r_rows3 x_r_ls x_r_nm x_r_g7 true x_r_n2 x_r_p5 x_r_q x_r_z4) | _ => false) | _ => false) | (r_expression0.r_Call0 _ _) => false) | (r_sink.r_IndexInto x_r_n2 x_r_p5 x_r_q) => (match x_r_e with | (r_expression0.r_Atom0 x_r_e0) => (match x_r_e0 with | (r_expr.r_Lit x_r_v2) => (match x_r_v2 with | (r_tree.r_Int x_r_z4) => (r_idx_check x_r_d2 x_r_rows3 x_r_ls x_r_nm x_r_g7 false x_r_n2 x_r_p5 x_r_q x_r_z4) | _ => false) | _ => false) | (r_expression0.r_Call0 _ _) => false) | (r_sink.r_BindView x_r_q) => (match x_r_e with | (r_expression0.r_Atom0 _) => false | (r_expression0.r_Call0 x_r_fn x_r_args3) => (r_view_call8 x_r_g6 x_r_d2 x_r_rows3 x_r_ls x_r_nm x_r_g7 x_r_fn x_r_args3 x_r_q)) | _ => (match (r_public_sink x_r_k0) with | true => (r_eval8 x_r_g6 x_r_d2 (r_map r_fst x_r_ls) x_r_n0 List.nil x_r_g7 x_r_e (fun x_r_t x_r_g' => (r_sink8 x_r_g6 x_r_d2 x_r_rows3 x_r_give x_r_ls x_r_nm x_r_k0 x_r_t x_r_g'))) | false => false)) | (r_node0.r_Open x_r_b0 x_r_q) => (r_present8 x_r_rows3 x_r_q x_r_g7 (List.cons (Prod.mk (r_level.r_LOpen x_r_b0) List.nil) x_r_ls) x_r_nm) | (r_node0.r_Borrow2 x_r_m2 x_r_a0 x_r_q) => (match (r_sauth x_r_d2 (r_map r_fst x_r_ls) x_r_m2 x_r_a0) with | (Option.some x_r_p5) => (match x_r_p5 with | (Prod.mk x_r_s0 x_r_ch) => (match (match (r_nclear x_r_m2 x_r_s0 x_r_n0) with | true => (r_src_ready x_r_d2 x_r_g7 x_r_s0) | false => false) with | true => (r_present8 x_r_rows3 x_r_q x_r_g7 (List.cons (Prod.mk (r_level.r_LChild x_r_m2 x_r_s0 x_r_ch (List.cons (Prod.mk x_r_m2 x_r_s0) List.nil)) List.nil) x_r_ls) x_r_nm) | false => false)) | Option.none => false) | (r_node0.r_EndChild x_r_q) => (match x_r_ls with | List.nil => false | (List.cons x_r_l x_r_r2) => (match x_r_l with | (Prod.mk x_r_l0 x_r_l1) => (match x_r_l0 with | (r_level.r_LChild _ _ _ _) => (match x_r_l1 with | List.nil => (r_present8 x_r_rows3 x_r_q x_r_g7 (List.cons (Prod.mk r_level.r_LHidden List.nil) x_r_r2) x_r_nm) | (List.cons _ _) => false) | _ => false))) | (r_node0.r_Declare x_r_slot0 x_r_q) => (match x_r_ls with | List.nil => false | (List.cons x_r_l0 x_r_r2) => (match x_r_l0 with | (Prod.mk x_r_l x_r_js) => (r_present8 x_r_rows3 x_r_q x_r_g7 (List.cons (Prod.mk x_r_l (r_declare x_r_slot0 x_r_js)) x_r_r2) x_r_nm))) | (r_node0.r_Defer0 x_r_body6 x_r_q) => (match (r_forallb r_ordinary x_r_body6) with | true => (match x_r_ls with | List.nil => false | (List.cons x_r_l0 x_r_r2) => (match x_r_l0 with | (Prod.mk x_r_l x_r_js) => (r_present8 x_r_rows3 x_r_q x_r_g7 (List.cons (Prod.mk x_r_l (r_app x_r_body6 x_r_js)) x_r_r2) x_r_nm))) | false => false) | (r_node0.r_Perform0 x_r_a0 x_r_q) => (match (r_ordinary x_r_a0) with | true => (r_jobs8 x_r_d2 (r_map r_fst x_r_ls) false (List.cons x_r_a0 List.nil) x_r_nm x_r_g7 (fun x_r_nm' x_r_g' => (r_present8 x_r_rows3 x_r_q x_r_g' x_r_ls x_r_nm'))) | false => false) | (r_node0.r_FallTo0 x_r_q) => (r_unw8 x_r_g6 x_r_d2 x_r_rows3 x_r_give x_r_ls x_r_nm x_r_g7 (r_swhy.r_WFall x_r_q)) | r_node0.r_Continue0 => (r_unw8 x_r_g6 x_r_d2 x_r_rows3 x_r_give x_r_ls x_r_nm x_r_g7 r_swhy.r_WAgain) | (r_node0.r_ReturnView1 x_r_n2 x_r_fs) => (match (r_view_ok x_r_d2 x_r_n2 x_r_fs) with | true => (r_unw8 x_r_g6 x_r_d2 x_r_rows3 x_r_give x_r_ls x_r_nm x_r_g7 (r_swhy.r_WView x_r_n2 x_r_fs)) | false => false) | _ => false) | Option.none => false) | false => false)))))
def r_validate8_fn (x_r_g6 : r_program2) (x_r_d2 : r_definition0) (x_r_entry : Nat) (x_r_rows3 : (List r_row8)) : Bool :=
  (match (r_present8 x_r_rows3 x_r_entry (r_entry_facts x_r_d2) List.nil r_no_names) with | true => (r_forallb (r_node8_ok x_r_g6 x_r_d2 x_r_rows3 (r_give3_fn x_r_d2)) x_r_rows3) | false => false)
def r_validate8 (x_r_g6 : r_program2) (x_r_evidence10 : (List (List r_row8))) (x_r_pc : Nat) (x_r_f10 : r_facts) (x_r_main_rows10 : (List r_row8)) (x_r_t0 : r_ty) (x_r_g7 : r_facts) : Bool :=
  (match (match (match (r_eqb0 (r_length x_r_evidence10) (r_length (match x_r_g6 with | (r_program2.r_Program2 x_r_functions _ _) => x_r_functions))) with | true => (r_forallb (fun x_r_x15 => (match x_r_x15 with | (Prod.mk x_r_y8 x_r_rows3) => (match x_r_y8 with | (Prod.mk x_r_d2 x_r_entry) => (r_validate8_fn x_r_g6 x_r_d2 x_r_entry x_r_rows3)))) (r_combine (match x_r_g6 with | (r_program2.r_Program2 x_r_functions _ _) => x_r_functions) x_r_evidence10)) | false => false) with | true => (r_present8 x_r_main_rows10 x_r_pc x_r_f10 List.nil r_no_names) | false => false) with | true => (r_forallb (r_node8_ok x_r_g6 (r_main_d x_r_t0) x_r_main_rows10 (r_give3_main x_r_t0 x_r_g7)) x_r_main_rows10) | false => false)
def r_x9 : r_place :=
  (Prod.mk 0 List.nil)
def r_fld (x_r_f10 : r_field) : r_place :=
  (Prod.mk 0 (List.cons x_r_f10 List.nil))
def r_pair2 : (r_tree r_erased) :=
  (r_tree.r_Record r_int_ty r_int_ty)
def r_f1 : r_facts :=
  (List.cons (r_mark true r_pair2) List.nil)
def r_store0 : r_store :=
  (List.cons (r_occupied (r_tree.r_Record (r_int_val (r_z.r_Zpos (r_positive.r_XI r_positive.r_XH))) (r_int_val (r_z.r_Zpos (r_positive.r_XO (r_positive.r_XO r_positive.r_XH)))))) List.nil)
def r_lit0 (x_r_z4 : r_z) : r_expression0 :=
  (r_expression0.r_Atom0 (r_expr.r_Lit (r_int_val x_r_z4)))
def r_graph9 (x_r_nodes1 : (List r_node0)) : r_program2 :=
  (r_program2.r_Program2 List.nil (r_nth_error x_r_nodes1) (fun _ => Option.none))
def r_named0 : r_snm :=
  (r_sbind r_no_names 0 (r_src.r_Loc r_x9) (List.cons r_field.r_Snd List.nil))
def r_shared (x_r_late2 : Bool) : r_program2 :=
  (r_graph9 (List.cons (r_node0.r_Eval2 (r_lit0 (r_z.r_Zpos r_positive.r_XH)) (r_sink.r_IndexInto 0 r_x9 1)) (List.cons (r_node0.r_Perform0 (r_job0.r_Touch 0) 2) (List.cons (match x_r_late2 with | true => (r_node0.r_Perform0 (r_job0.r_Assign2 (r_access.r_Owner (r_fld r_field.r_Fst)) (r_expr.r_Lit (r_int_val (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XO (r_positive.r_XO r_positive.r_XH))))))) 3) | false => (r_node0.r_Perform0 (r_job0.r_Last0 0) 3)) (List.cons (match x_r_late2 with | true => (r_node0.r_Perform0 (r_job0.r_Last0 0) 4) | false => (r_node0.r_Perform0 (r_job0.r_Assign2 (r_access.r_Owner (r_fld r_field.r_Fst)) (r_expr.r_Lit (r_int_val (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XO (r_positive.r_XO r_positive.r_XH))))))) 4)) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt (r_access.r_Owner (r_fld r_field.r_Snd)))) r_sink.r_Give0) List.nil))))))
def r_shared_rows : (List r_row8) :=
  (List.cons (Prod.mk (Prod.mk (Prod.mk 0 r_f1) List.nil) r_no_names) (List.cons (Prod.mk (Prod.mk (Prod.mk 1 r_f1) List.nil) r_named0) (List.cons (Prod.mk (Prod.mk (Prod.mk 2 r_f1) List.nil) r_named0) (List.cons (Prod.mk (Prod.mk (Prod.mk 3 r_f1) List.nil) r_no_names) (List.cons (Prod.mk (Prod.mk (Prod.mk 4 r_f1) List.nil) r_no_names) List.nil)))))
def r_shared_at (x_r_write0 : Bool) : r_program2 :=
  (r_graph9 (List.cons (r_node0.r_Eval2 (r_lit0 (r_z.r_Zpos r_positive.r_XH)) (r_sink.r_IndexInto 0 r_x9 1)) (List.cons (match x_r_write0 with | true => (r_node0.r_Perform0 (r_job0.r_Assign2 (r_access.r_Owner (r_fld r_field.r_Fst)) (r_expr.r_Lit (r_int_val (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XO (r_positive.r_XO r_positive.r_XH))))))) 2) | false => (r_node0.r_Perform0 (r_job0.r_Touch 0) 2)) (List.cons (r_node0.r_Perform0 (r_job0.r_Last0 0) 3) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt (r_access.r_Owner (r_fld r_field.r_Snd)))) r_sink.r_Give0) List.nil)))))
def r_shared_at_rows : (List r_row8) :=
  (List.cons (Prod.mk (Prod.mk (Prod.mk 0 r_f1) List.nil) r_no_names) (List.cons (Prod.mk (Prod.mk (Prod.mk 1 r_f1) List.nil) r_named0) (List.cons (Prod.mk (Prod.mk (Prod.mk 2 r_f1) List.nil) r_named0) (List.cons (Prod.mk (Prod.mk (Prod.mk 3 r_f1) List.nil) r_no_names) List.nil))))
def r_writer1 : r_snm :=
  (r_swriters r_no_names (List.cons (r_writer0.r_Writer 0 r_x9 (List.cons r_field.r_Fst List.nil)) List.nil))
def r_private (x_r_direct0 : Bool) : r_program2 :=
  (r_graph9 (List.cons (r_node0.r_Eval2 (r_lit0 r_z.r_Z0) (r_sink.r_IndexMut 0 r_x9 1)) (List.cons (r_node0.r_Perform0 (r_job0.r_SetMut 0 (r_int_val (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XO r_positive.r_XH))))) 2) (List.cons (match x_r_direct0 with | true => (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt (r_access.r_Owner (r_fld r_field.r_Snd)))) (r_sink.r_Ignore 3)) | false => (r_node0.r_ReadMut 0 (r_sink.r_Ignore 3))) (List.cons (r_node0.r_Perform0 (r_job0.r_LastMut 0) 4) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt (r_access.r_Owner (r_fld r_field.r_Fst)))) r_sink.r_Give0) List.nil))))))
def r_private_rows : (List r_row8) :=
  (List.cons (Prod.mk (Prod.mk (Prod.mk 0 r_f1) List.nil) r_no_names) (List.cons (Prod.mk (Prod.mk (Prod.mk 1 r_f1) List.nil) r_writer1) (List.cons (Prod.mk (Prod.mk (Prod.mk 2 r_f1) List.nil) r_writer1) (List.cons (Prod.mk (Prod.mk (Prod.mk 3 r_f1) List.nil) r_writer1) (List.cons (Prod.mk (Prod.mk (Prod.mk 4 r_f1) List.nil) r_no_names) List.nil)))))
def r_at_index (x_r_z4 : r_z) : r_program2 :=
  (r_graph9 (List.cons (r_node0.r_Eval2 (r_lit0 x_r_z4) (r_sink.r_IndexInto 0 r_x9 1)) (List.cons (r_node0.r_Eval2 (r_lit0 (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XI r_positive.r_XH)))) r_sink.r_Give0) List.nil)))
def r_clo_parts (x_r_caps0 : r_loans) (x_r_b0 : (Option r_body)) : (Prod (Prod Bool (List (Prod r_access Bool))) (List r_job0)) :=
  (match x_r_b0 with | (Option.some x_r_a0) => (Prod.mk (Prod.mk (r_boundb (r_length x_r_caps0) x_r_a0) (r_accesses x_r_a0)) (r_invoke x_r_a0)) | Option.none => (Prod.mk (Prod.mk true List.nil) List.nil))
def r_caps9 (x_r_d2 : r_definition0) (x_r_cs : (List r_level)) (x_r_ls : (List r_level)) (x_r_n0 : (List (Prod r_mode r_src))) (x_r_g6 : r_facts) (x_r_xs1 : r_loans) (x_r_k0 : ((List r_level) → Bool)) : Bool :=
  (match x_r_xs1 with | List.nil => (x_r_k0 x_r_cs) | (List.cons x_r_p3 x_r_rest) => (match x_r_p3 with | (Prod.mk x_r_m2 x_r_p4) => (match (r_sauth x_r_d2 (r_app x_r_cs x_r_ls) x_r_m2 (r_access.r_Owner x_r_p4)) with | (Option.some x_r_p5) => (match x_r_p5 with | (Prod.mk x_r_s0 x_r_ch) => (match (match (r_nclear x_r_m2 x_r_s0 x_r_n0) with | true => (r_src_ready x_r_d2 x_r_g6 x_r_s0) | false => false) with | true => (r_caps9 x_r_d2 (List.cons (r_level.r_LChild x_r_m2 x_r_s0 x_r_ch (List.cons (Prod.mk x_r_m2 x_r_s0) List.nil)) x_r_cs) x_r_ls x_r_n0 x_r_g6 x_r_rest x_r_k0) | false => false)) | Option.none => false)))
def r_val9 (x_r_d2 : r_definition0) (x_r_lv : (List r_level)) (x_r_n0 : (List (Prod r_mode r_src))) (x_r_g6 : r_facts) (x_r_ts : (List (Prod r_access Bool))) (x_r_k0 : (r_facts → Bool)) : Bool :=
  (match x_r_ts with | List.nil => (x_r_k0 x_r_g6) | (List.cons x_r_p3 x_r_rest) => (match x_r_p3 with | (Prod.mk x_r_a0 x_r_mut0) => (match (match x_r_mut0 with | true => (match (r_sauth x_r_d2 x_r_lv r_mode.r_Exclusive x_r_a0) with | (Option.some x_r_p4) => (match x_r_p4 with | (Prod.mk x_r_s0 _) => (r_nclear r_mode.r_Exclusive x_r_s0 x_r_n0)) | Option.none => false) | false => true) with | true => (match (r_top_atom x_r_d2 x_r_lv x_r_n0 x_r_g6 (r_expr.r_CopyInt x_r_a0)) with | (Option.some x_r_p4) => (match x_r_p4 with | (Prod.mk _ x_r_g') => (r_val9 x_r_d2 x_r_lv x_r_n0 x_r_g' x_r_rest x_r_k0)) | Option.none => false) | false => false)))
def r_cj9 (x_r_d2 : r_definition0) (x_r_lv : (List r_level)) (x_r_n0 : (List (Prod r_mode r_src))) (x_r_g6 : r_facts) (x_r_js : (List r_job0)) (x_r_k0 : (r_facts → Bool)) : Bool :=
  (match x_r_js with | List.nil => (x_r_k0 x_r_g6) | (List.cons x_r_j x_r_rest) => (match x_r_j with | (r_job0.r_Inspect0 x_r_e) => (match (r_top_atom x_r_d2 x_r_lv x_r_n0 x_r_g6 x_r_e) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk _ x_r_g') => (r_cj9 x_r_d2 x_r_lv x_r_n0 x_r_g' x_r_rest x_r_k0)) | Option.none => false) | (r_job0.r_Assign2 x_r_a0 x_r_e) => (match (r_top_atom x_r_d2 x_r_lv x_r_n0 x_r_g6 x_r_e) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_t x_r_g7) => (match (r_top_write x_r_d2 x_r_lv x_r_n0 x_r_g7 x_r_a0 x_r_t) with | (Option.some x_r_g8) => (r_cj9 x_r_d2 x_r_lv x_r_n0 x_r_g8 x_r_rest x_r_k0) | Option.none => false)) | Option.none => false) | _ => false))
def r_clo_ok (x_r_d2 : r_definition0) (x_r_rows3 : (List r_row8)) (x_r_ls : (List r_lj)) (x_r_nm : r_snm) (x_r_g6 : r_facts) (x_r_caps0 : r_loans) (x_r_b0 : (Option r_body)) (x_r_us : (List r_use)) (x_r_q : Nat) : Bool :=
  (match (r_clo_parts x_r_caps0 x_r_b0) with | (Prod.mk x_r_p3 x_r_body6) => (match x_r_p3 with | (Prod.mk x_r_ok x_r_tests) => (match x_r_ok with | true => (match (r_uses_of x_r_body6 x_r_us) with | (Option.some x_r_js) => (r_caps9 x_r_d2 List.nil (r_map r_fst x_r_ls) (r_nl x_r_nm) x_r_g6 (r_rev x_r_caps0) (fun x_r_cs => (r_val9 x_r_d2 (r_app x_r_cs (r_map r_fst x_r_ls)) (r_nl x_r_nm) x_r_g6 x_r_tests (fun x_r_g7 => (r_cj9 x_r_d2 (r_app x_r_cs (r_map r_fst x_r_ls)) (r_nl x_r_nm) x_r_g7 x_r_js (fun x_r_g8 => (r_present8 x_r_rows3 x_r_q x_r_g8 x_r_ls x_r_nm))))))) | Option.none => false) | false => false)))
def r_node9_ok (x_r_g6 : r_program2) (x_r_d2 : r_definition0) (x_r_rows3 : (List r_row8)) (x_r_give : (r_ty → (r_facts → Bool))) (x_r_r1 : r_row8) : Bool :=
  (match (r_node8_ok x_r_g6 x_r_d2 x_r_rows3 x_r_give x_r_r1) with | true => true | false => (match x_r_r1 with | (Prod.mk x_r_p3 x_r_nm) => (match x_r_p3 with | (Prod.mk x_r_p4 x_r_ls) => (match x_r_p4 with | (Prod.mk x_r_pc x_r_g7) => (match (r_wflb x_r_d2 (r_map r_fst x_r_ls)) with | true => (match (match x_r_g6 with | (r_program2.r_Program2 _ x_r_code0 _) => (x_r_code0 x_r_pc)) with | (Option.some x_r_n0) => (match x_r_n0 with | (r_node0.r_WithClosure x_r_caps0 x_r_b0 x_r_us x_r_q) => (r_clo_ok x_r_d2 x_r_rows3 x_r_ls x_r_nm x_r_g7 x_r_caps0 x_r_b0 x_r_us x_r_q) | _ => false) | Option.none => false) | false => false)))))
def r_validate9_fn (x_r_g6 : r_program2) (x_r_d2 : r_definition0) (x_r_entry : Nat) (x_r_rows3 : (List r_row8)) : Bool :=
  (match (r_present8 x_r_rows3 x_r_entry (r_entry_facts x_r_d2) List.nil r_no_names) with | true => (r_forallb (r_node9_ok x_r_g6 x_r_d2 x_r_rows3 (r_give3_fn x_r_d2)) x_r_rows3) | false => false)
def r_validate9 (x_r_g6 : r_program2) (x_r_evidence10 : (List (List r_row8))) (x_r_pc : Nat) (x_r_f10 : r_facts) (x_r_main_rows10 : (List r_row8)) (x_r_t0 : r_ty) (x_r_g7 : r_facts) : Bool :=
  (match (match (match (r_eqb0 (r_length x_r_evidence10) (r_length (match x_r_g6 with | (r_program2.r_Program2 x_r_functions _ _) => x_r_functions))) with | true => (r_forallb (fun x_r_x15 => (match x_r_x15 with | (Prod.mk x_r_y8 x_r_rows3) => (match x_r_y8 with | (Prod.mk x_r_d2 x_r_entry) => (r_validate9_fn x_r_g6 x_r_d2 x_r_entry x_r_rows3)))) (r_combine (match x_r_g6 with | (r_program2.r_Program2 x_r_functions _ _) => x_r_functions) x_r_evidence10)) | false => false) with | true => (r_present8 x_r_main_rows10 x_r_pc x_r_f10 List.nil r_no_names) | false => false) with | true => (r_forallb (r_node9_ok x_r_g6 (r_main_d x_r_t0) x_r_main_rows10 (r_give3_main x_r_t0 x_r_g7)) x_r_main_rows10) | false => false)
def r_x10 : r_place :=
  (Prod.mk 0 List.nil)
def r_y5 : r_place :=
  (Prod.mk 1 List.nil)
def r_f2 : r_facts :=
  (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Int true) List.nil))
def r_store1 : r_store :=
  (List.cons (r_occupied (r_int_val (r_z.r_Zpos (r_positive.r_XO (r_positive.r_XO r_positive.r_XH))))) (List.cons (r_occupied (r_int_val (r_z.r_Zpos (r_positive.r_XO (r_positive.r_XI r_positive.r_XH))))) List.nil))
def r_graph10 (x_r_nodes1 : (List r_node0)) : r_program2 :=
  (r_program2.r_Program2 List.nil (r_nth_error x_r_nodes1) (fun _ => Option.none))
def r_rows0 : (List r_row8) :=
  (List.cons (Prod.mk (Prod.mk (Prod.mk 0 r_f2) List.nil) r_no_names) (List.cons (Prod.mk (Prod.mk (Prod.mk 1 r_f2) List.nil) r_no_names) List.nil))
def r_closure0 (x_r_m2 : r_mode) (x_r_z4 : r_place) : r_program2 :=
  (r_graph10 (List.cons (r_node0.r_WithClosure (List.cons (Prod.mk x_r_m2 r_x10) List.nil) (Option.some (r_body.r_ChangeTo 0 List.nil (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XO r_positive.r_XH))))) (List.cons r_use.r_Call1 (List.cons (r_use.r_ReadOwner x_r_z4) List.nil)) 1) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt (r_access.r_Owner r_x10))) r_sink.r_Give0) List.nil)))
def r_pair_closure (x_r_n0 : Nat) : r_program2 :=
  (r_graph10 (List.cons (r_node0.r_WithClosure (List.cons (Prod.mk r_mode.r_Exclusive r_x10) (List.cons (Prod.mk r_mode.r_Shared r_y5) List.nil)) (Option.some (r_body.r_ChangeTo x_r_n0 List.nil (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XO r_positive.r_XH))))) (List.cons r_use.r_Call1 List.nil) 1) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt (r_access.r_Owner r_x10))) r_sink.r_Give0) List.nil)))
abbrev r_iface  := (Nat → (Option (Prod (Prod Nat r_formals) r_ty)))
def r_passing_eqb (x_r_a0 : r_passing) (x_r_b0 : r_passing) : Bool :=
  (match x_r_a0 with | r_passing.r_ByBorrow => (match x_r_b0 with | r_passing.r_ByBorrow => true | _ => false) | r_passing.r_ByMut => (match x_r_b0 with | r_passing.r_ByMut => true | _ => false) | r_passing.r_ByTake => (match x_r_b0 with | r_passing.r_ByTake => true | _ => false))
def r_formals_eqb (x_r_xs1 : r_formals) (x_r_ys0 : r_formals) : Bool :=
  (match (r_eqb0 (r_length x_r_xs1) (r_length x_r_ys0)) with | true => (r_forallb (fun x_r_pat => (match x_r_pat with | (Prod.mk x_r_y8 x_r_y9) => (match x_r_y8 with | (Prod.mk x_r_p3 x_r_t) => (match x_r_y9 with | (Prod.mk x_r_q x_r_u) => (match (r_passing_eqb x_r_p3 x_r_q) with | true => (r_shape_eqb x_r_t x_r_u) | false => false))))) (r_combine x_r_xs1 x_r_ys0)) | false => false)
def r_owned_eqb (x_r_r1 : r_result) (x_r_tr : r_ty) : Bool :=
  (match x_r_r1 with | (r_result.r_Owned x_r_t) => (r_shape_eqb x_r_t x_r_tr) | _ => false)
def r_inst_node (x_r_own1 : (Nat → (Option (Prod Nat Nat)))) (x_r_pc : Nat) (x_r_op1 : r_node0) : (Option r_node0) :=
  (match x_r_op1 with | (r_node0.r_PassCallback _ x_r_r1 _ x_r_caps0 x_r_args3 x_r_dst) => (Option.some (r_node0.r_Eval2 (r_expression0.r_Call0 x_r_r1 (r_app (r_map (fun x_r_x15 => (r_argument0.r_Lend0 x_r_x15)) x_r_caps0) x_r_args3)) x_r_dst)) | (r_node0.r_ApplyCallback x_r_args3 x_r_dst) => (match (x_r_own1 x_r_pc) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_count0 x_r_phi) => (Option.some (r_node0.r_Eval2 (r_expression0.r_Call0 x_r_phi (r_app (r_forward x_r_count0) x_r_args3)) x_r_dst))) | Option.none => Option.none) | _ => (Option.some x_r_op1))
def r_inst (x_r_g6 : r_program2) (x_r_own1 : (Nat → (Option (Prod Nat Nat)))) (x_r_ph0 : (List (Prod r_definition0 Nat))) : r_program2 :=
  (r_program2.r_Program2 (r_app (match x_r_g6 with | (r_program2.r_Program2 x_r_functions _ _) => x_r_functions) x_r_ph0) (fun x_r_pc => (match (match x_r_g6 with | (r_program2.r_Program2 _ x_r_code0 _) => (x_r_code0 x_r_pc)) with | (Option.some x_r_op1) => (r_inst_node x_r_own1 x_r_pc x_r_op1) | Option.none => Option.none)) (match x_r_g6 with | (r_program2.r_Program2 _ _ x_r_receive) => x_r_receive))
def r_plain_fn (x_r_g6 : r_program2) (x_r_ifc1 : r_iface) (x_r_fn : Nat) : Bool :=
  (match (r_nth_error (match x_r_g6 with | (r_program2.r_Program2 x_r_functions _ _) => x_r_functions) x_r_fn) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk _ x_r_en) => (match (x_r_ifc1 x_r_en) with | (Option.some _) => false | Option.none => true)) | Option.none => false)
mutual
def r_plain_e (x_r_g : r_program2) (x_r_ifc : r_iface) (x_r_e : r_expression0) : Bool :=
  (match x_r_e with | (r_expression0.r_Atom0 _) => true | (r_expression0.r_Call0 x_r_fn x_r_args) => (match (r_plain_fn x_r_g x_r_ifc x_r_fn) with | true => (plainArgs x_r_g x_r_ifc x_r_args) | false => false))
termination_by sizeOf x_r_e
decreasing_by simp_wf; omega
def plainArgs (g : r_program2) (i : r_iface) (xs : List r_argument0) : Bool :=
  match xs with
  | [] => true
  | .r_TakeExpr e :: rest => r_plain_e g i e && plainArgs g i rest
  | _ :: rest => plainArgs g i rest
termination_by sizeOf xs
decreasing_by all_goals simp_wf; omega
end
def r_plain_arg (x_r_g6 : r_program2) (x_r_ifc1 : r_iface) (x_r_a0 : r_argument0) : Bool :=
  (match x_r_a0 with | (r_argument0.r_TakeExpr x_r_e) => (r_plain_e x_r_g6 x_r_ifc1 x_r_e) | _ => true)
def r_cbrow (x_r_g6 : r_program2) (x_r_ifc1 : r_iface) (x_r_own1 : (Nat → (Option (Prod Nat Nat)))) (x_r_ph0 : (List (Prod r_definition0 Nat))) (x_r_fif : (Option (Prod (Prod Nat r_formals) r_ty))) (x_r_pc : Nat) : Bool :=
  (match (match x_r_g6 with | (r_program2.r_Program2 _ x_r_code0 _) => (x_r_code0 x_r_pc)) with | (Option.some x_r_n0) => (match x_r_n0 with | (r_node0.r_PassCallback x_r_body6 x_r_r1 x_r_fn x_r_caps0 x_r_args3 x_r_dst) => (match (r_forallb (r_plain_arg x_r_g6 x_r_ifc1) x_r_args3) with | true => (match (r_nth_error (match x_r_g6 with | (r_program2.r_Program2 x_r_functions _ _) => x_r_functions) x_r_r1) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_dr x_r_er) => (match (r_nth_error (match x_r_g6 with | (r_program2.r_Program2 x_r_functions _ _) => x_r_functions) x_r_fn) with | (Option.some x_r_p4) => (match x_r_p4 with | (Prod.mk x_r_lifted x_r_tgt0) => (match (match (match (match (match (r_public_sink x_r_dst) with | true => (r_owned_signature x_r_dr) | false => false) with | true => (r_owned_signature x_r_lifted) | false => false) with | true => (r_capture_prefix (r_length x_r_caps0) (match x_r_dr with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) (match x_r_lifted with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters)) | false => false) with | true => (r_receiver_ok x_r_g6 (r_length x_r_caps0) x_r_body6 x_r_er) | false => false) with | true => (match (x_r_ifc1 x_r_er) with | (Option.some x_r_p5) => (match x_r_p5 with | (Prod.mk x_r_p6 x_r_tr) => (match x_r_p6 with | (Prod.mk x_r_count0 x_r_tp) => (match (match (match (r_eqb0 x_r_count0 (r_length x_r_caps0)) with | true => (r_formals_eqb (match x_r_lifted with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) x_r_tp) | false => false) with | true => (r_owned_eqb (match x_r_lifted with | (r_definition0.r_Def0 _ x_r_returns _ _ _) => x_r_returns) x_r_tr) | false => false) with | true => (match (x_r_ifc1 x_r_tgt0) with | (Option.some _) => false | Option.none => true) | false => false))) | Option.none => false) | false => false)) | Option.none => false)) | Option.none => false) | false => false) | (r_node0.r_ApplyCallback x_r_args3 x_r_dst) => (match (match (r_forallb (r_plain_arg x_r_g6 x_r_ifc1) x_r_args3) with | true => (r_public_sink x_r_dst) | false => false) with | true => (match x_r_fif with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_p4 x_r_tr) => (match x_r_p4 with | (Prod.mk x_r_count0 x_r_tp) => (match (x_r_own1 x_r_pc) with | (Option.some x_r_p5) => (match x_r_p5 with | (Prod.mk x_r_count' x_r_phi) => (match (r_eqb0 x_r_count0 x_r_count') with | true => (match (r_nth_error (match (r_inst x_r_g6 x_r_own1 x_r_ph0) with | (r_program2.r_Program2 x_r_functions _ _) => x_r_functions) x_r_phi) with | (Option.some x_r_p6) => (match x_r_p6 with | (Prod.mk x_r_dph _) => (match (r_formals_eqb (match x_r_dph with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) x_r_tp) with | true => (r_owned_eqb (match x_r_dph with | (r_definition0.r_Def0 _ x_r_returns _ _ _) => x_r_returns) x_r_tr) | false => false)) | Option.none => false) | false => false)) | Option.none => false))) | Option.none => false) | false => false) | (r_node0.r_Eval2 x_r_e _) => (r_plain_e x_r_g6 x_r_ifc1 x_r_e) | _ => true) | Option.none => true)
def r_rows_cb (x_r_g6 : r_program2) (x_r_ifc1 : r_iface) (x_r_own1 : (Nat → (Option (Prod Nat Nat)))) (x_r_ph0 : (List (Prod r_definition0 Nat))) (x_r_fif : (Option (Prod (Prod Nat r_formals) r_ty))) (x_r_rows3 : (List r_row8)) : Bool :=
  (r_forallb (fun x_r_r1 => (match x_r_r1 with | (Prod.mk x_r_y8 _) => (match x_r_y8 with | (Prod.mk x_r_y9 _) => (match x_r_y9 with | (Prod.mk x_r_pc _) => (r_cbrow x_r_g6 x_r_ifc1 x_r_own1 x_r_ph0 x_r_fif x_r_pc))))) x_r_rows3)
def r_validate10 (x_r_g6 : r_program2) (x_r_ifc1 : r_iface) (x_r_own1 : (Nat → (Option (Prod Nat Nat)))) (x_r_ph0 : (List (Prod r_definition0 Nat))) (x_r_evidence10 : (List (List r_row8))) (x_r_pc : Nat) (x_r_f10 : r_facts) (x_r_main_rows10 : (List r_row8)) (x_r_t0 : r_ty) (x_r_g7 : r_facts) : Bool :=
  (match (match (match (match (r_eqb0 (r_length x_r_evidence10) (r_length (match x_r_g6 with | (r_program2.r_Program2 x_r_functions _ _) => x_r_functions))) with | true => (r_forallb (fun x_r_x15 => (match x_r_x15 with | (Prod.mk x_r_y8 x_r_rows3) => (match x_r_y8 with | (Prod.mk x_r_d2 x_r_entry) => (match (r_validate9_fn (r_inst x_r_g6 x_r_own1 x_r_ph0) x_r_d2 x_r_entry x_r_rows3) with | true => (r_rows_cb x_r_g6 x_r_ifc1 x_r_own1 x_r_ph0 (x_r_ifc1 x_r_entry) x_r_rows3) | false => false)))) (r_combine (match x_r_g6 with | (r_program2.r_Program2 x_r_functions _ _) => x_r_functions) x_r_evidence10)) | false => false) with | true => (r_present8 x_r_main_rows10 x_r_pc x_r_f10 List.nil r_no_names) | false => false) with | true => (r_forallb (r_node9_ok (r_inst x_r_g6 x_r_own1 x_r_ph0) (r_main_d x_r_t0) x_r_main_rows10 (r_give3_main x_r_t0 x_r_g7)) x_r_main_rows10) | false => false) with | true => (r_rows_cb x_r_g6 x_r_ifc1 x_r_own1 x_r_ph0 Option.none x_r_main_rows10) | false => false)
def r_x11 : r_place :=
  (Prod.mk 0 List.nil)
def r_f3 : r_facts :=
  (List.cons (r_tree.r_Int true) List.nil)
def r_store2 : r_store :=
  (List.cons (r_occupied (r_int_val (r_z.r_Zpos (r_positive.r_XO (r_positive.r_XO r_positive.r_XH))))) List.nil)
def r_def (x_r_ps1 : r_formals) : r_definition0 :=
  (r_definition0.r_Def0 x_r_ps1 (r_result.r_Owned r_int_ty) List.nil r_statement0.r_Skip0 (r_tail0.r_ReturnOwned0 (r_expression0.r_Atom0 (r_expr.r_Lit r_unit_val))))
def r_recv : r_definition0 :=
  (r_def (List.cons (Prod.mk r_passing.r_ByMut r_int_ty) List.nil))
def r_tgt : r_definition0 :=
  (r_def (List.cons (Prod.mk r_passing.r_ByMut r_int_ty) (List.cons (Prod.mk r_passing.r_ByTake r_int_ty) List.nil)))
def r_graph11 (x_r_n0 : r_node0) : r_program2 :=
  (r_program2.r_Program2 (List.cons (Prod.mk r_recv 1) (List.cons (Prod.mk r_tgt 2) List.nil)) (r_nth_error (List.cons x_r_n0 (List.cons (r_node0.r_ApplyCallback (List.cons (r_argument0.r_TakeLiteral0 (r_int_val (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XI r_positive.r_XH))))) List.nil) r_sink.r_Give0) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt (r_access.r_Owner (Prod.mk 1 List.nil)))) (r_sink.r_Store0 (r_access.r_Via 0 List.nil) 3)) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_int_val (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XO (r_positive.r_XO r_positive.r_XH))))))) r_sink.r_Give0) List.nil))))) (fun _ => Option.none))
def r_pass (x_r_fn : Nat) : r_node0 :=
  (r_node0.r_PassCallback (List.cons 1 List.nil) 0 x_r_fn (List.cons (r_access.r_Owner r_x11) List.nil) List.nil r_sink.r_Give0)
def r_ifc : r_iface := (fun x_r_pc => (match (r_eqb0 x_r_pc 1) with | true => (Option.some (Prod.mk (Prod.mk 1 (match r_tgt with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters)) r_int_ty)) | false => Option.none))
def r_own (x_r_pc : Nat) : (Option (Prod Nat Nat)) :=
  (match (r_eqb0 x_r_pc 1) with | true => (Option.some (Prod.mk 1 1)) | false => Option.none)
def r_evidence4 : (List (List r_row8)) :=
  (List.cons (List.cons (Prod.mk (Prod.mk (Prod.mk 1 (r_entry_facts r_recv)) List.nil) r_no_names) List.nil) (List.cons (List.cons (Prod.mk (Prod.mk (Prod.mk 2 (r_entry_facts r_tgt)) List.nil) r_no_names) (List.cons (Prod.mk (Prod.mk (Prod.mk 3 (r_entry_facts r_tgt)) List.nil) r_no_names) List.nil)) List.nil))
def r_main_rows5 : (List r_row8) :=
  (List.cons (Prod.mk (Prod.mk (Prod.mk 0 r_f3) List.nil) r_no_names) List.nil)
def r_v10 (x_r_g6 : r_program2) : Bool :=
  (r_validate10 x_r_g6 r_ifc r_own List.nil r_evidence4 0 r_f3 r_main_rows5 r_int_ty r_f3)
def r_graph12 (x_r_a0 : Nat) (x_r_b0 : Nat) : r_program2 :=
  (r_program2.r_Program2 List.nil (r_nth_error (List.cons (r_node0.r_Open r_boundary.r_Block 1) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt (r_access.r_Owner (Prod.mk 0 List.nil)))) (r_sink.r_Test 2 3)) (List.cons (r_node0.r_Defer0 (List.cons (r_job0.r_Hook0 x_r_a0) List.nil) 4) (List.cons (r_node0.r_Defer0 (List.cons (r_job0.r_Hook0 x_r_b0) List.nil) 4) (List.cons (r_node0.r_FallTo0 5) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_int_val (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XO (r_positive.r_XO r_positive.r_XH))))))) r_sink.r_Give0) List.nil))))))) (fun _ => Option.none))
def r_f : r_facts :=
  (List.cons (r_tree.r_Int true) List.nil)
def r_outside (x_r_pc : Nat) : r_row8 :=
  (Prod.mk (Prod.mk (Prod.mk x_r_pc r_f) List.nil) r_no_names)
def r_inside (x_r_pc : Nat) (x_r_js : (List r_job0)) : r_row8 :=
  (Prod.mk (Prod.mk (Prod.mk x_r_pc r_f) (List.cons (Prod.mk (r_level.r_LOpen r_boundary.r_Block) x_r_js) List.nil)) r_no_names)
def r_pending1 (x_r_n0 : Nat) : r_row8 :=
  (r_inside 4 (List.cons (r_job0.r_Hook0 x_r_n0) List.nil))
def r_table2 (x_r_joins : (List r_row8)) : (List r_row8) :=
  (r_app (List.cons (r_outside 0) (List.cons (r_inside 1 List.nil) (List.cons (r_inside 2 List.nil) (List.cons (r_inside 3 List.nil) List.nil)))) (r_app x_r_joins (List.cons (r_outside 5) List.nil)))
def r_check5 (x_r_a0 : Nat) (x_r_b0 : Nat) (x_r_joins : (List r_row8)) : Bool :=
  (r_validate10 (r_graph12 x_r_a0 x_r_b0) (fun _ => Option.none) (fun _ => Option.none) List.nil List.nil 0 r_f (r_table2 x_r_joins) r_int_ty r_f)
inductive r_scoped_result  : Type where
  | r_ScopedResult : r_ty → r_origins → r_scoped_result
def r_single_origin (x_r_ps1 : r_formals) (x_r_r1 : r_scoped_result) : (Option (Prod Nat r_ty)) :=
  (match (r_origin_indices x_r_ps1 (match x_r_r1 with | (r_scoped_result.r_ScopedResult _ x_r_derives) => x_r_derives)) with | List.nil => Option.none | (List.cons x_r_i x_r_l) => (match x_r_l with | List.nil => (match (r_nth_error x_r_ps1 x_r_i) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_p4 x_r_t) => (match x_r_p4 with | r_passing.r_ByBorrow => (Option.some (Prod.mk x_r_i x_r_t)) | _ => Option.none)) | Option.none => Option.none) | (List.cons _ _) => Option.none))
def r_bind_scoped (x_r_ps1 : r_formals) (x_r_r1 : r_scoped_result) (x_r_gs1 : (List (Option r_grant))) (x_r_x15 : r_scope0) (x_r_m2 : r_store) (x_r_v2 : r_value) : (Option (Prod (List (r_tree Option)) r_scope0)) :=
  (match (r_single_origin x_r_ps1 x_r_r1) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_i _) => (match (r_nth_error x_r_gs1 x_r_i) with | (Option.some x_r_o) => (match x_r_o with | (Option.some x_r_g6) => (match (r_origin_locks x_r_gs1 r_mode.r_Shared (List.cons x_r_i List.nil)) with | (Option.some x_r_l) => (match (match x_r_g6 with | (r_grant.r_Grant x_r_grant_mode _ _ _) => x_r_grant_mode) with | r_mode.r_Shared => (match (r_shape_eqb (r_shape x_r_v2) (match x_r_r1 with | (r_scoped_result.r_ScopedResult x_r_payload0 _) => x_r_payload0)) with | true => (Option.some (Prod.mk (r_app x_r_m2 (List.cons (r_occupied x_r_v2) List.nil)) (r_protect x_r_x15 (List.cons (Prod.mk r_mode.r_Shared (Prod.mk (r_length x_r_m2) List.nil)) x_r_l)))) | false => Option.none) | r_mode.r_Exclusive => Option.none) | Option.none => Option.none) | Option.none => Option.none) | Option.none => Option.none)) | Option.none => Option.none)
abbrev r_scoped_row  := (Prod r_row8 (Prod Nat r_src))
def r_scoped_cont (x_r_rows3 : (List r_scoped_row)) (x_r_ps1 : r_formals) (x_r_r1 : r_scoped_result) (x_r_gsym : (List (Option r_plan0))) (x_r_q : Nat) (x_r_g6 : r_facts) (x_r_ls : (List r_lj)) (x_r_nm : r_snm) : Bool :=
  (match (r_single_origin x_r_ps1 x_r_r1) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_i _) => (match (r_nth_error x_r_gsym x_r_i) with | (Option.some x_r_o) => (match x_r_o with | (Option.some x_r_p4) => (match x_r_p4 with | (Prod.mk x_r_p5 _) => (match x_r_p5 with | (Prod.mk x_r_m2 x_r_s0) => (match x_r_m2 with | r_mode.r_Shared => (r_existsb (fun x_r_row1 => (match (match (r_present8 (List.cons (r_fst x_r_row1) List.nil) x_r_q (r_app x_r_g6 (List.cons (r_mark true (match x_r_r1 with | (r_scoped_result.r_ScopedResult x_r_payload0 _) => x_r_payload0)) List.nil)) x_r_ls x_r_nm) with | true => (r_eqb0 (r_fst (r_snd x_r_row1)) (r_length x_r_g6)) | false => false) with | true => (r_src_eqb (r_snd (r_snd x_r_row1)) x_r_s0) | false => false)) x_r_rows3) | r_mode.r_Exclusive => false))) | Option.none => false) | Option.none => false)) | Option.none => false)
def r_ps0 : r_formals :=
  (List.cons (Prod.mk r_passing.r_ByTake r_int_ty) (List.cons (Prod.mk r_passing.r_ByBorrow r_int_ty) List.nil))
def r_pair3 : r_scoped_result :=
  (r_scoped_result.r_ScopedResult (r_tree.r_Record r_int_ty r_int_ty) (r_origins.r_Default false))
def r_field_source : r_src :=
  (r_src.r_Loc (Prod.mk 0 (List.cons r_field.r_Fst List.nil)))
def r_plans : (List (Option r_plan0)) :=
  (List.cons Option.none (List.cons (Option.some (Prod.mk (Prod.mk r_mode.r_Shared r_field_source) (r_chain0.r_Chain List.nil r_field_source))) List.nil))
def r_g1 : r_facts :=
  (List.cons (r_tree.r_Record (r_tree.r_Int true) (r_tree.r_Int true)) List.nil)
def r_next (x_r_pc : Nat) (x_r_k0 : Nat) (x_r_s0 : r_src) : r_scoped_row :=
  (Prod.mk (Prod.mk (Prod.mk (Prod.mk x_r_pc (r_app r_g1 (List.cons (r_mark true (match r_pair3 with | (r_scoped_result.r_ScopedResult x_r_payload0 _) => x_r_payload0)) List.nil))) List.nil) r_no_names) (Prod.mk x_r_k0 x_r_s0))
def r_check6 (x_r_rows3 : (List r_scoped_row)) : Bool :=
  (r_scoped_cont x_r_rows3 r_ps0 r_pair3 r_plans 7 r_g1 List.nil r_no_names)
def r_layout1 : r_layout :=
  (r_layout.r_Layout 1 List.nil)
def r_outer1 : r_scope0 :=
  (r_protect r_empty_scope0 (List.cons (Prod.mk r_mode.r_Shared (Prod.mk 0 List.nil)) List.nil))
def r_args2 : (List (Option r_grant)) :=
  (r_realG3 r_layout1 r_empty_scope0 r_plans)
def r_m1 : (List (r_tree Option)) :=
  (List.cons (r_occupied r_unit_val) (List.cons (r_occupied (r_tree.r_Record (r_int_val (r_z.r_Zpos (r_positive.r_XI r_positive.r_XH))) (r_int_val (r_z.r_Zpos (r_positive.r_XO (r_positive.r_XO r_positive.r_XH)))))) List.nil))
def r_v : (r_tree r_carrier) :=
  (r_tree.r_Record (r_int_val (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XO r_positive.r_XH)))) (r_int_val (r_z.r_Zpos (r_positive.r_XO (r_positive.r_XI r_positive.r_XH)))))
def r_scopedb (x_r_d2 : r_definition0) : Bool :=
  (match (match x_r_d2 with | (r_definition0.r_Def0 _ x_r_returns _ _ _) => x_r_returns) with | (r_result.r_Scoped _ _) => (r_valid_originb (match x_r_d2 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) (match x_r_d2 with | (r_definition0.r_Def0 _ x_r_returns _ _ _) => x_r_returns)) | _ => false)
def r_scoped_ret11 (x_r_d2 : r_definition0) (x_r_t : r_ty) : Bool :=
  (match (match x_r_d2 with | (r_definition0.r_Def0 _ x_r_returns _ _ _) => x_r_returns) with | (r_result.r_Scoped x_r_u _) => (match (r_shape_eqb x_r_t x_r_u) with | true => (r_valid_originb (match x_r_d2 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) (match x_r_d2 with | (r_definition0.r_Def0 _ x_r_returns _ _ _) => x_r_returns)) | false => false) | _ => false)
def r_unwH (x_r_d2 : r_definition0) (x_r_ls : (List r_lj)) (x_r_nm : r_snm) (x_r_g6 : r_facts) (x_r_t : r_ty) : Bool :=
  (match x_r_ls with | List.nil => (r_scoped_ret11 x_r_d2 x_r_t) | (List.cons x_r_l x_r_r1) => (match x_r_l with | (Prod.mk _ x_r_js) => (r_jobs8 x_r_d2 (r_map r_fst x_r_ls) true x_r_js x_r_nm x_r_g6 (fun x_r_nm' x_r_g' => (r_unwH x_r_d2 x_r_r1 x_r_nm' x_r_g' x_r_t)))))
def r_hand11 (x_r_d2 : r_definition0) (x_r_ls : (List r_lj)) (x_r_nm : r_snm) (x_r_g6 : r_facts) (x_r_a0 : r_expr) : Bool :=
  (match (r_scopedb x_r_d2) with | true => (match (r_top_atom x_r_d2 (r_map r_fst x_r_ls) (r_nl x_r_nm) x_r_g6 x_r_a0) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_t x_r_g') => (r_unwH x_r_d2 x_r_ls x_r_nm x_r_g' x_r_t)) | Option.none => false) | false => false)
def r_idle (x_r_t : (r_tree r_bit)) : Bool :=
  (match x_r_t with | (r_tree.r_Int x_r_b0) => (r_negb x_r_b0) | (r_tree.r_Unit x_r_b0) => (r_negb x_r_b0) | (r_tree.r_Record x_r_l x_r_r1) => (match (r_idle x_r_l) with | true => (r_idle x_r_r1) | false => false))
def r_vacant0 (x_r_g6 : r_facts) (x_r_x15 : Nat) : Bool :=
  (match (r_get x_r_g6 (Prod.mk x_r_x15 List.nil)) with | (Option.some x_r_t) => (r_idle x_r_t) | Option.none => false)
def r_pin (x_r_x15 : Nat) : (Prod r_mode r_src) :=
  (Prod.mk r_mode.r_Shared (r_src.r_Loc (Prod.mk x_r_x15 List.nil)))
def r_scoped_cont11 (_ : r_program2) (x_r_d2 : r_definition0) (x_r_rows3 : (List r_row8)) (_ : (r_ty → (r_facts → Bool))) (x_r_ls : (List r_lj)) (x_r_nm : r_snm) (x_r_d3 : r_definition0) (x_r_gsym : (List (Option r_plan0))) (x_r_g6 : r_facts) (x_r_k0 : r_sink) : Bool :=
  (match (match x_r_d3 with | (r_definition0.r_Def0 _ x_r_returns _ _ _) => x_r_returns) with | (r_result.r_Scoped x_r_t x_r_o) => (match x_r_k0 with | (r_sink.r_Store0 x_r_a0 x_r_q) => (match x_r_a0 with | (r_access.r_Owner x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_x15 x_r_p4) => (match x_r_p4 with | List.nil => (match (r_origin_indices (match x_r_d3 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) x_r_o) with | List.nil => false | (List.cons x_r_n0 _) => (match (r_vfp x_r_gsym r_mode.r_Shared (r_origin_indices (match x_r_d3 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) x_r_o)) with | (Option.some x_r_fp) => (match (r_nth_error x_r_gsym x_r_n0) with | (Option.some x_r_o0) => (match x_r_o0 with | (Option.some x_r_p5) => (match x_r_p5 with | (Prod.mk x_r_p6 x_r_chn) => (match x_r_p6 with | (Prod.mk _ x_r_sn) => (match (match (r_vacant0 x_r_g6 x_r_x15) with | true => (r_wflb x_r_d2 (List.cons (r_level.r_LChild r_mode.r_Shared (r_sext x_r_sn List.nil) x_r_chn x_r_fp) (r_map r_fst x_r_ls))) | false => false) with | true => (match (r_top_write x_r_d2 (List.cons (r_level.r_LChild r_mode.r_Shared (r_sext x_r_sn List.nil) x_r_chn x_r_fp) (r_map r_fst x_r_ls)) (r_nl x_r_nm) x_r_g6 (r_access.r_Owner (Prod.mk x_r_x15 List.nil)) x_r_t) with | (Option.some x_r_g') => (r_present8 x_r_rows3 x_r_q x_r_g' (List.cons (Prod.mk (r_level.r_LChild r_mode.r_Shared (r_sext x_r_sn List.nil) x_r_chn (List.cons (r_pin x_r_x15) x_r_fp)) (List.cons (r_job0.r_RetireLocal x_r_x15) List.nil)) x_r_ls) x_r_nm) | Option.none => false) | false => false))) | Option.none => false) | Option.none => false) | Option.none => false)) | (List.cons _ _) => false)) | (r_access.r_Via _ _) => false) | _ => false) | _ => false)
def r_finS11 (x_r_g6 : r_program2) (x_r_d2 : r_definition0) (x_r_rows3 : (List r_row8)) (x_r_give : (r_ty → (r_facts → Bool))) (x_r_ls : (List (Prod r_level (List r_job0)))) (x_r_nm : r_snm) (x_r_d3 : r_definition0) (x_r_gsym : (List (Option r_plan0))) (x_r_k0 : r_sink) (x_r_g' : r_facts) : Bool :=
  (match (r_ready5 x_r_d2 (r_map r_fst x_r_ls) (List.cons (r_nl x_r_nm) List.nil) x_r_d3 x_r_gsym x_r_g') with | true => (r_scoped_cont11 x_r_g6 x_r_d2 x_r_rows3 x_r_give x_r_ls x_r_nm x_r_d3 x_r_gsym x_r_g' x_r_k0) | false => false)
def r_atom_ev (x_r_d2 : r_definition0) (x_r_ls : (List r_level)) (x_r_ss : (List (List (Prod r_mode r_src)))) (x_r_g6 : r_facts) (x_r_e : r_expression0) (x_r_k0 : (r_ty → (r_facts → Bool))) : Bool :=
  (match x_r_e with | (r_expression0.r_Atom0 x_r_a0) => (r_atomK5 x_r_d2 x_r_ls x_r_ss x_r_g6 x_r_a0 x_r_k0) | (r_expression0.r_Call0 _ _) => false)
def r_scoped_call11 (x_r_g6 : r_program2) (x_r_d2 : r_definition0) (x_r_rows3 : (List r_row8)) (x_r_give : (r_ty → (r_facts → Bool))) (x_r_ls : (List r_lj)) (x_r_nm : r_snm) (x_r_g7 : r_facts) (x_r_fn : Nat) (x_r_args3 : (List r_argument0)) (x_r_k0 : r_sink) : Bool :=
  (match (r_nth_error (match x_r_g6 with | (r_program2.r_Program2 x_r_functions _ _) => x_r_functions) x_r_fn) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk x_r_d3 _) => (match (match x_r_d3 with | (r_definition0.r_Def0 _ x_r_returns _ _ _) => x_r_returns) with | (r_result.r_Scoped _ _) => (match (r_valid_originb (match x_r_d3 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) (match x_r_d3 with | (r_definition0.r_Def0 _ x_r_returns _ _ _) => x_r_returns)) with | true => (match (r_sym_reserve3 x_r_d2 (r_map r_fst x_r_ls) true List.nil (match x_r_d3 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) (r_map r_plain1 x_r_args3)) with | (Option.some x_r_p4) => (match x_r_p4 with | (Prod.mk x_r_l x_r_gsym) => (match (r_ready5 x_r_d2 (r_map r_fst x_r_ls) (List.cons (r_nl x_r_nm) List.nil) x_r_d3 x_r_gsym x_r_g7) with | true => (r_args5 (r_atom_ev x_r_d2 (r_map r_fst x_r_ls) (List.cons x_r_l (List.cons (r_nl x_r_nm) List.nil))) x_r_d2 (r_map r_fst x_r_ls) (List.cons x_r_l (List.cons (r_nl x_r_nm) List.nil)) (match x_r_d3 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) x_r_args3 x_r_g7 (r_finS11 x_r_g6 x_r_d2 x_r_rows3 x_r_give x_r_ls x_r_nm x_r_d3 x_r_gsym x_r_k0)) | false => false)) | Option.none => false) | false => false) | _ => false)) | Option.none => false)
def r_end11 (x_r_d2 : r_definition0) (x_r_rows3 : (List r_row8)) (x_r_ls : (List r_lj)) (x_r_nm : r_snm) (x_r_g6 : r_facts) (x_r_q : Nat) : Bool :=
  (match x_r_ls with | List.nil => false | (List.cons x_r_l x_r_r1) => (match x_r_l with | (Prod.mk x_r_l0 x_r_js) => (match x_r_l0 with | (r_level.r_LChild _ _ _ _) => (match x_r_js with | List.nil => false | (List.cons _ _) => (match (r_forallb (fun x_r_j => (r_negb (r_ordinary x_r_j))) x_r_js) with | true => (r_jobs8 x_r_d2 (List.cons r_level.r_LHidden (r_map r_fst x_r_r1)) false x_r_js x_r_nm x_r_g6 (fun x_r_nm' x_r_g' => (r_present8 x_r_rows3 x_r_q x_r_g' (List.cons (Prod.mk r_level.r_LHidden List.nil) x_r_r1) x_r_nm'))) | false => false)) | _ => false)))
def r_node11_ok (x_r_g6 : r_program2) (x_r_d2 : r_definition0) (x_r_rows3 : (List r_row8)) (x_r_give : (r_ty → (r_facts → Bool))) (x_r_r1 : r_row8) : Bool :=
  (match (r_node9_ok x_r_g6 x_r_d2 x_r_rows3 x_r_give x_r_r1) with | true => true | false => (match x_r_r1 with | (Prod.mk x_r_p3 x_r_nm) => (match x_r_p3 with | (Prod.mk x_r_p4 x_r_ls) => (match x_r_p4 with | (Prod.mk x_r_pc x_r_g7) => (match (r_wflb x_r_d2 (r_map r_fst x_r_ls)) with | true => (match (match x_r_g6 with | (r_program2.r_Program2 _ x_r_code0 _) => (x_r_code0 x_r_pc)) with | (Option.some x_r_n0) => (match x_r_n0 with | (r_node0.r_Eval2 x_r_e x_r_dst) => (match x_r_e with | (r_expression0.r_Atom0 x_r_a0) => (match x_r_dst with | r_sink.r_Hand => (r_hand11 x_r_d2 x_r_ls x_r_nm x_r_g7 x_r_a0) | _ => false) | (r_expression0.r_Call0 x_r_fn x_r_args3) => (match x_r_dst with | (r_sink.r_BindScoped x_r_k0) => (match (r_public_sink (r_sink.r_BindScoped x_r_k0)) with | true => (r_scoped_call11 x_r_g6 x_r_d2 x_r_rows3 x_r_give x_r_ls x_r_nm x_r_g7 x_r_fn x_r_args3 x_r_k0) | false => false) | _ => false)) | (r_node0.r_EndChild x_r_q) => (r_end11 x_r_d2 x_r_rows3 x_r_ls x_r_nm x_r_g7 x_r_q) | _ => false) | Option.none => false) | false => false)))))
def r_validate11_fn (x_r_g6 : r_program2) (x_r_d2 : r_definition0) (x_r_entry : Nat) (x_r_rows3 : (List r_row8)) : Bool :=
  (match (r_present8 x_r_rows3 x_r_entry (r_entry_facts x_r_d2) List.nil r_no_names) with | true => (r_forallb (r_node11_ok x_r_g6 x_r_d2 x_r_rows3 (r_give3_fn x_r_d2)) x_r_rows3) | false => false)
def r_validate11 (x_r_g6 : r_program2) (x_r_ifc1 : r_iface) (x_r_own1 : (Nat → (Option (Prod Nat Nat)))) (x_r_ph0 : (List (Prod r_definition0 Nat))) (x_r_evidence10 : (List (List r_row8))) (x_r_pc : Nat) (x_r_f10 : r_facts) (x_r_main_rows10 : (List r_row8)) (x_r_t0 : r_ty) (x_r_g7 : r_facts) : Bool :=
  (match (match (match (match (r_eqb0 (r_length x_r_evidence10) (r_length (match x_r_g6 with | (r_program2.r_Program2 x_r_functions _ _) => x_r_functions))) with | true => (r_forallb (fun x_r_x15 => (match x_r_x15 with | (Prod.mk x_r_y8 x_r_rows3) => (match x_r_y8 with | (Prod.mk x_r_d2 x_r_entry) => (match (r_validate11_fn (r_inst x_r_g6 x_r_own1 x_r_ph0) x_r_d2 x_r_entry x_r_rows3) with | true => (r_rows_cb x_r_g6 x_r_ifc1 x_r_own1 x_r_ph0 (x_r_ifc1 x_r_entry) x_r_rows3) | false => false)))) (r_combine (match x_r_g6 with | (r_program2.r_Program2 x_r_functions _ _) => x_r_functions) x_r_evidence10)) | false => false) with | true => (r_present8 x_r_main_rows10 x_r_pc x_r_f10 List.nil r_no_names) | false => false) with | true => (r_forallb (r_node11_ok (r_inst x_r_g6 x_r_own1 x_r_ph0) (r_main_d x_r_t0) x_r_main_rows10 (r_give3_main x_r_t0 x_r_g7)) x_r_main_rows10) | false => false) with | true => (r_rows_cb x_r_g6 x_r_ifc1 x_r_own1 x_r_ph0 Option.none x_r_main_rows10) | false => false)
def r_copy0 : r_definition0 :=
  (r_descriptor (List.cons (Prod.mk r_passing.r_ByBorrow r_int_ty) List.nil) (r_result.r_Scoped r_int_ty (r_origins.r_Default false)))
def r_x12 : r_access :=
  (r_access.r_Owner (Prod.mk 0 List.nil))
def r_y6 : r_access :=
  (r_access.r_Owner (Prod.mk 1 List.nil))
def r_z2 : r_access :=
  (r_access.r_Owner (Prod.mk 2 List.nil))
def r_graphs (x_r_fs : (List (Prod r_definition0 Nat))) (x_r_main0 : (List r_node0)) (x_r_callees : (List r_node0)) : r_program2 :=
  (r_program2.r_Program2 x_r_fs (fun x_r_pc => (match (r_ltb x_r_pc 4) with | true => (r_nth_error x_r_main0 x_r_pc) | false => (r_nth_error x_r_callees (r_sub x_r_pc 4)))) (fun _ => Option.none))
def r_graph13 (x_r_main0 : (List r_node0)) : r_program2 :=
  (r_graphs (List.cons (Prod.mk r_copy0 4) List.nil) x_r_main0 (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt (r_access.r_Via 0 List.nil))) r_sink.r_Hand) List.nil))
def r_bind_to (x_r_slot0 : Nat) : r_node0 :=
  (r_node0.r_Eval2 (r_expression0.r_Call0 0 (List.cons (r_argument0.r_Lend0 r_x12) List.nil)) (r_sink.r_BindScoped (r_sink.r_Store0 (r_access.r_Owner (Prod.mk x_r_slot0 List.nil)) 1)))
def r_call : r_node0 :=
  (r_bind_to 1)
def r_read0 (x_r_a0 : r_access) (x_r_dst : r_sink) : r_node0 :=
  (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt x_r_a0)) x_r_dst)
def r_put2 (x_r_a0 : r_access) (x_r_q : Nat) : r_node0 :=
  (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_int_val (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XO (r_positive.r_XO r_positive.r_XH))))))) (r_sink.r_Store0 x_r_a0 x_r_q))
def r_good0 : r_program2 :=
  (r_graph13 (List.cons r_call (List.cons (r_read0 r_y6 (r_sink.r_Store0 r_z2 2)) (List.cons (r_node0.r_EndChild 3) (List.cons (r_read0 r_z2 r_sink.r_Give0) List.nil)))))
def r_f4 : r_facts :=
  (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Int false) (List.cons (r_tree.r_Int true) List.nil)))
def r_f5 : r_facts :=
  (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Int true) List.nil)))
def r_child_of (x_r_d2 : r_definition0) (x_r_args3 : (List r_argument0)) (x_r_slot0 : Nat) : r_level :=
  (match (r_sym_reserve3 (r_main_d r_int_ty) List.nil true List.nil (match x_r_d2 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) (r_map r_plain1 x_r_args3)) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk _ x_r_l0) => (match x_r_l0 with | List.nil => r_level.r_LHidden | (List.cons x_r_o x_r_rest) => (match x_r_o with | (Option.some x_r_p4) => (match x_r_p4 with | (Prod.mk x_r_p5 x_r_chn) => (match x_r_p5 with | (Prod.mk _ x_r_sn) => (r_level.r_LChild r_mode.r_Shared (r_sext x_r_sn List.nil) x_r_chn (List.cons (r_pin x_r_slot0) (List.cons (Prod.mk r_mode.r_Shared x_r_sn) (r_map (fun x_r_r1 => (match x_r_r1 with | (Option.some x_r_y8) => (match x_r_y8 with | (Prod.mk x_r_y9 _) => (match x_r_y9 with | (Prod.mk _ x_r_s0) => (Prod.mk r_mode.r_Shared x_r_s0))) | Option.none => (Prod.mk r_mode.r_Shared x_r_sn))) x_r_rest)))))) | Option.none => r_level.r_LHidden))) | Option.none => r_level.r_LHidden)
def r_bound0 : (List r_lj) :=
  (List.cons (Prod.mk (r_child_of r_copy0 (List.cons (r_argument0.r_Lend0 r_x12) List.nil) 1) (List.cons (r_job0.r_RetireLocal 1) List.nil)) List.nil)
def r_ended : (List r_lj) :=
  (List.cons (Prod.mk r_level.r_LHidden List.nil) List.nil)
def r_evidence5 : (List (List r_row8)) :=
  (List.cons (List.cons (Prod.mk (Prod.mk (Prod.mk 4 (r_entry_facts r_copy0)) List.nil) r_no_names) List.nil) List.nil)
def r_rows1 (x_r_rs : (List (Prod r_facts (List r_lj)))) : (List r_row8) :=
  (r_map (fun x_r_pat => (match x_r_pat with | (Prod.mk x_r_n0 x_r_y8) => (match x_r_y8 with | (Prod.mk x_r_g6 x_r_ls) => (Prod.mk (Prod.mk (Prod.mk x_r_n0 x_r_g6) x_r_ls) r_no_names)))) (r_combine (r_seq 0 (r_length x_r_rs)) x_r_rs))
def r_main_rows6 : (List r_row8) :=
  (r_rows1 (List.cons (Prod.mk r_f4 List.nil) (List.cons (Prod.mk r_f5 r_bound0) (List.cons (Prod.mk r_f5 r_bound0) (List.cons (Prod.mk r_f4 r_ended) List.nil)))))
def r_v11r (x_r_gr : r_program2) (x_r_ev : (List (List r_row8))) (x_r_rs : (List r_row8)) : Bool :=
  (r_validate11 x_r_gr (fun _ => Option.none) (fun _ => Option.none) List.nil x_r_ev 0 r_f4 x_r_rs r_int_ty r_f4)
def r_v11 (x_r_gr : r_program2) (x_r_rs : (List r_row8)) : Bool :=
  (r_v11r x_r_gr r_evidence5 x_r_rs)
def r_late : r_program2 :=
  (r_graph13 (List.cons r_call (List.cons (r_node0.r_EndChild 2) (List.cons (r_put2 r_x12 3) (List.cons (r_read0 r_y6 r_sink.r_Give0) List.nil)))))
def r_leave0 : r_program2 :=
  (r_graph13 (List.cons r_call (List.cons (r_node0.r_FallTo0 2) (List.cons (r_read0 r_x12 r_sink.r_Give0) List.nil))))
def r_via0 : r_program2 :=
  (r_graph13 (List.cons r_call (List.cons (r_node0.r_EndChild 2) (List.cons (r_read0 (r_access.r_Via 0 List.nil) (r_sink.r_Store0 r_z2 3)) (List.cons (r_read0 r_z2 r_sink.r_Give0) List.nil)))))
def r_esc : r_program2 :=
  (r_graph13 (List.cons (r_node0.r_Eval2 (r_expression0.r_Call0 0 (List.cons (r_argument0.r_Lend0 r_x12) List.nil)) (r_sink.r_BindScoped r_sink.r_Give0)) (List.cons (r_read0 r_z2 r_sink.r_Give0) List.nil)))
def r_stale1 : r_program2 :=
  (r_graph13 (List.cons (r_bind_to 2) (List.cons (r_node0.r_EndChild 2) (List.cons (r_put2 r_z2 3) (List.cons (r_read0 r_x12 r_sink.r_Give0) List.nil)))))
def r_onto : r_program2 :=
  (r_graph13 (List.cons (r_bind_to 0) (List.cons (r_node0.r_EndChild 2) (List.cons (r_put2 r_x12 3) (List.cons (r_read0 r_x12 r_sink.r_Give0) List.nil)))))
def r_inside0 (x_r_n0 : r_node0) : r_program2 :=
  (r_graph13 (List.cons r_call (List.cons x_r_n0 (List.cons (r_node0.r_EndChild 3) (List.cons (r_read0 r_z2 r_sink.r_Give0) List.nil)))))
def r_lend_origin : r_program2 :=
  (r_inside0 (r_node0.r_Borrow2 r_mode.r_Exclusive r_x12 2))
def r_move_origin : r_program2 :=
  (r_inside0 (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Move (Prod.mk 0 List.nil))) (r_sink.r_Store0 r_z2 2)))
def r_write_bound : r_program2 :=
  (r_inside0 (r_put2 r_y6 2))
def r_move_bound : r_program2 :=
  (r_inside0 (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Move (Prod.mk 1 List.nil))) (r_sink.r_Store0 r_z2 2)))
def r_inside_rows : (List r_row8) :=
  (r_rows1 (List.cons (Prod.mk r_f4 List.nil) (List.cons (Prod.mk r_f5 r_bound0) (List.cons (Prod.mk r_f5 r_bound0) (List.cons (Prod.mk r_f4 r_ended) List.nil)))))
def r_pair4 : r_definition0 :=
  (r_descriptor (List.cons (Prod.mk r_passing.r_ByBorrow r_int_ty) (List.cons (Prod.mk r_passing.r_ByBorrow r_int_ty) List.nil)) (r_result.r_Scoped r_int_ty (r_origins.r_Default false)))
def r_both (x_r_main0 : (List r_node0)) : r_program2 :=
  (r_graphs (List.cons (Prod.mk r_pair4 4) List.nil) x_r_main0 (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt (r_access.r_Via 0 List.nil))) r_sink.r_Hand) List.nil))
def r_call2 : r_node0 :=
  (r_node0.r_Eval2 (r_expression0.r_Call0 0 (List.cons (r_argument0.r_Lend0 r_x12) (List.cons (r_argument0.r_Lend0 r_z2) List.nil))) (r_sink.r_BindScoped (r_sink.r_Store0 (r_access.r_Owner (Prod.mk 1 List.nil)) 1)))
def r_bound2 : (List r_lj) :=
  (List.cons (Prod.mk (r_child_of r_pair4 (List.cons (r_argument0.r_Lend0 r_x12) (List.cons (r_argument0.r_Lend0 r_z2) List.nil)) 1) (List.cons (r_job0.r_RetireLocal 1) List.nil)) List.nil)
def r_evidence6 : (List (List r_row8)) :=
  (List.cons (List.cons (Prod.mk (Prod.mk (Prod.mk 4 (r_entry_facts r_pair4)) List.nil) r_no_names) List.nil) List.nil)
def r_both_good : r_program2 :=
  (r_both (List.cons r_call2 (List.cons (r_node0.r_EndChild 2) (List.cons (r_put2 r_z2 3) (List.cons (r_read0 r_z2 r_sink.r_Give0) List.nil)))))
def r_both_bad : r_program2 :=
  (r_both (List.cons r_call2 (List.cons (r_put2 r_z2 2) (List.cons (r_node0.r_EndChild 3) (List.cons (r_read0 r_z2 r_sink.r_Give0) List.nil)))))
def r_plain_give : r_program2 :=
  (r_graphs (List.cons (Prod.mk r_copy0 4) List.nil) (List.cons r_call (List.cons (r_read0 r_y6 (r_sink.r_Store0 r_z2 2)) (List.cons (r_node0.r_EndChild 3) (List.cons (r_read0 r_z2 r_sink.r_Give0) List.nil)))) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt (r_access.r_Via 0 List.nil))) r_sink.r_Give0) List.nil))
def r_mutcopy : r_definition0 :=
  (r_descriptor (List.cons (Prod.mk r_passing.r_ByMut r_int_ty) List.nil) (r_result.r_Scoped r_int_ty (r_origins.r_Default false)))
def r_pair5 : (r_tree r_erased) :=
  (r_tree.r_Record r_int_ty r_int_ty)
def r_f6 : r_definition0 :=
  (r_descriptor (List.cons (Prod.mk r_passing.r_ByMut r_pair5) List.nil) (r_result.r_Owned r_int_ty))
def r_x13 : r_access :=
  (r_access.r_Owner (Prod.mk 0 List.nil))
def r_part (x_r_fs : r_path) : r_access :=
  (r_access.r_Via 0 x_r_fs)
def r_graphs0 (x_r_main0 : (List r_node0)) (x_r_callees : (List r_node0)) : r_program2 :=
  (r_program2.r_Program2 (List.cons (Prod.mk r_f6 4) List.nil) (fun x_r_pc => (match (r_ltb x_r_pc 4) with | true => (r_nth_error x_r_main0 x_r_pc) | false => (r_nth_error x_r_callees (r_sub x_r_pc 4)))) (fun _ => Option.none))
def r_main : (List r_node0) :=
  (List.cons (r_node0.r_Eval2 (r_expression0.r_Call0 0 (List.cons (r_argument0.r_Lend0 r_x13) List.nil)) r_sink.r_Give0) List.nil)
def r_put3 (x_r_fs : r_path) (x_r_z4 : r_z) (x_r_q : Nat) : r_node0 :=
  (r_node0.r_Perform0 (r_job0.r_Assign2 (r_part x_r_fs) (r_expr.r_Lit (r_int_val x_r_z4))) x_r_q)
def r_body5 (x_r_named_write : Bool) (x_r_touch : Bool) : (List r_node0) :=
  (List.cons (r_node0.r_Perform0 (r_job0.r_WatchAt 0 (r_part (List.cons r_field.r_Snd List.nil)) List.nil) 5) (List.cons (r_node0.r_Perform0 (r_job0.r_TouchAt 0) 6) (List.cons (r_put3 (match x_r_named_write with | true => (List.cons r_field.r_Snd List.nil) | false => (List.cons r_field.r_Fst List.nil)) (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XO (r_positive.r_XO r_positive.r_XH)))) 7) (List.cons (r_node0.r_Perform0 (r_job0.r_Last0 0) 8) (List.cons (match x_r_touch with | true => (r_node0.r_Perform0 (r_job0.r_TouchAt 0) 9) | false => (r_put3 (List.cons r_field.r_Snd List.nil) (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XI r_positive.r_XH))) 9)) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt (r_part (List.cons r_field.r_Fst List.nil)))) r_sink.r_Give0) List.nil))))))
def r_good1 : r_program2 :=
  (r_graphs0 r_main (r_body5 false false))
def r_named1 : r_snm :=
  (Prod.mk (Prod.mk (List.cons (Prod.mk 0 (r_sorigin.r_SLoan (r_src.r_Par 0 (List.cons r_field.r_Snd List.nil)))) List.nil) (List.cons (Prod.mk 0 List.nil) List.nil)) List.nil)
def r_g4 : (List (r_tree r_bit)) :=
  (r_entry_facts r_f6)
def r_callee_rows : (List r_row8) :=
  (List.cons (Prod.mk (Prod.mk (Prod.mk 4 r_g4) List.nil) r_no_names) (List.cons (Prod.mk (Prod.mk (Prod.mk 5 r_g4) List.nil) r_named1) (List.cons (Prod.mk (Prod.mk (Prod.mk 6 r_g4) List.nil) r_named1) (List.cons (Prod.mk (Prod.mk (Prod.mk 7 r_g4) List.nil) r_named1) (List.cons (Prod.mk (Prod.mk (Prod.mk 8 r_g4) List.nil) r_no_names) (List.cons (Prod.mk (Prod.mk (Prod.mk 9 r_g4) List.nil) r_no_names) List.nil))))))
def r_f7 : r_facts :=
  (List.cons (r_mark true r_pair5) List.nil)
def r_store3 : r_store :=
  (List.cons (r_occupied (r_tree.r_Record (r_int_val (r_z.r_Zpos (r_positive.r_XI r_positive.r_XH))) (r_int_val (r_z.r_Zpos (r_positive.r_XO (r_positive.r_XO r_positive.r_XH)))))) List.nil)
def r_main_rows7 : (List r_row8) :=
  (List.cons (Prod.mk (Prod.mk (Prod.mk 0 r_f7) List.nil) r_no_names) List.nil)
def r_v0 (x_r_gr : r_program2) (x_r_ev : (List (List r_row8))) : Bool :=
  (r_validate11 x_r_gr (fun _ => Option.none) (fun _ => Option.none) List.nil x_r_ev 0 r_f7 r_main_rows7 r_int_ty r_f7)
def r_late0 : r_program2 :=
  (r_graphs0 r_main (r_body5 true false))
def r_stale2 : r_program2 :=
  (r_graphs0 r_main (r_body5 false true))
def r_g2 : r_program2 :=
  (r_program2.r_Program2 (List.cons (Prod.mk (r_definition0.r_Def0 List.nil (r_result.r_Owned (r_tree.r_Unit Unit.unit)) (List.cons (r_tree.r_Int Unit.unit) (List.cons (r_tree.r_Unit Unit.unit) (List.cons (r_tree.r_Int Unit.unit) List.nil))) r_statement0.r_Skip0 (r_tail0.r_ReturnOwned0 (r_expression0.r_Atom0 (r_expr.r_Lit r_unit_val)))) 1) (List.cons (Prod.mk (r_definition0.r_Def0 List.nil (r_result.r_Owned (r_tree.r_Int Unit.unit)) List.nil r_statement0.r_Skip0 (r_tail0.r_ReturnOwned0 (r_expression0.r_Atom0 (r_expr.r_Lit r_unit_val)))) 10) List.nil)) (fun x_r_pc => (r_nth_error (List.cons (r_node0.r_Eval2 (r_expression0.r_Call0 0 List.nil) r_sink.r_Give0) (List.cons (r_node0.r_Open r_boundary.r_Block 2) (List.cons (r_node0.r_Declare 2 3) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_tree.r_Int r_z.r_Z0))) (r_sink.r_Store0 (r_access.r_Owner (Prod.mk 2 List.nil)) 4)) (List.cons (r_node0.r_Declare 0 5) (List.cons (r_node0.r_Eval2 (r_expression0.r_Call0 1 List.nil) (r_sink.r_Store0 (r_access.r_Owner (Prod.mk 0 List.nil)) 6)) (List.cons (r_node0.r_Perform0 (r_job0.r_Watch 1 (Prod.mk 0 List.nil) List.nil) 7) (List.cons (r_node0.r_Defer0 (List.cons (r_job0.r_Inspect0 (r_expr.r_CopyInt (r_access.r_Owner (Prod.mk 0 List.nil)))) (List.cons (r_job0.r_Assign2 (r_access.r_Owner (Prod.mk 0 List.nil)) (r_expr.r_Lit (r_tree.r_Int r_z.r_Z0))) List.nil)) 8) (List.cons (r_node0.r_Defer0 (List.cons (r_job0.r_Touch 1) (List.cons (r_job0.r_Last0 1) List.nil)) 9) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_tree.r_Unit Unit.unit))) r_sink.r_Give0) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_tree.r_Int r_z.r_Z0))) r_sink.r_Give0) List.nil))))))))))) x_r_pc)) (fun x_r_pc => (match (r_nth_error (List.cons Option.none (List.cons Option.none (List.cons Option.none (List.cons Option.none (List.cons Option.none (List.cons Option.none (List.cons Option.none (List.cons Option.none (List.cons Option.none (List.cons Option.none (List.cons Option.none List.nil))))))))))) x_r_pc) with | (Option.some x_r_r1) => x_r_r1 | Option.none => Option.none)))
def r_g3 : r_program2 :=
  (r_program2.r_Program2 (List.cons (Prod.mk (r_definition0.r_Def0 List.nil (r_result.r_Owned (r_tree.r_Unit Unit.unit)) (List.cons (r_tree.r_Int Unit.unit) (List.cons (r_tree.r_Unit Unit.unit) (List.cons (r_tree.r_Int Unit.unit) List.nil))) r_statement0.r_Skip0 (r_tail0.r_ReturnOwned0 (r_expression0.r_Atom0 (r_expr.r_Lit r_unit_val)))) 1) (List.cons (Prod.mk (r_definition0.r_Def0 List.nil (r_result.r_Owned (r_tree.r_Int Unit.unit)) List.nil r_statement0.r_Skip0 (r_tail0.r_ReturnOwned0 (r_expression0.r_Atom0 (r_expr.r_Lit r_unit_val)))) 10) List.nil)) (fun x_r_pc => (r_nth_error (List.cons (r_node0.r_Eval2 (r_expression0.r_Call0 0 List.nil) r_sink.r_Give0) (List.cons (r_node0.r_Open r_boundary.r_Block 2) (List.cons (r_node0.r_Declare 2 3) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_tree.r_Int r_z.r_Z0))) (r_sink.r_Store0 (r_access.r_Owner (Prod.mk 2 List.nil)) 4)) (List.cons (r_node0.r_Declare 0 5) (List.cons (r_node0.r_Eval2 (r_expression0.r_Call0 1 List.nil) (r_sink.r_Store0 (r_access.r_Owner (Prod.mk 0 List.nil)) 6)) (List.cons (r_node0.r_Perform0 (r_job0.r_Watch 1 (Prod.mk 0 List.nil) List.nil) 7) (List.cons (r_node0.r_Defer0 (List.cons (r_job0.r_Touch 1) (List.cons (r_job0.r_Last0 1) List.nil)) 8) (List.cons (r_node0.r_Defer0 (List.cons (r_job0.r_Inspect0 (r_expr.r_CopyInt (r_access.r_Owner (Prod.mk 0 List.nil)))) (List.cons (r_job0.r_Assign2 (r_access.r_Owner (Prod.mk 0 List.nil)) (r_expr.r_Lit (r_tree.r_Int r_z.r_Z0))) List.nil)) 9) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_tree.r_Unit Unit.unit))) r_sink.r_Give0) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_tree.r_Int r_z.r_Z0))) r_sink.r_Give0) List.nil))))))))))) x_r_pc)) (fun x_r_pc => (match (r_nth_error (List.cons Option.none (List.cons Option.none (List.cons Option.none (List.cons Option.none (List.cons Option.none (List.cons Option.none (List.cons Option.none (List.cons Option.none (List.cons Option.none (List.cons Option.none (List.cons Option.none List.nil))))))))))) x_r_pc) with | (Option.some x_r_r1) => x_r_r1 | Option.none => Option.none)))
def r_g5 : r_program2 :=
  (r_program2.r_Program2 (List.cons (Prod.mk (r_definition0.r_Def0 List.nil (r_result.r_Owned (r_tree.r_Unit Unit.unit)) (List.cons (r_tree.r_Int Unit.unit) (List.cons (r_tree.r_Unit Unit.unit) List.nil)) r_statement0.r_Skip0 (r_tail0.r_ReturnOwned0 (r_expression0.r_Atom0 (r_expr.r_Lit r_unit_val)))) 1) (List.cons (Prod.mk (r_definition0.r_Def0 List.nil (r_result.r_Owned (r_tree.r_Int Unit.unit)) List.nil r_statement0.r_Skip0 (r_tail0.r_ReturnOwned0 (r_expression0.r_Atom0 (r_expr.r_Lit r_unit_val)))) 18) (List.cons (Prod.mk (r_definition0.r_Def0 (List.cons (Prod.mk r_passing.r_ByBorrow (r_tree.r_Int Unit.unit)) List.nil) (r_result.r_Owned (r_tree.r_Int Unit.unit)) List.nil r_statement0.r_Skip0 (r_tail0.r_ReturnOwned0 (r_expression0.r_Atom0 (r_expr.r_Lit r_unit_val)))) 19) (List.cons (Prod.mk (r_definition0.r_Def0 (List.cons (Prod.mk r_passing.r_ByTake (r_tree.r_Int Unit.unit)) (List.cons (Prod.mk r_passing.r_ByTake (r_tree.r_Int Unit.unit)) List.nil)) (r_result.r_Owned (r_tree.r_Int Unit.unit)) List.nil r_statement0.r_Skip0 (r_tail0.r_ReturnOwned0 (r_expression0.r_Atom0 (r_expr.r_Lit r_unit_val)))) 20) (List.cons (Prod.mk (r_definition0.r_Def0 (List.cons (Prod.mk r_passing.r_ByMut (r_tree.r_Int Unit.unit)) List.nil) (r_result.r_Owned (r_tree.r_Unit Unit.unit)) List.nil r_statement0.r_Skip0 (r_tail0.r_ReturnOwned0 (r_expression0.r_Atom0 (r_expr.r_Lit r_unit_val)))) 21) List.nil))))) (fun x_r_pc => (r_nth_error (List.cons (r_node0.r_Eval2 (r_expression0.r_Call0 0 List.nil) r_sink.r_Give0) (List.cons (r_node0.r_Open r_boundary.r_Block 2) (List.cons (r_node0.r_Declare 0 3) (List.cons (r_node0.r_Eval2 (r_expression0.r_Call0 1 List.nil) (r_sink.r_Store0 (r_access.r_Owner (Prod.mk 0 List.nil)) 4)) (List.cons (r_node0.r_Perform0 (r_job0.r_Watch 2 (Prod.mk 0 List.nil) List.nil) 5) (List.cons (r_node0.r_Open (r_boundary.r_Iter 5 5) 6) (List.cons (r_node0.r_Eval2 (r_expression0.r_Call0 3 (List.cons (r_argument0.r_TakeExpr (r_expression0.r_Call0 2 (List.cons (r_argument0.r_Lend0 (r_access.r_Owner (Prod.mk 0 List.nil))) List.nil))) (List.cons (r_argument0.r_TakeLiteral0 (r_tree.r_Int (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XO r_positive.r_XH))))) List.nil))) (r_sink.r_Test 7 14)) (List.cons (r_node0.r_Open r_boundary.r_Block 8) (List.cons (r_node0.r_Open r_boundary.r_Block 9) (List.cons (r_node0.r_Eval2 (r_expression0.r_Call0 2 (List.cons (r_argument0.r_Lend0 (r_access.r_Owner (Prod.mk 0 List.nil))) List.nil)) (r_sink.r_Ignore 10)) (List.cons (r_node0.r_FallTo0 11) (List.cons (r_node0.r_Eval2 (r_expression0.r_Call0 4 (List.cons (r_argument0.r_Lend0 (r_access.r_Owner (Prod.mk 0 List.nil))) List.nil)) (r_sink.r_Ignore 12)) (List.cons (r_node0.r_FallTo0 13) (List.cons r_node0.r_Continue0 (List.cons (r_node0.r_FallTo0 15) (List.cons (r_node0.r_Perform0 (r_job0.r_Last0 2) 16) (List.cons (r_node0.r_Perform0 (r_job0.r_Last0 2) 17) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_tree.r_Unit Unit.unit))) r_sink.r_Give0) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_tree.r_Int r_z.r_Z0))) r_sink.r_Give0) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_tree.r_Int r_z.r_Z0))) r_sink.r_Give0) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_tree.r_Int r_z.r_Z0))) r_sink.r_Give0) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_tree.r_Unit Unit.unit))) r_sink.r_Give0) List.nil)))))))))))))))))))))) x_r_pc)) (fun x_r_pc => (match (r_nth_error (List.cons Option.none (List.cons Option.none (List.cons Option.none (List.cons Option.none (List.cons Option.none (List.cons Option.none (List.cons Option.none (List.cons Option.none (List.cons Option.none (List.cons Option.none (List.cons Option.none (List.cons Option.none (List.cons Option.none (List.cons Option.none (List.cons Option.none (List.cons Option.none (List.cons Option.none (List.cons Option.none (List.cons Option.none (List.cons Option.none (List.cons Option.none (List.cons Option.none List.nil)))))))))))))))))))))) x_r_pc) with | (Option.some x_r_r1) => x_r_r1 | Option.none => Option.none)))
def r_ifc0 : r_iface := (fun _ => Option.none)
def r_own0 (_ : Nat) : (Option (Prod Nat Nat)) :=
  Option.none
def r_ph : (List (Prod r_definition0 Nat)) :=
  List.nil
def r_evidence7 : (List (List r_row8)) :=
  (List.cons (List.cons (Prod.mk (Prod.mk (Prod.mk 1 (List.cons (r_tree.r_Int false) (List.cons (r_tree.r_Unit false) List.nil))) List.nil) (Prod.mk (Prod.mk List.nil List.nil) List.nil)) (List.cons (Prod.mk (Prod.mk (Prod.mk 2 (List.cons (r_tree.r_Int false) (List.cons (r_tree.r_Unit false) List.nil))) (List.cons (Prod.mk (r_level.r_LOpen r_boundary.r_Block) List.nil) List.nil)) (Prod.mk (Prod.mk List.nil List.nil) List.nil)) (List.cons (Prod.mk (Prod.mk (Prod.mk 3 (List.cons (r_tree.r_Int false) (List.cons (r_tree.r_Unit false) List.nil))) (List.cons (Prod.mk (r_level.r_LOpen r_boundary.r_Block) (List.cons (r_job0.r_RetireLocal 0) List.nil)) List.nil)) (Prod.mk (Prod.mk List.nil List.nil) List.nil)) (List.cons (Prod.mk (Prod.mk (Prod.mk 4 (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Unit false) List.nil))) (List.cons (Prod.mk (r_level.r_LOpen r_boundary.r_Block) (List.cons (r_job0.r_RetireLocal 0) List.nil)) List.nil)) (Prod.mk (Prod.mk List.nil List.nil) List.nil)) (List.cons (Prod.mk (Prod.mk (Prod.mk 5 (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Unit false) List.nil))) (List.cons (Prod.mk (r_level.r_LOpen r_boundary.r_Block) (List.cons (r_job0.r_RetireLocal 0) List.nil)) List.nil)) (Prod.mk (Prod.mk (List.cons (Prod.mk 2 (r_sorigin.r_SLoan (r_src.r_Loc (Prod.mk 0 List.nil)))) List.nil) (List.cons (Prod.mk 2 List.nil) List.nil)) List.nil)) (List.cons (Prod.mk (Prod.mk (Prod.mk 6 (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Unit false) List.nil))) (List.cons (Prod.mk (r_level.r_LOpen (r_boundary.r_Iter 5 5)) List.nil) (List.cons (Prod.mk (r_level.r_LOpen r_boundary.r_Block) (List.cons (r_job0.r_RetireLocal 0) List.nil)) List.nil))) (Prod.mk (Prod.mk (List.cons (Prod.mk 2 (r_sorigin.r_SLoan (r_src.r_Loc (Prod.mk 0 List.nil)))) List.nil) (List.cons (Prod.mk 2 List.nil) List.nil)) List.nil)) (List.cons (Prod.mk (Prod.mk (Prod.mk 7 (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Unit false) List.nil))) (List.cons (Prod.mk (r_level.r_LOpen (r_boundary.r_Iter 5 5)) List.nil) (List.cons (Prod.mk (r_level.r_LOpen r_boundary.r_Block) (List.cons (r_job0.r_RetireLocal 0) List.nil)) List.nil))) (Prod.mk (Prod.mk (List.cons (Prod.mk 2 (r_sorigin.r_SLoan (r_src.r_Loc (Prod.mk 0 List.nil)))) List.nil) (List.cons (Prod.mk 2 List.nil) List.nil)) List.nil)) (List.cons (Prod.mk (Prod.mk (Prod.mk 14 (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Unit false) List.nil))) (List.cons (Prod.mk (r_level.r_LOpen (r_boundary.r_Iter 5 5)) List.nil) (List.cons (Prod.mk (r_level.r_LOpen r_boundary.r_Block) (List.cons (r_job0.r_RetireLocal 0) List.nil)) List.nil))) (Prod.mk (Prod.mk (List.cons (Prod.mk 2 (r_sorigin.r_SLoan (r_src.r_Loc (Prod.mk 0 List.nil)))) List.nil) (List.cons (Prod.mk 2 List.nil) List.nil)) List.nil)) (List.cons (Prod.mk (Prod.mk (Prod.mk 8 (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Unit false) List.nil))) (List.cons (Prod.mk (r_level.r_LOpen r_boundary.r_Block) List.nil) (List.cons (Prod.mk (r_level.r_LOpen (r_boundary.r_Iter 5 5)) List.nil) (List.cons (Prod.mk (r_level.r_LOpen r_boundary.r_Block) (List.cons (r_job0.r_RetireLocal 0) List.nil)) List.nil)))) (Prod.mk (Prod.mk (List.cons (Prod.mk 2 (r_sorigin.r_SLoan (r_src.r_Loc (Prod.mk 0 List.nil)))) List.nil) (List.cons (Prod.mk 2 List.nil) List.nil)) List.nil)) (List.cons (Prod.mk (Prod.mk (Prod.mk 15 (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Unit false) List.nil))) (List.cons (Prod.mk (r_level.r_LOpen r_boundary.r_Block) (List.cons (r_job0.r_RetireLocal 0) List.nil)) List.nil)) (Prod.mk (Prod.mk (List.cons (Prod.mk 2 (r_sorigin.r_SLoan (r_src.r_Loc (Prod.mk 0 List.nil)))) List.nil) (List.cons (Prod.mk 2 List.nil) List.nil)) List.nil)) (List.cons (Prod.mk (Prod.mk (Prod.mk 9 (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Unit false) List.nil))) (List.cons (Prod.mk (r_level.r_LOpen r_boundary.r_Block) List.nil) (List.cons (Prod.mk (r_level.r_LOpen r_boundary.r_Block) List.nil) (List.cons (Prod.mk (r_level.r_LOpen (r_boundary.r_Iter 5 5)) List.nil) (List.cons (Prod.mk (r_level.r_LOpen r_boundary.r_Block) (List.cons (r_job0.r_RetireLocal 0) List.nil)) List.nil))))) (Prod.mk (Prod.mk (List.cons (Prod.mk 2 (r_sorigin.r_SLoan (r_src.r_Loc (Prod.mk 0 List.nil)))) List.nil) (List.cons (Prod.mk 2 List.nil) List.nil)) List.nil)) (List.cons (Prod.mk (Prod.mk (Prod.mk 16 (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Unit false) List.nil))) (List.cons (Prod.mk (r_level.r_LOpen r_boundary.r_Block) (List.cons (r_job0.r_RetireLocal 0) List.nil)) List.nil)) (Prod.mk (Prod.mk List.nil List.nil) List.nil)) (List.cons (Prod.mk (Prod.mk (Prod.mk 10 (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Unit false) List.nil))) (List.cons (Prod.mk (r_level.r_LOpen r_boundary.r_Block) List.nil) (List.cons (Prod.mk (r_level.r_LOpen r_boundary.r_Block) List.nil) (List.cons (Prod.mk (r_level.r_LOpen (r_boundary.r_Iter 5 5)) List.nil) (List.cons (Prod.mk (r_level.r_LOpen r_boundary.r_Block) (List.cons (r_job0.r_RetireLocal 0) List.nil)) List.nil))))) (Prod.mk (Prod.mk (List.cons (Prod.mk 2 (r_sorigin.r_SLoan (r_src.r_Loc (Prod.mk 0 List.nil)))) List.nil) (List.cons (Prod.mk 2 List.nil) List.nil)) List.nil)) (List.cons (Prod.mk (Prod.mk (Prod.mk 17 (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Unit false) List.nil))) (List.cons (Prod.mk (r_level.r_LOpen r_boundary.r_Block) (List.cons (r_job0.r_RetireLocal 0) List.nil)) List.nil)) (Prod.mk (Prod.mk List.nil List.nil) List.nil)) (List.cons (Prod.mk (Prod.mk (Prod.mk 11 (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Unit false) List.nil))) (List.cons (Prod.mk (r_level.r_LOpen r_boundary.r_Block) List.nil) (List.cons (Prod.mk (r_level.r_LOpen (r_boundary.r_Iter 5 5)) List.nil) (List.cons (Prod.mk (r_level.r_LOpen r_boundary.r_Block) (List.cons (r_job0.r_RetireLocal 0) List.nil)) List.nil)))) (Prod.mk (Prod.mk (List.cons (Prod.mk 2 (r_sorigin.r_SLoan (r_src.r_Loc (Prod.mk 0 List.nil)))) List.nil) (List.cons (Prod.mk 2 List.nil) List.nil)) List.nil)) List.nil))))))))))))))) (List.cons (List.cons (Prod.mk (Prod.mk (Prod.mk 18 List.nil) List.nil) (Prod.mk (Prod.mk List.nil List.nil) List.nil)) List.nil) (List.cons (List.cons (Prod.mk (Prod.mk (Prod.mk 19 (List.cons (r_tree.r_Int false) List.nil)) List.nil) (Prod.mk (Prod.mk List.nil List.nil) List.nil)) List.nil) (List.cons (List.cons (Prod.mk (Prod.mk (Prod.mk 20 (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Int true) List.nil))) List.nil) (Prod.mk (Prod.mk List.nil List.nil) List.nil)) List.nil) (List.cons (List.cons (Prod.mk (Prod.mk (Prod.mk 21 (List.cons (r_tree.r_Int false) List.nil)) List.nil) (Prod.mk (Prod.mk List.nil List.nil) List.nil)) List.nil) List.nil)))))
def r_main_rows8 : (List r_row8) :=
  (List.cons (Prod.mk (Prod.mk (Prod.mk 0 List.nil) List.nil) (Prod.mk (Prod.mk List.nil List.nil) List.nil)) List.nil)
def r_start5 : r_facts :=
  List.nil
def r_result1 : r_ty :=
  (r_tree.r_Unit Unit.unit)
def r_after0 : r_facts :=
  List.nil
def r_run4 (x_r_g6 : r_program2) : (Option (r_outcome4 r_control2)) :=
  (r_observe1 r_never (r_decode x_r_g6) 400 (r_start4 0) List.nil List.nil)
def r_literal (x_r_z4 : r_z) : r_node0 :=
  (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_int_val x_r_z4))) r_sink.r_Give0)
def r_comparison_entry : (Option Nat) :=
  (r_option_map r_snd (r_nth_error (match r_g5 with | (r_program2.r_Program2 x_r_functions _ _) => x_r_functions) 3))
def r_with_result (x_r_z4 : r_z) : r_program2 :=
  (match r_comparison_entry with | (Option.some x_r_entry) => (r_program2.r_Program2 (match r_g5 with | (r_program2.r_Program2 x_r_functions _ _) => x_r_functions) (fun x_r_pc => (match (r_eqb0 x_r_pc x_r_entry) with | true => (Option.some (r_literal x_r_z4)) | false => (match r_g5 with | (r_program2.r_Program2 _ x_r_code0 _) => (x_r_code0 x_r_pc)))) (match r_g5 with | (r_program2.r_Program2 _ _ x_r_receive) => x_r_receive)) | Option.none => r_g5)
inductive r_comparison_case  (x_r_A : Type) : Type where
  | r_CompareCase : x_r_A → x_r_A → (r_comparison_case x_r_A)
def r_cleanup_entry : (Option Nat) :=
  r_comparison_entry
def r_cleanup_printed_graph : r_program2 :=
  r_g5
def r_cleanup_code (x_r_pc : Nat) : (Option r_node0) :=
  (match r_g5 with | (r_program2.r_Program2 _ x_r_code0 _) => (x_r_code0 x_r_pc))
def r_cleanup_literal : (r_z → r_node0) :=
  r_literal
def r_cleanup_entered (x_r_z4 : r_z) : (Option (r_outcome4 r_control2)) :=
  (r_run4 (r_with_result x_r_z4))
def r_cleanup_rejected (x_r_z4 : r_z) : Bool :=
  (r_validate10 (r_with_result x_r_z4) r_ifc0 r_own0 r_ph r_evidence7 0 r_start5 r_main_rows8 r_result1 r_after0)
def r_copy1 : r_definition0 :=
  (r_descriptor (List.cons (Prod.mk r_passing.r_ByBorrow r_int_ty) List.nil) (r_result.r_Scoped r_int_ty (r_origins.r_Default false)))
def r_x14 : r_access :=
  (r_access.r_Owner (Prod.mk 0 List.nil))
def r_y7 : r_access :=
  (r_access.r_Owner (Prod.mk 1 List.nil))
def r_z3 : r_access :=
  (r_access.r_Owner (Prod.mk 2 List.nil))
def r_graphs1 (x_r_fs : (List (Prod r_definition0 Nat))) (x_r_main0 : (List r_node0)) (x_r_callees : (List r_node0)) : r_program2 :=
  (r_program2.r_Program2 x_r_fs (fun x_r_pc => (match (r_ltb x_r_pc 4) with | true => (r_nth_error x_r_main0 x_r_pc) | false => (r_nth_error x_r_callees (r_sub x_r_pc 4)))) (fun _ => Option.none))
def r_graph14 (x_r_main0 : (List r_node0)) : r_program2 :=
  (r_graphs1 (List.cons (Prod.mk r_copy1 4) List.nil) x_r_main0 (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt (r_access.r_Via 0 List.nil))) r_sink.r_Hand) List.nil))
def r_bind_to0 (x_r_slot0 : Nat) : r_node0 :=
  (r_node0.r_Eval2 (r_expression0.r_Call0 0 (List.cons (r_argument0.r_Lend0 r_x14) List.nil)) (r_sink.r_BindScoped (r_sink.r_Store0 (r_access.r_Owner (Prod.mk x_r_slot0 List.nil)) 1)))
def r_call1 : r_node0 :=
  (r_bind_to0 1)
def r_read1 (x_r_a0 : r_access) (x_r_dst : r_sink) : r_node0 :=
  (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt x_r_a0)) x_r_dst)
def r_put4 (x_r_a0 : r_access) (x_r_q : Nat) : r_node0 :=
  (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Lit (r_int_val (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XO (r_positive.r_XO r_positive.r_XH))))))) (r_sink.r_Store0 x_r_a0 x_r_q))
def r_good2 : r_program2 :=
  (r_graph14 (List.cons r_call1 (List.cons (r_read1 r_y7 (r_sink.r_Store0 r_z3 2)) (List.cons (r_node0.r_EndChild 3) (List.cons (r_read1 r_z3 r_sink.r_Give0) List.nil)))))
def r_f8 : r_facts :=
  (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Int false) (List.cons (r_tree.r_Int true) List.nil)))
def r_f9 : r_facts :=
  (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Int true) (List.cons (r_tree.r_Int true) List.nil)))
def r_store4 (x_r_a0 : r_z) : r_store :=
  (List.cons (r_occupied (r_int_val x_r_a0)) (List.cons (r_empty_cells r_int_ty) (List.cons (r_occupied (r_int_val r_z.r_Z0)) List.nil)))
def r_final (x_r_a0 : r_z) : r_store :=
  (List.cons (r_occupied (r_int_val x_r_a0)) (List.cons (r_empty_cells r_int_ty) (List.cons (r_occupied (r_int_val x_r_a0)) List.nil)))
def r_child_of0 (x_r_d2 : r_definition0) (x_r_args3 : (List r_argument0)) (x_r_slot0 : Nat) : r_level :=
  (match (r_sym_reserve3 (r_main_d r_int_ty) List.nil true List.nil (match x_r_d2 with | (r_definition0.r_Def0 x_r_parameters _ _ _ _) => x_r_parameters) (r_map r_plain1 x_r_args3)) with | (Option.some x_r_p3) => (match x_r_p3 with | (Prod.mk _ x_r_l0) => (match x_r_l0 with | List.nil => r_level.r_LHidden | (List.cons x_r_o x_r_rest) => (match x_r_o with | (Option.some x_r_p4) => (match x_r_p4 with | (Prod.mk x_r_p5 x_r_chn) => (match x_r_p5 with | (Prod.mk _ x_r_sn) => (r_level.r_LChild r_mode.r_Shared (r_sext x_r_sn List.nil) x_r_chn (List.cons (r_pin x_r_slot0) (List.cons (Prod.mk r_mode.r_Shared x_r_sn) (r_map (fun x_r_r1 => (match x_r_r1 with | (Option.some x_r_y8) => (match x_r_y8 with | (Prod.mk x_r_y9 _) => (match x_r_y9 with | (Prod.mk _ x_r_s0) => (Prod.mk r_mode.r_Shared x_r_s0))) | Option.none => (Prod.mk r_mode.r_Shared x_r_sn))) x_r_rest)))))) | Option.none => r_level.r_LHidden))) | Option.none => r_level.r_LHidden)
def r_bound1 : (List r_lj) :=
  (List.cons (Prod.mk (r_child_of0 r_copy1 (List.cons (r_argument0.r_Lend0 r_x14) List.nil) 1) (List.cons (r_job0.r_RetireLocal 1) List.nil)) List.nil)
def r_ended0 : (List r_lj) :=
  (List.cons (Prod.mk r_level.r_LHidden List.nil) List.nil)
def r_evidence8 : (List (List r_row8)) :=
  (List.cons (List.cons (Prod.mk (Prod.mk (Prod.mk 4 (r_entry_facts r_copy1)) List.nil) r_no_names) List.nil) List.nil)
def r_rows2 (x_r_rs : (List (Prod r_facts (List r_lj)))) : (List r_row8) :=
  (r_map (fun x_r_pat => (match x_r_pat with | (Prod.mk x_r_n0 x_r_y8) => (match x_r_y8 with | (Prod.mk x_r_g6 x_r_ls) => (Prod.mk (Prod.mk (Prod.mk x_r_n0 x_r_g6) x_r_ls) r_no_names)))) (r_combine (r_seq 0 (r_length x_r_rs)) x_r_rs))
def r_main_rows9 : (List r_row8) :=
  (r_rows2 (List.cons (Prod.mk r_f8 List.nil) (List.cons (Prod.mk r_f9 r_bound1) (List.cons (Prod.mk r_f9 r_bound1) (List.cons (Prod.mk r_f8 r_ended0) List.nil)))))
def r_v11r0 (x_r_gr : r_program2) (x_r_ev : (List (List r_row8))) (x_r_rs : (List r_row8)) : Bool :=
  (r_validate11 x_r_gr (fun _ => Option.none) (fun _ => Option.none) List.nil x_r_ev 0 r_f8 x_r_rs r_int_ty r_f8)
def r_v1 (x_r_gr : r_program2) (x_r_rs : (List r_row8)) : Bool :=
  (r_v11r0 x_r_gr r_evidence8 x_r_rs)
def r_late1 : r_program2 :=
  (r_graph14 (List.cons r_call1 (List.cons (r_node0.r_EndChild 2) (List.cons (r_put4 r_x14 3) (List.cons (r_read1 r_y7 r_sink.r_Give0) List.nil)))))
def r_leave1 : r_program2 :=
  (r_graph14 (List.cons r_call1 (List.cons (r_node0.r_FallTo0 2) (List.cons (r_read1 r_x14 r_sink.r_Give0) List.nil))))
def r_via1 : r_program2 :=
  (r_graph14 (List.cons r_call1 (List.cons (r_node0.r_EndChild 2) (List.cons (r_read1 (r_access.r_Via 0 List.nil) (r_sink.r_Store0 r_z3 3)) (List.cons (r_read1 r_z3 r_sink.r_Give0) List.nil)))))
def r_esc0 : r_program2 :=
  (r_graph14 (List.cons (r_node0.r_Eval2 (r_expression0.r_Call0 0 (List.cons (r_argument0.r_Lend0 r_x14) List.nil)) (r_sink.r_BindScoped r_sink.r_Give0)) (List.cons (r_read1 r_z3 r_sink.r_Give0) List.nil)))
def r_stale3 : r_program2 :=
  (r_graph14 (List.cons (r_bind_to0 2) (List.cons (r_node0.r_EndChild 2) (List.cons (r_put4 r_z3 3) (List.cons (r_read1 r_x14 r_sink.r_Give0) List.nil)))))
def r_onto0 : r_program2 :=
  (r_graph14 (List.cons (r_bind_to0 0) (List.cons (r_node0.r_EndChild 2) (List.cons (r_put4 r_x14 3) (List.cons (r_read1 r_x14 r_sink.r_Give0) List.nil)))))
def r_inside1 (x_r_n0 : r_node0) : r_program2 :=
  (r_graph14 (List.cons r_call1 (List.cons x_r_n0 (List.cons (r_node0.r_EndChild 3) (List.cons (r_read1 r_z3 r_sink.r_Give0) List.nil)))))
def r_lend_origin0 : r_program2 :=
  (r_inside1 (r_node0.r_Borrow2 r_mode.r_Exclusive r_x14 2))
def r_move_origin0 : r_program2 :=
  (r_inside1 (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Move (Prod.mk 0 List.nil))) (r_sink.r_Store0 r_z3 2)))
def r_write_bound0 : r_program2 :=
  (r_inside1 (r_put4 r_y7 2))
def r_move_bound0 : r_program2 :=
  (r_inside1 (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_Move (Prod.mk 1 List.nil))) (r_sink.r_Store0 r_z3 2)))
def r_inside_rows0 : (List r_row8) :=
  (r_rows2 (List.cons (Prod.mk r_f8 List.nil) (List.cons (Prod.mk r_f9 r_bound1) (List.cons (Prod.mk r_f9 r_bound1) (List.cons (Prod.mk r_f8 r_ended0) List.nil)))))
def r_pair6 : r_definition0 :=
  (r_descriptor (List.cons (Prod.mk r_passing.r_ByBorrow r_int_ty) (List.cons (Prod.mk r_passing.r_ByBorrow r_int_ty) List.nil)) (r_result.r_Scoped r_int_ty (r_origins.r_Default false)))
def r_both0 (x_r_main0 : (List r_node0)) : r_program2 :=
  (r_graphs1 (List.cons (Prod.mk r_pair6 4) List.nil) x_r_main0 (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt (r_access.r_Via 0 List.nil))) r_sink.r_Hand) List.nil))
def r_call3 : r_node0 :=
  (r_node0.r_Eval2 (r_expression0.r_Call0 0 (List.cons (r_argument0.r_Lend0 r_x14) (List.cons (r_argument0.r_Lend0 r_z3) List.nil))) (r_sink.r_BindScoped (r_sink.r_Store0 (r_access.r_Owner (Prod.mk 1 List.nil)) 1)))
def r_bound3 : (List r_lj) :=
  (List.cons (Prod.mk (r_child_of0 r_pair6 (List.cons (r_argument0.r_Lend0 r_x14) (List.cons (r_argument0.r_Lend0 r_z3) List.nil)) 1) (List.cons (r_job0.r_RetireLocal 1) List.nil)) List.nil)
def r_evidence9 : (List (List r_row8)) :=
  (List.cons (List.cons (Prod.mk (Prod.mk (Prod.mk 4 (r_entry_facts r_pair6)) List.nil) r_no_names) List.nil) List.nil)
def r_both_good0 : r_program2 :=
  (r_both0 (List.cons r_call3 (List.cons (r_node0.r_EndChild 2) (List.cons (r_put4 r_z3 3) (List.cons (r_read1 r_z3 r_sink.r_Give0) List.nil)))))
def r_both_bad0 : r_program2 :=
  (r_both0 (List.cons r_call3 (List.cons (r_put4 r_z3 2) (List.cons (r_node0.r_EndChild 3) (List.cons (r_read1 r_z3 r_sink.r_Give0) List.nil)))))
def r_plain_give0 : r_program2 :=
  (r_graphs1 (List.cons (Prod.mk r_copy1 4) List.nil) (List.cons r_call1 (List.cons (r_read1 r_y7 (r_sink.r_Store0 r_z3 2)) (List.cons (r_node0.r_EndChild 3) (List.cons (r_read1 r_z3 r_sink.r_Give0) List.nil)))) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt (r_access.r_Via 0 List.nil))) r_sink.r_Give0) List.nil))
def r_cleanup (x_r_k0 : r_sink) : (List r_node0) :=
  (List.cons (r_node0.r_Open r_boundary.r_Block 5) (List.cons (r_node0.r_Defer0 (List.cons (r_job0.r_Assign2 (r_access.r_Via 0 List.nil) (r_expr.r_Lit (r_int_val (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XO r_positive.r_XH)))))) List.nil) 6) (List.cons (r_node0.r_Eval2 (r_expression0.r_Atom0 (r_expr.r_CopyInt (r_access.r_Via 0 List.nil))) x_r_k0) List.nil)))
def r_mutcopy0 : r_definition0 :=
  (r_descriptor (List.cons (Prod.mk r_passing.r_ByMut r_int_ty) List.nil) (r_result.r_Scoped r_int_ty (r_origins.r_Default false)))
def r_handoff_run_lhs (x_r_a0 : r_z) : (Option (r_outcome4 r_control2)) :=
  (r_run1 r_good2 r_never (r_store4 x_r_a0))
def r_handoff_run_rhs (x_r_a0 : r_z) : (Option (r_outcome4 r_control2)) :=
  (Option.some (r_outcome4.r_Done4 (r_int_val x_r_a0) (r_final x_r_a0) List.nil))
def r_handoff_eval (x_r_gr : r_program2) (x_r_a0 : r_z) : (Option (r_outcome4 r_control2)) :=
  (r_run1 x_r_gr r_never (r_store4 x_r_a0))
def r_handoff_two_rhs (x_r_a0 : r_z) : (Option (r_outcome4 r_control2)) :=
  (Option.some (r_outcome4.r_Done4 (r_int_val (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XO (r_positive.r_XO r_positive.r_XH))))) (List.cons (r_occupied (r_int_val x_r_a0)) (List.cons (r_empty_cells r_int_ty) (List.cons (r_occupied (r_int_val (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XO (r_positive.r_XO r_positive.r_XH)))))) List.nil))) List.nil))
def r_handoff_frozen_hand : r_program2 :=
  (r_graphs1 (List.cons (Prod.mk r_mutcopy0 4) List.nil) (List.cons r_call1 (List.cons (r_read1 r_y7 (r_sink.r_Store0 r_z3 2)) (List.cons (r_node0.r_EndChild 3) (List.cons (r_read1 r_z3 r_sink.r_Give0) List.nil)))) (r_cleanup r_sink.r_Hand))
def r_handoff_frozen_give : r_program2 :=
  (r_graphs1 (List.cons (Prod.mk r_mutcopy0 4) List.nil) (List.cons r_call1 (List.cons (r_read1 r_y7 (r_sink.r_Store0 r_z3 2)) (List.cons (r_node0.r_EndChild 3) (List.cons (r_read1 r_z3 r_sink.r_Give0) List.nil)))) (r_cleanup r_sink.r_Give0))
def r_handoff_both_good : r_program2 :=
  r_both_good0
def r_handoff_late : r_program2 :=
  r_late1
def r_handoff_leave : r_program2 :=
  r_leave1
def r_handoff_via : r_program2 :=
  r_via1
def r_handoff_esc : r_program2 :=
  r_esc0
def r_handoff_onto : r_program2 :=
  r_onto0
def r_handoff_lend_origin : r_program2 :=
  r_lend_origin0
def r_handoff_move_origin : r_program2 :=
  r_move_origin0
def r_handoff_write_bound : r_program2 :=
  r_write_bound0
def r_handoff_move_bound : r_program2 :=
  r_move_bound0
def r_handoff_both_bad : r_program2 :=
  r_both_bad0
def r_handoff_plain_give : r_program2 :=
  r_plain_give0
end Machine
