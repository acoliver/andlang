//! Source modules shipped with the compiler and addressed through `std.*`.

const MODULES: &[(&str, &str)] = &[("path", include_str!("../../std/path.and"))];

pub(super) fn source(module: &str) -> Option<&'static str> {
    MODULES.iter().find_map(|(name, source)| (*name == module).then_some(*source))
}
