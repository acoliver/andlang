//! The owner of a check site names the checked instance, not its core slot.

use super::{compiler, fixtures};
use std::collections::BTreeSet;
use std::path::Path;
use std::process::Command;

fn owners(path: &Path) -> BTreeSet<String> {
    let out = Command::new(compiler())
        .current_dir(fixtures::root())
        .args(["core", "--error-format=short"])
        .arg(path)
        .output()
        .unwrap();
    assert!(out.status.success(), "{}", fixtures::show(&out.stderr));
    let dump = String::from_utf8(out.stdout).unwrap();
    let rows: Vec<_> = dump.lines().filter_map(|l| l.strip_prefix("  owner ")).collect();
    let names: BTreeSet<_> = rows.iter().map(|r| r.split_once(' ').unwrap().1.to_owned()).collect();
    let functions = dump.lines().filter(|l| l.starts_with("  fn ")).count();
    assert!(functions > 0 && rows.len() == functions && names.len() == functions, "{dump}");
    names
}

#[test]
fn instance_owners_do_not_depend_on_discovery_order() {
    let root = Path::new(env!("CARGO_TARGET_TMPDIR")).join("andlang-site-owner-types");
    let src = root.join("src");
    std::fs::create_dir_all(&src).unwrap();
    std::fs::write(
        root.join("andlang.toml"),
        "[package]\nname = \"names\"\nversion = \"0.1.0\"\nedition = \"2027\"\n",
    )
    .unwrap();
    let decl = "pub struct Tag { pub n: i64 }\npub fn tags() -> [Tag; 1] { [Tag { n: 7 }] }\n";
    for module in ["left", "right"] {
        std::fs::write(src.join(format!("{module}.and")), decl).unwrap();
    }
    let main = |a, b| {
        format!("import self.left\nimport self.right\n\nfn count[T](xs: [T]) -> usize {{ xs.len() }}\nfn main() {{\n    const a = {a}.tags()\n    const b = {b}.tags()\n    println(\"{{count(a[..])}} {{count(b[..])}}\")\n}}\n")
    };
    std::fs::write(src.join("main.and"), main("left", "right")).unwrap();
    let first = owners(&root);
    for module in ["left", "right"] {
        assert!(first.contains(&format!("\"u0:main:count[u0:{module}:Tag]\"")), "{first:?}");
    }
    std::fs::write(src.join("main.and"), format!("// inserted\n\n{}", main("right", "left"))).unwrap();
    assert_eq!(owners(&root), first);
}

#[test]
fn closure_owners_are_relative_to_the_enclosing_declaration() {
    let name = "deferred_closures.and";
    let original = fixtures::root().join("tests/run/closure").join(name);
    let first = owners(&original);
    assert_eq!(first.iter().filter(|n| n.contains(".closure+")).count(), 4, "{first:?}");
    for ty in ["bool", "i64"] {
        for line in [2, 3] {
            let name = format!("\"u0:deferred_closures:visit[{ty}].closure+{line}:21/17\"");
            assert!(first.contains(&name), "missing {name}: {first:?}");
        }
    }
    let padded = Path::new(env!("CARGO_TARGET_TMPDIR")).join(name);
    std::fs::write(&padded, format!("// inserted\n\n{}", std::fs::read_to_string(original).unwrap()))
        .unwrap();
    assert_eq!(owners(&padded), first);
}

#[test]
fn trait_methods_and_hidden_invariants_have_distinct_owners() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("andlang-site-owner-methods");
    let src = dir.join("src");
    std::fs::create_dir_all(&src).unwrap();
    std::fs::write(
        dir.join("andlang.toml"),
        "[package]\nname = \"methods\"\nversion = \"0.1.0\"\nedition = \"2027\"\n",
    )
    .unwrap();
    std::fs::write(src.join("main.and"), super::CLAUSES_MAIN).unwrap();
    std::fs::write(src.join("other.and"), super::CLAUSES_OTHER).unwrap();
    let all = owners(&dir);
    for name in ["Tile.size (impl Area)", "Tile.size (impl Mass)", "Tile.invariant.0", "Tile.invariant.1"] {
        assert!(all.contains(&format!("\"u0:main:{name}\"")), "{all:?}");
    }
}
