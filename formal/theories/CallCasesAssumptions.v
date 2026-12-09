From Core0 Require Import CallCases.
Definition audited := (@Effects.reachable_safe, @Effects.all_prefixes, @Effects.abort_source, CallGraph.graph_safety, nested_checks, returned_view_checks, nested_read_checks, cannot_write_returned_origin, nested_writer).
Print Assumptions audited.
