use super::{cli_run, manifest, Fixture};
use stage0::cfg::Config;
use stage0::package::{DependencyGraph, ModuleGraph};
use stage0::source::{ModuleId, PackageId};

#[test]
fn cli_imports_embedded_std_path_with_module_and_function_aliases() {
    let f = Fixture::new();
    f.write("app/andlang.toml", manifest("app", "[dependencies]\nstd = { path = \"../spoof\" }\n"));
    f.write(
        "app/src/main.and",
        r#"import std.path as paths
import std.path.{join as combine, extension as ext, file_stem as stem, parent as up}
fn main() {
    const joined_empty = paths.join("", "leaf")
    const joined_separator = combine("a/", "b")
    const joined_absolute = combine("a", "/root")
    const joined_lexical = combine("a/./", "../b")
    const joined_unicode = combine("根", "葉")
    println("{joined_empty}|{joined_separator}|{joined_absolute}|{joined_lexical}|{joined_unicode}")

    const archive_ext = ext("archive.tar.gz").unwrap_or("NONE")
    const hidden_ext = ext(".env").unwrap_or("NONE")
    const dotted_ext = ext(".settings.json").unwrap_or("NONE")
    const trailing_ext = ext("name.").unwrap_or("NONE")
    println("{archive_ext}|{hidden_ext}|{dotted_ext}|{trailing_ext}")

    const hidden_stem = stem(".env").unwrap_or("NONE")
    const dotted_stem = stem(".settings.json").unwrap_or("NONE")
    const unicode_stem = stem("猫/雪だるま.tar.gz").unwrap_or("NONE")
    println("{hidden_stem}|{dotted_stem}|{unicode_stem}")

    const nested_parent = up("/a/b/").unwrap_or("NONE")
    const root_parent = up("/a").unwrap_or("NONE")
    const plain_parent = up("single").unwrap_or("NONE")
    const no_parent = up("/").unwrap_or("NONE")
    println("{nested_parent}|{root_parent}|{plain_parent}|{no_parent}")

    const path = String.from("目录/雪だるま.txt")
    const filename = stem(path.as_str()).unwrap_or("NONE")
    const returned_ext = ext(path.as_str()).unwrap_or("NONE")
    println("{filename}|{returned_ext}|{path.as_str()}")
}
"#,
    );
    f.write("spoof/andlang.toml", manifest("some-other-package", ""));
    f.write("spoof/src/path.and", "pub fn join(a: str, b: str) -> String { String.from(\"spoof\") }\n");

    let output = cli_run(&f);
    assert!(output.status.success(), "{}", String::from_utf8_lossy(&output.stderr));
    assert_eq!(
        output.stdout,
        "leaf|a/b|/root|a/./../b|根/葉\ngz|NONE|json|\n.env|.settings|雪だるま.tar\n/a|/||NONE\n雪だるま|txt|目录/雪だるま.txt\n".as_bytes()
    );
}

#[test]
fn std_path_module_graph_uses_reserved_std_package_identity() {
    let f = Fixture::new();
    f.write("app/andlang.toml", manifest("app", "[dependencies]\nstd = { path = \"../spoof\" }\n"));
    f.write("app/src/main.and", "import std.path\nfn main() {}\n");
    f.write("spoof/andlang.toml", manifest("std", ""));
    f.write("spoof/src/path.and", "pub fn impostor() {}\n");

    let dependencies = DependencyGraph::load(f.0.join("app")).unwrap();
    let graph = ModuleGraph::load_with_dependencies(&dependencies, "main", Config::host(true)).unwrap();
    let path = ModuleId { package: PackageId::Std, name: "path".into() };
    let (source, _) = graph.get(&path).expect("bundled standard module");
    assert_eq!(source.display_path, "std/path.and");
    assert!(graph.get(&ModuleId { package: PackageId::User(1), name: "path".into() }).is_none());
}
