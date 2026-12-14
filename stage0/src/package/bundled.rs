//! Source modules shipped with the compiler and addressed through `std.*`.

const MODULES: &[(&str, &str)] = &[
    ("env", include_str!("../../std/env.and")),
    ("fs", include_str!("../../std/fs.and")),
    ("io", include_str!("../../std/io.and")),
    ("path", include_str!("../../std/path.and")),
    ("process", include_str!("../../std/process.and")),
    ("slice", include_str!("../../std/slice.and")),
];

pub(super) fn source(module: &str) -> Option<&'static str> {
    MODULES.iter().find_map(|(name, source)| (*name == module).then_some(*source))
}
