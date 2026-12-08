//! The two compilers read `andlang.toml` the same way ([pkg.manifest]).
//!
//! `compiler/src/manifest.and` is a port of `stage0/src/package/manifest.rs`.
//! This runs a table of manifests through `check` in both compilers and
//! requires the same exit status and the same bytes on stderr: the same
//! accept or reject, and for a reject the same E0203 at the same line and
//! column. A manifest rule added to one compiler and not the other fails
//! here.
//!
//! Not covered: stage0 refuses a root package whose `kind` has no `bin`
//! (E0200, in `main.rs`, after the manifests are read), and the self-hosted
//! compiler does not. Every `kind` in the table below includes `bin`.
//! Library packages change that rule (#33).
//!
//! A `[workspace]` table is in both lists: read past when well formed, and
//! an error when its values cannot be read.

mod fixtures;

use std::path::{Path, PathBuf};
use std::process::{Command, Output};
use std::sync::OnceLock;

/// The self-hosted compiler, built once by stage0 with `--release`.
fn self_hosted() -> &'static Path {
    static EXE: OnceLock<PathBuf> = OnceLock::new();
    EXE.get_or_init(|| fixtures::build_stage1("andlang-manifest-stage1"))
}

fn stage0() -> &'static Path {
    Path::new(env!("CARGO_BIN_EXE_andlang"))
}

const PACKAGE: &str = "[package]\nname = \"app\"\nversion = \"0.1.0\"\nedition = \"2027\"\n";

/// `PACKAGE` and a `[dependencies]` table holding `entries`.
fn with_deps(entries: &str) -> String {
    format!("{PACKAGE}\n[dependencies]\n{entries}\n")
}

/// `PACKAGE` with `lines` added to the table.
fn with_package(lines: &str) -> String {
    format!("{PACKAGE}{lines}\n")
}

/// A `[package]` table holding exactly `lines`.
fn package_of(lines: &str) -> String {
    format!("[package]\n{lines}\n")
}

/// Manifests stage0 accepts. `dep` and `other` are packages beside the
/// manifest; a provider's directory need not exist.
fn accepted() -> Vec<(&'static str, String)> {
    vec![
        ("minimal", PACKAGE.to_string()),
        ("a path dependency", with_deps("dep = { path = \"dep\" }")),
        ("two path dependencies", with_deps("dep = { path = \"dep\" }\nother = { path = \"other\" }")),
        (
            "no spaces",
            "[package]\nname=\"app\"\nversion=\"0.1.0\"\nedition=\"2027\"\n[dependencies]\ndep={path=\"dep\"}\n"
                .to_string(),
        ),
        (
            "trailing comments",
            "[package] # the package\nname = \"app\" # its name\nversion = \"0.1.0\"\nedition = \"2027\"\n\n\
             [dependencies] # deps\ndep = { path = \"dep\" } # local\n"
                .to_string(),
        ),
        ("a comment line and blank lines", format!("# first\n\n{PACKAGE}\n# last\n")),
        ("kind bin", with_package("kind = [\"bin\"]")),
        ("kind over several lines", with_package("kind = [\n    \"bin\", # the program\n]")),
        ("keys in another order", package_of("edition = \"2027\"\nversion = \"0.1.0\"\nname = \"app\"")),
        ("dependencies before package", format!("[dependencies]\ndep = {{ path = \"dep\" }}\n\n{PACKAGE}")),
        ("an empty dependencies table", with_deps("")),
        ("indented lines", "  [package]\n  name = \"app\"\n  version = \"0.1.0\"\n  edition = \"2027\"\n".to_string()),
        ("tabs for spaces", with_deps("dep\t=\t{\tpath\t=\t\"dep\"\t}")),
        ("an escape in the path", with_deps("dep = { path = \"d\\u0065p\" }")),
        ("spaces inside a table header", "[ package ]\nname = \"app\"\nversion = \"0.1.0\"\nedition = \"2027\"\n".to_string()),
        ("carriage returns", "[package]\r\nname = \"app\"\r\nversion = \"0.1.0\"\r\nedition = \"2027\"\r\n".to_string()),
        ("no final newline", "[package]\nname = \"app\"\nversion = \"0.1.0\"\nedition = \"2027\"".to_string()),
        ("a name outside ASCII", package_of("name = \"caf\u{e9}\"\nversion = \"0.1.0\"\nedition = \"2027\"")),
        ("a provider with a path", with_deps("glue = { provider = \"cargo\", path = \"rust/glue\" }")),
        ("a provider written after its path", with_deps("glue = { path = \"rust/glue\", provider = \"cargo\" }")),
        (
            "a provider with a package and arrays",
            with_deps(
                "m = { provider = \"cargo\", package = \"memchr\", version = \"2\", features = [\"std\"], import = [] }",
            ),
        ),
        (
            "a provider array over several lines",
            with_deps("glue = { provider = \"cargo\", path = \"rust/glue\", features = [\n    \"std\",\n] }"),
        ),
        ("a provider beside a path dependency", with_deps("glue = { provider = \"cargo\", path = \"g\" }\ndep = { path = \"dep\" }")),
        // [workspace] is read past, not interpreted (D029).
        ("a workspace table", format!("{PACKAGE}\n[workspace]\nmembers = [\"dep\"]\n")),
        ("a workspace table first", format!("[workspace]\nmembers = [\"dep\", \"tools/*\"]\nexclude = []\n\n{PACKAGE}")),
        ("an empty workspace table", format!("{PACKAGE}\n[workspace]\n")),
        (
            "workspace values of every kind",
            format!(
                "{PACKAGE}\n[workspace]\nresolver = 2\nstrict = true\nname = \"ws\"\n\
                 shared = {{ edition = \"2027\", depth = 3, tags = [\"a\", 1] }}\nempty = {{}}\nnested = [[1, 2], [\"x\"]]\n"
            ),
        ),
        (
            "a workspace array over several lines",
            format!("{PACKAGE}\n[workspace]\nmembers = [\n    \"dep\", # one\n    \"other\",\n]\n\n[dependencies]\ndep = {{ path = \"dep\" }}\n"),
        ),
        ("a workspace key repeated", format!("{PACKAGE}\n[workspace]\nmembers = []\nmembers = [\"dep\"]\n")),
        ("a byte order mark", format!("\u{feff}{PACKAGE}")),
        ("a byte order mark before a comment", format!("\u{feff}# first\n{PACKAGE}")),
    ]
}

/// Manifests rejected for their `[package]` table.
fn rejected_package() -> Vec<(&'static str, String)> {
    vec![
        ("no version", package_of("name = \"app\"\nedition = \"2027\"")),
        ("no edition", package_of("name = \"app\"\nversion = \"0.1.0\"")),
        ("no name", package_of("version = \"0.1.0\"\nedition = \"2027\"")),
        ("an unknown package key", with_package("license = \"MIT\"")),
        (
            "a longer key that starts with name",
            package_of("names = \"app\"\nversion = \"0.1.0\"\nedition = \"2027\""),
        ),
        ("name twice", with_package("name = \"again\"")),
        ("an empty name", package_of("name = \"\"\nversion = \"0.1.0\"\nedition = \"2027\"")),
        ("a name that is not a string", package_of("name = app\nversion = \"0.1.0\"\nedition = \"2027\"")),
        ("text after a value", package_of("name = \"app\" extra\nversion = \"0.1.0\"\nedition = \"2027\"")),
        ("an unterminated string", package_of("name = \"app\nversion = \"0.1.0\"\nedition = \"2027\"")),
        ("an unsupported escape", package_of("name = \"a\\qb\"\nversion = \"0.1.0\"\nedition = \"2027\"")),
        ("a bad Unicode escape", package_of("name = \"a\\u00zz\"\nversion = \"0.1.0\"\nedition = \"2027\"")),
        ("a surrogate escape", package_of("name = \"a\\ud800\"\nversion = \"0.1.0\"\nedition = \"2027\"")),
        ("kind that is not an array", with_package("kind = \"bin\"")),
        ("an unknown kind", with_package("kind = [\"exe\"]")),
        ("an empty kind", with_package("kind = []")),
        ("a kind twice", with_package("kind = [\"bin\", \"bin\"]")),
        ("kind twice", with_package("kind = [\"bin\"]\nkind = [\"lib\"]")),
        ("a key with no value", with_package("kind")),
    ]
}

/// Manifests rejected for their tables, the `[workspace]` table among them.
fn rejected_tables() -> Vec<(&'static str, String)> {
    vec![
        ("no package table", "[dependencies]\ndep = { path = \"dep\" }\n".to_string()),
        ("a key before any table", format!("name = \"app\"\n{PACKAGE}")),
        ("package twice", format!("{PACKAGE}[package]\n")),
        ("an unknown table", format!("{PACKAGE}\n[features]\n")),
        ("workspace twice", format!("{PACKAGE}\n[workspace]\n[workspace]\n")),
        ("a workspace table and no package", "[workspace]\nmembers = [\"dep\"]\n".to_string()),
        ("a dotted workspace table", format!("{PACKAGE}\n[workspace.dependencies]\n")),
        ("a workspace key with no value", format!("{PACKAGE}\n[workspace]\nmembers =\n")),
        ("a workspace array left open", format!("{PACKAGE}\n[workspace]\nmembers = [\"dep\"\n")),
        (
            "a workspace array with no comma",
            format!("{PACKAGE}\n[workspace]\nmembers = [\"dep\" \"other\"]\n"),
        ),
        ("a workspace inline table left open", format!("{PACKAGE}\n[workspace]\nshared = {{ a = 1\n")),
        ("two workspace values on a line", format!("{PACKAGE}\n[workspace]\nresolver = 2 3\n")),
        ("a byte order mark that is not first", format!("{PACKAGE}\u{feff}\n")),
        ("dependencies twice", format!("{}[dependencies]\n", with_deps("dep = { path = \"dep\" }"))),
        (
            "text after a table header",
            "[package] extra\nname = \"app\"\nversion = \"0.1.0\"\nedition = \"2027\"\n".to_string(),
        ),
        (
            "an unclosed table header",
            "[package\nname = \"app\"\nversion = \"0.1.0\"\nedition = \"2027\"\n".to_string(),
        ),
        ("an empty file", String::new()),
    ]
}

/// Manifests rejected for a path dependency.
fn rejected_paths() -> Vec<(&'static str, String)> {
    vec![
        ("a trailing comma", with_deps("dep = { path = \"dep\", }")),
        ("an unknown key after path", with_deps("dep = { path = \"dep\", optional = \"x\" }")),
        ("an unknown key before path", with_deps("dep = { optional = \"x\", path = \"dep\" }")),
        ("path twice", with_deps("dep = { path = \"dep\", path = \"other\" }")),
        ("a longer key that starts with path", with_deps("dep = { paths = \"dep\" }")),
        ("a git dependency", with_deps("dep = { git = \"https://example.com/dep\" }")),
        ("git after path", with_deps("dep = { path = \"dep\", git = \"https://example.com/dep\" }")),
        ("a repeated alias", with_deps("dep = { path = \"dep\" }\ndep = { path = \"other\" }")),
        ("an empty path", with_deps("dep = { path = \"\" }")),
        ("a path that is not a string", with_deps("dep = { path = dep }")),
        ("a bare string", with_deps("dep = \"dep\"")),
        ("no closing brace", with_deps("dep = { path = \"dep\"")),
        ("text after the table", with_deps("dep = { path = \"dep\" } extra")),
        ("an empty table", with_deps("dep = { }")),
        ("no alias", with_deps("= { path = \"dep\" }")),
        ("an alias with a dot", with_deps("de.p = { path = \"dep\" }")),
        ("a quoted alias", with_deps("\"dep\" = { path = \"dep\" }")),
        ("an error after a line outside ASCII", with_deps("# caf\u{e9}\ndep = { path = \"dep\", }")),
    ]
}

/// Manifests rejected for a provider dependency.
fn rejected_providers() -> Vec<(&'static str, String)> {
    vec![
        ("another provider", with_deps("x = { provider = \"npm\", path = \"a\" }")),
        ("a provider with neither path nor package", with_deps("x = { provider = \"cargo\" }")),
        ("a provider with both", with_deps("x = { provider = \"cargo\", path = \"a\", package = \"b\" }")),
        ("a version with a path", with_deps("x = { provider = \"cargo\", path = \"a\", version = \"1\" }")),
        ("a package with no version", with_deps("x = { provider = \"cargo\", package = \"memchr\" }")),
        (
            "a provider key twice",
            with_deps("x = { provider = \"cargo\", provider = \"cargo\", path = \"a\" }"),
        ),
        (
            "features that is not an array",
            with_deps("x = { provider = \"cargo\", path = \"a\", features = \"std\" }"),
        ),
        ("an array of non-strings", with_deps("x = { provider = \"cargo\", path = \"a\", features = [1] }")),
        ("a provider table with no closing brace", with_deps("x = { provider = \"cargo\", path = \"a\"")),
        (
            "an alias for a path and a provider",
            with_deps("dep = { path = \"dep\" }\ndep = { provider = \"cargo\", path = \"a\" }"),
        ),
        (
            "an alias for a provider and a path",
            with_deps("dep = { provider = \"cargo\", path = \"a\" }\ndep = { path = \"dep\" }"),
        ),
    ]
}

/// Manifests stage0 rejects, each for a different reason.
fn rejected() -> Vec<(&'static str, String)> {
    [rejected_package(), rejected_tables(), rejected_paths(), rejected_providers()].concat()
}

/// A package `app` in a fresh directory `name`, with the packages `dep`
/// and `other` inside it; its manifest is written by `check`.
fn package(name: &str) -> PathBuf {
    let app = Path::new(env!("CARGO_TARGET_TMPDIR")).join(name).join("app");
    let _ = std::fs::remove_dir_all(&app);
    std::fs::create_dir_all(app.join("src")).unwrap();
    std::fs::write(app.join("src/main.and"), "fn main() {}\n").unwrap();
    for dep in ["dep", "other"] {
        std::fs::create_dir_all(app.join(dep).join("src")).unwrap();
        std::fs::write(
            app.join(dep).join("andlang.toml"),
            format!("[package]\nname = \"{dep}\"\nversion = \"0.1.0\"\nedition = \"2027\"\n"),
        )
        .unwrap();
        std::fs::write(app.join(dep).join("src/lib.and"), "pub fn two() -> i32 { 2 }\n").unwrap();
    }
    app
}

/// `check` of `app` with `manifest` as its `andlang.toml`.
fn check(compiler: &Path, app: &Path, manifest: &str) -> Output {
    std::fs::write(app.join("andlang.toml"), manifest).unwrap();
    let root = fixtures::root();
    Command::new(compiler)
        .args(["check", "--error-format=short", "."])
        .current_dir(app)
        .env("ANDLANG_STD_DIR", root.join("stage0/std"))
        .env("ANDLANG_RUNTIME_DIR", root.join("stage0/runtime"))
        .env("ANDLANG_CACHE_DIR", Path::new(env!("CARGO_TARGET_TMPDIR")).join("manifest-cache"))
        .output()
        .unwrap()
}

/// What stage0 and the self-hosted compiler each did with `manifest`, as
/// (status, stderr), and a description if they differ.
fn compare(app: &Path, label: &str, manifest: &str) -> ((Option<i32>, String), Option<String>) {
    let seen = |out: &Output| (out.status.code(), String::from_utf8_lossy(&out.stderr).into_owned());
    let (want, got) = (seen(&check(stage0(), app, manifest)), seen(&check(self_hosted(), app, manifest)));
    let difference =
        (want != got).then(|| format!("{label}:\n  stage0      {want:?}\n  self-hosted {got:?}"));
    (want, difference)
}

#[test]
fn both_compilers_accept_the_same_manifests() {
    let app = package("manifest-accepted");
    let mut problems = Vec::new();
    for (label, manifest) in accepted() {
        let ((status, stderr), difference) = compare(&app, label, &manifest);
        if status != Some(0) {
            problems.push(format!("{label}: stage0 was expected to accept it: {stderr}"));
        }
        problems.extend(difference);
    }
    assert!(problems.is_empty(), "\n{}", problems.join("\n"));
}

#[test]
fn both_compilers_reject_the_same_manifests_with_the_same_error() {
    let app = package("manifest-rejected");
    let mut problems = Vec::new();
    let mut messages = Vec::new();
    for (label, manifest) in rejected() {
        let ((status, stderr), difference) = compare(&app, label, &manifest);
        if status != Some(1) || !stderr.starts_with("error[E0203]: ") {
            problems
                .push(format!("{label}: stage0 was expected to reject it with E0203: {status:?} {stderr}"));
        }
        problems.extend(difference);
        messages.push(stderr);
    }
    assert!(problems.is_empty(), "\n{}", problems.join("\n"));
    // The table is meant to reach many rules, not one rule many times.
    messages.sort();
    messages.dedup_by_key(|m| {
        m.split_once(": ").and_then(|(_, rest)| rest.split_once(": ")).map(|(_, m)| m.to_string())
    });
    assert!(messages.len() >= 40, "only {} distinct messages", messages.len());
}
