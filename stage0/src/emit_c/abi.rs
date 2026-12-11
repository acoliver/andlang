//! The private C calling convention. Keep in step with emit_abi.and.

use super::*;

const BORROW_INDIRECT_BYTES: u64 = 128;

pub(super) fn large_shared_param(p: &Program, kind: LocalKind, ty: Ty) -> bool {
    matches!(kind, LocalKind::Param(ParamMode::Borrow))
        && matches!(ty, Ty::Struct(s) if !p.structs[s as usize].repr_c)
        && inline_bytes(p, ty) >= BORROW_INDIRECT_BYTES
}

// A capped LP64 estimate, excluding padding. Don't follow indirect storage.
fn inline_bytes(p: &Program, ty: Ty) -> u64 {
    match ty {
        Ty::Int(i) => u64::from(i.bits() / 8),
        Ty::Float(FloatTy::F32) | Ty::Char => 4,
        Ty::Float(FloatTy::F64) | Ty::Ptr(_) | Ty::Ref(_) | Ty::Boxed(_) => 8,
        Ty::Bool => 1,
        Ty::Str | Ty::Slice(_) | Ty::Formatter => 16,
        Ty::String => 24,
        Ty::Fn(f) => {
            if p.fn_types[f as usize].c_abi {
                8
            } else {
                16
            }
        }
        Ty::Struct(s) => record_bytes(p, p.structs[s as usize].fields.iter().map(|f| f.ty)).max(1),
        Ty::Tuple(t) => record_bytes(p, p.tuples[t as usize].iter().copied()).max(1),
        Ty::Array(a) => {
            let (elem, len) = p.arrays[a as usize];
            (inline_bytes(p, elem) * len.clamp(1, BORROW_INDIRECT_BYTES)).min(BORROW_INDIRECT_BYTES)
        }
        Ty::Enum(e) => {
            let e = &p.enums[e as usize];
            let payload =
                e.variants.iter().map(|v| record_bytes(p, v.fields.iter().map(|f| f.ty))).max().unwrap_or(0);
            (u64::from(e.tag_ty.bits() / 8) + payload).min(BORROW_INDIRECT_BYTES)
        }
        _ => 0,
    }
}

fn record_bytes(p: &Program, types: impl Iterator<Item = Ty>) -> u64 {
    let mut bytes = 0;
    for ty in types {
        bytes += inline_bytes(p, ty);
        if bytes >= BORROW_INDIRECT_BYTES {
            return BORROW_INDIRECT_BYTES;
        }
    }
    bytes
}

pub(super) fn param_by_pointer(p: &Program, kind: LocalKind, ty: Ty, ret_borrows: bool) -> bool {
    match kind {
        LocalKind::Param(ParamMode::Mut) => !matches!(ty, Ty::Slice(_)),
        LocalKind::Param(ParamMode::Borrow) => {
            matches!(ty, Ty::Array(_)) || ret_borrows || large_shared_param(p, kind, ty)
        }
        _ => false,
    }
}

pub(super) fn param_sep(p: &Program, kind: LocalKind, ty: Ty, ret_borrows: bool) -> &'static str {
    if large_shared_param(p, kind, ty) {
        " const *"
    } else if param_by_pointer(p, kind, ty, ret_borrows) {
        " *"
    } else {
        " "
    }
}
