//! Parameters and receivers: shared and `mut` parameter parts, two-phase
//! receivers.

use super::pins;

/// A two-phase `mut self` receiver that is a local's field path (oc_args
/// `fixed_receiver`, batch 33) stays pending while the arguments run and is
/// lent `mut` at the call, so an argument may use it, even lend it `mut`. An
/// indexed receiver is located first and stays reserved. A shared receiver is
/// still held across an argument that writes it (not yet).
#[test]
fn two_phase_field_receiver() {
    pins(&[
        ("b33_t_mut_receiver_mut_inner_call", "struct S { n: i64 }\nimpl S {\n    fn g(mut self) -> i64 { self.n += 1; self.n }\n    fn h(mut self, x: i64) -> i64 { self.n += x; self.n }\n    fn read(self, x: i64) -> i64 { self.n + x }\n}\nfn f(mut s: S) -> i64 { s.h(s.g()) }\nfn main() {}\n", "true", "valid", true, "f"),
        ("b33_t_mut_receiver_two_inner_calls", "struct S { n: i64 }\nimpl S {\n    fn g(mut self) -> i64 { self.n += 1; self.n }\n    fn h(mut self, x: i64) -> i64 { self.n += x; self.n }\n    fn read(self, x: i64) -> i64 { self.n + x }\n}\nfn f(mut s: S) -> i64 { s.h(s.g() + s.g()) }\nfn main() {}\n", "true", "valid", true, "f"),
        ("b33_t_field_receiver_mut_inner_call", "struct S { n: i64 }\nimpl S {\n    fn g(mut self) -> i64 { self.n += 1; self.n }\n    fn h(mut self, x: i64) -> i64 { self.n += x; self.n }\n    fn read(self, x: i64) -> i64 { self.n + x }\n}\nstruct W { s: S, m: i64 }\nfn f(mut w: W) -> i64 { w.s.h(w.s.g()) }\nfn main() {}\n", "true", "valid", true, "f"),
        ("b33_t_receiver_written_by_argument", "struct S { n: i64 }\nimpl S {\n    fn g(mut self) -> i64 { self.n += 1; self.n }\n    fn h(mut self, x: i64) -> i64 { self.n += x; self.n }\n    fn read(self, x: i64) -> i64 { self.n + x }\n}\nfn f(mut s: S) -> i64 { s.h({ s.n = 5; 1 }) }\nfn main() {}\n", "true", "valid", true, "f"),
        ("b33_f_indexed_receiver_reserved", "struct S { n: i64 }\nimpl S {\n    fn g(mut self) -> i64 { self.n += 1; self.n }\n    fn h(mut self, x: i64) -> i64 { self.n += x; self.n }\n    fn read(self, x: i64) -> i64 { self.n + x }\n}\nfn f(mut xs: List[S], i: usize) -> i64 { xs[i].h(xs[i].g()) }\nfn main() {}\n", "false", "rejected", true, "f"),
        ("b33_r_indexed_receiver_list_grows", "struct S { n: i64 }\nimpl S {\n    fn g(mut self) -> i64 { self.n += 1; self.n }\n    fn h(mut self, x: i64) -> i64 { self.n += x; self.n }\n    fn read(self, x: i64) -> i64 { self.n + x }\n}\nfn f(mut xs: List[S]) -> i64 { xs[0].h({ for k in 0..100 { xs.push(S { n: k }) }; 1 }) }\nfn main() {}\n", "refused", "refused", true, "f"),
        ("b33_f_shared_receiver_mut_inner_call", "struct S { n: i64 }\nimpl S {\n    fn g(mut self) -> i64 { self.n += 1; self.n }\n    fn h(mut self, x: i64) -> i64 { self.n += x; self.n }\n    fn read(self, x: i64) -> i64 { self.n + x }\n}\nfn f(mut s: S) -> i64 { s.read(s.g()) }\nfn main() {}\n", "false", "rejected", false, "f"),
    ]);
}

/// A `const` copy binding of a part of a parameter lent shared (oc_lent,
/// batch 34): nothing writes that part while the function runs, so a call
/// borrowing the binding borrows the part itself, and a `str` view the call
/// returns of it is a view of the parameter. A binding of a `mut` parameter's
/// part or of a local is still lent as a temporary copy and refused.
#[test]
fn copy_binding_of_shared_param_part() {
    pins(&[
        ("b34_t_copy_binding_view_tail", "copy enum I { A, B }\nimpl I { fn name(self) -> str { match self { .A => \"a\", .B => \"b\" } } }\ncopy enum T { Int(I), Bool }\nimpl T {\n    fn name(self) -> str {\n        match self {\n            .Int(t) => t.name(),\n            .Bool => \"bool\",\n        }\n    }\n}\nfn main() { const t = T.Int(I.A); println(t.name()) }\n", "true", "valid", true, "T.name"),
        ("b34_t_copy_binding_view_named", "copy enum I { A, B }\nimpl I { fn name(self) -> str { match self { .A => \"a\", .B => \"b\" } } }\ncopy enum T { Int(I), Bool }\nimpl T {\n    fn name(self) -> str {\n        match self {\n            .Int(t) => { const v = t.name(); v },\n            .Bool => \"bool\",\n        }\n    }\n}\nfn main() { const t = T.Int(I.A); println(t.name()) }\n", "true", "valid", true, "T.name"),
        ("b34_t_copy_binding_view_return", "copy enum I { A, B }\nimpl I { fn name(self) -> str { match self { .A => \"a\", .B => \"b\" } } }\ncopy enum T { Int(I), Bool }\nimpl T {\n    fn name(self) -> str {\n        match self {\n            .Int(t) => return t.name(),\n            .Bool => \"bool\",\n        }\n    }\n}\nfn main() { const t = T.Int(I.A); println(t.name()) }\n", "true", "valid", true, "T.name"),
        ("b34_r_copy_binding_of_mut_param", "copy enum I { A, B }\nimpl I { fn name(self) -> str { match self { .A => \"a\", .B => \"b\" } } }\ncopy enum T { Int(I), Bool }\nimpl T {\n    fn name(mut self) -> str {\n        match self {\n            .Int(t) => t.name(),\n            .Bool => \"bool\",\n        }\n    }\n}\nfn main() { var t = T.Int(I.A); println(t.name()) }\n", "true", "valid", true, "T.name"),
        ("b34_r_copy_binding_of_local", "copy enum I { A, B }\nimpl I { fn name(self) -> str { match self { .A => \"a\", .B => \"b\" } } }\ncopy enum T { Int(I), Bool }\nimpl T {\n    fn name(self) -> str {\n        const x = T.Int(I.A)\n        match x {\n            .Int(t) => t.name(),\n            .Bool => \"bool\",\n        }\n    }\n}\nfn main() { const t = T.Int(I.B); println(t.name()) }\n", "true", "valid", true, "T.name"),
    ]);
}

/// `mut ref u = p` of a part of a parameter passed `mut` (oc_mutref, batch
/// 35), an indexed element included: an exclusive loan of the part through
/// the parameter's grant, ended after the last statement that mentions `u`. A
/// disjoint field stays usable; the list itself or the whole parameter does
/// not until `u`'s last use. A `mut ref` of a local's part is still refused.
#[test]
fn mut_ref_of_mut_param_part() {
    pins(&[
        ("b35_t_mut_ref_element_op", "struct Blk { ops: List[u32], sites: List[u32], term: u32 }\nstruct S { blocks: List[Blk], current: u32, other: List[u32], open: List[u32] }\nimpl S {\n    fn f(mut self, op: u32, site: u32) { mut ref blk = self.blocks[self.current as usize]; blk.ops.push(op); blk.sites.push(site) }\n}\nfn main() { var s = S { blocks: List.new(), current: 0, other: List.new(), open: List.new() }; var b = Blk { ops: List.new(), sites: List.new(), term: 0 }; b.sites.push(7); s.blocks.push(take b); s.open.push(0); s.f(1, 2); println(\"{s.blocks[0].ops.len()}\") }\n", "true", "valid", true, "S.f"),
        ("b35_t_mut_ref_element_finish", "struct Blk { ops: List[u32], sites: List[u32], term: u32 }\nstruct S { blocks: List[Blk], current: u32, other: List[u32], open: List[u32] }\nimpl S {\n    fn f(mut self, term: u32, site: u32) { const k = self.current as usize; mut ref blk = self.blocks[k]; blk.term = term; blk.sites.push(site); self.open[k] = 0 }\n}\nfn main() { var s = S { blocks: List.new(), current: 0, other: List.new(), open: List.new() }; var b = Blk { ops: List.new(), sites: List.new(), term: 0 }; b.sites.push(7); s.blocks.push(take b); s.open.push(0); s.f(1, 2); println(\"{s.blocks[0].ops.len()}\") }\n", "true", "valid", true, "S.f"),
        ("b35_t_mut_ref_element_then_mut_call", "struct Blk { ops: List[u32], sites: List[u32], term: u32 }\nstruct S { blocks: List[Blk], current: u32, other: List[u32], open: List[u32] }\nimpl S {\n    fn g(mut self, x: u32) { self.other.push(x) }\n    fn f(mut self, from: u32, x: u32) { mut ref blk = self.blocks[from as usize]; blk.ops.push(x); const at = blk.sites.len() - 1; blk.sites.insert(at, x); self.g(x) }\n}\nfn main() { var s = S { blocks: List.new(), current: 0, other: List.new(), open: List.new() }; var b = Blk { ops: List.new(), sites: List.new(), term: 0 }; b.sites.push(7); s.blocks.push(take b); s.open.push(0); s.f(1, 2); println(\"{s.blocks[0].ops.len()}\") }\n", "true", "valid", true, "S.f"),
        ("b35_t_mut_ref_other_field_pushed_while_live", "struct Blk { ops: List[u32], sites: List[u32], term: u32 }\nstruct S { blocks: List[Blk], current: u32, other: List[u32], open: List[u32] }\nimpl S {\n    fn f(mut self, op: u32, site: u32) { mut ref blk = self.blocks[0]; self.other.push(site); blk.ops.push(op) }\n}\nfn main() { var s = S { blocks: List.new(), current: 0, other: List.new(), open: List.new() }; var b = Blk { ops: List.new(), sites: List.new(), term: 0 }; b.sites.push(7); s.blocks.push(take b); s.open.push(0); s.f(1, 2); println(\"{s.blocks[0].ops.len()}\") }\n", "true", "valid", true, "S.f"),
        ("b35_f_mut_ref_list_pushed_while_live", "struct Blk { ops: List[u32], sites: List[u32], term: u32 }\nstruct S { blocks: List[Blk], current: u32, other: List[u32], open: List[u32] }\nimpl S {\n    fn f(mut self, op: u32, site: u32) { mut ref blk = self.blocks[0]; self.blocks.push(Blk { ops: List.new(), sites: List.new(), term: site }); blk.ops.push(op) }\n}\nfn main() { var s = S { blocks: List.new(), current: 0, other: List.new(), open: List.new() }; var b = Blk { ops: List.new(), sites: List.new(), term: 0 }; b.sites.push(7); s.blocks.push(take b); s.open.push(0); s.f(1, 2); println(\"{s.blocks[0].ops.len()}\") }\n", "false", "rejected", false, "S.f"),
        ("b35_f_mut_ref_param_read_while_live", "struct Blk { ops: List[u32], sites: List[u32], term: u32 }\nstruct S { blocks: List[Blk], current: u32, other: List[u32], open: List[u32] }\nimpl S {\n    fn f(mut self, op: u32, site: u32) { mut ref blk = self.blocks[0]; const n = self.blocks.len(); blk.ops.push(op + n as! u32) }\n}\nfn main() { var s = S { blocks: List.new(), current: 0, other: List.new(), open: List.new() }; var b = Blk { ops: List.new(), sites: List.new(), term: 0 }; b.sites.push(7); s.blocks.push(take b); s.open.push(0); s.f(1, 2); println(\"{s.blocks[0].ops.len()}\") }\n", "false", "rejected", false, "S.f"),
        ("b35_r_mut_ref_of_local_element", "struct Blk { ops: List[u32], sites: List[u32], term: u32 }\nstruct S { blocks: List[Blk], current: u32, other: List[u32], open: List[u32] }\nimpl S {\n    fn f(mut self, op: u32, site: u32) { var l = List[Blk].new(); l.push(Blk { ops: List.new(), sites: List.new(), term: site }); mut ref blk = l[0]; blk.ops.push(op); self.other.push(l.len() as! u32) }\n}\nfn main() { var s = S { blocks: List.new(), current: 0, other: List.new(), open: List.new() }; var b = Blk { ops: List.new(), sites: List.new(), term: 0 }; b.sites.push(7); s.blocks.push(take b); s.open.push(0); s.f(1, 2); println(\"{s.blocks[0].ops.len()}\") }\n", "refused", "refused", true, "S.f"),
    ]);
}

/// `if self.field is Some(b)` on a `mut` parameter with a single non-copy
/// alias (oc_release.if_mut_param_alias, batch 46) tracks the shared hold in
/// `cx.views`, so it ends right before a `mut self` call whose arguments
/// finished reading `b`; using `b` after that call is rejected.
#[test]
fn mut_param_alias_released_before_call() {
    pins(&[
        ("b46_t_mut_param_alias_released_before_mut_call", "enum Purity { A, B }\nfn label(p: Purity) -> str { match p { .A => \"a\", .B => \"b\" } }\nstruct S { p: Purity?, msg: String }\nimpl S {\n    fn note(mut self, take m: String) { self.msg = m }\n    fn f(mut self) {\n        if self.p is Some(p) {\n            self.note(\"bad {label(p)}\")\n        }\n    }\n}\nfn main() { var s = S { p: Some(Purity.A), msg: String.new() }; s.f(); println(s.msg.as_str()) }\n", "true", "valid", true, "S.f"),
        ("b46_f_mut_param_alias_used_after_mut_call", "enum Purity { A, B }\nfn label(p: Purity) -> str { match p { .A => \"a\", .B => \"b\" } }\nstruct S { p: Purity?, msg: String }\nimpl S {\n    fn note(mut self, take m: String) { self.msg = m }\n    fn f(mut self) -> usize {\n        if self.p is Some(p) {\n            self.note(\"bad {label(p)}\")\n            return label(p).len()\n        }\n        0\n    }\n}\nfn main() { var s = S { p: Some(Purity.A), msg: String.new() }; println(\"{s.f()}\") }\n", "false", "rejected", false, "S.f"),
    ]);
}
