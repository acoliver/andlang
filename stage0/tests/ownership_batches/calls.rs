//! Built-in and call results: plain temporaries, floats, static text, exit.

use super::pins;

/// A `str`-returning call may borrow a temporary whose type carries no view
/// and owns no storage (oc_view.beside, batch 38), such as a copy enum or an
/// integer; a temporary owning storage (`String`) is still refused.
#[test]
fn str_call_borrowing_plain_temporary() {
    pins(&[
        ("b38_t_str_call_plain_temp", "copy enum Kind { A, B }\nfn label(k: Kind) -> str { match k { .A => \"a\", .B => \"b\" } }\nstruct S { k: Kind }\nimpl S { fn f(self) -> usize { const s = label(self.k); s.len() } }\nfn main() { const s = S { k: Kind.A }; println(\"{s.f()}\") }\n", "true", "valid", true, "S.f"),
        ("b38_r_str_call_owned_temp", "fn view(s: String) -> str { s.as_str() }\nfn mk() -> String { \"hi\".to_string() }\nstruct S { n: i64 }\nimpl S { fn f(self) -> usize { const s = view(mk()); s.len() } }\nfn main() { const s = S { n: 0 }; println(\"{s.f()}\") }\n", "refused", "refused", false, "S.f"),
    ]);
}

/// `FloatCall` (oc_build.float_op, batch 39) evaluates its copy arguments
/// and returns an owned float.
#[test]
fn float_call() {
    pins(&[
        ("b39_t_float_call", "struct S { x: f64 }\nimpl S { fn f(self) -> bool { self.x.is_nan() || !self.x.is_finite() } }\nfn main() { const s = S { x: 1.0 }; println(\"{s.f()}\") }\n", "true", "valid", true, "S.f"),
    ]);
}

/// Returning a `str` from a call whose lent arguments all carry no storage
/// (oc_view.all_beside, batch 39) stands for static text; a local `str`
/// argument is refused.
#[test]
fn str_from_storage_free_arguments() {
    pins(&[
        ("b39_r_give_call_local_str", "fn id(s: str) -> str { s }\nstruct S { n: i64 }\nimpl S { fn f(self) -> str { const local = \"hi\".to_string(); id(local.as_str()) } }\nfn main() { const s = S { n: 0 }; println(\"{s.f()}\") }\n", "refused", "refused", false, "S.f"),
        ("b39_t_give_call_static_str", "copy enum K { A, B }\nfn base_name(k: K) -> str { match k { .A => \"a\", .B => \"b\" } }\nstruct S { k: K }\nimpl S { fn f(self) -> str { match self.k { .A => \"x\", _ => base_name(self.k) } } }\nfn main() { const s = S { k: K.B }; println(\"{s.f()}\") }\n", "true", "valid", true, "S.f"),
    ]);
}

/// `std.process.exit(code)` (oc_build, batch 40) evaluates `code` and ends
/// the path (`Op.Stop`).
#[test]
fn process_exit_ends_path() {
    pins(&[
        ("b40_t_process_exit", "struct S { n: i64 }\nimpl S {\n    fn f(self, fail: bool) -> i64 {\n        if fail { std.process.exit(1) }\n        self.n\n    }\n}\nfn main() { const s = S { n: 3 }; println(\"{s.f(false)}\") }\n", "true", "valid", true, "S.f"),
    ]);
}
