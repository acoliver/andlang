//! The v0.09 `andlang_lexer` criterion: the Andlang lexer written in Andlang
//! (tests/maturity/andlang_lexer) produces the same token dump as stage0's
//! lexer on every UTF-8 source file in tests/ and std/.

mod fixtures;

use fixtures::compiler::{command_for, selected};
use std::path::{Path, PathBuf};
use std::process::Command;

fn repo_root() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).parent().unwrap().to_path_buf()
}

fn sources(dir: &Path, out: &mut Vec<PathBuf>) {
    let mut entries: Vec<_> = std::fs::read_dir(dir).unwrap().map(|e| e.unwrap().path()).collect();
    entries.sort();
    for p in entries {
        if p.is_dir() {
            sources(&p, out);
        } else if p.extension().is_some_and(|e| e == "and") {
            out.push(p);
        }
    }
}

/// The file's text as the driver lexes it (without a byte order mark), or
/// None if it is not UTF-8 (the driver rejects it before lexing).
fn text(path: &Path) -> Option<String> {
    let text = String::from_utf8(std::fs::read(path).unwrap()).ok()?;
    Some(text.strip_prefix('\u{feff}').map(str::to_string).unwrap_or(text))
}

#[test]
fn andlang_lexer_matches_stage0_on_all_sources() {
    let root = repo_root();
    let dir = std::env::temp_dir().join(format!("andlang-lexer-{}", std::process::id()));
    std::fs::create_dir_all(&dir).unwrap();
    let exe = dir.join("andlang_lexer");
    let sel = selected();
    let status = command_for(&sel)
        .args(["build", "--release", "tests/maturity/andlang_lexer", "-o"])
        .arg(&exe)
        .status()
        .unwrap();
    assert!(status.success(), "building andlang_lexer failed");

    let mut files = Vec::new();
    sources(&root.join("tests"), &mut files);
    sources(&root.join("std"), &mut files);
    let files: Vec<(String, String)> = files
        .iter()
        .filter_map(|p| {
            let rel = p.strip_prefix(&root).unwrap().to_string_lossy().into_owned();
            text(p).map(|t| (rel, t))
        })
        .collect();
    assert!(files.len() > 1000, "only {} source files found", files.len());

    let output =
        Command::new(&exe).args(files.iter().map(|(rel, _)| rel)).current_dir(&root).output().unwrap();
    std::fs::remove_dir_all(&dir).ok();
    assert!(output.status.success(), "andlang_lexer failed: {}", String::from_utf8_lossy(&output.stderr));
    let got = String::from_utf8(output.stdout).unwrap();

    let mut want = String::new();
    for (rel, text) in &files {
        let (tokens, diags) = stage0::lexer::lex(text);
        want.push_str(&format!("== {rel}\n"));
        want.push_str(&stage0::lexer::dump(&tokens, &diags));
    }
    if got != want {
        let (g, w): (Vec<&str>, Vec<&str>) = (got.lines().collect(), want.lines().collect());
        let at = g.iter().zip(&w).position(|(a, b)| a != b).unwrap_or(g.len().min(w.len()));
        let file = w[..at.min(w.len())].iter().rev().find(|l| l.starts_with("== ")).unwrap_or(&"?");
        panic!(
            "the dumps differ in {file} at line {at}:\n  stage0:        {}\n  andlang_lexer: {}",
            w.get(at).unwrap_or(&"<end>"),
            g.get(at).unwrap_or(&"<end>")
        );
    }
}
