use super::{cli_command, cli_run, manifest, Fixture};

fn app() -> Fixture {
    let f = Fixture::new();
    f.write("app/andlang.toml", manifest("app", "[dependencies]\nhelper = { path = \"../helper\" }\n"));
    f.write("helper/andlang.toml", manifest("library", ""));
    f
}

const SHAPES: &str = r#"struct Point { x: i32, y: i32 }
enum Kind { Small, Large(i32) }

fn classify(p: Point) -> Kind {
    if p.x + p.y < 10 { .Small } else { .Large(p.x + p.y) }
}

pub fn describe(x: i32, y: i32) -> String {
    match classify(Point { x, y }) {
        .Small => String.from("small"),
        .Large(n) => "large {n}",
    }
}
"#;

#[test]
fn modules_declare_and_use_their_own_structs_and_enums() {
    let f = app();
    f.write("app/src/shapes.and", SHAPES);
    f.write("helper/src/lib.and", SHAPES);
    // Same-named types in three modules of two packages stay distinct.
    f.write(
        "app/src/main.and",
        r#"import self.shapes.{describe}
import helper.{describe as remote}
struct Point { label: String }
enum Kind { Entry }
fn main() {
    const p = Point { label: String.from("entry point") }
    const k = Kind.Entry
    match k { .Entry => println("{describe(1, 2)} {remote(20, 30)} {p.label}") }
}
"#,
    );
    let output = cli_run(&f);
    assert!(output.status.success(), "{}", String::from_utf8_lossy(&output.stderr));
    assert_eq!(output.stdout, b"small large 50 entry point\n");
}

#[test]
fn derive_outside_the_entry_module_is_reported() {
    let f = app();
    f.write("app/src/shapes.and", "@derive(Clone)\nstruct Point { x: i32 }\npub fn answer() -> i32 { 42 }\n");
    f.write("app/src/main.and", "import self.shapes.{answer}\nfn main() { println(\"{answer()}\") }\n");
    let output = cli_command(&f, "check");
    let stderr = String::from_utf8(output.stderr).unwrap();
    assert!(!output.status.success(), "{stderr}");
    assert!(stderr.contains("src/shapes.and:1:1: error[E0200]"), "{stderr}");
    assert!(stderr.contains("`@derive` outside the entry module"), "{stderr}");
    assert_eq!(stderr.matches("error[").count(), 1, "{stderr}");
}
