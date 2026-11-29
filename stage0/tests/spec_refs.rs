//! Every spec label that a compiler source comment cites (`[own.move]`)
//! is defined in docs/spec/full, so that references from the code to the
//! rules it implements stay valid when the specification is reorganized.

mod common;

use std::fs;
use std::path::{Path, PathBuf};

fn rust_files(dir: &Path, out: &mut Vec<PathBuf>) {
    for entry in fs::read_dir(dir).unwrap() {
        let path = entry.unwrap().path();
        if path.is_dir() {
            rust_files(&path, out);
        } else if path.extension().is_some_and(|e| e == "rs") {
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
    let mut files = Vec::new();
    rust_files(&stage0.join("src"), &mut files);
    let mut bad = Vec::new();
    for f in &files {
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
