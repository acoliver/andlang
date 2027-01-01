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
      gate (r_validate11_fn (r_inst r_@g@ r_@own@ r_@ph@) d pc rows)
        (r_rows_cb r_@g@ r_@ifc@ r_@own@ r_@ph@ (r_@ifc@ pc) rows)

def node (fn : Fn) (rows : Rows) :=
  r_node11_ok (r_inst r_@g@ r_@own@ r_@ph@) fn.1 rows (r_give3_fn fn.1)

def entryPresent (fn : Fn) (rows : Rows) :=
  r_present8 rows fn.2 (r_entry_facts fn.1) [] r_no_names

-- Assumes an interface that is constantly none, or table_ok fails. Only the pc varies in r_cbrow.
def atPc := r_cbrow r_@g@ r_@ifc@ r_@own@ r_@ph@ none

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
    have valid : r_validate11_fn (r_inst r_@g@ r_@own@ r_@ph@) d pc rows = true :=
      gate_ok present checked.nodes
    have cb : r_rows_cb r_@g@ r_@ifc@ r_@own@ r_@ph@ (r_@ifc@ pc) rows = true :=
      checked.callbacks
    exact gate_ok valid cb

def functionEvidenceCheck := r_eqb0 (r_length r_@evidence@) (r_length (functions r_@g@))

def functionTablesCheck := r_forallb table (r_combine (functions r_@g@) r_@evidence@)

def mainEntryCheck := r_present8 r_@main_rows@ 0 r_@start@ [] r_no_names

def mainNode := r_node11_ok (r_inst r_@g@ r_@own@ r_@ph@) (r_main_d r_@result@)
  r_@main_rows@ (r_give3_main r_@result@ r_@after@)

def mainRowsCheck := r_forallb mainNode r_@main_rows@

def mainCallbacksCheck := r_rows_cb r_@g@ r_@ifc@ r_@own@ r_@ph@ none r_@main_rows@

theorem functionEvidenceCheck_ok : functionEvidenceCheck = true := rfl

theorem mainEntryCheck_ok : mainEntryCheck = true := rfl

theorem mainNode_ok : mainNode row_@main_rows@_0 = true := by rfl

theorem mainCallback_ok : callback row_@main_rows@_0 = true := by rfl

theorem mainRowsCheck_ok : mainRowsCheck = true :=
  all_cons mainNode_ok (all_nil mainNode)

theorem mainCallbacksCheck_ok : mainCallbacksCheck = true :=
  all_cons mainCallback_ok (all_nil callback)

end RowProof
