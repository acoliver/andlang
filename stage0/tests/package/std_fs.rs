use super::{cli_run, fixtures, manifest, Fixture};

#[test]
fn read_to_string_returns_contents_or_an_io_error_with_the_os_code() {
    let f = Fixture::new();
    f.write("app/andlang.toml", manifest("app", ""));
    f.write("app/ok.txt", "hello\nworld\n");
    f.write("app/empty.txt", "");
    f.write("app/bad.txt", [b'a', 0xff, b'b']);
    f.write(
        "app/src/main.and",
        r#"import std.fs
import std.io.{Error as IoError}
fn show(path: str) {
    match fs.read_to_string(path) {
        Ok(text) => println("ok {text.len()} {text.starts_with(EXPECTED)}"),
        Err(e) => println("err {e.code() != 0} {e}"),
    }
}
const EXPECTED: str = "hello\nworld\n"
fn code(e: IoError) -> i32 { e.code() }
fn main() {
    const dir = "{env_dir()}"
    show("{dir}/ok.txt")
    show("{dir}/empty.txt")
    show("{dir}/missing.txt")
    show("{dir}/bad.txt")
    match fs.read_to_string("{dir}/missing.txt") {
        Ok(_) => {},
        Err(e) => println("missing code {code(e)}"),
    }
}
"#
        .replace("{env_dir()}", &f.0.join("app").to_string_lossy()),
    );
    let output = cli_run(&f);
    let stdout = String::from_utf8(output.stdout).unwrap();
    assert!(output.status.success(), "{}", String::from_utf8_lossy(&output.stderr));
    let lines: Vec<&str> = stdout.lines().collect();
    assert_eq!(lines[0], "ok 12 true");
    assert_eq!(lines[1], "ok 0 false");
    assert!(lines[2].starts_with("err true ") && lines[2].ends_with("(os error 2)"), "{stdout}");
    // Invalid UTF-8 is EILSEQ, whose number differs between systems.
    assert!(lines[3].starts_with("err true ") && lines[3].contains("(os error "), "{stdout}");
    assert_eq!(lines[4], "missing code 2");
}

fn run_standalone(f: &Fixture, command: &str, file: &str) -> std::process::Output {
    fixtures::compiler::selected_command()
        .args([command, "--error-format=short"])
        .arg(f.0.join(file))
        .env("ANDLANG_CACHE_DIR", f.0.join("cache"))
        .output()
        .unwrap()
}

/// The Rust compiler only: for the standalone-import refusal, whose
/// located E0200 the self-hosted compiler has not ported (it reports
/// `not yet ported` instead).
fn run_standalone_rust(f: &Fixture, command: &str, file: &str) -> std::process::Output {
    std::process::Command::new(env!("CARGO_BIN_EXE_andlang"))
        .args([command, "--error-format=short"])
        .arg(f.0.join(file))
        .env("ANDLANG_CACHE_DIR", f.0.join("cache"))
        .output()
        .unwrap()
}

#[test]
fn a_standalone_file_can_import_standard_modules_but_not_its_own() {
    let f = Fixture::new();
    f.write("data.txt", "standalone\n");
    f.write(
        "tool.and",
        r#"import std.fs
import std.path.{extension}
fn main() {
    const name = "DIR/data.txt"
    match fs.read_to_string(name) {
        Ok(text) => {
            const ext = extension(name).unwrap_or("none")
            println("{ext} {text.len()}")
        },
        Err(e) => println("{e}"),
    }
    const empty: List[i32] = List.new()
    println("{empty[1]}")
}
"#
        .replace("DIR", &f.0.to_string_lossy()),
    );
    let output = run_standalone(&f, "run", "tool.and");
    assert_eq!(String::from_utf8_lossy(&output.stdout), "txt 11\n");
    // Panic locations still name a standalone file by its file name.
    let stderr = String::from_utf8_lossy(&output.stderr);
    assert!(stderr.contains("at tool.and:13:"), "{stderr}");

    f.write("own.and", "import self.helper.{x}\nfn main() {}\n");
    let output = run_standalone_rust(&f, "check", "own.and");
    let stderr = String::from_utf8(output.stderr).unwrap();
    assert!(!output.status.success());
    assert!(
        stderr.contains("own.and:1:8: error[E0200]: cannot import module `helper`: a standalone file"),
        "{stderr}"
    );
    assert_eq!(stderr.matches("error[").count(), 1, "{stderr}");
}
