//! Filesystem contracts for same-package module source loading.

use stage0::package::{LoadError, PackageSources};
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
