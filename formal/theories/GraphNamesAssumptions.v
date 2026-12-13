From Core0 Require Import GraphNames.
Definition audited :=
  (renv_bind, nrel_empty, nrel_bind, nrel_change, nrel_writers, named_rel, guarding_rel,
   effective_rel, guarded_rel, authorize_same, reserve_same, atom_same, write_same, inputs_same,
   eff_same, nclear_sound, top_atom_sound, top_write_sound, owner_sound, place_readyb_sound,
   jobs8_cons, snm_eqb_spec).
Print Assumptions audited.
