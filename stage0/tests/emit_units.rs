//! `emit-c --units` ([#29]): the self-hosted compiler writes the C that
//! `build` compiles, as units with their common header and `@link`
//! libraries, so that another build driver can compile and cache the
//! units itself. Tested by compiling and linking what it writes.
//!
//! [#29]: https://github.com/acoliver/andlang/issues/29

mod fixtures;

use std::path::{Path, PathBuf};
use std::process::Command;
use std::sync::OnceLock;

/// The self-hosted compiler, built once by stage0 with `--release`.
fn compiler() -> &'static Path {
    static EXE: OnceLock<PathBuf> = OnceLock::new();
    EXE.get_or_init(|| fixtures::build_stage1("andlang-units-stage1"))
}

/// `emit-c --units -o DIR` writes the C a build compiles, for another
/// build driver: `common.h`, the units listed in `units`, and the `@link`
/// libraries in `libraries`. Built as one unit, the program's one unit is
/// exactly what `emit-c` prints. Split into units, compiling every unit
/// and linking them with the listed libraries gives a program with the
/// fixture's output.
#[test]
fn emit_c_units_compile_and_link_to_the_program() {
    let root = fixtures::root();
    let fixture = root.join("tests/run/unsafe/link_libm.and");
    let tmp = Path::new(env!("CARGO_TARGET_TMPDIR")).join("emit-c-units");
    let _ = std::fs::remove_dir_all(&tmp);
    let read = |p: PathBuf| std::fs::read_to_string(&p).unwrap_or_else(|e| panic!("{}: {e}", p.display()));
    let emit = |split: &str, dir: &Path| {
        let out = Command::new(compiler())
            .args(["emit-c", "--units", "--error-format=short"])
            .arg(&fixture)
            .arg("-o")
            .arg(dir)
            .env("ANDLANG_SPLIT_FUNCTIONS", split)
            .current_dir(&root)
            .output()
            .unwrap();
        assert!(out.status.success(), "{}", String::from_utf8_lossy(&out.stderr));
    };

    let one = tmp.join("one");
    emit("100000", &one);
    let printed = Command::new(compiler())
        .args(["emit-c", "--error-format=short"])
        .arg(&fixture)
        .current_dir(&root)
        .output()
        .unwrap();
    assert!(printed.status.success());
    assert_eq!(read(one.join("units")), "unit-0000.c\n");
    assert_eq!(read(one.join("common.h")), "");
    assert!(read(one.join("unit-0000.c")).as_bytes() == printed.stdout, "the one unit differs from `emit-c`");
    assert_eq!(read(one.join("libraries")), "m\n");

    let split = tmp.join("split");
    emit("0", &split);
    assert_eq!(read(split.join("libraries")), "m\n");
    let units: Vec<String> = read(split.join("units")).lines().map(str::to_string).collect();
    assert!(units.len() > 1, "not split: {units:?}");
    let mut objects = Vec::new();
    for u in &units {
        let obj = format!("{u}.o");
        let mut cc = stage0::driver::cc_command();
        let out = Command::new(cc.remove(0))
            .args(cc)
            .args([
                "-std=c11",
                "-fno-strict-aliasing",
                "-fwrapv",
                "-ffp-contract=off",
                "-w",
                "-c",
                u.as_str(),
                "-o",
                obj.as_str(),
            ])
            .current_dir(&split)
            .output()
            .unwrap();
        assert!(out.status.success(), "{u}: {}", String::from_utf8_lossy(&out.stderr));
        objects.push(obj);
    }
    let libraries: Vec<String> = read(split.join("libraries")).lines().map(|l| format!("-l{l}")).collect();
    let mut cc = stage0::driver::cc_command();
    let out = Command::new(cc.remove(0))
        .args(cc)
        .args(&objects)
        .args(["-o", "program"])
        .args(&libraries)
        .current_dir(&split)
        .output()
        .unwrap();
    assert!(out.status.success(), "link: {}", String::from_utf8_lossy(&out.stderr));
    let run = Command::new(split.join("program")).output().unwrap();
    assert!(run.status.success());
    assert_eq!(String::from_utf8_lossy(&run.stdout), "3.0000 5 1.5\n");
}
