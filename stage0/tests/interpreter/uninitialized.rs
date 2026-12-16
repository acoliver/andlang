//! Interpreter-only inputs for [ub.uninit]. Never execute these natively.
//! A typed read must fail even if its result goes unused.

pub(super) const UNWRITTEN: &str = r#"fn main() {
    unsafe {
        var p: *mut i64 = std.mem.alloc[i64](1)
        std.ptr.write(p, 42)
        p = std.mem.realloc(p, 2)
        const x = std.ptr.read(p.add(1))
        std.mem.free(p)
        println("read completed")
    }
}
"#;

pub(super) const ARRAY_HOLE: &str = r#"fn main() {
    unsafe {
        var a = [10, 20]
        const p = std.mem.alloc[i64](1)
        const q = std.ptr.addr_of_mut(mut a[1])
        std.ptr.copy_nonoverlapping(p, q, 1)
        const x = *q
        std.mem.free(p)
        println("read completed")
    }
}
"#;

// A raw copy propagates the hole. Overwriting it makes the first read valid.
pub(super) const COPIED_HOLE: &str = r#"fn main() {
    unsafe {
        const p = std.mem.alloc[i64](2)
        std.ptr.write(p, 42)
        std.ptr.copy_nonoverlapping(p.add(1), p, 1)
        std.ptr.write(p, 7)
        println("{*p}")
        std.ptr.copy_nonoverlapping(p.add(1), p, 1)
        const x = *p
        std.mem.free(p)
        println("read completed")
    }
}
"#;
