//! Lowering rules of the ownership MIR pilot (`andlang oc`) added from
//! batch 25 on, grouped by rule in the modules below; each test names its
//! rule and the batch that added it. The earlier batches are in
//! `ownership_rules.rs`. In shadow: production admission is unchanged.

mod fixtures;

use std::path::{Path, PathBuf};
use std::process::{Command, Output};
use std::sync::OnceLock;

fn compiler() -> &'static Path {
    static EXE: OnceLock<PathBuf> = OnceLock::new();
    EXE.get_or_init(|| fixtures::build_stage1("andlang-oc-batches-stage1"))
}

fn run(command: &str, name: &str, source: &str) -> Output {
    let file = Path::new(env!("CARGO_TARGET_TMPDIR")).join(format!("ocb_{name}.and"));
    std::fs::write(&file, source).unwrap();
    Command::new(compiler())
        .args([command, "--error-format=short"])
        .arg(&file)
        .current_dir(fixtures::root())
        .output()
        .unwrap()
}

/// The validator's verdict on the graph the MIR emits: "true", "false",
/// or "refused" where the pilot does not build the program (status 3);
/// anything else is reported as no verdict.
fn verdict(name: &str, source: &str) -> String {
    let out = run("oc", name, source);
    let graph = String::from_utf8_lossy(&out.stdout);
    if graph.contains("main_rows result after = true.") {
        "true".to_string()
    } else if graph.contains("main_rows result after = false.") {
        "false".to_string()
    } else if out.status.code() == Some(3) {
        "refused".to_string()
    } else {
        format!("no verdict ({})", String::from_utf8_lossy(&out.stderr).lines().next().unwrap_or(""))
    }
}

fn check_accepts(name: &str, source: &str) -> bool {
    run("check", name, source).status.success()
}

/// The census fate (`valid`, `refused`, ...) of function `func` of the
/// program, for a function whose program `oc` refuses elsewhere.
fn census_fate(name: &str, source: &str, func: &str) -> String {
    let out = run("oc-census", name, source);
    let census = String::from_utf8_lossy(&out.stdout);
    let suffix = format!(":{func}");
    census
        .lines()
        .map(|l| l.split('\t').collect::<Vec<_>>())
        .find(|c| c.len() > 4 && c[0] == "CENSUS" && c[4].ends_with(&suffix))
        .map(|c| c[1].to_string())
        .unwrap_or_else(|| format!("no census line for {func}"))
}

/// One pinned program: its name, source, the graph's verdict, the census
/// fate of function `func`, and whether `check` accepts it.
type Row = (&'static str, &'static str, &'static str, &'static str, bool, &'static str);

/// Checks every row and reports all that differ at once, so one wrong row
/// cannot hide another: `check`'s verdict, the graph's verdict, the census
/// fate, and that the graph never accepts what `check` rejects.
fn pins(rows: &[Row]) {
    let mut bad = Vec::new();
    for &(name, source, want, fate, checked, func) in rows {
        let got_checked = check_accepts(name, source);
        let got = verdict(name, source);
        let got_fate = census_fate(name, source, func);
        if got_checked != checked || got != want || got_fate != fate || (!got_checked && got == "true") {
            bad.push(format!(
                "{name}: want check={checked} oc={want} fate={fate}; got check={got_checked} oc={got} fate={got_fate}"
            ));
        }
    }
    assert!(bad.is_empty(), "{} of {} rows differ:\n{}", bad.len(), rows.len(), bad.join("\n"));
}

#[path = "ownership_batches/calls.rs"]
mod calls;
#[path = "ownership_batches/loops.rs"]
mod loops;
#[path = "ownership_batches/params.rs"]
mod params;
#[path = "ownership_batches/patterns.rs"]
mod patterns;
#[path = "ownership_batches/scoped.rs"]
mod scoped;
#[path = "ownership_batches/text.rs"]
mod text;
#[path = "ownership_batches/views.rs"]
mod views;
