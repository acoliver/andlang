//! C89 conformance post-processor.
//!
//! The C emitter targets C11 ([`super`]); some downstream toolchains only
//! accept strict C89 (OpenWatcom `wcc`, which enables the 16-bit MS-DOS
//! targets). This module rewrites an emitted translation unit into strict
//! C89 by eliminating the C99-only constructs the emitter produces:
//!
//! - compound literals `(T){ ... }`, rewritten to a declared variable plus
//!   field assignments (or a block-local temporary when the literal is an
//!   inline call argument);
//! - designated initializers `.field = value`, which always appear inside the
//!   compound literals above and are flattened to assignments;
//! - declarations after statements, hoisted to the top of their innermost
//!   block (splitting `T x = init;` into a hoisted `T x;` and an in-place
//!   `x = init;` so evaluation order is preserved);
//! - `for (T i = 0; ...)` initializer declarations, wrapped in a block;
//! - the C99 `inline` keyword, stripped;
//! - the `AND_STDOUT`/`AND_STDERR` compound-literal macros, replaced with
//!   file-scope statics.
//!
//! The transform is a pure text-to-text function: deterministic for the same
//! input and free of absolute paths, so `emit-c --c89` stays reproducible.
//!
//! Known limitations (deferred, each a separate concern): `_Bool`/`bool`,
//! `long long` and `ULL` suffixes, non-constant aggregate initializers, and
//! empty macro arguments. These come from the runtime header and the emitter's
//! numeric literals, not from the structural constructs handled here.

mod cl;
mod hoist;
mod scan;

use scan::{build_struct_layouts, resolve_nested};

/// Shared state for one run of the post-processor.
pub struct Ctx {
    /// `struct NAME` / `typedef struct { ... } NAME` -> ordered fields, for
    /// positional and nested field-path rewrites.
    pub layouts: Vec<(String, scan::Layout)>,
    /// Counter for unique block-local temporary names.
    pub temp: usize,
}

impl Ctx {
    fn new(text: &str) -> Ctx {
        let layouts = resolve_nested(&build_struct_layouts(text));
        Ctx { layouts, temp: 0 }
    }

    pub fn layout(&self, ty: &str) -> Option<&[scan::Field]> {
        self.layouts.iter().find(|(n, _)| n == ty).map(|(_, f)| f.as_slice())
    }
}

/// Rewrite an emitted C translation unit into strict C89.
pub fn transform(text: &str) -> String {
    let mut ctx = Ctx::new(text);
    let rewritten = cl::transform(text, &mut ctx);
    let types = scan::build_type_set(text);
    let mut result = hoist::hoist_decls(&rewritten, &types);
    if !result.ends_with('\n') {
        result.push('\n');
    }
    result
}
