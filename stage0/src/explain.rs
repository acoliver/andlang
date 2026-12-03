//! `andlang explain CODE`: the long-form explanation of a diagnostic code,
//! taken from the specification so that it cannot drift from it. The code's
//! entry in docs/spec/errors.md names the rule it enforces; the explanation
//! is that entry followed by the rule's section of the full specification.

const ERRORS: &str = include_str!("../../docs/spec/errors.md");

/// The chapters of the full specification, in order.
const SPEC: &[&str] = &[
    include_str!("../../docs/spec/full/01-lexical.md"),
    include_str!("../../docs/spec/full/02-grammar.md"),
    include_str!("../../docs/spec/full/03-types.md"),
    include_str!("../../docs/spec/full/04-items.md"),
    include_str!("../../docs/spec/full/05-expressions.md"),
    include_str!("../../docs/spec/full/06-patterns.md"),
    include_str!("../../docs/spec/full/07-ownership.md"),
    include_str!("../../docs/spec/full/08-generics-traits.md"),
    include_str!("../../docs/spec/full/09-modules.md"),
    include_str!("../../docs/spec/full/10-errors.md"),
    include_str!("../../docs/spec/full/11-memory.md"),
    include_str!("../../docs/spec/full/12-unsafe-ffi.md"),
    include_str!("../../docs/spec/full/13-comptime.md"),
    include_str!("../../docs/spec/full/14-concurrency.md"),
    include_str!("../../docs/spec/full/15-attributes.md"),
    include_str!("../../docs/spec/full/16-stdlib.md"),
    include_str!("../../docs/spec/full/17-simd.md"),
    include_str!("../../docs/spec/full/18-gpu-hardware.md"),
    include_str!("../../docs/spec/full/19-contracts.md"),
    include_str!("../../docs/spec/full/20-semantics.md"),
];

/// One row of the code index.
pub struct Entry {
    pub code: &'static str,
    pub meaning: &'static str,
    /// The rule labels it cites, without brackets (none for `driver`).
    pub rules: Vec<&'static str>,
}

/// Every code in the index, in order.
pub fn entries() -> Vec<Entry> {
    ERRORS
        .lines()
        .filter_map(|line| {
            let cells: Vec<&str> = line.strip_prefix('|')?.split('|').map(str::trim).collect();
            let [code, meaning, rule, ..] = cells.as_slice() else { return None };
            let is_code = code.len() == 5
                && (code.starts_with('E') || code.starts_with('W'))
                && code[1..].bytes().all(|b| b.is_ascii_digit());
            is_code.then(|| Entry { code, meaning, rules: labels(rule) })
        })
        .collect()
}

/// The `[label]`s in `text`.
fn labels(text: &'static str) -> Vec<&'static str> {
    text.split('[').skip(1).filter_map(|s| s.split_once(']').map(|(l, _)| l)).collect()
}

/// The section of the specification whose heading carries `[label]`: the
/// heading and the text up to the next heading of the same or a higher
/// level. A chapter-wide label such as `[attr]` has no heading of its own;
/// it names the introduction of the chapter whose labels it prefixes.
pub fn section(label: &str) -> Option<String> {
    heading_section(label).or_else(|| chapter_intro(label))
}

fn chapter_intro(label: &str) -> Option<String> {
    let prefix = format!("[{label}.");
    let chapter = SPEC.iter().find(|c| c.lines().any(|l| l.starts_with('#') && l.contains(&prefix)))?;
    let lines: Vec<&str> = chapter.lines().collect();
    let end = lines.iter().skip(1).position(|l| l.starts_with("##")).map_or(lines.len(), |i| i + 1);
    Some(lines[..end].join("\n").trim_end().to_string())
}

fn heading_section(label: &str) -> Option<String> {
    let tag = format!("[{label}]");
    for chapter in SPEC {
        let lines: Vec<&str> = chapter.lines().collect();
        let Some(start) = lines.iter().position(|l| l.starts_with('#') && l.contains(&tag)) else {
            continue;
        };
        let level = heading_level(lines[start]);
        let end = lines[start + 1..]
            .iter()
            .position(|l| l.starts_with('#') && heading_level(l) <= level)
            .map_or(lines.len(), |i| start + 1 + i);
        return Some(lines[start..end].join("\n").trim_end().to_string());
    }
    None
}

fn heading_level(line: &str) -> usize {
    line.bytes().take_while(|&b| b == b'#').count()
}

/// The explanation of `code` (in any letter case), or None if it is not a
/// diagnostic code.
pub fn explain(code: &str) -> Option<String> {
    let code = code.to_ascii_uppercase();
    let entry = entries().into_iter().find(|e| e.code == code)?;
    let mut out = format!("{}: {}\n", entry.code, entry.meaning.replace('`', ""));
    if entry.rules.is_empty() {
        out.push_str("\nThis is reported by the compiler driver, not by a language rule.\n");
    }
    for rule in &entry.rules {
        match section(rule) {
            Some(text) => out.push_str(&format!("\nThe rule [{rule}], from the specification:\n\n{text}\n")),
            None => out.push_str(&format!("\nThe rule is [{rule}] in the specification.\n")),
        }
    }
    Some(out)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn every_code_has_an_explanation_with_its_rule_section() {
        let entries = entries();
        assert!(entries.len() > 100, "only {} codes parsed", entries.len());
        for e in &entries {
            let text = explain(e.code).unwrap();
            assert!(text.starts_with(e.code), "{}", e.code);
            for rule in &e.rules {
                assert!(section(rule).is_some(), "{}: no spec heading carries [{rule}]", e.code);
            }
        }
    }

    #[test]
    fn a_section_ends_at_the_next_heading_of_its_level() {
        let s = section("lex.literal.int").unwrap();
        assert!(s.starts_with("### 1.7.1 Integer literals"));
        assert!(!s.contains("[lex.literal.float]"));
        assert!(explain("e0108").unwrap().starts_with("E0108: let used"));
        assert!(explain("E9999").is_none());
        assert!(section("attr").unwrap().starts_with("# 15. Attributes"));
    }
}
