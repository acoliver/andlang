//! Check-site identities must survive source movement, even when one
//! method executes checks written at another declaration.

use super::{compiler, fixtures};
use std::collections::BTreeSet;
use std::path::Path;
use std::process::Command;

fn sites(path: &Path) -> BTreeSet<String> {
    let out = Command::new(compiler())
        .current_dir(fixtures::root())
        .args(["core", "--error-format=short"])
        .arg(path)
        .output()
        .unwrap();
    assert!(out.status.success(), "{}", fixtures::show(&out.stderr));
    let text = String::from_utf8(out.stdout).unwrap();
    let mut sites = BTreeSet::new();
    for row in text.lines().filter_map(|l| l.strip_prefix("  site ")) {
        let (_, name) = row.split_once(' ').unwrap();
        assert!(sites.insert(name.trim_matches('"').to_owned()), "duplicate site: {row}");
    }
    assert!(!sites.is_empty());
    sites
}

#[test]
fn inherited_sites_are_relative_to_the_trait() {
    let p = Path::new(env!("CARGO_TARGET_TMPDIR")).join("inherit.and");
    let text = "trait Area {\n    fn area(self) -> i64\n        ensures result / 2 >= 1\n}\nstruct Tile { n: i64 }\nimpl Area for Tile {\n    fn area(self) -> i64 { self.n + 1 }\n}\nfn main() { println(\"{Area.area(Tile { n: 9 })}\") }\n";
    std::fs::write(&p, text).unwrap();
    let original = sites(&p);
    let owner = "u0:inherit:Tile.area (impl Area)";
    assert!(original.contains(&format!("{owner} sem.desugar.ops +1:17/10 of u0:inherit:Area.area")));
    assert!(original.contains(&format!("{owner} sem.desugar.ops +0:28/10")));
    std::fs::write(&p, format!("\n\n{}", text.replace("impl Area", "// padding\n\nimpl Area"))).unwrap();
    assert_eq!(sites(&p), original);
}

#[test]
fn invariant_sites_use_the_type_file_not_the_impl_file() {
    let base = fixtures::root().join("tests/run/contract/invariant_in_module");
    let p = Path::new(env!("CARGO_TARGET_TMPDIR")).join("interp-invariant-site-names");
    std::fs::create_dir_all(p.join("src")).unwrap();
    for name in ["andlang.toml", "src/main.and", "src/tank.and"] {
        std::fs::copy(base.join(name), p.join(name)).unwrap();
    }
    let original = sites(&p);
    for n in 0..2 {
        let key = format!("u0:main:u0:tank:Tank.refill sem.desugar.panic +1:5/20 of u0:tank:Tank #{n}");
        assert!(original.contains(&key), "{key}");
    }
    for (name, pad) in [("src/main.and", "\n\n\n"), ("src/tank.and", "// move the type\n")] {
        let path = p.join(name);
        std::fs::write(&path, format!("{pad}{}", std::fs::read_to_string(&path).unwrap())).unwrap();
        assert_eq!(sites(&p), original, "after moving {name}");
    }
}

#[test]
fn sites_count_character_columns_and_distinguish_overlapping_spans() {
    let p = Path::new(env!("CARGO_TARGET_TMPDIR")).join("positions.and");
    std::fs::write(
        &p,
        "fn calc(x: i64) -> i64 {\n    const _ = \"π\"; x + x + x\n}\nfn main() { println(\"{calc(3)}\") }\n",
    )
    .unwrap();
    let names = sites(&p);
    assert!(names.contains("u0:positions:calc sem.desugar.ops +1:20/5"));
    assert!(names.contains("u0:positions:calc sem.desugar.ops +1:20/9"));
}
