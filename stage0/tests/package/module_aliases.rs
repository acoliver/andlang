use super::{cli_command, cli_run, manifest, Fixture};

fn app() -> Fixture {
    let f = Fixture::new();
    f.write("app/andlang.toml", manifest("app", "[dependencies]\nhelper = { path = \"../helper\" }\n"));
    f.write("helper/andlang.toml", manifest("library", ""));
    f
}

#[test]
fn same_package_aliases_use_declaration_scope_and_allow_local_shadowing() {
    let f = app();
    f.write(
        "app/src/main.and",
        r#"import self.nested.helpers; import self.local as util
import self.local as std
import self.local as T
fn make[T: Default]() -> T { T.default() }
fn main() {
    const (answer, other) = helpers.answer[i32](40)
    println("{answer} {other} {util.number()} {std.number()} {make[i32]()}")
    const helpers: i64? = .Some(43)
    println("{helpers.unwrap()}")
    const std: i64? = .Some(44)
    println("{std.unwrap()}")
}
"#,
    );
    f.write("app/src/local.and", "pkg fn number() -> i32 { 1 }\n");
    f.write(
        "app/src/nested/helpers.and",
        "import self.other as util\npkg fn answer[T](take x: T) -> (T, i32) { (x, util.number()) }\n",
    );
    f.write("app/src/other.and", "pkg fn number() -> i32 { 2 }\n");
    let output = cli_run(&f);
    assert!(output.status.success(), "{}", String::from_utf8_lossy(&output.stderr));
    assert_eq!(output.stdout, b"40 2 1 1 0\n43\n44\n");
}

#[test]
fn direct_dependency_aliases_can_name_the_library_root_or_a_nested_module() {
    let f = app();
    f.write("helper/src/lib.and", "import self.nested.math as m\npub fn answer() -> i32 { m.number() }\n");
    f.write("helper/src/nested/math.and", "pub fn number() -> i32 { 42 }\n");
    f.write(
        "app/src/main.and",
        r#"import helper
import helper.lib as h
import helper.nested.math
fn main() { println("{helper.answer()} {h.answer()} {math.number()}"); }
"#,
    );
    let output = cli_run(&f);
    assert!(output.status.success(), "{}", String::from_utf8_lossy(&output.stderr));
    assert_eq!(output.stdout, b"42 42 42\n");
}

#[test]
fn qualified_calls_report_visibility_and_missing_members_at_use_sites() {
    let f = app();
    f.write("app/src/helpers.and", "fn hidden() {}\npkg fn package_only() {}\n");
    f.write("helper/src/lib.and", "import self.extra.{visible}\nfn hidden() {}\npkg fn package_only() {}\n");
    f.write("helper/src/extra.and", "pub fn visible() {}\n");
    f.write(
        "app/src/main.and",
        "import self.helpers\nimport helper.lib as h\nfn main() {\n    helpers.hidden();\n    h.hidden();\n    h.package_only();\n    h.missing();\n    h.visible();\n}\n",
    );
    let output = cli_command(&f, "check");
    let stderr = String::from_utf8(output.stderr).unwrap();
    assert!(!output.status.success(), "{stderr}");
    for at in ["4:13", "5:7", "6:7"] {
        assert!(stderr.contains(&format!("src/main.and:{at}: error[E0306]")), "{stderr}");
    }
    for at in ["7:7", "8:7"] {
        assert!(stderr.contains(&format!("src/main.and:{at}: error[E0305]")), "{stderr}");
    }
}

#[test]
fn module_alias_collisions_share_the_import_namespace() {
    let f = app();
    f.write("app/src/helpers.and", "pub fn answer() {}\n");
    f.write("helper/src/lib.and", "pub fn answer() {}\n");
    for (program, at) in [
        ("import self.helpers\nimport helper.lib as helpers\nfn main() {}\n", "2:22"),
        ("import self.helpers\nimport helper.lib.{answer as helpers}\nfn main() {}\n", "2:20"),
        ("import helper.lib.{answer as helpers}\nimport self.helpers\nfn main() {}\n", "2:13"),
        ("import self.helpers\nfn helpers() {}\nfn main() {}\n", "1:13"),
    ] {
        f.write("app/src/main.and", program);
        let output = cli_command(&f, "check");
        let stderr = String::from_utf8(output.stderr).unwrap();
        assert!(!output.status.success(), "{stderr}");
        assert!(stderr.contains(&format!("src/main.and:{at}: error[E0303]")), "{stderr}");
        assert!(stderr.contains("`helpers`"), "{stderr}");
    }
}

#[test]
fn a_module_alias_does_not_fall_back_to_an_intrinsic_path() {
    let f = app();
    f.write("app/src/helpers.and", "pub fn answer() {}\n");
    f.write("app/src/main.and", "import self.helpers as std\nfn main() { std.process.exit(0); }\n");
    let output = cli_command(&f, "check");
    let stderr = String::from_utf8(output.stderr).unwrap();
    assert!(!output.status.success(), "{stderr}");
    assert!(stderr.contains("src/main.and:2:17: error[E0305]"), "{stderr}");
    assert!(stderr.contains("no item named `process` in module `helpers`"), "{stderr}");
}

#[test]
fn module_aliases_are_only_supported_for_qualified_calls() {
    let f = app();
    f.write("app/src/helpers.and", "pub fn answer() -> i32 { 42 }\n");
    for (statement, code, message) in [
        ("const x = helpers", "E0401", "is a module, not a value"),
        ("const x = helpers.answer", "E0200", "module functions are only supported in calls"),
        ("const x: entry.Token = Token(42)", "E0200", "does not support types qualified by a module"),
        ("entry.Token(42)", "E0200", "only supports qualified calls to Andlang functions"),
    ] {
        f.write(
            "app/src/main.and",
            format!("import self.helpers\nimport self.main as entry\nstruct Token(i32)\nfn main() {{ {statement}; }}\n"),
        );
        let output = cli_command(&f, "check");
        let stderr = String::from_utf8(output.stderr).unwrap();
        assert!(!output.status.success(), "{stderr}");
        assert!(stderr.contains(&format!("error[{code}]")) && stderr.contains(message), "{stderr}");
    }
}
