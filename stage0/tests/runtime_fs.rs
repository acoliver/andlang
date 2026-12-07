//! Runtime-level tests for file-reading primitives that are not yet exposed
//! through the stage0 standard-library module loader.

use std::path::{Path, PathBuf};
use std::process::Command;
use std::sync::atomic::{AtomicUsize, Ordering};
use std::time::{SystemTime, UNIX_EPOCH};

const HARNESS: &str = r#"
#include "andlang_rt.h"
int main(int argc, char **argv) {
    if (argc != 2) return 2;
    and_str path = {(const uint8_t *)argv[1], strlen(argv[1])};
    and_fs_read_result result = and_fs_read_to_string(path);
    printf("%d %d %zu\n", result.status, result.error_code, result.invalid_at);
    if (result.status == AND_FS_READ_OK && result.text.len != 0)
        fwrite(result.text.ptr, 1, result.text.len, stdout);
    and_string_drop(&result.text);
    and_check_allocs();
    return 0;
}
"#;

struct TempDir(PathBuf);

impl Drop for TempDir {
    fn drop(&mut self) {
        let _ = std::fs::remove_dir_all(&self.0);
    }
}

fn temp_dir() -> TempDir {
    // Tests run in parallel and the clock may be coarser than a nanosecond.
    static NEXT: AtomicUsize = AtomicUsize::new(0);
    let n = NEXT.fetch_add(1, Ordering::Relaxed);
    let nonce = SystemTime::now().duration_since(UNIX_EPOCH).unwrap().as_nanos();
    let path = std::env::temp_dir().join(format!("andlang-fs-{}-{nonce}-{n}", std::process::id()));
    std::fs::create_dir(&path).unwrap();
    TempDir(path)
}

fn compile_harness(temp: &TempDir) -> PathBuf {
    let source = temp.0.join("fs_harness.c");
    let binary = temp.0.join("fs_harness");
    std::fs::write(&source, HARNESS).unwrap();
    let mut cc = stage0::driver::cc_command();
    let output = Command::new(cc.remove(0))
        .args(cc)
        .args(["-std=c11", "-DAND_COUNT_ALLOCS", "-I"])
        .arg(Path::new(env!("CARGO_MANIFEST_DIR")).join("runtime"))
        .arg(&source)
        .arg("-o")
        .arg(&binary)
        // The runtime uses <math.h>; glibc keeps it in libm.
        .arg("-lm")
        .output()
        .unwrap();
    assert!(output.status.success(), "{}", String::from_utf8_lossy(&output.stderr));
    binary
}

fn read_with(binary: &Path, path: &Path) -> (i32, i32, usize, Vec<u8>) {
    let output = Command::new(binary).arg(path).output().unwrap();
    assert!(
        output.status.success(),
        "{}: status {:?}, stdout {:?}, stderr {}",
        path.display(),
        output.status,
        output.stdout,
        String::from_utf8_lossy(&output.stderr)
    );
    let newline = output.stdout.iter().position(|&byte| byte == b'\n').unwrap();
    let metadata = std::str::from_utf8(&output.stdout[..newline]).unwrap();
    let mut fields = metadata.split_whitespace();
    let status = fields.next().unwrap().parse().unwrap();
    let error_code = fields.next().unwrap().parse().unwrap();
    let invalid_at = fields.next().unwrap().parse().unwrap();
    assert!(fields.next().is_none());
    (status, error_code, invalid_at, output.stdout[newline + 1..].to_vec())
}

#[test]
fn read_to_string_preserves_content_and_reports_io_and_utf8_errors() {
    let temp = temp_dir();
    let binary = compile_harness(&temp);
    let text = temp.0.join("text.txt");
    let large = temp.0.join("large.txt");
    let empty = temp.0.join("empty.txt");
    let invalid = temp.0.join("invalid.txt");
    let large_text: Vec<u8> = (0..20_000).map(|i| b'a' + (i % 26) as u8).collect();
    std::fs::write(&text, b"hello\0, world \xf0\x9f\x8c\x8d").unwrap();
    std::fs::write(&large, &large_text).unwrap();
    std::fs::write(&empty, []).unwrap();

    let valid = read_with(&binary, &text);
    assert_eq!((valid.0, valid.1, valid.2), (0, 0, 18));
    assert_eq!(valid.3, b"hello\0, world \xf0\x9f\x8c\x8d");
    let large_read = read_with(&binary, &large);
    assert_eq!((large_read.0, large_read.1, large_read.2), (0, 0, large_text.len()));
    assert_eq!(large_read.3, large_text);
    let empty = read_with(&binary, &empty);
    assert_eq!((empty.0, empty.1, empty.2, empty.3), (0, 0, 0, Vec::new()));

    let missing = read_with(&binary, &temp.0.join("missing.txt"));
    assert_eq!(missing.0, 1);
    assert!(missing.1 > 0);
    assert!(missing.3.is_empty());

    for (bytes, valid_up_to) in [
        (&b"ok\xf0\x28\x8c\x28"[..], 2),
        (&b"\xc0\x80"[..], 0),
        (&b"\xed\xa0\x80"[..], 0),
        (&b"\xf4\x90\x80\x80"[..], 0),
        (&b"\xe2\x82"[..], 0),
    ] {
        std::fs::write(&invalid, bytes).unwrap();
        let malformed = read_with(&binary, &invalid);
        assert_eq!(malformed.0, 2);
        assert!(malformed.1 > 0);
        assert_eq!(malformed.2, valid_up_to);
        assert!(malformed.3.is_empty());
    }
}

#[test]
fn generated_code_replaces_an_owned_string_only_on_a_successful_read() {
    let temp = temp_dir();
    std::fs::write(temp.0.join("valid"), b"hello\0world").unwrap();
    std::fs::write(temp.0.join("invalid"), [0xff]).unwrap();
    std::fs::write(temp.0.join("empty"), []).unwrap();
    let program = r#"extern "C" {
    fn and_rt_fs_read_utf8(path: *u8, length: usize, output: *mut String) -> i32
}
fn read(path: str, mut out: String) -> i32 {
    unsafe { and_rt_fs_read_utf8(path.as_ptr(), path.len(), std.ptr.addr_of_mut(mut out)) }
}
fn main() {
    var out = String.from("previous allocation")
    for path in ["valid", "missing", "invalid", "valid\0suffix", "empty"] {
        const code = read(path, mut out)
        println("{code == 0} {out}")
    }
}
"#;
    std::fs::write(temp.0.join("read.and"), program).unwrap();
    let output = Command::new(env!("CARGO_BIN_EXE_andlang"))
        .current_dir(&temp.0)
        .env("ANDLANG_CACHE_DIR", temp.0.join("cache"))
        .args(["run", "read.and"])
        .output()
        .unwrap();
    assert!(output.status.success(), "{}", String::from_utf8_lossy(&output.stderr));
    assert_eq!(
        output.stdout,
        b"true hello\0world\nfalse hello\0world\nfalse hello\0world\nfalse hello\0world\ntrue \n"
    );
}

/// `fs.read_dir`'s runtime half fails with EILSEQ on a name that is not
/// UTF-8 rather than skipping or altering it. Linux only: APFS refuses to
/// create such a name.
#[cfg(target_os = "linux")]
#[test]
fn read_dir_rejects_a_name_that_is_not_utf8() {
    use std::os::unix::ffi::OsStrExt;
    let temp = temp_dir();
    let listed = temp.0.join("listed");
    std::fs::create_dir(&listed).unwrap();
    std::fs::write(listed.join("fine"), b"").unwrap();
    std::fs::write(listed.join(std::ffi::OsStr::from_bytes(b"bad\xff")), b"").unwrap();
    let program = r#"import std.fs
fn main() {
    match fs.read_dir("listed") {
        Ok(names) => println("listed {names.len()}"),
        Err(e) => println("error {e.code()}"),
    }
}
"#;
    std::fs::write(temp.0.join("list.and"), program).unwrap();
    let output = Command::new(env!("CARGO_BIN_EXE_andlang"))
        .current_dir(&temp.0)
        .env("ANDLANG_CACHE_DIR", temp.0.join("cache"))
        .args(["run", "list.and"])
        .output()
        .unwrap();
    assert!(output.status.success(), "{}", String::from_utf8_lossy(&output.stderr));
    // 84 is EILSEQ on Linux.
    assert_eq!(output.stdout, b"error 84\n");
}
