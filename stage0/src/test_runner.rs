//! Running a test executable built by `andlang test` ([items.test]): each
//! test runs in its own process, so a panic ends only that test, and a
//! `should_panic` test passes if it exits with the panic status.

use std::path::Path;
use std::process::{Command, ExitCode, Output};

/// The exit status of a panic ([err.panic]).
const PANIC_STATUS: i32 = 101;

struct Test {
    name: String,
    should_panic: bool,
}

/// Runs the tests whose names contain `filter` (all if it is empty), and
/// prints a line per test and a summary. A filter that selects no test is
/// an error: a misspelled name must not pass by running nothing.
pub fn run(exe: &Path, filter: &str) -> Result<ExitCode, String> {
    let listing = Command::new(exe).output().map_err(|e| format!("cannot run `{}`: {e}", exe.display()))?;
    if !listing.status.success() {
        return Err(format!("cannot list the tests: `{}` failed", exe.display()));
    }
    let tests: Vec<Test> = String::from_utf8_lossy(&listing.stdout)
        .lines()
        .map(|line| match line.strip_suffix(" should_panic") {
            Some(name) => Test { name: name.to_string(), should_panic: true },
            None => Test { name: line.to_string(), should_panic: false },
        })
        .collect();
    let selected: Vec<&Test> = tests.iter().filter(|t| t.name.contains(filter)).collect();
    let filtered_out = tests.len() - selected.len();
    if selected.is_empty() && !filter.is_empty() {
        eprintln!("error: no test matches `{filter}`");
        return Ok(ExitCode::from(1));
    }
    println!("running {} test{}", selected.len(), if selected.len() == 1 { "" } else { "s" });
    let mut failed = Vec::new();
    for t in selected.iter() {
        let output = Command::new(exe)
            .arg(&t.name)
            .output()
            .map_err(|e| format!("cannot run `{}`: {e}", exe.display()))?;
        let passed =
            if t.should_panic { output.status.code() == Some(PANIC_STATUS) } else { output.status.success() };
        println!("test {} ... {}", t.name, if passed { "ok" } else { "FAILED" });
        if !passed {
            failed.push((t, output));
        }
    }
    for (t, output) in &failed {
        report_failure(t, output);
    }
    let passed = selected.len() - failed.len();
    let verdict = if failed.is_empty() { "ok" } else { "FAILED" };
    println!(
        "\ntest result: {verdict}. {passed} passed; {} failed; {filtered_out} filtered out",
        failed.len()
    );
    Ok(if failed.is_empty() { ExitCode::SUCCESS } else { ExitCode::from(1) })
}

fn report_failure(t: &Test, output: &Output) {
    println!("\n---- {} ----", t.name);
    if t.should_panic && output.status.success() {
        println!("note: the test was expected to panic, but it returned");
    } else if t.should_panic {
        println!("note: the test was expected to panic, but it ended with {}", output.status);
    }
    print!("{}", String::from_utf8_lossy(&output.stdout));
    print!("{}", String::from_utf8_lossy(&output.stderr));
}
