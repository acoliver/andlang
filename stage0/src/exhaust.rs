//! Exhaustiveness of `match` and reachability of its arms ([pat.exhaustive],
//! [expr.match]).
//!
//! This is the usefulness algorithm of L. Maranget, "Warnings for pattern
//! matching" (JFP 2007): a pattern vector is *useful* with respect to a
//! matrix of earlier rows if some value matches it and no earlier row. An
//! arm is unreachable if it is not useful with respect to the unguarded arms
//! before it; a match is exhaustive if `_` is not useful with respect to all
//! unguarded arms. Integer patterns are ranges; a column of integer patterns
//! is split into the elementary intervals between the range boundaries that
//! occur in it, so that every interval is either inside or outside each
//! range.
//!
//! When `_` is useful the algorithm also returns a witness: a value (as a
//! pattern) that no arm matches, which the error message shows.

use crate::ir::{Pat, Ty};

#[derive(Clone, Debug, PartialEq)]
pub enum Ctor {
    Variant(u32),
    Bool(bool),
    /// The only constructor of a tuple, a struct or `()`.
    Single,
    /// The integers in an inclusive range.
    Range(i128, i128),
    Str(String),
    /// A value of an infinite type (strings, floats) that no literal
    /// pattern matches. Only in witnesses.
    Other,
}

/// How the values of a type are built.
pub enum Shape {
    /// An enum: the number of fields of each variant.
    Variants(usize),
    Bool,
    /// Tuples, structs and `()`: one constructor.
    Single,
    /// Integers, with the type's inclusive range.
    Ints(i128, i128),
    /// Strings, floats and types not known: no finite set of constructors.
    Infinite,
}

/// What the algorithm needs to know about types.
pub trait Types {
    fn shape(&self, t: Ty) -> Shape;
    /// The field types of constructor `c` of type `t` (none for literals).
    fn fields(&self, t: Ty, c: &Ctor) -> Vec<Ty>;
}

/// A pattern as the algorithm sees it. Witnesses use `Wild` and `Ctor` only.
#[derive(Clone, Debug, PartialEq)]
pub enum DPat {
    Wild,
    Ctor(Ctor, Vec<DPat>),
    Or(Vec<DPat>),
}

/// Lowers a checked pattern matching a value of type `t`.
pub fn lower(p: &Pat, t: Ty, tys: &dyn Types) -> DPat {
    let fields = |c: Ctor, given: &[(u32, Pat)]| {
        let fts = tys.fields(t, &c);
        let mut args = vec![DPat::Wild; fts.len()];
        for (i, p) in given {
            args[*i as usize] = lower(p, fts[*i as usize], tys);
        }
        DPat::Ctor(c, args)
    };
    match p {
        Pat::Wild | Pat::Bind(_, None) => DPat::Wild,
        Pat::Bind(_, Some(sub)) => lower(sub, t, tys),
        Pat::Int(v) => DPat::Ctor(Ctor::Range(*v, *v), Vec::new()),
        Pat::Range(a, b) => DPat::Ctor(Ctor::Range(*a, *b), Vec::new()),
        Pat::Bool(b) => DPat::Ctor(Ctor::Bool(*b), Vec::new()),
        Pat::Str(s) => DPat::Ctor(Ctor::Str(s.clone()), Vec::new()),
        Pat::Tuple(ps) => {
            let fts = tys.fields(t, &Ctor::Single);
            DPat::Ctor(Ctor::Single, ps.iter().zip(fts).map(|(p, ft)| lower(p, ft, tys)).collect())
        }
        Pat::Struct(_, fs) => fields(Ctor::Single, fs),
        Pat::Variant(_, v, fs) => fields(Ctor::Variant(*v), fs),
        Pat::Or(ps) => DPat::Or(ps.iter().map(|p| lower(p, t, tys)).collect()),
        // A borrow has one constructor, whose field is what it points to.
        Pat::Deref(p) => {
            let fts = tys.fields(t, &Ctor::Single);
            DPat::Ctor(Ctor::Single, vec![lower(p, fts[0], tys)])
        }
    }
}

type Row = Vec<DPat>;

/// Replaces rows whose first pattern is an or-pattern by one row per
/// alternative.
fn expand(rows: &[Row]) -> Vec<Row> {
    let mut out = Vec::new();
    for r in rows {
        match &r[0] {
            DPat::Or(alts) => {
                let split: Vec<Row> = alts
                    .iter()
                    .map(|a| {
                        let mut nr = vec![a.clone()];
                        nr.extend_from_slice(&r[1..]);
                        nr
                    })
                    .collect();
                out.extend(expand(&split));
            }
            _ => out.push(r.clone()),
        }
    }
    out
}

/// Whether every value built by `small` is built by `big`.
fn covers(big: &Ctor, small: &Ctor) -> bool {
    match (big, small) {
        (Ctor::Range(a, b), Ctor::Range(x, y)) => a <= x && y <= b,
        (a, b) => a == b,
    }
}

/// The rows that match values built by `c`, with `c`'s fields in place of
/// the first column.
fn specialize(rows: &[Row], c: &Ctor, arity: usize) -> Vec<Row> {
    let mut out = Vec::new();
    for r in expand(rows) {
        let mut nr = match &r[0] {
            DPat::Wild => vec![DPat::Wild; arity],
            DPat::Ctor(c2, args) if covers(c2, c) => args.clone(),
            DPat::Ctor(..) => continue,
            DPat::Or(_) => unreachable!("expanded"),
        };
        nr.extend_from_slice(&r[1..]);
        out.push(nr);
    }
    out
}

/// The rows whose first pattern matches anything, without that column.
fn default_rows(rows: &[Row]) -> Vec<Row> {
    expand(rows).into_iter().filter(|r| matches!(r[0], DPat::Wild)).map(|r| r[1..].to_vec()).collect()
}

fn head_ctors(rows: &[Row]) -> Vec<Ctor> {
    expand(rows)
        .into_iter()
        .filter_map(|r| match &r[0] {
            DPat::Ctor(c, _) => Some(c.clone()),
            _ => None,
        })
        .collect()
}

fn ranges(ctors: &[Ctor]) -> Vec<(i128, i128)> {
    ctors
        .iter()
        .filter_map(|c| match c {
            Ctor::Range(a, b) => Some((*a, *b)),
            _ => None,
        })
        .collect()
}

/// Splits `[lo, hi]` into maximal intervals that are each inside or outside
/// every one of `rs`.
fn split(lo: i128, hi: i128, rs: &[(i128, i128)]) -> Vec<(i128, i128)> {
    let mut cuts = vec![lo, hi + 1];
    for &(a, b) in rs {
        for c in [a, b + 1] {
            if lo < c && c <= hi {
                cuts.push(c);
            }
        }
    }
    cuts.sort_unstable();
    cuts.dedup();
    cuts.windows(2).map(|w| (w[0], w[1] - 1)).collect()
}

/// If `v` is useful with respect to `rows`, returns a witness: a vector of
/// patterns (one per column) describing values that `v` matches and no row
/// does.
fn useful(rows: &[Row], v: &[DPat], tys: &[Ty], ctx: &dyn Types) -> Option<Vec<DPat>> {
    if v.is_empty() {
        return rows.is_empty().then(Vec::new);
    }
    let t = tys[0];
    match &v[0] {
        DPat::Or(alts) => alts.iter().find_map(|a| {
            let mut nv = vec![a.clone()];
            nv.extend_from_slice(&v[1..]);
            useful(rows, &nv, tys, ctx)
        }),
        DPat::Ctor(Ctor::Range(x, y), _) => {
            // The column's ranges may cover parts of `x..=y`; each piece is
            // either covered by a row or not.
            let rs = ranges(&head_ctors(rows));
            split(*x, *y, &rs)
                .into_iter()
                .find_map(|(a, b)| useful_ctor(rows, &Ctor::Range(a, b), &[], v, tys, ctx))
        }
        DPat::Ctor(c, args) => useful_ctor(rows, c, args, v, tys, ctx),
        DPat::Wild => {
            let heads = head_ctors(rows);
            let (all, missing): (Vec<Ctor>, Option<Ctor>) = match ctx.shape(t) {
                Shape::Variants(n) => {
                    let all: Vec<Ctor> = (0..n as u32).map(Ctor::Variant).collect();
                    let missing = all.iter().find(|c| !heads.contains(c)).cloned();
                    (all, missing)
                }
                Shape::Bool => {
                    let all = vec![Ctor::Bool(false), Ctor::Bool(true)];
                    let missing = all.iter().find(|c| !heads.contains(c)).cloned();
                    (all, missing)
                }
                Shape::Single => (vec![Ctor::Single], None),
                Shape::Ints(lo, hi) => {
                    let rs = ranges(&heads);
                    let pieces = split(lo, hi, &rs);
                    let missing = pieces
                        .iter()
                        .find(|&&(a, b)| !rs.iter().any(|&(x, y)| x <= a && b <= y))
                        .map(|&(a, b)| Ctor::Range(a, b));
                    (pieces.into_iter().map(|(a, b)| Ctor::Range(a, b)).collect(), missing)
                }
                Shape::Infinite => (Vec::new(), Some(Ctor::Other)),
            };
            match missing {
                // Every constructor appears: try each.
                None => all.iter().find_map(|c| useful_ctor(rows, c, &[], v, tys, ctx)),
                // Some constructor appears in no row: only rows starting
                // with `_` can match its values.
                Some(c) => {
                    let rest = useful(&default_rows(rows), &v[1..], &tys[1..], ctx)?;
                    let arity = ctx.fields(t, &c).len();
                    let mut w = vec![DPat::Ctor(c, vec![DPat::Wild; arity])];
                    w.extend(rest);
                    Some(w)
                }
            }
        }
    }
}

/// Usefulness of `v`, whose first pattern is constructor `c` with fields
/// `args` (all `_` if empty).
fn useful_ctor(
    rows: &[Row],
    c: &Ctor,
    args: &[DPat],
    v: &[DPat],
    tys: &[Ty],
    ctx: &dyn Types,
) -> Option<Vec<DPat>> {
    let fts = ctx.fields(tys[0], c);
    let arity = fts.len();
    let mut nv = if args.is_empty() { vec![DPat::Wild; arity] } else { args.to_vec() };
    nv.extend_from_slice(&v[1..]);
    let mut ntys = fts;
    ntys.extend_from_slice(&tys[1..]);
    let w = useful(&specialize(rows, c, arity), &nv, &ntys, ctx)?;
    let (head, rest) = w.split_at(arity);
    let mut out = vec![DPat::Ctor(c.clone(), head.to_vec())];
    out.extend_from_slice(rest);
    Some(out)
}

pub struct Report {
    /// Indices of arms that no value can reach.
    pub unreachable: Vec<usize>,
    /// Up to three values no arm matches (empty if exhaustive).
    pub missing: Vec<DPat>,
}

/// Checks the arms of a match on a value of type `t`. Each arm is its
/// pattern and whether it has a guard (a guarded arm may fail, so it does
/// not count towards exhaustiveness).
pub fn check(arms: &[(DPat, bool)], t: Ty, ctx: &dyn Types) -> Report {
    let mut rows: Vec<Row> = Vec::new();
    let mut unreachable = Vec::new();
    for (i, (p, guarded)) in arms.iter().enumerate() {
        if useful(&rows, std::slice::from_ref(p), &[t], ctx).is_none() {
            unreachable.push(i);
        }
        if !guarded {
            rows.push(vec![p.clone()]);
        }
    }
    let mut missing: Vec<DPat> = Vec::new();
    while missing.len() < 3 {
        let Some(w) = useful(&rows, &[DPat::Wild], &[t], ctx) else { break };
        let w = w.into_iter().next().unwrap();
        if missing.contains(&w) {
            break;
        }
        rows.push(vec![w.clone()]);
        missing.push(w);
    }
    Report { unreachable, missing }
}

#[cfg(test)]
mod tests {
    use super::*;

    /// Test types: `Ty::Bool`, `Ty::Int(U8)`, an enum `Ty::Enum(0)` with
    /// variants A, B(bool), C, and tuples `Ty::Tuple(0)` = (bool, u8).
    struct T;
    impl Types for T {
        fn shape(&self, t: Ty) -> Shape {
            match t {
                Ty::Bool => Shape::Bool,
                Ty::Int(_) => Shape::Ints(0, 255),
                Ty::Enum(_) => Shape::Variants(3),
                Ty::Tuple(_) => Shape::Single,
                _ => Shape::Infinite,
            }
        }
        fn fields(&self, t: Ty, c: &Ctor) -> Vec<Ty> {
            match (t, c) {
                (Ty::Enum(_), Ctor::Variant(1)) => vec![Ty::Bool],
                (Ty::Tuple(_), Ctor::Single) => vec![Ty::Bool, Ty::Int(crate::ir::IntTy::U8)],
                _ => Vec::new(),
            }
        }
    }

    fn range(a: i128, b: i128) -> DPat {
        DPat::Ctor(Ctor::Range(a, b), Vec::new())
    }

    fn v(i: u32, args: Vec<DPat>) -> DPat {
        DPat::Ctor(Ctor::Variant(i), args)
    }

    #[test]
    fn integer_ranges_cover_the_domain() {
        let u8_ = Ty::Int(crate::ir::IntTy::U8);
        let r = check(&[(range(0, 99), false), (range(100, 255), false)], u8_, &T);
        assert!(r.missing.is_empty() && r.unreachable.is_empty());
        let r = check(&[(range(0, 99), false), (range(101, 255), false)], u8_, &T);
        assert_eq!(r.missing, vec![range(100, 100)]);
        // Overlapping ranges: the second covers nothing new.
        let r = check(&[(range(0, 200), false), (range(10, 20), false), (DPat::Wild, false)], u8_, &T);
        assert_eq!(r.unreachable, vec![1]);
    }

    #[test]
    fn nested_variants_and_guards() {
        let e = Ty::Enum(0);
        let tru = DPat::Ctor(Ctor::Bool(true), Vec::new());
        let r = check(&[(v(0, vec![]), false), (v(1, vec![tru]), false), (v(2, vec![]), false)], e, &T);
        let fls = DPat::Ctor(Ctor::Bool(false), Vec::new());
        assert_eq!(r.missing, vec![v(1, vec![fls])]);
        // A guarded catch-all does not make the match exhaustive.
        let r = check(&[(v(0, vec![]), false), (DPat::Wild, true)], e, &T);
        assert_eq!(r.missing.len(), 2);
    }

    #[test]
    fn tuples_and_or_patterns() {
        let t = Ty::Tuple(0);
        let tru = DPat::Ctor(Ctor::Bool(true), Vec::new());
        let fls = DPat::Ctor(Ctor::Bool(false), Vec::new());
        let row = |b: DPat, n: DPat| DPat::Ctor(Ctor::Single, vec![b, n]);
        let r = check(
            &[
                (row(tru.clone(), DPat::Wild), false),
                (row(fls.clone(), DPat::Or(vec![range(0, 9), range(10, 255)])), false),
                (row(DPat::Wild, range(5, 5)), false),
            ],
            t,
            &T,
        );
        assert!(r.missing.is_empty());
        assert_eq!(r.unreachable, vec![2]);
    }
}
