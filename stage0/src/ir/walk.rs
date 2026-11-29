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
    match f.ret {
        Ty::Unit => format!("fn({})", ps.join(", ")),
        r => format!("fn({}) -> {}", ps.join(", "), show(r)),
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
    /// Whether two places overlap (one is a prefix of the other).
    pub fn overlaps(&self, other: &Place) -> bool {
        self.root == other.root && {
            let n = self.path.len().min(other.path.len());
            self.path[..n] == other.path[..n]
        }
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
        ExprKind::Take(p) | ExprKind::Move(p) => p.overlaps(place),
        ExprKind::Call(_, args) | ExprKind::GenericCall(_, _, args) | ExprKind::Intrinsic(_, args) => {
            args.iter().any(|a| match a {
                CallArg::Mut(p, _) | CallArg::MutView(_, p, _) => p.overlaps(place),
                _ => false,
            })
        }
        ExprKind::ForEach { src: IterSrc::Elems(p, _), .. } => p.overlaps(place),
        ExprKind::If(_, t, el) => {
            block_mentions(t, place) || el.as_ref().is_some_and(|b| block_mentions(b, place))
        }
        ExprKind::Block(b) | ExprKind::Loop(_, b) | ExprKind::While(_, _, b) => block_mentions(b, place),
        ExprKind::For { body, .. } | ExprKind::ForEach { body, .. } => block_mentions(body, place),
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

/// Generic traversal of the direct sub-expressions of IR nodes, in
/// evaluation order (index expressions of places included). Passes that
/// only need to visit every expression use these instead of matching
/// every kind.
impl Expr {
    /// Calls `f` on each direct sub-expression, in evaluation order.
    pub fn for_each_child(&self, f: &mut dyn FnMut(&Expr)) {
        use ExprKind as K;
        match &self.kind {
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
            | K::SizeOf(..)
            | K::Continue(_)
            | K::Break(_, None)
            | K::Return(None) => {}
            K::PtrCast(x) => f(x),
            K::Closure { body, .. } => f(body),
            K::CallValue(c, args) => {
                f(c);
                args.iter().for_each(|a| a.for_each_expr(f));
            }
            K::Take(p) | K::Move(p) | K::AddrOf(p, _) => p.for_each_index(f),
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
            K::Struct(_, fs) | K::Variant(_, _, fs) => fs.iter().for_each(|(_, x)| f(x)),
            K::Tuple(xs) | K::Array(xs) | K::FloatCall(_, xs) | K::StrCall(_, xs) => {
                xs.iter().for_each(&mut *f)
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
                args.iter().for_each(|a| a.for_each_expr(f))
            }
            K::Print(_, parts) | K::Panic(parts) | K::Format(parts) => {
                parts.iter().for_each(|p| p.for_each_expr(f))
            }
            K::Is(x, _, _) => f(x),
            _ => self.for_each_control_child(f),
        }
    }

    /// The children of the control-flow forms: conditions, blocks, loop
    /// bounds and sources, and match arms with their guards.
    fn for_each_control_child(&self, f: &mut dyn FnMut(&Expr)) {
        use ExprKind as K;
        match &self.kind {
            K::If(c, t, e) => {
                f(c);
                t.for_each_expr(f);
                if let Some(e) = e {
                    e.for_each_expr(f);
                }
            }
            K::Block(b) | K::Loop(_, b) => b.for_each_expr(f),
            K::While(_, c, b) => {
                f(c);
                b.for_each_expr(f);
            }
            K::For { start, end, body, .. } => {
                f(start);
                f(end);
                body.for_each_expr(f);
            }
            K::ForEach { src, body, .. } => {
                src.for_each_expr(f);
                body.for_each_expr(f);
            }
            K::Match { scrutinee, arms, .. } => {
                f(scrutinee);
                for a in arms {
                    if let Some(g) = &a.guard {
                        f(g);
                    }
                    f(&a.body);
                }
            }
            _ => unreachable!("`for_each_child` sends only control-flow forms here"),
        }
    }

    pub fn for_each_child_mut(&mut self, f: &mut dyn FnMut(&mut Expr)) {
        use ExprKind as K;
        match &mut self.kind {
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
            | K::SizeOf(..)
            | K::Continue(_)
            | K::Break(_, None)
            | K::Return(None) => {}
            K::Closure { body, .. } => f(body),
            K::PtrCast(x) => f(x),
            K::CallValue(c, args) => {
                f(c);
                args.iter_mut().for_each(|a| a.for_each_expr_mut(f));
            }
            K::Take(p) | K::Move(p) | K::AddrOf(p, _) => p.for_each_index_mut(f),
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
            K::Struct(_, fs) | K::Variant(_, _, fs) => fs.iter_mut().for_each(|(_, x)| f(x)),
            K::Tuple(xs) | K::Array(xs) | K::FloatCall(_, xs) | K::StrCall(_, xs) => {
                xs.iter_mut().for_each(&mut *f)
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
                args.iter_mut().for_each(|a| a.for_each_expr_mut(f))
            }
            K::Print(_, parts) | K::Panic(parts) | K::Format(parts) => {
                parts.iter_mut().for_each(|p| p.for_each_expr_mut(f))
            }
            K::Is(x, _, _) => f(x),
            _ => self.for_each_control_child_mut(f),
        }
    }

    /// The children of the control-flow forms: conditions, blocks, loop
    /// bounds and sources, and match arms with their guards.
    fn for_each_control_child_mut(&mut self, f: &mut dyn FnMut(&mut Expr)) {
        use ExprKind as K;
        match &mut self.kind {
            K::If(c, t, e) => {
                f(c);
                t.for_each_expr_mut(f);
                if let Some(e) = e {
                    e.for_each_expr_mut(f);
                }
            }
            K::Block(b) | K::Loop(_, b) => b.for_each_expr_mut(f),
            K::While(_, c, b) => {
                f(c);
                b.for_each_expr_mut(f);
            }
            K::For { start, end, body, .. } => {
                f(start);
                f(end);
                body.for_each_expr_mut(f);
            }
            K::ForEach { src, body, .. } => {
                src.for_each_expr_mut(f);
                body.for_each_expr_mut(f);
            }
            K::Match { scrutinee, arms, .. } => {
                f(scrutinee);
                for a in arms {
                    if let Some(g) = &mut a.guard {
                        f(g);
                    }
                    f(&mut a.body);
                }
            }
            _ => unreachable!("`for_each_child_mut` sends only control-flow forms here"),
        }
    }
}

impl Place {
    pub fn for_each_index(&self, f: &mut dyn FnMut(&Expr)) {
        for p in &self.path {
            if let Proj::Index(i, _) = p {
                f(i);
            }
        }
    }

    pub fn for_each_index_mut(&mut self, f: &mut dyn FnMut(&mut Expr)) {
        for p in &mut self.path {
            if let Proj::Index(i, _) = p {
                f(i);
            }
        }
    }
}

impl CallArg {
    pub fn for_each_expr(&self, f: &mut dyn FnMut(&Expr)) {
        match self {
            CallArg::Borrow(v) | CallArg::Take(v) | CallArg::MutView(v, _, _) => f(v),
            CallArg::Mut(p, _) => p.for_each_index(f),
        }
    }

    pub fn for_each_expr_mut(&mut self, f: &mut dyn FnMut(&mut Expr)) {
        match self {
            CallArg::Borrow(v) | CallArg::Take(v) | CallArg::MutView(v, _, _) => f(v),
            CallArg::Mut(p, _) => p.for_each_index_mut(f),
        }
    }
}

impl FmtPart {
    pub fn for_each_expr(&self, f: &mut dyn FnMut(&Expr)) {
        match self {
            FmtPart::Text(_) => {}
            FmtPart::Value(v) | FmtPart::Debug(v) | FmtPart::Spec(v, _) | FmtPart::User(v, _, _) => f(v),
        }
    }

    pub fn for_each_expr_mut(&mut self, f: &mut dyn FnMut(&mut Expr)) {
        match self {
            FmtPart::Text(_) => {}
            FmtPart::Value(v) | FmtPart::Debug(v) | FmtPart::Spec(v, _) | FmtPart::User(v, _, _) => f(v),
        }
    }

    pub fn expr(&self) -> Option<&Expr> {
        match self {
            FmtPart::Text(_) => None,
            FmtPart::Value(v) | FmtPart::Debug(v) | FmtPart::Spec(v, _) | FmtPart::User(v, _, _) => Some(v),
        }
    }
}

impl IterSrc {
    pub fn for_each_expr(&self, f: &mut dyn FnMut(&Expr)) {
        match self {
            IterSrc::Elems(p, _) => p.for_each_index(f),
            IterSrc::Chars(x) | IterSrc::Bytes(x) | IterSrc::CharIndices(x) | IterSrc::Lines(x) => f(x),
            IterSrc::Split(a, b) => {
                f(a);
                f(b);
            }
        }
    }

    pub fn for_each_expr_mut(&mut self, f: &mut dyn FnMut(&mut Expr)) {
        match self {
            IterSrc::Elems(p, _) => p.for_each_index_mut(f),
            IterSrc::Chars(x) | IterSrc::Bytes(x) | IterSrc::CharIndices(x) | IterSrc::Lines(x) => f(x),
            IterSrc::Split(a, b) => {
                f(a);
                f(b);
            }
        }
    }
}

impl Stmt {
    pub fn for_each_expr(&self, f: &mut dyn FnMut(&Expr)) {
        match self {
            Stmt::Let(_, Some(e)) | Stmt::Expr(e) => f(e),
            Stmt::Let(_, None) => {}
            Stmt::LetRef(_, p) => p.for_each_index(f),
            Stmt::Assign(p, e) | Stmt::CompoundAssign(p, _, e, _) => {
                f(e);
                p.for_each_index(f);
            }
            Stmt::Defer(b) => b.for_each_expr(f),
        }
    }

    pub fn for_each_expr_mut(&mut self, f: &mut dyn FnMut(&mut Expr)) {
        match self {
            Stmt::Let(_, Some(e)) | Stmt::Expr(e) => f(e),
            Stmt::Let(_, None) => {}
            Stmt::LetRef(_, p) => p.for_each_index_mut(f),
            Stmt::Assign(p, e) | Stmt::CompoundAssign(p, _, e, _) => {
                f(e);
                p.for_each_index_mut(f);
            }
            Stmt::Defer(b) => b.for_each_expr_mut(f),
        }
    }
}

impl Block {
    /// The statements' expressions, then the tail.
    pub fn for_each_expr(&self, f: &mut dyn FnMut(&Expr)) {
        for s in &self.stmts {
            s.for_each_expr(f);
        }
        if let Some(t) = &self.tail {
            f(t);
        }
    }

    pub fn for_each_expr_mut(&mut self, f: &mut dyn FnMut(&mut Expr)) {
        for s in &mut self.stmts {
            s.for_each_expr_mut(f);
        }
        if let Some(t) = &mut self.tail {
            f(t);
        }
    }
}
