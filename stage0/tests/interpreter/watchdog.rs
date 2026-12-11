//! What the harness does when it stops a run (`fixtures::observe_within`).

use std::path::Path;

use super::{fixtures, interpret_fixture, Interpreted};

/// Runs again, one at a time, the fixtures that were stopped while every
/// core ran another one, and gives their names. `INTERP_LIMIT` is there
/// for a program the interpreter cannot finish. On a busy host a program
/// it does finish can wait that long for a processor, which says nothing
/// about the interpreter. The second run has the same limit.
pub(super) fn rerun_alone(results: &mut [Interpreted], cache: &Path) -> Vec<String> {
    let mut again = Vec::new();
    for result in results.iter_mut() {
        if let Interpreted::TimedOut(name) = result {
            let name = name.clone();
            *result = interpret_fixture(&fixtures::root().join(&name), cache)
                .expect("the fixture applied when it was first run");
            again.push(name);
        }
    }
    again
}

/// A stopped run is replaced by what the fixture gives alone, and named.
#[test]
fn a_stopped_fixture_is_run_again() {
    let cache = Path::new(env!("CARGO_TARGET_TMPDIR")).join("andlang-interp-rerun-cache");
    let mut results = vec![Interpreted::Same, Interpreted::TimedOut("tests/run/hello.and".to_string())];
    assert_eq!(rerun_alone(&mut results, &cache), ["tests/run/hello.and"]);
    assert!(results.iter().all(|r| matches!(r, Interpreted::Same)));
}

/// The report of a stop names the fixture, both times and the host's
/// load, whatever the host: here for this test's own process.
#[test]
fn a_stop_is_reported_with_processor_time_and_load() {
    let said = fixtures::gave_up(
        &fixtures::root().join("tests/run/hello.and"),
        std::process::id(),
        std::time::Duration::from_millis(30_100),
    );
    assert!(
        said.starts_with("tests/run/hello.and: stopped after 30.1 s of wall time, having used "),
        "{said}"
    );
    assert!(said.contains(" of processor time; ") && said.contains("load average"), "{said}");
    assert!(!said.contains("gave nothing"), "{said}");
}

/// A run that finishes in a third of the limit or more is reported with
/// both times; a quicker one is not.
#[test]
fn a_run_close_to_the_limit_is_reported() {
    use std::time::Duration;
    let hello = fixtures::root().join("tests/run/hello.and");
    let limit = Duration::from_secs(30);
    assert_eq!(fixtures::near_limit(&hello, Duration::from_millis(9_900), limit), None);
    assert_eq!(
        fixtures::near_limit(&hello, Duration::from_millis(10_000), limit).as_deref(),
        Some("tests/run/hello.and: finished after 10.0 s of wall time; it is stopped at 30 s")
    );
}
