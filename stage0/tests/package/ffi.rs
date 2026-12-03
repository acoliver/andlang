use super::Fixture;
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
    let output = Command::new(env!("CARGO_BIN_EXE_andlang"))
        .args(["run"])
        .arg(f.0.join("uselink.and"))
        .env("ANDLANG_CACHE_DIR", f.0.join("cache"))
        .env("LIBRARY_PATH", &f.0)
        .output()
        .unwrap();
    assert!(output.status.success(), "{}", String::from_utf8_lossy(&output.stderr));
    assert_eq!(output.stdout, b"13\n");
}
