//! Driver: reading sources, running the compiler phases, invoking the C
//! compiler, and the build cache.

use crate::diag::{self, Diagnostic, Diagnostics, Format};
use crate::source::{SourceFile, Span};
use crate::{ast, check, derive, emit_c, flow, ir, lexer, parser};
use std::fmt;
use std::path::{Path, PathBuf};
use std::process::Command;
use std::time::{Duration, Instant};

pub enum LoadError {
    /// E0003: the file could not be read at all.
    Unreadable(String),
    /// E0101 at a byte offset; the file is returned with invalid bytes
    /// replaced so the location can be shown.
    NotUtf8(SourceFile, usize),
}

pub fn load(path: &str) -> Result<SourceFile, LoadError> {
    let bytes =
        std::fs::read(path).map_err(|e| LoadError::Unreadable(format!("cannot read `{}`: {}", path, e)))?;
    let bytes = bytes.strip_prefix("\u{feff}".as_bytes()).unwrap_or(&bytes).to_vec();
    match String::from_utf8(bytes) {
        Ok(text) => Ok(SourceFile::new(path, text)),
        Err(e) => {
            let at = e.utf8_error().valid_up_to();
            let text = String::from_utf8_lossy(e.as_bytes()).into_owned();
            Err(LoadError::NotUtf8(SourceFile::new(path, text), at))
        }
    }
}

pub fn utf8_error(at: usize) -> Diagnostic {
    Diagnostic::error("E0101", Span::new(at, at + 1), "source file is not valid UTF-8")
}

/// Package and module names used for symbol mangling: the file stem.
pub fn unit_name(path: &str) -> String {
    Path::new(path).file_stem().map(|s| s.to_string_lossy().into_owned()).unwrap_or_else(|| "main".into())
}

// Keep the combined source and its diagnostic file boundaries in sync.
macro_rules! prelude {
    ($($path:literal),+ $(,)?) => {
        /// The standard prelude, compiled with every program ([std.prelude]).
        pub const PRELUDE: &str = concat!($(include_str!(concat!("../", $path))),+);
        const STD_SOURCES: &[(&str, &str)] = &[$(($path, include_str!(concat!("../", $path)))),+];
    };
}

prelude!(
    "std/prelude.and",
    "std/primitives.and",
    "std/tuple_cmp.and",
    "std/tuple_clone_fmt_hash.and",
    "std/list.and",
    "std/map.and",
    "std/arena.and",
);

pub struct Compiled {
    pub c_source: Option<String>,
    pub diags: Diagnostics,
    std_base: Option<usize>,
}

impl Compiled {
    pub fn render_diagnostics(&self, file: &SourceFile, format: Format) -> String {
        self.diags.items.iter().map(|d| self.render_diagnostic(d, file, format)).collect()
    }

    fn render_diagnostic(&self, d: &Diagnostic, file: &SourceFile, format: Format) -> String {
        let locate = |span| {
            if let Some((path, text, span)) = self.std_base.and_then(|base| library_span(span, base)) {
                let source = SourceFile::new(path, text.into());
                let (line, column) = source.line_col(span.start);
                Some(diag::Location { path, span, line, column })
            } else {
                diag::location_in(file, span)
            }
        };
        if let Some(base) = self.std_base {
            if let Some((path, text, span)) = library_span(d.span, base) {
                let d = Diagnostic { span, ..d.clone() };
                return diag::render_with_locations(&d, &SourceFile::new(path, text.into()), format, locate);
            }
        }
        diag::render_with_locations(d, file, format, locate)
    }
}

fn library_span(span: Span, mut base: usize) -> Option<(&'static str, &'static str, Span)> {
    for &(path, text) in STD_SOURCES {
        let end = base + text.len();
        if (base..end).contains(&span.start) {
            return Some((path, text, Span::new(span.start - base, span.end.min(end) - base)));
        }
        base = end;
    }
    None
}

#[derive(Clone, Copy, PartialEq, Eq)]
pub enum CompileMode {
    SyntaxOnly,
    Check,
    EmitC,
}

/// Stage wall times in execution order. Disabled runs do not read the clock.
#[derive(Default)]
pub struct Timings(Option<Vec<(&'static str, Duration)>>);

impl Timings {
    pub fn new(enabled: bool) -> Self {
        Self(enabled.then(Vec::new))
    }

    pub fn measure<T>(&mut self, stage: &'static str, f: impl FnOnce() -> T) -> T {
        if let Some(stages) = &mut self.0 {
            let start = Instant::now();
            let result = f();
            stages.push((stage, start.elapsed()));
            result
        } else {
            f()
        }
    }
}

impl fmt::Display for Timings {
    fn fmt(&self, out: &mut fmt::Formatter<'_>) -> fmt::Result {
        if let Some(stages) = &self.0 {
            for &(stage, elapsed) in stages {
                writeln!(out, "timing {} {} ns", stage, elapsed.as_nanos())?;
            }
        }
        Ok(())
    }
}

/// Compiles to C. With `syntax_only`, stops after parsing instead.
pub fn compile(file: &SourceFile, syntax_only: bool) -> Compiled {
    let mode = if syntax_only { CompileMode::SyntaxOnly } else { CompileMode::EmitC };
    compile_with_mode(file, mode, &mut Timings::default())
}

/// Shares the front end across modes. Only `EmitC` runs the C emitter.
pub fn compile_with_mode(file: &SourceFile, mode: CompileMode, timings: &mut Timings) -> Compiled {
    let (tokens, mut diags) = timings.measure("lex", || lexer::lex(&file.text));
    // Lexical errors (an unterminated string swallows the rest of the line)
    // would cause misleading follow-on syntax errors, so stop here.
    if diags.has_errors() {
        return Compiled { c_source: None, diags, std_base: None };
    }
    let (mut ast, pdiags) = timings.measure("parse", || parser::parse(tokens));
    diags.extend(pdiags);
    if mode == CompileMode::SyntaxOnly || diags.has_errors() {
        return Compiled { c_source: None, diags, std_base: None };
    }
    let derive_base = file.text.len() + 1;
    let (combined, derived, std_base) = timings.measure("expand", || expand(file, &mut ast, derive_base));
    let (program, cdiags) = timings.measure("check", || check_program(&ast, &combined, std_base));
    diags.extend(cdiags);
    let program =
        program.and_then(|mut p| check_ownership(&mut p, &combined, &mut diags, timings).then_some(p));
    remap_derived(&mut diags, &derived, derive_base);
    let c_source = match (mode, program) {
        (CompileMode::EmitC, Some(p)) => Some(timings.measure("emit-c", || emit_program(&p, std_base))),
        _ => None,
    };
    Compiled { c_source, diags, std_base: Some(std_base) }
}

fn expand(
    file: &SourceFile,
    ast: &mut ast::File,
    derive_base: usize,
) -> (SourceFile, Vec<derive::Derived>, usize) {
    // Derived impls ([trait.derive]) and then the prelude are parsed with
    // spans after the user's text, and checked against a source that
    // appends them, so the user's lines and columns are unchanged and spans
    // tell user code from generated and standard code.
    let (derived_text, derived) = derive::generate(ast, &file.text);
    let (mut dtoks, dl) = lexer::lex(&derived_text);
    lexer::shift(&mut dtoks, derive_base);
    let (dast, dp) = parser::parse(dtoks);
    assert!(
        !dl.has_errors() && !dp.has_errors(),
        "derived impls do not parse: {:?} {:?}\n{}",
        dl,
        dp,
        derived_text
    );
    ast.items.extend(dast.items);
    let std_base = derive_base + derived_text.len() + 1;
    let (mut ptoks, pl) = lexer::lex(PRELUDE);
    lexer::shift(&mut ptoks, std_base);
    let (prelude, pp) = parser::parse(ptoks);
    assert!(!pl.has_errors() && !pp.has_errors(), "the prelude does not parse: {:?} {:?}", pl, pp);
    ast.items.extend(prelude.items);
    let combined =
        SourceFile::new(file.display_path.clone(), format!("{}\n{}\n{}", file.text, derived_text, PRELUDE));
    (combined, derived, std_base)
}

fn check_program(ast: &ast::File, file: &SourceFile, std_base: usize) -> (Option<ir::Program>, Diagnostics) {
    let name = unit_name(&file.display_path);
    // Panic locations use the path relative to the package root; for a
    // single-file program the package root is the file's directory.
    let file_name = Path::new(&file.display_path)
        .file_name()
        .map(|s| s.to_string_lossy().into_owned())
        .unwrap_or_else(|| file.display_path.clone());
    check::check(ast, file, &name, &name, &file_name, std_base)
}

fn check_ownership(
    p: &mut ir::Program,
    file: &SourceFile,
    diags: &mut Diagnostics,
    timings: &mut Timings,
) -> bool {
    let fdiags = timings.measure("flow", || flow::check(p, file));
    let failed = fdiags.has_errors();
    diags.extend(fdiags);
    if failed {
        return false;
    }
    let bdiags = timings.measure("borrow", || crate::borrow::check(p));
    let failed = bdiags.has_errors();
    diags.extend(bdiags);
    !failed
}

fn emit_program(p: &ir::Program, std_base: usize) -> String {
    emit_c::emit(p, &|span| {
        let (path, text, local) = library_span(span, std_base)?;
        let (line, col) = SourceFile::new(path, text.into()).line_col(local.start);
        Some((path, line, col))
    })
}

/// Diagnostics inside generated derive code are reported at the `@derive`
/// attribute. If the checker already explained why the trait cannot be
/// derived (E0715), the consequences inside the generated code are dropped.
fn remap_derived(diags: &mut Diagnostics, derived: &[derive::Derived], base: usize) {
    let explained: Vec<Span> = diags.items.iter().filter(|d| d.code == "E0715").map(|d| d.span).collect();
    let mut out = Vec::new();
    for mut d in std::mem::take(&mut diags.items) {
        let at = d.span.start;
        if let Some(g) = derived.iter().find(|g| at >= base + g.start && at < base + g.end) {
            if explained.contains(&g.attr) {
                continue;
            }
            d.message = format!("in the derived `{}` impl: {}", g.trait_name, d.message);
            d.span = g.attr;
        }
        out.push(d);
    }
    diags.items = out;
}

#[derive(Clone, Copy)]
pub enum Profile {
    Debug,
    Release,
}

pub fn cc_command() -> Vec<String> {
    match std::env::var("CC") {
        Ok(cc) if !cc.trim().is_empty() => cc.split_whitespace().map(String::from).collect(),
        _ => vec!["cc".into()],
    }
}

fn cc_flags(profile: Profile) -> Vec<&'static str> {
    // -ffp-contract=off: no fused multiply-add, so float results are exactly
    // the IEEE 754 results the spec requires ([types.float]).
    let mut flags = vec!["-std=c11", "-g", "-fno-strict-aliasing", "-fwrapv", "-ffp-contract=off", "-w"];
    match profile {
        // Debug builds check that every allocation is freed.
        Profile::Debug => flags.extend(["-O1", "-DAND_COUNT_ALLOCS"]),
        Profile::Release => flags.push("-O2"),
    }
    flags
}

/// FNV-1a, 64-bit: small, deterministic, no dependencies.
fn fnv1a(parts: &[&[u8]]) -> u64 {
    let mut h: u64 = 0xcbf29ce484222325;
    for part in parts {
        for &b in *part {
            h ^= b as u64;
            h = h.wrapping_mul(0x100000001b3);
        }
        h ^= 0xff;
        h = h.wrapping_mul(0x100000001b3);
    }
    h
}

pub fn cache_root(source_path: &str) -> PathBuf {
    if let Ok(dir) = std::env::var("ANDLANG_CACHE_DIR") {
        if !dir.is_empty() {
            return PathBuf::from(dir);
        }
    }
    let dir = Path::new(source_path).parent().filter(|p| !p.as_os_str().is_empty()).unwrap_or(Path::new("."));
    dir.join(".andlang-cache")
}

fn write_atomic(path: &Path, data: &[u8]) -> std::io::Result<()> {
    let tmp = path.with_extension(format!("tmp{}", std::process::id()));
    std::fs::write(&tmp, data)?;
    std::fs::rename(&tmp, path)
}

/// Compiles C source to an executable in the cache, reusing a previous
/// result when the C source, compiler and flags are unchanged. Returns the
/// executable path.
pub fn build_executable(source_path: &str, c_source: &str, profile: Profile) -> Result<PathBuf, String> {
    let cc = cc_command();
    let flags = cc_flags(profile);
    let key = fnv1a(&[c_source.as_bytes(), cc.join(" ").as_bytes(), flags.join(" ").as_bytes()]);
    let name = emit_c::sanitize(&unit_name(source_path));
    let dir = cache_root(source_path).join(format!("{}-{:016x}", name, key));
    let exe = dir.join(if cfg!(windows) { format!("{}.exe", name) } else { name.clone() });
    if exe.exists() {
        return Ok(exe);
    }
    std::fs::create_dir_all(&dir)
        .map_err(|e| format!("cannot create cache directory `{}`: {}", dir.display(), e))?;
    let c_path = dir.join(format!("{}.c", name));
    write_atomic(&c_path, c_source.as_bytes())
        .map_err(|e| format!("cannot write `{}`: {}", c_path.display(), e))?;
    let tmp_exe = dir.join(format!("{}.tmp{}", name, std::process::id()));
    let output = Command::new(&cc[0])
        .args(&cc[1..])
        .args(&flags)
        .arg("-o")
        .arg(&tmp_exe)
        .arg(&c_path)
        .arg("-lm")
        .output()
        .map_err(|e| format!("C compiler `{}` could not be run: {} (set CC to choose another)", cc[0], e))?;
    if !output.status.success() {
        let _ = std::fs::remove_file(&tmp_exe);
        return Err(format!(
            "C compiler `{}` failed on generated code (this is a compiler bug):\n{}",
            cc.join(" "),
            String::from_utf8_lossy(&output.stderr)
        ));
    }
    std::fs::rename(&tmp_exe, &exe).map_err(|e| format!("cannot write `{}`: {}", exe.display(), e))?;
    Ok(exe)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn imports_are_rejected_until_module_loading_is_implemented() {
        let text = "import self.helpers.{answer}\nfn main() {}";
        let source = SourceFile::new("imports.and", text.into());
        let compiled = compile_with_mode(&source, CompileMode::Check, &mut Timings::default());
        assert!(compiled.c_source.is_none());
        assert_eq!(compiled.diags.items.len(), 1);
        let diagnostic = &compiled.diags.items[0];
        assert_eq!(diagnostic.code, "E0200");
        assert_eq!(diagnostic.span, Span::new(0, "import self.helpers.{answer}".len()));
        assert!(diagnostic.message.contains("module loading and import resolution"));
    }
}
