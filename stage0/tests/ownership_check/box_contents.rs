use super::check;

const SHARED: &str = r#"struct Pair { x: i64, y: i64 }
fn read(b: Box[Pair]) -> ref Pair { b.get() }
fn main() {
    var p = Box.new(Pair { x: 7, y: 9 })
    const q = read(p)
    println("{q.x} {q.y}")
}
"#;

fn accepted(name: &str, source: &str) {
    let (code, text) = check(name, source);
    assert_eq!(code, Some(0), "{name}: {text}");
    assert!(text.contains("GATE3\taccept\t"), "{name}: {text}");
}

fn conflict(name: &str, source: &str, site: &str) {
    let (code, text) = check(name, source);
    assert_eq!(code, Some(1), "{name}: {text}");
    let line = text.lines().last().unwrap();
    assert!(line.starts_with("GATE3\treject\tPC ") && line.ends_with(site), "{name}: {text}");
}

#[test]
fn returned_box_contents_keep_the_record_shape() {
    // The result used to be a leaf, so the return itself failed with E0613.
    accepted("box_shared", SHARED);
}

#[test]
fn returned_box_contents_keep_the_same_owner_borrowed() {
    let live = SHARED.replace("    println", "    p.x += 1\n    println");
    conflict("box_shared_live", &live, ":6:12\tE0603");
    let replace = live.replace("p.x += 1", "p = Box.new(Pair { x: 1, y: 2 })");
    conflict("box_shared_replace", &replace, ":6:9\tE0603");
    let dead = SHARED.replace("\n}\n", "\n    p.x += 1\n}\n");
    accepted("box_shared_dead", &dead);
}

#[test]
fn borrowed_box_contents() {
    accepted("box_contents", include_str!("../../../tests/run/box/borrowed_contents.and"));
}

#[test]
fn box_contents_exclusive_loan_conflicts_with_a_live_reader() {
    let scalar = "fn main() {\n    var b = Box.new(5)\n    const r: ref i64 = b.get()\n    const m = b.get_mut()\n    m *= 3\n    println(\"{r}\")\n}\n";
    conflict("box_scalar_live", scalar, ":4:15\tE0601");
    let via = SHARED
        .replace("fn main()", "fn write(mut b: Box[Pair]) -> mut ref Pair { b.get_mut() }\nfn main()")
        .replace("    println", "    const w = write(mut p)\n    w.x += 4\n    println");
    conflict("box_pair_live", &via, ":7:15\tE0601");
}

#[test]
fn box_contents_written_through_a_loan_stay_exclusive() {
    let via = SHARED
        .replace(
            "fn read(b: Box[Pair]) -> ref Pair { b.get() }",
            "fn write(mut b: Box[Pair]) -> mut ref Pair { b.get_mut() }",
        )
        .replace("read(p)", "write(mut p)")
        .replace("println(\"{q.x} {q.y}\")", "p = Box.new(Pair { x: 1, y: 2 })\n    q.x += 4");
    conflict("box_writer_replace", &via, ":6:9\tE0603");
    let direct = via.replace("write(mut p)", "p.get_mut()");
    conflict("box_direct_replace", &direct, ":6:9\tE0603");
    let other = via
        .replace("    p = Box.new", "    var other = Box.new")
        .replace("    q.x", "    other.y += 1\n    q.x");
    accepted("box_other", &other);
}
