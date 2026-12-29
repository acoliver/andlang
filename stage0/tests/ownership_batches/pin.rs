//! The language decides the verdict. Coverage records which verdicts we
//! already build, so gaining coverage passes and losing it fails (#247).
use crate::fixtures;
use std::path::{Path, PathBuf};
use std::process::{Command, Output};
use std::sync::OnceLock;

/// Legal programs require true. `Pending` permits missing pilot coverage.
/// Illegal programs require false, unless unbuilt, when refusal is also safe.
/// `Hole` records a missed source diagnostic for the single-compiler scan;
/// neither checker is ever required to keep missing it.
#[derive(Clone, Copy, PartialEq, Eq)]
pub enum Pin {
    Legal,
    LegalPending,
    LegalPendingExit,
    Illegal,
    IllegalUnbuilt,
    IllegalHole,
    IllegalUnbuiltHole,
}

use Pin::*;

pub fn compiler() -> &'static Path {
    static EXE: OnceLock<PathBuf> = OnceLock::new();
    EXE.get_or_init(|| fixtures::build_stage1(concat!("andlang-", env!("CARGO_CRATE_NAME"), "-stage1")))
}

fn invoke(exe: &Path, command: &str, name: &str, source: &str) -> Output {
    let file =
        Path::new(env!("CARGO_TARGET_TMPDIR")).join(format!("{}_{name}.and", env!("CARGO_CRATE_NAME")));
    std::fs::write(&file, source).unwrap();
    Command::new(exe)
        .args([command, "--error-format=short"])
        .arg(file)
        .current_dir(fixtures::root())
        .output()
        .unwrap()
}

pub fn run(command: &str, name: &str, source: &str) -> Output {
    invoke(compiler(), command, name, source)
}

fn accepts(name: &str, out: Output) -> bool {
    let err = String::from_utf8_lossy(&out.stderr);
    match out.status.code() {
        Some(0) => true,
        Some(1) if err.contains("error[") => false,
        _ => panic!("{name}: check gave no verdict ({}): {err}", out.status),
    }
}

pub fn verdict(name: &str, out: &Output) -> &'static str {
    let graph = String::from_utf8_lossy(&out.stdout);
    match (
        out.status.code(),
        graph.contains("main_rows result after = true."),
        graph.contains("main_rows result after = false."),
    ) {
        (Some(0), true, false) => "true",
        (Some(0), false, true) => "false",
        (Some(3), false, false) if out.stderr.starts_with(b"not yet ported: ") => "refused",
        _ => panic!("{name}: oc gave no verdict ({}): {}", out.status, String::from_utf8_lossy(&out.stderr)),
    }
}

/// When a program is refused elsewhere we still check its named frame.
/// A generic template precedes any instances. The template is the subject
/// of the illegal generic rows, not a particular concrete instantiation.
fn census(name: &str, source: &str, func: &str) -> String {
    let out = run("oc-census", name, source);
    assert!(out.status.success(), "{name}: {}", String::from_utf8_lossy(&out.stderr));
    let suffix = format!(":{func}");
    let text = String::from_utf8_lossy(&out.stdout);
    let fate = text
        .lines()
        .filter_map(|l| l.strip_prefix("CENSUS\t"))
        .find(|l| l.split('\t').nth(3).is_some_and(|s| s.ends_with(&suffix)))
        .unwrap_or_else(|| panic!("{name}: no census for {func}: {text}"))
        .split('\t')
        .next()
        .unwrap();
    assert!(matches!(fate, "valid" | "rejected" | "refused" | "generic"), "{name}: unexpected fate {fate}");
    fate.to_owned()
}

pub fn evaluate(name: &str, source: &str, pin: Pin, func: Option<&str>) -> Result<(), String> {
    let stage0 = accepts(name, invoke(Path::new(env!("CARGO_BIN_EXE_andlang")), "check", name, source));
    let check = accepts(name, run("check", name, source));
    let oc = verdict(name, &run("oc", name, source));
    let fate = func.map(|f| census(name, source, f));
    let legal = matches!(pin, Legal | LegalPending | LegalPendingExit);
    let built_negative = matches!(pin, Illegal | IllegalHole);
    let required = if legal {
        "true"
    } else if built_negative {
        "false"
    } else {
        "false or refused"
    };
    let mut report =
        format!("{name}: required check={legal} oc={required}; actual stage0={stage0} check={check} oc={oc}");
    if let Some(f) = &fate {
        report.push_str(&format!(" fate={f}"));
    }
    let valid = fate.as_deref() == Some("valid");
    if legal {
        if !check || !stage0 || (pin == Legal && oc != "true") || (oc == "true" && fate.is_some() && !valid) {
            return Err(report);
        }
        if oc != "true" {
            let issue = if pin == LegalPendingExit { "#247" } else { "#233" };
            eprintln!("pending {issue} {report}");
        }
    } else {
        if oc == "true" || valid || (built_negative && oc != "false") {
            return Err(report);
        }
        if check || stage0 {
            eprintln!("pending #217 {report}");
        }
    }
    Ok(())
}

pub fn pin(name: &str, source: &str, expected: Pin) {
    evaluate(name, source, expected, None).unwrap_or_else(|message| panic!("{message}"));
}
