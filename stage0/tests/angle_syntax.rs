//! Gate 5 #243: the default (v0.1) parse of `<`/`>` in call arguments
//! and shifts, and of `[ ]` as index versus generic instantiation, plus
//! the v0.2 `<>` parse, checks and `fmt` under
//! `--language-version=v0.2`. Parse-tree assertions go through
//! `andlang parse`, with no source positions; v0.2 behaviour is also
//! checked through `check` and `fmt` on scratch files.

mod fixtures;

#[path = "angle_syntax/checker.rs"]
mod checker;

use std::path::{Path, PathBuf};
use std::process::Command;
use std::sync::OnceLock;

/// The self-hosted compiler, built once by stage0 with `--release`.
fn compiler() -> &'static Path {
    static EXE: OnceLock<PathBuf> = OnceLock::new();
    EXE.get_or_init(|| fixtures::build_stage1("andlang-angle-syntax-stage1"))
}

#[derive(Debug)]
struct Node {
    label: String,
    children: Vec<Node>,
}

/// One dump line as a position-free label: the node kind, plus the
/// operator for a `binary` or a `unary`, the name for a `name`/`field`/
/// `tgeneric`/`pbind`, and the value for an `int`. Diagnostic lines are
/// dropped.
fn label_of(line: &str) -> Option<String> {
    let rest = line.trim_start();
    if rest.starts_with("error ") || rest.starts_with("warning ") {
        return None;
    }
    let mut parts = rest.split_whitespace();
    let kind = parts.next()?;
    let label = match kind {
        // `binary 26:31 < 28:29` and `unary 26:28 -`: the operator
        // follows the span, so skip one token.
        "binary" | "unary" => format!("{kind} {}", parts.nth(1)?),
        "name" | "field" | "tgeneric" | "pbind" => {
            let name = parts.nth(1)?.split('@').next()?;
            format!("{kind} {name}")
        }
        // `int 27:28 1 -` and `bool 44:48 true`: the value follows
        // the span, so skip one token.
        "int" | "bool" => format!("{kind} {}", parts.nth(1)?),
        _ => kind.to_string(),
    };
    Some(label)
}

fn parse_tree(path: &Path) -> Vec<Node> {
    parse_tree_versioned(path, None)
}

fn parse_tree_v02(path: &Path) -> Vec<Node> {
    parse_tree_versioned(path, Some("v0.2"))
}

fn parse_tree_versioned(path: &Path, version: Option<&str>) -> Vec<Node> {
    let mut cmd = Command::new(compiler());
    cmd.arg("parse");
    if let Some(v) = version {
        cmd.arg(format!("--language-version={v}"));
    }
    let out = cmd.arg(path).output().unwrap();
    assert!(out.status.success(), "parse failed: {}", String::from_utf8_lossy(&out.stderr));
    let stdout = String::from_utf8_lossy(&out.stdout);
    assert!(!stdout.lines().any(|l| l.starts_with("error E")), "parse reported an error:\n{stdout}");
    let lines: Vec<(usize, String)> = stdout
        .lines()
        .filter_map(|line| {
            let indent = line.len() - line.trim_start().len();
            label_of(line).map(|label| (indent / 2, label))
        })
        .collect();
    fn build(lines: &[(usize, String)], start: usize, depth: usize) -> (Vec<Node>, usize) {
        let mut nodes = Vec::new();
        let mut i = start;
        while i < lines.len() && lines[i].0 == depth {
            let mut node = Node { label: lines[i].1.clone(), children: Vec::new() };
            i += 1;
            if i < lines.len() && lines[i].0 == depth + 1 {
                let (children, next) = build(lines, i, depth + 1);
                node.children = children;
                i = next;
            }
            nodes.push(node);
        }
        (nodes, i)
    }
    build(&lines, 0, 0).0
}

fn find<'a>(nodes: &'a [Node], pred: &dyn Fn(&Node) -> bool) -> Option<&'a Node> {
    for node in nodes {
        if pred(node) {
            return Some(node);
        }
        if let Some(found) = find(&node.children, &pred) {
            return Some(found);
        }
    }
    None
}

/// The `bind` for `name`.
fn binding<'a>(tree: &'a [Node], name: &str) -> &'a Node {
    find(tree, &|n: &Node| n.label == "bind" && n.children.iter().any(|c| c.label == format!("pbind {name}")))
        .unwrap_or_else(|| panic!("no binding `{name}` in parse tree"))
}

/// The expression initialized by the `bind` for `name`.
fn binding_init<'a>(tree: &'a [Node], name: &str) -> &'a Node {
    binding(tree, name)
        .children
        .iter()
        .find(|c| c.label == "init")
        .and_then(|init| init.children.first())
        .unwrap_or_else(|| panic!("binding `{name}` has no init expression"))
}

/// The argument expressions of a `call`, in order.
fn call_args(call: &Node) -> Vec<&Node> {
    assert_eq!(call.label, "call");
    call.children[1..]
        .iter()
        .map(|arg| {
            assert_eq!(arg.label, "arg");
            &arg.children[0]
        })
        .collect()
}

fn assert_binary(node: &Node, op: &str, left: &str, right: &str) {
    assert_eq!(node.label, format!("binary {op}"), "node: {node:?}");
    assert_eq!(node.children.len(), 2);
    assert_eq!(node.children[0].label, left, "left of `{op}`");
    assert_eq!(node.children[1].label, right, "right of `{op}`");
}

fn assert_unary(node: &Node, op: &str, child: &str) {
    assert_eq!(node.label, format!("unary {op}"), "node: {node:?}");
    assert_eq!(node.children.len(), 1);
    assert_eq!(node.children[0].label, child);
}

#[test]
fn call_arguments_keep_comparisons_and_shift() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("angle-syntax");
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(&dir).unwrap();
    let program = dir.join("calls.and");
    std::fs::write(
        &program,
        r#"fn f(a: bool, b: bool) -> bool { a && b }
fn main() {
    const a = 1
    const b = 2
    const c = 3
    const d = 4
    const pair = f(a < b, c >= d)
    const trap = f(a < b, c > (d))
    const shifted = a < b >> c
}
"#,
    )
    .unwrap();
    let tree = parse_tree(&program);

    let pair = binding_init(&tree, "pair");
    assert_eq!(pair.children[0].label, "name f");
    let args = call_args(pair);
    assert_eq!(args.len(), 2);
    assert_binary(args[0], "<", "name a", "name b");
    assert_binary(args[1], ">=", "name c", "name d");

    let trap = binding_init(&tree, "trap");
    assert_eq!(trap.children[0].label, "name f");
    let args = call_args(trap);
    assert_eq!(args.len(), 2);
    assert_binary(args[0], "<", "name a", "name b");
    assert_binary(args[1], ">", "name c", "paren");
    assert_eq!(args[1].children[1].children[0].label, "name d");

    // `a < b >> c` is `a < (b >> c)`: the shift stays on the right.
    let shifted = binding_init(&tree, "shifted");
    assert_binary(shifted, "<", "name a", "binary >>");
    assert_binary(&shifted.children[1], ">>", "name b", "name c");
}

fn assert_index(node: &Node, base: &str, index: &str) {
    assert_eq!(node.label, "index");
    assert_eq!(node.children[0].label, base);
    assert_eq!(node.children[1].label, index);
}

#[test]
fn bracket_forms_keep_index_and_generic_meanings() {
    let tree = parse_tree(&fixtures::root().join("tests/fmt/angle-boundaries.in.and"));

    // `ops[0](41)`: an indexed value called, not a generic call.
    let bumped = binding_init(&tree, "bumped");
    assert_index(&bumped.children[0], "name ops", "int 0");
    assert_eq!(call_args(bumped)[0].label, "int 41");

    // `first[i64](xs[..])`: the head is an index, the argument an index
    // over a range.
    let head = binding_init(&tree, "head");
    assert_index(&head.children[0], "name first", "name i64");
    let arg = call_args(head)[0];
    assert_index(arg, "name xs", "range");

    // `grid2[1][0]`: two nested indexes.
    let picked = binding_init(&tree, "picked");
    assert_eq!(picked.label, "index");
    assert_eq!(picked.children[1].label, "int 0");
    assert_index(&picked.children[0], "name grid2", "int 1");

    // `Map[List[i32], str].new()`: an instantiation, with the nested
    // `List[i32]` an index inside it.
    let lookup = binding_init(&tree, "lookup");
    assert_eq!(lookup.label, "call");
    let field = &lookup.children[0];
    assert_eq!(field.label, "field new");
    let instantiate = &field.children[0];
    assert_eq!(instantiate.label, "instantiate");
    assert_eq!(instantiate.children[0].label, "name Map");
    assert_index(&instantiate.children[1], "name List", "name i32");
    assert_eq!(instantiate.children[2].label, "name str");

    // `List[List[i32]]` as a type: nested generics, not an index.
    let grid = binding(&tree, "grid");
    let ty = grid.children.iter().find(|c| c.label == "type").unwrap();
    assert_eq!(ty.children[0].label, "tgeneric List");
    assert_eq!(ty.children[0].children[0].label, "tgeneric List");
    assert_eq!(ty.children[0].children[0].children[0].label, "tpath");
}

/// A scratch file under `CARGO_TARGET_TMPDIR/angle-syntax-v02`, written
/// fresh for each v0.2 test. Returns the path; the file is removed on
/// the next call for the same name.
fn scratch(name: &str, text: &str) -> PathBuf {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("angle-syntax-v02");
    std::fs::create_dir_all(&dir).unwrap();
    let path = dir.join(name);
    std::fs::write(&path, text).unwrap();
    path
}

fn check_versioned(path: &Path, version: Option<&str>) -> std::process::Output {
    let mut cmd = Command::new(compiler());
    cmd.current_dir(fixtures::root()).args(["check", "--error-format=short"]);
    if let Some(v) = version {
        cmd.arg(format!("--language-version={v}"));
    }
    cmd.arg(path).output().unwrap()
}

fn assert_check_ok(path: &Path, version: Option<&str>) {
    let out = check_versioned(path, version);
    assert!(out.status.success(), "check failed:\n{}", String::from_utf8_lossy(&out.stderr));
}

/// E0204 for a trap, reported at the base of the generic-argument
/// parse (the `a` in `f(a < b, ...)`), with the reason that `>(`
/// follows the `<`.
fn assert_e0204_at(path: &Path, line: usize, col: usize) {
    let out = check_versioned(path, Some("v0.2"));
    assert_eq!(out.status.code(), Some(1), "check should reject:\n{}", String::from_utf8_lossy(&out.stderr));
    let stderr = String::from_utf8_lossy(&out.stderr);
    let want = format!("{}:{line}:{col}: error[E0204]:", path.display());
    assert!(stderr.contains(&want), "expected `{want}` in:\n{stderr}");
    assert!(
        stderr.contains("starts generic arguments here, because `>(` follows"),
        "expected the `>(` reason in:\n{stderr}"
    );
}

/// Runs `ir` on `path` as `check_versioned` does. `ir` gates on the
/// same diagnostics, so a program `check` rejects must fail `ir` too.
fn ir_versioned(path: &Path, version: Option<&str>) -> std::process::Output {
    let mut cmd = Command::new(compiler());
    cmd.current_dir(fixtures::root()).args(["ir", "--error-format=short"]);
    if let Some(v) = version {
        cmd.arg(format!("--language-version={v}"));
    }
    cmd.arg(path).output().unwrap()
}

fn assert_ir_ok(path: &Path) {
    let out = ir_versioned(path, Some("v0.2"));
    assert!(
        out.status.success(),
        "ir failed:
{}",
        String::from_utf8_lossy(&out.stderr)
    );
    assert!(!out.stdout.is_empty(), "ir printed nothing for a valid program");
}

fn assert_rejected_check_and_ir(path: &Path, want: &str, must_not_contain: &str) {
    for (label, out) in
        [("check", check_versioned(path, Some("v0.2"))), ("ir", ir_versioned(path, Some("v0.2")))]
    {
        assert_eq!(
            out.status.code(),
            Some(1),
            "{label} should reject {want}:
{}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert!(out.stdout.is_empty(), "{label} printed a dump despite rejecting {want}");
        let stderr = String::from_utf8_lossy(&out.stderr);
        assert!(
            stderr.contains(want),
            "{label}: expected `{want}` in:
{stderr}"
        );
        assert!(
            !stderr.contains(must_not_contain),
            "{label}: must not report `{must_not_contain}` for {want}:
{stderr}"
        );
    }
}

fn assert_e0204_not_via_explicit(path: &Path, want: &str) {
    let out = check_versioned(path, Some("v0.2"));
    assert_eq!(
        out.status.code(),
        Some(1),
        "check should reject:
{}",
        String::from_utf8_lossy(&out.stderr)
    );
    let stderr = String::from_utf8_lossy(&out.stderr);
    assert!(
        stderr.contains(want),
        "expected `{want}` in:
{stderr}"
    );
    assert!(
        !stderr.contains("error[E0402]"),
        "nongeneric angle call must not fall through to explicit_generic_call E0402:
{stderr}"
    );
    assert!(
        !stderr.contains("unknown name `i32`"),
        "generic arguments of a value base are not types:
{stderr}"
    );
}

#[test]
fn v02_comparisons_and_trap_parse_as_they_read() {
    let path = scratch(
        "comparisons.and",
        r#"fn f(a: bool, b: bool) -> bool { a && b }
fn main() {
    const a = 1
    const b = 2
    const c = 3
    const d = 4
    const pair = f(a < b, c >= d)
    const plain = f(a < b, c > d)
    const shifted = a < b >> c
    const trap = f(a < b, c > (d))
}
"#,
    );
    let tree = parse_tree_v02(&path);

    let pair = binding_init(&tree, "pair");
    assert_eq!(pair.children[0].label, "name f");
    let args = call_args(pair);
    assert_eq!(args.len(), 2);
    assert_binary(args[0], "<", "name a", "name b");
    assert_binary(args[1], ">=", "name c", "name d");

    // `c > d` without parentheses: `d` is not a follower, so two arguments.
    let plain = binding_init(&tree, "plain");
    let args = call_args(plain);
    assert_eq!(args.len(), 2);
    assert_binary(args[1], ">", "name c", "name d");

    // `>>` after `b` stays a shift: the trial fails and `>>` is restored.
    let shifted = binding_init(&tree, "shifted");
    assert_binary(shifted, "<", "name a", "binary >>");
    assert_binary(&shifted.children[1], ">>", "name b", "name c");

    // The trap: `f(a < b, c > (d))` is one generic argument `a<b, c>(d)`.
    let trap = binding_init(&tree, "trap");
    assert_eq!(trap.label, "call");
    assert_eq!(trap.children.len(), 2);
    assert_eq!(trap.children[0].label, "name f");
    let inner = call_args(trap)[0];
    assert_eq!(inner.label, "call");
    assert_eq!(inner.children[0].label, "instantiate");
    assert_eq!(inner.children[0].children[0].label, "name a");
}

#[test]
fn v02_trap_and_its_repair() {
    let path = scratch(
        "trap.and",
        r#"fn f(a: bool, b: bool) -> bool { a && b }
fn main() {
    const a = 1
    const b = 2
    const c = 3
    const d = 4
    const trap = f(a < b, c > (d))
}
"#,
    );
    // The generic call resolves on a non-generic value. E0204 is
    // reported at the base `a` (line 7, column 20), not at `f`, and
    // alone: the outer call's arity is not restated as E0402.
    assert_e0204_at(&path, 7, 20);
    assert_rejected_check_and_ir(&path, "error[E0204]", "error[E0402]");

    let repaired = scratch(
        "repaired.and",
        r#"fn f(a: bool, b: bool) -> bool { a && b }
fn main() {
    const a = 1
    const b = 2
    const c = 3
    const d = 4
    const ok = f((a < b), (c > (d)))
}
"#,
    );
    assert_check_ok(&repaired, Some("v0.2"));
}

#[test]
fn v02_generics_parse_with_split_closes() {
    let path = scratch(
        "generics.and",
        r#"fn first<T: Clone>(xs: [T]) -> T { xs[0].clone() }
fn main() {
    const a = [1, 2]
    const head = first<i64>(a[..])
    var grid: List<List<i32>> = List.new()
    var by_key: Map<i64, List<i32>> = Map.new()
    const lookup = Map<List<i32>, str>.new()
    const picked = grid[0]
}
"#,
    );
    let tree = parse_tree_v02(&path);

    // `first<i64>(a[..])`: the generic list closes before the call, and
    // the argument stays an index over a range.
    let head = binding_init(&tree, "head");
    assert_eq!(head.label, "call");
    assert_eq!(head.children[0].label, "instantiate");
    assert_eq!(head.children[0].children[0].label, "name first");
    assert_eq!(head.children[0].children[1].label, "name i64");
    assert_index(call_args(head)[0], "name a", "range");

    // `List<List<i32>>`: both lists close on the split `>>`.
    let grid = binding(&tree, "grid");
    let ty = grid.children.iter().find(|c| c.label == "type").unwrap();
    assert_eq!(ty.children[0].label, "tgeneric List");
    assert_eq!(ty.children[0].children[0].label, "tgeneric List");
    assert_eq!(ty.children[0].children[0].children[0].label, "tpath");

    // `Map<List<i32>, str>.new()`: the nested list closes inside the outer.
    let lookup = binding_init(&tree, "lookup");
    assert_eq!(lookup.label, "call");
    let field = &lookup.children[0];
    assert_eq!(field.label, "field new");
    let instantiate = &field.children[0];
    assert_eq!(instantiate.label, "instantiate");
    assert_eq!(instantiate.children[0].label, "name Map");
    assert_eq!(instantiate.children[1].label, "instantiate");
    assert_eq!(instantiate.children[1].children[0].label, "name List");
    assert_eq!(instantiate.children[1].children[1].label, "name i32");
    assert_eq!(instantiate.children[2].label, "name str");

    // `grid[0]` stays an index, never an instantiation.
    assert_index(binding_init(&tree, "picked"), "name grid", "int 0");
}

#[test]
fn v02_line_break_before_angle_is_a_comparison() {
    let path = scratch(
        "linebreak.and",
        r#"fn main() {
    const a = 1
    const b = 2
    const ok = a
        < b
}
"#,
    );
    let tree = parse_tree_v02(&path);
    assert_binary(binding_init(&tree, "ok"), "<", "name a", "name b");
}

#[test]
fn v02_array_repeat_length_shift_and_negative_forms() {
    // `[T; n >> 1]` in a generic argument: the length is an expression,
    // so the shift is not split at delimiter depth inside `[]`.
    let path = scratch(
        "repeat.and",
        r#"fn id<T>(take v: T) -> T { v }
fn main() {
    const n = id<[i32; 8 >> 1]>([0; 4])
    const mixed = n[0] - 1
    const neg = -n[1]
    const not = !true
}
"#,
    );
    let tree = parse_tree_v02(&path);
    let id_call = binding_init(&tree, "n");
    assert_eq!(id_call.label, "call");
    assert_eq!(id_call.children[0].label, "instantiate");
    assert_eq!(id_call.children[0].children[1].label, "repeat");
    assert_binary(&id_call.children[0].children[1].children[1], ">>", "int 8", "int 1");
    let mixed = binding_init(&tree, "mixed");
    assert_binary(mixed, "-", "index", "int 1");
    assert_unary(binding_init(&tree, "neg"), "-", "index");
    assert_unary(binding_init(&tree, "not"), "!", "bool true");
}

#[test]
fn v02_mixed_notation_is_rejected() {
    // The notations are not alternatives within one version: a `[]`
    // generic in a v0.2 file is not an instantiation, and an angle
    // declaration in a v0.1 file is not a generic declaration.
    let path = scratch(
        "mixed.and",
        r#"fn id<T>(take v: T) -> T { v }
fn main() {
    const n = id[i32](1)
}
"#,
    );
    let out = check_versioned(&path, Some("v0.2"));
    assert_eq!(
        out.status.code(),
        Some(1),
        "mixed notation should be rejected:\n{}",
        String::from_utf8_lossy(&out.stderr)
    );
    let stderr = String::from_utf8_lossy(&out.stderr);
    assert!(
        stderr
            .contains(":3:15: error[E0200]: calling this kind of expression is not yet supported by stage0"),
        "expected E0200 at the `id[i32](1)` call:\n{stderr}"
    );

    let out = check_versioned(&path, None);
    assert_eq!(
        out.status.code(),
        Some(1),
        "v0.1 should reject the angle declaration:\n{}",
        String::from_utf8_lossy(&out.stderr)
    );
    assert!(
        String::from_utf8_lossy(&out.stderr).contains("error[E0203]"),
        "expected E0203 for `fn id<T>` under v0.1:\n{}",
        String::from_utf8_lossy(&out.stderr)
    );
}

#[test]
fn v02_chained_comparison_keeps_its_e0202() {
    // The struct-literal rejection above is not a chained
    // comparison; an actual chain still reports E0202 in both
    // versions.
    for version in [Some("v0.2"), Some("v0.1")] {
        let path = scratch(
            "chained.and",
            r#"fn main() {
    const a = 1
    const b = a < 2 < 3
}
"#,
        );
        let out = check_versioned(&path, version);
        assert_eq!(out.status.code(), Some(1), "chained comparison should reject in {version:?}");
        let stderr = String::from_utf8_lossy(&out.stderr);
        assert!(
            stderr.contains(":3:21: error[E0202]: comparison operators cannot be chained"),
            "expected the chained-comparison E0202 in {version:?}:\n{stderr}"
        );
    }
}

#[test]
fn v02_fmt_is_idempotent_with_expected_spacing() {
    let path = scratch(
        "fmt.and",
        r#"fn first<T: Clone>(xs: [T]) -> T { xs[0].clone() }
fn main() {
    var grid: List<List<i32>>=List.new()
    var by_key: Map<i64,List<i32>>=Map.new()
    var bits = 0b1100
    bits<<=2
    bits>>=1
    const right = 256>>2>>1
    const hi = (8>>1)>3
}
"#,
    );
    let fmt = |check: bool| {
        let mut cmd = Command::new(compiler());
        cmd.args(["fmt", "--language-version=v0.2"]);
        if check {
            cmd.arg("--check");
        }
        cmd.arg(&path).output().unwrap()
    };
    let out = fmt(false);
    assert!(out.status.success(), "fmt failed:\n{}", String::from_utf8_lossy(&out.stderr));
    // Both closing angles stay tight. The assignment is a separate operator.
    let want = r#"fn first<T: Clone>(xs: [T]) -> T { xs[0].clone() }
fn main() {
    var grid: List<List<i32>> = List.new()
    var by_key: Map<i64, List<i32>> = Map.new()
    var bits = 0b1100
    bits <<= 2
    bits >>= 1
    const right = 256 >> 2 >> 1
    const hi = (8 >> 1) > 3
}
"#;
    assert_eq!(std::fs::read_to_string(&path).unwrap(), want);
    let out = fmt(false);
    assert!(out.status.success(), "second fmt failed:\n{}", String::from_utf8_lossy(&out.stderr));
    assert_eq!(std::fs::read_to_string(&path).unwrap(), want);
    assert!(fmt(true).status.success(), "fmt --check failed after formatting");
}

#[test]
fn v02_fmt_check_and_syntax_errors_do_not_write() {
    let unformatted = scratch("fmt-check.and", "fn main() {\n    var bits = 0b1100\n    bits>>=1\n}\n");
    let before = std::fs::read(&unformatted).unwrap();
    let out = Command::new(compiler())
        .args(["fmt", "--language-version=v0.2", "--check"])
        .arg(&unformatted)
        .output()
        .unwrap();
    assert_eq!(out.status.code(), Some(1), "fmt --check should report the unformatted file");
    assert_eq!(
        String::from_utf8_lossy(&out.stdout),
        format!("{}\n", unformatted.display()),
        "fmt --check should name the file that would change"
    );
    assert_eq!(std::fs::read(&unformatted).unwrap(), before, "fmt --check wrote to the file");

    let broken = scratch("fmt-broken.and", "fn main() {\n    var x =\n}\n");
    let before = std::fs::read(&broken).unwrap();
    let out =
        Command::new(compiler()).args(["fmt", "--language-version=v0.2"]).arg(&broken).output().unwrap();
    assert_eq!(out.status.code(), Some(1), "fmt should reject a syntax error");
    assert!(
        String::from_utf8_lossy(&out.stderr).contains("it has syntax errors"),
        "expected a syntax-error reason:\n{}",
        String::from_utf8_lossy(&out.stderr)
    );
    assert_eq!(std::fs::read(&broken).unwrap(), before, "fmt wrote despite the syntax error");
}

#[test]
fn v02_standalone_and_package_manifest_select_the_version() {
    let standalone = scratch(
        "standalone.and",
        r#"fn main() {
    var xs: List<i32> = List.new()
    xs.push(1)
    println("{xs.len()}")
}
"#,
    );
    assert_check_ok(&standalone, Some("v0.2"));

    let pkg = Path::new(env!("CARGO_TARGET_TMPDIR")).join("angle-syntax-v02/package");
    let _ = std::fs::remove_dir_all(&pkg);
    std::fs::create_dir_all(pkg.join("src")).unwrap();
    std::fs::write(
        pkg.join("andlang.toml"),
        r#"[package]
name = "angles"
version = "0.1.0"
edition = "2027"
language-version = "v0.2"
"#,
    )
    .unwrap();
    std::fs::write(
        pkg.join("src/main.and"),
        r#"fn main() {
    var xs: List<i32> = List.new()
    xs.push(1)
    println("{xs.len()}")
}
"#,
    )
    .unwrap();
    let out = Command::new(compiler())
        .current_dir(fixtures::root())
        .args(["check", "--error-format=short"])
        .arg(&pkg)
        .output()
        .unwrap();
    assert!(out.status.success(), "package check failed:\n{}", String::from_utf8_lossy(&out.stderr));
}

/// `command` with `selectors` before `path`; `check` also gets
/// `--error-format=short`. Selector errors exit 2 before any file is
/// opened, so stdout stays empty and stderr names the reason.
fn selector_output(command: &str, selectors: &[&str], path: &Path) -> std::process::Output {
    let mut cmd = Command::new(compiler());
    cmd.current_dir(fixtures::root()).arg(command);
    if command == "check" {
        cmd.arg("--error-format=short");
    }
    cmd.args(selectors).arg(path).output().unwrap()
}

fn assert_selector_rejected(command: &str, selectors: &[&str], path: &Path, reason: &str) {
    let out = selector_output(command, selectors, path);
    assert_eq!(
        out.status.code(),
        Some(2),
        "{command} {selectors:?} should exit 2:\n{}",
        String::from_utf8_lossy(&out.stderr)
    );
    assert!(
        out.stdout.is_empty(),
        "{command} printed a dump despite the bad selector:\n{}",
        String::from_utf8_lossy(&out.stdout)
    );
    assert!(
        String::from_utf8_lossy(&out.stderr).contains(reason),
        "{command} {selectors:?}: expected `{reason}` in:\n{}",
        String::from_utf8_lossy(&out.stderr)
    );
}

#[test]
fn selector_errors_are_rejected_before_any_file_is_opened() {
    let path = scratch("selector.and", "fn main() {}\n");
    for (selectors, reason) in [
        (
            &["--language-version=v0.3"][..],
            "`--language-version` needs `--language-version=v0.1` or `--language-version=v0.2`",
        ),
        (
            &["--language-version"][..],
            "`--language-version` needs `--language-version=v0.1` or `--language-version=v0.2`",
        ),
        (&["--language-version=v0.2", "--language-version=v0.2"][..], "duplicate `--language-version`"),
        (&["--language-version=v0.2", "--language-version=v0.1"][..], "duplicate `--language-version`"),
    ] {
        assert_selector_rejected("parse", selectors, &path, reason);
    }
    // The driver path (`check`) phrases the same errors differently.
    assert_selector_rejected(
        "check",
        &["--language-version=v0.3"],
        &path,
        "unknown language version `v0.3`: expected v0.1 or v0.2",
    );
    assert_selector_rejected(
        "check",
        &["--language-version"],
        &path,
        "`--language-version` needs a value as `--language-version=v0.1` or `--language-version=v0.2`",
    );
    assert_selector_rejected(
        "check",
        &["--language-version=v0.2", "--language-version=v0.1"],
        &path,
        "duplicate `--language-version`",
    );
    // Before opening: a duplicate selector on a file that does not
    // exist still reports the selector, not the missing file.
    let missing = path.with_file_name("does-not-exist.and");
    assert_selector_rejected(
        "parse",
        &["--language-version=v0.2", "--language-version=v0.2"],
        &missing,
        "duplicate `--language-version`",
    );
    // `fmt` validates selectors before writing: malformed and duplicate
    // selectors leave the file byte-identical.
    let fmt_path = scratch("fmt-selector.and", "fn main() {\n    var bits = 0b1100\n    bits>>=1\n}\n");
    let before = std::fs::read(&fmt_path).unwrap();
    for selectors in
        [&["--language-version=v0.3"][..], &["--language-version=v0.2", "--language-version=v0.1"][..]]
    {
        let out = selector_output("fmt", selectors, &fmt_path);
        assert_eq!(out.status.code(), Some(2), "fmt {selectors:?} should exit 2");
        assert_eq!(std::fs::read(&fmt_path).unwrap(), before, "fmt wrote despite bad selector {selectors:?}");
    }
}

/// A package named `name` with the given manifest and a trivial
/// `src/main.and`, under `CARGO_TARGET_TMPDIR/angle-syntax-v02/packages`.
fn package_with(name: &str, manifest: &str) -> PathBuf {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("angle-syntax-v02/packages").join(name);
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(dir.join("src")).unwrap();
    std::fs::write(dir.join("andlang.toml"), manifest).unwrap();
    std::fs::write(dir.join("src/main.and"), "fn main() { println(\"ok\") }\n").unwrap();
    dir
}

fn check_package(dir: &Path) -> std::process::Output {
    Command::new(compiler())
        .current_dir(fixtures::root())
        .args(["check", "--error-format=short"])
        .arg(dir)
        .output()
        .unwrap()
}

#[test]
fn manifest_language_version_is_validated_and_a_package_rejects_the_cli_selector() {
    let header = "[package]\nname = \"m\"\nversion = \"0.1.0\"\nedition = \"2027\"\n";
    // The bad value is reported at the `language-version` line (5:1).
    let dir = package_with("unknown-version", &format!("{header}language-version = \"v0.3\"\n"));
    let out = check_package(&dir);
    assert_eq!(out.status.code(), Some(1), "unknown manifest version should be rejected");
    assert!(
        String::from_utf8_lossy(&out.stderr)
            .contains("error[E0203]: 5:1: unknown language version `v0.3`: expected v0.1 or v0.2"),
        "expected the unknown-version reason at 5:1:\n{}",
        String::from_utf8_lossy(&out.stderr)
    );
    // A second `language-version` is reported at its own line (6:1).
    let dir = package_with(
        "duplicate-version",
        &format!("{header}language-version = \"v0.2\"\nlanguage-version = \"v0.1\"\n"),
    );
    let out = check_package(&dir);
    assert_eq!(out.status.code(), Some(1), "duplicate manifest version should be rejected");
    assert!(
        String::from_utf8_lossy(&out.stderr)
            .contains("error[E0203]: 6:1: duplicate package key `language-version`"),
        "expected the duplicate reason at 6:1:\n{}",
        String::from_utf8_lossy(&out.stderr)
    );
    let dir = package_with("unquoted-version", &format!("{header}language-version = v0.2\n"));
    let out = check_package(&dir);
    assert_eq!(out.status.code(), Some(1), "unquoted manifest version should be rejected");
    assert!(
        String::from_utf8_lossy(&out.stderr)
            .contains("error[E0203]: 5:1: package `language-version` must be a quoted string"),
        "expected the quoted-string reason at 5:1:\n{}",
        String::from_utf8_lossy(&out.stderr)
    );
    // A package's version comes from its manifest, so the CLI selector
    // is refused for a package directory, even when it matches.
    let dir = package_with("selector", &format!("{header}language-version = \"v0.2\"\n"));
    let out = selector_output("check", &["--language-version=v0.2"], &dir);
    assert_eq!(out.status.code(), Some(2), "CLI selector on a package should exit 2");
    assert!(
        String::from_utf8_lossy(&out.stderr)
            .contains("`--language-version` applies only to a standalone file, not a package"),
        "expected the standalone-only reason:\n{}",
        String::from_utf8_lossy(&out.stderr)
    );
    assert!(check_package(&dir).status.success(), "the same package checks without the selector");
}

#[test]
fn package_dependency_keeps_its_own_language_version() {
    let root_dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("angle-syntax-v02/mixed-dep");
    let _ = std::fs::remove_dir_all(&root_dir);
    std::fs::create_dir_all(root_dir.join("app/src")).unwrap();
    std::fs::create_dir_all(root_dir.join("dep/src")).unwrap();
    let app = root_dir.join("app");
    let dep = root_dir.join("dep");
    std::fs::write(
        app.join("andlang.toml"),
        r#"[package]
name = "angles"
version = "0.1.0"
edition = "2027"
language-version = "v0.2"

[dependencies]
dep = { path = "../dep" }
"#,
    )
    .unwrap();
    // The dependency has no `language-version`, so it is v0.1.
    std::fs::write(
        dep.join("andlang.toml"),
        r#"[package]
name = "dep"
version = "0.1.0"
edition = "2027"
"#,
    )
    .unwrap();
    std::fs::write(
        dep.join("src/lib.and"),
        r#"pub fn value() -> i32 { 42 }
pub fn make() -> List<i32> { var xs: List<i32> = List.new(); xs.push(1); xs }
"#,
    )
    .unwrap();
    std::fs::write(
        app.join("src/main.and"),
        r#"import dep
fn main() {
    const xs = dep.make()
    println("{xs.len()}")
}
"#,
    )
    .unwrap();
    // The app's v0.2 does not leak into the dependency: its angle
    // code is rejected under v0.1, at the first `<` (line 2, column 22).
    let out = check_package(&app);
    assert_eq!(out.status.code(), Some(1), "dependency angle code should be rejected under its own v0.1");
    assert!(
        String::from_utf8_lossy(&out.stderr).contains("src/lib.and:2:22: error[E0203]"),
        "expected E0203 at the dependency's first `<`:\n{}",
        String::from_utf8_lossy(&out.stderr)
    );
    // Give the dependency its own v0.2 and both packages parse; the
    // program runs and reports the one element `make` pushed.
    std::fs::write(
        dep.join("andlang.toml"),
        r#"[package]
name = "dep"
version = "0.1.0"
edition = "2027"
language-version = "v0.2"
"#,
    )
    .unwrap();
    assert!(check_package(&app).status.success(), "both v0.2 packages should check");
    let out = Command::new(compiler()).current_dir(fixtures::root()).arg("run").arg(&app).output().unwrap();
    assert!(
        out.status.success(),
        "mixed-version package run failed:\n{}",
        String::from_utf8_lossy(&out.stderr)
    );
    assert_eq!(String::from_utf8_lossy(&out.stdout), "1\n");
}
