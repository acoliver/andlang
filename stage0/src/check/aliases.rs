//! Type aliases ([items.alias]): transparent names for types, resolved where
//! they are declared.

use super::*;

impl Globals<'_> {
    /// The type alias `i` names with `args` for its parameters ([items.alias]).
    /// Its target resolves where the alias is declared, seeing only the
    /// alias's own parameters; a cycle of aliases is E0411.
    pub(super) fn alias_type(&mut self, i: usize, args: &[Ty], span: Span) -> Ty {
        let decl = self.aliases[i].decl;
        let n = decl.generics.len();
        if args.len() != n {
            let name = &decl.name.name;
            let (code, msg) = match (n, args.len()) {
                (0, _) => ("E0401", format!("`{name}` is not generic")),
                (_, 0) => {
                    ("E0402", format!("`{name}` needs {n} type argument{}", if n == 1 { "" } else { "s" }))
                }
                (_, given) => (
                    "E0402",
                    format!(
                        "`{name}` takes {n} type argument{} but {given} were given",
                        if n == 1 { "" } else { "s" }
                    ),
                ),
            };
            self.diags.push(Diagnostic::error(code, span, msg));
            return Ty::Error;
        }
        match self.aliases[i].state {
            AliasState::Cyclic => return Ty::Error,
            AliasState::Resolving => {
                self.aliases[i].state = AliasState::Cyclic;
                let msg = format!("the type alias `{}` refers to itself", decl.name.name);
                self.diags.push(Diagnostic::error("E0411", decl.name.span, msg));
                return Ty::Error;
            }
            AliasState::Idle => {}
        }
        self.aliases[i].state = AliasState::Resolving;
        let env = std::mem::take(&mut self.env);
        self.env.extend(decl.generics.iter().map(|g| g.name.name.clone()).zip(args.iter().copied()));
        let prev = self.view_for(decl.name.span);
        let t = self.resolve_type(&decl.ty, None);
        self.set_view(prev);
        self.env = env;
        if self.aliases[i].state == AliasState::Resolving {
            self.aliases[i].state = AliasState::Idle;
        }
        t
    }

    /// The struct a non-generic alias names, for struct literals and patterns.
    pub(super) fn alias_struct(&mut self, i: usize, span: Span) -> Option<u32> {
        match self.alias_type(i, &[], span) {
            Ty::Struct(s) => Some(s),
            _ => None,
        }
    }

    /// Resolves every alias once, so that an unused alias's errors are
    /// reported too; a generic alias with its own parameters.
    pub(super) fn check_aliases(&mut self) {
        for i in 0..self.aliases.len() {
            let decl = self.aliases[i].decl;
            let prev = self.view_for(decl.name.span);
            let params = self.new_params(&decl.generics);
            self.set_view(prev);
            let args: Vec<Ty> = params.into_iter().map(Ty::Param).collect();
            self.alias_type(i, &args, decl.name.span);
        }
    }
}
