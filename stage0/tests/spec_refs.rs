//! Every spec label that a compiler source comment cites (`[own.move]`),
//! and every label in a test's `// spec:` header, is defined in
//! docs/spec/full, so that references to the rules stay valid when the
//! specification is reorganized. Conformance checks the headers too, but
//! only after compiling every test; this runs before each push.

mod common;

use std::fs;
use std::path::{Path, PathBuf};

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

/// The labels cited in the comment part of `line`: bracketed names of
/// lowercase words joined by dots.
fn cited(line: &str) -> Vec<&str> {
    let Some(at) = line.find("//") else { return Vec::new() };
    line[at..]
        .split('[')
        .skip(1)
        .filter_map(|part| part.split(']').next())
        .filter(|l| {
            l.contains('.')
                && !l.starts_with('.')
                && !l.ends_with('.')
                && !l.contains("..")
                && l.chars().all(|c| c.is_ascii_lowercase() || c == '.' || c == '_')
        })
        .collect()
}

#[test]
fn source_comments_cite_defined_labels() {
    let stage0 = Path::new(env!("CARGO_MANIFEST_DIR"));
    let labels = common::spec_labels(stage0.parent().unwrap());
    let mut rs = Vec::new();
    files(&stage0.join("src"), "rs", &mut rs);
    let mut bad = Vec::new();
    for f in &rs {
        let text = fs::read_to_string(f).unwrap();
        for (n, line) in text.lines().enumerate() {
            for l in cited(line) {
                if !labels.contains(l) {
                    let rel = f.strip_prefix(stage0).unwrap().display();
                    bad.push(format!("{}:{}: `[{}]` is not a label in docs/spec/full", rel, n + 1, l));
                }
            }
        }
    }
    assert!(bad.is_empty(), "{}", bad.join("\n"));
}

/// The labels of the `// spec: a, b` line in the comment block that
/// starts a test file.
fn header_labels(text: &str) -> Vec<String> {
    text.trim_start_matches('\u{feff}')
        .lines()
        .map_while(|l| l.strip_prefix("// "))
        .find_map(|l| l.strip_prefix("spec:"))
        .map(|v| v.split(',').map(|s| s.trim().to_string()).collect())
        .unwrap_or_default()
}

#[test]
fn test_headers_cite_defined_labels() {
    let root = Path::new(env!("CARGO_MANIFEST_DIR")).parent().unwrap();
    let labels = common::spec_labels(root);
    let mut tests = Vec::new();
    files(&root.join("tests"), "and", &mut tests);
    assert!(tests.len() > 10, "no tests found under {}", root.display());
    let mut bad = Vec::new();
    for t in &tests {
        let text = fs::read_to_string(t).unwrap();
        for l in header_labels(&text) {
            if !labels.contains(&l) {
                let rel = t.strip_prefix(root).unwrap().display();
                bad.push(format!("{}: `{}` is not a label in docs/spec/full", rel, l));
            }
        }
    }
    assert!(bad.is_empty(), "{}", bad.join("\n"));
}
