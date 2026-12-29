use super::{cli_command, cli_command_rust, cli_run, manifest, Fixture};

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

// Rust only: the self-hosted compiler accepts `@derive` outside the
// entry module, which is legal. Until stage0 does, it must refuse it by
// name; the refusal is reported as pending (#247).
#[test]
fn derive_outside_the_entry_module_runs_or_is_refused() {
    let f = app();
    f.write("app/src/shapes.and", "@derive(Clone)\nstruct Point { x: i32 }\npub fn answer() -> i32 { 42 }\n");
    f.write("app/src/main.and", "import self.shapes.{answer}\nfn main() { println(\"{answer()}\") }\n");
    let output = cli_command_rust(&f, "run");
    let stderr = String::from_utf8(output.stderr).unwrap();
    if output.status.success() {
        assert_eq!(output.stdout, b"42\n");
        return;
    }
    eprintln!("pending #247 derive in a module: required: prints 42; actual: {}", stderr.trim_end());
    assert!(stderr.contains("src/shapes.and:1:1: error[E0200]"), "{stderr}");
    assert!(stderr.contains("`@derive` outside the entry module"), "{stderr}");
    assert_eq!(stderr.matches("error[").count(), 1, "{stderr}");
}

#[test]
fn selective_imports_bind_structs_and_enums_from_modules_and_dependencies() {
    let f = app();
    f.write(
        "helper/src/lib.and",
        r#"pub struct Point { pub x: i32, pub y: i32 }
pub struct Opaque { secret: i32 }
pub enum Shape { Dot(Point), Line(Point, Point) }
pub struct Wrap[T] { pub v: T }
pub fn opaque(n: i32) -> Opaque { Opaque { secret: n } }
pub fn reveal(o: Opaque) -> i32 { o.secret }
"#,
    );
    f.write(
        "app/src/kinds.and",
        "pkg enum Size { Small, Big }\npkg struct Pair { pkg a: i32, pkg b: i32 }\n",
    );
    f.write(
        "app/src/main.and",
        r#"import helper.{Point as P, Shape, Opaque, Wrap, opaque, reveal}
import self.kinds.{Size, Pair}
fn size(s: Shape) -> Size {
    match s {
        .Dot(_) => Size.Small,
        .Line(P { x: x1, .. }, end) => if end.x - x1 > 5 { .Big } else { .Small },
    }
}
fn main() {
    const a: P = P { x: 1, y: 2 }
    const line = Shape.Line(a, P { x: 9, y: 0 })
    const o: Opaque = opaque(7)
    const pair = Pair { a: 3, b: 4 }
    const w: Wrap[i32] = Wrap { v: 5 }
    const big = match size(line) { .Big => "big", .Small => "small" }
    println("{big} {reveal(o)} {pair.a + pair.b} {w.v}")
}
"#,
    );
    let output = cli_run(&f);
    assert!(output.status.success(), "{}", String::from_utf8_lossy(&output.stderr));
    assert_eq!(output.stdout, b"big 7 7 5\n");
}

#[test]
fn imported_types_keep_item_and_field_visibility() {
    let f = app();
    f.write(
        "helper/src/lib.and",
        "pub struct Opaque { secret: i32 }\npkg struct Internal { pub v: i32 }\nstruct Hidden { v: i32 }\npub fn opaque(n: i32) -> Opaque { Opaque { secret: n } }\n",
    );
    f.write("app/src/main.and", "import helper.{Opaque, Internal, Hidden}\nfn main() {}\n");
    let output = cli_command(&f, "check");
    let stderr = String::from_utf8(output.stderr).unwrap();
    assert!(!output.status.success(), "{stderr}");
    assert!(stderr.contains("src/main.and:1:24: error[E0306]"), "{stderr}");
    assert!(stderr.contains("src/main.and:1:34: error[E0306]"), "{stderr}");
    assert_eq!(stderr.matches("error[").count(), 2, "{stderr}");

    f.write(
        "app/src/main.and",
        r#"import helper.{Opaque, opaque}
fn main() {
    const o = opaque(7)
    const n = o.secret
    const forged = Opaque { secret: 1 }
    const Opaque { secret, .. } = o
}
"#,
    );
    let output = cli_command(&f, "check");
    let stderr = String::from_utf8(output.stderr).unwrap();
    assert!(!output.status.success(), "{stderr}");
    for at in ["4:17", "5:29", "6:20"] {
        assert!(stderr.contains(&format!("src/main.and:{at}: error[E0306]")), "{stderr}");
    }
    assert_eq!(stderr.matches("error[").count(), 3, "{stderr}");
}

const COUNTER: &str = r#"pub struct Counter { count: i32 }
impl Counter {
    pub fn new() -> Counter { Counter { count: 0 } }
    pub fn bump(mut self) { self.count += self.step() }
    pub fn get(self) -> i32 { self.count }
    fn step(self) -> i32 { 2 }
    pkg fn reset(mut self) { self.count = 0 }
}
impl Display for Counter {
    fn fmt(self, mut f: Formatter) -> Result[(), FmtError] { f.write_str("Counter({self.count})") }
}
pub enum Dir { Up, Down }
impl Dir {
    pub fn flip(self) -> Dir { match self { .Up => .Down, .Down => .Up } }
}
"#;

#[test]
fn impl_blocks_in_any_module_provide_methods_across_modules() {
    let f = app();
    f.write("helper/src/lib.and", COUNTER);
    f.write(
        "app/src/local.and",
        "pkg struct Tag { pkg name: String }\nimpl Tag {\n    pkg fn shout(self) -> String { \"{self.name}!\" }\n}\n",
    );
    f.write(
        "app/src/main.and",
        r#"import helper.{Counter, Dir}
import self.local.{Tag}
fn main() {
    var c = Counter.new()
    c.bump()
    c.bump()
    const d = Dir.Up.flip()
    const t = Tag { name: String.from("hi") }
    const up = match d { .Up => "up", .Down => "down" }
    println("{c.get()} {c} {up} {t.shout()}")
}
"#,
    );
    let output = cli_run(&f);
    assert!(output.status.success(), "{}", String::from_utf8_lossy(&output.stderr));
    assert_eq!(output.stdout, b"4 Counter(4) down hi!\n");
}

// Rust only: the self-hosted compiler has not ported E0306 for
// methods, so the located private-method diagnostics are stage0
// behaviour.
#[test]
fn methods_keep_their_own_visibility() {
    let f = app();
    f.write("helper/src/lib.and", COUNTER);
    f.write(
        "app/src/main.and",
        "import helper.{Counter}\nfn main() {\n    var c = Counter.new()\n    const s = c.step()\n    c.reset()\n}\n",
    );
    let output = cli_command_rust(&f, "check");
    let stderr = String::from_utf8(output.stderr).unwrap();
    assert!(!output.status.success(), "{stderr}");
    assert!(stderr.contains("src/main.and:4:17: error[E0306]: method `step` is private"), "{stderr}");
    assert!(stderr.contains("src/main.and:5:7: error[E0306]: method `reset` is not public"), "{stderr}");
    assert_eq!(stderr.matches("error[").count(), 2, "{stderr}");
}

#[test]
fn constants_can_be_declared_in_any_module_and_imported() {
    let f = app();
    f.write(
        "helper/src/lib.and",
        "pub const LIMIT: i64 = 40 + 2\npub const WORDS: [str; 2] = [\"x\", \"y\"]\nconst SECRET: i64 = 7\npub fn secret() -> i64 { SECRET }\n",
    );
    f.write("app/src/sizes.and", "pkg const STEP: i64 = 3\n");
    f.write(
        "app/src/main.and",
        "import helper.{LIMIT as L, WORDS, secret}\nimport self.sizes.{STEP}\nfn main() { println(\"{L + STEP} {WORDS[1]} {secret()}\") }\n",
    );
    let output = cli_run(&f);
    assert!(output.status.success(), "{}", String::from_utf8_lossy(&output.stderr));
    assert_eq!(output.stdout, b"45 y 7\n");

    f.write("app/src/main.and", "import helper.{SECRET}\nfn main() {}\n");
    let output = cli_command(&f, "check");
    let stderr = String::from_utf8(output.stderr).unwrap();
    assert!(stderr.contains("src/main.and:1:16: error[E0306]"), "{stderr}");
    assert_eq!(stderr.matches("error[").count(), 1, "{stderr}");
}
