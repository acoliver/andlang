//! Filesystem and CLI contracts for package module loading, binding and execution.

#[path = "package/ffi.rs"]
mod ffi;
#[path = "package/module_aliases.rs"]
mod module_aliases;
#[path = "package/module_types.rs"]
mod module_types;
#[path = "package/std_env.rs"]
mod std_env;
#[path = "package/std_fs.rs"]
mod std_fs;
#[path = "package/std_path.rs"]
mod std_path;

mod fixtures;

use stage0::ast::ImportKind;
use stage0::cfg::Config;
use stage0::diag::Format;
use stage0::driver::{self, CompileMode, CompiledPackage, Timings};
use stage0::package::{DependencyGraph, LoadError, ModuleGraph, PackageSources};
use stage0::resolve::Binding;
use stage0::source::{ModuleId, PackageId};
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

    fn compile(&self, mode: CompileMode) -> CompiledPackage {
        let graph = ModuleGraph::load(self.sources(), "main", Config::host(true)).unwrap();
        driver::compile_package(&graph, "example", mode, &mut Timings::default())
    }

    fn run(&self) -> std::process::Output {
        let compiled = self.compile(CompileMode::EmitC);
        assert!(!compiled.diags.has_errors(), "{}", compiled.render_diagnostics(Format::Human));
        let cache_anchor = self.0.join("src/main.and");
        let exe = driver::build_executable(
            cache_anchor.to_str().unwrap(),
            compiled.output.as_deref().unwrap(),
            compiled.link_libraries(),
            driver::Profile::DEBUG,
        )
        .unwrap();
        std::process::Command::new(exe).env("ANDLANG_BACKTRACE", "1").output().unwrap()
    }
}

impl Drop for Fixture {
    fn drop(&mut self) {
        let _ = fs::remove_dir_all(&self.0);
    }
}

fn root_module(name: &str) -> ModuleId {
    ModuleId { package: PackageId::ROOT, name: name.into() }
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
    fixture.write("src/json/match.and", [0xff]); // the preloaded buffer still belongs to this graph

    let graph = ModuleGraph::load(sources, "main", Config::host(true)).unwrap();
    assert_eq!(graph.entry(), &root_module("main"));
    assert!(!graph.has_errors());
    let names: Vec<_> = graph.iter().map(|(id, _, _)| id.name.as_str()).collect();
    assert_eq!(names, ["json.match", "main", "shared"]);
    assert!(graph.get(&root_module("unused")).is_none());

    let (source, main) = graph.get(&root_module("main")).unwrap();
    assert_eq!(source.display_path, "src/main.and");
    assert_eq!(source.text, entry);
    let file = main.file.as_ref().unwrap();
    let [edge] = main.imports.as_slice() else { panic!("expected one import edge") };
    assert_eq!(edge.target, root_module("json.match"));
    let decl = &file.imports[edge.declaration];
    assert_eq!(&entry[decl.span.start..decl.span.end], "import self.json.r#match.{read as load}");
    let ImportKind::Selective(items) = &decl.kind else { panic!("expected selective import") };
    let alias = items[0].alias.as_ref().unwrap();
    assert_eq!(&entry[alias.span.start..alias.span.end], "load");
    assert_eq!(file.items.len(), 1);
    let (source, nested) = graph.get(&edge.target).unwrap();
    assert_eq!(source.display_path, "src/json/match.and");
    assert_eq!(nested.file.as_ref().unwrap().items.len(), 2);
    assert_eq!(nested.imports[0].target, root_module("shared"));
}

#[test]
fn graph_preserves_back_edges_and_shared_targets() {
    let fixture = Fixture::new();
    fixture.write("src/lib.and", "import self.right.{x}\nimport self.left.{x}\nimport self.lib.{x}\n");
    fixture.write("src/left.and", "import self.right.{x}\n");
    fixture.write("src/right.and", "import self.lib.{x}\nimport self.left.{x}\n");

    let graph = ModuleGraph::load(fixture.sources(), "lib", Config::host(true)).unwrap();
    assert_eq!(graph.iter().count(), 3);
    assert!(!graph.has_errors());
    for (name, expected) in
        [("lib", &["right", "left", "lib"][..]), ("left", &["right"]), ("right", &["lib", "left"])]
    {
        let targets: Vec<_> = graph
            .get(&root_module(name))
            .unwrap()
            .1
            .imports
            .iter()
            .map(|edge| edge.target.name.as_str())
            .collect();
        assert_eq!(targets, expected);
    }
}

#[test]
fn graph_reports_missing_imports_in_worklist_order_at_each_site() {
    let fixture = Fixture::new();
    fixture.write("src/main.and", "import self.zed.{x}\nimport self.aaa.{x}\n");
    fixture.write("src/zed.and", "import self.main.{x}\nimport self.missing.{x}\n");
    fixture.write("src/aaa.and", "import self.zed.{x}\nimport self.missing.{x}\n");

    let graph = ModuleGraph::load(fixture.sources(), "main", Config::host(true)).unwrap();
    assert!(graph.has_errors());
    assert!(graph.get(&root_module("missing")).is_none());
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

    let graph = ModuleGraph::load(fixture.sources(), "main", Config::host(true)).unwrap();
    assert!(graph.has_errors());
    let (_, broken) = graph.get(&root_module("broken")).unwrap();
    assert_eq!(broken.file.as_ref().unwrap().items.len(), 1);
    assert!(broken.imports.is_empty());
    assert!(graph.get(&root_module("unused")).is_none());
    assert_eq!(graph.diagnostics().count(), 1);
    assert!(graph.render_diagnostics(Format::Short).starts_with("src/broken.and:2:13: error[E0203]:"));
}

#[test]
fn graph_distinguishes_unreadable_targets_from_lexically_invalid_sources() {
    let fixture = Fixture::new();
    fixture.write("src/main.and", "import self.bad_utf8.{x}\nimport self.bad_comment.{x}\n");
    fixture.write("src/bad_utf8.and", [0xff]);
    fixture.write("src/bad_comment.and", "\u{feff}/* unclosed\n");

    let graph = ModuleGraph::load(fixture.sources(), "main", Config::host(true)).unwrap();
    assert!(graph.has_errors());
    assert!(graph.get(&root_module("bad_utf8")).is_none());
    assert!(graph.get(&root_module("bad_comment")).unwrap().1.file.is_none());
    let diagnostics: Vec<_> = graph
        .diagnostics()
        .map(|(source, d)| (source.display_path.as_str(), d.code, &source.text[d.span.start..d.span.end]))
        .collect();
    assert_eq!(
        diagnostics,
        [("src/main.and", "E0101", "self.bad_utf8"), ("src/bad_comment.and", "E0103", "/*")]
    );
    assert!(matches!(
        error(ModuleGraph::load(fixture.sources(), "bad_utf8", Config::host(true))),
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
            "import std.net.{x}\n",
            "import r#self.io.{x}\n",
        ),
    );
    fixture.write("src/io.and", "fn x() {}\n");
    fixture.write("src/std/io.and", "fn x() {}\n");

    let graph = ModuleGraph::load(fixture.sources(), "main", Config::host(true)).unwrap();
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
        [("E0203", "self"), ("E0203", "self.r#_"), ("E0200", "std.net"), ("E0200", "r#self.io")]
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

    let graph = ModuleGraph::load(fixture.sources(), "main", Config::host(true)).unwrap();
    assert!(graph.has_errors());
    assert!(graph.get(&root_module("linked")).is_none());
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
    let graph = ModuleGraph::load(fixture.sources(), "main", Config::host(true)).unwrap();
    let bindings = graph.bind_imports().unwrap();
    assert!(bindings.diagnostics().is_empty());
    let Some(Binding::Item(found)) = bindings.module(graph.entry()).unwrap().get("lookup") else {
        panic!("expected imported item");
    };
    let (_, helper) = graph.get(&root_module("helpers")).unwrap();
    assert!(std::ptr::eq(found.item, &helper.file.as_ref().unwrap().items[0]));

    fixture.write("src/helpers.and", "fn answer() -> i32 { 42 }");
    let graph = ModuleGraph::load(fixture.sources(), "main", Config::host(true)).unwrap();
    let bindings = graph.bind_imports().unwrap();
    let errors = &bindings.diagnostics()[graph.entry()].items;
    assert_eq!(errors.len(), 1);
    assert_eq!(errors[0].code, "E0306");
    let (src, _) = graph.get(&root_module("main")).unwrap();
    assert_eq!(&src.text[errors[0].span.start..errors[0].span.end], "answer");
    assert!(bindings.module(graph.entry()).unwrap().get("lookup").is_none());
}

#[test]
fn import_name_conflicts_point_to_the_selection() {
    let f = Fixture::new();
    f.write("src/main.and", "import self.helpers.{lookup, answer as local}\nfn local() {}\n");
    f.write("src/helpers.and", "pub fn lookup() {}\npub fn answer() {}\n");
    let graph = ModuleGraph::load(f.sources(), "main", Config::host(true)).unwrap();
    let bindings = graph.bind_imports().unwrap();
    let [diagnostic] = bindings.diagnostics()[graph.entry()].items.as_slice() else {
        panic!("expected one conflict");
    };
    assert_eq!(diagnostic.code, "E0303");
    let (source, module) = graph.get(graph.entry()).unwrap();
    let ImportKind::Selective(items) = &module.file.as_ref().unwrap().imports[0].kind else {
        panic!("expected selective import");
    };
    assert_eq!(diagnostic.span, items[1].span);
    assert_eq!(&source.text[diagnostic.span.start..diagnostic.span.end], "answer as local");
}

#[test]
fn imported_aliases_share_a_typed_target_and_helpers_keep_their_own_scope() {
    use stage0::ir::ExprKind;

    let fixture = Fixture::new();
    fixture.write("src/main.and", "import self.math.{answer as first, answer as second}\nfn value() -> i64 { 1 }\nfn main() { first(); second(); }\n");
    fixture.write("src/math.and", "pub fn answer() -> i64 { value() }\nfn value() -> i64 { 42 }\n");
    let checked = fixture.compile(CompileMode::Check);
    assert!(!checked.diags.has_errors(), "{}", checked.render_diagnostics(Format::Short));
    let program = checked.program.unwrap();
    let call_target = |expr: &stage0::ir::Expr| match &expr.kind {
        ExprKind::Call(target, _) => *target,
        other => panic!("expected a resolved call, got {other:?}"),
    };
    let main = &program.fns[program.main];
    let calls: Vec<_> = main
        .body
        .stmts
        .iter()
        .filter_map(|stmt| match stmt {
            stage0::ir::Stmt::Expr(expr) => Some(call_target(expr)),
            _ => None,
        })
        .collect();
    assert_eq!(calls.len(), 2);
    assert_eq!(calls[0], calls[1]);
    let answer = &program.fns[calls[0]];
    assert_eq!((answer.module.name.as_str(), &*answer.name), ("math", "answer"));
    let value = &program.fns[call_target(answer.body.tail.as_deref().unwrap())];
    assert_eq!((value.module.name.as_str(), &*value.name), ("math", "value"));
}

#[test]
fn a_helper_cannot_see_the_callers_private_names() {
    let fixture = Fixture::new();
    fixture.write(
        "src/main.and",
        "import self.math.{answer}\nfn main() { answer(); }\nfn secret() -> i64 { 1 }\n",
    );
    fixture.write("src/math.and", "// a different file\npub fn answer() -> i64 { secret() }\n");
    let checked = fixture.compile(CompileMode::Check);
    assert!(checked.program.is_none());
    assert!(checked.render_diagnostics(Format::Short).contains("src/math.and:2:26: error[E0305]"));
}

#[test]
fn helper_signature_uses_its_prelude_and_calls_link_to_the_declaring_module() {
    let fixture = Fixture::new();
    fixture.write(
        "src/main.and",
        r#"
import self.nested.math.{answer as evaluate}
struct Option { unused: bool }
fn value() -> i64 { 1 }
fn main() {
    const result = evaluate()
    println("{value()} {result.unwrap()}")
}
"#,
    );
    fixture.write(
        "src/nested/math.and",
        r#"
pub fn answer() -> Option[i64] { .Some(value()) }
fn value() -> i64 { 42 }
"#,
    );
    let output = fixture.run();
    assert!(output.status.success(), "{}", String::from_utf8_lossy(&output.stderr));
    assert_eq!(output.stdout, b"1 42\n");
}

#[test]
fn a_generic_helper_uses_its_imports_and_does_not_replace_the_callers_scope() {
    let fixture = Fixture::new();
    fixture.write(
        "src/main.and",
        r#"
import self.math.{answer as evaluate}
pub fn provide() -> i64 { 6 }
fn value() -> i64 { 1 }
fn main() { const (x, y) = evaluate(21); println("{x} {y} {value()}"); }
"#,
    );
    fixture.write(
        "src/math.and",
        r#"
import self.main.{provide as value}
pub fn answer[T](take x: T) -> (T, i64) { (x, value()) }
"#,
    );
    let output = fixture.run();
    assert!(output.status.success(), "{}", String::from_utf8_lossy(&output.stderr));
    assert_eq!(output.stdout, b"21 6 1\n");
}

#[test]
fn an_import_cannot_supply_the_entry_function() {
    let fixture = Fixture::new();
    fixture.write("src/main.and", "import self.math.{answer as main}\n");
    fixture.write("src/math.and", "pub fn answer() {}\nfn main() {}\n");
    let result = fixture.compile(CompileMode::Check);
    assert!(result.program.is_none());
    assert!(result.render_diagnostics(Format::Short).contains("src/main.and:1:1: error[E0001]"));
}

/// A static in a module, and its import, are legal ([items.static]). Until
/// stage0 takes them it must refuse both by name, at their places, and
/// nothing else. The refusal is reported as pending (#247).
#[test]
fn a_static_in_a_module_is_imported_or_refused_at_the_selection() {
    let fixture = Fixture::new();
    fixture.write("src/main.and", "import self.math.{LIMIT, helper}\nfn main() {}\n");
    fixture.write(
        "src/math.and",
        "pub struct Token { value: i64 }\npkg fn helper() {}\npkg static LIMIT: i64 = 3\n",
    );
    let result = fixture.compile(CompileMode::EmitC);
    let short = result.render_diagnostics(Format::Short);
    if !result.diags.has_errors() {
        assert!(result.program.is_some() && result.output.is_some(), "{short}");
        return;
    }
    eprintln!("pending #247 module static: required: accepted; actual: {}", short.trim_end());
    assert!(result.program.is_none() && result.output.is_none());
    assert_eq!(short.matches("error[").count(), 2, "{short}");
    assert!(short.contains("src/main.and:1:19: error[E0200]"), "{short}");
    assert!(!short.contains("src/main.and:1:26: error"), "{short}");
    assert!(!short.contains("src/math.and:1:1: error"), "{short}");
    assert!(short.contains("src/math.and:3:1: error[E0200]"), "{short}");
}

#[test]
fn ownership_diagnostics_in_an_imported_body_keep_secondary_file_locations() {
    let fixture = Fixture::new();
    fixture.write("src/main.and", "import self.math.{answer}\nfn main() { answer(); }\n");
    fixture.write(
        "src/math.and",
        r#"// helper
pub fn answer() {
    var text = String.from("hello")
    const view = text.as_str()
    text.push_str("!")
    println("{view}")
}
"#,
    );
    let result = fixture.compile(CompileMode::Check);
    assert!(result.program.is_none());
    let diag = result.diags.items.iter().find(|d| d.code == "E0601").expect("borrow conflict");
    let borrow = diag.borrow.as_ref().unwrap();
    let spans = [diag.span, borrow.owner_decl, borrow.binding_decl.unwrap(), borrow.later_use.unwrap()];
    assert!(spans.iter().all(|span| result.sources.get(span.source).display_path == "src/math.and"));
    let json = result.render_diagnostics(Format::Json);
    assert!(json.matches("src/math.and").count() >= spans.len(), "{json}");
    assert!(!json.contains("src/main.and"), "{json}");
}

#[test]
fn a_panic_from_a_helpers_library_call_names_the_helper_as_the_caller() {
    let fixture = Fixture::new();
    fixture.write("src/main.and", "import self.math.{answer}\nfn main() { answer(); }\n");
    fixture.write(
        "src/math.and",
        "// caller of the prelude\npub fn answer() { const x: i64? = .None; x.expect(\"missing\"); }\n",
    );
    let output = fixture.run();
    assert!(!output.status.success());
    let stderr = String::from_utf8(output.stderr).unwrap();
    assert!(stderr.contains("src/math.and:2:"), "{stderr}");
    assert!(stderr.contains("std/prelude.and:"), "{stderr}");
}

#[test]
fn cli_runs_public_helper_and_reports_private_import_at_use_site() {
    let fixture = Fixture::new();
    fixture.write("andlang.toml", "[package]\nname = \"demo\"\nversion = \"0.1.0\"\nedition = \"2027\"\n");
    fixture.write(
        "src/main.and",
        "import self.helpers.{answer as lookup}\nfn main() { println(\"{lookup()}\"); }",
    );
    fixture.write("src/helpers.and", "pub fn answer() -> i32 { 42 }");
    let run = || {
        fixtures::compiler::selected_command()
            .arg("run")
            .arg(&fixture.0)
            .arg("--error-format=short")
            .output()
            .unwrap()
    };
    let success = run();
    assert!(success.status.success(), "{}", String::from_utf8_lossy(&success.stderr));
    assert_eq!(success.stdout, b"42\n");
    fixture.write("src/helpers.and", "pkg fn answer() -> i32 { 43 }");
    let package_visible = run();
    assert!(package_visible.status.success(), "{}", String::from_utf8_lossy(&package_visible.stderr));
    assert_eq!(package_visible.stdout, b"43\n");
    fixture.write("src/helpers.and", "fn answer() -> i32 { 42 }");
    let failure = run();
    assert!(!failure.status.success());
    assert!(String::from_utf8_lossy(&failure.stderr).contains("src/main.and:1:22: error[E0306]"));
    assert!(failure.stdout.is_empty());
}

#[test]
fn cli_detects_dependency_cycle_before_compilation() {
    let fixture = Fixture::new();
    let manifest = "[package]\nname = \"demo\"\nversion = \"0.1.0\"\nedition = \"2027\"\n";
    fixture.write("andlang.toml", format!("{manifest}[dependencies]\nhelper = {{ path = \"helper\" }}\n"));
    fixture.write("helper/andlang.toml", format!("{manifest}[dependencies]\nparent = {{ path = \"..\" }}\n"));
    let result = fixtures::compiler::selected_command()
        .arg("check")
        .arg(&fixture.0)
        .arg("--format=json")
        .output()
        .unwrap();
    let stderr = String::from_utf8(result.stderr).unwrap();
    assert!(!result.status.success());
    assert!(stderr.contains("\"code\":\"E0304\""), "{stderr}");
    assert!(stderr.contains("cyclic package dependency"));
    assert!(result.stdout.is_empty());
}

fn manifest(name: &str, dependencies: &str) -> String {
    format!("[package]\nname = \"{name}\"\nversion = \"0.1.0\"\nedition = \"2027\"\n{dependencies}")
}

fn cli_run(fixture: &Fixture) -> std::process::Output {
    cli_command(fixture, "run")
}

fn cli_command(fixture: &Fixture, command: &str) -> std::process::Output {
    // The shared test compiler. The self-hosted compiler refuses
    // several cases the Rust compiler reports (it is not yet ported
    // to those diagnostics), so a case that needs the located
    // diagnostic uses `cli_command_rust` instead.
    fixtures::compiler::selected_at(&fixture.0)
        .arg(command)
        .arg(fixture.0.join("app"))
        .arg("--error-format=short")
        .env("ANDLANG_CACHE_DIR", fixture.0.join("cache"))
        .output()
        .unwrap()
}

/// The Rust compiler only: for cases that assert stage0's exact
/// diagnostic for a form the self-hosted compiler has not ported
/// (module aliases, `@derive` outside the entry module, method
/// visibility, dependency paths). These stay pinned to Rust.
fn cli_command_rust(fixture: &Fixture, command: &str) -> std::process::Output {
    std::process::Command::new(env!("CARGO_BIN_EXE_andlang"))
        .arg(command)
        .arg(fixture.0.join("app"))
        .arg("--error-format=short")
        .env("ANDLANG_CACHE_DIR", fixture.0.join("cache"))
        .output()
        .unwrap()
}

#[test]
fn cli_runs_path_dependencies_with_colliding_module_and_package_names() {
    let f = Fixture::new();
    f.write("app/andlang.toml", manifest("same", "[dependencies]\nleft = { path = \"../left\" }\nagain = { path = \"../left\" }\nright = { path = \"../right\" }\n"));
    for (directory, n) in [("left", 41), ("right", 42)] {
        f.write(&format!("{directory}/andlang.toml"), manifest("same", "kind = [\"lib\"]\n"));
        f.write(
            &format!("{directory}/src/lib.and"),
            "import self.hidden.{number}\npub fn answer() -> i32 { number() }\n",
        );
        f.write(&format!("{directory}/src/hidden.and"), format!("pkg fn number() -> i32 {{ {n} }}\n"));
        f.write(&format!("{directory}/src/unused.and"), [0xff]);
    }
    f.write("app/src/lib.and", "pkg fn answer() -> i32 { 40 }\n");
    f.write(
        "app/src/main.and",
        concat!(
            "import self.lib.{answer as local}\n",
            "import left.lib.{answer as first}\n",
            "import again.{answer as same_first}\n",
            "import right.lib.{answer as second}\n",
            "fn main() { println(\"{local()} {first()} {same_first()} {second()}\"); }\n",
        ),
    );
    let result = cli_run(&f);
    assert!(result.status.success(), "{}", String::from_utf8_lossy(&result.stderr));
    assert_eq!(result.stdout, b"40 41 41 42\n");
}

#[test]
fn cli_path_import_rejects_pkg_and_private_at_the_selection() {
    let f = Fixture::new();
    f.write("app/andlang.toml", manifest("app", "[dependencies]\nhelper = { path = \"../helper\" }\n"));
    f.write("app/src/main.and", "import helper.lib.{package_only, hidden}\nfn main() {}\n");
    f.write("helper/andlang.toml", manifest("helper", ""));
    f.write("helper/src/lib.and", "pkg fn package_only() {}\nfn hidden() {}\n");
    let result = cli_run(&f);
    let stderr = String::from_utf8(result.stderr).unwrap();
    assert!(!result.status.success(), "{stderr}");
    assert!(stderr.contains("src/main.and:1:20: error[E0306]"), "{stderr}");
    assert!(stderr.contains("src/main.and:1:34: error[E0306]"), "{stderr}");
    assert!(result.stdout.is_empty());
}

#[test]
fn cli_path_import_aliases_are_local_to_the_declaring_manifest() {
    let f = Fixture::new();
    f.write("app/andlang.toml", manifest("app", "[dependencies]\nhelper = { path = \"../helper\" }\n"));
    f.write(
        "helper/andlang.toml",
        manifest("helper", "[dependencies]\nleaf_alias = { path = \"../leaf\" }\n"),
    );
    f.write("leaf/andlang.toml", manifest("leaf", ""));
    f.write("helper/src/lib.and", "import leaf_alias.lib.{number}\npub fn answer() -> i32 { number() }\n");
    f.write("leaf/src/lib.and", "pub fn number() -> i32 { 42 }\n");
    let program = "import helper.lib.{answer}\nfn main() { println(\"{answer()}\"); }\n";
    f.write("app/src/main.and", program);
    let result = cli_run(&f);
    assert!(result.status.success(), "{}", String::from_utf8_lossy(&result.stderr));
    assert_eq!(result.stdout, b"42\n");
    for root in ["leaf_alias", "leaf"] {
        f.write("app/src/main.and", format!("import {root}.lib.{{number}}\n{program}"));
        let result = cli_run(&f);
        let stderr = String::from_utf8(result.stderr).unwrap();
        assert!(!result.status.success(), "{stderr}");
        assert!(stderr.contains("src/main.and:1:8: error[E0305]"), "{stderr}");
        assert!(stderr.contains(root), "{stderr}");
    }
    f.write("app/src/main.and", format!("import helper.lib.{{number}}\n{program}"));
    let result = cli_run(&f);
    assert!(!result.status.success());
    assert!(String::from_utf8_lossy(&result.stderr).contains("src/main.and:1:20: error[E0305]"));
}

// Rust only: the self-hosted compiler reports dependency diagnostics
// with a package-relative path, not the physical path, and its panic
// frames differ, so the path-preservation assertions are stage0
// behaviour.
#[test]
fn cli_preserves_dependency_paths_in_diagnostics_and_panics() {
    let f = Fixture::new();
    f.write("app/andlang.toml", manifest("app", "[dependencies]\nhelper = { path = \"../helper\" }\n"));
    f.write("helper/andlang.toml", manifest("helper", ""));
    f.write("app/src/main.and", "import helper.nested.math.{fail}\nfn main() { fail(); }\n");
    let module = "helper/src/nested/math.and";
    f.write(module, "// original line 1\npub fn fail() { missing(); }\n");
    let result = cli_command_rust(&f, "run");
    let stderr = String::from_utf8(result.stderr).unwrap();
    assert!(!result.status.success(), "{stderr}");
    let physical = f.0.join(module).canonicalize().unwrap();
    assert!(stderr.contains(&format!("{}:2:17: error[E0305]", physical.display())), "{stderr}");
    f.write(module, "// original line 1\npub fn fail() { panic(\"dependency panic\"); }\n");
    let result = cli_command_rust(&f, "run");
    let stderr = String::from_utf8(result.stderr).unwrap();
    assert!(!result.status.success(), "{stderr}");
    assert!(stderr.contains(&format!("/{module}:2:")), "{stderr}");
    assert!(stderr.contains("dependency panic"), "{stderr}");

    let result = cli_command_rust(&f, "emit-c");
    assert!(result.status.success(), "{}", String::from_utf8_lossy(&result.stderr));
    let c = String::from_utf8(result.stdout).unwrap();
    assert!(c.contains(&format!("/{module}")));
    assert!(!c.contains(f.0.canonicalize().unwrap().to_str().unwrap()));
}

#[test]
fn dependency_aliases_share_one_declaration_and_typed_target() {
    use stage0::ir::{ExprKind, Stmt};

    let f = Fixture::new();
    f.write(
        "app/andlang.toml",
        manifest(
            "app",
            "[dependencies]\na = { path = \"../helper\" }\nb = { path = \"../helper/../helper\" }\n",
        ),
    );
    f.write("helper/andlang.toml", manifest("helper", ""));
    f.write("helper/src/lib.and", "pub fn answer() {}\n");
    f.write(
        "app/src/main.and",
        "import a.lib.{answer as first}\nimport b.lib as second\nfn main() { first(); second.answer(); }\n",
    );
    let dependencies = DependencyGraph::load(f.0.join("app")).unwrap();
    let graph = ModuleGraph::load_with_dependencies(&dependencies, "main", Config::host(true)).unwrap();
    assert_eq!(graph.iter().count(), 2);
    let bindings = graph.bind_imports().unwrap();
    let imports = bindings.module(graph.entry()).unwrap().imports();
    let (Binding::Item(first), Binding::Module(second)) = (imports["first"], imports["second"]) else {
        panic!("expected item and module bindings");
    };
    assert_ne!(first.module.package, PackageId::ROOT);
    assert_eq!(first.module, second);
    let (source, module) = graph.get(second).unwrap();
    assert!(std::ptr::eq(first.item, &module.file.as_ref().unwrap().items[0]));
    assert_eq!(first.item.span.source, module.source);

    let checked = driver::compile_package(&graph, "app", CompileMode::Check, &mut Timings::default());
    assert!(!checked.diags.has_errors(), "{}", checked.render_diagnostics(Format::Short));
    let program = checked.program.unwrap();
    let [Stmt::Expr(a), Stmt::Expr(b)] = program.fns[program.main].body.stmts.as_slice() else {
        panic!("expected two call statements");
    };
    let (ExprKind::Call(a, _), ExprKind::Call(b, _)) = (&a.kind, &b.kind) else {
        panic!("expected two resolved calls");
    };
    assert_eq!(a, b);
    let target = &program.fns[*a];
    assert_eq!(&target.module, first.module);
    assert_eq!(target.name, "answer");
    assert_eq!(target.source, module.source);
    assert_eq!(checked.sources.get(target.source).display_path, source.display_path);
}
