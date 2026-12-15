//! Driver: reading sources, running the compiler phases, invoking the C
//! compiler, and the build cache.

use crate::cfg::Config;
use crate::diag::{Diagnostic, Diagnostics, Format};
use crate::source::{ModuleId, PackageId, SourceFile, SourceId, SourceMap, Span};
use crate::{ast, check, derive, emit_c, flow, ir, lexer, parser, testgen};
use std::fmt;
use std::path::{Path, PathBuf};
use std::process::Command;
use std::time::{Duration, Instant};

mod package;
pub use package::{compile_package, CompiledPackage};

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

// The constant is also used by tooling that inspects the full prelude.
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
    "std/arena_id.and",
    "std/ffi.and",
);

pub struct Compiled {
    pub output: Option<String>,
    /// Libraries to link the executable with ([ffi.extern]).
    pub link_libraries: Vec<String>,
    pub diags: Diagnostics,
    sources: SourceMap,
}

impl Compiled {
    pub fn render_diagnostics(&self, _file: &SourceFile, format: Format) -> String {
        render_diagnostics(&self.diags, &self.sources, format)
    }

    /// The suggested fixes in the file shown as `display_path`.
    pub fn fixes_in(&self, display_path: &str) -> Vec<crate::diag::Fix> {
        let in_file = |f: &&crate::diag::Fix| self.sources.get(f.span.source).display_path == display_path;
        self.diags.items.iter().flat_map(|d| d.fixes.iter().filter(in_file)).cloned().collect()
    }
}

fn render_diagnostics(diags: &Diagnostics, sources: &SourceMap, format: Format) -> String {
    diags
        .items
        .iter()
        .map(|d| {
            crate::diag::render_with_locations(d, sources.get(d.span.source), format, |span| {
                crate::diag::location_in(sources.get(span.source), span)
            })
        })
        .collect()
}

#[derive(Clone, Copy, PartialEq, Eq)]
pub enum CompileMode {
    SyntaxOnly,
    Check,
    EmitC,
    /// Like [`CompileMode::EmitC`], but the generated C is post-processed to
    /// strict C89 ([`emit_c::c89_transform`]) for toolchains that predate C99.
    C89,
    /// Stops after type checking to the given depth, before ownership
    /// analysis, and outputs the typed IR as text (`andlang types`, `decls`
    /// and `ir`).
    Ir(ir::Depth),
    /// Stops after definite initialization and move checking, before the
    /// borrow check, and outputs the IR that pass annotates (`andlang
    /// flow`): the reads that move, and the temporaries destroyed at the end
    /// of their statement.
    Flow,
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
    compile_with_mode(file, mode, Config::host(true), &mut Timings::default())
}

/// Shares the front end across modes. Only `EmitC` runs the C emitter.
/// `config` decides which `@cfg` items are compiled ([ct.cfg]).
pub fn compile_with_mode(
    file: &SourceFile,
    mode: CompileMode,
    config: Config,
    timings: &mut Timings,
) -> Compiled {
    let mut sources = SourceMap::default();
    let source = sources.add(file.clone());
    let (tokens, mut diags) = timings.measure("lex", || lexer::lex(&file.text));
    // Lexical errors can cause misleading follow-on syntax errors.
    if diags.has_errors() {
        return Compiled { output: None, link_libraries: Vec::new(), diags, sources };
    }
    let (mut ast, pdiags) = timings.measure("parse", || parser::parse(tokens));
    config.configure(&mut ast);
    diags.extend(pdiags);
    if mode == CompileMode::SyntaxOnly || diags.has_errors() {
        return Compiled { output: None, link_libraries: Vec::new(), diags, sources };
    }
    let name = unit_name(&file.display_path);
    let file_name =
        Path::new(&file.display_path).file_name().and_then(|s| s.to_str()).unwrap_or(&file.display_path);
    if !ast.imports.is_empty() {
        return compile_standalone_graph(file, &name, file_name, mode, config, timings);
    }
    let id = ModuleId { package: PackageId::ROOT, name: name.clone() };
    let modules = [check::ModuleInput { id: &id, source, file: &ast, bindings: None }];
    let (program, cdiags) = check_modules(&modules, &mut sources, &name, file_name, config, mode, timings);
    diags.extend(cdiags);
    let output = output(program.as_ref(), &sources, mode, timings);
    let link_libraries = program.map(|p| p.link_libraries).unwrap_or_default();
    Compiled { output, link_libraries, diags, sources }
}

/// A standalone file with imports: load it as a module graph, which can
/// reach the bundled standard library modules.
fn compile_standalone_graph(
    file: &SourceFile,
    name: &str,
    file_name: &str,
    mode: CompileMode,
    config: Config,
    timings: &mut Timings,
) -> Compiled {
    let sources = crate::package::PackageSources::standalone(name, file.clone());
    let graph = timings
        .measure("load", || crate::package::ModuleGraph::load(sources, name, config))
        .expect("a preloaded standalone entry loads without I/O");
    let compiled = package::compile_graph(&graph, name, Some(file_name), mode, timings);
    let link_libraries = compiled.link_libraries().to_vec();
    Compiled { output: compiled.output, link_libraries, diags: compiled.diags, sources: compiled.sources }
}

fn check_modules(
    modules: &[check::ModuleInput<'_>],
    sources: &mut SourceMap,
    package: &str,
    file_name: &str,
    config: Config,
    mode: CompileMode,
    timings: &mut Timings,
) -> (Option<ir::Program>, Diagnostics) {
    // A library package ([pkg.manifest]) has no program. Checking it needs
    // no `main`, and its tests get the harness's. Nothing else is made from
    // it, so the stand-in root its check is given is never emitted.
    if config.library_package && !config.test && mode != CompileMode::Check {
        let span = Span { source: modules[0].source, start: 0, end: 0 };
        let msg = "a library package has no program: it can be checked and tested";
        return (None, Diagnostics { items: vec![Diagnostic::error("E0200", span, msg)] });
    }
    // `andlang test`: the entry module's `main` is replaced by the harness.
    let (test_entry, mut diags) = match config.test {
        true => {
            (Some(testgen::without_main(modules[0].file)), test_diagnostics(modules, config.library_package))
        }
        false => (None, Diagnostics::default()),
    };
    let test_modules: Vec<check::ModuleInput<'_>>;
    let modules = match &test_entry {
        Some(file) => {
            test_modules = std::iter::once(check::ModuleInput { file, ..modules[0] })
                .chain(modules[1..].iter().copied())
                .collect();
            &test_modules[..]
        }
        None => modules,
    };
    let (derived, generated, prelude) = timings.measure("expand", || {
        let entry = sources.get(modules[0].source);
        let (mut text, mut generated) = derive::generate(modules[0].file, &entry.text);
        if config.test {
            testgen::harness(&testgen::collect(modules[0].file).0, &mut text, &mut generated);
        }
        let derived = (!text.is_empty()).then(|| parse_internal(sources, file_name, text));
        // The standard prelude is not the package under test, so it never
        // sees `cfg(test)`: it is configured as `build` configures it,
        // whatever the command is ([items.test]).
        let std_config = Config { test: false, ..config };
        let prelude: Vec<_> = STD_SOURCES
            .iter()
            .map(|&(path, text)| {
                let (id, mut ast) = parse_internal(sources, path, text.into());
                std_config.configure(&mut ast);
                (id, ast)
            })
            .collect();
        (derived, generated, prelude)
    });
    let ast = derived.as_ref().map(|(id, ast)| (*id, ast));
    if diags.has_errors() {
        return (None, diags);
    }
    let depth = match mode {
        CompileMode::Ir(depth) => depth,
        _ => ir::Depth::Bodies,
    };
    // Under `andlang test` the harness supplies `main`, for a library too.
    let no_main = config.library_package && !config.test;
    let (program, cdiags) = timings.measure("check", || {
        check::check(modules, ast, &prelude, sources, [package, file_name], depth, no_main)
    });
    diags.extend(cdiags);
    // The IR dumps show the checker's output: ownership analysis rewrites it.
    let program = program.and_then(|mut p| {
        let ok = match mode {
            CompileMode::Ir(_) => true,
            CompileMode::Flow => check_flow(&mut p, sources, &mut diags, timings),
            _ => check_ownership(&mut p, sources, &mut diags, timings),
        };
        ok.then_some(p)
    });
    if let Some((id, _)) = derived {
        remap_derived(&mut diags, &generated, id);
    }
    (program, diags)
}

fn parse_internal(sources: &mut SourceMap, path: &str, text: String) -> (SourceId, ast::File) {
    let (mut tokens, lex) = lexer::lex(&text);
    let id = sources.add(SourceFile::new(path, text));
    lexer::rebase(&mut tokens, id, 0);
    let (ast, parse) = parser::parse(tokens);
    assert!(
        !lex.has_errors() && !parse.has_errors(),
        "internal source {path} failed to parse: {lex:?} {parse:?}"
    );
    (id, ast)
}

fn check_ownership(
    p: &mut ir::Program,
    sources: &SourceMap,
    diags: &mut Diagnostics,
    timings: &mut Timings,
) -> bool {
    if !check_flow(p, sources, diags, timings) {
        return false;
    }
    let bdiags = timings.measure("borrow", || crate::borrow::check(p));
    let failed = bdiags.has_errors();
    diags.extend(bdiags);
    !failed
}

/// Definite initialization and moves ([own.init], [own.move]); false if
/// they reported an error.
fn check_flow(
    p: &mut ir::Program,
    sources: &SourceMap,
    diags: &mut Diagnostics,
    timings: &mut Timings,
) -> bool {
    let fdiags = timings.measure("flow", || flow::check(p, sources));
    let failed = fdiags.has_errors();
    diags.extend(fdiags);
    !failed
}

/// The text `mode` produces from a checked program: the C source, or the
/// typed IR.
fn output(
    program: Option<&ir::Program>,
    sources: &SourceMap,
    mode: CompileMode,
    timings: &mut Timings,
) -> Option<String> {
    let p = program?;
    match mode {
        CompileMode::EmitC => Some(timings.measure("emit-c", || {
            emit_c::emit(p, &|span| {
                let source = sources.get(span.source);
                let (line, col) = source.line_col(span.start);
                Some((source.runtime_path.as_ref().unwrap_or(&source.display_path).clone(), line, col))
            })
        })),
        CompileMode::C89 => Some(timings.measure("emit-c", || {
            let c = emit_c::emit(p, &|span| {
                let source = sources.get(span.source);
                let (line, col) = source.line_col(span.start);
                Some((source.runtime_path.as_ref().unwrap_or(&source.display_path).clone(), line, col))
            });
            emit_c::c89_transform(&c)
        })),
        CompileMode::Ir(_) | CompileMode::Flow => Some(ir::dump::dump(p)),
        CompileMode::SyntaxOnly | CompileMode::Check => None,
    }
}

/// Diagnostics inside generated derive code are reported at the `@derive`
/// attribute. If the checker already explained why the trait cannot be
/// derived (E0715), the consequences inside the generated code are dropped.
/// E0921 for the entry module's malformed tests, and E0200 for tests in
/// the package's other modules, which stage0 does not run. A dependency
/// has none here: it was loaded without its tests. In a library being tested,
/// E0200 for a function named `main` in the root module: the harness's
/// `main` replaces it, and unlike a program's, the library's own code and
/// its tests may call it.
fn test_diagnostics(modules: &[check::ModuleInput<'_>], library: bool) -> Diagnostics {
    let mut diags = testgen::collect(modules[0].file).1;
    for item in modules[0].file.items.iter().filter(|_| library) {
        if let ast::ItemKind::Fn(f) = &item.kind {
            if f.name.name == "main" {
                diags.push(Diagnostic::error("E0200", f.name.span, LIBRARY_MAIN));
            }
        }
    }
    for module in &modules[1..] {
        for item in &module.file.items {
            if let ast::ItemKind::Fn(f) = &item.kind {
                if f.test.is_some() {
                    let msg = "stage0 runs only the `@test` functions of the entry module";
                    diags.push(Diagnostic::error("E0200", f.name.span, msg));
                }
            }
        }
    }
    diags
}

const LIBRARY_MAIN: &str = "the test harness takes the name `main`: a library's root module cannot declare a function named `main` when it is tested";

fn remap_derived(diags: &mut Diagnostics, derived: &[derive::Derived], source: SourceId) {
    let explained: Vec<Span> = diags.items.iter().filter(|d| d.code == "E0715").map(|d| d.span).collect();
    let mut out = Vec::new();
    for mut d in std::mem::take(&mut diags.items) {
        let generated = |span: Span| {
            derived.iter().find(|g| span.source == source && (g.start..g.end).contains(&span.start))
        };
        if let Some(g) = generated(d.span) {
            if explained.contains(&g.attr) {
                continue;
            }
            d.message = format!("in {}: {}", g.context, d.message);
            d.span = g.attr;
        }
        d.remap_secondary(|span: Span| generated(span).map_or(span, |g| g.attr));
        out.push(d);
    }
    diags.items = out;
}

/// How the final program is built.
#[derive(Clone, Copy)]
pub struct Profile {
    /// `--release`: optimize, and no allocation counting.
    pub release: bool,
    pub contracts: Contracts,
    /// `--c89`: the generated C is strict C89, so compile it with `-std=c89`.
    pub c89: bool,
}

impl Profile {
    pub const DEBUG: Profile = Profile { release: false, contracts: Contracts::All, c89: false };
    pub const RELEASE: Profile = Profile { release: true, contracts: Contracts::Safety, c89: false };
}

/// Which contract clauses are checked at run time ([contract.check]).
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Contracts {
    None,
    Safety,
    All,
}

impl Contracts {
    pub fn parse(s: &str) -> Option<Contracts> {
        Some(match s {
            "all" => Contracts::All,
            "safety" => Contracts::Safety,
            "none" => Contracts::None,
            _ => return None,
        })
    }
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
    let std_flag = if profile.c89 { "-std=c89" } else { "-std=c11" };
    let mut flags = vec![std_flag, "-g", "-fno-strict-aliasing", "-fwrapv", "-ffp-contract=off", "-w"];
    if profile.release {
        flags.push("-O2");
    } else {
        // Debug builds check that every allocation is freed.
        flags.extend(["-O1", "-DAND_COUNT_ALLOCS"]);
    }
    flags.push(match profile.contracts {
        Contracts::None => "-DAND_CONTRACTS=0",
        Contracts::Safety => "-DAND_CONTRACTS=1",
        Contracts::All => "-DAND_CONTRACTS=2",
    });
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
pub fn build_executable(
    source_path: &str,
    output: &str,
    libraries: &[String],
    profile: Profile,
) -> Result<PathBuf, String> {
    let cc = cc_command();
    let flags = cc_flags(profile);
    let links: Vec<String> = libraries.iter().map(|l| format!("-l{l}")).collect();
    let key = fnv1a(&[
        output.as_bytes(),
        cc.join(" ").as_bytes(),
        flags.join(" ").as_bytes(),
        links.join(" ").as_bytes(),
    ]);
    let name = emit_c::sanitize(&unit_name(source_path));
    let dir = cache_root(source_path).join(format!("{}-{:016x}", name, key));
    let exe = dir.join(if cfg!(windows) { format!("{}.exe", name) } else { name.clone() });
    if exe.exists() {
        return Ok(exe);
    }
    std::fs::create_dir_all(&dir)
        .map_err(|e| format!("cannot create cache directory `{}`: {}", dir.display(), e))?;
    let c_path = dir.join(format!("{}.c", name));
    write_atomic(&c_path, output.as_bytes())
        .map_err(|e| format!("cannot write `{}`: {}", c_path.display(), e))?;
    let tmp_exe = dir.join(format!("{}.tmp{}", name, std::process::id()));
    let output = Command::new(&cc[0])
        .args(&cc[1..])
        .args(&flags)
        .arg("-o")
        .arg(&tmp_exe)
        .arg(&c_path)
        .args(&links)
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
    fn standalone_files_import_standard_modules_but_not_their_own() {
        let text = "import self.helpers.{answer}\nfn main() {}";
        let source = SourceFile::new("imports.and", text.into());
        let compiled =
            compile_with_mode(&source, CompileMode::Check, Config::host(true), &mut Timings::default());
        assert!(compiled.output.is_none());
        assert_eq!(compiled.diags.items.len(), 1);
        let diagnostic = &compiled.diags.items[0];
        assert_eq!(diagnostic.code, "E0200");
        let path = "import ".len().."import self.helpers".len();
        assert_eq!((diagnostic.span.start, diagnostic.span.end), (path.start, path.end));
        assert!(diagnostic.message.contains("a standalone file has no other modules"));

        let text = "import std.path.{extension}\nfn main() { println(extension(\"a.b\").unwrap_or(\"\")) }";
        let source = SourceFile::new("std_import.and", text.into());
        let compiled =
            compile_with_mode(&source, CompileMode::EmitC, Config::host(true), &mut Timings::default());
        assert!(compiled.diags.items.is_empty(), "{:?}", compiled.diags.items);
        assert!(compiled.output.is_some());
    }

    /// The standard library cannot be replaced, so its own rule ([contract.safety])
    /// is tested by checking a program with one more prelude file.
    #[test]
    fn std_unsafe_fn_must_state_its_safety_condition() {
        let mut sources = SourceMap::default();
        let (user, ast) = parse_internal(&mut sources, "user.and", "fn main() {}\n".into());
        let mut prelude: Vec<_> =
            STD_SOURCES.iter().map(|&(path, text)| parse_internal(&mut sources, path, text.into())).collect();
        let extra = "pub unsafe fn unstated(p: *u8) -> u8 { *p }\n\
                     pub unsafe fn stated(p: *u8) -> u8 requires(safety) !p.is_null() { *p }\n";
        prelude.push(parse_internal(&mut sources, "std/extra.and", extra.into()));
        let id = ModuleId { package: PackageId::ROOT, name: "user".into() };
        let modules = [check::ModuleInput { id: &id, source: user, file: &ast, bindings: None }];
        let (_, diags) =
            check::check(&modules, None, &prelude, &sources, ["user", "user.and"], ir::Depth::Bodies, false);
        let codes: Vec<_> = diags.items.iter().map(|d| (d.code, d.message.as_str())).collect();
        assert_eq!(codes, [("E1102", "the public `unsafe fn unstated` does not state its safety condition")]);
    }
}
