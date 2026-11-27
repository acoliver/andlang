//! `andlang` command-line interface (stage0).

use stage0::diag::{self, Format};
use stage0::driver::{self, LoadError, Profile};
use stage0::source::SourceFile;
use std::process::{Command, ExitCode};

const USAGE: &str = "\
andlang (stage0) - the Andlang bootstrap compiler

Usage:
  andlang run <file.and> [-- <args>...]     compile and run
  andlang build <file.and> [-o <out>]       compile to an executable
  andlang check <file.and> [--syntax-only]  report diagnostics only
  andlang emit-c <file.and> [-o <out.c>]    write the generated C

Options:
  --release              optimize (-O2) instead of the debug default (-O1)
  --error-format=FORMAT  `human` (default) or `short` (path:line:col: error[CODE]: msg)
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
    syntax_only: bool,
    format: Format,
    run_args: Vec<String>,
}

fn parse_args() -> Result<Options, String> {
    let mut args = std::env::args().skip(1);
    let mut command = None;
    let mut file = None;
    let mut out = None;
    let mut release = false;
    let mut syntax_only = false;
    let mut format = Format::Human;
    let mut run_args = Vec::new();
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
            "--syntax-only" => syntax_only = true,
            "-o" => out = Some(args.next().ok_or("`-o` needs a path")?),
            "--error-format=short" => format = Format::Short,
            "--error-format=human" => format = Format::Human,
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
    if !matches!(command.as_str(), "run" | "build" | "check" | "emit-c") {
        return Err(format!("unknown command `{}`", command));
    }
    let file = file.ok_or("no source file given")?;
    Ok(Options { command, file, out, release, syntax_only, format, run_args })
}

fn driver_error(code: &str, msg: &str) {
    eprintln!("error[{}]: {}", code, msg);
}

fn print_diags(file: &SourceFile, diags: &diag::Diagnostics, format: Format) {
    let mut out = String::new();
    for d in &diags.items {
        out.push_str(&diag::render(d, file, format));
    }
    eprint!("{}", out);
}

fn main() -> ExitCode {
    let opts = match parse_args() {
        Ok(o) => o,
        Err(e) => {
            eprintln!("andlang: {}\n\n{}", e, USAGE);
            return ExitCode::from(2);
        }
    };

    let file = match driver::load(&opts.file) {
        Ok(f) => f,
        Err(LoadError::Unreadable(msg)) => {
            driver_error("E0003", &msg);
            return ExitCode::from(1);
        }
        Err(LoadError::NotUtf8(f, at)) => {
            eprint!("{}", diag::render(&driver::utf8_error(at), &f, opts.format));
            return ExitCode::from(1);
        }
    };

    let syntax_only = opts.syntax_only && opts.command == "check";
    let compiled = driver::compile(&file, syntax_only);
    print_diags(&file, &compiled.diags, opts.format);
    if compiled.diags.has_errors() {
        return ExitCode::from(1);
    }
    if opts.command == "check" {
        return ExitCode::SUCCESS;
    }
    let c = compiled.c_source.expect("no errors implies C output");

    if opts.command == "emit-c" {
        match &opts.out {
            Some(path) => {
                if let Err(e) = std::fs::write(path, &c) {
                    driver_error("E0003", &format!("cannot write `{}`: {}", path, e));
                    return ExitCode::from(1);
                }
            }
            None => print!("{}", c),
        }
        return ExitCode::SUCCESS;
    }

    let profile = if opts.release { Profile::Release } else { Profile::Debug };
    let exe = match driver::build_executable(&opts.file, &c, profile) {
        Ok(p) => p,
        Err(msg) => {
            driver_error("E0002", &msg);
            return ExitCode::from(1);
        }
    };

    if opts.command == "build" {
        let out = opts.out.clone().unwrap_or_else(|| driver::unit_name(&opts.file));
        if let Err(e) = std::fs::copy(&exe, &out) {
            driver_error("E0003", &format!("cannot write `{}`: {}", out, e));
            return ExitCode::from(1);
        }
        return ExitCode::SUCCESS;
    }

    // run
    match Command::new(&exe).args(&opts.run_args).status() {
        Ok(status) => ExitCode::from(exit_code(status)),
        Err(e) => {
            driver_error("E0002", &format!("cannot run `{}`: {}", exe.display(), e));
            ExitCode::from(1)
        }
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
