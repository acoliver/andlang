#!/usr/bin/env python3
"""One crate at a time: what moving part of ONE Rust crate into an Andlang
library does to the edit loop of the Rust workspace around it.

The workload is real-disunity's cascade refresh policy
(crates/render-shadow/src/refresh.rs), with the renderer crate downstream of
it. The protocol and the provider's ABI follow OpenAI Codex's measurement kit
on andlang issue #17; here the library is built by `andlang build --lib`
instead of hand-edited C, and the script also runs on macOS.

Arms, each in its own disposable copy of the workspace under --work:

  rust            the original Rust, edited in place (the baseline)
  andlang-shared  policy.and as a shared library that `andlang build
                  --lib=shared` replaces; Cargo is not told (mode B)
  rust-shared     the same ABI provided by a Rust cdylib (the control: what
                  the boundary alone gains, whatever compiles the provider)
  andlang-static  policy.and compiled by a Cargo build script and linked
                  statically (mode A, plain `cargo build`)

A step edits one line (the provider's logic, or a private function of the
downstream renderer as a caller-only control), then runs

  cargo build -p worldrunner-render-scene
  cargo test -p observer -p worldrunner-render-shadow --lib -- refresh:: revision_probe

and checks that the tests pass and that the probe test observes the edit.
Times are wall clock; "rebuilt" lists the units Cargo did not find fresh.
After each arm's cold build the edits are interleaved across arms.
Nothing outside --work is written, apart from Cargo's own download cache.
"""

import argparse
import json
import os
import platform
import shutil
import statistics
import subprocess
import sys
import time
from pathlib import Path

KIT = Path(__file__).resolve().parent
ARMS = ["rust", "andlang-shared", "rust-shared", "andlang-static"]
SHARED = "libpolicy.dylib" if sys.platform == "darwin" else "libpolicy.so"
PROBE = "987654321"

OBSERVER = """use worldrunner_render_shadow::*;

#[test]
fn revision_probe() {
    let policy = CascadeRefreshPolicy::default();
    let input = CascadeRefreshInput {
        frame: 987654321,
        matrix: glam::Mat4::IDENTITY,
        toward_light: glam::Vec3::Z,
        resolution: 512,
        generation: 0,
        capture: true,
    };
    println!("PROBE={:?}", policy.reason(0, &CascadeRefreshState::default(), input).unwrap());
}
"""

# The line each arm's provider edit toggles: (file, first form, second form).
EDITS = {
    "rust": (
        "crates/render-shadow/src/refresh.rs",
        PROBE + " { return Some(R::Capture); }",
        PROBE + " { return Some(R::Invalidated); }",
    ),
    "andlang-shared": ("native/policy.and", PROBE + " { return 1 }", PROBE + " { return 2 }"),
    "andlang-static": ("native/policy.and", PROBE + " { return 1 }", PROBE + " { return 2 }"),
    "rust-shared": ("native/src/lib.rs", PROBE + " { return 1; }", PROBE + " { return 2; }"),
}
CALLER = ("crates/render-scene/src/lib.rs", "fn one_crate_probe() -> u32 { 0 }", "fn one_crate_probe() -> u32 { 1 }")


def package(path, name, extra=""):
    (path / "src").mkdir(parents=True)
    (path / "Cargo.toml").write_text(f'[package]\nname = "{name}"\nversion = "0.1.0"\nedition = "2024"\n{extra}')


def setup(arm, source, root):
    """A copy of the workspace prepared for `arm`."""
    shutil.copytree(source, root, ignore=shutil.ignore_patterns("target", ".git"))
    crates = root / "crates"
    package(
        crates / "observer",
        "observer",
        '\n[dependencies]\nworldrunner-render-shadow = { path = "../render-shadow" }\nglam.workspace = true\n',
    )
    (crates / "observer/src/lib.rs").write_text(OBSERVER)
    scene = root / CALLER[0]
    scene.write_text(scene.read_text() + "\n#[allow(dead_code)]\n" + CALLER[1] + "\n")
    refresh = crates / "render-shadow/src/refresh.rs"
    text = refresh.read_text()
    if arm == "rust":
        anchor = "        if input.capture {\n"
        assert text.count(anchor) == 1
        first = f"        if input.capture && input.frame == {EDITS['rust'][1]}\n"
        refresh.write_text(text.replace(anchor, first + anchor))
        return
    start, end = text.index("impl CascadeRefreshPolicy {"), text.index("#[cfg(test)]")
    refresh.write_text(text[:start] + (KIT / "adapter.rs").read_text() + "\n" + text[end:])
    manifest = crates / "render-shadow/Cargo.toml"
    deps = "[dependencies]\n"
    assert manifest.read_text().count(deps) == 1
    manifest.write_text(manifest.read_text().replace(deps, deps + 'policy-sys = { path = "../policy-sys" }\n'))
    package(crates / "policy-sys", "policy-sys", 'links = "policy"\nbuild = "build.rs"\n')
    shutil.copy(KIT / "sys.rs", crates / "policy-sys/src/lib.rs")
    build = "build_static.rs" if arm == "andlang-static" else "build_shared.rs"
    shutil.copy(KIT / build, crates / "policy-sys/build.rs")
    native = root / "native"
    if arm == "rust-shared":
        package(native, "policy", '\n[lib]\ncrate-type = ["cdylib"]\n\n[workspace]\n')
        shutil.copy(KIT / "provider.rs", native / "src/lib.rs")
    else:
        native.mkdir()
        shutil.copy(KIT / "policy.and", native)


def run(cmd, cwd, env):
    p = subprocess.run([str(c) for c in cmd], cwd=cwd, env=env, text=True, capture_output=True)
    if p.returncode:
        sys.exit(f"{' '.join(str(c) for c in cmd)} failed in {cwd}:\n{p.stderr[-4000:]}\n{p.stdout[-2000:]}")
    return p.stdout


def provider(arm, root, env, andlang):
    """Rebuilds the shared provider outside Cargo's view of the workspace."""
    native = root / "native"
    if arm == "andlang-shared":
        run([andlang, "build", "--lib=shared", "--error-format=short", "policy.and", "-o", SHARED], native, env)
    elif arm == "rust-shared":
        # Its own target directory: the workspace's Cargo configuration
        # would otherwise put it in the workspace's.
        run(["cargo", "build", "--target-dir", "target"], native, env)
        tmp = native / (SHARED + ".tmp")
        shutil.copy(native / "target/debug" / SHARED, tmp)
        os.replace(tmp, native / SHARED)


def rebuilt(log):
    """The units Cargo compiled, from its JSON messages."""
    names = []
    for line in log.splitlines():
        if line.startswith('{"reason":"compiler-artifact"'):
            unit = json.loads(line)
            if not unit["fresh"]:
                names.append(unit["target"]["name"] + ("(test)" if unit["profile"]["test"] else ""))
    return names


def toggle(root, edit, n):
    path, a, b = edit
    if n % 2:
        a, b = b, a
    text = (root / path).read_text()
    assert text.count(a) == 1, (path, a)
    (root / path).write_text(text.replace(a, b))


def step(arm, root, env, andlang, kind, n, offline):
    """One edit and rebuild. kind: cold (no edit), provider, or caller."""
    t0 = time.monotonic()
    if kind == "provider":
        toggle(root, EDITS[arm], n)
    elif kind == "caller":
        toggle(root, CALLER, n)
    if kind != "caller":
        provider(arm, root, env, andlang)
    t1 = time.monotonic()
    flags = ["--message-format=json"] + (["--offline"] if offline else [])
    build = run(["cargo", "build", "-p", "worldrunner-render-scene", *flags], root, env)
    t2 = time.monotonic()
    tests = run(
        ["cargo", "test", "-p", "observer", "-p", "worldrunner-render-shadow", "--lib", *flags]
        + ["--", "refresh::", "revision_probe", "--nocapture"],
        root,
        env,
    )
    t3 = time.monotonic()
    return {
        "arm": arm,
        "kind": kind,
        "step": n,
        "total_s": round(t3 - t0, 3),
        "provider_s": round(t1 - t0, 3),
        "build_s": round(t2 - t1, 3),
        "test_s": round(t3 - t2, 3),
        "build_rebuilt": rebuilt(build),
        "test_rebuilt": rebuilt(tests),
        "probe": tests.split("PROBE=")[1].split()[0] if "PROBE=" in tests else None,
        "refresh_tests_passed": "7 passed" in tests,
        # The one-minute load average at the end of the step, so that a run
        # disturbed by other work shows in the data.
        "load": round(os.getloadavg()[0], 2),
    }


def megabytes(path):
    if not path.exists():
        return 0.0
    kb = subprocess.run(["du", "-sk", str(path)], text=True, capture_output=True).stdout.split()[0]
    return round(int(kb) / 1024, 1)


def report(r, expected):
    r["expected_probe"] = expected
    r["ok"] = r["refresh_tests_passed"] and r["probe"] == expected
    print(json.dumps(r), flush=True)
    return r


def measure(args, envs):
    """Every arm's cold build, then the edits interleaved: step n of each
    arm in turn, so that load which drifts during the run falls on all
    arms alike rather than on whichever arm happens to be running."""
    out = []
    for arm, env in envs.items():
        root = args.work / arm
        setup(arm, args.source, root)
        cold = step(arm, root, env, args.andlang, "cold", 0, False)
        cold["target_mib"] = megabytes(root / "target")
        cold["provider_target_mib"] = megabytes(root / "native/target")
        out.append(report(cold, "Capture"))
    # The first provider edit makes the probe see Invalidated, the next
    # Capture again; caller edits leave it where the provider edits left it.
    for kind in ("provider", "caller"):
        for n in range(args.steps):
            for arm, env in envs.items():
                r = step(arm, args.work / arm, env, args.andlang, kind, n, True)
                last = n if kind == "provider" else args.steps - 1
                out.append(report(r, "Capture" if last % 2 else "Invalidated"))
    return out


def summary(results):
    lines = ["", "arm              edit       n   min s  median s   max s  rebuilt by cargo (last step)"]
    for arm in ARMS:
        for kind in ("cold", "provider", "caller"):
            rows = [r for r in results if r["arm"] == arm and r["kind"] == kind]
            if not rows:
                continue
            t = [r["total_s"] for r in rows]
            units = sorted(set(rows[-1]["build_rebuilt"] + rows[-1]["test_rebuilt"]))
            shown = ", ".join(units) if len(units) <= 6 else f"{len(units)} units"
            lines.append(
                f"{arm:16} {kind:9} {len(t):2} {min(t):7.2f} {statistics.median(t):9.2f} {max(t):7.2f}  {shown or 'nothing'}"
            )
    return "\n".join(lines)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--source", type=Path, required=True, help="a checkout of real-disunity (57e96002 was measured)")
    ap.add_argument("--andlang", type=Path, required=True, help="the andlang compiler (built with --release)")
    ap.add_argument("--work", type=Path, required=True, help="a directory that does not exist yet")
    ap.add_argument("--steps", type=int, default=6)
    ap.add_argument("--arms", default=",".join(ARMS))
    ap.add_argument("--jobs", type=int, help="CARGO_BUILD_JOBS (Cargo's default if not given)")
    ap.add_argument(
        "--incremental",
        choices=["project", "on", "off"],
        default="project",
        help="rustc incremental compilation: the workspace's own setting, or forced on or off",
    )
    args = ap.parse_args()
    args.source, args.andlang, args.work = args.source.resolve(), args.andlang.resolve(), args.work.resolve()
    if args.work.exists():
        sys.exit(f"{args.work} exists: give a new directory")
    args.work.mkdir(parents=True)
    repo = KIT.parent.parent
    env = dict(os.environ, CARGO_TERM_COLOR="never", ANDLANG=str(args.andlang))
    env.setdefault("ANDLANG_STD_DIR", str(repo / "stage0/std"))
    env.setdefault("ANDLANG_RUNTIME_DIR", str(repo / "stage0/runtime"))
    for name in ("CARGO_TARGET_DIR", "CARGO_BUILD_TARGET_DIR", "CARGO_INCREMENTAL", "RUSTC_WRAPPER", "RUSTFLAGS"):
        env.pop(name, None)
    if args.jobs:
        env["CARGO_BUILD_JOBS"] = str(args.jobs)
    if args.incremental != "project":
        env["CARGO_INCREMENTAL"] = "1" if args.incremental == "on" else "0"
    envs = {}
    for arm in args.arms.split(","):
        native = args.work / arm / "native"
        # Where the loader finds the provider that was last put in place.
        envs[arm] = dict(env, DYLD_LIBRARY_PATH=str(native), LD_LIBRARY_PATH=str(native))
    results = measure(args, envs)
    rustc = subprocess.run(["rustc", "--version"], cwd=args.source, text=True, capture_output=True).stdout.strip()
    host = {"host": platform.platform(), "cpus": os.cpu_count(), "rustc": rustc, "jobs": args.jobs}
    print(json.dumps(dict(host, incremental=args.incremental)))
    print(summary(results))
    if not all(r["ok"] for r in results):
        sys.exit("a step did not pass its tests or did not observe its edit")


if __name__ == "__main__":
    main()
