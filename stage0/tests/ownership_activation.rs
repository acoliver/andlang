//! The activation checks of `andlang oc-drops` (compiler/src/oc_pending.and)
//! on graphs the lowering never builds (compiler/src/oc_activation.and),
//! which `andlang oc-controls` runs. Each wrong graph has a legal neighbor.
mod fixtures;

use std::process::Command;

#[test]
fn a_misused_activation_marker_is_rejected_and_its_neighbor_is_not() {
    let exe = fixtures::build_stage1("andlang-activation-stage1");
    let out = Command::new(exe)
        .args(["oc-controls", "formal/cases/ownership/receiver.good.and"])
        .current_dir(fixtures::root())
        .output()
        .unwrap();
    let text = String::from_utf8_lossy(&out.stdout);
    assert_eq!(out.status.code(), Some(0), "{text}{}", String::from_utf8_lossy(&out.stderr));
    let found: Vec<_> = text.lines().filter_map(|l| l.strip_prefix("ACTIVATION\t")).collect();
    let expected = [
        "marker never stored\twrite before binding activation at PC 3",
        "binding never reached\taccepted",
        "marker stored twice\tduplicate activation at PC 4",
        "owner stored twice\taccepted",
        "owner stored before marker\twrite before binding activation at PC 3",
        "owner stored after marker\taccepted",
        "job between the pair\tbroken activation pair at PC 2",
        "job beside the pair\taccepted",
        "marker stored without a reservation\tactivation outside reservation at PC 1",
        "marker stored in its reservation\taccepted",
        "marker set before owner declared\tpremature activation at PC 2",
        "marker set after owner declared\taccepted",
        "marker moved\tactivation mismatch from PC 4 to PC 5",
        "owner moved\taccepted",
    ];
    assert_eq!(found, expected, "{text}");
}
