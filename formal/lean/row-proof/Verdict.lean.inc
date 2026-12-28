import Tables

open Validator RowProof

-- With evidence still a variable, conversion stops at the first length check.
private theorem assemble (evidence : List Rows)
    (sizes : r_eqb0 (r_length evidence) (r_length (functions r_g4)) = true)
    (tables : r_forallb table (r_combine (functions r_g4) evidence) = true)
    (entry : mainEntryCheck = true) (nodes : mainRowsCheck = true)
    (callbacks : mainCallbacksCheck = true) :
    r_validate11 r_g4 r_ifc4 r_own4 r_ph4 evidence 0 r_start4 r_main_rows4
      r_result5 r_after4 = true := by
  have functionsOK := gate_ok sizes tables
  have entryOK := gate_ok functionsOK entry
  have nodesOK := gate_ok entryOK nodes
  have complete := gate_ok nodesOK callbacks
  exact complete

theorem verdict_stepwise : r_runOgOc_map_enum_key_format () = true :=
  assemble r_evidence4 functionEvidenceCheck_ok functionTablesCheck_ok
    mainEntryCheck_ok mainRowsCheck_ok mainCallbacksCheck_ok

theorem verdict : r_runOgOc_map_enum_key_format () = true := verdict_stepwise

#print axioms Validator.r_validate11
#print axioms RowProof.functionTablesCheck_ok
#print axioms verdict_stepwise
#print axioms verdict
