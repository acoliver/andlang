import ListProof
import Original

open Validator
namespace RowProof

set_option maxRecDepth 16000
set_option maxHeartbeats 5000000

abbrev Fn := r_definition × Nat
abbrev Rows := List r_row8

def functions (g : r_program) : List Fn :=
  match g with
  | .r_Program fs _ _ => fs

def table (entry : Fn × Rows) : Bool :=
  match entry with
  | (fn, rows) =>
    match fn with
    | (d, pc) =>
      gate (r_validate11_fn (r_inst r_g4 r_own4 r_ph4) d pc rows)
        (r_rows_cb r_g4 r_ifc4 r_own4 r_ph4 (r_ifc4 pc) rows)

def node (fn : Fn) (rows : Rows) :=
  r_node11_ok (r_inst r_g4 r_own4 r_ph4) fn.1 rows (r_give3_fn fn.1)

def entryPresent (fn : Fn) (rows : Rows) :=
  r_present8 rows fn.2 (r_entry_facts fn.1) [] r_no_names

-- This fixture's interface is constantly none. Only the pc varies in r_cbrow.
def atPc := r_cbrow r_g4 r_ifc4 r_own4 r_ph4 none

def callback (r : r_row8) : Bool :=
  match r with
  | (y, _) =>
    match y with
    | (z, _) =>
      match z with
      | (pc, _) => atPc pc

theorem table_ok (fn : Fn) (rows : Rows)
    (present : entryPresent fn rows = true) (checked : Both (node fn rows) callback rows) :
    table (fn, rows) = true := by
  cases fn with
  | mk d pc =>
    have valid : r_validate11_fn (r_inst r_g4 r_own4 r_ph4) d pc rows = true :=
      gate_ok present checked.nodes
    have cb : r_rows_cb r_g4 r_ifc4 r_own4 r_ph4 (r_ifc4 pc) rows = true :=
      checked.callbacks
    exact gate_ok valid cb

def functionEvidenceCheck := r_eqb0 (r_length r_evidence4) (r_length (functions r_g4))

def functionTablesCheck := r_forallb table (r_combine (functions r_g4) r_evidence4)

def mainEntryCheck := r_present8 r_main_rows4 0 r_start4 [] r_no_names

def mainNode := r_node11_ok (r_inst r_g4 r_own4 r_ph4) (r_main_d r_result5)
  r_main_rows4 (r_give3_main r_result5 r_after4)

def mainRowsCheck := r_forallb mainNode r_main_rows4

def mainCallbacksCheck := r_rows_cb r_g4 r_ifc4 r_own4 r_ph4 none r_main_rows4

theorem functionEvidenceCheck_ok : functionEvidenceCheck = true := rfl

theorem mainEntryCheck_ok : mainEntryCheck = true := rfl

theorem mainNode_ok : mainNode row_main_rows4_0 = true := by rfl

theorem mainCallback_ok : callback row_main_rows4_0 = true := by rfl

theorem mainRowsCheck_ok : mainRowsCheck = true :=
  all_cons mainNode_ok (all_nil mainNode)

theorem mainCallbacksCheck_ok : mainCallbacksCheck = true :=
  all_cons mainCallback_ok (all_nil callback)

end RowProof
