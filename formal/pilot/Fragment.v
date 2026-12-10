From Stdlib Require Import List Bool Arith NArith.
Import ListNotations.

(* s and v are separate frame namespaces. Text is immutable; a shared
   Lexer receiver exposes only its field 0 (src). *)
Inductive value := VBool (b : bool) | VInt (n : nat)
  | VText (bytes : list nat) | VLexer (src : list nat).
Inductive op :=
| Load (dst slot : nat) | GetSrc (dst slot : nat) | Store (slot src : nat)
| Len (dst src : nat) | ByteAt (dst src index : nat)
| Gt (dst a b : nat) | Ge (dst a b : nat)
| Lt (dst a b : nat) | Eq (dst a b : nat) | Ne (dst a b : nat)
| Not (dst src : nat) | ContractsOn (dst : nat)
| CallEnsures (dst result index src byte : nat)
| CallTextEnsures (dst result index pattern src : nat)
| Le (dst a b : nat) | AddUsize (dst a b : nat) | SubUsize (dst a b : nat)
| ConstUsize (dst : nat) (literal : N) | ConstBool (dst : nat) (literal : bool)
| CallLinked (dst src index pattern offset : nat)
| CallSelf (dst src index pattern offset : nat).
Inductive term := Goto (target : nat) | Branch (test yes no : nat)
  | Ret (src : nat) | ContractFail | RequiresFail.
Inductive block := Block (ops : list op) (exit : term).
Record code := Code {
  parameters : list nat;
  slot_count : nat;
  value_count : nat;
  entry : nat;
  blocks : list block
}.

Inductive stop := Timeout | InvalidCore | OutOfBounds | FailedEnsures
  | Overflow | FailedRequires.
Inductive outcome := Returned (b : bool) | Stopped (why : stop)
  | AtSelfCall (s : list nat) (i : nat) (p : list nat) (k : nat).
Definition bank := nat -> option value.
Definition empty : bank := fun _ => None.
Definition put (r : bank) (i : nat) (v : value) : bank :=
  fun j => if Nat.eqb i j then Some v else r j.
Fixpoint bind (ps : list nat) (args : list value) : bank :=
  match ps, args with
  | p :: ps', a :: args' => put (bind ps' args') p a
  | _, _ => empty
  end.
Definition invalid := Stopped InvalidCore.
Definition int_lt := Nat.ltb.

(* The limit is binary, never a unary nat. For well-typed, representable
   operands, add checks the result; sub also checks unsigned underflow. *)
Definition usize_limit : N := (2 ^ 64)%N.
Definition usize64 (n : nat) : Prop := (N.of_nat n < usize_limit)%N.
Definition fits_usize (n : nat) : bool := (N.of_nat n <? usize_limit)%N.
Definition checked_add (x y : nat) : option nat :=
  if fits_usize (x + y) then Some (x + y) else None.
Definition checked_sub (x y : nat) : option nat :=
  if (y <=? x) && fits_usize (x - y) then Some (x - y) else None.

Definition eq_value (a b : option value) : option bool :=
  match a, b with
  | Some (VInt x), Some (VInt y) => Some (Nat.eqb x y)
  | Some (VBool x), Some (VBool y) => Some (Bool.eqb x y)
  | _, _ => None
  end.

(* [checks] models `p.contracts >= 2`, not a second source evaluation.
   The call continuation runs the actual linked helper in a fresh frame.
   Writes to slots are local to this frame and cannot mutate a receiver. *)
Fixpoint exec (checks : bool) (call : list value -> outcome) (f : code)
    (self : list nat -> nat -> list nat -> nat -> outcome)
    (ops : list op) (s v : bank) (next : bank -> bank -> outcome) : outcome :=
  match ops with
  | [] => next s v
  | o :: rest =>
      let continue := fun s' v' => exec checks call f self rest s' v' next in
      let write := fun dst x =>
        if dst <? value_count f then
          match x with
          | Some w => continue s (put v dst w)
          | None => invalid
          end
        else invalid in
      let write_bool := fun dst b => write dst (option_map VBool b) in
      let resume := fun dst result =>
        match result with
        | Returned b => write_bool dst (Some b)
        | Stopped why => Stopped why
        | AtSelfCall _ _ _ _ as edge => edge
        end in
      let write_usize := fun dst x =>
        match x with
        | Some n => write dst (Some (VInt n))
        | None => Stopped Overflow
        end in
      match o with
      | Load dst src => write dst (s src)
      | GetSrc dst src =>
          match s src with
          | Some (VLexer text) => write dst (Some (VText text))
          | _ => invalid
          end
      | Store dst src =>
          if dst <? slot_count f then
            match v src with
            | Some w => continue (put s dst w) v
            | None => invalid
            end
          else invalid
      | Len dst src =>
          match v src with
          | Some (VText text) => write dst (Some (VInt (length text)))
          | _ => invalid
          end
      | ByteAt dst src i =>
          match v src, v i with
          | Some (VText text), Some (VInt index) =>
              match nth_error text index with
              | Some byte => write dst (Some (VInt byte))
              | None => Stopped OutOfBounds
              end
          | _, _ => invalid
          end
      | Gt dst a b | Ge dst a b =>
          match v a, v b with
          | Some (VInt x), Some (VInt y) =>
              write_bool dst (Some (match o with Gt _ _ _ => int_lt y x | _ => y <=? x end))
          | _, _ => invalid
          end
      | Lt dst a b =>
          match v a, v b with
          | Some (VInt x), Some (VInt y) => write_bool dst (Some (int_lt x y))
          | _, _ => invalid
          end
      | Le dst a b =>
          match v a, v b with
          | Some (VInt x), Some (VInt y) => write_bool dst (Some (x <=? y))
          | _, _ => invalid
          end
      | AddUsize dst a b | SubUsize dst a b =>
          match v a, v b with
          | Some (VInt x), Some (VInt y) =>
              write_usize dst
                (match o with AddUsize _ _ _ => checked_add x y | _ => checked_sub x y end)
          | _, _ => invalid
          end
      | ConstUsize dst n =>
          if (n <? usize_limit)%N then write dst (Some (VInt (N.to_nat n)))
          else invalid
      | ConstBool dst b => write_bool dst (Some b)
      | Eq dst a b => write_bool dst (eq_value (v a) (v b))
      | Ne dst a b => write_bool dst (option_map negb (eq_value (v a) (v b)))
      | Not dst src =>
          match v src with
          | Some (VBool b) => write_bool dst (Some (negb b))
          | _ => invalid
          end
      | ContractsOn dst => write_bool dst (Some checks)
      | CallEnsures dst r i t b =>
          match v r, v i, v t, v b with
          | Some (VBool res), Some (VInt ix), Some (VText txt), Some (VInt byte) =>
              resume dst (call [VBool res; VInt ix; VText txt; VInt byte])
          | _, _, _, _ => invalid
          end
      | CallTextEnsures dst r i p s =>
          match v r, v i, v p, v s with
          | Some (VBool res), Some (VInt ix), Some (VText pat), Some (VText src) =>
              resume dst (call [VBool res; VInt ix; VText pat; VText src])
          | _, _, _, _ => invalid
          end
      | CallLinked dst s i p k =>
          match v s, v i, v p, v k with
          | Some (VText src), Some (VInt index), Some (VText pat), Some (VInt off) =>
              resume dst (call [VText src; VInt index; VText pat; VInt off])
          | _, _, _, _ => invalid
          end
      | CallSelf dst s i p k =>
          if dst <? value_count f then
            match v s, v i, v p, v k with
            | Some (VText src), Some (VInt index), Some (VText pat), Some (VInt off) =>
                resume dst (self src index pat off)
            | _, _, _, _ => invalid
            end
          else invalid
      end
  end.

Definition start (run_block : nat -> bank -> bank -> outcome) (f : code)
    (args : list value) : outcome :=
  if (length args =? length (parameters f)) &&
     forallb (fun s => s <? slot_count f) (parameters f)
  then run_block (entry f) (bind (parameters f) args) empty
  else invalid.

Definition step_block (checks : bool) (call : list value -> outcome)
    (self : list nat -> nat -> list nat -> nat -> outcome)
    (jump : nat -> bank -> bank -> outcome) (f : code) (pc : nat)
    (s v : bank) : outcome :=
  match nth_error (blocks f) pc with
  | None => invalid
  | Some (Block ops exit) => exec checks call f self ops s v (fun s' v' =>
      match exit with
      | Goto dest => jump dest s' v'
      | Branch test yes no =>
          match v' test with
          | Some (VBool b) => jump (if b then yes else no) s' v'
          | _ => invalid
          end
      | Ret from =>
          match v' from with
          | Some (VBool b) => Returned b
          | _ => invalid
          end
      | ContractFail => Stopped FailedEnsures
      | RequiresFail => Stopped FailedRequires
      end)
  end.

(* Fuel bounds evaluation depth, not dynamic instruction count. A block's
   successor and its calls each have access to the remaining depth;
   a timeout propagates from a call, never becoming a boolean result.
   Each function has at most one non-self target. The exporter checks its
   identity before erasing it; entering that target consumes one link. Self
   calls reuse the current code and links. All calls use [start]. *)
Fixpoint run_block (fuel : nat) (checks : bool) (links : list (code * bool))
    (recursive : bool) (f : code) (pc : nat) (s v : bank) : outcome :=
  match fuel with
  | 0 => Stopped Timeout
  | S fuel' =>
      let jump := run_block fuel' checks links recursive f in
      let call := fun args =>
        match links with
        | (p, rec) :: rest => start (run_block fuel' checks rest rec p) p args
        | [] => invalid
        end in
      let self :=
        if recursive then fun src i pat k => start jump f [VText src; VInt i; VText pat; VInt k]
        else AtSelfCall in
      step_block checks call self jump f pc s v
  end.

Definition run (fuel : nat) (checks : bool) (helper : option code) (f : code)
    (args : list value) : outcome :=
  start (run_block fuel checks (match helper with Some p => [(p, false)] | None => [] end) false f) f args.

Definition run_linked (fuel : nat) (checks : bool) (callee f : code)
    (args : list value) : outcome :=
  start (run_block fuel checks [(callee, true)] false f) f args.

Definition run_recursive (fuel : nat) (checks : bool) (f : code)
    (args : list value) : outcome :=
  start (run_block fuel checks [] true f) f args.

(* 64-bit target and byte-addressed immutable text. No UTF-8 alignment
   premise is necessary: the operation is on bytes, not characters. *)
Definition well_formed (text : list nat) (i b : nat) : Prop :=
  usize64 (length text) /\ usize64 i /\ b < 256 /\ Forall (fun x => x < 256) text.

(* Specification of the returned bit, not an evaluation of source syntax. *)
Definition byte_match (text : list nat) (i b : nat) : bool :=
  match nth_error text i with Some x => x =? b | None => false end.
Definition body_run fuel checks body helper text i b :=
  run fuel checks (Some helper) body [VLexer text; VInt i; VInt b].
Definition predicate_run fuel checks helper text i b result :=
  run fuel checks None helper [VBool result; VInt i; VText text; VInt b].

Definition body_correct (body helper : code) : Prop :=
  forall checks text i b, well_formed text i b ->
    (forall fuel, body_run fuel checks body helper text i b = Stopped Timeout \/
                  body_run fuel checks body helper text i b = Returned (byte_match text i b)) /\
    (forall fuel, length (blocks body) + length (blocks helper) <= fuel ->
                  body_run fuel checks body helper text i b = Returned (byte_match text i b)).

Definition predicate_exact (helper : code) : Prop :=
  forall checks text i b result, well_formed text i b ->
    (forall fuel, predicate_run fuel checks helper text i b result = Stopped Timeout \/
                  predicate_run fuel checks helper text i b result = Returned (Bool.eqb result (byte_match text i b))) /\
    (forall fuel, length (blocks helper) <= fuel ->
                  predicate_run fuel checks helper text i b result = Returned (Bool.eqb result (byte_match text i b))).

Definition predicate_determined (helper : code) : Prop :=
  forall text i b r1 r2 checks1 checks2 fuel1 fuel2, well_formed text i b ->
    predicate_run fuel1 checks1 helper text i b r1 = Returned true ->
    predicate_run fuel2 checks2 helper text i b r2 = Returned true -> r1 = r2.

Definition ensures_on_return (body helper : code) : Prop :=
  forall checks text i b fuel result, well_formed text i b ->
    body_run fuel checks body helper text i b = Returned result ->
    predicate_run (length (blocks helper)) checks helper text i b result = Returned true.
