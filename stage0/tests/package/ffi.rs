use super::{fixtures, Fixture};
use std::process::Command;

fn cc(f: &Fixture, args: &[&str]) {
    let cc = std::env::var("CC").unwrap_or_else(|_| "cc".into());
    let status = Command::new(cc).args(args).current_dir(&f.0).status().unwrap();
    assert!(status.success());
}

#[test]
fn link_attribute_links_a_static_library() {
    let f = Fixture::new();
    f.write("frob.c", "int frob(int x) { return x * 3 + 1; }\n");
    cc(&f, &["-c", "frob.c", "-o", "frob.o"]);
    let status = Command::new("ar").args(["rcs", "libfrob.a", "frob.o"]).current_dir(&f.0).status().unwrap();
    assert!(status.success());
    f.write(
        "uselink.and",
        "@link(\"frob\")\nextern \"C\" {\n    @safe fn frob(x: i32) -> i32\n}\nfn main() { println(\"{frob(4)}\") }\n",
    );
    let output = fixtures::compiler::selected_command()
        .args(["run"])
        .arg(f.0.join("uselink.and"))
        .env("ANDLANG_CACHE_DIR", f.0.join("cache"))
        .env("LIBRARY_PATH", &f.0)
        .output()
        .unwrap();
    assert!(output.status.success(), "{}", String::from_utf8_lossy(&output.stderr));
    assert_eq!(output.stdout, b"13\n");
}

/// The interop smoke test: C code calls a function exported with `@export`.
#[test]
fn c_code_calls_an_exported_function() {
    let f = Fixture::new();
    f.write(
        "glue.c",
        r#"#include <stdint.h>
int32_t andlang_add(int32_t a, int32_t b);
int32_t c_sum_with_andlang(int32_t n) {
    int32_t total = 0;
    for (int32_t i = 1; i <= n; i++) total = andlang_add(total, i);
    return total;
}
"#,
    );
    cc(&f, &["-c", "glue.c", "-o", "glue.o"]);
    let status = Command::new("ar").args(["rcs", "libglue.a", "glue.o"]).current_dir(&f.0).status().unwrap();
    assert!(status.success());
    f.write(
        "export.and",
        r#"@export("andlang_add")
pub extern "C" fn add(a: i32, b: i32) -> i32 { a + b }

@link("glue")
extern "C" {
    @safe fn c_sum_with_andlang(n: i32) -> i32
}

fn main() {
    println("{c_sum_with_andlang(10)} {add(2, 3)}")
}
"#,
    );
    let output = fixtures::compiler::selected_command()
        .args(["run"])
        .arg(f.0.join("export.and"))
        .env("ANDLANG_CACHE_DIR", f.0.join("cache"))
        .env("LIBRARY_PATH", &f.0)
        .output()
        .unwrap();
    assert!(output.status.success(), "{}", String::from_utf8_lossy(&output.stderr));
    assert_eq!(output.stdout, b"55 5\n");
}
