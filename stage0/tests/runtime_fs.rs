//! Runtime-level tests for file-reading primitives that are not yet exposed
//! through the stage0 standard-library module loader.

mod fixtures;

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

/// Runs one runtime call on a named pipe whose other end is slow, while a
/// timer interrupts every blocking system call.
#[cfg(unix)]
const INTERRUPTED: &str = r#"
#include "andlang_rt.h"
#include <fcntl.h>
#include <sys/stat.h>
#include <sys/time.h>
#include <sys/wait.h>
enum { SIZE = 300000 };
static uint8_t data[SIZE];
static void on_alarm(int sig) { (void)sig; }
static void timer(int usec) {
    struct itimerval t = {{0, usec}, {0, usec}};
    setitimer(ITIMER_REAL, &t, NULL);
}
/* The other end: opens late, then pauses halfway. */
static int peer(const char *fifo, bool writes) {
    usleep(50000);
    /* An open that is interrupted after both ends have met leaves this end
     * alone on the pipe, so hold it open until bytes have moved. */
    int hold = open(fifo, O_RDWR);
    int fd = open(fifo, writes ? O_WRONLY : O_RDONLY);
    static uint8_t got[SIZE + 1];
    size_t done = 0;
    bool paused = false;
    for (;;) {
        ssize_t n = writes ? write(fd, data + done, (done < SIZE / 2 ? SIZE / 2 : SIZE) - done)
                           : read(fd, got + done, sizeof got - done);
        if (n < 0) return 3;
        done += (size_t)n;
        if (hold >= 0) close(hold);
        hold = -1;
        if (!paused && done >= SIZE / 2) {
            paused = true;
            usleep(50000);
        }
        if (writes ? done == SIZE : n == 0) break;
    }
    return writes || (done == SIZE && memcmp(got, data, SIZE) == 0) ? 0 : 4;
}
int main(int argc, char **argv) {
    if (argc != 4) return 2;
    const char *op = argv[1], *fifo = argv[2], *file = argv[3];
    for (size_t i = 0; i < SIZE; i++) data[i] = i % 1000 == 999 ? '\n' : (uint8_t)('a' + i % 26);
    if (mkfifo(fifo, 0600) != 0) return 2;
    bool writes = strcmp(op, "write") != 0 && strcmp(op, "copy-to") != 0;
    pid_t child = fork();
    if (child == 0) _exit(peer(fifo, writes));
    if (strncmp(op, "stdin", 5) == 0) dup2(open(fifo, O_RDONLY), 0);
    struct sigaction action;
    memset(&action, 0, sizeof action);
    action.sa_handler = on_alarm;
    sigaction(SIGALRM, &action, NULL);
    timer(5000);
    uint8_t *f = (uint8_t *)fifo, *g = (uint8_t *)file;
    size_t f_len = strlen(fifo), g_len = strlen(file), count = 0;
    and_string out = and_string_new();
    int32_t code = -1;
    if (strcmp(op, "read") == 0) code = and_rt_fs_read_utf8(f, f_len, &out);
    if (strcmp(op, "write") == 0) code = and_rt_fs_write(f, f_len, data, SIZE);
    if (strcmp(op, "copy-from") == 0) code = and_rt_fs_copy(f, f_len, g, g_len);
    if (strcmp(op, "copy-to") == 0) {
        code = and_rt_fs_write(g, g_len, data, SIZE);
        if (code == 0) code = and_rt_fs_copy(g, g_len, f, f_len);
    }
    if (strcmp(op, "stdin-rest") == 0) code = and_rt_stdin_read_to_string(&out, &count);
    if (strcmp(op, "stdin-lines") == 0) {
        do code = and_rt_stdin_read_line(&out, &count);
        while (code == 0 && count != 0);
    }
    timer(0);
    if (strcmp(op, "copy-from") == 0 && code == 0) code = and_rt_fs_read_utf8(g, g_len, &out);
    if (code != 0) {
        kill(child, SIGKILL);
        printf("errno %d\n", code);
        return 1;
    }
    int status = 0;
    if (waitpid(child, &status, 0) != child || status != 0) {
        printf("the other end failed: %d\n", status);
        return 1;
    }
    if (writes && (out.len != SIZE || memcmp(out.ptr, data, SIZE) != 0)) {
        printf("read %zu bytes, or the wrong ones\n", out.len);
        return 1;
    }
    and_string_drop(&out);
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

fn compile_harness(temp: &TempDir, harness: &str) -> PathBuf {
    let source = temp.0.join("fs_harness.c");
    let binary = temp.0.join("fs_harness");
    std::fs::write(&source, harness).unwrap();
    let mut cc = stage0::driver::cc_command();
    let output = Command::new(cc.remove(0))
        .args(cc)
        .args(["-std=c11", "-DAND_COUNT_ALLOCS", "-I"])
        .arg(Path::new(env!("CARGO_MANIFEST_DIR")).parent().unwrap().join("runtime"))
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
    let binary = compile_harness(&temp, HARNESS);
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

/// A signal that arrives during a blocking call is not a failure of the
/// file: the call is made again, and no byte is lost or repeated.
#[cfg(unix)]
#[test]
fn an_interrupted_call_is_retried() {
    let temp = temp_dir();
    let binary = compile_harness(&temp, INTERRUPTED);
    let mut failures = Vec::new();
    for op in ["read", "write", "copy-from", "copy-to", "stdin-rest", "stdin-lines"] {
        let output = Command::new(&binary)
            .arg(op)
            .arg(temp.0.join(format!("{op}.fifo")))
            .arg(temp.0.join(format!("{op}.file")))
            .output()
            .unwrap();
        if !output.status.success() {
            failures.push(format!("{op}: {} {}", output.status, String::from_utf8_lossy(&output.stdout)));
        }
    }
    assert!(failures.is_empty(), "{}", failures.join(""));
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
    let output = fixtures::compiler::selected_at(&temp.0)
        .args(["run", "read.and"])
        .env("ANDLANG_CACHE_DIR", temp.0.join("cache"))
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
    let output = fixtures::compiler::selected_at(&temp.0)
        .args(["run", "list.and"])
        .env("ANDLANG_CACHE_DIR", temp.0.join("cache"))
        .output()
        .unwrap();
    assert!(output.status.success(), "{}", String::from_utf8_lossy(&output.stderr));
    // 84 is EILSEQ on Linux.
    assert_eq!(output.stdout, b"error 84\n");
}
