//! Fresh generated-Core evidence (docs/design/contract-pilot.md, decision 4).

mod fixtures;

use std::path::Path;
use std::process::Command;

/// Check all exports of the actual compiler package with one stage1 build.
#[test]
fn contract_pilot_rocq_exports_are_fresh() {
    let compiler = fixtures::build_stage1("andlang-contract-pilot-stage1");
    let cache = Path::new(env!("CARGO_TARGET_TMPDIR")).join("andlang-pilot-core-cache");
    for (name, artifact) in
        [("byte_is", "ByteIsCore"), ("same_bytes", "SameBytesCore"), ("bytes_at", "BytesAtCore")]
    {
        let out = Command::new("python3")
            .arg("-B")
            .arg(format!("formal/pilot/export_{name}.py"))
            .arg(&compiler)
            .arg("--check")
            .arg(format!("formal/pilot/{artifact}.v"))
            .env("ANDLANG_CACHE_DIR", &cache)
            .current_dir(fixtures::root())
            .output()
            .expect("python3 is needed to check the Core exports");
        assert!(
            out.status.success(),
            "{name} Core export check failed ({}):\n{}{}",
            out.status,
            String::from_utf8_lossy(&out.stdout),
            String::from_utf8_lossy(&out.stderr),
        );
    }
}
