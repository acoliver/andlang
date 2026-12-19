//! Patterns and conditions: guards, `is` tests right of `&&`, pattern bindings.

use super::pins;

/// Match guards whose `is` tests bind (oc_guard, batch 36): the body is also
/// reached from a failed guard, where each name the leftmost test binds is
/// given a placeholder of its shape. Allowed for copies and parts of a fresh
/// value with no view; a moving test, alternatives that bind, a binding that
/// borrows a place or a view, and any binding right of `&&` (E0510 in the
/// checker) are refused.
#[test]
fn guard_bindings() {
    pins(&[
        ("b36_t_guard_binds_copy_call", "copy enum E { A, B }\nfn g(x: i64) -> i64? { if x > 0 { Some(x) } else { None } }\nstruct S { n: i64 }\nimpl S {\n    fn f(self, e: E, x: i64) -> i64 {\n        match e {\n            .A if g(x) is Some(n) => n + self.n,\n            _ => 0,\n        }\n    }\n}\nfn main() { const s = S { n: 1 }; println(\"{s.f(E.A, 2)}\") }\n", "true", "valid", true, "S.f"),
        ("b36_t_guard_binds_copy_param_part", "copy enum K { L(u32), M }\nstruct C { k: K }\nfn h(id: u32) -> bool { id > 1 }\nstruct S { n: i64 }\nimpl S {\n    fn f(self, c: C, s: i64) -> i64 {\n        match s {\n            t if c.k is .L(id) && h(id) => t + id as i64,\n            _ => self.n,\n        }\n    }\n}\nfn main() { const s = S { n: 1 }; println(\"{s.f(C { k: K.L(2) }, 3)}\") }\n", "true", "valid", true, "S.f"),
        ("b36_t_guard_binds_owned_call", "copy enum E { A, B }\nfn mk() -> String? { Some(\"x\".to_string()) }\nstruct S { n: i64 }\nimpl S {\n    fn f(self, e: E) -> String {\n        match e {\n            .A if mk() is Some(s) => s,\n            _ => String.new(),\n        }\n    }\n}\nfn main() { const s = S { n: 1 }; println(s.f(E.A)) }\n", "true", "valid", true, "S.f"),
        ("b36_r_guard_binds_local_view", "copy enum E { A, B }\nstruct S { n: i64 }\nimpl S {\n    fn f(self, e: E) -> usize {\n        var v: str? = Some(\"ab\")\n        match e {\n            .A if v is Some(s) => {\n                v = None\n                s.len()\n            },\n            _ => 0,\n        }\n    }\n}\nfn main() { const s = S { n: 1 }; println(\"{s.f(E.A)}\") }\n", "refused", "refused", true, "S.f"),
        ("b36_r_guard_binds_ref_result", "copy enum E { A, B }\nstruct S { m: Map[i64, String] }\nimpl S {\n    fn f(self, e: E, k: i64) -> i64 {\n        match e {\n            .A if self.m.get(k) is Some(r) => r.len() as! i64,\n            _ => 0,\n        }\n    }\n}\nfn main() { const s = S { m: Map.new() }; println(\"{s.f(E.A, 1)}\") }\n", "refused", "refused", true, "S.f"),
        ("b36_r_guard_binds_right_of_and", "copy enum E { A, B }\nfn g(x: i64) -> i64? { if x > 0 { Some(x) } else { None } }\nfn mk() -> String? { Some(\"x\".to_string()) }\nfn eat(take s: String) -> usize { s.len() }\nstruct S { n: i64 }\nimpl S {\n    fn f(self, e: E, c: bool) -> i64 {\n        match e {\n            .A if c && g(3) is Some(x) => x,\n            _ => 0,\n        }\n    }\n}\nfn main() { const s = S { n: 1 }; println(\"{s.f(E.A, true)}\") }\n", "refused", "refused", false, "S.f"),
        ("b36_r_guard_binds_second_test", "copy enum E { A, B }\nfn g(x: i64) -> i64? { if x > 0 { Some(x) } else { None } }\nfn mk() -> String? { Some(\"x\".to_string()) }\nfn eat(take s: String) -> usize { s.len() }\nstruct S { n: i64 }\nimpl S {\n    fn f(self, e: E, c: bool) -> i64 {\n        match e {\n            .A if g(3) is Some(x) && g(4) is Some(y) => x + y,\n            _ => 0,\n        }\n    }\n}\nfn main() { const s = S { n: 1 }; println(\"{s.f(E.A, true)}\") }\n", "refused", "refused", false, "S.f"),
        ("b36_r_guard_owned_right_of_and", "copy enum E { A, B }\nfn g(x: i64) -> i64? { if x > 0 { Some(x) } else { None } }\nfn mk() -> String? { Some(\"x\".to_string()) }\nfn eat(take s: String) -> usize { s.len() }\nstruct S { n: i64 }\nimpl S {\n    fn f(self, e: E, c: bool) -> usize {\n        match e {\n            .A if c && mk() is Some(s) => eat(take s),\n            _ => 0,\n        }\n    }\n}\nfn main() { const s = S { n: 1 }; println(\"{s.f(E.A, true)}\") }\n", "refused", "refused", false, "S.f"),
        ("b36_t_guard_binds_left_of_and", "copy enum E { A, B }\nfn g(x: i64) -> i64? { if x > 0 { Some(x) } else { None } }\nfn mk() -> String? { Some(\"x\".to_string()) }\nfn eat(take s: String) -> usize { s.len() }\nstruct S { n: i64 }\nimpl S {\n    fn f(self, e: E, c: bool) -> usize {\n        match e {\n            .A if mk() is Some(s) && c => eat(take s),\n            _ => 0,\n        }\n    }\n}\nfn main() { const s = S { n: 1 }; println(\"{s.f(E.A, true)}\") }\n", "true", "valid", true, "S.f"),
        ("b36_r_guard_binds_alternatives", "copy enum E { A, B }\ncopy enum P { X(i64), Y(i64) }\nfn g(x: i64) -> P { if x > 0 { P.X(x) } else { P.Y(x) } }\nstruct S { n: i64 }\nimpl S {\n    fn f(self, e: E, x: i64) -> i64 {\n        match e {\n            .A if g(x) is .X(n) | .Y(n) => n,\n            _ => self.n,\n        }\n    }\n}\nfn main() { const s = S { n: 1 }; println(\"{s.f(E.A, 2)}\") }\n", "refused", "refused", true, "S.f"),
    ]);
}

/// An `is` test that binds a borrow on the right of `&&`
/// (oc_unwritten.written_before, batch 36) is built where nothing before it
/// writes the borrowed place: not the left operand, an earlier statement, or
/// an enclosing loop.
#[test]
fn borrow_right_of_and_written_only_later() {
    pins(&[
        ("b36_t_right_borrow_written_after", "enum T { Name(String), Num(i64) }\nstruct S { v: List[T], n: i64 }\nimpl S {\n    fn f(mut self) -> usize {\n        var r = 0\n        if !self.v.is_empty() && self.v[0] is .Name(s) {\n            r = s.len()\n        }\n        self.v.clear()\n        r\n    }\n}\nfn main() { var s = S { v: List.new(), n: 0 }; println(\"{s.f()}\") }\n", "true", "valid", true, "S.f"),
        ("b36_t_right_borrow_disjoint_write_before", "enum T { Name(String), Num(i64) }\nstruct S { v: List[T], n: i64 }\nimpl S {\n    fn f(mut self) -> usize {\n        self.n += 1\n        var r = 0\n        if !self.v.is_empty() && self.v[0] is .Name(s) {\n            r = s.len()\n        }\n        r\n    }\n}\nfn main() { var s = S { v: List.new(), n: 0 }; println(\"{s.f()}\") }\n", "true", "valid", true, "S.f"),
        ("b36_r_right_borrow_written_before", "enum T { Name(String), Num(i64) }\nstruct S { v: List[T], n: i64 }\nimpl S {\n    fn f(mut self) -> usize {\n        self.v.push(T.Num(1))\n        var r = 0\n        if !self.v.is_empty() && self.v[0] is .Name(s) {\n            r = s.len()\n        }\n        r\n    }\n}\nfn main() { var s = S { v: List.new(), n: 0 }; println(\"{s.f()}\") }\n", "refused", "refused", false, "S.f"),
        ("b36_r_right_borrow_written_left", "enum T { Name(String), Num(i64) }\nstruct S { v: List[T], n: i64 }\nimpl S {\n    fn clear_v(mut self) -> bool { self.v.clear(); true }\n    fn f(mut self) -> usize {\n        var r = 0\n        if self.clear_v() && self.v[0] is .Name(s) {\n            r = s.len()\n        }\n        r\n    }\n}\nfn main() { var s = S { v: List.new(), n: 0 }; println(\"{s.f()}\") }\n", "refused", "refused", false, "S.f"),
        ("b36_r_right_borrow_written_in_loop", "enum T { Name(String), Num(i64) }\nstruct S { v: List[T], n: i64 }\nimpl S {\n    fn f(mut self) -> usize {\n        var r = 0\n        for _ in 0..2 {\n            if !self.v.is_empty() && self.v[0] is .Name(s) {\n                r = s.len()\n            }\n            self.v.push(T.Num(1))\n        }\n        r\n    }\n}\nfn main() { var s = S { v: List.new(), n: 0 }; println(\"{s.f()}\") }\n", "refused", "refused", false, "S.f"),
    ]);
}

/// `oc_unwritten.rooted` (batch 46) follows `const` `ref` initializers,
/// shared protocol-loop items and non-moving pattern bindings back to their
/// borrowed places, so `c && x is .Pat(s)` is built when nothing before the
/// test writes them.
#[test]
fn right_of_and_through_ref_or_pattern() {
    pins(&[
        ("b46_t_right_of_and_const_ref_init", "enum K { A(String), B }\nstruct Node { k: K }\nstruct S { nodes: Arena[Node] }\nimpl S {\n    fn f(self, id: Id[Node], ok: bool) -> usize {\n        ref n = self.nodes.get(id)\n        if ok && n.k is .A(s) { return s.len() }\n        0\n    }\n}\nfn main() { const s = S { nodes: Arena.new() }; println(\"{s.nodes.len()}\") }\n", "true", "valid", true, "S.f"),
        ("b46_t_right_of_and_pattern_binding", "enum Inner { X(String), Y }\nenum Outer { Wrap(Inner), Empty }\nstruct S { o: Outer }\nimpl S {\n    fn f(self, ok: bool) -> usize {\n        if self.o is .Wrap(inn) {\n            if ok && inn is .X(s) { return s.len() }\n        }\n        0\n    }\n}\nfn main() { const s = S { o: Outer.Empty }; println(\"{s.f(true)}\") }\n", "true", "valid", true, "S.f"),
        ("b46_r_right_of_and_pattern_written_before", "enum Inner { X(String), Y }\nenum Outer { Wrap(Inner), Empty }\nstruct S { o: Outer }\nimpl S {\n    fn f(mut self, ok: bool) -> usize {\n        self.o = Outer.Empty\n        if self.o is .Wrap(inn) {\n            if ok && inn is .X(s) { return s.len() }\n        }\n        0\n    }\n}\nfn main() { var s = S { o: Outer.Empty }; println(\"{s.f(true)}\") }\n", "refused", "refused", false, "S.f"),
    ]);
}

/// A `const` pattern binding or `const ... else` reads a non-`take`
/// scrutinee without moving it when every name it binds is an owned copy
/// (oc_cond.commit_else, oc_match.destructure, batch 47). A `take`
/// scrutinee, or a pattern that binds a non-copy part, still moves.
#[test]
fn copy_only_pattern_does_not_move() {
    pins(&[
        ("b47_t_let_else_copy_from_loop_elem", "enum A { B(i64), C(String) }\nfn eat(take a: A) {}\nstruct S { xs: List[A] }\nimpl S {\n    fn f(self) -> i64 {\n        var sum: i64 = 0\n        for a in self.xs {\n            const .B(n) = a else { return 0 }\n            sum += n\n        }\n        sum\n    }\n}\nfn main() { const s = S { xs: List.new() }; println(\"{s.f()}\") }\n", "true", "valid", true, "S.f"),
        ("b47_t_destructure_copy_from_noncopy_tuple_elem", "struct S { ms: List[(String, u32)] }\nimpl S {\n    fn f(self) -> u32 {\n        var sum: u32 = 0\n        for (_, m) in self.ms { sum += m }\n        sum\n    }\n}\nfn main() { const s = S { ms: List.new() }; println(\"{s.f()}\") }\n", "true", "valid", true, "S.f"),
        ("b47_t_let_else_copy_then_take", "enum A { B(i64), C(String) }\nfn eat(take a: A) {}\nstruct S { n: i64 }\nimpl S {\n    fn f(self) -> i64 {\n        var a = A.B(1)\n        const .B(n) = a else { return 0 }\n        eat(take a)\n        n\n    }\n}\nfn main() { const s = S { n: 0 }; println(\"{s.f()}\") }\n", "true", "valid", true, "S.f"),
        ("b47_f_let_else_explicit_take_moves", "enum A { B(i64), C(String) }\nfn eat(take a: A) {}\nstruct S { n: i64 }\nimpl S {\n    fn f(self) -> i64 {\n        var a = A.B(1)\n        const .B(n) = take a else { return 0 }\n        eat(take a)\n        n\n    }\n}\nfn main() { const s = S { n: 0 }; println(\"{s.f()}\") }\n", "false", "rejected", false, "S.f"),
        ("b47_f_let_else_noncopy_binding_moves", "enum A { B(i64), C(String) }\nfn eat(take a: A) {}\nstruct S { n: i64 }\nimpl S {\n    fn f(self) -> usize {\n        var a = A.C(\"x\".to_string())\n        const .C(t) = a else { return 0 }\n        eat(take a)\n        t.len()\n    }\n}\nfn main() { const s = S { n: 0 }; println(\"{s.f()}\") }\n", "false", "rejected", false, "S.f"),
        ("b47_f_let_else_copy_after_move", "enum A { B(i64), C(String) }\nfn eat(take a: A) {}\nstruct S { n: i64 }\nimpl S {\n    fn f(self) -> i64 {\n        var a = A.B(1)\n        eat(take a)\n        const .B(n) = a else { return 0 }\n        n\n    }\n}\nfn main() { const s = S { n: 0 }; println(\"{s.f()}\") }\n", "false", "rejected", false, "S.f"),
    ]);
}
