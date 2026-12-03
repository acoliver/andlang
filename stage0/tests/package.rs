//! Filesystem contracts for same-package module loading and graph construction.

use stage0::diag::Format;
use stage0::package::{LoadError, ModuleGraph, PackageSources};
use std::fs;
use std::io::ErrorKind;
use std::path::{Path, PathBuf};
use std::sync::atomic::{AtomicUsize, Ordering};

struct Fixture(PathBuf);

impl Fixture {
    fn new() -> Self {
        static NEXT: AtomicUsize = AtomicUsize::new(0);
        let base = Path::new(env!("CARGO_TARGET_TMPDIR"));
        fs::create_dir_all(base).unwrap();
        loop {
            let n = NEXT.fetch_add(1, Ordering::Relaxed);
            let root = base.join(format!("package-{}-{n}", std::process::id()));
            match fs::create_dir(&root) {
                Ok(()) => return Self(root),
                Err(e) if e.kind() == ErrorKind::AlreadyExists => continue,
                Err(e) => panic!("cannot create fixture directory: {e}"),
            }
        }
    }

    fn write(&self, path: &str, content: impl AsRef<[u8]>) {
        let path = self.0.join(path);
        fs::create_dir_all(path.parent().unwrap()).unwrap();
        fs::write(path, content).unwrap();
    }

    fn sources(&self) -> PackageSources {
        PackageSources::new(&self.0).unwrap()
    }
}

impl Drop for Fixture {
    fn drop(&mut self) {
        let _ = fs::remove_dir_all(&self.0);
    }
}

fn error<T>(result: Result<T, LoadError>) -> LoadError {
    result.err().expect("expected module loader error")
}

#[test]
fn loads_both_roots_and_nested_modules_without_discovery() {
    let fixture = Fixture::new();
    fixture.write("src/main.and", "import self.json.parser\nfn main() {}\n");
    fixture.write("src/lib.and", "// library root\n");
    fixture.write("src/json/parser.and", "// parser\n");
    fixture.write("src/json/parser/helper_2.and", "// nested helper\n");
    fixture.write("src/unused.and", [0xff]);
    fixture.write("target/only_target.and", "// not a source\n");
    fixture.write("cache/only_cache.and", "// not a source\n");
    let mut sources = fixture.sources();
    assert_eq!(sources.iter().count(), 0);
    for (name, path, text) in [
        ("main", "src/main.and", "import self.json.parser\nfn main() {}\n"),
        ("lib", "src/lib.and", "// library root\n"),
        ("json.parser", "src/json/parser.and", "// parser\n"),
        ("json.parser.helper_2", "src/json/parser/helper_2.and", "// nested helper\n"),
    ] {
        let source = sources.load(name).unwrap();
        assert_eq!(source.display_path, path);
        assert_eq!(source.text, text);
    }
    for name in ["only_target", "only_cache"] {
        assert!(
            matches!(error(sources.load(name)), LoadError::Io { error, .. } if error.kind() == ErrorKind::NotFound)
        );
    }
    assert!(sources.get("unused").is_none());
}

#[test]
fn a_directory_is_not_a_module_and_names_are_case_sensitive() {
    let fixture = Fixture::new();
    fixture.write("src/json/lib.and", "");
    fixture.write("src/json/main.and", "");
    fixture.write("src/json/mod.and", "");
    fs::create_dir(fixture.0.join("src/not_a_file.and")).unwrap();
    let mut sources = fixture.sources();
    for name in ["json", "JSON.lib", "json.Lib"] {
        assert!(
            matches!(error(sources.load(name)), LoadError::Io { error, .. } if error.kind() == ErrorKind::NotFound)
        );
    }
    assert!(
        matches!(error(sources.load("not_a_file")), LoadError::NotFile(path) if path.ends_with("src/not_a_file.and"))
    );
    assert_eq!(sources.load("json.lib").unwrap().display_path, "src/json/lib.and");
}

#[test]
fn reports_invalid_paths_missing_sources_and_invalid_utf8() {
    let fixture = Fixture::new();
    assert!(matches!(error(PackageSources::new(&fixture.0)), LoadError::Io { error, path }
        if error.kind() == ErrorKind::NotFound && path.ends_with("src")));
    fixture.write("src/invalid.and", b"a\xc3\xa9\xff");
    fixture.write("src/not_a_dir", "");
    let mut sources = fixture.sources();
    for name in ["", "..", ".main", "main.", "a..b", "../main", "/main", "a/b", "a\\b", "C:main", "é", "_"] {
        assert!(matches!(error(sources.load(name)), LoadError::InvalidModulePath(path) if path == name));
    }
    assert!(matches!(error(sources.load("missing")), LoadError::Io { error, path }
        if error.kind() == ErrorKind::NotFound && path.ends_with("src/missing.and")));
    assert!(matches!(error(sources.load("not_a_dir.helper")), LoadError::Io { error, path }
        if error.kind() == ErrorKind::NotADirectory && path.ends_with("src/not_a_dir")));
    assert!(matches!(error(sources.load("invalid")), LoadError::NotUtf8 { path, offset: 3 }
        if path.ends_with("src/invalid.and")));
    assert_eq!(sources.iter().count(), 0);
    fixture.write("src/invalid.and", "// fixed\n");
    assert_eq!(sources.load("invalid").unwrap().text, "// fixed\n");
}

#[test]
fn successful_loads_keep_package_local_identity_and_sort_by_module_name() {
    let fixture = Fixture::new();
    fixture.write("src/main.and", "// original\n");
    fixture.write("src/json/parser.and", "");
    fixture.write("src/json.and", "");
    let mut sources = fixture.sources();
    for name in ["main", "json.parser", "json"] {
        sources.load(name).unwrap();
    }
    fixture.write("src/main.and", "// changed\n");
    assert_eq!(sources.load("main").unwrap().text, "// original\n");
    assert_eq!(sources.get("main").unwrap().text, "// original\n");
    let mut other = fixture.sources();
    for name in ["json", "json.parser", "main"] {
        other.load(name).unwrap();
    }
    let expected =
        [("json", "src/json.and"), ("json.parser", "src/json/parser.and"), ("main", "src/main.and")];
    for loader in [&sources, &other] {
        let keys: Vec<_> = loader.iter().map(|(name, source)| (name, source.display_path.as_str())).collect();
        assert_eq!(keys, expected);
    }
}

#[cfg(unix)]
#[test]
fn rejects_symlinks_at_the_source_root_and_in_module_paths() {
    use std::os::unix::fs::symlink;

    let fixture = Fixture::new();
    let outside = Fixture::new();
    outside.write("main.and", "// outside\n");
    symlink(&outside.0, fixture.0.join("src")).unwrap();
    assert!(
        matches!(error(PackageSources::new(&fixture.0)), LoadError::Symlink(path) if path.ends_with("src"))
    );

    fs::remove_file(fixture.0.join("src")).unwrap();
    fixture.write("src/main.and", "// inside\n");
    symlink(outside.0.join("main.and"), fixture.0.join("src/escape.and")).unwrap();
    symlink(&outside.0, fixture.0.join("src/nested")).unwrap();
    symlink("main.and", fixture.0.join("src/alias.and")).unwrap();
    symlink("missing.and", fixture.0.join("src/dangling.and")).unwrap();
    let mut sources = fixture.sources();
    for (name, link) in [
        ("escape", "escape.and"),
        ("nested.main", "nested"),
        ("alias", "alias.and"),
        ("dangling", "dangling.and"),
    ] {
        assert!(matches!(error(sources.load(name)), LoadError::Symlink(path) if path.ends_with(link)));
    }
    assert_eq!(sources.load("main").unwrap().text, "// inside\n");
    fs::rename(fixture.0.join("src"), fixture.0.join("old_src")).unwrap();
    symlink(&outside.0, fixture.0.join("src")).unwrap();
    assert!(matches!(error(sources.load("escape")), LoadError::Symlink(path) if path.ends_with("src")));
}

#[cfg(unix)]
#[test]
fn rejects_a_canonical_package_root_replaced_by_a_symlink() {
    use std::os::unix::fs::symlink;

    let fixture = Fixture::new();
    fixture.write("package/src/main.and", "// inside\n");
    fixture.write("outside/src/main.and", "// outside\n");
    let root = fixture.0.join("package");
    let mut sources = PackageSources::new(&root).unwrap();
    fs::rename(&root, fixture.0.join("old_package")).unwrap();
    symlink("outside", &root).unwrap();

    assert!(matches!(error(sources.load("main")), LoadError::Symlink(path) if path.ends_with("package")));
    assert!(sources.get("main").is_none());
}

#[test]
fn graph_keeps_reachable_files_separate_with_original_spans() {
    let fixture = Fixture::new();
    let entry = "\u{feff}import self.json.r#match.{read as load}\r\nfn same() {}\r\n";
    fixture.write("src/main.and", entry);
    fixture.write("src/lib.and", "import self.unused.{x}\n");
    fixture.write("src/json/match.and", "import self.shared.{x}\nfn same() {}\npkg fn read() {}\n");
    fixture.write("src/shared.and", "pkg const x: i32 = 0\n");
    fixture.write("src/unused.and", "import self.missing.{x}\n");
    let mut sources = fixture.sources();
    sources.load("unused").unwrap();
    sources.load("json.match").unwrap();

    let graph = ModuleGraph::load(sources, "main").unwrap();
    assert_eq!(graph.entry(), "main");
    assert!(!graph.has_errors());
    let names: Vec<_> = graph.iter().map(|(name, _, _)| name).collect();
    assert_eq!(names, ["json.match", "main", "shared"]);
    assert!(graph.get("unused").is_none());

    let (source, main) = graph.get("main").unwrap();
    assert_eq!(source.display_path, "src/main.and");
    assert_eq!(source.text, entry);
    let file = main.file.as_ref().unwrap();
    let [edge] = main.imports.as_slice() else { panic!("expected one import edge") };
    assert_eq!(edge.target, "json.match");
    let decl = &file.imports[edge.declaration];
    assert_eq!(&entry[decl.span.start..decl.span.end], "import self.json.r#match.{read as load}");
    let alias = decl.items[0].alias.as_ref().unwrap();
    assert_eq!(&entry[alias.span.start..alias.span.end], "load");
    assert_eq!(file.items.len(), 1);
    let (source, nested) = graph.get(&edge.target).unwrap();
    assert_eq!(source.display_path, "src/json/match.and");
    assert_eq!(nested.file.as_ref().unwrap().items.len(), 2);
    assert_eq!(nested.imports[0].target, "shared");
}

#[test]
fn graph_preserves_back_edges_and_shared_targets() {
    let fixture = Fixture::new();
    fixture.write("src/lib.and", "import self.right.{x}\nimport self.left.{x}\nimport self.lib.{x}\n");
    fixture.write("src/left.and", "import self.right.{x}\n");
    fixture.write("src/right.and", "import self.lib.{x}\nimport self.left.{x}\n");

    let graph = ModuleGraph::load(fixture.sources(), "lib").unwrap();
    assert_eq!(graph.iter().count(), 3);
    assert!(!graph.has_errors());
    for (name, expected) in
        [("lib", &["right", "left", "lib"][..]), ("left", &["right"]), ("right", &["lib", "left"])]
    {
        let targets: Vec<_> =
            graph.get(name).unwrap().1.imports.iter().map(|edge| edge.target.as_str()).collect();
        assert_eq!(targets, expected);
    }
}

#[test]
fn graph_reports_missing_imports_in_worklist_order_at_each_site() {
    let fixture = Fixture::new();
    fixture.write("src/main.and", "import self.zed.{x}\nimport self.aaa.{x}\n");
    fixture.write("src/zed.and", "import self.main.{x}\nimport self.missing.{x}\n");
    fixture.write("src/aaa.and", "import self.zed.{x}\nimport self.missing.{x}\n");

    let graph = ModuleGraph::load(fixture.sources(), "main").unwrap();
    assert!(graph.has_errors());
    assert!(graph.get("missing").is_none());
    let diagnostics: Vec<_> = graph.diagnostics().collect();
    assert_eq!(diagnostics.len(), 2);
    for ((source, diagnostic), path) in diagnostics.into_iter().zip(["src/zed.and", "src/aaa.and"]) {
        assert_eq!(source.display_path, path);
        assert_eq!(diagnostic.code, "E0003");
        assert_eq!(&source.text[diagnostic.span.start..diagnostic.span.end], "self.missing");
        assert!(diagnostic.message.contains("missing.and"));
    }
    assert!(graph.render_diagnostics(Format::Short).starts_with("src/zed.and:2:8: error[E0003]:"));
}

#[test]
fn graph_keeps_parser_errors_in_the_imported_file() {
    let fixture = Fixture::new();
    fixture.write("src/main.and", "import self.broken.{x}\n");
    fixture.write("src/broken.and", "import self.unused.{x}\nimport self.123.{x}\nfn okay() {}\n");
    fixture.write("src/unused.and", "");

    let graph = ModuleGraph::load(fixture.sources(), "main").unwrap();
    assert!(graph.has_errors());
    let (_, broken) = graph.get("broken").unwrap();
    assert_eq!(broken.file.as_ref().unwrap().items.len(), 1);
    assert!(broken.imports.is_empty());
    assert!(graph.get("unused").is_none());
    assert_eq!(graph.diagnostics().count(), 1);
    assert!(graph.render_diagnostics(Format::Short).starts_with("src/broken.and:2:13: error[E0203]:"));
}

#[test]
fn graph_distinguishes_unreadable_targets_from_lexically_invalid_sources() {
    let fixture = Fixture::new();
    fixture.write("src/main.and", "import self.bad_utf8.{x}\nimport self.bad_comment.{x}\n");
    fixture.write("src/bad_utf8.and", [0xff]);
    fixture.write("src/bad_comment.and", "\u{feff}/* unclosed\n");

    let graph = ModuleGraph::load(fixture.sources(), "main").unwrap();
    assert!(graph.has_errors());
    assert!(graph.get("bad_utf8").is_none());
    assert!(graph.get("bad_comment").unwrap().1.file.is_none());
    let diagnostics: Vec<_> = graph
        .diagnostics()
        .map(|(source, d)| (source.display_path.as_str(), d.code, &source.text[d.span.start..d.span.end]))
        .collect();
    assert_eq!(
        diagnostics,
        [("src/main.and", "E0101", "self.bad_utf8"), ("src/bad_comment.and", "E0103", "/*")]
    );
    assert!(matches!(
        error(ModuleGraph::load(fixture.sources(), "bad_utf8")),
        LoadError::NotUtf8 { offset: 0, .. }
    ));
}

#[test]
fn graph_rejects_invalid_and_external_paths_without_local_fallback() {
    let fixture = Fixture::new();
    fixture.write(
        "src/main.and",
        concat!(
            "import self.{x}\n",
            "import self.r#_.{x}\n",
            "import std.io.{x}\n",
            "import r#self.io.{x}\n",
        ),
    );
    fixture.write("src/io.and", "fn x() {}\n");
    fixture.write("src/std/io.and", "fn x() {}\n");

    let graph = ModuleGraph::load(fixture.sources(), "main").unwrap();
    assert_eq!(graph.iter().count(), 1);
    let actual: Vec<_> = graph
        .diagnostics()
        .map(|(source, diagnostic)| {
            assert_eq!(source.display_path, "src/main.and");
            (diagnostic.code, &source.text[diagnostic.span.start..diagnostic.span.end])
        })
        .collect();
    assert_eq!(
        actual,
        [("E0203", "self"), ("E0203", "self.r#_"), ("E0200", "std.io"), ("E0200", "r#self.io")]
    );
}

#[cfg(unix)]
#[test]
fn graph_reports_restricted_paths_at_the_import_site() {
    use std::os::unix::fs::symlink;

    let fixture = Fixture::new();
    fixture.write("src/main.and", "import self.linked.{x}\n");
    fixture.write("outside.and", "fn x() {}\n");
    symlink("../outside.and", fixture.0.join("src/linked.and")).unwrap();

    let graph = ModuleGraph::load(fixture.sources(), "main").unwrap();
    assert!(graph.has_errors());
    assert!(graph.get("linked").is_none());
    let diagnostics: Vec<_> = graph.diagnostics().collect();
    let [(source, diagnostic)] = diagnostics.as_slice() else { panic!("expected one path error") };
    assert_eq!(source.display_path, "src/main.and");
    assert_eq!(diagnostic.code, "E0003");
    assert!(diagnostic.message.contains("symbolic links are not allowed"));
}

#[test]
fn bind_helper_imports_from_disk_at_their_original_declarations() {
    let fixture = Fixture::new();
    fixture.write("src/main.and", "import self.helpers.{answer as lookup}\nfn main() { println(lookup()); }");
    fixture.write("src/helpers.and", "pub fn answer() -> i32 { 42 }");
    let graph = ModuleGraph::load(fixture.sources(), "main").unwrap();
    let bindings = graph.bind_imports().unwrap();
    assert!(bindings.diagnostics().is_empty());
    let found = bindings.module("main").unwrap().get("lookup").unwrap();
    let (_, helper) = graph.get("helpers").unwrap();
    assert!(std::ptr::eq(found.item, &helper.file.as_ref().unwrap().items[0]));

    fixture.write("src/helpers.and", "fn answer() -> i32 { 42 }");
    let graph = ModuleGraph::load(fixture.sources(), "main").unwrap();
    let bindings = graph.bind_imports().unwrap();
    let errors = &bindings.diagnostics()["main"].items;
    assert_eq!(errors.len(), 1);
    assert_eq!(errors[0].code, "E0306");
    let (src, _) = graph.get("main").unwrap();
    assert_eq!(&src.text[errors[0].span.start..errors[0].span.end], "answer");
    assert!(bindings.module("main").unwrap().get("lookup").is_none());
}
