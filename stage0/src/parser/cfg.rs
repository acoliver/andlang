//! `@cfg(predicate)` ([ct.cfg]).

use super::*;

impl Parser {
    /// `(predicate)` after `@cfg`.
    pub(super) fn cfg_attr(&mut self) -> PResult<CfgPred> {
        self.expect_punct("(")?;
        let pred = self.cfg_pred()?;
        self.expect_punct(")")?;
        Ok(pred)
    }

    /// `test`, `debug_assertions`, `target_os = "..."`, `target_arch = "..."`,
    /// `target_family = "..."`, or `all(...)`, `any(...)`, `not(...)`.
    fn cfg_pred(&mut self) -> PResult<CfgPred> {
        let name = self.ident("a `@cfg` predicate")?;
        match name.name.as_str() {
            "test" | "debug_assertions" => Ok(CfgPred::Flag(name)),
            "target_os" | "target_arch" | "target_family" => {
                self.expect_punct("=")?;
                let value = match &self.tok().kind {
                    TokenKind::Str(lit) if lit.kind == StrKind::Plain => match lit.parts.as_slice() {
                        [StrPart::Text(t)] => t.clone(),
                        [] => String::new(),
                        _ => return self.unexpected("a plain string literal"),
                    },
                    _ => return self.unexpected("a string literal"),
                };
                self.bump();
                Ok(CfgPred::Is(name, value))
            }
            "all" | "any" | "not" => {
                self.expect_punct("(")?;
                let mut preds = Vec::new();
                while !self.tok().is_punct(")") {
                    preds.push(self.cfg_pred()?);
                    if !self.eat_punct(",") && !self.tok().is_punct(")") {
                        return self.unexpected("`,` or `)`");
                    }
                }
                self.bump(); // )
                match name.name.as_str() {
                    "all" => Ok(CfgPred::All(preds)),
                    "any" => Ok(CfgPred::Any(preds)),
                    _ if preds.len() == 1 => Ok(CfgPred::Not(Box::new(preds.pop().unwrap()))),
                    _ => {
                        self.error("E0203", name.span, "`not(...)` takes exactly one predicate");
                        Err(())
                    }
                }
            }
            other => {
                let msg = format!(
                    "unknown `@cfg` predicate `{other}`; expected `target_os`, `target_arch`, `target_family`, `test`, `debug_assertions`, `all`, `any` or `not`"
                );
                self.error("E0203", name.span, msg);
                Err(())
            }
        }
    }
}
