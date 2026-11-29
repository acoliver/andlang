//! Helpers shared by the integration tests.

use std::path::Path;

/// The labels (`[types.int]`) defined by the full specification: on a
/// heading line, or inline after a bold term (`**Interpolation** [...]`),
/// as tools/check_doc_links.py defines them.
pub fn spec_labels(root: &Path) -> std::collections::HashSet<String> {
    let mut labels = std::collections::HashSet::new();
    let dir = root.join("docs/spec/full");
    for entry in std::fs::read_dir(&dir).expect("docs/spec/full") {
        let text = std::fs::read_to_string(entry.unwrap().path()).unwrap_or_default();
        for line in text.lines() {
            let heading = line.trim_start().starts_with('#');
            for (i, part) in line.split('[').enumerate().skip(1) {
                let Some(label) = part.split(']').next() else { continue };
                let is_label = label.contains('.')
                    && label.chars().all(|c| c.is_ascii_lowercase() || c == '.' || c == '_');
                let before = line.split('[').nth(i - 1).unwrap_or("");
                if is_label && (heading || before.trim_end().ends_with("**")) {
                    labels.insert(label.to_string());
                }
            }
        }
    }
    labels
}
