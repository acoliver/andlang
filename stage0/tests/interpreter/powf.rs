//! Rust to share the stage1 harness and compare all three routes on one target (D029).

use super::{compiler, fixtures};
use std::path::Path;
use std::process::Command;

const PAIR: &str = r#"import std.env
fn main() {
    const x: f32 = 0.730121374
    const y: f32 = 1.50217581
    const zero = (env.args().len() - 1) as! f32
    const a = x + zero
    const b = y + zero
    const folded = x.powf(y)
    const dynamic = a.powf(b)
    println("{x == a} {y == b} {folded as f64} {dynamic as f64}")
}
"#;

#[test]
fn constant_and_dynamic_powers_match_on_the_same_target() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("interp-powf");
    std::fs::create_dir_all(&dir).unwrap();
    let file = dir.join("pair.and");
    std::fs::write(&file, PAIR).unwrap();
    let stage0 = Path::new(env!("CARGO_BIN_EXE_andlang"));
    let mut expected = None;
    for release in [false, true] {
        for (exe, command) in [(stage0, "run"), (compiler(), "run"), (compiler(), "interp")] {
            let mut cmd = Command::new(exe);
            cmd.current_dir(fixtures::root()).env("ANDLANG_CACHE_DIR", dir.join("cache")).arg(command);
            if command == "interp" {
                cmd.env("CC", "/nonexistent/andlang-no-cc");
            }
            if release {
                cmd.arg("--release");
            }
            let out = cmd.arg("--error-format=short").arg(&file).output().unwrap();
            assert!(out.status.success(), "{exe:?} {command} release={release}: {out:?}");
            assert!(out.stderr.is_empty(), "{out:?}");
            let line = std::str::from_utf8(&out.stdout).unwrap();
            let fields: Vec<_> = line.split_whitespace().collect();
            assert_eq!(fields.len(), 4, "{line}");
            assert_eq!(&fields[..2], &["true", "true"]);
            assert_eq!(fields[2], fields[3], "{line}");
            assert!((fields[2].parse::<f64>().unwrap() - 0.623441).abs() < 0.000001);
            assert_eq!(expected.get_or_insert_with(|| out.stdout.clone()), &out.stdout);
        }
    }
}
