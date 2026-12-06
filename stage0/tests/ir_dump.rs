//! `andlang ir`: the typed IR as the checker produces it, the reference the
//! self-hosted checker is compared with (docs/roadmap/v0.1-mvp.md).

mod fixtures;

use stage0::cfg::Config;
use stage0::driver::{self, CompileMode, Timings};
use stage0::ir::Depth;
use stage0::source::SourceFile;
use std::path::{Path, PathBuf};

fn ir(path: &str, text: &str) -> driver::Compiled {
    let file = SourceFile::new(path, text.to_string());
    driver::compile_with_mode(
        &file,
        CompileMode::Ir(Depth::Bodies),
        Config::host(true),
        &mut Timings::new(false),
    )
}

/// The functions of the dump declared in the entry module (`u0`).
fn user_functions(dump: &str) -> String {
    let mut out = String::new();
    let mut keep = false;
    for line in dump.lines() {
        if let Some(rest) = line.strip_prefix("  fn ") {
            keep = rest.split(' ').nth(3).is_some_and(|m| m.starts_with("u0:"));
        } else if !line.starts_with("    ") {
            keep = false;
        }
        if keep {
            out.push_str(line);
            out.push('\n');
        }
    }
    out
}

#[test]
fn functions_types_and_spans() {
    let src = "struct P { x: i32, y: i32 }\nfn sum(p: P) -> i32 { p.x + p.y }\n\
               fn main() {\n    var p = P { x: 1, y: 2 }\n    p.x += 3\n    println(\"{sum(p):>4}\")\n}\n";
    let compiled = ir("t.and", src);
    assert!(!compiled.diags.has_errors());
    let expected = "  fn 0 sum normal u0:t src=0 params=[0] ret=i32 loops=0 export=- inline=-
    local 0 p P param borrow @35:36
    block : i32
      tail
        binary + : i32 @50:59
          field 0 : i32 @50:53
            local 0 : P @50:51
          field 1 : i32 @56:59
            local 0 : P @56:57
  fn 1 main normal u0:t src=0 params=[] ret=() loops=0 export=- inline=-
    local 0 p P var @82:83
    block : ()
      let 0
        struct 0 : P @86:102
          field 0
            int 1 : i32 @93:94
          field 1
            int 2 : i32 @99:100
      compound + @107:115
        place local 0
          field 0
        int 3 : i32 @114:115
      tail
        print Println : () @120:142
          spec \" >4\"
            call 0 : i32 @130:136
              arg borrow
                local 0 : P @134:135
";
    assert_eq!(user_functions(compiled.output.as_deref().unwrap()), expected);
}

#[test]
fn flow_marks_moves_and_temporaries() {
    // `andlang flow` runs move checking (not the borrow check) and dumps
    // the IR it annotates: the second read of `s` moves it, and the
    // borrowed `String` temporary is destroyed at the end of its statement.
    let src = "fn eat(take s: String) {}\nfn len(s: String) -> usize { s.len() }\nfn main() {\n    const s = \"a\".to_string()\n    const n = len(\"b\".to_string())\n    eat(s)\n    println(\"{n}\")\n}\n";
    let file = SourceFile::new("t.and", src.to_string());
    let compiled =
        driver::compile_with_mode(&file, CompileMode::Flow, Config::host(true), &mut Timings::new(false));
    assert!(!compiled.diags.has_errors(), "{:?}", compiled.diags.items);
    let flow = user_functions(&compiled.output.unwrap());
    let checked = user_functions(&ir("t.and", src).output.unwrap());
    assert!(flow.contains("move : String") && !checked.contains("move : String"), "{flow}");
    assert!(flow.contains("temp : String") && !checked.contains("temp : String"), "{flow}");
    // A use after a move is reported, and there is no dump.
    let src = "fn eat(take s: String) {}\nfn main() {\n    const s = \"a\".to_string()\n    eat(s)\n    eat(s)\n}\n";
    let file = SourceFile::new("t.and", src.to_string());
    let compiled =
        driver::compile_with_mode(&file, CompileMode::Flow, Config::host(true), &mut Timings::new(false));
    assert!(compiled.diags.has_errors() && compiled.output.is_none());
}

#[test]
fn ownership_analysis_does_not_run() {
    // A use after a move is reported by ownership analysis, after the
    // checker: the IR is still produced.
    let src = "fn eat(take s: String) {}\nfn main() {\n    const s = \"a\".to_string()\n    eat(s)\n    eat(s)\n}\n";
    let compiled = ir("t.and", src);
    assert!(!compiled.diags.has_errors(), "{:?}", compiled.diags.items);
    assert!(compiled.output.unwrap().contains("  fn "));
    // A type error stops before the IR.
    let compiled = ir("t.and", "fn main() { const x: i32 = true }\n");
    assert!(compiled.diags.has_errors() && compiled.output.is_none());
}

fn fixtures(dir: &Path, out: &mut Vec<PathBuf>) {
    let mut entries: Vec<_> = std::fs::read_dir(dir).unwrap().map(|e| e.unwrap().path()).collect();
    entries.sort();
    for p in entries {
        if p.join("andlang.toml").is_file() {
            continue;
        } else if p.is_dir() {
            fixtures(&p, out);
        } else if p.extension().is_some_and(|e| e == "and")
            && fixtures::headers(&p).is_ok_and(|h| fixtures::applies(&h))
        {
            out.push(p);
        }
    }
}

/// A dump line without the attributes that body checking fills in: the
/// loop count of a function, and the drop function of an instance (made
/// for the instances that bodies use).
fn declared_part(line: &str) -> String {
    let instance = line.contains(" instance");
    line.split(' ')
        .filter(|w| !w.starts_with("loops=") && !(instance && w.starts_with("drop=")))
        .collect::<Vec<_>>()
        .join(" ")
}

/// The struct, enum and static tables of a dump, and each function's header
/// with the locals of its parameters.
fn sections(dump: &str) -> [Vec<String>; 4] {
    let mut out: [Vec<String>; 4] = Default::default();
    let (mut table, mut params) = (None, Vec::new());
    for line in dump.lines() {
        let top = line.strip_prefix("  ").filter(|r| !r.starts_with(' '));
        if let Some(rest) = top {
            table = ["struct ", "enum ", "static ", "fn "].iter().position(|k| rest.starts_with(k));
            let ids = rest.split(" params=[").nth(1).and_then(|r| r.split(']').next()).unwrap_or("");
            params = ids.split_whitespace().map(|id| format!("    local {id} ")).collect();
        }
        let Some(t) = table else { continue };
        let in_fn_body = t == 3 && top.is_none() && !params.iter().any(|p| line.starts_with(p.as_str()));
        if !in_fn_body {
            out[t].push(declared_part(line));
        }
    }
    out
}

fn compile(path: &Path, mode: CompileMode) -> Option<String> {
    let file = driver::load(&path.to_string_lossy()).ok().unwrap();
    let mut config = Config::host(true);
    config.test = file.text.lines().map_while(|l| l.strip_prefix("// ")).any(|l| l == "command: test");
    driver::compile_with_mode(&file, mode, config, &mut Timings::new(false)).output
}

/// Dumps a fixture fully and declarations only, and compares the two.
fn check_fixture(path: &Path) {
    let full =
        compile(path, CompileMode::Ir(Depth::Bodies)).unwrap_or_else(|| panic!("{}: no IR", path.display()));
    let decls = compile(path, CompileMode::Ir(Depth::Declarations)).expect("declarations check");
    for (f, d) in sections(&full).iter().zip(&sections(&decls)) {
        assert!(f.starts_with(d), "{}: the declarations are not a prefix", path.display());
    }
}

/// Every expression kind the checker produces can be dumped, and the
/// declarations dump (`andlang decls`) is the start of the full one: body
/// checking only appends instances, so the self-hosted checker can be
/// compared declarations first.
#[test]
fn every_program_fixture_dumps() {
    let root = Path::new(env!("CARGO_MANIFEST_DIR")).parent().unwrap();
    let mut files = Vec::new();
    fixtures(&root.join("tests/run"), &mut files);
    assert!(files.len() > 300, "only {} fixtures", files.len());
    let workers = std::thread::available_parallelism().map_or(1, |n| n.get());
    let chunks: Vec<&[PathBuf]> = files.chunks(files.len().div_ceil(workers)).collect();
    std::thread::scope(|s| {
        for chunk in chunks {
            s.spawn(move || chunk.iter().for_each(|path| check_fixture(path)));
        }
    });
}
