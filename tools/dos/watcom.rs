//! Watcom dialect conversion for the experimental 8086 profile.
//! Standalone host utility. No dependency on the stage0 compiler.
mod c89;

fn main() -> std::io::Result<()> {
    use std::io::{self, Read, Write};
    let mut source = String::new();
    io::stdin().read_to_string(&mut source)?;
    if !source.contains("#define ANDLANG_KERNEL_H") {
        return Err(io::Error::new(io::ErrorKind::InvalidInput, "expected emit-c --kernel output"));
    }
    io::stdout().write_all(c89::transform(&source).as_bytes())
}
