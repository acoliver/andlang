//! `andlang` command-line interface (stage0).

mod test_runner;

use stage0::diag::{self, Format};
use stage0::driver::{self, CompileMode, Contracts, LoadError, Profile, Timings};
use stage0::package::{DependencyError, DependencyGraph, ModuleGraph, PackageKind};
use std::collections::{btree_map::Entry, BTreeMap};
use std::path::{Path, PathBuf};
use std::process::{Command, ExitCode};

const USAGE: &str = "\
andlang (stage0) - the Andlang bootstrap compiler

Usage:
  andlang run <file.and> [-- <args>...]     compile and run
  andlang build <file.and> [-o <out>]       compile to an executable
  andlang check <file.and> [--syntax-only]  check without generating code
                 [--fix]                    and apply the machine-applicable fixes to <file.and>
  andlang emit-c <file.and> [-o <out.c>]    write the generated C
  andlang test <file.and> [<filter>]        run the `@test` functions whose names contain <filter>
  andlang lex <file.and>                    print the tokens and lexical errors, one per line
  andlang parse <file.and>                  print the syntax tree and syntax errors
  andlang ir <file.and>                     print the typed IR the checker produces
  andlang flow <file.and>                   print it after move checking, with moves and temporaries
  andlang decls <file.and>                  print the IR of the declarations only (no bodies)
  andlang types <file.and>                  print the checked struct and enum tables
  andlang explain <CODE>                    explain a diagnostic code, such as E0401

A package directory containing andlang.toml and src/main.and may replace <file.and>.
A library package (src/lib.and and no src/main.and) can be checked and tested.

Options:
  --release              optimize (-O2) instead of the debug default (-O1)
  --contracts=MODE       run-time contract checks: `all` (debug default),
                         `safety` (release default: only `requires(safety)`), or `none`
  --error-format=FORMAT  `human` (default), `short`, or `json`
  --format=json          alias for --error-format=json (JSON Lines on stderr)
  --timings              report stage wall times on stderr (not with JSON diagnostics)
  --package-dir ALIAS=DIR  bind a root generate dependency for check, emit-c, or test;
                          repeat for each alias. Relative DIR is from the working directory.
  -h, --help             show this help
  -V, --version          show the version

Environment:
  CC                     C compiler command (default: cc)
  ANDLANG_CACHE_DIR      build cache directory (default: .andlang-cache next to the source)
";

struct Options {
    command: String,
    file: String,
    out: Option<String>,
    release: bool,
    contracts: Option<Contracts>,
    syntax_only: bool,
    /// `check --fix`: apply machine-applicable fixes to the file.
    fix: bool,
    format: Format,
    timings: bool,
    run_args: Vec<String>,
    package_dirs: BTreeMap<String, PathBuf>,
}

fn parse_args() -> Result<Options, String> {
    let mut args = std::env::args().skip(1);
    let mut command = None;
    let mut file = None;
    let mut out = None;
    let mut release = false;
    let mut contracts = None;
    let mut syntax_only = false;
    let mut fix = false;
    let mut format = Format::Human;
    let mut timings = false;
    let mut run_args = Vec::new();
    let mut package_dirs = BTreeMap::new();
    while let Some(a) = args.next() {
        match a.as_str() {
            "-h" | "--help" | "help" => {
                print!("{}", USAGE);
                std::process::exit(0);
            }
            "-V" | "--version" => {
                println!("andlang stage0 {}", env!("CARGO_PKG_VERSION"));
                std::process::exit(0);
            }
            "--release" => release = true,
            s if s.starts_with("--contracts=") => {
                let mode = &s["--contracts=".len()..];
                let parsed = Contracts::parse(mode);
                contracts = Some(
                    parsed.ok_or(format!("unknown contract mode `{mode}`: expected all, safety or none"))?,
                );
            }
            "--syntax-only" => syntax_only = true,
            "--fix" => fix = true,
            "--timings" => timings = true,
            "-o" => out = Some(args.next().ok_or("`-o` needs a path")?),
            "--package-dir" => insert_package_dir(&mut package_dirs, args.next().as_deref())?,
            "--error-format=short" => format = Format::Short,
            "--error-format=human" => format = Format::Human,
            "--error-format=json" | "--format=json" => format = Format::Json,
            "--" => {
                run_args.extend(args.by_ref());
            }
            s if s.starts_with('-') => return Err(format!("unknown option `{}`", s)),
            s if command.is_none() => command = Some(s.to_string()),
            s if file.is_none() => file = Some(s.to_string()),
            s => run_args.push(s.to_string()),
        }
    }
    let command = command.ok_or("no command given")?;
    if !matches!(
        command.as_str(),
        "run" | "build" | "check" | "emit-c" | "test" | "lex" | "parse" | "ir" | "decls" | "types" | "flow"
    ) {
        return Err(format!("unknown command `{}`", command));
    }
    let file = file.ok_or("no source file given")?;
    if timings && format == Format::Json {
        return Err("cannot combine `--timings` with JSON diagnostics".into());
    }
    if fix && (command != "check" || Path::new(&file).is_dir()) {
        return Err("`--fix` applies to `check` on a single file".into());
    }
    if !package_dirs.is_empty() {
        validate_package_dir_usage(&command, Path::new(&file))?;
    }
    Ok(Options {
        command,
        file,
        out,
        release,
        contracts,
        syntax_only,
        fix,
        format,
        timings,
        run_args,
        package_dirs,
    })
}

fn validate_package_dir_usage(command: &str, input: &Path) -> Result<(), String> {
    if !matches!(command, "check" | "emit-c" | "test") {
        return Err("`--package-dir` applies only to check, emit-c and test".into());
    }
    if !input.is_dir() {
        return Err("`--package-dir` requires a package directory".into());
    }
    Ok(())
}

fn insert_package_dir(dirs: &mut BTreeMap<String, PathBuf>, value: Option<&str>) -> Result<(), String> {
    let (alias, dir) = value
        .and_then(|value| value.split_once('='))
        .filter(|(alias, dir)| !alias.is_empty() && !dir.is_empty())
        .ok_or("`--package-dir` needs `ALIAS=DIR`")?;
    match dirs.entry(alias.to_owned()) {
        Entry::Vacant(entry) => {
            entry.insert(dir.into());
        }
        Entry::Occupied(_) => return Err(format!("duplicate `--package-dir` mapping for `{alias}`")),
    }
    Ok(())
}

/// `andlang explain CODE` ([`stage0::explain`]): exit 2 for a usage error
/// or an unknown code.
fn explain(args: Vec<String>) -> ExitCode {
    let [code] = args.as_slice() else {
        eprintln!("andlang: `explain` takes one diagnostic code, such as E0401\n\n{USAGE}");
        return ExitCode::from(2);
    };
    match stage0::explain::explain(code) {
        Some(text) => {
            print!("{text}");
            ExitCode::SUCCESS
        }
        None => {
            eprintln!("andlang: `{code}` is not a diagnostic code; docs/spec/errors.md lists them all");
            ExitCode::from(2)
        }
    }
}

impl Options {
    fn driver_error(&self, code: &str, msg: &str, path: &str) -> ExitCode {
        eprint!("{}", diag::render_driver_error(code, msg, path, self.format));
        ExitCode::from(1)
    }
}

fn main() -> ExitCode {
    let mut args = std::env::args().skip(1);
    if args.next().as_deref() == Some("explain") {
        return explain(args.collect());
    }
    let opts = match parse_args() {
        Ok(o) => o,
        Err(e) => {
            eprintln!("andlang: {}\n\n{}", e, USAGE);
            return ExitCode::from(2);
        }
    };

    let mut timings = Timings::new(opts.timings);
    let status = execute(&opts, &mut timings);
    if opts.timings {
        eprint!("{}", timings);
    }
    status
}

impl Options {
    /// The `@cfg` facts: the host target, and `debug_assertions` unless
    /// `--release` ([ct.cfg]).
    fn cfg(&self) -> stage0::cfg::Config {
        let mut config = stage0::cfg::Config::host(!self.release);
        config.test = self.command == "test";
        config
    }
}

fn execute(opts: &Options, timings: &mut Timings) -> ExitCode {
    let mode = match opts.command.as_str() {
        "check" if opts.syntax_only => CompileMode::SyntaxOnly,
        "check" => CompileMode::Check,
        "types" => CompileMode::Ir(stage0::ir::Depth::Types),
        "decls" => CompileMode::Ir(stage0::ir::Depth::Declarations),
        "ir" => CompileMode::Ir(stage0::ir::Depth::Bodies),
        "flow" => CompileMode::Flow,
        _ => CompileMode::EmitC,
    };
    if Path::new(&opts.file).is_dir() {
        return execute_package(opts, mode, timings);
    }
    let file = match timings.measure("load", || driver::load(&opts.file)) {
        Ok(f) => f,
        Err(LoadError::Unreadable(msg)) => {
            return opts.driver_error("E0003", &msg, &opts.file);
        }
        Err(LoadError::NotUtf8(f, at)) => {
            eprint!("{}", diag::render(&driver::utf8_error(at), &f, opts.format));
            return ExitCode::from(1);
        }
    };

    if opts.command == "lex" || opts.command == "parse" {
        return dump_syntax(&opts.command, &file.text);
    }
    let compiled = driver::compile_with_mode(&file, mode, opts.cfg(), timings);
    eprint!("{}", compiled.render_diagnostics(&file, opts.format));
    if opts.fix {
        let (text, applied) = diag::apply_fixes(&file.text, &compiled.fixes_in(&file.display_path));
        if applied > 0 {
            if let Err(e) = std::fs::write(&opts.file, text) {
                return opts.driver_error("E0003", &e.to_string(), &opts.file);
            }
            eprintln!("andlang: applied {applied} fix(es) to {}; check again", opts.file);
        }
    }
    if compiled.diags.has_errors() {
        return ExitCode::from(1);
    }
    finish(opts, compiled.output, &compiled.link_libraries, &opts.file, timings)
}

/// `andlang lex` and `andlang parse`. As in compilation, a file with
/// lexical errors is not parsed: `parse` then prints only those errors.
fn dump_syntax(command: &str, text: &str) -> ExitCode {
    let (tokens, diags) = stage0::lexer::lex(text);
    let (text, failed) = if command == "lex" || diags.has_errors() {
        let dump = stage0::lexer::dump(&tokens, &diags);
        let dump = if command == "lex" {
            dump
        } else {
            dump.lines().filter(|l| l.starts_with("error ")).map(|l| format!("{l}\n")).collect()
        };
        (dump, diags.has_errors())
    } else {
        let (file, diags) = stage0::parser::parse(tokens);
        (stage0::parser::dump(&file, &diags), diags.has_errors())
    };
    print!("{text}");
    if failed {
        ExitCode::from(1)
    } else {
        ExitCode::SUCCESS
    }
}

fn execute_package(opts: &Options, mode: CompileMode, timings: &mut Timings) -> ExitCode {
    let root = Path::new(&opts.file);
    let dependencies = timings
        .measure("load-manifests", || DependencyGraph::load_with_package_dirs(root, &opts.package_dirs));
    let dependencies = match dependencies {
        Ok(graph) => graph,
        Err(error) => return report_dependency_error(opts, &error),
    };
    let manifest = &dependencies.get(dependencies.root()).expect("loaded root").manifest;
    let library = is_library(root, manifest.package.kind.as_deref());
    if library && !matches!(opts.command.as_str(), "check" | "test") {
        let msg = format!(
            "`{}` needs a program, and this package is a library; a library can be checked and tested",
            opts.command
        );
        return opts.driver_error("E0200", &msg, &opts.file);
    }
    let entry = if library { "lib" } else { "main" };
    let mut config = opts.cfg();
    config.library_package = library;
    let graph =
        timings.measure("load-package", || ModuleGraph::load_with_dependencies(&dependencies, entry, config));
    let graph = match graph {
        Ok(graph) => graph,
        Err(e) => return opts.driver_error("E0003", &e.to_string(), &opts.file),
    };
    let compiled = driver::compile_package(&graph, &manifest.package.name, mode, timings);
    eprint!("{}", compiled.render_diagnostics(opts.format));
    if compiled.diags.has_errors() {
        return ExitCode::from(1);
    }
    let source = root.join("src").join(entry).with_extension("and");
    finish(opts, compiled.output.clone(), compiled.link_libraries(), &source.to_string_lossy(), timings)
}

/// Whether the package in `root` is a library package ([pkg.manifest]):
/// its `kind` lists no `bin`, or it gives no `kind` and has `src/lib.and`
/// and no `src/main.and`.
fn is_library(root: &Path, kind: Option<&[PackageKind]>) -> bool {
    match kind {
        Some(kinds) => !kinds.contains(&PackageKind::Binary),
        None => !root.join("src/main.and").is_file() && root.join("src/lib.and").is_file(),
    }
}

fn report_dependency_error(opts: &Options, error: &DependencyError) -> ExitCode {
    match error {
        DependencyError::Manifest { path, error } => {
            opts.driver_error("E0203", &error.to_string(), &path.to_string_lossy())
        }
        DependencyError::Resolution { path, message } => {
            opts.driver_error("E0203", message, &path.to_string_lossy())
        }
        DependencyError::Io { path, error } => {
            opts.driver_error("E0003", &error.to_string(), &path.to_string_lossy())
        }
        DependencyError::NotFile(path) => {
            opts.driver_error("E0003", "manifest is not a regular file", &path.to_string_lossy())
        }
        DependencyError::Cycle { chain } => {
            let paths = chain.iter().map(|p| p.display().to_string()).collect::<Vec<_>>().join(" -> ");
            opts.driver_error("E0304", &format!("cyclic package dependency: {paths}"), &opts.file)
        }
    }
}

fn finish(
    opts: &Options,
    output: Option<String>,
    libraries: &[String],
    source: &str,
    timings: &mut Timings,
) -> ExitCode {
    if opts.command == "check" {
        return ExitCode::SUCCESS;
    }
    if matches!(opts.command.as_str(), "types" | "decls" | "ir" | "flow") {
        print!("{}", output.expect("no errors implies the IR"));
        return ExitCode::SUCCESS;
    }
    let c = output.expect("no errors implies C output");

    if opts.command == "emit-c" {
        match &opts.out {
            Some(path) => {
                if let Err(e) = std::fs::write(path, &c) {
                    return opts.driver_error("E0003", &format!("cannot write `{}`: {}", path, e), path);
                }
            }
            None => print!("{}", c),
        }
        return ExitCode::SUCCESS;
    }

    let mut profile = if opts.release { Profile::RELEASE } else { Profile::DEBUG };
    if let Some(contracts) = opts.contracts {
        profile.contracts = contracts;
    }
    let built =
        timings.measure("build-executable", || driver::build_executable(source, &c, libraries, profile));
    let exe = match built {
        Ok(p) => p,
        Err(msg) => return opts.driver_error("E0002", &msg, &opts.file),
    };

    if opts.command == "test" {
        let filter = opts.run_args.first().map_or("", String::as_str);
        return test_runner::run(&exe, filter)
            .unwrap_or_else(|msg| opts.driver_error("E0002", &msg, &exe.to_string_lossy()));
    }

    if opts.command == "build" {
        let out = opts.out.clone().unwrap_or_else(|| driver::unit_name(source));
        if let Err(e) = std::fs::copy(&exe, &out) {
            return opts.driver_error("E0003", &format!("cannot write `{}`: {}", out, e), &out);
        }
        return ExitCode::SUCCESS;
    }

    // run
    match Command::new(&exe).args(&opts.run_args).status() {
        Ok(status) => ExitCode::from(exit_code(status)),
        Err(e) => opts.driver_error(
            "E0002",
            &format!("cannot run `{}`: {}", exe.display(), e),
            &exe.to_string_lossy(),
        ),
    }
}

#[cfg(unix)]
fn exit_code(status: std::process::ExitStatus) -> u8 {
    use std::os::unix::process::ExitStatusExt;
    match (status.code(), status.signal()) {
        (Some(c), _) => c as u8,
        (None, Some(sig)) => 128u8.wrapping_add(sig as u8),
        _ => 1,
    }
}

#[cfg(not(unix))]
fn exit_code(status: std::process::ExitStatus) -> u8 {
    status.code().unwrap_or(1) as u8
}
