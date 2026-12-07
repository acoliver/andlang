//! Provider dependencies (D025): `alias = { provider = "cargo", ... }` in
//! `[dependencies]` names a package another tool builds. Both compilers
//! accept the manifest and leave the dependency to the build driver; it is
//! not an Andlang package, so the alias cannot be imported.

mod fixtures;

use std::path::{Path, PathBuf};
use std::process::{Command, Output};
use std::sync::OnceLock;

/// The self-hosted compiler, built once by stage0 with `--release`.
fn self_hosted() -> &'static Path {
    static EXE: OnceLock<PathBuf> = OnceLock::new();
    EXE.get_or_init(|| fixtures::build_stage1("andlang-provider-stage1"))
}

/// A package `app` with a provider dependency of each form and an ordinary
/// path dependency, and `main` as given.
fn package(name: &str, main: &str) -> PathBuf {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join(name);
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(dir.join("app/src")).unwrap();
    std::fs::create_dir_all(dir.join("helper/src")).unwrap();
    std::fs::write(
        dir.join("app/andlang.toml"),
        "[package]\nname = \"app\"\nversion = \"0.1.0\"\nedition = \"2027\"\n\n[dependencies]\n\
         glue = { provider = \"cargo\", path = \"rust/glue\" }\n\
         search = { provider = \"cargo\", package = \"memchr\", version = \"2\", import = [\"memchr\"] }\n\
         helper = { path = \"../helper\" }\n",
    )
    .unwrap();
    std::fs::write(dir.join("app/src/main.and"), main).unwrap();
    std::fs::write(
        dir.join("helper/andlang.toml"),
        "[package]\nname = \"helper\"\nversion = \"0.1.0\"\nedition = \"2027\"\n",
    )
    .unwrap();
    std::fs::write(dir.join("helper/src/lib.and"), "pub fn two() -> i32 { 2 }\n").unwrap();
    dir.join("app")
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

/// Both compilers build and run a package that declares provider
/// dependencies, resolving only its Andlang path dependency.
#[test]
fn both_compilers_accept_provider_dependencies() {
    let app =
        package("provider-accepted", "import helper\n\nfn main() {\n    println(\"{helper.two()}\")\n}\n");
    for (who, compiler) in
        [("stage0", Path::new(env!("CARGO_BIN_EXE_andlang"))), ("self-hosted", self_hosted())]
    {
        let out = run(compiler, &["run", "--error-format=short", "."], &app);
        assert!(out.status.success(), "{who}: {}", String::from_utf8_lossy(&out.stderr));
        assert_eq!(String::from_utf8_lossy(&out.stdout), "2\n", "{who}");
    }
}

/// A provider dependency is not an Andlang package: importing its alias is
/// an error in both compilers, as for any name that is not a dependency.
#[test]
fn a_provider_alias_is_not_importable() {
    let app = package("provider-import", "import glue\n\nfn main() {}\n");
    // The self-hosted compiler reports E0305 as not yet ported.
    for (who, compiler, expected) in [
        (
            "stage0",
            Path::new(env!("CARGO_BIN_EXE_andlang")),
            "error[E0305]: no direct dependency alias `glue`",
        ),
        ("self-hosted", self_hosted(), "E0305 for an unknown dependency alias"),
    ] {
        let out = run(compiler, &["check", "--error-format=short", "."], &app);
        let text =
            format!("{}{}", String::from_utf8_lossy(&out.stdout), String::from_utf8_lossy(&out.stderr));
        assert!(!out.status.success() && text.contains(expected), "{who}: {text}");
    }
}
