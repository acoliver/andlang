//! Mode A: plain `cargo build`. The build script compiles the Andlang
//! library whenever its source changes and links it statically, so Cargo
//! then rebuilds this crate and everything that depends on it.
//!
//! It also writes a hash of the library into a Rust constant that the
//! crate includes. Without it, with incremental compilation on, the Rust
//! side of this crate is unchanged by an edit to the library, its `.rmeta`
//! keeps its old time, and a later `cargo test` finds the crates that
//! depend on it fresh and runs a binary linked with the old library.
use std::{env, fs, path::PathBuf, process::Command};

fn main() {
    let source = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../../native/policy.and").canonicalize().unwrap();
    let out = PathBuf::from(env::var("OUT_DIR").unwrap());
    let andlang = env::var("ANDLANG").expect("set ANDLANG to the andlang compiler");
    println!("cargo::rerun-if-changed={}", source.display());
    println!("cargo::rerun-if-env-changed=ANDLANG");
    let status = Command::new(&andlang)
        .args(["build", "--lib", "--error-format=short"])
        .arg(&source)
        .arg("-o")
        .arg(out.join("libpolicy.a"))
        .status()
        .expect("the andlang compiler could not be run");
    assert!(status.success(), "andlang build --lib failed");
    // FNV-1a of the archive: any change to the library changes this crate.
    let mut hash: u64 = 0xcbf2_9ce4_8422_2325;
    for byte in fs::read(out.join("libpolicy.a")).unwrap() {
        hash = (hash ^ u64::from(byte)).wrapping_mul(0x0000_0100_0000_01b3);
    }
    fs::write(out.join("revision.rs"), format!("pub const NATIVE_REVISION: u64 = {hash:#x};\n")).unwrap();
    println!("cargo::rustc-check-cfg=cfg(policy_static)");
    println!("cargo::rustc-cfg=policy_static");
    println!("cargo::rustc-link-search=native={}", out.display());
    println!("cargo::rustc-link-lib=static=policy");
}
