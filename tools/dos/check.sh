#!/bin/sh
# Linux host gate. No Watcom installation, DOS image or Rust stage0.
set -eu
cd "$(dirname "$0")/../.."
: "${ANDLANG:?set ANDLANG to an absolute path to the self-hosted compiler}"
export ANDLANG_STD_DIR="$PWD/std" ANDLANG_RUNTIME_DIR="$PWD/runtime"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
ulimit -c 0
export ANDLANG_CACHE_DIR="$tmp/cache"
rustc --edition=2021 tools/dos/watcom.rs -o "$tmp/watcom"
python3 tools/dos/arithmetic.py
reject() {
    printf '%s\n' "$1" > "$tmp/bad.and"
    if "$ANDLANG" emit-c --kernel --error-format=short "$tmp/bad.and" -o "$tmp/bad.c" 2>"$tmp/error"; then
        echo "unexpected success: $1" >&2
        exit 1
    fi
    grep -F "$2" "$tmp/error" >/dev/null || { cat "$tmp/error" >&2; exit 1; }
    test ! -e "$tmp/bad.c"
}
reject 'static mut COUNTER: u16 = 1
fn main() { const _ = COUNTER }' E0901
reject 'static mut COUNTER: u16 = 1
fn main() { COUNTER = 2 }' E0901
reject 'fn main() { std.x86.cli() }' E0901
reject 'fn main() { unsafe { std.x86.sti(1) } }' E0901
reject 'fn main() { println("host") }' E0200
reject 'fn main() { const n: usize = 65536; const _ = n }' E0200
reject '@interrupt
fn bad() {}
fn main() {}' E0901

cat > "$tmp/probe.and" <<'EOF'
static mut RESULT: u16 = 0
fn calc(a: [u16; 2], i: usize, b: u16) -> u16 {
    (a[i] + 4) / b
}
fn main() {
    const data: [u16; 2] = [9, 38]
    const result = calc(data, 1, 2)
    unsafe { RESULT = result }
    if result != 21 { const _ = calc(data, 2, 1) }
}
EOF
"$ANDLANG" emit-c --kernel "$tmp/probe.and" -o "$tmp/in.c"
"$tmp/watcom" < "$tmp/in.c" > "$tmp/out.c"
# Run the emitted code, then check its freestanding link separately.
cc -std=gnu89 -Werror=implicit-function-declaration -Werror=declaration-after-statement -ffreestanding "$tmp/out.c" -o "$tmp/probe"
"$tmp/probe"
cc -std=gnu89 -O1 -ffreestanding -fno-stack-protector -nostdlib -static -Wl,-e,main "$tmp/out.c" -o "$tmp/image"
test -z "$(nm -u "$tmp/image")"
for args in '2, 1' '0, 0'; do
    sed "s/calc(data, 1, 2)/calc(data, $args)/; /if result !=/d" "$tmp/probe.and" > "$tmp/trap.and"
    "$ANDLANG" emit-c --kernel "$tmp/trap.and" -o "$tmp/in.c"
    "$tmp/watcom" < "$tmp/in.c" > "$tmp/out.c"
    cc -std=gnu89 -ffreestanding "$tmp/out.c" -o "$tmp/probe"
    python3 -c 'import signal,subprocess,sys
r = subprocess.run([sys.argv[1]], timeout=5)
if r.returncode != -signal.SIGILL: sys.exit("missing trap: %s" % r.returncode)' "$tmp/probe"
done
echo "PASS: self-hosted diagnostics, freestanding link, bounds and arithmetic traps"
