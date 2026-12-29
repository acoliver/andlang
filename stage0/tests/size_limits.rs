//! Size gate for the compiler and its library (stage0/ARCHITECTURE.md).
//!
//! Function-level limits for the Rust code are clippy's (`too_many_lines`,
//! `cognitive_complexity`, `excessive_nesting`; thresholds in clippy.toml).
//! This test adds what clippy cannot see:
//!
//! - every source file stays under `FILE_LIMIT` lines, except the files in
//!   `OVERSIZED`, which may only shrink;
//! - no code is exempted from the clippy limits with `#[allow(...)]`;
//! - functions in the Andlang standard library and in the self-hosted
//!   compiler (`compiler/`) stay under `AND_FN_LIMIT` lines (there is no
//!   Andlang linter yet).
//!
//! The `OVERSIZED` ratchet fails when a file drops below its recorded
//! size, so that the improvement is locked in by lowering it.

use std::fs;
use std::path::{Path, PathBuf};

const FILE_LIMIT: usize = 1000;
const AND_FN_LIMIT: usize = 60;

/// Files over `FILE_LIMIT`, with the most lines each may have. Lower the
/// number when a file shrinks; remove the entry once it is under the limit.
const OVERSIZED: &[(&str, usize)] = &[];

const SIZE_LINTS: &[&str] = &["too_many_lines", "cognitive_complexity", "excessive_nesting"];

fn root() -> PathBuf {
    PathBuf::from(env!("CARGO_MANIFEST_DIR"))
}

fn files(dir: &Path, ext: &str, out: &mut Vec<PathBuf>) {
    for entry in fs::read_dir(dir).unwrap() {
        let path = entry.unwrap().path();
        if path.is_dir() {
            files(&path, ext, out);
        } else if path.extension().is_some_and(|e| e == ext) {
            out.push(path);
        }
    }
}

/// The path relative to stage0/, or `../` and the path relative to the
/// repository for the self-hosted compiler and the root standard library.
fn rel(path: &Path) -> String {
    let rel = match path.strip_prefix(root()) {
        Ok(p) => p.to_path_buf(),
        Err(_) => Path::new("..").join(path.strip_prefix(root().parent().unwrap()).unwrap()),
    };
    rel.to_string_lossy().replace('\\', "/")
}

fn sources() -> Vec<PathBuf> {
    let mut out = Vec::new();
    files(&root().join("src"), "rs", &mut out);
    files(&root().join("tests"), "rs", &mut out);
    files(&root().parent().unwrap().join("std"), "and", &mut out);
    files(&root().parent().unwrap().join("compiler"), "and", &mut out);
    out.sort();
    out
}

#[test]
fn file_sizes() {
    let mut errors = Vec::new();
    let all: Vec<String> = sources().iter().map(|p| rel(p)).collect();
    for (f, _) in OVERSIZED {
        if !all.iter().any(|n| n == f) {
            errors.push(format!("{f} no longer exists; remove it from OVERSIZED"));
        }
    }
    for path in sources() {
        let name = rel(&path);
        let lines = fs::read_to_string(&path).unwrap().lines().count();
        match OVERSIZED.iter().find(|(f, _)| *f == name) {
            Some(&(_, cap)) if lines > cap => {
                errors.push(format!("{name}: {lines} lines, more than its recorded {cap}; split it"))
            }
            Some(&(_, cap)) if lines <= FILE_LIMIT => errors
                .push(format!("{name}: {lines} lines is under the limit; remove it from OVERSIZED ({cap})")),
            Some(&(_, cap)) if lines < cap => {
                errors.push(format!("{name}: {lines} lines; lower its OVERSIZED entry from {cap} to {lines}"))
            }
            Some(_) => {}
            None if lines > FILE_LIMIT => {
                errors.push(format!("{name}: {lines} lines, over the {FILE_LIMIT}-line limit; split it"))
            }
            None => {}
        }
    }
    assert!(errors.is_empty(), "\n{}", errors.join("\n"));
}

#[test]
fn no_size_exemptions() {
    let mut found = Vec::new();
    for path in sources().iter().filter(|p| p.extension().is_some_and(|e| e == "rs")) {
        for (i, line) in fs::read_to_string(path).unwrap().lines().enumerate() {
            let t = line.trim_start();
            if t.starts_with("#[allow(") && SIZE_LINTS.iter().any(|l| t.contains(&format!("clippy::{l}"))) {
                found.push(format!("{}:{}", rel(path), i + 1));
            }
        }
    }
    assert!(
        found.is_empty(),
        "the clippy size limits may not be exempted; split the code instead:\n{}",
        found.join("\n")
    );
}

/// The change in brace depth over a line, and whether it opens a brace.
/// Braces in string and character literals and in comments do not count.
fn braces(line: &str) -> (i32, bool) {
    let (mut delta, mut opens) = (0, false);
    let mut chars = line.chars().peekable();
    while let Some(c) = chars.next() {
        match c {
            '/' if chars.peek() == Some(&'/') => break,
            '"' | '\'' => {
                while let Some(d) = chars.next() {
                    if d == '\\' {
                        chars.next();
                    } else if d == c {
                        break;
                    }
                }
            }
            '{' => {
                delta += 1;
                opens = true;
            }
            '}' => delta -= 1,
            _ => {}
        }
    }
    (delta, opens)
}

/// Line counts of the `fn` items of Andlang source, by brace depth.
fn and_functions(text: &str) -> Vec<(usize, String, usize)> {
    let lines: Vec<&str> = text.lines().collect();
    let mut out = Vec::new();
    let mut i = 0;
    while i < lines.len() {
        let t = lines[i].trim_start();
        let t = t.strip_prefix("pub ").or_else(|| t.strip_prefix("pkg ")).unwrap_or(t);
        let t = t.strip_prefix("unsafe ").unwrap_or(t);
        if let Some(rest) = t.strip_prefix("fn ") {
            let name: String = rest.chars().take_while(|c| c.is_alphanumeric() || *c == '_').collect();
            let (start, mut depth, mut opened) = (i, 0i32, false);
            while i < lines.len() {
                let (delta, opens) = braces(lines[i]);
                depth += delta;
                opened |= opens;
                let continues = lines[i].trim_end().ends_with(['(', ',']);
                // A trait method without a body ends with its signature.
                if (opened && depth <= 0) || (!opened && !continues) {
                    break;
                }
                i += 1;
            }
            out.push((start + 1, name, i.min(lines.len() - 1) - start + 1));
        }
        i += 1;
    }
    out
}

#[test]
fn library_function_sizes() {
    let mut errors = Vec::new();
    for path in sources().iter().filter(|p| p.extension().is_some_and(|e| e == "and")) {
        for (line, name, len) in and_functions(&fs::read_to_string(path).unwrap()) {
            if len > AND_FN_LIMIT {
                errors.push(format!("{}:{line}: `{name}` has {len} lines, over {AND_FN_LIMIT}", rel(path)));
            }
        }
    }
    assert!(errors.is_empty(), "\n{}", errors.join("\n"));
}
