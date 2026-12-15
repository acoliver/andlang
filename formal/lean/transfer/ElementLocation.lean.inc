-- Included in the generated element cases after importing the extracted validator.
-- Port of OgRejected.only_at. Require a failed row at pc and none elsewhere.
def onlyAt (g : r_program) (own : Nat → Option (Nat × Nat))
    (ph : List (r_definition × Nat)) (evidence : List (List r_row8))
    (fn pc : Nat) : Bool :=
  let functions := match g with | .r_Program fs _ _ => fs
  match r_nth_error functions fn, r_nth_error evidence fn with
  | some (d, _), some rows =>
    let ok := r_node9_ok (r_inst g own ph) d rows (r_give3_fn d)
    let atPC := fun (r : r_row8) => r_eqb0 r.1.1.1 pc
    r_forallb (fun r => atPC r || ok r) rows &&
      r_existsb (fun r => atPC r && !ok r) rows
  | _, _ => false

-- Port of OgRejected.only_at2. Require a failed row at both designated
-- points, and require every row at any other point to pass.
def onlyAt2 (g : r_program) (own : Nat → Option (Nat × Nat))
    (ph : List (r_definition × Nat)) (evidence : List (List r_row8))
    (fn pc1 pc2 : Nat) : Bool :=
  let functions := match g with | .r_Program fs _ _ => fs
  match r_nth_error functions fn, r_nth_error evidence fn with
  | some (d, _), some rows =>
    let ok := r_node9_ok (r_inst g own ph) d rows (r_give3_fn d)
    let atPC := fun (pc : Nat) (r : r_row8) => r_eqb0 r.1.1.1 pc
    r_forallb (fun r => atPC pc1 r || atPC pc2 r || ok r) rows &&
      r_existsb (fun r => atPC pc1 r && !ok r) rows &&
      r_existsb (fun r => atPC pc2 r && !ok r) rows
  | _, _ => false
