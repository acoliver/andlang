//! Tests of the manifest parser (`manifest.rs`), in their own file to keep
//! that one under the file size limit.

use super::{parse_manifest, Manifest, PackageKind};

const EXAMPLE: &str = "[package]\nname = \"jsonfast\"\nversion = \"0.1.0\"\nedition = \"2027\"\nkind = [\"lib\", \"bin\"]\n\n[dependencies]\nutf8tools = { path = \"../tools\" }\n";

fn error(source: &str) -> String {
    parse_manifest(source).unwrap_err().to_string()
}

fn minimal() -> &'static str {
    "[package]\nname = \"sample\"\nversion = \"1.2.3\"\nedition = \"2027\"\n"
}

#[test]
fn parses_documented_package_and_path_dependency() {
    let parsed = parse_manifest(EXAMPLE).unwrap();
    assert_eq!(
        parsed,
        Manifest {
            package: super::PackageMetadata {
                name: "jsonfast".into(),
                version: "0.1.0".into(),
                edition: "2027".into(),
                kind: Some(vec![PackageKind::Library, PackageKind::Binary]),
            },
            dependencies: vec![super::PathDependency { name: "utf8tools".into(), path: "../tools".into() }],
            providers: Vec::new(),
        }
    );
}

#[test]
fn supports_quoted_delimiters_comments_crlf_and_multiline_kind_arrays() {
    let source = concat!(
        "# a comment with = and [brackets]\r\n",
        "[package] # table comment\r\n",
        "name = \"hash#equals=\" # outside string\r\n",
        "version = \"1=2#3\"\r\n",
        "edition = \"20#27\"\r\n",
        "kind = [\r\n # one kind\r\n \"bin\", \"lib\",\r\n]\r\n",
        "[dependencies]\r\n",
        "dep = { path = \"../dir/#part=1\" } # path comment\r\n",
    );
    let parsed = parse_manifest(source).unwrap();
    assert_eq!(parsed.package.name, "hash#equals=");
    assert_eq!(parsed.package.version, "1=2#3");
    assert_eq!(parsed.dependencies[0].path, "../dir/#part=1");
    assert_eq!(parsed.package.kind, Some(vec![PackageKind::Binary, PackageKind::Library]));
}

#[test]
fn parses_basic_string_escapes_and_unicode() {
    let source =
        concat!("[package]\nname = \"a\\tb\\u0023c\"\n", "version = \"1\\\\2\"\nedition = \"2027\"\n",);
    let parsed = parse_manifest(source).unwrap();
    assert_eq!(parsed.package.name, "a\tb#c");
    assert_eq!(parsed.package.version, "1\\2");
}

#[test]
fn kind_is_optional_and_dependency_table_may_be_empty() {
    let parsed = parse_manifest(&format!("{}\n[dependencies]\n", minimal())).unwrap();
    assert_eq!(parsed.package.kind, None);
    assert!(parsed.dependencies.is_empty());
}

#[test]
fn rejects_unknown_tables_keys_and_git_dependencies() {
    assert!(error(&format!("{}\n[c]\nheaders = []\n", minimal())).contains("unsupported table `[c]`"));
    assert!(error(&format!("{}unknown = 1\n", minimal())).contains("unsupported [package] key `unknown`"));
    assert!(error(&format!(
        "{}\n[dependencies]\nremote = {{ git = \"https://example.test/x\" }}\n",
        minimal()
    ))
    .contains("git dependencies are not supported"));
    assert!(error(&format!("{}\n[dependencies]\nversioned = \"1.0\"\n", minimal()))
        .contains("unsupported dependency form"));
}

#[test]
fn records_provider_dependencies_without_resolving_them() {
    let parsed = parse_manifest(&format!(
            "{}\n[dependencies]\nglue = {{ provider = \"cargo\", path = \"rust/glue\" }}\nsearch = {{ provider = \"cargo\", package = \"memchr\", version = \"2\", features = [\"std\"], import = [\"memchr\"] }}\nlocal = {{ path = \"../local\" }}\n",
            minimal()
        ))
        .unwrap();
    assert_eq!(parsed.dependencies.len(), 1);
    assert_eq!(parsed.providers.len(), 2);
    assert_eq!(parsed.providers[0].path.as_deref(), Some("rust/glue"));
    assert_eq!(parsed.providers[1].package.as_deref(), Some("memchr"));
    assert_eq!(parsed.providers[1].version.as_deref(), Some("2"));
    assert_eq!(parsed.providers[1].features, vec!["std".to_string()]);
    assert_eq!(parsed.providers[1].import, vec!["memchr".to_string()]);
}

#[test]
fn a_provider_key_is_recognised_in_any_position() {
    let parse = |entry: &str| parse_manifest(&format!("{}\n[dependencies]\n{entry}\n", minimal())).unwrap();
    let last = parse("x = { path = \"a\", provider = \"cargo\" }");
    assert!(last.dependencies.is_empty());
    assert_eq!(last.providers[0].path.as_deref(), Some("a"));
    let after_arrays = parse(
        "x = { features = [\"std\"], import = [], package = \"m\", version = \"1\", provider = \"cargo\" }",
    );
    assert_eq!(after_arrays.providers[0].package.as_deref(), Some("m"));
    assert_eq!(after_arrays.providers[0].features, vec!["std".to_string()]);
    // The word inside a value is not the key.
    let value = parse("x = { path = \"a, provider = b\" }");
    assert!(value.providers.is_empty());
    assert_eq!(value.dependencies[0].path, "a, provider = b");
    // Nor is a longer key that starts with it.
    let deps = |entry: &str| error(&format!("{}\n[dependencies]\n{entry}\n", minimal()));
    assert!(deps("x = { providers = \"cargo\", path = \"a\" }")
        .contains("unsupported dependency key `providers`"));
    assert!(deps("x = { path = \"a\", providers = \"cargo\" }")
        .contains("unsupported dependency key `providers`"));
}

#[test]
fn reads_past_a_workspace_table_and_a_byte_order_mark() {
    let parsed = parse_manifest(&format!(
            "\u{feff}[workspace]\nmembers = [\n    \"a\", # one\n    \"tools/*\",\n]\nresolver = 2\nshared = {{ edition = \"2027\", strict = true }}\n\n{}\n[dependencies]\nlocal = {{ path = \"../local\" }}\n",
            minimal()
        ))
        .unwrap();
    assert_eq!(parsed.package.name, "sample");
    assert_eq!(parsed.dependencies.len(), 1);
    // A workspace table does not make a package.
    assert!(error("[workspace]\nmembers = [\"a\"]\n").contains("missing required [package] table"));
    assert!(
        error(&format!("{}[workspace]\n[workspace]\n", minimal())).contains("duplicate [workspace] table")
    );
    assert!(error(&format!("{}[workspace]\nmembers = [\"a\"\n", minimal())).contains("expected `,` or `]`"));
    assert!(error(&format!("{}[workspace]\nmembers =\n", minimal())).contains("expected a value"));
    // The mark is ignored only at the start.
    assert!(error(&format!("{}\u{feff}\n", minimal())).contains("expected a bare key"));
}

#[test]
fn records_generate_dependencies_beside_the_others() {
    let parsed = parse_manifest(&format!(
        "{}\n[dependencies]\ntables = {{ provider = \"generate\", path = \"gen/tables\" }}\n\
         local = {{ path = \"../local\" }}\n",
        minimal()
    ))
    .unwrap();
    assert_eq!(parsed.providers.len(), 1);
    let tables = &parsed.providers[0];
    assert!(tables.is_generate());
    assert_eq!(tables.name, "tables");
    assert_eq!(tables.path.as_deref(), Some("gen/tables"));
    assert_eq!(parsed.dependencies.len(), 1);
    // `provider` may be written after `path`, as for a cargo dependency.
    let last = parse_manifest(&format!(
        "{}\n[dependencies]\ntables = {{ path = \"gen/tables\", provider = \"generate\" }}\n",
        minimal()
    ))
    .unwrap();
    assert!(last.providers[0].is_generate());
    assert_eq!(last.providers[0].path.as_deref(), Some("gen/tables"));
}

#[test]
fn rejects_malformed_generate_dependencies() {
    let deps = |entry: &str| error(&format!("{}\n[dependencies]\n{entry}\n", minimal()));
    assert!(deps("x = { provider = \"generate\" }").contains("needs `path`"));
    assert!(deps("x = { provider = \"generate\", path = \"a\", package = \"b\" }")
        .contains("takes `provider` and `path`"));
    assert!(deps("x = { provider = \"generate\", path = \"a\", version = \"1\" }")
        .contains("takes `provider` and `path`"));
    assert!(deps("x = { provider = \"generate\", path = \"a\", features = [\"std\"] }")
        .contains("takes `provider` and `path`"));
    assert!(deps("x = { provider = \"generate\", path = \"a\", git = \"b\" }")
        .contains("unsupported dependency key `git`"));
    // A present but empty Cargo-only array is still an extra key.
    for key in ["features", "import"] {
        assert!(deps(&format!("x = {{ {key} = [], path = \"a\", provider = \"generate\" }}"))
            .contains("takes `provider` and `path`"));
    }
    assert!(deps("x = { provider = \"generate\", path = \"\" }").contains("`path` must not be empty"));
    // The duplicate-alias and duplicate-key rules are provider-independent.
    let duplicate = error(&format!(
        "{}\n[dependencies]\nx = {{ path = \"a\" }}\nx = {{ provider = \"generate\", path = \"b\" }}\n",
        minimal()
    ));
    assert!(duplicate.contains("duplicate dependency `x`"));
    let source = format!(
        "{}\n[dependencies]\nx = {{ provider = \"generate\", path = \"a\", path = \"b\" }}\n",
        minimal()
    );
    assert!(error(&source).contains("duplicate dependency key `path`"));
}

#[test]
fn rejects_malformed_provider_dependencies() {
    let deps = |entry: &str| error(&format!("{}\n[dependencies]\n{entry}\n", minimal()));
    assert!(deps("x = { provider = \"npm\", path = \"a\" }").contains("unsupported provider `npm`"));
    assert!(deps("x = { provider = \"cargo\" }").contains("needs `path` or `package`"));
    assert!(deps("x = { provider = \"cargo\", path = \"a\", package = \"b\" }").contains("not both"));
    assert!(deps("x = { provider = \"cargo\", package = \"b\" }").contains("needs a `version`"));
    assert!(deps("x = { provider = \"cargo\", path = \"a\", version = \"1\" }").contains("`version` applies"));
    assert!(deps("x = { provider = \"cargo\", path = \"a\", git = \"b\" }")
        .contains("unsupported dependency key `git`"));
    assert!(deps("x = { provider = \"cargo\", path = \"a\", path = \"b\" }")
        .contains("duplicate dependency key `path`"));
    assert!(error(&format!(
        "{}\n[dependencies]\nx = {{ path = \"a\" }}\nx = {{ provider = \"cargo\", path = \"b\" }}\n",
        minimal()
    ))
    .contains("duplicate dependency `x`"));
}

#[test]
fn rejects_duplicate_tables_keys_and_dependencies() {
    assert!(error(&format!("{}[package]\n", minimal())).contains("duplicate [package] table"));
    assert!(error(&format!("{}name = \"again\"\n", minimal())).contains("duplicate package key `name`"));
    assert!(error(&format!(
        "{}\n[dependencies]\none = {{ path = \"a\" }}\none = {{ path = \"b\" }}\n",
        minimal()
    ))
    .contains("duplicate dependency `one`"));
    assert!(error(&format!("{}\n[dependencies]\none = {{ path = \"a\", path = \"b\" }}\n", minimal()))
        .contains("duplicate dependency key `path`"));
}

#[test]
fn rejects_malformed_and_trailing_input() {
    for (source, expected) in [
        ("[package\n", "expected `]`"),
        ("[package]\nname \"x\"\n", "expected `=`"),
        ("[package]\nname = \"x\" extra\n", "trailing input"),
        ("[package]\nname = \"x\" = 2\n", "trailing input"),
        ("[package]\nname = \"x\n", "newline in basic string"),
        ("[package]\nname = \"x\\q\"\n", "unsupported string escape"),
        ("[package]\nname = \"x\"\nversion = [1]\n", "expected a double-quoted string"),
    ] {
        assert!(error(source).contains(expected), "source {source:?}: {}", error(source));
    }
}

#[test]
fn rejects_missing_required_fields_and_bad_kind_values() {
    assert!(error("").contains("missing required [package] table"));
    assert!(error("[package]\nname = \"x\"\n").contains("missing required `package.version`"));
    assert!(error(&format!("{}kind = \"lib\"\n", minimal())).contains("expected an array"));
    assert!(error(&format!("{}kind = [\"dylib\"]\n", minimal())).contains("unsupported package kind"));
    assert!(error(&format!("{}kind = []\n", minimal())).contains("must contain at least one"));
    assert!(error(&format!("{}kind = [\"bin\", \"bin\"]\n", minimal())).contains("duplicate package kind"));
}

#[test]
fn rejects_invalid_path_tables_and_reports_source_location() {
    for (table, expected) in [
        ("dep = { }", "expected a bare key"),
        ("dep = { path = \"\" }", "path` must not be empty"),
        ("dep = { path = \"x\", other = 1 }", "unsupported dependency key"),
        ("dep = { path = \"x\"", "expected `}`"),
    ] {
        let source = format!("{}\n[dependencies]\n{table}\n", minimal());
        assert!(error(&source).contains(expected), "{}", error(&source));
    }
    let source = "[package]\nname = 7\n";
    let parsed_error = parse_manifest(source).unwrap_err();
    assert_eq!((parsed_error.line, parsed_error.column), (2, 8));
    assert!(parsed_error.message.contains("double-quoted string"));
}
