//! [gram.check]: the stage0 parser is run over the tree-sitter corpus (all
//! valid Andlang). Stage0 does not support most constructs yet, so the
//! property checked is: it never crashes, and on valid code its first
//! diagnostic is either nothing or E0200 ("not yet supported"), never a
//! syntax or lexical error. The doc examples get the same check through
//! `tools/check_doc_examples.py --stage0`.

use stage0::{lexer, parser};
use std::path::Path;

fn corpus_cases() -> Vec<(String, String)> {
    let dir = Path::new(env!("CARGO_MANIFEST_DIR")).join("../grammar/tree-sitter-andlang/test/corpus");
    let mut cases = Vec::new();
    let mut files: Vec<_> =
        std::fs::read_dir(&dir).expect("corpus dir").flatten().map(|e| e.path()).collect();
    files.sort();
    for f in files {
        let text = std::fs::read_to_string(&f).unwrap();
        let lines: Vec<&str> = text.lines().collect();
        let mut i = 0;
        while i < lines.len() {
            if lines[i].starts_with("====") && i + 2 < lines.len() && lines[i + 2].starts_with("====") {
                let name = lines[i + 1].to_string();
                let start = i + 3;
                let mut end = start;
                while end < lines.len() && lines[end] != "---" {
                    end += 1;
                }
                cases.push((name, lines[start..end].join("\n")));
                i = end;
            } else {
                i += 1;
            }
        }
    }
    cases
}

#[test]
fn stage0_parser_agrees_with_corpus() {
    let cases = corpus_cases();
    assert!(cases.len() >= 20, "corpus not found or too small");
    let mut bad = Vec::new();
    let mut accepted = 0;
    for (name, code) in &cases {
        let (tokens, ldiags) = lexer::lex(code);
        let (_, pdiags) = parser::parse(tokens);
        let first = ldiags.items.first().or(pdiags.items.first());
        match first {
            None => accepted += 1,
            Some(d) if d.code == "E0200" => {}
            Some(d) => bad.push(format!("{}: {} {} at byte {}", name, d.code, d.message, d.span.start)),
        }
    }
    eprintln!("corpus: {} cases, {} fully accepted by stage0", cases.len(), accepted);
    assert!(bad.is_empty(), "stage0 rejects valid code:\n{}", bad.join("\n"));
}
