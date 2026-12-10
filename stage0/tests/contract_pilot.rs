//! Fresh generated-Core evidence and the observed `bytes_at` witness
//! (docs/design/contract-pilot.md, decisions 4 and 5).

mod fixtures;

use std::path::{Path, PathBuf};
use std::process::Command;
use std::sync::OnceLock;

/// The self-hosted compiler, built once for both tests.
fn compiler() -> &'static Path {
    static EXE: OnceLock<PathBuf> = OnceLock::new();
    EXE.get_or_init(|| fixtures::build_stage1("andlang-contract-pilot-stage1"))
}

/// Check all exports of the actual compiler package with one stage1 build.
#[test]
fn contract_pilot_rocq_exports_are_fresh() {
    let cache = Path::new(env!("CARGO_TARGET_TMPDIR")).join("andlang-pilot-core-cache");
    for (name, artifact) in
        [("byte_is", "ByteIsCore"), ("same_bytes", "SameBytesCore"), ("bytes_at", "BytesAtCore")]
    {
        let out = Command::new("python3")
            .arg("-B")
            .arg(format!("formal/pilot/export_{name}.py"))
            .arg(compiler())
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

/// The interpreted compiler lexes a raw string under observation: the
/// real `bytes_at` postcondition rejects every other result, and a scratch
/// copy whose postcondition is weakened yields a weak record. The tool
/// checks the published reports, and the tokens against stage0's.
#[test]
fn bytes_at_observed_calls_replay() {
    let out = Command::new("python3")
        .arg("-B")
        .arg("tools/test_observed_calls.py")
        .arg("--only-bytes-at")
        .arg(compiler())
        .arg(env!("CARGO_BIN_EXE_andlang"))
        .env("ANDLANG_CACHE_DIR", Path::new(env!("CARGO_TARGET_TMPDIR")).join("andlang-pilot-observed-cache"))
        .current_dir(fixtures::root())
        .output()
        .expect("python3 is needed to replay the observed calls");
    assert!(
        out.status.success(),
        "observed bytes_at replay failed ({}):\n{}{}",
        out.status,
        String::from_utf8_lossy(&out.stdout),
        String::from_utf8_lossy(&out.stderr),
    );
}
