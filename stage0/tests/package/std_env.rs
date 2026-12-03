use super::{manifest, Fixture};

#[test]
fn env_args_and_get_reach_the_running_program() {
    let f = Fixture::new();
    f.write("app/andlang.toml", manifest("app", ""));
    f.write(
        "app/src/main.and",
        r#"import std.env
fn main() {
    const args = env.args()
    println("{args.len()} {args[0].len() > 0}")
    for i in 1..args.len() {
        println("[{args[i]}]")
    }
    const set = env.get("ANDLANG_ENV_TEST").unwrap_or(String.from("unset"))
    const unset = env.get("ANDLANG_ENV_TEST_UNSET").is_none()
    const malformed = env.get("A=B").is_none()
    println("{set} {unset} {malformed}")
}
"#,
    );
    let output = std::process::Command::new(env!("CARGO_BIN_EXE_andlang"))
        .args(["run"])
        .arg(f.0.join("app"))
        .args(["--", "one", "two words", ""])
        .env("ANDLANG_CACHE_DIR", f.0.join("cache"))
        .env("ANDLANG_ENV_TEST", "héllo")
        .env_remove("ANDLANG_ENV_TEST_UNSET")
        .output()
        .unwrap();
    assert!(output.status.success(), "{}", String::from_utf8_lossy(&output.stderr));
    assert_eq!(
        String::from_utf8(output.stdout).unwrap(),
        "4 true\n[one]\n[two words]\n[]\nhéllo true true\n"
    );
}
