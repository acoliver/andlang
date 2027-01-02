//! Lang items ([attr.lang]): the standard-library items that the language's
//! rules refer to. The library marks each with `@lang("name")`. The checker
//! finds them through this table, never by their spelling.

use super::*;

/// The roles a library item can have.
#[derive(Clone, Copy, PartialEq, Eq, Hash, Debug)]
pub(super) enum Lang {
    // Traits behind operators, formatting, `clone` and derives.
    PartialEq,
    Eq,
    PartialOrd,
    Ord,
    Clone,
    Default,
    Display,
    Debug,
    Hash,
    Drop,
    From,
    // The iteration protocol ([trait.iter]).
    Iterator,
    Iterable,
    IterableMut,
    IntoIterator,
    // `a[i]` on library types ([expr.index]).
    Index,
    IndexMut,
    // Types.
    Option,
    Result,
    List,
    FmtError,
    // C strings ([ffi.cstr]): the type of `c"..."`, and the function that
    // builds one from the literal's bytes and NUL.
    CStr,
    CStrLiteral,
    // Functions behind `std` paths (stage0 has no modules).
    MemTakeOut,
    OptionExpect,
    ResultExpect,
}

/// The attribute name of each role.
const NAMES: &[(Lang, &str)] = &[
    (Lang::PartialEq, "partial_eq"),
    (Lang::Eq, "eq"),
    (Lang::PartialOrd, "partial_ord"),
    (Lang::Ord, "ord"),
    (Lang::Clone, "clone"),
    (Lang::Default, "default"),
    (Lang::Display, "display"),
    (Lang::Debug, "debug"),
    (Lang::Hash, "hash"),
    (Lang::Drop, "drop"),
    (Lang::From, "from"),
    (Lang::Iterator, "iterator"),
    (Lang::Iterable, "iterable"),
    (Lang::IterableMut, "iterable_mut"),
    (Lang::IntoIterator, "into_iterator"),
    (Lang::Index, "index"),
    (Lang::IndexMut, "index_mut"),
    (Lang::Option, "option"),
    (Lang::Result, "result"),
    (Lang::List, "list"),
    (Lang::FmtError, "fmt_error"),
    (Lang::CStr, "cstr"),
    (Lang::CStrLiteral, "cstr_literal"),
    (Lang::MemTakeOut, "std.mem.take_out"),
    (Lang::OptionExpect, "option.expect"),
    (Lang::ResultExpect, "result.expect"),
];

/// The traits `@derive` can generate, by the name a derive list uses
/// ([trait.derive]).
const DERIVABLE: &[(&str, Lang)] = &[
    ("PartialEq", Lang::PartialEq),
    ("Eq", Lang::Eq),
    ("PartialOrd", Lang::PartialOrd),
    ("Ord", Lang::Ord),
    ("Clone", Lang::Clone),
    ("Default", Lang::Default),
    ("Debug", Lang::Debug),
    ("Hash", Lang::Hash),
];

impl Lang {
    fn from_name(name: &str) -> Option<Lang> {
        NAMES.iter().find(|(_, n)| *n == name).map(|(l, _)| *l)
    }

    pub(super) fn name(self) -> &'static str {
        NAMES.iter().find(|(l, _)| *l == self).map(|(_, n)| *n).unwrap()
    }

    /// The trait a derive list names, if it can be derived.
    pub(super) fn derivable(name: &str) -> Option<Lang> {
        DERIVABLE.iter().find(|(n, _)| *n == name).map(|(_, l)| *l)
    }
}

impl<'a> Globals<'a> {
    /// Records the `@lang` attribute of an item: E0920 outside the standard
    /// library, for an unknown name, or for a name given twice.
    pub(super) fn register_lang(&mut self, item: &ast::Item, entry: Item) {
        let Some(attr) = &item.lang else { return };
        if !self.is_std(attr.span) {
            let d = Diagnostic::error("E0920", attr.span, "`@lang` is reserved for the standard library");
            self.diags.push(d);
            return;
        }
        let Some(lang) = Lang::from_name(&attr.name) else {
            let msg = format!("unknown lang item `{}`", attr.name);
            self.diags.push(Diagnostic::error("E0920", attr.span, msg));
            return;
        };
        if self.lang.insert(lang, entry).is_some() {
            let msg = format!("the lang item `{}` is defined more than once", attr.name);
            self.diags.push(Diagnostic::error("E0920", attr.span, msg));
        }
    }

    pub(super) fn lang_trait(&self, l: Lang) -> Option<u32> {
        match self.lang.get(&l) {
            Some(Item::Trait(t)) => Some(*t),
            _ => None,
        }
    }

    pub(super) fn lang_struct(&self, l: Lang) -> Option<u32> {
        match self.lang.get(&l) {
            Some(Item::Struct(s)) => Some(*s),
            _ => None,
        }
    }

    pub(super) fn lang_enum(&self, l: Lang) -> Option<u32> {
        match self.lang.get(&l) {
            Some(Item::Enum(e)) => Some(*e),
            _ => None,
        }
    }

    /// The library declaration of `Option` or `Result`, whose instances are
    /// `ir::Generic::Option` / `Result`.
    pub(super) fn builtin_enum_decl(&self, g: ir::Generic) -> Option<&'a ast::EnumDecl> {
        let l = match g {
            ir::Generic::Option => Lang::Option,
            ir::Generic::Result => Lang::Result,
            ir::Generic::User(_) => return None,
        };
        self.enums[self.lang_enum(l)? as usize].decl
    }

    /// The role an enum template has as `Option` or `Result`.
    pub(super) fn builtin_role(&self, tpl: u32) -> Option<ir::Generic> {
        if self.lang_enum(Lang::Option) == Some(tpl) {
            Some(ir::Generic::Option)
        } else if self.lang_enum(Lang::Result) == Some(tpl) {
            Some(ir::Generic::Result)
        } else {
            None
        }
    }

    /// The name `Option` / `Result` is declared with.
    pub(super) fn generic_name(&self, g: ir::Generic) -> String {
        match g {
            ir::Generic::User(tpl) => self.enums[tpl as usize].name.clone(),
            _ => self.builtin_enum_decl(g).map_or_else(String::new, |d| d.name.name.clone()),
        }
    }

    pub(super) fn lang_fn(&self, l: Lang) -> Option<usize> {
        match self.lang.get(&l) {
            Some(Item::Fn(f)) => Some(*f),
            _ => None,
        }
    }

    /// The name the library declares a lang trait with, for messages.
    pub(super) fn lang_trait_name(&self, l: Lang) -> String {
        match self.lang_trait(l) {
            Some(t) => self.traits[t as usize].decl.name.name.clone(),
            None => l.name().to_string(),
        }
    }

    /// Whether the trait an impl names is the lang trait `l`.
    pub(super) fn names_lang_trait(&self, t: &ast::TypeExpr, l: Lang) -> bool {
        let ast::TypeExpr::Path(p, _) = t else { return false };
        let [name] = p.as_slice() else { return false };
        matches!(self.items.get(&name.name), Some(Item::Trait(t)) if Some(*t) == self.lang_trait(l))
    }

    /// The role of trait `tid`, if it has one.
    pub(super) fn trait_lang(&self, tid: u32) -> Option<Lang> {
        self.lang.iter().find(|(_, e)| matches!(e, Item::Trait(t) if *t == tid)).map(|(l, _)| *l)
    }

    /// The role of function `f`, if it has one.
    pub(super) fn fn_lang(&self, f: usize) -> Option<Lang> {
        self.lang.iter().find(|(_, e)| matches!(e, Item::Fn(x) if *x == f)).map(|(l, _)| *l)
    }
}
