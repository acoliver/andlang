//! Provider dependencies (D025): `alias = { provider = "cargo", ... }` in
//! `[dependencies]` names a package another tool builds. Both compilers
//! accept the manifest and leave the dependency to the build driver; it is
//! not an Andlang package, so the alias cannot be imported.
//!
//! stage0 parses the entry in full. The self-hosted compiler reads it one
//! line at a time, and must accept no provider entry stage0 rejects.

mod fixtures;

use std::path::{Path, PathBuf};
use std::process::{Command, Output};
use std::sync::OnceLock;

/// The self-hosted compiler, built once by stage0 with `--release`.
fn self_hosted() -> &'static Path {
    static EXE: OnceLock<PathBuf> = OnceLock::new();
    EXE.get_or_init(|| fixtures::build_stage1("andlang-provider-stage1"))
}

fn stage0() -> &'static Path {
    Path::new(env!("CARGO_BIN_EXE_andlang"))
}

/// A provider dependency of each form, and an ordinary path dependency.
const PROVIDER_FIRST: &str = "glue = { provider = \"cargo\", path = \"rust/glue\" }\n\
     search = { provider = \"cargo\", package = \"memchr\", version = \"2\", import = [\"memchr\"] }\n\
     helper = { path = \"../helper\" }\n";

/// The same, with `provider` written last or in the middle.
const PROVIDER_LATER: &str = "glue = { path = \"rust/glue\", provider = \"cargo\" }\n\
     search = { import = [\"memchr\"], package = \"memchr\", provider = \"cargo\", version = \"2\" }\n\
     helper = { path = \"../helper\" }\n";

/// A package `app` in a fresh directory `name`, beside an Andlang package
/// `helper`. Its manifest is written by `write_app`.
fn package(name: &str) -> PathBuf {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join(name);
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(dir.join("app/src")).unwrap();
    std::fs::create_dir_all(dir.join("helper/src")).unwrap();
    std::fs::write(
        dir.join("helper/andlang.toml"),
        "[package]\nname = \"helper\"\nversion = \"0.1.0\"\nedition = \"2027\"\n",
    )
    .unwrap();
    std::fs::write(dir.join("helper/src/lib.and"), "pub fn two() -> i32 { 2 }\n").unwrap();
    dir.join("app")
}

/// Gives `app` the lines `dependencies` under `[dependencies]`, and `main`.
fn write_app(app: &Path, dependencies: &str, main: &str) {
    std::fs::write(
        app.join("andlang.toml"),
        format!("[package]\nname = \"app\"\nversion = \"0.1.0\"\nedition = \"2027\"\n\n[dependencies]\n{dependencies}\n"),
    )
    .unwrap();
    std::fs::write(app.join("src/main.and"), main).unwrap();
}

fn run(program: &Path, args: &[&str], cwd: &Path) -> Output {
    let root = fixtures::root();
    Command::new(program)
        .args(args)
        .current_dir(cwd)
        .env("ANDLANG_STD_DIR", root.join("stage0/std"))
        .env("ANDLANG_RUNTIME_DIR", root.join("stage0/runtime"))
        .env("ANDLANG_CACHE_DIR", Path::new(env!("CARGO_TARGET_TMPDIR")).join("provider-cache"))
        .output()
        .unwrap()
}

/// What `check` printed, and whether it succeeded.
fn check(program: &Path, app: &Path) -> (bool, String) {
    let out = run(program, &["check", "--error-format=short", "."], app);
    let text = format!("{}{}", String::from_utf8_lossy(&out.stdout), String::from_utf8_lossy(&out.stderr));
    (out.status.success(), text)
}

/// Both compilers build and run a package that declares provider
/// dependencies, resolving only its Andlang path dependency, wherever
/// `provider` is written in the entry.
#[test]
fn both_compilers_accept_provider_dependencies() {
    let app = package("provider-accepted");
    for (order, dependencies) in [("first", PROVIDER_FIRST), ("later", PROVIDER_LATER)] {
        write_app(&app, dependencies, "import helper\n\nfn main() {\n    println(\"{helper.two()}\")\n}\n");
        for (who, compiler) in [("stage0", stage0()), ("self-hosted", self_hosted())] {
            let out = run(compiler, &["run", "--error-format=short", "."], &app);
            assert!(
                out.status.success(),
                "{who}, provider {order}: {}",
                String::from_utf8_lossy(&out.stderr)
            );
            assert_eq!(String::from_utf8_lossy(&out.stdout), "2\n", "{who}, provider {order}");
        }
    }
}

/// A provider dependency is not an Andlang package: importing its alias is
/// an error in both compilers, as for any name that is not a dependency.
/// That holds when `provider` follows `path` and the path holds an Andlang
/// package, which would otherwise be read as an ordinary path dependency.
#[test]
fn a_provider_alias_is_not_importable() {
    let app = package("provider-import");
    let cases = [
        ("glue = { provider = \"cargo\", path = \"rust/glue\" }", "glue"),
        ("helper = { path = \"../helper\", provider = \"cargo\" }", "helper"),
    ];
    for (entry, alias) in cases {
        write_app(&app, entry, &format!("import {alias}\n\nfn main() {{}}\n"));
        // The self-hosted compiler reports E0305 as not yet ported.
        let (ok, text) = check(stage0(), &app);
        let expected = format!("error[E0305]: no direct dependency alias `{alias}`");
        assert!(!ok && text.contains(&expected), "stage0, `{entry}`: {text}");
        let (ok, text) = check(self_hosted(), &app);
        assert!(
            !ok && text.contains("E0305 for an unknown dependency alias"),
            "self-hosted, `{entry}`: {text}"
        );
    }
}

/// Entries stage0 rejects. The self-hosted compiler reads a provider entry
/// less thoroughly, but accepts none of these: each is `not yet ported`.
const REJECTED: [&str; 19] = [
    "x = { provider = \"npm\", path = \"rust/glue\" }",
    "x = { provider = \"cargo\" }",
    "x = { provider = \"cargo\", path = \"rust/glue\", package = \"memchr\" }",
    "x = { provider = \"cargo\", path = \"rust/glue\", version = \"1\" }",
    // A registry package with no version is not pinned to anything.
    "x = { provider = \"cargo\", package = \"memchr\" }",
    "x = { provider = \"cargo\", path = \"rust/glue\", git = \"u\" }",
    "x = { provider = \"cargo\", path = \"a\", path = \"b\" }",
    "x = { provider = \"cargo\", provider = \"cargo\", path = \"a\" }",
    "x = { provider = \"cargo\", path = \"\" }",
    "x = { provider = [\"cargo\"], path = \"a\" }",
    "x = { provider = \"cargo\", path = \"a\", features = \"std\" }",
    "x = { provider = \"cargo\", path = \"a\", features = [1] }",
    // A longer key that starts with `provider` is not that key.
    "x = { providers = \"cargo\", path = \"rust/glue\" }",
    "x = { provider = \"cargo\", path = \"rust/glue\"",
    "x = { provider = \"cargo\", path = \"a\", }",
    "x = { provider = \"cargo\", path = \"a\" } extra",
    // One alias for two dependencies, in either order and of either kind.
    "helper = { path = \"../helper\" }\nhelper = { provider = \"cargo\", path = \"rust/glue\" }",
    "helper = { provider = \"cargo\", path = \"rust/glue\" }\nhelper = { path = \"../helper\" }",
    "x = { provider = \"cargo\", path = \"a\" }\nx = { provider = \"cargo\", path = \"b\" }",
];

#[test]
fn the_self_hosted_compiler_accepts_no_provider_entry_stage0_rejects() {
    let app = package("provider-rejected");
    for entry in REJECTED {
        write_app(&app, entry, "fn main() {}\n");
        let (ok, text) = check(stage0(), &app);
        assert!(!ok && text.contains("error[E0203]"), "stage0, `{entry}`: {text}");
        let (ok, text) = check(self_hosted(), &app);
        assert!(
            !ok && text.contains("not yet ported: this manifest entry"),
            "self-hosted, `{entry}`: {text}"
        );
    }
}

/// Two things stage0 reads in a provider entry that the self-hosted
/// compiler's line reader does not: an array over several lines, and a
/// string with an escape. It reports them as not yet ported.
#[test]
fn the_self_hosted_compiler_reports_what_it_does_not_read() {
    let app = package("provider-not-ported");
    let entries = [
        "glue = { provider = \"cargo\", path = \"rust/glue\", features = [\n    \"std\",\n] }",
        "glue = { provider = \"cargo\", path = \"rust\\u002fglue\" }",
    ];
    for entry in entries {
        write_app(&app, entry, "fn main() {}\n");
        let (ok, text) = check(stage0(), &app);
        assert!(ok, "stage0, `{entry}`: {text}");
        let (ok, text) = check(self_hosted(), &app);
        assert!(
            !ok && text.contains("not yet ported: this manifest entry"),
            "self-hosted, `{entry}`: {text}"
        );
    }
}

/// A path dependency whose line mentions `provider`, in its directory or
/// its alias, without having that key is still a path dependency in both
/// compilers.
#[test]
fn a_path_dependency_that_mentions_provider_is_a_path_dependency() {
    let app = package("provider-mentioned");
    std::fs::create_dir_all(app.join("provider_dir/src")).unwrap();
    std::fs::write(
        app.join("provider_dir/andlang.toml"),
        "[package]\nname = \"inner\"\nversion = \"0.1.0\"\nedition = \"2027\"\n",
    )
    .unwrap();
    std::fs::write(app.join("provider_dir/src/lib.and"), "pub fn two() -> i32 { 2 }\n").unwrap();
    let cases = [
        ("inner = { path = \"provider_dir\" }", "inner"),
        ("provider_x = { path = \"../helper\" }", "provider_x"),
    ];
    for (entry, alias) in cases {
        write_app(
            &app,
            entry,
            &format!("import {alias}\n\nfn main() {{\n    println(\"{{{alias}.two()}}\")\n}}\n"),
        );
        for (who, compiler) in [("stage0", stage0()), ("self-hosted", self_hosted())] {
            let out = run(compiler, &["run", "--error-format=short", "."], &app);
            assert!(out.status.success(), "{who}, `{entry}`: {}", String::from_utf8_lossy(&out.stderr));
            assert_eq!(String::from_utf8_lossy(&out.stdout), "2\n", "{who}, `{entry}`");
        }
    }
}
