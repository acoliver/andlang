import Tables

open Validator RowProof

-- With evidence still a variable, conversion stops at the first length check.
private theorem assemble (evidence : List Rows)
    (sizes : r_eqb0 (r_length evidence) (r_length (functions r_@g@)) = true)
    (tables : r_forallb table (r_combine (functions r_@g@) evidence) = true)
    (entry : mainEntryCheck = true) (nodes : mainRowsCheck = true)
    (callbacks : mainCallbacksCheck = true) :
    r_validate11 r_@g@ r_@ifc@ r_@own@ r_@ph@ evidence 0 r_@start@ r_@main_rows@
      r_@result@ r_@after@ = true := by
  have functionsOK := gate_ok sizes tables
  have entryOK := gate_ok functionsOK entry
  have nodesOK := gate_ok entryOK nodes
  have complete := gate_ok nodesOK callbacks
  exact complete

theorem verdict_stepwise : r_@graph@ () = true :=
  assemble r_@evidence@ functionEvidenceCheck_ok functionTablesCheck_ok
    mainEntryCheck_ok mainRowsCheck_ok mainCallbacksCheck_ok

theorem verdict : r_@graph@ () = true := verdict_stepwise

