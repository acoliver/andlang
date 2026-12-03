//! Built-in derives ([trait.derive]): `@derive(...)` on a struct or enum
//! becomes ordinary impl blocks, generated as Andlang source and compiled
//! with the program. Types in the generated code are copied from the
//! declaration's source text, so they resolve exactly as written there.
//!
//! The generated text follows the user file in the compiled source; the
//! driver maps diagnostics inside it back to the `@derive` attribute.

use crate::ast::{self, ItemKind, StructKind};
use crate::source::Span;
use std::fmt::Write as _;

/// The traits stage0 derives.
pub const DERIVABLE: &[&str] = &["PartialEq", "Eq", "PartialOrd", "Ord", "Clone", "Default", "Debug", "Hash"];

/// Generated code: its text range in the generated source, the span it is
/// reported at (a `@derive` attribute, or a test), and what it is, for
/// messages ("the derived `Clone` impl").
pub struct Derived {
    pub start: usize,
    pub end: usize,
    pub attr: Span,
    pub context: String,
}

struct Field {
    /// Field name, for named fields.
    name: Option<String>,
}

struct Variant {
    name: String,
    fields: Vec<Field>,
}

enum Shape {
    Struct(StructKind, Vec<Field>),
    Enum(Vec<Variant>),
}

/// Generates the impls of all derives in `file`. `text` is the source the
/// file was parsed from. Unknown or unsupported trait names are reported by
/// the checker (via the attribute), not here.
pub fn generate(file: &ast::File, text: &str) -> (String, Vec<Derived>) {
    let mut out = String::new();
    let mut derived = Vec::new();
    for item in &file.items {
        let (name, generics, derives, shape) = match &item.kind {
            ItemKind::Struct(s) => {
                let fields = match &s.kind {
                    StructKind::Named(fs) => {
                        fs.iter().map(|f| Field { name: Some(f.name.name.clone()) }).collect()
                    }
                    StructKind::Tuple(ts) => ts.iter().map(|_| Field { name: None }).collect(),
                    StructKind::Unit => Vec::new(),
                };
                let kind = match &s.kind {
                    StructKind::Named(_) => StructKind::Named(Vec::new()),
                    StructKind::Tuple(_) => StructKind::Tuple(Vec::new()),
                    StructKind::Unit => StructKind::Unit,
                };
                (&s.name, &s.generics, &s.derives, Shape::Struct(kind, fields))
            }
            ItemKind::Enum(e) => {
                let vs = e
                    .variants
                    .iter()
                    .map(|v| Variant {
                        name: v.name.name.clone(),
                        fields: v
                            .fields
                            .iter()
                            .flatten()
                            .map(|f| Field { name: f.name.as_ref().map(|n| n.name.clone()) })
                            .collect(),
                    })
                    .collect();
                (&e.name, &e.generics, &e.derives, Shape::Enum(vs))
            }
            _ => continue,
        };
        for d in derives {
            if !DERIVABLE.contains(&d.name.as_str()) {
                continue;
            }
            let start = out.len();
            let header = impl_header(&d.name, &name.name, generics, text);
            let body = match d.name.as_str() {
                "PartialEq" => partial_eq(&shape),
                "Eq" => String::new(),
                "PartialOrd" => ordering(&shape, true),
                "Ord" => ordering(&shape, false),
                "Clone" => clone(&name.name, &shape),
                "Default" => default(&name.name, &shape),
                "Debug" => debug(&name.name, &shape),
                "Hash" => hash(&shape),
                _ => unreachable!(),
            };
            let _ = writeln!(out, "{} {{\n{}}}", header, body);
            let context = format!("the derived `{}` impl", d.name);
            derived.push(Derived { start, end: out.len(), attr: d.span, context });
        }
    }
    (out, derived)
}

/// `impl[T: Bound + Trait] Trait for Name[T]`.
fn impl_header(tr: &str, name: &str, generics: &[ast::GenericParam], text: &str) -> String {
    if generics.is_empty() {
        return format!("impl {} for {}", tr, name);
    }
    let params: Vec<String> = generics
        .iter()
        .map(|g| {
            let mut bounds: Vec<String> = g.bounds.iter().map(|b| span_text(text, b.span())).collect();
            bounds.push(tr.to_string());
            format!("{}: {}", g.name.name, bounds.join(" + "))
        })
        .collect();
    let args: Vec<&str> = generics.iter().map(|g| g.name.name.as_str()).collect();
    format!("impl[{}] {} for {}[{}]", params.join(", "), tr, name, args.join(", "))
}

fn span_text(text: &str, s: Span) -> String {
    text[s.start..s.end].to_string()
}

/// The access to field `i` of a struct value.
fn access(base: &str, f: &Field, i: usize) -> String {
    match &f.name {
        Some(n) => format!("{}.{}", base, n),
        None => format!("{}.{}", base, i),
    }
}

/// `.V(a0, a1)` for a variant's pattern with bindings `prefix0`, ...
fn variant_pat(v: &Variant, prefix: &str) -> String {
    if v.fields.is_empty() {
        return format!(".{}", v.name);
    }
    let binds: Vec<String> = (0..v.fields.len()).map(|i| format!("{}{}", prefix, i)).collect();
    format!(".{}({})", v.name, binds.join(", "))
}

fn partial_eq(shape: &Shape) -> String {
    let mut s = String::from("    fn eq(self, other: Self) -> bool {\n");
    match shape {
        Shape::Struct(_, fields) => {
            let parts: Vec<String> = fields
                .iter()
                .enumerate()
                .map(|(i, f)| format!("{} == {}", access("self", f, i), access("other", f, i)))
                .collect();
            let _ =
                writeln!(s, "        {}", if parts.is_empty() { "true".into() } else { parts.join(" && ") });
        }
        Shape::Enum(vs) => {
            s.push_str("        match self {\n");
            for v in vs {
                let mut conds: Vec<String> =
                    (0..v.fields.len()).map(|i| format!("a{} == b{}", i, i)).collect();
                if conds.is_empty() {
                    conds.push("true".into());
                }
                let _ = writeln!(
                    s,
                    "            {} => if other is {} {{ {} }} else {{ false }},",
                    variant_pat(v, "a"),
                    variant_pat(v, "b"),
                    conds.join(" && ")
                );
            }
            s.push_str("        }\n");
        }
    }
    s.push_str("    }\n");
    s
}

/// `partial_cmp` (`partial`) or `cmp`: lexicographic.
fn ordering(shape: &Shape, partial: bool) -> String {
    let (sig, m, equal, differs) = if partial {
        (
            "fn partial_cmp(self, other: Self) -> Ordering?",
            "partial_cmp",
            "Some(.Equal)",
            "!(c is Some(.Equal))",
        )
    } else {
        ("fn cmp(self, other: Self) -> Ordering", "cmp", ".Equal", "!c.is_eq()")
    };
    let mut s = format!("    {} {{\n", sig);
    match shape {
        Shape::Struct(_, fields) => {
            for (i, f) in fields.iter().enumerate() {
                let _ = writeln!(
                    s,
                    "        const c{} = {}.{}({})",
                    i,
                    access("self", f, i),
                    m,
                    access("other", f, i)
                );
                let _ = writeln!(
                    s,
                    "        if {} {{\n            return c{}\n        }}",
                    differs.replace('c', &format!("c{}", i)),
                    i
                );
            }
            let _ = writeln!(s, "        {}", equal);
        }
        Shape::Enum(vs) => {
            // Variant indices first, then the payloads of equal variants.
            let index = |who: &str| {
                let arms: Vec<String> = vs
                    .iter()
                    .enumerate()
                    .map(|(k, v)| {
                        let pat = if v.fields.is_empty() {
                            format!(".{}", v.name)
                        } else {
                            format!(".{}(..)", v.name)
                        };
                        format!("{} => {}", pat, k)
                    })
                    .collect();
                format!("match {} {{ {} }}", who, arms.join(", "))
            };
            let _ = writeln!(s, "        const ia: u32 = {}", index("self"));
            let _ = writeln!(s, "        const ib: u32 = {}", index("other"));
            let wrap = |e: &str| if partial { format!("Some({})", e) } else { e.to_string() };
            let _ =
                writeln!(s, "        if ia != ib {{\n            return {}\n        }}", wrap("ia.cmp(ib)"));
            s.push_str("        match self {\n");
            for v in vs {
                if v.fields.is_empty() {
                    let _ = writeln!(s, "            .{} => {},", v.name, equal);
                    continue;
                }
                let _ = writeln!(s, "            {} => {{", variant_pat(v, "a"));
                let _ = writeln!(s, "                if other is {} {{", variant_pat(v, "b"));
                for i in 0..v.fields.len() {
                    let _ = writeln!(s, "                    const c{} = a{}.{}(b{})", i, i, m, i);
                    let _ = writeln!(
                        s,
                        "                    if {} {{\n                        return c{}\n                    }}",
                        differs.replace('c', &format!("c{}", i)),
                        i
                    );
                }
                s.push_str("                }\n");
                let _ = writeln!(s, "                {}\n            }}", equal);
            }
            s.push_str("        }\n");
        }
    }
    s.push_str("    }\n");
    s
}

/// `Name { a: e0, b: e1 }` / `Name(e0, e1)` / `Name` for a struct shape.
fn construct(
    name: &str,
    kind: &StructKind,
    fields: &[Field],
    value: impl Fn(usize, &Field) -> String,
) -> String {
    match kind {
        StructKind::Named(_) => {
            let parts: Vec<String> = fields
                .iter()
                .enumerate()
                .map(|(i, f)| format!("{}: {}", f.name.as_deref().unwrap(), value(i, f)))
                .collect();
            if parts.is_empty() {
                format!("{} {{}}", name)
            } else {
                format!("{} {{ {} }}", name, parts.join(", "))
            }
        }
        StructKind::Tuple(_) => {
            let parts: Vec<String> = fields.iter().enumerate().map(|(i, f)| value(i, f)).collect();
            format!("{}({})", name, parts.join(", "))
        }
        StructKind::Unit => name.to_string(),
    }
}

/// The fields in declaration order; for an enum, the variant index first.
fn hash(shape: &Shape) -> String {
    let mut s = String::from("    fn hash(self, mut h: Hasher) {\n");
    match shape {
        Shape::Struct(_, fields) => {
            for (i, f) in fields.iter().enumerate() {
                let _ = writeln!(s, "        {}.hash(mut h)", access("self", f, i));
            }
        }
        Shape::Enum(vs) => {
            s.push_str("        match self {\n");
            for (k, v) in vs.iter().enumerate() {
                let _ = writeln!(s, "            {} => {{", variant_pat(v, "a"));
                let _ = writeln!(s, "                h.write_u64({})", k);
                for i in 0..v.fields.len() {
                    let _ = writeln!(s, "                a{}.hash(mut h)", i);
                }
                s.push_str("            }\n");
            }
            s.push_str("        }\n");
        }
    }
    s.push_str("    }\n");
    s
}

fn clone(name: &str, shape: &Shape) -> String {
    let mut s = String::from("    fn clone(self) -> Self {\n");
    match shape {
        Shape::Struct(kind, fields) => {
            let _ = writeln!(
                s,
                "        {}",
                construct(name, kind, fields, |i, f| format!("{}.clone()", access("self", f, i)))
            );
        }
        Shape::Enum(vs) => {
            s.push_str("        match self {\n");
            for v in vs {
                let rhs = if v.fields.is_empty() {
                    format!("Self.{}", v.name)
                } else {
                    let parts: Vec<String> = (0..v.fields.len()).map(|i| format!("a{}.clone()", i)).collect();
                    format!("Self.{}({})", v.name, parts.join(", "))
                };
                let _ = writeln!(s, "            {} => {},", variant_pat(v, "a"), rhs);
            }
            s.push_str("        }\n");
        }
    }
    s.push_str("    }\n");
    s
}

fn default(name: &str, shape: &Shape) -> String {
    let mut s = String::from("    fn default() -> Self {\n");
    match shape {
        Shape::Struct(kind, fields) => {
            let _ = writeln!(
                s,
                "        {}",
                construct(name, kind, fields, |_, _| "Default.default()".to_string())
            );
        }
        // The checker reports a first variant with a payload (E0715).
        Shape::Enum(vs) => match vs.first() {
            Some(v) if v.fields.is_empty() => {
                let _ = writeln!(s, "        Self.{}", v.name);
            }
            _ => s.push_str("        panic(\"no default\")\n"),
        },
    }
    s.push_str("    }\n");
    s
}

fn debug(name: &str, shape: &Shape) -> String {
    let mut s = String::from("    fn fmt(self, mut f: Formatter) -> Result[(), FmtError] {\n");
    let named = |base: &dyn Fn(usize, &Field) -> String, fields: &[Field]| -> String {
        let parts: Vec<String> = fields
            .iter()
            .enumerate()
            .map(|(i, fl)| match &fl.name {
                Some(n) => format!("{}: {{{}:?}}", n, base(i, fl)),
                None => format!("{{{}:?}}", base(i, fl)),
            })
            .collect();
        parts.join(", ")
    };
    match shape {
        Shape::Struct(kind, fields) => {
            let text = match kind {
                StructKind::Named(_) if fields.is_empty() => format!("{} {{{{}}}}", name),
                StructKind::Named(_) => {
                    format!("{} {{{{ {} }}}}", name, named(&|i, fl| access("self", fl, i), fields))
                }
                StructKind::Tuple(_) => {
                    format!("{}({})", name, named(&|i, fl| access("self", fl, i), fields))
                }
                StructKind::Unit => name.to_string(),
            };
            let _ = writeln!(s, "        f.write_str(\"{}\")", text);
        }
        Shape::Enum(vs) => {
            s.push_str("        match self {\n");
            for v in vs {
                let text = if v.fields.is_empty() {
                    v.name.clone()
                } else {
                    format!("{}({})", v.name, named(&|i, _| format!("a{}", i), &v.fields))
                };
                let _ = writeln!(s, "            {} => f.write_str(\"{}\"),", variant_pat(v, "a"), text);
            }
            s.push_str("        }\n");
        }
    }
    s.push_str("    }\n");
    s
}
