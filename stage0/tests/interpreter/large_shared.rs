//! Large shared parameters must avoid copies without changing call results.

use super::{compiler, fixtures};
use std::path::Path;
use std::process::Command;

const PROGRAM: &str = r#"copy struct Large { words: [i64; 16] }
copy struct Small { words: [i64; 15] }

@repr(C)
pub copy struct Quad { a: i64, b: i64, c: i64, d: i64 }

@repr(C)
pub copy struct Foreign { a: Quad, b: Quad, c: Quad, d: Quad }

@export("and_test_shared_ffi")
pub extern "C" fn ffi(x: Foreign) -> i64 { x.d.d }

impl Display for Large {
    fn fmt(self, mut f: Formatter) -> Result[(), FmtError] {
        f.write_str("large {self.words[15]}")
    }
}

fn read_large(x: Large) -> i64 {
    const get = (i: usize) => x.words[i]
    get(0) + get(15)
}
fn read_small(x: Small) -> i64 { x.words[0] }
fn take_large(take x: Large) -> i64 { x.words[1] }
fn edit(mut x: Large) { x.words[15] = 99 }
fn tail(x: Large) -> [i64] { x.words[15..] }

fn make() -> Large { Large { words: [7; 16] } }
fn apply(x: Large, f: fn(Large) -> i64) -> i64 { f(x) }

fn main() {
    var x = make()
    edit(mut x)
    const f = (y: Large) => tail(y)[0]
    println("{read_large(x)} {apply(x, read_large)} {apply(x, f)} {apply(make(), f)}")
    println("{x} {take_large(x)} {read_small(Small { words: [3; 15] })}")
}
"#;

#[test]
fn large_shared_params_match_in_both_emitters_and_interpreter() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("large-shared-params");
    std::fs::create_dir_all(&dir).unwrap();
    let file = dir.join("shared.and");
    std::fs::write(&file, PROGRAM).unwrap();
    let run = |exe: &Path, command: &str| {
        let out = Command::new(exe)
            .args([command, "--error-format=short"])
            .arg(&file)
            .env("ANDLANG_CACHE_DIR", dir.join("cache"))
            .current_dir(fixtures::root())
            .output()
            .unwrap();
        assert!(out.status.success(), "{exe:?} {command}: {}", fixtures::show(&out.stderr));
        assert!(out.stderr.is_empty(), "{exe:?} {command}: {}", fixtures::show(&out.stderr));
        String::from_utf8(out.stdout).unwrap()
    };
    let stage0 = Path::new(env!("CARGO_BIN_EXE_andlang"));
    for exe in [stage0, compiler()] {
        let c = run(exe, "emit-c");
        for signature in ["_read_large(", "_read_small(", "_take_large(", "_edit(", "_ffi("] {
            let line = c.lines().find(|l| l.contains(signature)).unwrap();
            let sep = match signature {
                "_read_large(" => "_T5Large const *l0_x",
                "_edit(" => "_T5Large *l0_x",
                _ => " l0_x",
            };
            assert!(line.contains(sep), "{exe:?} {line}");
        }
        assert_eq!(run(exe, "run"), "106 106 99 7\nlarge 99 7 3\n");
    }
    assert_eq!(run(compiler(), "interp"), "106 106 99 7\nlarge 99 7 3\n");
}
