//! Generic definitions the program has no instance of at `String`
//! (oc_string): the candidate makes that instance itself to check them.
use super::{check, oc, verdict};

const F: &str = "struct P { s: String }
fn same[T](a: T, b: T) -> i64 { 0 }
fn f[T](take x0: T, c: bool) -> List[T] {
    var x = take x0
    var out = List[T].new()
    BODY
    out
}
fn main() { CALL }
";

/// Never called, called only at a copy type, and only at a struct.
const CALLS: [(&str, &str); 3] = [
    ("never", "println(\"a\")"),
    ("copy", "const a = f(1, true); println(\"{a.len()}\")"),
    ("struct", "const a = f(P { s: \"s\".to_string() }, true); println(\"{a.len()}\")"),
];

#[test]
fn a_definition_is_checked_however_it_is_called() {
    for (name, body, want) in [
        ("push_good", "out.push(take x)", "true"),
        ("push_bad", "out.push(take x)\n    out.push(take x)", "false"),
        ("loop_good", "for i in 0..2 { same(x, x) }", "true"),
        ("loop_bad", "for i in 0..2 { out.push(take x) }", "false"),
        ("ref_good", "out.push(take x)\n    ref r = out[0]\n    same(r, r)\n    out.clear()", "true"),
        ("ref_bad", "out.push(take x)\n    ref r = out[0]\n    out.clear()\n    same(r, r)", "false"),
    ] {
        for (called, call) in CALLS {
            let name = format!("generic_{name}_{called}");
            let out = oc(&name, &F.replace("BODY", body).replace("CALL", call));
            assert_eq!(verdict(&out), want, "{name}: {}", String::from_utf8_lossy(&out.stderr));
            assert_eq!(check(&name).status.success(), want == "true", "{name}: check disagrees");
        }
    }
}

/// A bound `String` does not meet: the instance is at an opaque type.
#[test]
fn a_definition_with_a_trait_of_the_program_is_checked() {
    let name = "generic_own_trait";
    let source = "trait Shape { fn area(self) -> i64 }\nstruct Q { n: i64 }\nimpl Shape for Q { fn area(self) -> i64 { self.n } }\nfn total[T: Shape](a: T) -> i64 { a.area() }\nfn main() { const n = total(Q { n: 2 }); println(\"{n}\") }\n";
    let out = oc(name, source);
    assert_eq!(verdict(&out), "true", "{}", String::from_utf8_lossy(&out.stderr));
    assert!(check(name).status.success(), "check rejects it");
}

/// A definition that calls itself at a larger type has instances that
/// never end, so none can be made to check it (status 3).
#[test]
fn a_definition_with_no_last_instance_is_refused() {
    let name = "generic_larger_type";
    let source = "fn grow[T](n: i64, take x: T) -> i64 {\n    if n == 0 { return 0 }\n    var xs = List[T].new()\n    xs.push(take x)\n    grow(n - 1, take xs)\n}\nfn main() { println(\"a\") }\n";
    let out = oc(name, source);
    let err = String::from_utf8_lossy(&out.stderr);
    assert_eq!(out.status.code(), Some(3), "{err}");
    assert!(err.contains("calls itself at ever larger types"), "{err}");
    assert!(check(name).status.success(), "check rejects it");
}
