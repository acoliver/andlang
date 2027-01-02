use super::{check, decide, drops};

const RECORD: &str = r#"struct D { text: String, n: i64 }
fn make() -> D { D { text: String.from("ok"), n: 4 } }
"#;

fn program(body: &str) -> String {
    format!("{RECORD}fn main() {{\n    var d = make()\n    {body}\n}}\n")
}

fn read_only(name: &str, source: &str) {
    let (status, text) = check(name, source);
    assert_eq!(status, Some(0), "{name}: {text}");
    let (status, text) = decide("oc-moves", name, source);
    assert_eq!(status, Some(0), "{name}: {text}");
    assert!(text.ends_with("MOVES\t0 same\t0 flow-only\t0 graph-only\t0 skipped\n"), "{name}: {text}");
    let (status, text) = drops(name, source);
    assert_eq!(status, Some(0), "{name}: {text}");
    assert_eq!(
        text,
        "TEMPS\t0 same\t0 graph-only\t0 core-only\nDROPS\t1 same\t0 graph-only\t0 core-only\t0 skipped\n",
        "{name}"
    );
}

fn rejects(name: &str, source: &str, site: &str) {
    let (status, text) = check(name, source);
    assert_eq!(status, Some(1), "{name}: {text}");
    let line = text.lines().last().unwrap();
    assert!(line.starts_with("GATE3\treject\tPC ") && line.ends_with(site), "{name}: {text}");
}

#[test]
fn discarding_a_record_keeps_its_owner() {
    for (name, stmt) in [("plain", "d"), ("ignore", "const _ = d")] {
        let source = program(&format!("{stmt}\n    println(d.text)"));
        read_only(&format!("discard_read_{name}"), &source);
        let deferred = program(&format!("defer println(d.text)\n    {stmt}"));
        read_only(&format!("discard_read_defer_{name}"), &deferred);
    }
}

#[test]
fn even_a_single_leaf_record_needs_an_explicit_take_to_move() {
    for (name, prefix) in [("plain", ""), ("ignore", "const _ = ")] {
        let leaf = |expr: &str| {
            program(&format!("{prefix}{expr}\n    println(d.text)"))
                .replace(", n: i64", "")
                .replace(", n: 4", "")
        };
        read_only(&format!("discard_read_leaf_{name}"), &leaf("d"));
        rejects(&format!("discard_read_take_{name}"), &leaf("take d"), ":6:5\tE0505");
    }
}

#[test]
fn discard_reads_a_tuple_or_a_string_field_without_moving() {
    read_only(
        "discard_read_tuple",
        "fn main() { const d = (String.from(\"ok\"), 4); const _ = d; println(d.0) }\n",
    );
    read_only("discard_read_field", &program("d.text\n    println(d.text)"));
    let moved = program("const s = take d.text\n    const _ = d.text");
    rejects("discard_read_moved_field", &moved, ":6:15\tE0505");
}

#[test]
fn discard_releases_only_its_own_loan() {
    let body = "const s = d.text.as_str()\n    const _ = d\n    d.text.push_str(\"!\")\n    println(s)";
    rejects("discard_read_borrowed", &program(body), ":7:5\tE0601");
    let ended = "const s = d.text.as_str()\n    const _ = d\n    println(s)\n    d.text.push_str(\"!\")";
    read_only("discard_read_last", &program(ended));
}

#[test]
fn discard_checks_the_whole_place_at_the_read() {
    for (name, stmt, col) in [("plain", "d", 5), ("ignore", "const _ = d", 15)] {
        for (kind, place, code) in [("whole", "d", "E0505"), ("part", "d.text", "E0506")] {
            let source = program(&format!("const before = take {place}\n    {stmt}"));
            rejects(&format!("discard_read_{kind}_{name}"), &source, &format!(":6:{col}\t{code}"));
        }
    }
}

#[test]
fn discard_respects_capture_liveness() {
    let edit = "const edit = () => { d.n += 1 }";
    let live = program(&format!("{edit}\n    const _ = d\n    edit()"));
    rejects("discard_read_writer", &live, ":6:15\tE0602");
    let dead = program(&format!("{edit}\n    edit()\n    const _ = d"));
    let (status, text) = check("discard_read_after", &dead);
    assert_eq!(status, Some(0), "{text}");
}

#[test]
fn discard_uses_the_alias_at_its_last_read() {
    let live = program("ref r = d\n    d.n += 1\n    const _ = r");
    rejects("discard_read_alias_live", &live, ":6:12\tE0603");
    let ended = program("ref r = d\n    const _ = r\n    d.n += 1");
    read_only("discard_read_alias_last", &ended);
}

#[test]
fn discard_reads_only_the_selected_sibling() {
    let source = program(
        "const z = (take d, make())\n    const s = take z.1\n    const _ = z.0\n    println(z.0.text)",
    );
    let name = "discard_read_sibling";
    let (status, text) = check(name, &source);
    assert_eq!(status, Some(0), "{text}");
    let (status, text) = decide("oc-moves", name, &source);
    assert_eq!(status, Some(0), "{text}");
    assert!(text.ends_with("MOVES\t2 same\t0 flow-only\t0 graph-only\t0 skipped\n"), "{text}");
    let (status, text) = drops(name, &source);
    assert_eq!(status, Some(0), "{text}");
    assert!(text.ends_with("DROPS\t2 same\t0 graph-only\t0 core-only\t0 skipped\n"), "{text}");
}
