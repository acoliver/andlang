-- Generated from the Rocq extraction by formal/lean/transfer.
import Std

namespace Validator
set_option linter.unusedVariables false
set_option maxRecDepth 8192
set_option maxHeartbeats 2000000

def r_negb (x_r_b : Bool) : Bool :=
  (match x_r_b with | true => false | false => true)
def r_option_map {A1 : Type} {A2 : Type} (x_r_f0 : (A1 → A2)) (x_r_o : (Option A1)) : (Option A2) :=
  (match x_r_o with | (Option.some x_r_a) => (Option.some (x_r_f0 x_r_a)) | Option.none => Option.none)
def r_fst {A1 : Type} {A2 : Type} (x_r_p : (Prod A1 A2)) : A1 :=
  (match x_r_p with | (Prod.mk x_r_x _) => x_r_x)
def r_snd {A1 : Type} {A2 : Type} (x_r_p : (Prod A1 A2)) : A2 :=
  (match x_r_p with | (Prod.mk _ x_r_y) => x_r_y)
def r_length {A1 : Type} (x_r_l : (List A1)) : Nat :=
  (match x_r_l with | List.nil => 0 | (List.cons _ x_r_l') => (Nat.add (r_length x_r_l') 1))
def r_app {A1 : Type} (x_r_l : (List A1)) (x_r_m : (List A1)) : (List A1) :=
  (match x_r_l with | List.nil => x_r_m | (List.cons x_r_a x_r_l1) => (List.cons x_r_a (r_app x_r_l1 x_r_m)))
inductive r_comparison  : Type where
  | r_Eq : r_comparison
  | r_Lt : r_comparison
  | r_Gt : r_comparison
def r_compOpp (x_r_r : r_comparison) : r_comparison :=
  (match x_r_r with | r_comparison.r_Eq => r_comparison.r_Eq | r_comparison.r_Lt => r_comparison.r_Gt | r_comparison.r_Gt => r_comparison.r_Lt)
def r_add (x_r_n0 : Nat) (x_r_m : Nat) : Nat :=
  (match x_r_n0 with | Nat.zero => x_r_m | (Nat.succ x_r_p) => (Nat.add (r_add x_r_p x_r_m) 1))
def r_eqb (x_r_b1 : Bool) (x_r_b2 : Bool) : Bool :=
  (match x_r_b1 with | true => x_r_b2 | false => (match x_r_b2 with | true => false | false => true))
def r_eqb0 (x_r_n0 : Nat) (x_r_m : Nat) : Bool :=
  (match x_r_n0 with | Nat.zero => (match x_r_m with | Nat.zero => true | (Nat.succ _) => false) | (Nat.succ x_r_n') => (match x_r_m with | Nat.zero => false | (Nat.succ x_r_m') => (r_eqb0 x_r_n' x_r_m')))
def r_leb (x_r_n0 : Nat) (x_r_m : Nat) : Bool :=
  (match x_r_n0 with | Nat.zero => true | (Nat.succ x_r_n') => (match x_r_m with | Nat.zero => false | (Nat.succ x_r_m') => (r_leb x_r_n' x_r_m')))
def r_ltb (x_r_n0 : Nat) (x_r_m : Nat) : Bool :=
  (r_leb (Nat.add x_r_n0 1) x_r_m)
def r_map {A1 : Type} {A2 : Type} (x_r_f0 : (A1 → A2)) (x_r_l : (List A1)) : (List A2) :=
  (match x_r_l with | List.nil => List.nil | (List.cons x_r_a x_r_l0) => (List.cons (x_r_f0 x_r_a) (r_map x_r_f0 x_r_l0)))
def r_seq (localPort_start_0 : Nat) (x_r_len : Nat) : (List Nat) :=
  (match x_r_len with | Nat.zero => List.nil | (Nat.succ x_r_len0) => (List.cons localPort_start_0 (r_seq (Nat.add localPort_start_0 1) x_r_len0)))
def r_nth_error {A1 : Type} (x_r_l : (List A1)) (x_r_n0 : Nat) : (Option A1) :=
  (match x_r_n0 with | Nat.zero => (match x_r_l with | List.nil => Option.none | (List.cons x_r_x _) => (Option.some x_r_x)) | (Nat.succ x_r_n1) => (match x_r_l with | List.nil => Option.none | (List.cons _ x_r_l') => (r_nth_error x_r_l' x_r_n1)))
def r_rev {A1 : Type} (x_r_l : (List A1)) : (List A1) :=
  (match x_r_l with | List.nil => List.nil | (List.cons x_r_x x_r_l') => (r_app (r_rev x_r_l') (List.cons x_r_x List.nil)))
def r_concat {A1 : Type} (x_r_l : (List (List A1))) : (List A1) :=
  (match x_r_l with | List.nil => List.nil | (List.cons x_r_x x_r_l0) => (r_app x_r_x (r_concat x_r_l0)))
def r_flat_map {A1 : Type} {A2 : Type} (x_r_f0 : (A1 → (List A2))) (x_r_l : (List A1)) : (List A2) :=
  (match x_r_l with | List.nil => List.nil | (List.cons x_r_x x_r_l0) => (r_app (x_r_f0 x_r_x) (r_flat_map x_r_f0 x_r_l0)))
def r_existsb {A1 : Type} (x_r_f0 : (A1 → Bool)) (x_r_l : (List A1)) : Bool :=
  (match x_r_l with | List.nil => false | (List.cons x_r_a x_r_l0) => (match (x_r_f0 x_r_a) with | true => true | false => (r_existsb x_r_f0 x_r_l0)))
def r_forallb {A1 : Type} (x_r_f0 : (A1 → Bool)) (x_r_l : (List A1)) : Bool :=
  (match x_r_l with | List.nil => true | (List.cons x_r_a x_r_l0) => (match (x_r_f0 x_r_a) with | true => (r_forallb x_r_f0 x_r_l0) | false => false))
def r_filter {A1 : Type} (x_r_f0 : (A1 → Bool)) (x_r_l : (List A1)) : (List A1) :=
  (match x_r_l with | List.nil => List.nil | (List.cons x_r_x x_r_l0) => (match (x_r_f0 x_r_x) with | true => (List.cons x_r_x (r_filter x_r_f0 x_r_l0)) | false => (r_filter x_r_f0 x_r_l0)))
def r_combine {A1 : Type} {A2 : Type} (x_r_l : (List A1)) (x_r_l' : (List A2)) : (List (Prod A1 A2)) :=
  (match x_r_l with | List.nil => List.nil | (List.cons x_r_x x_r_tl) => (match x_r_l' with | List.nil => List.nil | (List.cons x_r_y x_r_tl') => (List.cons (Prod.mk x_r_x x_r_y) (r_combine x_r_tl x_r_tl'))))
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
def r_succ (x_r_x : r_positive) : r_positive :=
  (match x_r_x with | (r_positive.r_XI x_r_p) => (r_positive.r_XO (r_succ x_r_p)) | (r_positive.r_XO x_r_p) => (r_positive.r_XI x_r_p) | r_positive.r_XH => (r_positive.r_XO r_positive.r_XH))
def r_compare_cont (x_r_r : r_comparison) (x_r_x : r_positive) (x_r_y : r_positive) : r_comparison :=
  (match x_r_x with | (r_positive.r_XI x_r_p) => (match x_r_y with | (r_positive.r_XI x_r_q) => (r_compare_cont x_r_r x_r_p x_r_q) | (r_positive.r_XO x_r_q) => (r_compare_cont r_comparison.r_Gt x_r_p x_r_q) | r_positive.r_XH => r_comparison.r_Gt) | (r_positive.r_XO x_r_p) => (match x_r_y with | (r_positive.r_XI x_r_q) => (r_compare_cont r_comparison.r_Lt x_r_p x_r_q) | (r_positive.r_XO x_r_q) => (r_compare_cont x_r_r x_r_p x_r_q) | r_positive.r_XH => r_comparison.r_Gt) | r_positive.r_XH => (match x_r_y with | r_positive.r_XH => x_r_r | _ => r_comparison.r_Lt))
def r_compare : (r_positive → (r_positive → r_comparison)) :=
  (r_compare_cont r_comparison.r_Eq)
def r_eqb1 (x_r_p : r_positive) (x_r_q : r_positive) : Bool :=
  (match x_r_p with | (r_positive.r_XI x_r_p0) => (match x_r_q with | (r_positive.r_XI x_r_q0) => (r_eqb1 x_r_p0 x_r_q0) | _ => false) | (r_positive.r_XO x_r_p0) => (match x_r_q with | (r_positive.r_XO x_r_q0) => (r_eqb1 x_r_p0 x_r_q0) | _ => false) | r_positive.r_XH => (match x_r_q with | r_positive.r_XH => true | _ => false))
def r_iter_op {A1 : Type} (x_r_op0 : (A1 → (A1 → A1))) (x_r_p : r_positive) (x_r_a : A1) : A1 :=
  (match x_r_p with | (r_positive.r_XI x_r_p0) => (x_r_op0 x_r_a (r_iter_op x_r_op0 x_r_p0 (x_r_op0 x_r_a x_r_a))) | (r_positive.r_XO x_r_p0) => (r_iter_op x_r_op0 x_r_p0 (x_r_op0 x_r_a x_r_a)) | r_positive.r_XH => x_r_a)
def r_to_nat (x_r_x : r_positive) : Nat :=
  (r_iter_op r_add x_r_x 1)
def r_of_succ_nat (x_r_n0 : Nat) : r_positive :=
  (match x_r_n0 with | Nat.zero => r_positive.r_XH | (Nat.succ x_r_x) => (r_succ (r_of_succ_nat x_r_x)))
def r_compare0 (x_r_n0 : r_n) (x_r_m : r_n) : r_comparison :=
  (match x_r_n0 with | r_n.r_N0 => (match x_r_m with | r_n.r_N0 => r_comparison.r_Eq | (r_n.r_Npos _) => r_comparison.r_Lt) | (r_n.r_Npos x_r_n') => (match x_r_m with | r_n.r_N0 => r_comparison.r_Gt | (r_n.r_Npos x_r_m') => (r_compare x_r_n' x_r_m')))
def r_ltb0 (x_r_x : r_n) (x_r_y : r_n) : Bool :=
  (match (r_compare0 x_r_x x_r_y) with | r_comparison.r_Lt => true | _ => false)
def r_to_nat0 (x_r_a : r_n) : Nat :=
  (match x_r_a with | r_n.r_N0 => 0 | (r_n.r_Npos x_r_p) => (r_to_nat x_r_p))
def r_of_nat (x_r_n0 : Nat) : r_n :=
  (match x_r_n0 with | Nat.zero => r_n.r_N0 | (Nat.succ x_r_n') => (r_n.r_Npos (r_of_succ_nat x_r_n')))
def r_compare1 (x_r_x : r_z) (x_r_y : r_z) : r_comparison :=
  (match x_r_x with | r_z.r_Z0 => (match x_r_y with | r_z.r_Z0 => r_comparison.r_Eq | (r_z.r_Zpos _) => r_comparison.r_Lt | (r_z.r_Zneg _) => r_comparison.r_Gt) | (r_z.r_Zpos x_r_x') => (match x_r_y with | (r_z.r_Zpos x_r_y') => (r_compare x_r_x' x_r_y') | _ => r_comparison.r_Gt) | (r_z.r_Zneg x_r_x') => (match x_r_y with | (r_z.r_Zneg x_r_y') => (r_compOpp (r_compare x_r_x' x_r_y')) | _ => r_comparison.r_Lt))
def r_leb0 (x_r_x : r_z) (x_r_y : r_z) : Bool :=
  (match (r_compare1 x_r_x x_r_y) with | r_comparison.r_Gt => false | _ => true)
def r_eqb2 (x_r_x : r_z) (x_r_y : r_z) : Bool :=
  (match x_r_x with | r_z.r_Z0 => (match x_r_y with | r_z.r_Z0 => true | _ => false) | (r_z.r_Zpos x_r_p) => (match x_r_y with | (r_z.r_Zpos x_r_q) => (r_eqb1 x_r_p x_r_q) | _ => false) | (r_z.r_Zneg x_r_p) => (match x_r_y with | (r_z.r_Zneg x_r_q) => (r_eqb1 x_r_p x_r_q) | _ => false))
def r_to_N (x_r_z0 : r_z) : r_n :=
  (match x_r_z0 with | (r_z.r_Zpos x_r_p) => (r_n.r_Npos x_r_p) | _ => r_n.r_N0)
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
def r_int_val (x_r_z0 : r_z) : r_value :=
  (r_tree.r_Int x_r_z0)
def r_unit_val : r_value :=
  (r_tree.r_Unit Unit.unit)
inductive r_field  : Type where
  | r_Fst : r_field
  | r_Snd : r_field
abbrev r_path  := (List r_field)
abbrev r_place  := (Prod Nat r_path)
def r_path_overlap (x_r_p : r_path) (x_r_q : r_path) : Bool :=
  (match x_r_p with | List.nil => true | (List.cons x_r_f0 x_r_p') => (match x_r_f0 with | r_field.r_Fst => (match x_r_q with | List.nil => true | (List.cons x_r_f1 x_r_q') => (match x_r_f1 with | r_field.r_Fst => (r_path_overlap x_r_p' x_r_q') | r_field.r_Snd => false)) | r_field.r_Snd => (match x_r_q with | List.nil => true | (List.cons x_r_f1 x_r_q') => (match x_r_f1 with | r_field.r_Fst => false | r_field.r_Snd => (r_path_overlap x_r_p' x_r_q')))))
def r_overlaps (x_r_p : r_place) (x_r_q : r_place) : Bool :=
  (match (r_eqb0 (r_fst x_r_p) (r_fst x_r_q)) with | true => (r_path_overlap (r_snd x_r_p) (r_snd x_r_q)) | false => false)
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
def r_clear_of (x_r_i : r_intent) (x_r_p : r_place) (x_r_l : r_loans) : Bool :=
  (r_forallb (fun x_r_pat => (match x_r_pat with | (Prod.mk x_r_m x_r_q) => (match x_r_i with | r_intent.r_Read => (match x_r_m with | r_mode.r_Shared => true | r_mode.r_Exclusive => (r_negb (r_overlaps x_r_p x_r_q))) | r_intent.r_Change => (r_negb (r_overlaps x_r_p x_r_q))))) x_r_l)
def r_may_use (x_r_i : r_intent) (x_r_m : r_mode) : Bool :=
  (match x_r_i with | r_intent.r_Read => true | r_intent.r_Change => (match x_r_m with | r_mode.r_Shared => false | r_mode.r_Exclusive => true))
def r_borrow_intent (x_r_m : r_mode) : r_intent :=
  (match x_r_m with | r_mode.r_Shared => r_intent.r_Read | r_mode.r_Exclusive => r_intent.r_Change)
inductive r_expr  : Type where
  | r_Lit : r_value → r_expr
  | r_CopyInt : r_access → r_expr
  | r_Move : r_place → r_expr
  | r_ViewAsValue : r_place → r_expr
def r_tree_map {F G : Type → Type} (f : (A : Type) → F A → G A) (t : r_tree F) : r_tree G :=
  match t with
  | .r_Int x => .r_Int (f r_z x)
  | .r_Unit x => .r_Unit (f Unit x)
  | .r_Record a b => .r_Record (r_tree_map f a) (r_tree_map f b)
def r_shape {A1 : Type → Type} : ((r_tree A1) → r_ty) :=
  (r_tree_map (fun _ _ => Unit.unit))
def r_mark (x_r_b : Bool) : (r_ty → (r_tree r_bit)) :=
  (r_tree_map (fun _ _ => x_r_b))
def r_shape_eqb (x_r_a : r_ty) (x_r_b : r_ty) : Bool :=
  (match x_r_a with | (r_tree.r_Int _) => (match x_r_b with | (r_tree.r_Int _) => true | _ => false) | (r_tree.r_Unit _) => (match x_r_b with | (r_tree.r_Unit _) => true | _ => false) | (r_tree.r_Record x_r_l x_r_r) => (match x_r_b with | (r_tree.r_Record x_r_l' x_r_r') => (match (r_shape_eqb x_r_l x_r_l') with | true => (r_shape_eqb x_r_r x_r_r') | false => false) | _ => false))
def r_get_fields {A1 : Type → Type} (x_r_t : (r_tree A1)) (x_r_p : r_path) : (Option (r_tree A1)) :=
  (match x_r_p with | List.nil => (Option.some x_r_t) | (List.cons x_r_f0 x_r_p') => (match x_r_f0 with | r_field.r_Fst => (match x_r_t with | (r_tree.r_Record x_r_l _) => (r_get_fields x_r_l x_r_p') | _ => Option.none) | r_field.r_Snd => (match x_r_t with | (r_tree.r_Record _ x_r_r) => (r_get_fields x_r_r x_r_p') | _ => Option.none)))
def r_set_fields {A1 : Type → Type} (x_r_p : r_path) (x_r_t : (r_tree A1)) (x_r_new : (r_tree A1)) : (Option (r_tree A1)) :=
  (match x_r_p with | List.nil => (Option.some x_r_new) | (List.cons x_r_f0 x_r_p') => (match x_r_f0 with | r_field.r_Fst => (match x_r_t with | (r_tree.r_Record x_r_l x_r_r) => (r_option_map (fun x_r_l' => (r_tree.r_Record x_r_l' x_r_r)) (r_set_fields x_r_p' x_r_l x_r_new)) | _ => Option.none) | r_field.r_Snd => (match x_r_t with | (r_tree.r_Record x_r_l x_r_r) => (r_option_map (fun x_r_x => (r_tree.r_Record x_r_l x_r_x)) (r_set_fields x_r_p' x_r_r x_r_new)) | _ => Option.none)))
def r_replace_local {A1 : Type} (x_r_n0 : Nat) (x_r_xs : (List A1)) (x_r_new : A1) : (Option (List A1)) :=
  (match x_r_n0 with | Nat.zero => (match x_r_xs with | List.nil => Option.none | (List.cons _ x_r_rest) => (Option.some (List.cons x_r_new x_r_rest))) | (Nat.succ x_r_n') => (match x_r_xs with | List.nil => Option.none | (List.cons x_r_x x_r_rest) => (r_option_map (fun x_r_x0 => (List.cons x_r_x x_r_x0)) (r_replace_local x_r_n' x_r_rest x_r_new))))
def r_get {A1 : Type → Type} (x_r_mem : (List (r_tree A1))) (x_r_p : r_place) : (Option (r_tree A1)) :=
  (match (r_nth_error x_r_mem (r_fst x_r_p)) with | (Option.some x_r_t) => (r_get_fields x_r_t (r_snd x_r_p)) | Option.none => Option.none)
def r_put {A1 : Type → Type} (x_r_mem : (List (r_tree A1))) (x_r_p : r_place) (x_r_new : (r_tree A1)) : (Option (List (r_tree A1))) :=
  (match (r_nth_error x_r_mem (r_fst x_r_p)) with | (Option.some x_r_t) => (match (r_set_fields (r_snd x_r_p) x_r_t x_r_new) with | (Option.some x_r_t') => (r_replace_local (r_fst x_r_p) x_r_mem x_r_t') | Option.none => Option.none) | Option.none => Option.none)
inductive r_passing  : Type where
  | r_ByBorrow : r_passing
  | r_ByMut : r_passing
  | r_ByTake : r_passing
abbrev r_formals  := (List (Prod r_passing r_ty))
def r_loan_mode (x_r_p : r_passing) : (Option r_mode) :=
  (match x_r_p with | r_passing.r_ByBorrow => (Option.some r_mode.r_Shared) | r_passing.r_ByMut => (Option.some r_mode.r_Exclusive) | r_passing.r_ByTake => Option.none)
inductive r_origins  : Type where
  | r_Default : Bool → r_origins
  | r_Named : (List Nat) → r_origins
def r_borrowed_indices (x_r_ps : r_formals) (x_r_i : Nat) : (List Nat) :=
  (match x_r_ps with | List.nil => List.nil | (List.cons x_r_p x_r_rest) => (match x_r_p with | (Prod.mk x_r_p0 _) => (match x_r_p0 with | r_passing.r_ByTake => (r_borrowed_indices x_r_rest (Nat.add x_r_i 1)) | _ => (List.cons x_r_i (r_borrowed_indices x_r_rest (Nat.add x_r_i 1))))))
def r_origin_indices (x_r_ps : r_formals) (x_r_o : r_origins) : (List Nat) :=
  (match x_r_o with | (r_origins.r_Default x_r_has_self) => (match x_r_has_self with | true => (List.cons 0 List.nil) | false => (r_borrowed_indices x_r_ps 0)) | (r_origins.r_Named x_r_ns) => x_r_ns)
inductive r_result  : Type where
  | r_Owned : r_ty → r_result
  | r_View : r_mode → r_ty → r_origins → r_result
  | r_Scoped : r_ty → r_origins → r_result
inductive r_grant  : Type where
  | r_Grant : r_mode → r_place → (List Nat) → r_loans → r_grant
inductive r_scope  : Type where
  | r_Scope : (List r_grant) → (List (Option Nat)) → r_scope
inductive r_layout  : Type where
  | r_Layout : Nat → (List r_passing) → r_layout
def r_local_usable (x_r_i : r_layout) (x_r_i0 : r_intent) (x_r_p : r_place) : Bool :=
  (match (r_nth_error (match x_r_i with | (r_layout.r_Layout _ x_r_modes) => x_r_modes) (r_fst x_r_p)) with | (Option.some x_r_p0) => (match x_r_p0 with | r_passing.r_ByTake => (match x_r_i0 with | r_intent.r_Read => true | r_intent.r_Change => false) | _ => false) | Option.none => true)
def r_subplace (x_r_p : r_place) (x_r_fs : r_path) : r_place :=
  (Prod.mk (r_fst x_r_p) (r_app (r_snd x_r_p) x_r_fs))
mutual
inductive r_expression  : Type where
  | r_Atom : r_expr → r_expression
  | r_Call : Nat → (List r_argument) → r_expression
inductive r_argument  : Type where
  | r_Lend : r_access → r_argument
  | r_TakeMove : r_place → r_argument
  | r_TakeLiteral : r_value → r_argument
  | r_TakeExpr : r_expression → r_argument
end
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
inductive r_scope0  : Type where
  | r_Scope0 : r_scope → r_loans → r_scope0
def r_callee_layout (x_r_base : Nat) (x_r_d : r_definition) : r_layout :=
  (r_layout.r_Layout x_r_base (r_map r_fst (match x_r_d with | (r_definition.r_Def x_r_parameters _ _ _ _) => x_r_parameters)))
def r_pending_mode (x_r_first : Bool) (x_r_m : r_mode) : r_mode :=
  (match x_r_first with | true => r_mode.r_Shared | false => x_r_m)
def r_param_fact (x_r_pat : (Prod r_passing r_ty)) : (r_tree r_bit) :=
  (match x_r_pat with | (Prod.mk x_r_p x_r_t) => (r_mark (match x_r_p with | r_passing.r_ByTake => true | _ => false) x_r_t))
def r_entry_facts (x_r_d : r_definition) : (List (r_tree r_bit)) :=
  (r_app (r_map r_param_fact (match x_r_d with | (r_definition.r_Def x_r_parameters _ _ _ _) => x_r_parameters)) (r_map (r_mark false) (match x_r_d with | (r_definition.r_Def _ _ x_r_locals _ _) => x_r_locals)))
inductive r_boundary  : Type where
  | r_Block : r_boundary
  | r_Iter : Nat → Nat → r_boundary
def r_clear_facts (x_r_f0 : r_facts) (x_r_p : r_place) : (Option (List (r_tree r_bit))) :=
  (match (r_get x_r_f0 x_r_p) with | (Option.some x_r_x) => (r_put x_r_f0 x_r_p (r_mark false (r_shape x_r_x))) | Option.none => Option.none)
inductive r_origin  : Type where
  | r_Scalar : r_origin
  | r_Loan : r_place → r_origin
inductive r_op  : Type where
  | r_Bind : Nat → r_origin → r_op
  | r_AssignView : Nat → Nat → r_op
  | r_Last : Nat → r_op
  | r_Use : Nat → r_op
  | r_Write : r_place → r_op
  | r_Pass : r_op
  | r_Unknown : r_op
inductive r_writer  : Type where
  | r_Writer : Nat → r_place → r_path → r_writer
def r_extract (x_r_n0 : Nat) (x_r_ws : (List r_writer)) : (Option (Prod r_writer (List r_writer))) :=
  (match x_r_ws with | List.nil => Option.none | (List.cons x_r_w x_r_rest) => (match (r_eqb0 x_r_n0 (match x_r_w with | (r_writer.r_Writer x_r_key _ _) => x_r_key)) with | true => (Option.some (Prod.mk x_r_w x_r_rest)) | false => (match (r_extract x_r_n0 x_r_rest) with | (Option.some x_r_p) => (match x_r_p with | (Prod.mk x_r_v x_r_others) => (Option.some (Prod.mk x_r_v (List.cons x_r_w x_r_others)))) | Option.none => Option.none)))
inductive r_body  : Type where
  | r_Inspect : Nat → r_path → r_body
  | r_ChangeTo : Nat → r_path → r_z → r_body
  | r_Both : r_body → r_body → r_body
inductive r_use  : Type where
  | r_Call0 : r_use
  | r_ReadOwner : r_place → r_use
  | r_WriteOwner : r_place → r_z → r_use
  | r_SaveClosure : r_use
inductive r_job  : Type where
  | r_WatchMut : Nat → r_place → r_path → r_job
  | r_SetMut : Nat → r_value → r_job
  | r_LastMut : Nat → r_job
  | r_Watch : Nat → r_place → r_path → r_job
  | r_WatchAt : Nat → r_access → r_path → r_job
  | r_TouchAt : Nat → r_job
  | r_Alias : Nat → Nat → r_job
  | r_Last0 : Nat → r_job
  | r_Touch : Nat → r_job
  | r_Inspect0 : r_expr → r_job
  | r_Assign : r_access → r_expr → r_job
  | r_RetireLocal : Nat → r_job
  | r_Raise : r_job
  | r_Assert : Bool → r_job
  | r_Hook : Nat → r_job
inductive r_sink  : Type where
  | r_Carry : Nat → Nat → r_sink → r_sink
  | r_IndexMut : Nat → r_place → Nat → r_sink
  | r_IndexInto : Nat → r_place → Nat → r_sink
  | r_Ignore : Nat → r_sink
  | r_Store : r_access → Nat → r_sink
  | r_Test : Nat → Nat → r_sink
  | r_Give : r_sink
  | r_Leave : r_sink
  | r_BindView : Nat → r_sink
  | r_BindScoped : r_sink → r_sink
  | r_Argument : r_definition → Nat → r_formals → (List r_argument) → r_store → (List (Option r_grant)) → r_scope0 → r_sink → r_sink
  | r_Hand : r_sink
inductive r_node  : Type where
  | r_PassCallback : (List Nat) → Nat → Nat → (List r_access) → (List r_argument) → r_sink → r_node
  | r_ApplyCallback : (List r_argument) → r_sink → r_node
  | r_WithClosure : r_loans → (Option r_body) → (List r_use) → Nat → r_node
  | r_ReadMut : Nat → r_sink → r_node
  | r_ReadNamed : Nat → r_sink → r_node
  | r_Eval : r_expression → r_sink → r_node
  | r_Open : r_boundary → Nat → r_node
  | r_Borrow : r_mode → r_access → Nat → r_node
  | r_EndChild : Nat → r_node
  | r_Declare : Nat → Nat → r_node
  | r_Defer : (List r_job) → Nat → r_node
  | r_Perform : r_job → Nat → r_node
  | r_FallTo : Nat → r_node
  | r_Continue : r_node
  | r_ReturnView0 : Nat → r_path → r_node
inductive r_program  : Type where
  | r_Program : (List (Prod r_definition Nat)) → (Nat → (Option r_node)) → (Nat → (Option (Prod r_access Nat))) → r_program
def r_public_sink (x_r_k : r_sink) : Bool :=
  (match x_r_k with | (r_sink.r_Carry _ _ _) => false | (r_sink.r_BindScoped x_r_k0) => (match x_r_k0 with | (r_sink.r_Store x_r_a _) => (match x_r_a with | (r_access.r_Owner x_r_p) => (match x_r_p with | (Prod.mk _ x_r_p0) => (match x_r_p0 with | List.nil => true | (List.cons _ _) => false)) | (r_access.r_Via _ _) => false) | _ => false) | (r_sink.r_Argument _ _ _ _ _ _ _ _) => false | _ => true)
def r_declare (x_r_slot : Nat) (x_r_work : (List r_job)) : (List r_job) :=
  (match x_r_work with | List.nil => (List.cons (r_job.r_RetireLocal x_r_slot) List.nil) | (List.cons x_r_a x_r_rest) => (match x_r_a with | (r_job.r_RetireLocal _) => (List.cons (r_job.r_RetireLocal x_r_slot) x_r_work) | _ => (List.cons x_r_a (r_declare x_r_slot x_r_rest))))
def r_ordinary (x_r_j : r_job) : Bool :=
  (match x_r_j with | (r_job.r_RetireLocal _) => false | _ => true)
def r_boundb (x_r_count : Nat) (x_r_b : r_body) : Bool :=
  (match x_r_b with | (r_body.r_Inspect x_r_n0 _) => (r_ltb x_r_n0 x_r_count) | (r_body.r_ChangeTo x_r_n0 _ _) => (r_ltb x_r_n0 x_r_count) | (r_body.r_Both x_r_a x_r_b0) => (match (r_boundb x_r_count x_r_a) with | true => (r_boundb x_r_count x_r_b0) | false => false))
def r_accesses (x_r_b : r_body) : (List (Prod r_access Bool)) :=
  (match x_r_b with | (r_body.r_Inspect x_r_n0 x_r_fs) => (List.cons (Prod.mk (r_access.r_Via x_r_n0 x_r_fs) false) List.nil) | (r_body.r_ChangeTo x_r_n0 x_r_fs _) => (List.cons (Prod.mk (r_access.r_Via x_r_n0 x_r_fs) true) List.nil) | (r_body.r_Both x_r_a x_r_b0) => (r_app (r_accesses x_r_a) (r_accesses x_r_b0)))
def r_invoke (x_r_b : r_body) : (List r_job) :=
  (match x_r_b with | (r_body.r_Inspect x_r_n0 x_r_fs) => (List.cons (r_job.r_Inspect0 (r_expr.r_CopyInt (r_access.r_Via x_r_n0 x_r_fs))) List.nil) | (r_body.r_ChangeTo x_r_n0 x_r_fs x_r_z0) => (List.cons (r_job.r_Assign (r_access.r_Via x_r_n0 x_r_fs) (r_expr.r_Lit (r_int_val x_r_z0))) List.nil) | (r_body.r_Both x_r_a x_r_b0) => (r_app (r_invoke x_r_a) (r_invoke x_r_b0)))
def r_uses_of (x_r_body0 : (List r_job)) (x_r_us : (List r_use)) : (Option (List r_job)) :=
  (match x_r_us with | List.nil => (Option.some List.nil) | (List.cons x_r_u x_r_rest) => (match (r_uses_of x_r_body0 x_r_rest) with | (Option.some x_r_tail0) => (match x_r_u with | r_use.r_Call0 => (Option.some (r_app x_r_body0 x_r_tail0)) | (r_use.r_ReadOwner x_r_p) => (Option.some (List.cons (r_job.r_Inspect0 (r_expr.r_CopyInt (r_access.r_Owner x_r_p))) x_r_tail0)) | (r_use.r_WriteOwner x_r_p x_r_z0) => (Option.some (List.cons (r_job.r_Assign (r_access.r_Owner x_r_p) (r_expr.r_Lit (r_int_val x_r_z0))) x_r_tail0)) | r_use.r_SaveClosure => Option.none) | Option.none => Option.none))
def r_elements (x_r_t : r_ty) : (List r_path) :=
  (match x_r_t with | (r_tree.r_Int _) => (List.cons List.nil List.nil) | (r_tree.r_Unit _) => List.nil | (r_tree.r_Record x_r_l x_r_r) => (r_app (r_map (fun x_r_x => (List.cons r_field.r_Fst x_r_x)) (r_elements x_r_l)) (r_map (fun x_r_x => (List.cons r_field.r_Snd x_r_x)) (r_elements x_r_r))))
def r_capture_prefix (x_r_count : Nat) (x_r_ps : r_formals) (x_r_qs : r_formals) : Bool :=
  (match x_r_count with | Nat.zero => true | (Nat.succ x_r_n0) => (match x_r_ps with | List.nil => false | (List.cons x_r_p x_r_a) => (match x_r_p with | (Prod.mk x_r_p0 x_r_t) => (match x_r_p0 with | r_passing.r_ByBorrow => (match x_r_qs with | List.nil => false | (List.cons x_r_p1 x_r_b) => (match x_r_p1 with | (Prod.mk x_r_p2 x_r_u) => (match x_r_p2 with | r_passing.r_ByBorrow => (match (r_shape_eqb x_r_t x_r_u) with | true => (r_capture_prefix x_r_n0 x_r_a x_r_b) | false => false) | _ => false))) | r_passing.r_ByMut => (match x_r_qs with | List.nil => false | (List.cons x_r_p1 x_r_b) => (match x_r_p1 with | (Prod.mk x_r_p2 x_r_u) => (match x_r_p2 with | r_passing.r_ByMut => (match (r_shape_eqb x_r_t x_r_u) with | true => (r_capture_prefix x_r_n0 x_r_a x_r_b) | false => false) | _ => false))) | r_passing.r_ByTake => false))))
def r_owned_signature (x_r_d : r_definition) : Bool :=
  (match (match x_r_d with | (r_definition.r_Def _ x_r_returns _ _ _) => x_r_returns) with | (r_result.r_Owned _) => true | _ => false)
def r_callback_arg (x_r_count : Nat) (x_r_a : r_argument) : Bool :=
  (match x_r_a with | (r_argument.r_Lend x_r_a0) => (match x_r_a0 with | (r_access.r_Owner x_r_p) => (match x_r_p with | (Prod.mk x_r_i _) => (r_leb x_r_count x_r_i)) | (r_access.r_Via x_r_i _) => (r_leb x_r_count x_r_i)) | (r_argument.r_TakeMove x_r_p) => (match x_r_p with | (Prod.mk x_r_i _) => (r_leb x_r_count x_r_i)) | (r_argument.r_TakeLiteral _) => true | (r_argument.r_TakeExpr _) => false)
def r_listed (x_r_body0 : (List Nat)) (x_r_pc : Nat) : Bool :=
  (r_existsb (r_eqb0 x_r_pc) x_r_body0)
def r_callback_sink (x_r_body0 : (List Nat)) (x_r_k : r_sink) : Bool :=
  (match x_r_k with | (r_sink.r_Ignore x_r_q) => (r_listed x_r_body0 x_r_q) | (r_sink.r_Test x_r_y x_r_n0) => (match (r_listed x_r_body0 x_r_y) with | true => (r_listed x_r_body0 x_r_n0) | false => false) | r_sink.r_Give => true | _ => false)
def r_receiver_node (localPort_g_1 : r_program) (x_r_count : Nat) (x_r_body0 : (List Nat)) (x_r_pc : Nat) : Bool :=
  (match (match localPort_g_1 with | (r_program.r_Program _ x_r_code _) => (x_r_code x_r_pc)) with | (Option.some x_r_n0) => (match x_r_n0 with | (r_node.r_ApplyCallback x_r_args x_r_dst) => (match (r_forallb (r_callback_arg x_r_count) x_r_args) with | true => (r_callback_sink x_r_body0 x_r_dst) | false => false) | (r_node.r_Eval x_r_e x_r_dst) => (match x_r_e with | (r_expression.r_Atom x_r_e0) => (match x_r_e0 with | (r_expr.r_Lit _) => (match x_r_dst with | r_sink.r_Give => true | _ => false) | _ => false) | (r_expression.r_Call _ _) => false) | _ => false) | Option.none => false)
def r_receiver_ok (localPort_g_1 : r_program) (x_r_count : Nat) (x_r_body0 : (List Nat)) (x_r_entry : Nat) : Bool :=
  (match (r_listed x_r_body0 x_r_entry) with | true => (r_forallb (r_receiver_node localPort_g_1 x_r_count x_r_body0) x_r_body0) | false => false)
def r_forward (x_r_count : Nat) : (List r_argument) :=
  (r_map (fun x_r_n0 => (r_argument.r_Lend (r_access.r_Via x_r_n0 List.nil))) (r_seq 0 x_r_count))
def r_ready_treeb (x_r_t : (r_tree r_bit)) : Bool :=
  (match x_r_t with | (r_tree.r_Int x_r_b) => x_r_b | (r_tree.r_Unit x_r_b) => x_r_b | (r_tree.r_Record x_r_l x_r_r) => (match (r_ready_treeb x_r_l) with | true => (r_ready_treeb x_r_r) | false => false))
def r_sym_atom (x_r_d : r_definition) (localPort_g_1 : r_facts) (x_r_e : r_expr) : (Option (Prod r_ty r_facts)) :=
  (let x_r_i := (r_callee_layout 0 x_r_d); (match x_r_e with | (r_expr.r_Lit x_r_v) => (Option.some (Prod.mk (r_shape x_r_v) localPort_g_1)) | (r_expr.r_CopyInt x_r_a) => (match x_r_a with | (r_access.r_Owner x_r_q) => (match (r_local_usable x_r_i r_intent.r_Read x_r_q) with | true => (match (r_get localPort_g_1 x_r_q) with | (Option.some x_r_t) => (match x_r_t with | (r_tree.r_Int x_r_b) => (match x_r_b with | true => (Option.some (Prod.mk r_int_ty localPort_g_1)) | false => Option.none) | _ => Option.none) | Option.none => Option.none) | false => Option.none) | (r_access.r_Via x_r_n0 x_r_fs) => (match (r_nth_error (match x_r_d with | (r_definition.r_Def x_r_parameters _ _ _ _) => x_r_parameters) x_r_n0) with | (Option.some x_r_p) => (match x_r_p with | (Prod.mk x_r_pm x_r_t) => (match (r_loan_mode x_r_pm) with | (Option.some _) => (match (r_get_fields x_r_t x_r_fs) with | (Option.some x_r_u) => (match (r_shape_eqb x_r_u r_int_ty) with | true => (Option.some (Prod.mk r_int_ty localPort_g_1)) | false => Option.none) | Option.none => Option.none) | Option.none => Option.none)) | Option.none => Option.none)) | (r_expr.r_Move x_r_q) => (match (r_local_usable x_r_i r_intent.r_Read x_r_q) with | true => (match (r_get localPort_g_1 x_r_q) with | (Option.some x_r_old) => (match (r_ready_treeb x_r_old) with | true => (match (r_put localPort_g_1 x_r_q (r_mark false (r_shape x_r_old))) with | (Option.some x_r_g') => (Option.some (Prod.mk (r_shape x_r_old) x_r_g')) | Option.none => Option.none) | false => Option.none) | Option.none => Option.none) | false => Option.none) | (r_expr.r_ViewAsValue _) => Option.none))
def r_sym_write (x_r_d : r_definition) (localPort_g_1 : r_facts) (x_r_a : r_access) (x_r_t : r_ty) : (Option r_facts) :=
  (let x_r_i := (r_callee_layout 0 x_r_d); (match x_r_a with | (r_access.r_Owner x_r_q) => (match (r_local_usable x_r_i r_intent.r_Change x_r_q) with | true => (match (r_get localPort_g_1 x_r_q) with | (Option.some x_r_old) => (match (r_shape_eqb (r_shape x_r_old) x_r_t) with | true => (r_put localPort_g_1 x_r_q (r_mark true x_r_t)) | false => Option.none) | Option.none => Option.none) | false => Option.none) | (r_access.r_Via x_r_n0 x_r_fs) => (match (r_nth_error (match x_r_d with | (r_definition.r_Def x_r_parameters _ _ _ _) => x_r_parameters) x_r_n0) with | (Option.some x_r_p) => (match x_r_p with | (Prod.mk x_r_pm x_r_t0) => (match (r_loan_mode x_r_pm) with | (Option.some x_r_m) => (match x_r_m with | r_mode.r_Shared => Option.none | r_mode.r_Exclusive => (match (r_get_fields x_r_t0 x_r_fs) with | (Option.some x_r_u) => (match (r_shape_eqb x_r_u x_r_t) with | true => (Option.some localPort_g_1) | false => Option.none) | Option.none => Option.none)) | Option.none => Option.none)) | Option.none => Option.none)))
def r_fact_eqb (x_r_a : (r_tree r_bit)) (x_r_b : (r_tree r_bit)) : Bool :=
  (match x_r_a with | (r_tree.r_Int x_r_x) => (match x_r_b with | (r_tree.r_Int x_r_y) => (r_eqb x_r_x x_r_y) | _ => false) | (r_tree.r_Unit x_r_x) => (match x_r_b with | (r_tree.r_Unit x_r_y) => (r_eqb x_r_x x_r_y) | _ => false) | (r_tree.r_Record x_r_l x_r_r) => (match x_r_b with | (r_tree.r_Record x_r_l' x_r_r') => (match (r_fact_eqb x_r_l x_r_l') with | true => (r_fact_eqb x_r_r x_r_r') | false => false) | _ => false))
def r_facts_eqb (x_r_f0 : r_facts) (localPort_g_1 : r_facts) : Bool :=
  (match x_r_f0 with | List.nil => (match localPort_g_1 with | List.nil => true | (List.cons _ _) => false) | (List.cons x_r_a x_r_f') => (match localPort_g_1 with | List.nil => false | (List.cons x_r_b x_r_g') => (match (r_fact_eqb x_r_a x_r_b) with | true => (r_facts_eqb x_r_f' x_r_g') | false => false)))
def r_main_d (x_r_t0 : r_ty) : r_definition :=
  (r_definition.r_Def List.nil (r_result.r_Owned x_r_t0) List.nil r_statement.r_Skip1 (r_tail.r_ReturnOwned (r_expression.r_Atom (r_expr.r_Lit r_unit_val))))
def r_somes {A1 : Type} (x_r_l : (List (Option A1))) : (List A1) :=
  (match x_r_l with | List.nil => List.nil | (List.cons x_r_o x_r_r) => (match x_r_o with | (Option.some x_r_x) => (List.cons x_r_x (r_somes x_r_r)) | Option.none => (r_somes x_r_r)))
def r_compat (x_r_x : (Prod r_mode r_place)) (x_r_y : (Prod r_mode r_place)) : Bool :=
  (r_clear_of (r_borrow_intent (r_fst x_r_x)) (r_snd x_r_x) (List.cons x_r_y List.nil))
def r_ready_b (localPort_g_1 : r_facts) (x_r_q : r_place) (x_r_t : r_ty) : Bool :=
  (match (r_get localPort_g_1 x_r_q) with | (Option.some x_r_x) => (match (r_ready_treeb x_r_x) with | true => (r_shape_eqb (r_shape x_r_x) x_r_t) | false => false) | Option.none => false)
def r_mode_eqb (x_r_a : r_mode) (x_r_b : r_mode) : Bool :=
  (match x_r_a with | r_mode.r_Shared => (match x_r_b with | r_mode.r_Shared => true | r_mode.r_Exclusive => false) | r_mode.r_Exclusive => (match x_r_b with | r_mode.r_Shared => false | r_mode.r_Exclusive => true))
inductive r_src  : Type where
  | r_Loc : r_place → r_src
  | r_Par : Nat → r_path → r_src
def r_valid (x_r_d0 : r_definition) (x_r_x : (Prod r_mode r_src)) : Bool :=
  (match (r_snd x_r_x) with | (r_src.r_Loc _) => true | (r_src.r_Par x_r_n0 _) => (match (r_nth_error (match x_r_d0 with | (r_definition.r_Def x_r_parameters _ _ _ _) => x_r_parameters) x_r_n0) with | (Option.some x_r_p) => (match x_r_p with | (Prod.mk x_r_pn _) => (match (r_loan_mode x_r_pn) with | (Option.some x_r_mn) => (r_may_use (r_borrow_intent (r_fst x_r_x)) x_r_mn) | Option.none => false)) | Option.none => false))
def r_compat_src (x_r_x : (Prod r_mode r_src)) (x_r_y : (Prod r_mode r_src)) : Bool :=
  (match (r_snd x_r_x) with | (r_src.r_Loc x_r_q) => (match (r_snd x_r_y) with | (r_src.r_Loc x_r_q') => (r_compat (Prod.mk (r_fst x_r_x) x_r_q) (Prod.mk (r_fst x_r_y) x_r_q')) | (r_src.r_Par _ _) => true) | (r_src.r_Par x_r_n0 x_r_fs) => (match (r_snd x_r_y) with | (r_src.r_Loc _) => true | (r_src.r_Par x_r_n' x_r_fs') => (match (r_eqb0 x_r_n0 x_r_n') with | true => (r_compat (Prod.mk (r_fst x_r_x) (Prod.mk 0 x_r_fs)) (Prod.mk (r_fst x_r_y) (Prod.mk 0 x_r_fs'))) | false => true)))
def r_ready_src (x_r_d0 : r_definition) (localPort_g_1 : r_facts) (x_r_s : r_src) (x_r_t : r_ty) : Bool :=
  (match x_r_s with | (r_src.r_Loc x_r_q) => (r_ready_b localPort_g_1 x_r_q x_r_t) | (r_src.r_Par x_r_n0 x_r_fs) => (match (r_nth_error (match x_r_d0 with | (r_definition.r_Def x_r_parameters _ _ _ _) => x_r_parameters) x_r_n0) with | (Option.some x_r_p) => (match x_r_p with | (Prod.mk _ x_r_tn) => (match (r_get_fields x_r_tn x_r_fs) with | (Option.some x_r_u) => (r_shape_eqb x_r_u x_r_t) | Option.none => false)) | Option.none => false))
def r_aligned2 (x_r_d0 : r_definition) (localPort_g_1 : r_facts) (x_r_ps : r_formals) (x_r_gs : (List (Option (Prod r_mode r_src)))) : Bool :=
  (match x_r_ps with | List.nil => (match x_r_gs with | List.nil => true | (List.cons _ _) => false) | (List.cons x_r_p x_r_ps') => (match x_r_p with | (Prod.mk x_r_pm x_r_t) => (match x_r_gs with | List.nil => false | (List.cons x_r_o x_r_gs') => (match (match (r_loan_mode x_r_pm) with | (Option.some x_r_m) => (match x_r_o with | (Option.some x_r_p0) => (match x_r_p0 with | (Prod.mk x_r_m' x_r_s) => (match (match (r_mode_eqb x_r_m x_r_m') with | true => (r_valid x_r_d0 (Prod.mk x_r_m' x_r_s)) | false => false) with | true => (r_ready_src x_r_d0 localPort_g_1 x_r_s x_r_t) | false => false)) | Option.none => false) | Option.none => (match x_r_o with | (Option.some _) => false | Option.none => true)) with | true => (r_aligned2 x_r_d0 localPort_g_1 x_r_ps' x_r_gs') | false => false))))
def r_locs (x_r_l : (List (Prod r_mode r_src))) : r_loans :=
  (r_flat_map (fun x_r_x => (match (r_snd x_r_x) with | (r_src.r_Loc x_r_q) => (List.cons (Prod.mk (r_fst x_r_x) x_r_q) List.nil) | (r_src.r_Par _ _) => List.nil)) x_r_l)
def r_give3_fn (x_r_d : r_definition) (x_r_t : r_ty) (_ : r_facts) : Bool :=
  (match (match x_r_d with | (r_definition.r_Def _ x_r_returns _ _ _) => x_r_returns) with | (r_result.r_Owned x_r_u) => (r_shape_eqb x_r_t x_r_u) | _ => false)
def r_give3_main (x_r_t0 : r_ty) (localPort_g_1 : r_facts) (x_r_t : r_ty) (localPort_g_2 : r_facts) : Bool :=
  (match (r_shape_eqb x_r_t x_r_t0) with | true => (r_facts_eqb localPort_g_2 localPort_g_1) | false => false)
def r_plain (x_r_a : r_argument) : r_argument :=
  (match x_r_a with | (r_argument.r_TakeExpr _) => (r_argument.r_TakeLiteral (r_int_val r_z.r_Z0)) | _ => x_r_a)
def r_pend_ok (x_r_ss : (List (List (Prod r_mode r_src)))) (x_r_gsym : (List (Option (Prod r_mode r_src)))) : Bool :=
  (r_forallb (fun x_r_x => (r_forallb (r_compat_src x_r_x) (r_concat x_r_ss))) (r_somes x_r_gsym))
def r_bounded (localPort_g_1 : r_facts) (x_r_ss : (List (List (Prod r_mode r_src)))) : Bool :=
  (r_forallb (fun x_r_y => (match (r_snd x_r_y) with | (r_src.r_Loc x_r_q) => (r_ltb (r_fst x_r_q) (r_length localPort_g_1)) | (r_src.r_Par _ _) => true)) (r_concat x_r_ss))
inductive r_chain  : Type where
  | r_Chain : (List Nat) → r_src → r_chain
inductive r_level  : Type where
  | r_LOpen : r_boundary → r_level
  | r_LChild : r_mode → r_src → r_chain → (List (Prod r_mode r_src)) → r_level
  | r_LHidden : r_level
def r_live (x_r_ls : (List r_level)) : Nat :=
  (match x_r_ls with | List.nil => 0 | (List.cons x_r_l x_r_r) => (match x_r_l with | (r_level.r_LChild _ _ _ _) => (Nat.add (r_live x_r_r) 1) | _ => (r_live x_r_r)))
inductive r_sname  : Type where
  | r_SPar : Nat → r_sname
  | r_SKid : Nat → r_mode → r_src → r_chain → (List (Prod r_mode r_src)) → r_sname
def r_slook (x_r_ls : (List r_level)) (x_r_n0 : Nat) : (Option r_sname) :=
  (match x_r_ls with | List.nil => (Option.some (r_sname.r_SPar x_r_n0)) | (List.cons x_r_l x_r_r) => (match x_r_l with | (r_level.r_LOpen _) => (r_slook x_r_r x_r_n0) | (r_level.r_LChild x_r_m x_r_s x_r_ch x_r_fp) => (match x_r_n0 with | Nat.zero => (Option.some (r_sname.r_SKid (r_live x_r_r) x_r_m x_r_s x_r_ch x_r_fp)) | (Nat.succ x_r_n') => (r_slook x_r_r x_r_n')) | r_level.r_LHidden => (match x_r_n0 with | Nat.zero => Option.none | (Nat.succ x_r_n') => (r_slook x_r_r x_r_n'))))
def r_sext (x_r_s : r_src) (x_r_fs : r_path) : r_src :=
  (match x_r_s with | (r_src.r_Loc x_r_q) => (r_src.r_Loc (r_subplace x_r_q x_r_fs)) | (r_src.r_Par x_r_n0 x_r_fs0) => (r_src.r_Par x_r_n0 (r_app x_r_fs0 x_r_fs)))
def r_kclear (x_r_ls : (List r_level)) (x_r_x : (Prod r_mode r_src)) (x_r_ks : (List Nat)) : Bool :=
  (match x_r_ls with | List.nil => true | (List.cons x_r_l x_r_r) => (match x_r_l with | (r_level.r_LChild _ _ _ x_r_fp) => (match (match (r_existsb (r_eqb0 (r_live x_r_r)) x_r_ks) with | true => true | false => (r_forallb (r_compat_src x_r_x) x_r_fp)) with | true => (r_kclear x_r_r x_r_x x_r_ks) | false => false) | _ => (r_kclear x_r_r x_r_x x_r_ks)))
def r_sres (x_r_d0 : r_definition) (x_r_ls : (List r_level)) (x_r_acc : r_access) : (Option (Prod (Prod r_mode r_src) r_chain)) :=
  (match x_r_acc with | (r_access.r_Owner x_r_q) => (Option.some (Prod.mk (Prod.mk r_mode.r_Exclusive (r_src.r_Loc x_r_q)) (r_chain.r_Chain List.nil (r_src.r_Loc x_r_q)))) | (r_access.r_Via x_r_n0 x_r_fs) => (match (r_slook x_r_ls x_r_n0) with | (Option.some x_r_s0) => (match x_r_s0 with | (r_sname.r_SPar x_r_n') => (match (r_nth_error (match x_r_d0 with | (r_definition.r_Def x_r_parameters _ _ _ _) => x_r_parameters) x_r_n') with | (Option.some x_r_p) => (match x_r_p with | (Prod.mk x_r_pn _) => (match (r_loan_mode x_r_pn) with | (Option.some x_r_mn) => (Option.some (Prod.mk (Prod.mk x_r_mn (r_src.r_Par x_r_n' x_r_fs)) (r_chain.r_Chain List.nil (r_src.r_Par x_r_n' x_r_fs)))) | Option.none => Option.none)) | Option.none => Option.none) | (r_sname.r_SKid x_r_j x_r_m' x_r_s x_r_ch _) => (Option.some (Prod.mk (Prod.mk x_r_m' (r_sext x_r_s x_r_fs)) (r_chain.r_Chain (List.cons x_r_j (match x_r_ch with | (r_chain.r_Chain x_r_kids _) => x_r_kids)) (match x_r_ch with | (r_chain.r_Chain _ x_r_root) => x_r_root))))) | Option.none => Option.none))
def r_owner_ok (x_r_d0 : r_definition) (x_r_m : r_mode) (x_r_acc : r_access) : Bool :=
  (match x_r_acc with | (r_access.r_Owner x_r_q) => (r_local_usable (r_callee_layout 0 x_r_d0) (r_borrow_intent x_r_m) x_r_q) | (r_access.r_Via _ _) => true)
def r_sauth (x_r_d0 : r_definition) (x_r_ls : (List r_level)) (x_r_m : r_mode) (x_r_acc : r_access) : (Option (Prod r_src r_chain)) :=
  (match (r_sres x_r_d0 x_r_ls x_r_acc) with | (Option.some x_r_p) => (match x_r_p with | (Prod.mk x_r_p0 x_r_ch) => (match x_r_p0 with | (Prod.mk x_r_cap x_r_s) => (match (match (match (r_may_use (r_borrow_intent x_r_m) x_r_cap) with | true => (r_owner_ok x_r_d0 x_r_m x_r_acc) | false => false) with | true => (r_kclear x_r_ls (Prod.mk x_r_m x_r_s) (match x_r_ch with | (r_chain.r_Chain x_r_kids _) => x_r_kids)) | false => false) with | true => (Option.some (Prod.mk x_r_s x_r_ch)) | false => Option.none))) | Option.none => Option.none)
abbrev r_plan  := (Prod (Prod r_mode r_src) r_chain)
def r_proj (x_r_gs : (List (Option r_plan))) : (List (Option (Prod r_mode r_src))) :=
  (r_map (r_option_map r_fst) x_r_gs)
def r_sym_reserve3 (x_r_d0 : r_definition) (x_r_ls : (List r_level)) (x_r_first : Bool) (x_r_seen : (List (Prod r_mode r_src))) (x_r_ps : r_formals) (x_r_args : (List r_argument)) : (Option (Prod (List (Prod r_mode r_src)) (List (Option r_plan)))) :=
  (match x_r_ps with | List.nil => (match x_r_args with | List.nil => (Option.some (Prod.mk List.nil List.nil)) | (List.cons _ _) => Option.none) | (List.cons x_r_p x_r_ps') => (match x_r_p with | (Prod.mk x_r_pm _) => (match x_r_args with | List.nil => Option.none | (List.cons x_r_a x_r_args') => (match (r_loan_mode x_r_pm) with | (Option.some x_r_m) => (match x_r_a with | (r_argument.r_Lend x_r_acc) => (match (r_sauth x_r_d0 x_r_ls x_r_m x_r_acc) with | (Option.some x_r_p0) => (match x_r_p0 with | (Prod.mk x_r_s x_r_ch) => (match (r_forallb (r_compat_src (Prod.mk x_r_m x_r_s)) x_r_seen) with | true => (match (r_sym_reserve3 x_r_d0 x_r_ls false (List.cons (Prod.mk x_r_m x_r_s) x_r_seen) x_r_ps' x_r_args') with | (Option.some x_r_p1) => (match x_r_p1 with | (Prod.mk x_r_l x_r_gs) => (Option.some (Prod.mk (List.cons (Prod.mk (r_pending_mode x_r_first x_r_m) x_r_s) x_r_l) (List.cons (Option.some (Prod.mk (Prod.mk x_r_m x_r_s) x_r_ch)) x_r_gs)))) | Option.none => Option.none) | false => Option.none)) | Option.none => Option.none) | _ => Option.none) | Option.none => (match x_r_a with | (r_argument.r_Lend _) => Option.none | _ => (match (r_sym_reserve3 x_r_d0 x_r_ls false x_r_seen x_r_ps' x_r_args') with | (Option.some x_r_p0) => (match x_r_p0 with | (Prod.mk x_r_l x_r_gs) => (Option.some (Prod.mk x_r_l (List.cons Option.none x_r_gs)))) | Option.none => Option.none))))))
def r_kfps (x_r_ls : (List r_level)) : (List (Prod r_mode r_src)) :=
  (match x_r_ls with | List.nil => List.nil | (List.cons x_r_l x_r_r) => (match x_r_l with | (r_level.r_LChild _ _ _ x_r_fp) => (r_app x_r_fp (r_kfps x_r_r)) | _ => (r_kfps x_r_r)))
def r_src_ready (x_r_d0 : r_definition) (localPort_g_1 : (List (r_tree r_bit))) (x_r_s : r_src) : Bool :=
  (match x_r_s with | (r_src.r_Loc x_r_q) => (match (r_get localPort_g_1 x_r_q) with | (Option.some x_r_x) => (r_ready_treeb x_r_x) | Option.none => false) | (r_src.r_Par x_r_n0 x_r_fs) => (match (r_nth_error (match x_r_d0 with | (r_definition.r_Def x_r_parameters _ _ _ _) => x_r_parameters) x_r_n0) with | (Option.some x_r_p) => (match x_r_p with | (Prod.mk _ x_r_tn) => (match (r_get_fields x_r_tn x_r_fs) with | (Option.some _) => true | Option.none => false)) | Option.none => false))
def r_sym_atom3 (x_r_d0 : r_definition) (x_r_ls : (List r_level)) (localPort_g_1 : r_facts) (x_r_e : r_expr) : (Option (Prod r_ty r_facts)) :=
  (match x_r_e with | (r_expr.r_Lit x_r_v) => (Option.some (Prod.mk (r_shape x_r_v) localPort_g_1)) | (r_expr.r_CopyInt x_r_acc) => (match (r_sauth x_r_d0 x_r_ls r_mode.r_Shared x_r_acc) with | (Option.some x_r_p) => (match x_r_p with | (Prod.mk x_r_s _) => (match (r_ready_src x_r_d0 localPort_g_1 x_r_s r_int_ty) with | true => (Option.some (Prod.mk r_int_ty localPort_g_1)) | false => Option.none)) | Option.none => Option.none) | (r_expr.r_Move x_r_q) => (match (r_kclear x_r_ls (Prod.mk r_mode.r_Exclusive (r_src.r_Loc x_r_q)) List.nil) with | true => (r_sym_atom x_r_d0 localPort_g_1 (r_expr.r_Move x_r_q)) | false => Option.none) | (r_expr.r_ViewAsValue _) => Option.none)
def r_sym_write3 (x_r_d0 : r_definition) (x_r_ls : (List r_level)) (localPort_g_1 : r_facts) (x_r_a : r_access) (x_r_t : r_ty) : (Option r_facts) :=
  (match (r_sauth x_r_d0 x_r_ls r_mode.r_Exclusive x_r_a) with | (Option.some x_r_p) => (match x_r_p with | (Prod.mk x_r_s _) => (match x_r_a with | (r_access.r_Owner x_r_q) => (r_sym_write x_r_d0 localPort_g_1 (r_access.r_Owner x_r_q) x_r_t) | (r_access.r_Via _ _) => (match (r_ready_src x_r_d0 localPort_g_1 x_r_s x_r_t) with | true => (Option.some localPort_g_1) | false => Option.none))) | Option.none => Option.none)
def r_arg_atom3 (x_r_d0 : r_definition) (x_r_ls : (List r_level)) (x_r_s : (List (Prod r_mode r_src))) (localPort_g_1 : r_facts) (x_r_e : r_expr) : (Option (Prod r_ty r_facts)) :=
  (match x_r_e with | (r_expr.r_Lit _) => (r_sym_atom3 x_r_d0 x_r_ls localPort_g_1 x_r_e) | (r_expr.r_Move x_r_q) => (match (r_clear_of r_intent.r_Change x_r_q (r_locs x_r_s)) with | true => (r_sym_atom3 x_r_d0 x_r_ls localPort_g_1 x_r_e) | false => Option.none) | _ => Option.none)
def r_ready5 (x_r_d0 : r_definition) (x_r_ls : (List r_level)) (x_r_ss : (List (List (Prod r_mode r_src)))) (x_r_d : r_definition) (x_r_gsym : (List (Option r_plan))) (localPort_g_1 : r_facts) : Bool :=
  (match (match (match (r_aligned2 x_r_d0 localPort_g_1 (match x_r_d with | (r_definition.r_Def x_r_parameters _ _ _ _) => x_r_parameters) (r_proj x_r_gsym)) with | true => (r_pend_ok x_r_ss (r_proj x_r_gsym)) | false => false) with | true => (r_bounded localPort_g_1 x_r_ss) | false => false) with | true => (r_bounded localPort_g_1 (List.cons (r_kfps x_r_ls) List.nil)) | false => false)
def r_list_eqb {A1 : Type} (x_r_e : (A1 → (A1 → Bool))) (x_r_x : (List A1)) (x_r_y : (List A1)) : Bool :=
  (match x_r_x with | List.nil => (match x_r_y with | List.nil => true | (List.cons _ _) => false) | (List.cons x_r_a x_r_x') => (match x_r_y with | List.nil => false | (List.cons x_r_b x_r_y') => (match (x_r_e x_r_a x_r_b) with | true => (r_list_eqb x_r_e x_r_x' x_r_y') | false => false)))
def r_field_eqb (x_r_a : r_field) (x_r_b : r_field) : Bool :=
  (match x_r_a with | r_field.r_Fst => (match x_r_b with | r_field.r_Fst => true | r_field.r_Snd => false) | r_field.r_Snd => (match x_r_b with | r_field.r_Fst => false | r_field.r_Snd => true))
def r_path_eqb : ((List r_field) → ((List r_field) → Bool)) :=
  (r_list_eqb r_field_eqb)
def r_src_eqb (x_r_a : r_src) (x_r_b : r_src) : Bool :=
  (match x_r_a with | (r_src.r_Loc x_r_q) => (match x_r_q with | (Prod.mk x_r_n0 x_r_fs) => (match x_r_b with | (r_src.r_Loc x_r_q0) => (match x_r_q0 with | (Prod.mk x_r_n' x_r_fs') => (match (r_eqb0 x_r_n0 x_r_n') with | true => (r_path_eqb x_r_fs x_r_fs') | false => false)) | (r_src.r_Par _ _) => false)) | (r_src.r_Par x_r_n0 x_r_fs) => (match x_r_b with | (r_src.r_Loc _) => false | (r_src.r_Par x_r_n' x_r_fs') => (match (r_eqb0 x_r_n0 x_r_n') with | true => (r_path_eqb x_r_fs x_r_fs') | false => false)))
def r_ms_eqb (x_r_x : (Prod r_mode r_src)) (x_r_y : (Prod r_mode r_src)) : Bool :=
  (match (r_mode_eqb (r_fst x_r_x) (r_fst x_r_y)) with | true => (r_src_eqb (r_snd x_r_x) (r_snd x_r_y)) | false => false)
def r_chain_eqb (x_r_a : r_chain) (x_r_b : r_chain) : Bool :=
  (match (r_list_eqb r_eqb0 (match x_r_a with | (r_chain.r_Chain x_r_kids _) => x_r_kids) (match x_r_b with | (r_chain.r_Chain x_r_kids _) => x_r_kids)) with | true => (r_src_eqb (match x_r_a with | (r_chain.r_Chain _ x_r_root) => x_r_root) (match x_r_b with | (r_chain.r_Chain _ x_r_root) => x_r_root)) | false => false)
def r_boundary_eqb (x_r_a : r_boundary) (x_r_b : r_boundary) : Bool :=
  (match x_r_a with | r_boundary.r_Block => (match x_r_b with | r_boundary.r_Block => true | (r_boundary.r_Iter _ _) => false) | (r_boundary.r_Iter x_r_h x_r_x) => (match x_r_b with | r_boundary.r_Block => false | (r_boundary.r_Iter x_r_h' x_r_x') => (match (r_eqb0 x_r_h x_r_h') with | true => (r_eqb0 x_r_x x_r_x') | false => false)))
def r_level_eqb (x_r_a : r_level) (x_r_b : r_level) : Bool :=
  (match x_r_a with | (r_level.r_LOpen x_r_x) => (match x_r_b with | (r_level.r_LOpen x_r_y) => (r_boundary_eqb x_r_x x_r_y) | _ => false) | (r_level.r_LChild x_r_m x_r_s x_r_ch x_r_fp) => (match x_r_b with | (r_level.r_LChild x_r_m' x_r_s' x_r_ch' x_r_fp') => (match (match (match (r_mode_eqb x_r_m x_r_m') with | true => (r_src_eqb x_r_s x_r_s') | false => false) with | true => (r_chain_eqb x_r_ch x_r_ch') | false => false) with | true => (r_list_eqb r_ms_eqb x_r_fp x_r_fp') | false => false) | _ => false) | r_level.r_LHidden => (match x_r_b with | r_level.r_LHidden => true | _ => false))
def r_same_rootb (x_r_s : r_src) (x_r_r : r_src) : Bool :=
  (match x_r_s with | (r_src.r_Loc _) => (match x_r_r with | (r_src.r_Loc _) => true | (r_src.r_Par _ _) => false) | (r_src.r_Par x_r_n0 _) => (match x_r_r with | (r_src.r_Loc _) => false | (r_src.r_Par x_r_n' _) => (r_eqb0 x_r_n0 x_r_n')))
def r_wflb (x_r_d0 : r_definition) (x_r_ls : (List r_level)) : Bool :=
  (match x_r_ls with | List.nil => true | (List.cons x_r_l x_r_r) => (match x_r_l with | (r_level.r_LChild x_r_m x_r_s x_r_ch x_r_fp) => (match (match (match (r_valid x_r_d0 (Prod.mk x_r_m x_r_s)) with | true => (r_forallb (r_valid x_r_d0) x_r_fp) | false => false) with | true => (r_same_rootb x_r_s (match x_r_ch with | (r_chain.r_Chain _ x_r_root) => x_r_root)) | false => false) with | true => (r_wflb x_r_d0 x_r_r) | false => false) | _ => (r_wflb x_r_d0 x_r_r)))
def r_atom_in5 (x_r_d0 : r_definition) (x_r_ls : (List r_level)) (x_r_ss : (List (List (Prod r_mode r_src)))) (localPort_g_1 : r_facts) (x_r_a : r_expr) : (Option (Prod r_ty r_facts)) :=
  (match x_r_ss with | List.nil => (r_sym_atom3 x_r_d0 x_r_ls localPort_g_1 x_r_a) | (List.cons _ _) => (r_arg_atom3 x_r_d0 x_r_ls (r_concat x_r_ss) localPort_g_1 x_r_a))
def r_atomK5 (x_r_d0 : r_definition) (x_r_ls : (List r_level)) (x_r_ss : (List (List (Prod r_mode r_src)))) (localPort_g_1 : r_facts) (x_r_a : r_expr) (x_r_k : (r_ty → (r_facts → Bool))) : Bool :=
  (match (r_atom_in5 x_r_d0 x_r_ls x_r_ss localPort_g_1 x_r_a) with | (Option.some x_r_p) => (match x_r_p with | (Prod.mk x_r_t x_r_g') => (x_r_k x_r_t x_r_g')) | Option.none => false)
def r_args5 (x_r_ev : (r_facts → (r_expression → ((r_ty → (r_facts → Bool)) → Bool)))) (x_r_d0 : r_definition) (x_r_ls : (List r_level)) (x_r_ss : (List (List (Prod r_mode r_src)))) (x_r_ps : r_formals) (x_r_args : (List r_argument)) (x_r_g : r_facts) (x_r_fin : (r_facts → Bool)) : Bool :=
  (match x_r_ps with | List.nil => (match x_r_args with | List.nil => (x_r_fin x_r_g) | (List.cons _ _) => false) | (List.cons x_r_p x_r_ps') => (match x_r_p with | (Prod.mk x_r_p0 x_r_t) => (match x_r_p0 with | r_passing.r_ByTake => (match x_r_args with | List.nil => false | (List.cons x_r_a x_r_args') => (match x_r_a with | (r_argument.r_Lend _) => false | (r_argument.r_TakeMove x_r_q) => (r_atomK5 x_r_d0 x_r_ls x_r_ss x_r_g (r_expr.r_Move x_r_q) (fun x_r_u x_r_g' => (match (r_shape_eqb x_r_u x_r_t) with | true => (r_args5 x_r_ev x_r_d0 x_r_ls x_r_ss x_r_ps' x_r_args' x_r_g' x_r_fin) | false => false))) | (r_argument.r_TakeLiteral x_r_v) => (r_atomK5 x_r_d0 x_r_ls x_r_ss x_r_g (r_expr.r_Lit x_r_v) (fun x_r_u x_r_g' => (match (r_shape_eqb x_r_u x_r_t) with | true => (r_args5 x_r_ev x_r_d0 x_r_ls x_r_ss x_r_ps' x_r_args' x_r_g' x_r_fin) | false => false))) | (r_argument.r_TakeExpr x_r_e) => (x_r_ev x_r_g x_r_e (fun x_r_u x_r_g' => (match (r_shape_eqb x_r_u x_r_t) with | true => (r_args5 x_r_ev x_r_d0 x_r_ls x_r_ss x_r_ps' x_r_args' x_r_g' x_r_fin) | false => false))))) | _ => (match x_r_args with | List.nil => false | (List.cons x_r_a x_r_args') => (match x_r_a with | (r_argument.r_Lend _) => (r_args5 x_r_ev x_r_d0 x_r_ls x_r_ss x_r_ps' x_r_args' x_r_g x_r_fin) | _ => false)))))
mutual
def r_eval5 (x_r_g : r_program) (x_r_d0 : r_definition) (x_r_ls : (List r_level)) (x_r_ss : (List (List (Prod r_mode r_src)))) (localPort_g_2 : r_facts) (x_r_e : r_expression) (x_r_k : (r_ty → (r_facts → Bool))) : Bool :=
  (match x_r_e with | (r_expression.r_Atom x_r_a) => (r_atomK5 x_r_d0 x_r_ls x_r_ss localPort_g_2 x_r_a x_r_k) | (r_expression.r_Call x_r_fn x_r_args) => (match (r_nth_error (match x_r_g with | (r_program.r_Program x_r_functions _ _) => x_r_functions) x_r_fn) with | (Option.some x_r_p) => (match x_r_p with | (Prod.mk x_r_d _) => (match (match x_r_d with | (r_definition.r_Def _ x_r_returns _ _ _) => x_r_returns) with | (r_result.r_Owned x_r_tr) => (match (r_sym_reserve3 x_r_d0 x_r_ls true List.nil (match x_r_d with | (r_definition.r_Def x_r_parameters _ _ _ _) => x_r_parameters) (r_map r_plain x_r_args)) with | (Option.some x_r_p0) => (match x_r_p0 with | (Prod.mk x_r_l x_r_gsym) => (match (r_ready5 x_r_d0 x_r_ls x_r_ss x_r_d x_r_gsym localPort_g_2) with | true => (nestedArgs x_r_g x_r_d0 x_r_ls (List.cons x_r_l x_r_ss) (match x_r_d with | (r_definition.r_Def x_r_parameters _ _ _ _) => x_r_parameters) x_r_args localPort_g_2 (fun x_r_g' => (match (r_ready5 x_r_d0 x_r_ls x_r_ss x_r_d x_r_gsym x_r_g') with | true => (x_r_k x_r_tr x_r_g') | false => false))) | false => false)) | Option.none => false) | _ => false)) | Option.none => false))
termination_by sizeOf x_r_e
decreasing_by simp_wf; omega
def nestedArgs (prog : r_program) (x_r_d0 : r_definition) (x_r_ls : (List r_level)) (x_r_ss : (List (List (Prod r_mode r_src)))) (x_r_ps : r_formals) (x_r_args : (List r_argument)) (x_r_g : r_facts) (x_r_fin : (r_facts → Bool)) : Bool :=
  (match x_r_ps with | List.nil => (match x_r_args with | List.nil => (x_r_fin x_r_g) | (List.cons _ _) => false) | (List.cons x_r_p x_r_ps') => (match x_r_p with | (Prod.mk x_r_p0 x_r_t) => (match x_r_p0 with | r_passing.r_ByTake => (match x_r_args with | List.nil => false | (List.cons x_r_a x_r_args') => (match x_r_a with | (r_argument.r_Lend _) => false | (r_argument.r_TakeMove x_r_q) => (r_atomK5 x_r_d0 x_r_ls x_r_ss x_r_g (r_expr.r_Move x_r_q) (fun x_r_u x_r_g' => (match (r_shape_eqb x_r_u x_r_t) with | true => (nestedArgs prog x_r_d0 x_r_ls x_r_ss x_r_ps' x_r_args' x_r_g' x_r_fin) | false => false))) | (r_argument.r_TakeLiteral x_r_v) => (r_atomK5 x_r_d0 x_r_ls x_r_ss x_r_g (r_expr.r_Lit x_r_v) (fun x_r_u x_r_g' => (match (r_shape_eqb x_r_u x_r_t) with | true => (nestedArgs prog x_r_d0 x_r_ls x_r_ss x_r_ps' x_r_args' x_r_g' x_r_fin) | false => false))) | (r_argument.r_TakeExpr x_r_e) => (r_eval5 prog x_r_d0 x_r_ls x_r_ss x_r_g x_r_e (fun x_r_u x_r_g' => (match (r_shape_eqb x_r_u x_r_t) with | true => (nestedArgs prog x_r_d0 x_r_ls x_r_ss x_r_ps' x_r_args' x_r_g' x_r_fin) | false => false))))) | _ => (match x_r_args with | List.nil => false | (List.cons x_r_a x_r_args') => (match x_r_a with | (r_argument.r_Lend _) => (nestedArgs prog x_r_d0 x_r_ls x_r_ss x_r_ps' x_r_args' x_r_g x_r_fin) | _ => false)))))
termination_by sizeOf x_r_args
decreasing_by all_goals simp_wf; omega
end
def r_paths_of (x_r_t : r_ty) : (List r_path) :=
  (List.cons List.nil (match x_r_t with | (r_tree.r_Record x_r_l x_r_r) => (r_app (r_map (fun x_r_x => (List.cons r_field.r_Fst x_r_x)) (r_paths_of x_r_l)) (r_map (fun x_r_x => (List.cons r_field.r_Snd x_r_x)) (r_paths_of x_r_r))) | _ => List.nil))
def r_selectorb (x_r_ps : r_formals) (x_r_m : r_mode) (x_r_t : r_ty) (x_r_o : r_origins) (x_r_n0 : Nat) (x_r_fs : r_path) : Bool :=
  (match (r_existsb (r_eqb0 x_r_n0) (r_origin_indices x_r_ps x_r_o)) with | true => (match (r_nth_error x_r_ps x_r_n0) with | (Option.some x_r_p) => (match x_r_p with | (Prod.mk x_r_pm x_r_input) => (match (r_loan_mode x_r_pm) with | (Option.some x_r_source) => (match (r_may_use (r_borrow_intent x_r_m) x_r_source) with | true => (match (r_get_fields x_r_input x_r_fs) with | (Option.some x_r_u) => (r_shape_eqb x_r_u x_r_t) | Option.none => false) | false => false) | Option.none => false)) | Option.none => false) | false => false)
def r_nodupb (x_r_ns : (List Nat)) : Bool :=
  (match x_r_ns with | List.nil => true | (List.cons x_r_n0 x_r_r) => (match (r_negb (r_existsb (r_eqb0 x_r_n0) x_r_r)) with | true => (r_nodupb x_r_r) | false => false))
def r_borrowed_with (x_r_ps : r_formals) (x_r_m : r_mode) (x_r_i : Nat) : Bool :=
  (match (r_nth_error x_r_ps x_r_i) with | (Option.some x_r_p) => (match x_r_p with | (Prod.mk x_r_pm _) => (match (r_loan_mode x_r_pm) with | (Option.some x_r_source) => (r_may_use (r_borrow_intent x_r_m) x_r_source) | Option.none => false)) | Option.none => false)
def r_valid_originb (x_r_ps : r_formals) (x_r_r : r_result) : Bool :=
  (match x_r_r with | (r_result.r_Owned _) => true | (r_result.r_View x_r_m _ x_r_o) => (let x_r_ns := (r_origin_indices x_r_ps x_r_o); (match (match (r_negb (r_eqb0 (r_length x_r_ns) 0)) with | true => (r_nodupb x_r_ns) | false => false) with | true => (r_forallb (r_borrowed_with x_r_ps x_r_m) x_r_ns) | false => false)) | (r_result.r_Scoped _ x_r_o) => (let x_r_ns := (r_origin_indices x_r_ps x_r_o); (match (match (r_negb (r_eqb0 (r_length x_r_ns) 0)) with | true => (r_nodupb x_r_ns) | false => false) with | true => (r_forallb (r_borrowed_with x_r_ps r_mode.r_Shared) x_r_ns) | false => false)))
def r_vfp (x_r_gsym : (List (Option r_plan))) (x_r_m : r_mode) (x_r_ns : (List Nat)) : (Option (List (Prod r_mode r_src))) :=
  (match x_r_ns with | List.nil => (Option.some List.nil) | (List.cons x_r_n0 x_r_r) => (match (r_nth_error x_r_gsym x_r_n0) with | (Option.some x_r_o) => (match x_r_o with | (Option.some x_r_p) => (match x_r_p with | (Prod.mk x_r_p0 _) => (match x_r_p0 with | (Prod.mk _ x_r_s) => (match (r_vfp x_r_gsym x_r_m x_r_r) with | (Option.some x_r_l) => (Option.some (List.cons (Prod.mk x_r_m x_r_s) x_r_l)) | Option.none => Option.none))) | Option.none => Option.none) | Option.none => Option.none))
def r_view_ok (x_r_d0 : r_definition) (x_r_n0 : Nat) (x_r_fs : r_path) : Bool :=
  (match (match x_r_d0 with | (r_definition.r_Def _ x_r_returns _ _ _) => x_r_returns) with | (r_result.r_View x_r_m x_r_t x_r_o) => (match (r_selectorb (match x_r_d0 with | (r_definition.r_Def x_r_parameters _ _ _ _) => x_r_parameters) x_r_m x_r_t x_r_o x_r_n0 x_r_fs) with | true => (r_valid_originb (match x_r_d0 with | (r_definition.r_Def x_r_parameters _ _ _ _) => x_r_parameters) (match x_r_d0 with | (r_definition.r_Def _ x_r_returns _ _ _) => x_r_returns)) | false => false) | _ => false)
abbrev r_lj  := (Prod r_level (List r_job))
def r_bnd (x_r_l : r_level) : r_boundary :=
  (match x_r_l with | (r_level.r_LOpen x_r_b) => x_r_b | _ => r_boundary.r_Block)
def r_value_eqb (x_r_a : r_value) (x_r_b : r_value) : Bool :=
  (match x_r_a with | (r_tree.r_Int x_r_x) => (match x_r_b with | (r_tree.r_Int x_r_y) => (r_eqb2 x_r_x x_r_y) | _ => false) | (r_tree.r_Unit _) => (match x_r_b with | (r_tree.r_Unit _) => true | _ => false) | (r_tree.r_Record x_r_l x_r_r) => (match x_r_b with | (r_tree.r_Record x_r_l' x_r_r') => (match (r_value_eqb x_r_l x_r_l') with | true => (r_value_eqb x_r_r x_r_r') | false => false) | _ => false))
def r_access_eqb (x_r_a : r_access) (x_r_b : r_access) : Bool :=
  (match x_r_a with | (r_access.r_Owner x_r_p) => (match x_r_p with | (Prod.mk x_r_n0 x_r_fs) => (match x_r_b with | (r_access.r_Owner x_r_p0) => (match x_r_p0 with | (Prod.mk x_r_n' x_r_fs') => (match (r_eqb0 x_r_n0 x_r_n') with | true => (r_path_eqb x_r_fs x_r_fs') | false => false)) | (r_access.r_Via _ _) => false)) | (r_access.r_Via x_r_n0 x_r_fs) => (match x_r_b with | (r_access.r_Owner _) => false | (r_access.r_Via x_r_n' x_r_fs') => (match (r_eqb0 x_r_n0 x_r_n') with | true => (r_path_eqb x_r_fs x_r_fs') | false => false)))
def r_expr_eqb (x_r_a : r_expr) (x_r_b : r_expr) : Bool :=
  (match x_r_a with | (r_expr.r_Lit x_r_v) => (match x_r_b with | (r_expr.r_Lit x_r_w) => (r_value_eqb x_r_v x_r_w) | _ => false) | (r_expr.r_CopyInt x_r_x) => (match x_r_b with | (r_expr.r_CopyInt x_r_y) => (r_access_eqb x_r_x x_r_y) | _ => false) | (r_expr.r_Move x_r_p) => (match x_r_p with | (Prod.mk x_r_n0 x_r_fs) => (match x_r_b with | (r_expr.r_Move x_r_p0) => (match x_r_p0 with | (Prod.mk x_r_n' x_r_fs') => (match (r_eqb0 x_r_n0 x_r_n') with | true => (r_path_eqb x_r_fs x_r_fs') | false => false)) | _ => false)) | (r_expr.r_ViewAsValue _) => false)
def r_job_eqb (x_r_a : r_job) (x_r_b : r_job) : Bool :=
  (match x_r_a with | (r_job.r_Watch x_r_n0 x_r_q x_r_fs) => (match x_r_b with | (r_job.r_Watch x_r_n' x_r_q' x_r_fs') => (match (match (match (r_eqb0 x_r_n0 x_r_n') with | true => (r_eqb0 (r_fst x_r_q) (r_fst x_r_q')) | false => false) with | true => (r_path_eqb (r_snd x_r_q) (r_snd x_r_q')) | false => false) with | true => (r_path_eqb x_r_fs x_r_fs') | false => false) | _ => false) | (r_job.r_Alias x_r_d x_r_s) => (match x_r_b with | (r_job.r_Alias x_r_d' x_r_s') => (match (r_eqb0 x_r_d x_r_d') with | true => (r_eqb0 x_r_s x_r_s') | false => false) | _ => false) | (r_job.r_Last0 x_r_n0) => (match x_r_b with | (r_job.r_Last0 x_r_n') => (r_eqb0 x_r_n0 x_r_n') | _ => false) | (r_job.r_Touch x_r_n0) => (match x_r_b with | (r_job.r_Touch x_r_n') => (r_eqb0 x_r_n0 x_r_n') | _ => false) | (r_job.r_Inspect0 x_r_e) => (match x_r_b with | (r_job.r_Inspect0 x_r_e') => (r_expr_eqb x_r_e x_r_e') | _ => false) | (r_job.r_Assign x_r_x x_r_e) => (match x_r_b with | (r_job.r_Assign x_r_x' x_r_e') => (match (r_access_eqb x_r_x x_r_x') with | true => (r_expr_eqb x_r_e x_r_e') | false => false) | _ => false) | (r_job.r_RetireLocal x_r_n0) => (match x_r_b with | (r_job.r_RetireLocal x_r_n') => (r_eqb0 x_r_n0 x_r_n') | _ => false) | r_job.r_Raise => (match x_r_b with | r_job.r_Raise => true | _ => false) | (r_job.r_Assert x_r_x) => (match x_r_b with | (r_job.r_Assert x_r_y) => (r_eqb x_r_x x_r_y) | _ => false) | (r_job.r_Hook x_r_n0) => (match x_r_b with | (r_job.r_Hook x_r_n') => (r_eqb0 x_r_n0 x_r_n') | _ => false) | _ => false)
def r_lj_eqb (x_r_a : r_lj) (x_r_b : r_lj) : Bool :=
  (match (r_level_eqb (r_fst x_r_a) (r_fst x_r_b)) with | true => (r_list_eqb r_job_eqb (r_snd x_r_a) (r_snd x_r_b)) | false => false)
inductive r_swhy  : Type where
  | r_WFall : Nat → r_swhy
  | r_WAgain : r_swhy
  | r_WBreak : r_ty → r_swhy
  | r_WReturn : r_ty → r_swhy
  | r_WView : Nat → r_path → r_swhy
def r_is_view (x_r_w : r_swhy) : Bool :=
  (match x_r_w with | (r_swhy.r_WView _ _) => true | _ => false)
inductive r_sorigin  : Type where
  | r_SScalar : r_sorigin
  | r_SLoan : r_src → r_sorigin
abbrev r_senv  := (List (Prod Nat r_sorigin))
def r_slookup (x_r_n0 : Nat) (x_r_e : r_senv) : (Option r_sorigin) :=
  (match x_r_e with | List.nil => Option.none | (List.cons x_r_p x_r_rest) => (match x_r_p with | (Prod.mk x_r_k x_r_o) => (match (r_eqb0 x_r_n0 x_r_k) with | true => (Option.some x_r_o) | false => (r_slookup x_r_n0 x_r_rest))))
def r_sforget (x_r_n0 : Nat) (x_r_e : r_senv) : (List (Prod Nat r_sorigin)) :=
  (r_filter (fun x_r_b => (r_negb (r_eqb0 x_r_n0 (r_fst x_r_b)))) x_r_e)
def r_sinsert (x_r_n0 : Nat) (x_r_o : r_sorigin) (x_r_e : r_senv) : r_senv :=
  (match x_r_e with | List.nil => (List.cons (Prod.mk x_r_n0 x_r_o) List.nil) | (List.cons x_r_p x_r_rest) => (match x_r_p with | (Prod.mk x_r_k x_r_v) => (match (r_ltb x_r_n0 x_r_k) with | true => (List.cons (Prod.mk x_r_n0 x_r_o) x_r_e) | false => (List.cons (Prod.mk x_r_k x_r_v) (r_sinsert x_r_n0 x_r_o x_r_rest)))))
def r_senv_bind (x_r_n0 : Nat) (x_r_o : r_sorigin) (x_r_e : r_senv) : r_senv :=
  (r_sinsert x_r_n0 x_r_o (r_sforget x_r_n0 x_r_e))
abbrev r_snm  := (Prod (Prod r_senv (List (Prod Nat r_path))) (List r_writer))
def r_sact (x_r_nm : r_snm) : r_senv :=
  (r_fst (r_fst x_r_nm))
def r_ssx (x_r_nm : r_snm) : (List (Prod Nat r_path)) :=
  (r_snd (r_fst x_r_nm))
def r_sws : (r_snm → (List r_writer)) :=
  r_snd
def r_no_names : r_snm :=
  (Prod.mk (Prod.mk List.nil List.nil) List.nil)
def r_sfx (x_r_sx : (List (Prod Nat r_path))) (x_r_k : Nat) : r_path :=
  (match x_r_sx with | List.nil => List.nil | (List.cons x_r_p0 x_r_r) => (match x_r_p0 with | (Prod.mk x_r_m x_r_p) => (match (r_eqb0 x_r_k x_r_m) with | true => x_r_p | false => (r_sfx x_r_r x_r_k))))
def r_sdel (x_r_n0 : Nat) (x_r_sx : (List (Prod Nat r_path))) : (List (Prod Nat r_path)) :=
  (r_filter (fun x_r_e => (r_negb (r_eqb0 (r_fst x_r_e) x_r_n0))) x_r_sx)
def r_sput (x_r_n0 : Nat) (x_r_fs : r_path) (x_r_sx : (List (Prod Nat r_path))) : (List (Prod Nat r_path)) :=
  (List.cons (Prod.mk x_r_n0 x_r_fs) (r_sdel x_r_n0 x_r_sx))
def r_nlocks (x_r_e : r_senv) (x_r_ws : (List r_writer)) : (List (Prod r_mode r_src)) :=
  (r_app (r_flat_map (fun x_r_b => (match (r_snd x_r_b) with | r_sorigin.r_SScalar => List.nil | (r_sorigin.r_SLoan x_r_s) => (List.cons (Prod.mk r_mode.r_Shared x_r_s) List.nil))) x_r_e) (r_map (fun x_r_w => (Prod.mk r_mode.r_Exclusive (r_src.r_Loc (match x_r_w with | (r_writer.r_Writer _ x_r_root _) => x_r_root)))) x_r_ws))
def r_nl (x_r_nm : r_snm) : (List (Prod r_mode r_src)) :=
  (r_nlocks (r_sact x_r_nm) (r_sws x_r_nm))
def r_sbind (x_r_nm : r_snm) (x_r_n0 : Nat) (x_r_s : r_src) (x_r_fs : r_path) : r_snm :=
  (Prod.mk (Prod.mk (r_senv_bind x_r_n0 (r_sorigin.r_SLoan x_r_s) (r_sact x_r_nm)) (r_sput x_r_n0 x_r_fs (r_ssx x_r_nm))) (r_sws x_r_nm))
def r_schange (x_r_nm : r_snm) (x_r_a : r_op) : (Option r_snm) :=
  (match x_r_a with | (r_op.r_AssignView x_r_dst x_r_src0) => (match (r_slookup x_r_src0 (r_sact x_r_nm)) with | (Option.some x_r_o) => (Option.some (Prod.mk (Prod.mk (r_senv_bind x_r_dst x_r_o (r_sact x_r_nm)) (r_sput x_r_dst (r_sfx (r_ssx x_r_nm) x_r_src0) (r_ssx x_r_nm))) (r_sws x_r_nm))) | Option.none => Option.none) | (r_op.r_Last x_r_n0) => (Option.some (Prod.mk (Prod.mk (r_sforget x_r_n0 (r_sact x_r_nm)) (r_sdel x_r_n0 (r_ssx x_r_nm))) (r_sws x_r_nm))) | _ => Option.none)
def r_swriters (x_r_nm : r_snm) (x_r_ws : (List r_writer)) : r_snm :=
  (Prod.mk (Prod.mk (r_sact x_r_nm) (r_ssx x_r_nm)) x_r_ws)
def r_snamed (x_r_nm : r_snm) (x_r_n0 : Nat) : (Option r_expr) :=
  (match (r_slookup x_r_n0 (r_sact x_r_nm)) with | (Option.some x_r_s) => (match x_r_s with | r_sorigin.r_SScalar => Option.none | (r_sorigin.r_SLoan x_r_s0) => (match x_r_s0 with | (r_src.r_Loc x_r_q) => (Option.some (r_expr.r_CopyInt (r_access.r_Owner (Prod.mk (r_fst x_r_q) (r_app (r_snd x_r_q) (r_sfx (r_ssx x_r_nm) x_r_n0)))))) | (r_src.r_Par _ _) => Option.none)) | Option.none => Option.none)
def r_nclear (x_r_m : r_mode) (x_r_s : r_src) (x_r_n0 : (List (Prod r_mode r_src))) : Bool :=
  (r_forallb (r_compat_src (Prod.mk x_r_m x_r_s)) x_r_n0)
def r_top_atom (x_r_d0 : r_definition) (x_r_ls : (List r_level)) (x_r_n0 : (List (Prod r_mode r_src))) (localPort_g_1 : r_facts) (x_r_e : r_expr) : (Option (Prod r_ty r_facts)) :=
  (match x_r_e with | (r_expr.r_Lit _) => (r_sym_atom3 x_r_d0 x_r_ls localPort_g_1 x_r_e) | (r_expr.r_CopyInt x_r_acc) => (match (r_sauth x_r_d0 x_r_ls r_mode.r_Shared x_r_acc) with | (Option.some x_r_p) => (match x_r_p with | (Prod.mk x_r_s _) => (match (r_nclear r_mode.r_Shared x_r_s x_r_n0) with | true => (r_sym_atom3 x_r_d0 x_r_ls localPort_g_1 x_r_e) | false => Option.none)) | Option.none => Option.none) | (r_expr.r_Move x_r_q) => (match (r_nclear r_mode.r_Exclusive (r_src.r_Loc x_r_q) x_r_n0) with | true => (r_sym_atom3 x_r_d0 x_r_ls localPort_g_1 x_r_e) | false => Option.none) | (r_expr.r_ViewAsValue _) => Option.none)
def r_top_write (x_r_d0 : r_definition) (x_r_ls : (List r_level)) (x_r_n0 : (List (Prod r_mode r_src))) (localPort_g_1 : r_facts) (x_r_a : r_access) (x_r_t : r_ty) : (Option r_facts) :=
  (match (r_sauth x_r_d0 x_r_ls r_mode.r_Exclusive x_r_a) with | (Option.some x_r_p) => (match x_r_p with | (Prod.mk x_r_s _) => (match (r_nclear r_mode.r_Exclusive x_r_s x_r_n0) with | true => (r_sym_write3 x_r_d0 x_r_ls localPort_g_1 x_r_a x_r_t) | false => Option.none)) | Option.none => Option.none)
def r_place_readyb (localPort_g_1 : r_facts) (x_r_q : r_place) : Bool :=
  (match (r_get localPort_g_1 x_r_q) with | (Option.some x_r_x) => (r_ready_treeb x_r_x) | Option.none => false)
def r_jobs8 (x_r_d0 : r_definition) (x_r_ls : (List r_level)) (x_r_free : Bool) (x_r_js : (List r_job)) (x_r_nm : r_snm) (localPort_g_1 : r_facts) (x_r_k : (r_snm → (r_facts → Bool))) : Bool :=
  (match x_r_js with | List.nil => (x_r_k x_r_nm localPort_g_1) | (List.cons x_r_a x_r_rest) => (match x_r_a with | (r_job.r_WatchMut x_r_n0 x_r_p x_r_fs) => (match x_r_free with | true => false | false => (match (r_extract x_r_n0 (r_sws x_r_nm)) with | (Option.some _) => false | Option.none => (match (r_sauth x_r_d0 x_r_ls r_mode.r_Exclusive (r_access.r_Owner x_r_p)) with | (Option.some _) => (match (match (match (r_nclear r_mode.r_Exclusive (r_src.r_Loc x_r_p) (r_nl x_r_nm)) with | true => (r_place_readyb localPort_g_1 x_r_p) | false => false) with | true => (r_place_readyb localPort_g_1 (Prod.mk (r_fst x_r_p) (r_app (r_snd x_r_p) x_r_fs))) | false => false) with | true => (r_jobs8 x_r_d0 x_r_ls x_r_free x_r_rest (r_swriters x_r_nm (List.cons (r_writer.r_Writer x_r_n0 x_r_p x_r_fs) (r_sws x_r_nm))) localPort_g_1 x_r_k) | false => false) | Option.none => false))) | (r_job.r_SetMut x_r_n0 x_r_v) => (match x_r_free with | true => false | false => (match (r_extract x_r_n0 (r_sws x_r_nm)) with | (Option.some x_r_p) => (match x_r_p with | (Prod.mk x_r_w x_r_others) => (match (r_top_write x_r_d0 x_r_ls (r_nlocks (r_sact x_r_nm) x_r_others) localPort_g_1 (r_access.r_Owner (r_subplace (match x_r_w with | (r_writer.r_Writer _ x_r_root _) => x_r_root) (match x_r_w with | (r_writer.r_Writer _ _ x_r_fields) => x_r_fields))) (r_shape x_r_v)) with | (Option.some x_r_g') => (r_jobs8 x_r_d0 x_r_ls x_r_free x_r_rest x_r_nm x_r_g' x_r_k) | Option.none => false)) | Option.none => false)) | (r_job.r_LastMut x_r_n0) => (match (r_extract x_r_n0 (r_sws x_r_nm)) with | (Option.some x_r_p) => (match x_r_p with | (Prod.mk _ x_r_others) => (r_jobs8 x_r_d0 x_r_ls x_r_free x_r_rest (r_swriters x_r_nm x_r_others) localPort_g_1 x_r_k)) | Option.none => false) | (r_job.r_Watch x_r_n0 x_r_p x_r_fs) => (match x_r_free with | true => false | false => (match (r_sauth x_r_d0 x_r_ls r_mode.r_Shared (r_access.r_Owner x_r_p)) with | (Option.some _) => (match (match (match (r_nclear r_mode.r_Shared (r_src.r_Loc x_r_p) (r_nl x_r_nm)) with | true => (r_place_readyb localPort_g_1 x_r_p) | false => false) with | true => (r_place_readyb localPort_g_1 (Prod.mk (r_fst x_r_p) (r_app (r_snd x_r_p) x_r_fs))) | false => false) with | true => (r_jobs8 x_r_d0 x_r_ls x_r_free x_r_rest (r_sbind x_r_nm x_r_n0 (r_src.r_Loc x_r_p) x_r_fs) localPort_g_1 x_r_k) | false => false) | Option.none => false)) | (r_job.r_WatchAt x_r_n0 x_r_a0 x_r_fs) => (match x_r_free with | true => false | false => (match (r_sauth x_r_d0 x_r_ls r_mode.r_Shared x_r_a0) with | (Option.some x_r_p) => (match x_r_p with | (Prod.mk x_r_s _) => (match (match (match (r_nclear r_mode.r_Shared x_r_s (r_nl x_r_nm)) with | true => (r_src_ready x_r_d0 localPort_g_1 x_r_s) | false => false) with | true => (r_src_ready x_r_d0 localPort_g_1 (r_sext x_r_s x_r_fs)) | false => false) with | true => (r_jobs8 x_r_d0 x_r_ls x_r_free x_r_rest (r_sbind x_r_nm x_r_n0 x_r_s x_r_fs) localPort_g_1 x_r_k) | false => false)) | Option.none => false)) | (r_job.r_TouchAt x_r_n0) => (match x_r_free with | true => false | false => (match (r_slookup x_r_n0 (r_sact x_r_nm)) with | (Option.some x_r_s0) => (match x_r_s0 with | r_sorigin.r_SScalar => false | (r_sorigin.r_SLoan x_r_s) => (match (r_src_ready x_r_d0 localPort_g_1 (r_sext x_r_s (r_sfx (r_ssx x_r_nm) x_r_n0))) with | true => (r_jobs8 x_r_d0 x_r_ls x_r_free x_r_rest x_r_nm localPort_g_1 x_r_k) | false => false)) | Option.none => false)) | (r_job.r_Alias x_r_dst x_r_src0) => (match (r_schange x_r_nm (r_op.r_AssignView x_r_dst x_r_src0)) with | (Option.some x_r_nm') => (r_jobs8 x_r_d0 x_r_ls x_r_free x_r_rest x_r_nm' localPort_g_1 x_r_k) | Option.none => false) | (r_job.r_Last0 x_r_n0) => (match (r_schange x_r_nm (r_op.r_Last x_r_n0)) with | (Option.some x_r_nm') => (r_jobs8 x_r_d0 x_r_ls x_r_free x_r_rest x_r_nm' localPort_g_1 x_r_k) | Option.none => false) | (r_job.r_Touch x_r_n0) => (match x_r_free with | true => false | false => (match (r_snamed x_r_nm x_r_n0) with | (Option.some x_r_e) => (match (r_top_atom x_r_d0 x_r_ls (r_nl x_r_nm) localPort_g_1 x_r_e) with | (Option.some x_r_p) => (match x_r_p with | (Prod.mk _ x_r_g') => (r_jobs8 x_r_d0 x_r_ls x_r_free x_r_rest x_r_nm x_r_g' x_r_k)) | Option.none => false) | Option.none => false)) | (r_job.r_Inspect0 x_r_e) => (match x_r_free with | true => false | false => (match (r_top_atom x_r_d0 x_r_ls (r_nl x_r_nm) localPort_g_1 x_r_e) with | (Option.some x_r_p) => (match x_r_p with | (Prod.mk _ x_r_g') => (r_jobs8 x_r_d0 x_r_ls x_r_free x_r_rest x_r_nm x_r_g' x_r_k)) | Option.none => false)) | (r_job.r_Assign x_r_x x_r_e) => (match x_r_free with | true => false | false => (match (r_top_atom x_r_d0 x_r_ls (r_nl x_r_nm) localPort_g_1 x_r_e) with | (Option.some x_r_p) => (match x_r_p with | (Prod.mk x_r_t localPort_g_2) => (match (r_top_write x_r_d0 x_r_ls (r_nl x_r_nm) localPort_g_2 x_r_x x_r_t) with | (Option.some localPort_g_3) => (r_jobs8 x_r_d0 x_r_ls x_r_free x_r_rest x_r_nm localPort_g_3 x_r_k) | Option.none => false)) | Option.none => false)) | (r_job.r_RetireLocal x_r_slot) => (match x_r_free with | true => false | false => (match (r_sauth x_r_d0 x_r_ls r_mode.r_Exclusive (r_access.r_Owner (Prod.mk x_r_slot List.nil))) with | (Option.some _) => (match (r_clear_facts localPort_g_1 (Prod.mk x_r_slot List.nil)) with | (Option.some x_r_g') => (match (r_nclear r_mode.r_Exclusive (r_src.r_Loc (Prod.mk x_r_slot List.nil)) (r_nl x_r_nm)) with | true => (r_jobs8 x_r_d0 x_r_ls x_r_free x_r_rest x_r_nm x_r_g' x_r_k) | false => false) | Option.none => false) | Option.none => false)) | r_job.r_Raise => true | (r_job.r_Assert x_r_b) => (match x_r_b with | true => (r_jobs8 x_r_d0 x_r_ls x_r_free x_r_rest x_r_nm localPort_g_1 x_r_k) | false => true) | (r_job.r_Hook _) => (r_jobs8 x_r_d0 x_r_ls x_r_free x_r_rest x_r_nm localPort_g_1 x_r_k)))
def r_origin_eqb (x_r_a : r_sorigin) (x_r_b : r_sorigin) : Bool :=
  (match x_r_a with | r_sorigin.r_SScalar => (match x_r_b with | r_sorigin.r_SScalar => true | (r_sorigin.r_SLoan _) => false) | (r_sorigin.r_SLoan x_r_s) => (match x_r_b with | r_sorigin.r_SScalar => false | (r_sorigin.r_SLoan x_r_s') => (r_src_eqb x_r_s x_r_s')))
def r_pair_eqb {A1 : Type} {A2 : Type} (x_r_ea : (A1 → (A1 → Bool))) (x_r_eb : (A2 → (A2 → Bool))) (x_r_x : (Prod A1 A2)) (x_r_y : (Prod A1 A2)) : Bool :=
  (match (x_r_ea (r_fst x_r_x) (r_fst x_r_y)) with | true => (x_r_eb (r_snd x_r_x) (r_snd x_r_y)) | false => false)
def r_writer_eqb (x_r_a : r_writer) (x_r_b : r_writer) : Bool :=
  (match (match (match (r_eqb0 (match x_r_a with | (r_writer.r_Writer x_r_key _ _) => x_r_key) (match x_r_b with | (r_writer.r_Writer x_r_key _ _) => x_r_key)) with | true => (r_eqb0 (r_fst (match x_r_a with | (r_writer.r_Writer _ x_r_root _) => x_r_root)) (r_fst (match x_r_b with | (r_writer.r_Writer _ x_r_root _) => x_r_root))) | false => false) with | true => (r_path_eqb (r_snd (match x_r_a with | (r_writer.r_Writer _ x_r_root _) => x_r_root)) (r_snd (match x_r_b with | (r_writer.r_Writer _ x_r_root _) => x_r_root))) | false => false) with | true => (r_path_eqb (match x_r_a with | (r_writer.r_Writer _ _ x_r_fields) => x_r_fields) (match x_r_b with | (r_writer.r_Writer _ _ x_r_fields) => x_r_fields)) | false => false)
def r_snm_eqb (x_r_a : r_snm) (x_r_b : r_snm) : Bool :=
  (match (match (r_list_eqb (r_pair_eqb r_eqb0 r_origin_eqb) (r_sact x_r_a) (r_sact x_r_b)) with | true => (r_list_eqb (r_pair_eqb r_eqb0 r_path_eqb) (r_ssx x_r_a) (r_ssx x_r_b)) | false => false) with | true => (r_list_eqb r_writer_eqb (r_sws x_r_a) (r_sws x_r_b)) | false => false)
abbrev r_row8  := (Prod (Prod (Prod Nat r_facts) (List r_lj)) r_snm)
def r_present8 (x_r_rows : (List r_row8)) (x_r_q : Nat) (localPort_g_1 : r_facts) (x_r_ls : (List r_lj)) (x_r_nm : r_snm) : Bool :=
  (r_existsb (fun x_r_r => (match (match (match (r_eqb0 (r_fst (r_fst (r_fst x_r_r))) x_r_q) with | true => (r_facts_eqb (r_snd (r_fst (r_fst x_r_r))) localPort_g_1) | false => false) with | true => (r_list_eqb r_lj_eqb (r_snd (r_fst x_r_r)) x_r_ls) | false => false) with | true => (r_snm_eqb (r_snd x_r_r) x_r_nm) | false => false)) x_r_rows)
def r_eval8 (localPort_g_1 : r_program) (x_r_d0 : r_definition) (x_r_ls : (List r_level)) (x_r_n0 : (List (Prod r_mode r_src))) (x_r_ss : (List (List (Prod r_mode r_src)))) (localPort_g_2 : r_facts) (x_r_e : r_expression) (x_r_k : (r_ty → (r_facts → Bool))) : Bool :=
  (match x_r_ss with | List.nil => (match x_r_e with | (r_expression.r_Atom x_r_a) => (match (r_top_atom x_r_d0 x_r_ls x_r_n0 localPort_g_2 x_r_a) with | (Option.some x_r_p) => (match x_r_p with | (Prod.mk x_r_t x_r_g') => (x_r_k x_r_t x_r_g')) | Option.none => false) | (r_expression.r_Call _ _) => (r_eval5 localPort_g_1 x_r_d0 x_r_ls (r_app x_r_ss (List.cons x_r_n0 List.nil)) localPort_g_2 x_r_e x_r_k)) | (List.cons _ _) => (r_eval5 localPort_g_1 x_r_d0 x_r_ls (r_app x_r_ss (List.cons x_r_n0 List.nil)) localPort_g_2 x_r_e x_r_k))
def r_unw8 (localPort_g_1 : r_program) (x_r_d0 : r_definition) (x_r_rows : (List r_row8)) (x_r_give : (r_ty → (r_facts → Bool))) (x_r_ls : (List r_lj)) (x_r_nm : r_snm) (localPort_g_2 : r_facts) (x_r_w : r_swhy) : Bool :=
  (match x_r_ls with | List.nil => (match x_r_w with | (r_swhy.r_WReturn x_r_t) => (x_r_give x_r_t localPort_g_2) | (r_swhy.r_WView x_r_n0 x_r_fs) => (r_view_ok x_r_d0 x_r_n0 x_r_fs) | _ => false) | (List.cons x_r_l0 x_r_r) => (match x_r_l0 with | (Prod.mk x_r_l x_r_js) => (r_jobs8 x_r_d0 (r_map r_fst x_r_ls) (r_is_view x_r_w) x_r_js x_r_nm localPort_g_2 (fun x_r_nm' x_r_g' => (match x_r_w with | (r_swhy.r_WFall x_r_q) => (r_present8 x_r_rows x_r_q x_r_g' x_r_r x_r_nm') | r_swhy.r_WAgain => (match (r_bnd x_r_l) with | r_boundary.r_Block => (r_unw8 localPort_g_1 x_r_d0 x_r_rows x_r_give x_r_r x_r_nm' x_r_g' x_r_w) | (r_boundary.r_Iter x_r_h _) => (r_present8 x_r_rows x_r_h x_r_g' x_r_r x_r_nm')) | (r_swhy.r_WBreak x_r_t) => (match (r_bnd x_r_l) with | r_boundary.r_Block => (r_unw8 localPort_g_1 x_r_d0 x_r_rows x_r_give x_r_r x_r_nm' x_r_g' x_r_w) | (r_boundary.r_Iter _ x_r_dest) => (match (match localPort_g_1 with | (r_program.r_Program _ _ x_r_receive) => (x_r_receive x_r_dest)) with | (Option.some x_r_p) => (match x_r_p with | (Prod.mk x_r_a x_r_q) => (match (r_top_write x_r_d0 (r_map r_fst x_r_r) (r_nl x_r_nm') x_r_g' x_r_a x_r_t) with | (Option.some x_r_g'') => (r_present8 x_r_rows x_r_q x_r_g'' x_r_r x_r_nm') | Option.none => false)) | Option.none => false)) | _ => (r_unw8 localPort_g_1 x_r_d0 x_r_rows x_r_give x_r_r x_r_nm' x_r_g' x_r_w))))))
def r_sink8 (localPort_g_1 : r_program) (x_r_d0 : r_definition) (x_r_rows : (List r_row8)) (x_r_give : (r_ty → (r_facts → Bool))) (x_r_ls : (List r_lj)) (x_r_nm : r_snm) (x_r_k : r_sink) (x_r_t : r_ty) (localPort_g_2 : r_facts) : Bool :=
  (match x_r_k with | (r_sink.r_Ignore x_r_q) => (r_present8 x_r_rows x_r_q localPort_g_2 x_r_ls x_r_nm) | (r_sink.r_Store x_r_a x_r_q) => (match (r_top_write x_r_d0 (r_map r_fst x_r_ls) (r_nl x_r_nm) localPort_g_2 x_r_a x_r_t) with | (Option.some x_r_g') => (r_present8 x_r_rows x_r_q x_r_g' x_r_ls x_r_nm) | Option.none => false) | (r_sink.r_Test x_r_y x_r_n0) => (match (match (r_shape_eqb x_r_t r_int_ty) with | true => (r_present8 x_r_rows x_r_y localPort_g_2 x_r_ls x_r_nm) | false => false) with | true => (r_present8 x_r_rows x_r_n0 localPort_g_2 x_r_ls x_r_nm) | false => false) | r_sink.r_Give => (r_unw8 localPort_g_1 x_r_d0 x_r_rows x_r_give x_r_ls x_r_nm localPort_g_2 (r_swhy.r_WReturn x_r_t)) | r_sink.r_Leave => (r_unw8 localPort_g_1 x_r_d0 x_r_rows x_r_give x_r_ls x_r_nm localPort_g_2 (r_swhy.r_WBreak x_r_t)) | _ => false)
def r_sel_check (x_r_d0 : r_definition) (x_r_rows : (List r_row8)) (x_r_ls : (List r_lj)) (x_r_nm : r_snm) (localPort_g_1 : r_facts) (x_r_mutb : Bool) (x_r_n0 : Nat) (x_r_p : r_place) (x_r_q : Nat) (x_r_zN : r_n) (x_r_t : r_ty) : Bool :=
  (match (r_ltb0 x_r_zN (r_of_nat (r_length (r_elements x_r_t)))) with | true => (match (r_nth_error (r_elements x_r_t) (r_to_nat0 x_r_zN)) with | (Option.some x_r_fs) => (r_jobs8 x_r_d0 (r_map r_fst x_r_ls) false (List.cons (match x_r_mutb with | true => (r_job.r_WatchMut x_r_n0 x_r_p x_r_fs) | false => (r_job.r_Watch x_r_n0 x_r_p x_r_fs)) List.nil) x_r_nm localPort_g_1 (fun x_r_nm' x_r_g' => (r_present8 x_r_rows x_r_q x_r_g' x_r_ls x_r_nm'))) | Option.none => false) | false => true)
def r_idx_check (x_r_d0 : r_definition) (x_r_rows : (List r_row8)) (x_r_ls : (List r_lj)) (x_r_nm : r_snm) (localPort_g_1 : (List (r_tree r_bit))) (x_r_mutb : Bool) (x_r_n0 : Nat) (x_r_p : r_place) (x_r_q : Nat) (x_r_z0 : r_z) : Bool :=
  (let x_r_m := (match x_r_mutb with | true => r_mode.r_Exclusive | false => r_mode.r_Shared); (match (r_leb0 r_z.r_Z0 x_r_z0) with | true => (match (r_sauth x_r_d0 (r_map r_fst x_r_ls) x_r_m (r_access.r_Owner x_r_p)) with | (Option.some _) => (match (r_nclear x_r_m (r_src.r_Loc x_r_p) (r_nl x_r_nm)) with | true => (match (r_get localPort_g_1 x_r_p) with | (Option.some x_r_x) => (r_sel_check x_r_d0 x_r_rows x_r_ls x_r_nm localPort_g_1 x_r_mutb x_r_n0 x_r_p x_r_q (r_to_N x_r_z0) (r_shape x_r_x)) | Option.none => false) | false => false) | Option.none => false) | false => false))
def r_view_cont8 (x_r_rows : (List r_row8)) (x_r_ls : (List r_lj)) (x_r_nm : r_snm) (x_r_d : r_definition) (x_r_gsym : (List (Option r_plan))) (localPort_g_1 : r_facts) (x_r_q : Nat) : Bool :=
  (match (match x_r_d with | (r_definition.r_Def _ x_r_returns _ _ _) => x_r_returns) with | (r_result.r_View x_r_m x_r_t x_r_o) => (let x_r_ns := (r_origin_indices (match x_r_d with | (r_definition.r_Def x_r_parameters _ _ _ _) => x_r_parameters) x_r_o); (match (r_vfp x_r_gsym x_r_m x_r_ns) with | (Option.some x_r_fp) => (r_forallb (fun x_r_n0 => (match (r_nth_error (match x_r_d with | (r_definition.r_Def x_r_parameters _ _ _ _) => x_r_parameters) x_r_n0) with | (Option.some x_r_p) => (match x_r_p with | (Prod.mk _ x_r_input) => (match (r_nth_error x_r_gsym x_r_n0) with | (Option.some x_r_o0) => (match x_r_o0 with | (Option.some x_r_p1) => (match x_r_p1 with | (Prod.mk x_r_p2 x_r_chn) => (match x_r_p2 with | (Prod.mk _ x_r_sn) => (r_forallb (fun x_r_fs => (match (r_negb (r_selectorb (match x_r_d with | (r_definition.r_Def x_r_parameters _ _ _ _) => x_r_parameters) x_r_m x_r_t x_r_o x_r_n0 x_r_fs)) with | true => true | false => (r_present8 x_r_rows x_r_q localPort_g_1 (List.cons (Prod.mk (r_level.r_LChild x_r_m (r_sext x_r_sn x_r_fs) x_r_chn x_r_fp) List.nil) x_r_ls) x_r_nm))) (r_paths_of x_r_input)))) | Option.none => false) | Option.none => false)) | Option.none => false)) x_r_ns) | Option.none => false)) | _ => false)
def r_finV8 (x_r_d0 : r_definition) (x_r_rows : (List r_row8)) (x_r_ls : (List (Prod r_level (List r_job)))) (x_r_nm : r_snm) (x_r_d : r_definition) (x_r_gsym : (List (Option r_plan))) (x_r_q : Nat) (x_r_g' : r_facts) : Bool :=
  (match (r_ready5 x_r_d0 (r_map r_fst x_r_ls) (List.cons (r_nl x_r_nm) List.nil) x_r_d x_r_gsym x_r_g') with | true => (r_view_cont8 x_r_rows x_r_ls x_r_nm x_r_d x_r_gsym x_r_g' x_r_q) | false => false)
def r_view_call8 (localPort_g_1 : r_program) (x_r_d0 : r_definition) (x_r_rows : (List r_row8)) (x_r_ls : (List r_lj)) (x_r_nm : r_snm) (localPort_g_2 : r_facts) (x_r_fn : Nat) (x_r_args : (List r_argument)) (x_r_q : Nat) : Bool :=
  (match (r_nth_error (match localPort_g_1 with | (r_program.r_Program x_r_functions _ _) => x_r_functions) x_r_fn) with | (Option.some x_r_p) => (match x_r_p with | (Prod.mk x_r_d _) => (match (match x_r_d with | (r_definition.r_Def _ x_r_returns _ _ _) => x_r_returns) with | (r_result.r_View _ _ _) => (match (r_valid_originb (match x_r_d with | (r_definition.r_Def x_r_parameters _ _ _ _) => x_r_parameters) (match x_r_d with | (r_definition.r_Def _ x_r_returns _ _ _) => x_r_returns)) with | true => (match (r_sym_reserve3 x_r_d0 (r_map r_fst x_r_ls) true List.nil (match x_r_d with | (r_definition.r_Def x_r_parameters _ _ _ _) => x_r_parameters) (r_map r_plain x_r_args)) with | (Option.some x_r_p0) => (match x_r_p0 with | (Prod.mk x_r_l x_r_gsym) => (match (r_ready5 x_r_d0 (r_map r_fst x_r_ls) (List.cons (r_nl x_r_nm) List.nil) x_r_d x_r_gsym localPort_g_2) with | true => (r_args5 (fun x_r_g' x_r_e' x_r_k' => (r_eval5 localPort_g_1 x_r_d0 (r_map r_fst x_r_ls) (List.cons x_r_l (List.cons (r_nl x_r_nm) List.nil)) x_r_g' x_r_e' x_r_k')) x_r_d0 (r_map r_fst x_r_ls) (List.cons x_r_l (List.cons (r_nl x_r_nm) List.nil)) (match x_r_d with | (r_definition.r_Def x_r_parameters _ _ _ _) => x_r_parameters) x_r_args localPort_g_2 (r_finV8 x_r_d0 x_r_rows x_r_ls x_r_nm x_r_d x_r_gsym x_r_q)) | false => false)) | Option.none => false) | false => false) | _ => false)) | Option.none => false)
def r_node8_ok (localPort_g_1 : r_program) (x_r_d0 : r_definition) (x_r_rows : (List r_row8)) (x_r_give : (r_ty → (r_facts → Bool))) (x_r_r : r_row8) : Bool :=
  (match x_r_r with | (Prod.mk x_r_p x_r_nm) => (match x_r_p with | (Prod.mk x_r_p0 x_r_ls) => (match x_r_p0 with | (Prod.mk x_r_pc localPort_g_2) => (let x_r_n0 := (r_nl x_r_nm); (match (r_wflb x_r_d0 (r_map r_fst x_r_ls)) with | true => (match (match localPort_g_1 with | (r_program.r_Program _ x_r_code _) => (x_r_code x_r_pc)) with | (Option.some x_r_n1) => (match x_r_n1 with | (r_node.r_ReadMut x_r_n2 x_r_k) => (match (r_extract x_r_n2 (r_sws x_r_nm)) with | (Option.some x_r_p1) => (match x_r_p1 with | (Prod.mk x_r_w x_r_others) => (match (r_public_sink x_r_k) with | true => (match (r_top_atom x_r_d0 (r_map r_fst x_r_ls) (r_nlocks (r_sact x_r_nm) x_r_others) localPort_g_2 (r_expr.r_CopyInt (r_access.r_Owner (r_subplace (match x_r_w with | (r_writer.r_Writer _ x_r_root _) => x_r_root) (match x_r_w with | (r_writer.r_Writer _ _ x_r_fields) => x_r_fields))))) with | (Option.some x_r_p2) => (match x_r_p2 with | (Prod.mk x_r_t x_r_g') => (r_sink8 localPort_g_1 x_r_d0 x_r_rows x_r_give x_r_ls x_r_nm x_r_k x_r_t x_r_g')) | Option.none => false) | false => false)) | Option.none => false) | (r_node.r_ReadNamed x_r_n2 x_r_k) => (match (r_snamed x_r_nm x_r_n2) with | (Option.some x_r_e) => (match (r_public_sink x_r_k) with | true => (r_eval8 localPort_g_1 x_r_d0 (r_map r_fst x_r_ls) x_r_n0 List.nil localPort_g_2 (r_expression.r_Atom x_r_e) (fun x_r_t x_r_g' => (r_sink8 localPort_g_1 x_r_d0 x_r_rows x_r_give x_r_ls x_r_nm x_r_k x_r_t x_r_g'))) | false => false) | Option.none => false) | (r_node.r_Eval x_r_e x_r_k) => (match x_r_k with | (r_sink.r_IndexMut x_r_n2 x_r_p1 x_r_q) => (match x_r_e with | (r_expression.r_Atom x_r_e0) => (match x_r_e0 with | (r_expr.r_Lit x_r_v) => (match x_r_v with | (r_tree.r_Int x_r_z0) => (r_idx_check x_r_d0 x_r_rows x_r_ls x_r_nm localPort_g_2 true x_r_n2 x_r_p1 x_r_q x_r_z0) | _ => false) | _ => false) | (r_expression.r_Call _ _) => false) | (r_sink.r_IndexInto x_r_n2 x_r_p1 x_r_q) => (match x_r_e with | (r_expression.r_Atom x_r_e0) => (match x_r_e0 with | (r_expr.r_Lit x_r_v) => (match x_r_v with | (r_tree.r_Int x_r_z0) => (r_idx_check x_r_d0 x_r_rows x_r_ls x_r_nm localPort_g_2 false x_r_n2 x_r_p1 x_r_q x_r_z0) | _ => false) | _ => false) | (r_expression.r_Call _ _) => false) | (r_sink.r_BindView x_r_q) => (match x_r_e with | (r_expression.r_Atom _) => false | (r_expression.r_Call x_r_fn x_r_args) => (r_view_call8 localPort_g_1 x_r_d0 x_r_rows x_r_ls x_r_nm localPort_g_2 x_r_fn x_r_args x_r_q)) | _ => (match (r_public_sink x_r_k) with | true => (r_eval8 localPort_g_1 x_r_d0 (r_map r_fst x_r_ls) x_r_n0 List.nil localPort_g_2 x_r_e (fun x_r_t x_r_g' => (r_sink8 localPort_g_1 x_r_d0 x_r_rows x_r_give x_r_ls x_r_nm x_r_k x_r_t x_r_g'))) | false => false)) | (r_node.r_Open x_r_b x_r_q) => (r_present8 x_r_rows x_r_q localPort_g_2 (List.cons (Prod.mk (r_level.r_LOpen x_r_b) List.nil) x_r_ls) x_r_nm) | (r_node.r_Borrow x_r_m x_r_a x_r_q) => (match (r_sauth x_r_d0 (r_map r_fst x_r_ls) x_r_m x_r_a) with | (Option.some x_r_p1) => (match x_r_p1 with | (Prod.mk x_r_s x_r_ch) => (match (match (r_nclear x_r_m x_r_s x_r_n0) with | true => (r_src_ready x_r_d0 localPort_g_2 x_r_s) | false => false) with | true => (r_present8 x_r_rows x_r_q localPort_g_2 (List.cons (Prod.mk (r_level.r_LChild x_r_m x_r_s x_r_ch (List.cons (Prod.mk x_r_m x_r_s) List.nil)) List.nil) x_r_ls) x_r_nm) | false => false)) | Option.none => false) | (r_node.r_EndChild x_r_q) => (match x_r_ls with | List.nil => false | (List.cons x_r_l x_r_r0) => (match x_r_l with | (Prod.mk x_r_l0 x_r_l1) => (match x_r_l0 with | (r_level.r_LChild _ _ _ _) => (match x_r_l1 with | List.nil => (r_present8 x_r_rows x_r_q localPort_g_2 (List.cons (Prod.mk r_level.r_LHidden List.nil) x_r_r0) x_r_nm) | (List.cons _ _) => false) | _ => false))) | (r_node.r_Declare x_r_slot x_r_q) => (match x_r_ls with | List.nil => false | (List.cons x_r_l0 x_r_r0) => (match x_r_l0 with | (Prod.mk x_r_l x_r_js) => (r_present8 x_r_rows x_r_q localPort_g_2 (List.cons (Prod.mk x_r_l (r_declare x_r_slot x_r_js)) x_r_r0) x_r_nm))) | (r_node.r_Defer x_r_body0 x_r_q) => (match (r_forallb r_ordinary x_r_body0) with | true => (match x_r_ls with | List.nil => false | (List.cons x_r_l0 x_r_r0) => (match x_r_l0 with | (Prod.mk x_r_l x_r_js) => (r_present8 x_r_rows x_r_q localPort_g_2 (List.cons (Prod.mk x_r_l (r_app x_r_body0 x_r_js)) x_r_r0) x_r_nm))) | false => false) | (r_node.r_Perform x_r_a x_r_q) => (match (r_ordinary x_r_a) with | true => (r_jobs8 x_r_d0 (r_map r_fst x_r_ls) false (List.cons x_r_a List.nil) x_r_nm localPort_g_2 (fun x_r_nm' x_r_g' => (r_present8 x_r_rows x_r_q x_r_g' x_r_ls x_r_nm'))) | false => false) | (r_node.r_FallTo x_r_q) => (r_unw8 localPort_g_1 x_r_d0 x_r_rows x_r_give x_r_ls x_r_nm localPort_g_2 (r_swhy.r_WFall x_r_q)) | r_node.r_Continue => (r_unw8 localPort_g_1 x_r_d0 x_r_rows x_r_give x_r_ls x_r_nm localPort_g_2 r_swhy.r_WAgain) | (r_node.r_ReturnView0 x_r_n2 x_r_fs) => (match (r_view_ok x_r_d0 x_r_n2 x_r_fs) with | true => (r_unw8 localPort_g_1 x_r_d0 x_r_rows x_r_give x_r_ls x_r_nm localPort_g_2 (r_swhy.r_WView x_r_n2 x_r_fs)) | false => false) | _ => false) | Option.none => false) | false => false)))))
def r_clo_parts (x_r_caps : r_loans) (x_r_b : (Option r_body)) : (Prod (Prod Bool (List (Prod r_access Bool))) (List r_job)) :=
  (match x_r_b with | (Option.some x_r_a) => (Prod.mk (Prod.mk (r_boundb (r_length x_r_caps) x_r_a) (r_accesses x_r_a)) (r_invoke x_r_a)) | Option.none => (Prod.mk (Prod.mk true List.nil) List.nil))
def r_caps9 (x_r_d0 : r_definition) (x_r_cs : (List r_level)) (x_r_ls : (List r_level)) (x_r_n0 : (List (Prod r_mode r_src))) (localPort_g_1 : r_facts) (x_r_xs : r_loans) (x_r_k : ((List r_level) → Bool)) : Bool :=
  (match x_r_xs with | List.nil => (x_r_k x_r_cs) | (List.cons x_r_p0 x_r_rest) => (match x_r_p0 with | (Prod.mk x_r_m x_r_p) => (match (r_sauth x_r_d0 (r_app x_r_cs x_r_ls) x_r_m (r_access.r_Owner x_r_p)) with | (Option.some x_r_p1) => (match x_r_p1 with | (Prod.mk x_r_s x_r_ch) => (match (match (r_nclear x_r_m x_r_s x_r_n0) with | true => (r_src_ready x_r_d0 localPort_g_1 x_r_s) | false => false) with | true => (r_caps9 x_r_d0 (List.cons (r_level.r_LChild x_r_m x_r_s x_r_ch (List.cons (Prod.mk x_r_m x_r_s) List.nil)) x_r_cs) x_r_ls x_r_n0 localPort_g_1 x_r_rest x_r_k) | false => false)) | Option.none => false)))
def r_val9 (x_r_d0 : r_definition) (x_r_lv : (List r_level)) (x_r_n0 : (List (Prod r_mode r_src))) (localPort_g_1 : r_facts) (x_r_ts : (List (Prod r_access Bool))) (x_r_k : (r_facts → Bool)) : Bool :=
  (match x_r_ts with | List.nil => (x_r_k localPort_g_1) | (List.cons x_r_p x_r_rest) => (match x_r_p with | (Prod.mk x_r_a x_r_mut) => (match (match x_r_mut with | true => (match (r_sauth x_r_d0 x_r_lv r_mode.r_Exclusive x_r_a) with | (Option.some x_r_p0) => (match x_r_p0 with | (Prod.mk x_r_s _) => (r_nclear r_mode.r_Exclusive x_r_s x_r_n0)) | Option.none => false) | false => true) with | true => (match (r_top_atom x_r_d0 x_r_lv x_r_n0 localPort_g_1 (r_expr.r_CopyInt x_r_a)) with | (Option.some x_r_p0) => (match x_r_p0 with | (Prod.mk _ x_r_g') => (r_val9 x_r_d0 x_r_lv x_r_n0 x_r_g' x_r_rest x_r_k)) | Option.none => false) | false => false)))
def r_cj9 (x_r_d0 : r_definition) (x_r_lv : (List r_level)) (x_r_n0 : (List (Prod r_mode r_src))) (localPort_g_1 : r_facts) (x_r_js : (List r_job)) (x_r_k : (r_facts → Bool)) : Bool :=
  (match x_r_js with | List.nil => (x_r_k localPort_g_1) | (List.cons x_r_j x_r_rest) => (match x_r_j with | (r_job.r_Inspect0 x_r_e) => (match (r_top_atom x_r_d0 x_r_lv x_r_n0 localPort_g_1 x_r_e) with | (Option.some x_r_p) => (match x_r_p with | (Prod.mk _ x_r_g') => (r_cj9 x_r_d0 x_r_lv x_r_n0 x_r_g' x_r_rest x_r_k)) | Option.none => false) | (r_job.r_Assign x_r_a x_r_e) => (match (r_top_atom x_r_d0 x_r_lv x_r_n0 localPort_g_1 x_r_e) with | (Option.some x_r_p) => (match x_r_p with | (Prod.mk x_r_t localPort_g_2) => (match (r_top_write x_r_d0 x_r_lv x_r_n0 localPort_g_2 x_r_a x_r_t) with | (Option.some localPort_g_3) => (r_cj9 x_r_d0 x_r_lv x_r_n0 localPort_g_3 x_r_rest x_r_k) | Option.none => false)) | Option.none => false) | _ => false))
def r_clo_ok (x_r_d0 : r_definition) (x_r_rows : (List r_row8)) (x_r_ls : (List r_lj)) (x_r_nm : r_snm) (localPort_g_1 : r_facts) (x_r_caps : r_loans) (x_r_b : (Option r_body)) (x_r_us : (List r_use)) (x_r_q : Nat) : Bool :=
  (match (r_clo_parts x_r_caps x_r_b) with | (Prod.mk x_r_p x_r_body0) => (match x_r_p with | (Prod.mk x_r_ok x_r_tests) => (match x_r_ok with | true => (match (r_uses_of x_r_body0 x_r_us) with | (Option.some x_r_js) => (r_caps9 x_r_d0 List.nil (r_map r_fst x_r_ls) (r_nl x_r_nm) localPort_g_1 (r_rev x_r_caps) (fun x_r_cs => (r_val9 x_r_d0 (r_app x_r_cs (r_map r_fst x_r_ls)) (r_nl x_r_nm) localPort_g_1 x_r_tests (fun localPort_g_2 => (r_cj9 x_r_d0 (r_app x_r_cs (r_map r_fst x_r_ls)) (r_nl x_r_nm) localPort_g_2 x_r_js (fun localPort_g_3 => (r_present8 x_r_rows x_r_q localPort_g_3 x_r_ls x_r_nm))))))) | Option.none => false) | false => false)))
def r_node9_ok (localPort_g_1 : r_program) (x_r_d0 : r_definition) (x_r_rows : (List r_row8)) (x_r_give : (r_ty → (r_facts → Bool))) (x_r_r : r_row8) : Bool :=
  (match (r_node8_ok localPort_g_1 x_r_d0 x_r_rows x_r_give x_r_r) with | true => true | false => (match x_r_r with | (Prod.mk x_r_p x_r_nm) => (match x_r_p with | (Prod.mk x_r_p0 x_r_ls) => (match x_r_p0 with | (Prod.mk x_r_pc localPort_g_2) => (match (r_wflb x_r_d0 (r_map r_fst x_r_ls)) with | true => (match (match localPort_g_1 with | (r_program.r_Program _ x_r_code _) => (x_r_code x_r_pc)) with | (Option.some x_r_n0) => (match x_r_n0 with | (r_node.r_WithClosure x_r_caps x_r_b x_r_us x_r_q) => (r_clo_ok x_r_d0 x_r_rows x_r_ls x_r_nm localPort_g_2 x_r_caps x_r_b x_r_us x_r_q) | _ => false) | Option.none => false) | false => false)))))
def r_validate9_fn (localPort_g_1 : r_program) (x_r_d : r_definition) (x_r_entry : Nat) (x_r_rows : (List r_row8)) : Bool :=
  (match (r_present8 x_r_rows x_r_entry (r_entry_facts x_r_d) List.nil r_no_names) with | true => (r_forallb (r_node9_ok localPort_g_1 x_r_d x_r_rows (r_give3_fn x_r_d)) x_r_rows) | false => false)
abbrev r_iface  := (Nat → (Option (Prod (Prod Nat r_formals) r_ty)))
def r_passing_eqb (x_r_a : r_passing) (x_r_b : r_passing) : Bool :=
  (match x_r_a with | r_passing.r_ByBorrow => (match x_r_b with | r_passing.r_ByBorrow => true | _ => false) | r_passing.r_ByMut => (match x_r_b with | r_passing.r_ByMut => true | _ => false) | r_passing.r_ByTake => (match x_r_b with | r_passing.r_ByTake => true | _ => false))
def r_formals_eqb (x_r_xs : r_formals) (x_r_ys : r_formals) : Bool :=
  (match (r_eqb0 (r_length x_r_xs) (r_length x_r_ys)) with | true => (r_forallb (fun x_r_pat => (match x_r_pat with | (Prod.mk x_r_y x_r_y0) => (match x_r_y with | (Prod.mk x_r_p x_r_t) => (match x_r_y0 with | (Prod.mk x_r_q x_r_u) => (match (r_passing_eqb x_r_p x_r_q) with | true => (r_shape_eqb x_r_t x_r_u) | false => false))))) (r_combine x_r_xs x_r_ys)) | false => false)
def r_owned_eqb (x_r_r : r_result) (x_r_tr : r_ty) : Bool :=
  (match x_r_r with | (r_result.r_Owned x_r_t) => (r_shape_eqb x_r_t x_r_tr) | _ => false)
def r_inst_node (localPort_own_4 : (Nat → (Option (Prod Nat Nat)))) (x_r_pc : Nat) (x_r_op0 : r_node) : (Option r_node) :=
  (match x_r_op0 with | (r_node.r_PassCallback _ x_r_r _ x_r_caps x_r_args x_r_dst) => (Option.some (r_node.r_Eval (r_expression.r_Call x_r_r (r_app (r_map (fun x_r_x => (r_argument.r_Lend x_r_x)) x_r_caps) x_r_args)) x_r_dst)) | (r_node.r_ApplyCallback x_r_args x_r_dst) => (match (localPort_own_4 x_r_pc) with | (Option.some x_r_p) => (match x_r_p with | (Prod.mk x_r_count x_r_phi) => (Option.some (r_node.r_Eval (r_expression.r_Call x_r_phi (r_app (r_forward x_r_count) x_r_args)) x_r_dst))) | Option.none => Option.none) | _ => (Option.some x_r_op0))
def r_inst (localPort_g_1 : r_program) (localPort_own_4 : (Nat → (Option (Prod Nat Nat)))) (localPort_ph_5 : (List (Prod r_definition Nat))) : r_program :=
  (r_program.r_Program (r_app (match localPort_g_1 with | (r_program.r_Program x_r_functions _ _) => x_r_functions) localPort_ph_5) (fun x_r_pc => (match (match localPort_g_1 with | (r_program.r_Program _ x_r_code _) => (x_r_code x_r_pc)) with | (Option.some x_r_op0) => (r_inst_node localPort_own_4 x_r_pc x_r_op0) | Option.none => Option.none)) (match localPort_g_1 with | (r_program.r_Program _ _ x_r_receive) => x_r_receive))
def r_plain_fn (localPort_g_1 : r_program) (localPort_ifc_6 : r_iface) (x_r_fn : Nat) : Bool :=
  (match (r_nth_error (match localPort_g_1 with | (r_program.r_Program x_r_functions _ _) => x_r_functions) x_r_fn) with | (Option.some x_r_p) => (match x_r_p with | (Prod.mk _ x_r_en) => (match (localPort_ifc_6 x_r_en) with | (Option.some _) => false | Option.none => true)) | Option.none => false)
mutual
def r_plain_e (x_r_g : r_program) (x_r_ifc : r_iface) (x_r_e : r_expression) : Bool :=
  (match x_r_e with | (r_expression.r_Atom _) => true | (r_expression.r_Call x_r_fn x_r_args) => (match (r_plain_fn x_r_g x_r_ifc x_r_fn) with | true => (plainArgs x_r_g x_r_ifc x_r_args) | false => false))
termination_by sizeOf x_r_e
decreasing_by simp_wf; omega
def plainArgs (g : r_program) (i : r_iface) (xs : List r_argument) : Bool :=
  match xs with
  | [] => true
  | .r_TakeExpr e :: rest => r_plain_e g i e && plainArgs g i rest
  | _ :: rest => plainArgs g i rest
termination_by sizeOf xs
decreasing_by all_goals simp_wf; omega
end
def r_plain_arg (localPort_g_1 : r_program) (localPort_ifc_6 : r_iface) (x_r_a : r_argument) : Bool :=
  (match x_r_a with | (r_argument.r_TakeExpr x_r_e) => (r_plain_e localPort_g_1 localPort_ifc_6 x_r_e) | _ => true)
def r_cbrow (localPort_g_1 : r_program) (localPort_ifc_6 : r_iface) (localPort_own_4 : (Nat → (Option (Prod Nat Nat)))) (localPort_ph_5 : (List (Prod r_definition Nat))) (x_r_fif : (Option (Prod (Prod Nat r_formals) r_ty))) (x_r_pc : Nat) : Bool :=
  (match (match localPort_g_1 with | (r_program.r_Program _ x_r_code _) => (x_r_code x_r_pc)) with | (Option.some x_r_n0) => (match x_r_n0 with | (r_node.r_PassCallback x_r_body0 x_r_r x_r_fn x_r_caps x_r_args x_r_dst) => (match (r_forallb (r_plain_arg localPort_g_1 localPort_ifc_6) x_r_args) with | true => (match (r_nth_error (match localPort_g_1 with | (r_program.r_Program x_r_functions _ _) => x_r_functions) x_r_r) with | (Option.some x_r_p) => (match x_r_p with | (Prod.mk x_r_dr x_r_er) => (match (r_nth_error (match localPort_g_1 with | (r_program.r_Program x_r_functions _ _) => x_r_functions) x_r_fn) with | (Option.some x_r_p0) => (match x_r_p0 with | (Prod.mk x_r_lifted x_r_tgt) => (match (match (match (match (match (r_public_sink x_r_dst) with | true => (r_owned_signature x_r_dr) | false => false) with | true => (r_owned_signature x_r_lifted) | false => false) with | true => (r_capture_prefix (r_length x_r_caps) (match x_r_dr with | (r_definition.r_Def x_r_parameters _ _ _ _) => x_r_parameters) (match x_r_lifted with | (r_definition.r_Def x_r_parameters _ _ _ _) => x_r_parameters)) | false => false) with | true => (r_receiver_ok localPort_g_1 (r_length x_r_caps) x_r_body0 x_r_er) | false => false) with | true => (match (localPort_ifc_6 x_r_er) with | (Option.some x_r_p1) => (match x_r_p1 with | (Prod.mk x_r_p2 x_r_tr) => (match x_r_p2 with | (Prod.mk x_r_count x_r_tp) => (match (match (match (r_eqb0 x_r_count (r_length x_r_caps)) with | true => (r_formals_eqb (match x_r_lifted with | (r_definition.r_Def x_r_parameters _ _ _ _) => x_r_parameters) x_r_tp) | false => false) with | true => (r_owned_eqb (match x_r_lifted with | (r_definition.r_Def _ x_r_returns _ _ _) => x_r_returns) x_r_tr) | false => false) with | true => (match (localPort_ifc_6 x_r_tgt) with | (Option.some _) => false | Option.none => true) | false => false))) | Option.none => false) | false => false)) | Option.none => false)) | Option.none => false) | false => false) | (r_node.r_ApplyCallback x_r_args x_r_dst) => (match (match (r_forallb (r_plain_arg localPort_g_1 localPort_ifc_6) x_r_args) with | true => (r_public_sink x_r_dst) | false => false) with | true => (match x_r_fif with | (Option.some x_r_p) => (match x_r_p with | (Prod.mk x_r_p0 x_r_tr) => (match x_r_p0 with | (Prod.mk x_r_count x_r_tp) => (match (localPort_own_4 x_r_pc) with | (Option.some x_r_p1) => (match x_r_p1 with | (Prod.mk x_r_count' x_r_phi) => (match (r_eqb0 x_r_count x_r_count') with | true => (match (r_nth_error (match (r_inst localPort_g_1 localPort_own_4 localPort_ph_5) with | (r_program.r_Program x_r_functions _ _) => x_r_functions) x_r_phi) with | (Option.some x_r_p2) => (match x_r_p2 with | (Prod.mk x_r_dph _) => (match (r_formals_eqb (match x_r_dph with | (r_definition.r_Def x_r_parameters _ _ _ _) => x_r_parameters) x_r_tp) with | true => (r_owned_eqb (match x_r_dph with | (r_definition.r_Def _ x_r_returns _ _ _) => x_r_returns) x_r_tr) | false => false)) | Option.none => false) | false => false)) | Option.none => false))) | Option.none => false) | false => false) | (r_node.r_Eval x_r_e _) => (r_plain_e localPort_g_1 localPort_ifc_6 x_r_e) | _ => true) | Option.none => true)
def r_rows_cb (localPort_g_1 : r_program) (localPort_ifc_6 : r_iface) (localPort_own_4 : (Nat → (Option (Prod Nat Nat)))) (localPort_ph_5 : (List (Prod r_definition Nat))) (x_r_fif : (Option (Prod (Prod Nat r_formals) r_ty))) (x_r_rows : (List r_row8)) : Bool :=
  (r_forallb (fun x_r_r => (match x_r_r with | (Prod.mk x_r_y _) => (match x_r_y with | (Prod.mk x_r_y1 _) => (match x_r_y1 with | (Prod.mk x_r_pc _) => (r_cbrow localPort_g_1 localPort_ifc_6 localPort_own_4 localPort_ph_5 x_r_fif x_r_pc))))) x_r_rows)
def r_validate10 (localPort_g_1 : r_program) (localPort_ifc_6 : r_iface) (localPort_own_4 : (Nat → (Option (Prod Nat Nat)))) (localPort_ph_5 : (List (Prod r_definition Nat))) (localPort_evidence_7 : (List (List r_row8))) (x_r_pc : Nat) (x_r_f0 : r_facts) (localPort_main_rows_8 : (List r_row8)) (x_r_t0 : r_ty) (localPort_g_2 : r_facts) : Bool :=
  (match (match (match (match (r_eqb0 (r_length localPort_evidence_7) (r_length (match localPort_g_1 with | (r_program.r_Program x_r_functions _ _) => x_r_functions))) with | true => (r_forallb (fun x_r_x => (match x_r_x with | (Prod.mk x_r_y x_r_rows) => (match x_r_y with | (Prod.mk x_r_d x_r_entry) => (match (r_validate9_fn (r_inst localPort_g_1 localPort_own_4 localPort_ph_5) x_r_d x_r_entry x_r_rows) with | true => (r_rows_cb localPort_g_1 localPort_ifc_6 localPort_own_4 localPort_ph_5 (localPort_ifc_6 x_r_entry) x_r_rows) | false => false)))) (r_combine (match localPort_g_1 with | (r_program.r_Program x_r_functions _ _) => x_r_functions) localPort_evidence_7)) | false => false) with | true => (r_present8 localPort_main_rows_8 x_r_pc x_r_f0 List.nil r_no_names) | false => false) with | true => (r_forallb (r_node9_ok (r_inst localPort_g_1 localPort_own_4 localPort_ph_5) (r_main_d x_r_t0) localPort_main_rows_8 (r_give3_main x_r_t0 localPort_g_2)) localPort_main_rows_8) | false => false) with | true => (r_rows_cb localPort_g_1 localPort_ifc_6 localPort_own_4 localPort_ph_5 Option.none localPort_main_rows_8) | false => false)
def r_graph (x_r_a : Nat) (x_r_b : Nat) : r_program :=
  (r_program.r_Program List.nil (r_nth_error (List.cons (r_node.r_Open r_boundary.r_Block 1) (List.cons (r_node.r_Eval (r_expression.r_Atom (r_expr.r_CopyInt (r_access.r_Owner (Prod.mk 0 List.nil)))) (r_sink.r_Test 2 3)) (List.cons (r_node.r_Defer (List.cons (r_job.r_Hook x_r_a) List.nil) 4) (List.cons (r_node.r_Defer (List.cons (r_job.r_Hook x_r_b) List.nil) 4) (List.cons (r_node.r_FallTo 5) (List.cons (r_node.r_Eval (r_expression.r_Atom (r_expr.r_Lit (r_int_val (r_z.r_Zpos (r_positive.r_XI (r_positive.r_XO (r_positive.r_XO r_positive.r_XH))))))) r_sink.r_Give) List.nil))))))) (fun _ => Option.none))
def r_f : r_facts :=
  (List.cons (r_tree.r_Int true) List.nil)
def r_outside (x_r_pc : Nat) : r_row8 :=
  (Prod.mk (Prod.mk (Prod.mk x_r_pc r_f) List.nil) r_no_names)
def r_inside (x_r_pc : Nat) (x_r_js : (List r_job)) : r_row8 :=
  (Prod.mk (Prod.mk (Prod.mk x_r_pc r_f) (List.cons (Prod.mk (r_level.r_LOpen r_boundary.r_Block) x_r_js) List.nil)) r_no_names)
def r_pending (x_r_n0 : Nat) : r_row8 :=
  (r_inside 4 (List.cons (r_job.r_Hook x_r_n0) List.nil))
def r_table (x_r_joins : (List r_row8)) : (List r_row8) :=
  (r_app (List.cons (r_outside 0) (List.cons (r_inside 1 List.nil) (List.cons (r_inside 2 List.nil) (List.cons (r_inside 3 List.nil) List.nil)))) (r_app x_r_joins (List.cons (r_outside 5) List.nil)))
def r_check (x_r_a : Nat) (x_r_b : Nat) (x_r_joins : (List r_row8)) : Bool :=
  (r_validate10 (r_graph x_r_a x_r_b) (fun _ => Option.none) (fun _ => Option.none) List.nil List.nil 0 r_f (r_table x_r_joins) r_int_ty r_f)
def r_scopedb (x_r_d0 : r_definition) : Bool :=
  (match (match x_r_d0 with | (r_definition.r_Def _ x_r_returns _ _ _) => x_r_returns) with | (r_result.r_Scoped _ _) => (r_valid_originb (match x_r_d0 with | (r_definition.r_Def x_r_parameters _ _ _ _) => x_r_parameters) (match x_r_d0 with | (r_definition.r_Def _ x_r_returns _ _ _) => x_r_returns)) | _ => false)
def r_scoped_ret11 (x_r_d0 : r_definition) (x_r_t : r_ty) : Bool :=
  (match (match x_r_d0 with | (r_definition.r_Def _ x_r_returns _ _ _) => x_r_returns) with | (r_result.r_Scoped x_r_u _) => (match (r_shape_eqb x_r_t x_r_u) with | true => (r_valid_originb (match x_r_d0 with | (r_definition.r_Def x_r_parameters _ _ _ _) => x_r_parameters) (match x_r_d0 with | (r_definition.r_Def _ x_r_returns _ _ _) => x_r_returns)) | false => false) | _ => false)
def r_unwH (x_r_d0 : r_definition) (x_r_ls : (List r_lj)) (x_r_nm : r_snm) (localPort_g_1 : r_facts) (x_r_t : r_ty) : Bool :=
  (match x_r_ls with | List.nil => (r_scoped_ret11 x_r_d0 x_r_t) | (List.cons x_r_l x_r_r) => (match x_r_l with | (Prod.mk _ x_r_js) => (r_jobs8 x_r_d0 (r_map r_fst x_r_ls) true x_r_js x_r_nm localPort_g_1 (fun x_r_nm' x_r_g' => (r_unwH x_r_d0 x_r_r x_r_nm' x_r_g' x_r_t)))))
def r_hand11 (x_r_d0 : r_definition) (x_r_ls : (List r_lj)) (x_r_nm : r_snm) (localPort_g_1 : r_facts) (x_r_a : r_expr) : Bool :=
  (match (r_scopedb x_r_d0) with | true => (match (r_top_atom x_r_d0 (r_map r_fst x_r_ls) (r_nl x_r_nm) localPort_g_1 x_r_a) with | (Option.some x_r_p) => (match x_r_p with | (Prod.mk x_r_t x_r_g') => (r_unwH x_r_d0 x_r_ls x_r_nm x_r_g' x_r_t)) | Option.none => false) | false => false)
def r_idle (x_r_t : (r_tree r_bit)) : Bool :=
  (match x_r_t with | (r_tree.r_Int x_r_b) => (r_negb x_r_b) | (r_tree.r_Unit x_r_b) => (r_negb x_r_b) | (r_tree.r_Record x_r_l x_r_r) => (match (r_idle x_r_l) with | true => (r_idle x_r_r) | false => false))
def r_vacant (localPort_g_1 : r_facts) (x_r_x : Nat) : Bool :=
  (match (r_get localPort_g_1 (Prod.mk x_r_x List.nil)) with | (Option.some x_r_t) => (r_idle x_r_t) | Option.none => false)
def r_pin (x_r_x : Nat) : (Prod r_mode r_src) :=
  (Prod.mk r_mode.r_Shared (r_src.r_Loc (Prod.mk x_r_x List.nil)))
def r_scoped_cont11 (_ : r_program) (x_r_d0 : r_definition) (x_r_rows : (List r_row8)) (_ : (r_ty → (r_facts → Bool))) (x_r_ls : (List r_lj)) (x_r_nm : r_snm) (x_r_d : r_definition) (x_r_gsym : (List (Option r_plan))) (localPort_g_1 : r_facts) (x_r_k : r_sink) : Bool :=
  (match (match x_r_d with | (r_definition.r_Def _ x_r_returns _ _ _) => x_r_returns) with | (r_result.r_Scoped x_r_t x_r_o) => (match x_r_k with | (r_sink.r_Store x_r_a x_r_q) => (match x_r_a with | (r_access.r_Owner x_r_p) => (match x_r_p with | (Prod.mk x_r_x x_r_p0) => (match x_r_p0 with | List.nil => (match (r_origin_indices (match x_r_d with | (r_definition.r_Def x_r_parameters _ _ _ _) => x_r_parameters) x_r_o) with | List.nil => false | (List.cons x_r_n0 _) => (match (r_vfp x_r_gsym r_mode.r_Shared (r_origin_indices (match x_r_d with | (r_definition.r_Def x_r_parameters _ _ _ _) => x_r_parameters) x_r_o)) with | (Option.some x_r_fp) => (match (r_nth_error x_r_gsym x_r_n0) with | (Option.some x_r_o0) => (match x_r_o0 with | (Option.some x_r_p1) => (match x_r_p1 with | (Prod.mk x_r_p2 x_r_chn) => (match x_r_p2 with | (Prod.mk _ x_r_sn) => (match (match (r_vacant localPort_g_1 x_r_x) with | true => (r_wflb x_r_d0 (List.cons (r_level.r_LChild r_mode.r_Shared (r_sext x_r_sn List.nil) x_r_chn x_r_fp) (r_map r_fst x_r_ls))) | false => false) with | true => (match (r_top_write x_r_d0 (List.cons (r_level.r_LChild r_mode.r_Shared (r_sext x_r_sn List.nil) x_r_chn x_r_fp) (r_map r_fst x_r_ls)) (r_nl x_r_nm) localPort_g_1 (r_access.r_Owner (Prod.mk x_r_x List.nil)) x_r_t) with | (Option.some x_r_g') => (r_present8 x_r_rows x_r_q x_r_g' (List.cons (Prod.mk (r_level.r_LChild r_mode.r_Shared (r_sext x_r_sn List.nil) x_r_chn (List.cons (r_pin x_r_x) x_r_fp)) (List.cons (r_job.r_RetireLocal x_r_x) List.nil)) x_r_ls) x_r_nm) | Option.none => false) | false => false))) | Option.none => false) | Option.none => false) | Option.none => false)) | (List.cons _ _) => false)) | (r_access.r_Via _ _) => false) | _ => false) | _ => false)
def r_finS11 (localPort_g_1 : r_program) (x_r_d0 : r_definition) (x_r_rows : (List r_row8)) (x_r_give : (r_ty → (r_facts → Bool))) (x_r_ls : (List (Prod r_level (List r_job)))) (x_r_nm : r_snm) (x_r_d : r_definition) (x_r_gsym : (List (Option r_plan))) (x_r_k : r_sink) (x_r_g' : r_facts) : Bool :=
  (match (r_ready5 x_r_d0 (r_map r_fst x_r_ls) (List.cons (r_nl x_r_nm) List.nil) x_r_d x_r_gsym x_r_g') with | true => (r_scoped_cont11 localPort_g_1 x_r_d0 x_r_rows x_r_give x_r_ls x_r_nm x_r_d x_r_gsym x_r_g' x_r_k) | false => false)
def r_atom_ev (x_r_d0 : r_definition) (x_r_ls : (List r_level)) (x_r_ss : (List (List (Prod r_mode r_src)))) (localPort_g_1 : r_facts) (x_r_e : r_expression) (x_r_k : (r_ty → (r_facts → Bool))) : Bool :=
  (match x_r_e with | (r_expression.r_Atom x_r_a) => (r_atomK5 x_r_d0 x_r_ls x_r_ss localPort_g_1 x_r_a x_r_k) | (r_expression.r_Call _ _) => false)
def r_scoped_call11 (localPort_g_1 : r_program) (x_r_d0 : r_definition) (x_r_rows : (List r_row8)) (x_r_give : (r_ty → (r_facts → Bool))) (x_r_ls : (List r_lj)) (x_r_nm : r_snm) (localPort_g_2 : r_facts) (x_r_fn : Nat) (x_r_args : (List r_argument)) (x_r_k : r_sink) : Bool :=
  (match (r_nth_error (match localPort_g_1 with | (r_program.r_Program x_r_functions _ _) => x_r_functions) x_r_fn) with | (Option.some x_r_p) => (match x_r_p with | (Prod.mk x_r_d _) => (match (match x_r_d with | (r_definition.r_Def _ x_r_returns _ _ _) => x_r_returns) with | (r_result.r_Scoped _ _) => (match (r_valid_originb (match x_r_d with | (r_definition.r_Def x_r_parameters _ _ _ _) => x_r_parameters) (match x_r_d with | (r_definition.r_Def _ x_r_returns _ _ _) => x_r_returns)) with | true => (match (r_sym_reserve3 x_r_d0 (r_map r_fst x_r_ls) true List.nil (match x_r_d with | (r_definition.r_Def x_r_parameters _ _ _ _) => x_r_parameters) (r_map r_plain x_r_args)) with | (Option.some x_r_p0) => (match x_r_p0 with | (Prod.mk x_r_l x_r_gsym) => (match (r_ready5 x_r_d0 (r_map r_fst x_r_ls) (List.cons (r_nl x_r_nm) List.nil) x_r_d x_r_gsym localPort_g_2) with | true => (r_args5 (r_atom_ev x_r_d0 (r_map r_fst x_r_ls) (List.cons x_r_l (List.cons (r_nl x_r_nm) List.nil))) x_r_d0 (r_map r_fst x_r_ls) (List.cons x_r_l (List.cons (r_nl x_r_nm) List.nil)) (match x_r_d with | (r_definition.r_Def x_r_parameters _ _ _ _) => x_r_parameters) x_r_args localPort_g_2 (r_finS11 localPort_g_1 x_r_d0 x_r_rows x_r_give x_r_ls x_r_nm x_r_d x_r_gsym x_r_k)) | false => false)) | Option.none => false) | false => false) | _ => false)) | Option.none => false)
def r_end11 (x_r_d0 : r_definition) (x_r_rows : (List r_row8)) (x_r_ls : (List r_lj)) (x_r_nm : r_snm) (localPort_g_1 : r_facts) (x_r_q : Nat) : Bool :=
  (match x_r_ls with | List.nil => false | (List.cons x_r_l x_r_r) => (match x_r_l with | (Prod.mk x_r_l0 x_r_js) => (match x_r_l0 with | (r_level.r_LChild _ _ _ _) => (match x_r_js with | List.nil => false | (List.cons _ _) => (match (r_forallb (fun x_r_j => (r_negb (r_ordinary x_r_j))) x_r_js) with | true => (r_jobs8 x_r_d0 (List.cons r_level.r_LHidden (r_map r_fst x_r_r)) false x_r_js x_r_nm localPort_g_1 (fun x_r_nm' x_r_g' => (r_present8 x_r_rows x_r_q x_r_g' (List.cons (Prod.mk r_level.r_LHidden List.nil) x_r_r) x_r_nm'))) | false => false)) | _ => false)))
def r_node11_ok (localPort_g_1 : r_program) (x_r_d0 : r_definition) (x_r_rows : (List r_row8)) (x_r_give : (r_ty → (r_facts → Bool))) (x_r_r : r_row8) : Bool :=
  (match (r_node9_ok localPort_g_1 x_r_d0 x_r_rows x_r_give x_r_r) with | true => true | false => (match x_r_r with | (Prod.mk x_r_p x_r_nm) => (match x_r_p with | (Prod.mk x_r_p0 x_r_ls) => (match x_r_p0 with | (Prod.mk x_r_pc localPort_g_2) => (match (r_wflb x_r_d0 (r_map r_fst x_r_ls)) with | true => (match (match localPort_g_1 with | (r_program.r_Program _ x_r_code _) => (x_r_code x_r_pc)) with | (Option.some x_r_n0) => (match x_r_n0 with | (r_node.r_Eval x_r_e x_r_dst) => (match x_r_e with | (r_expression.r_Atom x_r_a) => (match x_r_dst with | r_sink.r_Hand => (r_hand11 x_r_d0 x_r_ls x_r_nm localPort_g_2 x_r_a) | _ => false) | (r_expression.r_Call x_r_fn x_r_args) => (match x_r_dst with | (r_sink.r_BindScoped x_r_k) => (match (r_public_sink (r_sink.r_BindScoped x_r_k)) with | true => (r_scoped_call11 localPort_g_1 x_r_d0 x_r_rows x_r_give x_r_ls x_r_nm localPort_g_2 x_r_fn x_r_args x_r_k) | false => false) | _ => false)) | (r_node.r_EndChild x_r_q) => (r_end11 x_r_d0 x_r_rows x_r_ls x_r_nm localPort_g_2 x_r_q) | _ => false) | Option.none => false) | false => false)))))
def r_validate11_fn (localPort_g_1 : r_program) (x_r_d : r_definition) (x_r_entry : Nat) (x_r_rows : (List r_row8)) : Bool :=
  (match (r_present8 x_r_rows x_r_entry (r_entry_facts x_r_d) List.nil r_no_names) with | true => (r_forallb (r_node11_ok localPort_g_1 x_r_d x_r_rows (r_give3_fn x_r_d)) x_r_rows) | false => false)
def r_validate11 (localPort_g_1 : r_program) (localPort_ifc_6 : r_iface) (localPort_own_4 : (Nat → (Option (Prod Nat Nat)))) (localPort_ph_5 : (List (Prod r_definition Nat))) (localPort_evidence_7 : (List (List r_row8))) (x_r_pc : Nat) (x_r_f0 : r_facts) (localPort_main_rows_8 : (List r_row8)) (x_r_t0 : r_ty) (localPort_g_2 : r_facts) : Bool :=
  (match (match (match (match (r_eqb0 (r_length localPort_evidence_7) (r_length (match localPort_g_1 with | (r_program.r_Program x_r_functions _ _) => x_r_functions))) with | true => (r_forallb (fun x_r_x => (match x_r_x with | (Prod.mk x_r_y x_r_rows) => (match x_r_y with | (Prod.mk x_r_d x_r_entry) => (match (r_validate11_fn (r_inst localPort_g_1 localPort_own_4 localPort_ph_5) x_r_d x_r_entry x_r_rows) with | true => (r_rows_cb localPort_g_1 localPort_ifc_6 localPort_own_4 localPort_ph_5 (localPort_ifc_6 x_r_entry) x_r_rows) | false => false)))) (r_combine (match localPort_g_1 with | (r_program.r_Program x_r_functions _ _) => x_r_functions) localPort_evidence_7)) | false => false) with | true => (r_present8 localPort_main_rows_8 x_r_pc x_r_f0 List.nil r_no_names) | false => false) with | true => (r_forallb (r_node11_ok (r_inst localPort_g_1 localPort_own_4 localPort_ph_5) (r_main_d x_r_t0) localPort_main_rows_8 (r_give3_main x_r_t0 localPort_g_2)) localPort_main_rows_8) | false => false) with | true => (r_rows_cb localPort_g_1 localPort_ifc_6 localPort_own_4 localPort_ph_5 Option.none localPort_main_rows_8) | false => false)
end Validator
