//! Queries on the IR: field and layout lookups, places, and traversals of expressions and blocks.

use super::*;

impl Program {
    /// [own.copy]: primitives, `copy struct`s, and tuples of copy types.
    pub fn is_copy(&self, t: Ty) -> bool {
        match t {
            Ty::Struct(s) => self.structs[s as usize].copy,
            Ty::Tuple(t) => self.tuples[t as usize].iter().all(|&e| self.is_copy(e)),
            Ty::Enum(e) => self.enums[e as usize].copy,
            Ty::Array(a) => self.is_copy(self.arrays[a as usize].0),
            // A shared borrow can be duplicated; an exclusive one cannot.
            Ty::Ref(r) => !self.refs[r as usize].1,
            // Generic code treats a parameter as non-copy ([gen.decl]).
            Ty::String | Ty::Boxed(_) | Ty::Param(_) => false,
            _ => true,
        }
    }

    /// Whether destroying a value of type `t` does anything ([own.drop]):
    /// it owns heap memory or has a `Drop` implementation somewhere inside.
    pub fn needs_drop(&self, t: Ty) -> bool {
        self.needs_drop_in(t, &mut Vec::new())
    }

    fn needs_drop_in(&self, t: Ty, seen: &mut Vec<Ty>) -> bool {
        if seen.contains(&t) {
            return false;
        }
        match t {
            Ty::String | Ty::Boxed(_) => true,
            Ty::Array(a) => self.needs_drop_in(self.arrays[a as usize].0, seen),
            Ty::Tuple(id) => {
                seen.push(t);
                let r = self.tuples[id as usize].iter().any(|&e| self.needs_drop_in(e, seen));
                seen.pop();
                r
            }
            Ty::Struct(s) => {
                let def = &self.structs[s as usize];
                if def.drop_fn.is_some() {
                    return true;
                }
                seen.push(t);
                let r = def.fields.iter().any(|f| self.needs_drop_in(f.ty, seen));
                seen.pop();
                r
            }
            Ty::Enum(e) => {
                let def = &self.enums[e as usize];
                if def.drop_fn.is_some() {
                    return true;
                }
                seen.push(t);
                let r = def.variants.iter().any(|v| v.fields.iter().any(|f| self.needs_drop_in(f.ty, seen)));
                seen.pop();
                r
            }
            _ => false,
        }
    }

    /// Whether the type implements `Drop` itself (partial moves out of it
    /// are not allowed, E0532).
    pub fn has_drop_impl(&self, t: Ty) -> bool {
        match t {
            Ty::Struct(s) => self.structs[s as usize].drop_fn.is_some(),
            Ty::Enum(e) => self.enums[e as usize].drop_fn.is_some(),
            _ => false,
        }
    }

    /// Type of field `i` of a struct or tuple type, or of the enum payload
    /// field encoded by `variant_field`.
    pub fn field_ty(&self, t: Ty, i: u32) -> Ty {
        match t {
            Ty::Enum(e) => {
                let (v, f) = decode_variant_field(i);
                self.enums[e as usize].variants[v as usize].fields[f as usize].ty
            }
            Ty::Struct(s) => self.structs[s as usize].fields[i as usize].ty,
            Ty::Tuple(t) => self.tuples[t as usize][i as usize],
            other => unreachable!("field of non-aggregate type {:?}", other),
        }
    }

    /// The type of a place.
    pub fn place_ty(&self, f: &Function, p: &Place) -> Ty {
        let mut t = match p.root {
            Root::Local(id) => f.locals[id].ty,
            Root::Static(s) => self.statics[s].ty,
        };
        for pr in &p.path {
            t = self.proj_ty(t, pr);
        }
        t
    }

    /// The type reached by one projection from a value of type `t`.
    pub fn proj_ty(&self, t: Ty, p: &Proj) -> Ty {
        match p {
            Proj::Field(i) => self.field_ty(t, *i),
            Proj::Index(..) => match t {
                Ty::Array(a) => self.arrays[a as usize].0,
                Ty::Slice(s) => self.slices[s as usize],
                Ty::Struct(s) if self.structs[s as usize].seq => {
                    match self.structs[s as usize].fields[0].ty {
                        Ty::Ptr(r) => self.refs[r as usize].0,
                        other => unreachable!("list data of type {:?}", other),
                    }
                }
                other => unreachable!("index of non-array type {:?}", other),
            },
            Proj::Deref => match t {
                Ty::Boxed(b) => self.boxes[b as usize],
                Ty::Ref(r) | Ty::Ptr(r) => self.refs[r as usize].0,
                other => unreachable!("dereference of non-box type {:?}", other),
            },
        }
    }

    /// Human-readable name of a type.
    pub fn ty_name(&self, t: Ty) -> String {
        match t {
            Ty::Struct(s) => self.structs[s as usize].name.clone(),
            Ty::Enum(e) => self.enums[e as usize].name.clone(),
            Ty::Tuple(t) => {
                let elems: Vec<String> = self.tuples[t as usize].iter().map(|&e| self.ty_name(e)).collect();
                format!("({})", elems.join(", "))
            }
            Ty::Array(a) => {
                let (e, n) = self.arrays[a as usize];
                format!("[{}; {}]", self.ty_name(e), n)
            }
            Ty::Slice(s) => format!("[{}]", self.ty_name(self.slices[s as usize])),
            Ty::Boxed(b) => format!("Box[{}]", self.ty_name(self.boxes[b as usize])),
            Ty::Fn(f) => fn_ty_name(&self.fn_types[f as usize], &|t| self.ty_name(t)),
            Ty::Ref(r) => {
                let (t, m) = self.refs[r as usize];
                format!("{}ref {}", if m { "mut " } else { "" }, self.ty_name(t))
            }
            Ty::Ptr(r) => {
                let (t, m) = self.refs[r as usize];
                format!("*{}{}", if m { "mut " } else { "" }, self.ty_name(t))
            }
            t => t.name().to_string(),
        }
    }
}

/// `fn(A, mut B) -> R`, with `show` naming the component types.
pub fn fn_ty_name(f: &FnTy, show: &dyn Fn(Ty) -> String) -> String {
    let ps: Vec<String> = f
        .params
        .iter()
        .map(|(m, t)| match m {
            ParamMode::Borrow => show(*t),
            ParamMode::Mut => format!("mut {}", show(*t)),
            ParamMode::Take => format!("take {}", show(*t)),
        })
        .collect();
    let abi = if f.c_abi { "extern \"C\" " } else { "" };
    match f.ret {
        Ty::Unit => format!("{abi}fn({})", ps.join(", ")),
        r => format!("{abi}fn({}) -> {}", ps.join(", "), show(r)),
    }
}

/// Path element for field `f` of the payload of variant `v`: a part of an
/// enum value in a pattern-bound path ([own.move] tracks moves per path).
pub fn variant_field(v: u32, f: u32) -> u32 {
    debug_assert!(v < 0x8000 && f < 0x1_0000);
    0x8000_0000 | (v << 16) | f
}

pub fn decode_variant_field(i: u32) -> (u32, u32) {
    ((i >> 16) & 0x7fff, i & 0xffff)
}

/// If `e` is a place expression (a local or static, or a field path into
/// one), returns the place.
pub fn place_of(e: &Expr) -> Option<Place> {
    match &e.kind {
        ExprKind::Local(id) => Some(Place { root: Root::Local(*id), path: Vec::new() }),
        ExprKind::Static(s) => Some(Place { root: Root::Static(*s), path: Vec::new() }),
        ExprKind::Field(base, i) => {
            let mut p = place_of(base)?;
            p.path.push(Proj::Field(*i));
            Some(p)
        }
        ExprKind::Index(base, idx) => {
            let mut p = place_of(base)?;
            p.path.push(Proj::Index(idx.clone(), e.loc));
            Some(p)
        }
        ExprKind::Deref(base) => {
            let mut p = place_of(base)?;
            p.path.push(Proj::Deref);
            Some(p)
        }
        _ => None,
    }
}

impl Place {
    /// Whether two places overlap for exclusivity ([own.excl]). A borrow
    /// through an index covers the collection, even if it selects a field.
    pub fn overlaps(&self, other: &Place) -> bool {
        if self.root != other.root {
            return false;
        }
        for (a, b) in self.path.iter().zip(&other.path) {
            if a != b {
                return false;
            }
            if matches!(a, Proj::Index(..)) {
                break;
            }
        }
        true
    }
}

/// Whether `e` reads, moves, borrows or assigns a place overlapping
/// `place`.
pub fn mentions(e: &Expr, place: &Place) -> bool {
    if let Some(p) = place_of(e) {
        return p.overlaps(place)
            || p.path.iter().any(|pr| matches!(pr, Proj::Index(i, _) if mentions(i, place)));
    }
    let direct = match &e.kind {
        ExprKind::Take(p) | ExprKind::Move(p) | ExprKind::AddrOf(p, _) => p.overlaps(place),
        ExprKind::Call(_, args)
        | ExprKind::CallValue(_, args)
        | ExprKind::GenericCall(_, _, args)
        | ExprKind::Intrinsic(_, args) => args.iter().any(|a| match a {
            CallArg::Mut(p, _) | CallArg::MutView(_, p, _) => p.overlaps(place),
            _ => false,
        }),
        ExprKind::ForEach { src, body, .. } => {
            matches!(src, IterSrc::Elems(p, ..) if p.overlaps(place)) || block_mentions(body, place)
        }
        ExprKind::If(_, t, el) => {
            block_mentions(t, place) || el.as_ref().is_some_and(|b| block_mentions(b, place))
        }
        ExprKind::Block(b) | ExprKind::Loop(_, b) | ExprKind::While(_, _, b) => block_mentions(b, place),
        ExprKind::For { body, .. } => block_mentions(body, place),
        _ => false,
    };
    if direct {
        return true;
    }
    let mut found = false;
    e.for_each_child(&mut |c| found = found || mentions(c, place));
    found
}

/// Whether a statement of `b` assigns or binds a place overlapping `place`
/// (expressions are covered by `mentions`).
fn block_mentions(b: &Block, place: &Place) -> bool {
    b.stmts.iter().any(|s| match s {
        Stmt::Assign(p, _) | Stmt::CompoundAssign(p, _, _, _) | Stmt::LetRef(_, p) => p.overlaps(place),
        Stmt::Defer(d) => {
            block_mentions(d, place)
                || d.stmts.iter().any(|s| stmt_exprs_mention(s, place))
                || d.tail.as_ref().is_some_and(|t| mentions(t, place))
        }
        _ => false,
    })
}

fn stmt_exprs_mention(s: &Stmt, place: &Place) -> bool {
    let mut found = false;
    s.for_each_expr(&mut |e| found = found || mentions(e, place));
    found
}

impl Function {
    /// Whether `s` binds what a `for` loop iterates.
    pub fn is_loop_source(&self, s: &Stmt) -> bool {
        matches!(s, Stmt::Let(id, _) if self.locals[*id].iterates)
    }

    /// Whether `b` is a `for` loop with the binding of what it iterates.
    pub fn holds_loop_source(&self, b: &Block) -> bool {
        b.stmts.first().is_some_and(|s| self.is_loop_source(s))
    }
}

impl Block {
    /// Visits values carried by breaks targeting this loop, including
    /// labeled breaks from nested loops.
    pub fn for_each_break_value(&self, id: LoopId, visit: &mut dyn FnMut(&Expr)) {
        fn walk(e: &Expr, id: LoopId, visit: &mut dyn FnMut(&Expr)) {
            if let ExprKind::Break(target, Some(value)) = &e.kind {
                if *target == id {
                    visit(value);
                }
            }
            e.for_each_child(&mut |child| walk(child, id, visit));
        }
        self.for_each_expr(&mut |e| walk(e, id, visit));
    }
}

/// Generic traversal of the direct sub-expressions of IR nodes, in
/// evaluation order (index expressions of places included). Passes that
/// only need to visit every expression use these instead of matching
/// every kind.
///
/// The traversals are written once and instantiated for shared and for
/// mutable access (as `syn` does for `Visit` and `VisitMut`): `[$m]` is
/// `[]` or `[mut]`, and the method names are given for each. Match
/// ergonomics let the same patterns bind `&` or `&mut` fields.
macro_rules! traversals {
    ([$($m:tt)?] $child:ident, $control:ident, $index:ident, $each:ident, $iter:ident) => {
        impl Expr {
            /// Calls `f` on each direct sub-expression, in evaluation order.
            pub fn $child(& $($m)? self, f: &mut dyn FnMut(& $($m)? Expr)) {
                use ExprKind as K;
                match & $($m)? self.kind {
                    K::Int(_)
                    | K::Float(_)
                    | K::FloatLit(_)
                    | K::Bool(_)
                    | K::Str(_)
                    | K::Unit
                    | K::Local(_)
                    | K::Static(_)
                    | K::Char(_)
                    | K::FnRef(_)
                    | K::ContractsOn(_)
                    | K::ContractFail(_)
                    | K::SizeOf(..)
                    | K::Continue(_)
                    | K::Break(_, None)
                    | K::Return(None) => {}
                    K::PtrCast(x) => f(x),
                    K::Closure { body, .. } => f(body),
                    K::CallValue(c, args) => {
                        f(c);
                        args.$iter().for_each(|a| a.$each(f));
                    }
                    K::Take(p) | K::Move(p) | K::AddrOf(p, _) => p.$index(f),
                    K::Temp(x)
                    | K::Deref(x)
                    | K::Field(x, _)
                    | K::Unary(_, x)
                    | K::Convert(_, x)
                    | K::Exit(x)
                    | K::Tag(x, _)
                    | K::FromTag(_, x)
                    | K::Repeat(x, _)
                    | K::Break(_, Some(x))
                    | K::Return(Some(x)) => f(x),
                    K::Index(a, b) | K::Binary(_, a, b) => {
                        f(a);
                        f(b);
                    }
                    K::Struct(_, fs) | K::Variant(_, _, fs) => fs.$iter().for_each(|(_, x)| f(x)),
                    K::Tuple(xs) | K::Array(xs) | K::FloatCall(_, xs) | K::StrCall(_, xs) => {
                        xs.$iter().for_each(&mut *f)
                    }
                    K::Slice { base, lo, hi, .. } => {
                        f(base);
                        if let Some(x) = lo {
                            f(x);
                        }
                        if let Some(x) = hi {
                            f(x);
                        }
                    }
                    K::Call(_, args) | K::GenericCall(_, _, args) | K::Intrinsic(_, args) => {
                        args.$iter().for_each(|a| a.$each(f))
                    }
                    K::Print(_, parts) | K::Panic(parts) | K::Format(parts) => {
                        parts.$iter().for_each(|p| p.$each(f))
                    }
                    K::Is(x, _, _) => f(x),
                    _ => self.$control(f),
                }
            }

            /// The children of the control-flow forms: conditions, blocks,
            /// loop bounds and sources, and match arms with their guards.
            fn $control(& $($m)? self, f: &mut dyn FnMut(& $($m)? Expr)) {
                use ExprKind as K;
                match & $($m)? self.kind {
                    K::If(c, t, e) => {
                        f(c);
                        t.$each(f);
                        if let Some(e) = e {
                            e.$each(f);
                        }
                    }
                    K::Block(b) | K::Loop(_, b) => b.$each(f),
                    K::While(_, c, b) => {
                        f(c);
                        b.$each(f);
                    }
                    K::For { start, end, body, .. } => {
                        f(start);
                        f(end);
                        body.$each(f);
                    }
                    K::ForEach { src, body, .. } => {
                        src.$each(f);
                        body.$each(f);
                    }
                    K::Match { scrutinee, arms, .. } => {
                        f(scrutinee);
                        for a in arms {
                            if let Some(g) = & $($m)? a.guard {
                                f(g);
                            }
                            f(& $($m)? a.body);
                        }
                    }
                    _ => unreachable!(concat!("`", stringify!($child), "` sends only control-flow forms here")),
                }
            }
        }

        impl Place {
            /// The index expressions of the place's projections.
            pub fn $index(& $($m)? self, f: &mut dyn FnMut(& $($m)? Expr)) {
                for p in & $($m)? self.path {
                    if let Proj::Index(i, _) = p {
                        f(i);
                    }
                }
            }
        }

        impl CallArg {
            pub fn $each(& $($m)? self, f: &mut dyn FnMut(& $($m)? Expr)) {
                match self {
                    CallArg::Borrow(v) | CallArg::Take(v) | CallArg::MutView(v, _, _) => f(v),
                    CallArg::Mut(p, _) => p.$index(f),
                }
            }
        }

        impl FmtPart {
            pub fn $each(& $($m)? self, f: &mut dyn FnMut(& $($m)? Expr)) {
                match self {
                    FmtPart::Text(_) => {}
                    FmtPart::Value(v) | FmtPart::Debug(v) | FmtPart::Spec(v, _) | FmtPart::User(v, _, _) => f(v),
                }
            }
        }

        impl IterSrc {
            pub fn $each(& $($m)? self, f: &mut dyn FnMut(& $($m)? Expr)) {
                match self {
                    IterSrc::Elems(p, ..) => p.$index(f),
                    IterSrc::Chars(x) | IterSrc::Bytes(x) | IterSrc::CharIndices(x) | IterSrc::Lines(x) => f(x),
                    IterSrc::Split(a, b) => {
                        f(a);
                        f(b);
                    }
                }
            }
        }

        impl Stmt {
            pub fn $each(& $($m)? self, f: &mut dyn FnMut(& $($m)? Expr)) {
                match self {
                    Stmt::Let(_, Some(e)) | Stmt::Expr(e) => f(e),
                    Stmt::Let(_, None) => {}
                    Stmt::LetRef(_, p) => p.$index(f),
                    Stmt::Assign(p, e) | Stmt::CompoundAssign(p, _, e, _) => {
                        f(e);
                        p.$index(f);
                    }
                    Stmt::Defer(b) => b.$each(f),
                }
            }
        }

        impl Block {
            /// The statements' expressions, then the tail.
            pub fn $each(& $($m)? self, f: &mut dyn FnMut(& $($m)? Expr)) {
                for s in & $($m)? self.stmts {
                    s.$each(f);
                }
                if let Some(t) = & $($m)? self.tail {
                    f(t);
                }
            }
        }
    };
}

traversals!([] for_each_child, for_each_control_child, for_each_index, for_each_expr, iter);
traversals!([mut] for_each_child_mut, for_each_control_child_mut, for_each_index_mut, for_each_expr_mut, iter_mut);

impl FmtPart {
    pub fn expr(&self) -> Option<&Expr> {
        match self {
            FmtPart::Text(_) => None,
            FmtPart::Value(v) | FmtPart::Debug(v) | FmtPart::Spec(v, _) | FmtPart::User(v, _, _) => Some(v),
        }
    }
}
