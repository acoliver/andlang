//! Fresh generated-Core evidence (docs/design/contract-pilot.md, decision 4).

mod fixtures;

use std::path::Path;
use std::process::Command;

/// Check the actual Core of the compiler package against the Rocq terms.
#[test]
fn byte_is_rocq_export_is_fresh() {
    let out = Command::new("python3")
        .arg("formal/pilot/export_byte_is.py")
        .arg(fixtures::build_stage1("andlang-contract-pilot-stage1"))
        .args(["--check", "formal/pilot/ByteIsCore.v"])
        .env("ANDLANG_CACHE_DIR", Path::new(env!("CARGO_TARGET_TMPDIR")).join("andlang-pilot-core-cache"))
        .current_dir(fixtures::root())
        .output()
        .expect("python3 is needed to check the byte_is Core export");
    assert!(
        out.status.success(),
        "byte_is Core export check failed ({}):\n{}{}",
        out.status,
        String::from_utf8_lossy(&out.stdout),
        String::from_utf8_lossy(&out.stderr),
    );
}
