//! Conditional compilation ([ct.cfg]).
//!
//! The parser records each item's `@cfg(...)` predicates; this phase then
//! removes the items whose predicates do not hold, before imports are
//! resolved and names are bound. Removed items must still parse, but are
//! otherwise never looked at, so platform-specific alternatives may define
//! the same name.

use crate::ast::{CfgPred, File};

/// The facts `@cfg` predicates are evaluated against. They are the same for
/// every package in a build.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct Config {
    /// `target_os`, e.g. `"linux"` or `"macos"`.
    pub target_os: &'static str,
    /// `target_arch`, e.g. `"aarch64"` or `"x86_64"`.
    pub target_arch: &'static str,
    /// `target_family`, e.g. `"unix"` or `"windows"`.
    pub target_family: &'static str,
    /// True in debug builds (not `--release`).
    pub debug_assertions: bool,
    /// True when compiling tests (`andlang test`, [items.test]).
    pub test: bool,
    /// The root package is a library package ([pkg.manifest]): its root
    /// module is `src/lib.and`, and it has no `main`.
    pub library_package: bool,
}

impl Config {
    /// Stage0 compiles for the machine it runs on: the C compiler targets
    /// the host.
    pub fn host(debug_assertions: bool) -> Config {
        Config {
            target_os: std::env::consts::OS,
            target_arch: std::env::consts::ARCH,
            target_family: std::env::consts::FAMILY,
            debug_assertions,
            test: false,
            library_package: false,
        }
    }

    pub fn holds(&self, p: &CfgPred) -> bool {
        match p {
            CfgPred::Flag(name) => match name.name.as_str() {
                "test" => self.test,
                "debug_assertions" => self.debug_assertions,
                _ => unreachable!("the parser accepts only known flags"),
            },
            CfgPred::Is(key, value) => {
                let actual = match key.name.as_str() {
                    "target_os" => self.target_os,
                    "target_arch" => self.target_arch,
                    "target_family" => self.target_family,
                    _ => unreachable!("the parser accepts only known keys"),
                };
                actual == value
            }
            CfgPred::All(ps) => ps.iter().all(|p| self.holds(p)),
            CfgPred::Any(ps) => ps.iter().any(|p| self.holds(p)),
            CfgPred::Not(p) => !self.holds(p),
        }
    }

    /// Removes the items of `file` that are not configured in.
    pub fn configure(&self, file: &mut File) {
        file.items.retain(|item| item.cfg.iter().all(|p| self.holds(p)));
    }
}
