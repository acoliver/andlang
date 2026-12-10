#!/usr/bin/env python3
"""Check imported and implicit std sources under `andlang test` with both compilers."""

import argparse
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
PASSED = "test entry ... ok\n\ntest result: ok. 1 passed; 0 failed; 0 filtered out\n"


def probe(work, name, self_hosted, env):
    # stage0 embeds std at build time. The self-hosted compiler reads the same
    # private copy at run time. Change only one loading path per probe.
    source = work / f"stage0/std/{name}.and"
    original = source.read_bytes()
    host = {"darwin": "macos", "linux": "linux"}[sys.platform]
    with source.open("a", encoding="utf-8") as std:
        std.write(f'''
@cfg(test)
fn probe_leak() -> i32 {{ missing_in_{name} }}
@cfg(debug_assertions)
pub fn probe_mode() -> i32 {{ 1 }}
@cfg(not(debug_assertions))
pub fn probe_mode() -> i32 {{ 2 }}
@cfg(target_os = "{host}")
pub fn probe_host() -> i32 {{ 3 }}
''')
    subprocess.run(["cargo", "build", "--locked"], cwd=work, env=env, check=True)
    prefix = "env." if name == "env" else ""
    app = work / "app.and"
    for mode, value, flags in [("debug", 1, []), ("release", 2, ["--release"])]:
        app.write_text(f'''import std.env
fn main() {{}}
@test
fn entry() {{
    assert_eq({prefix}probe_mode(), {value})
    assert_eq({prefix}probe_host(), 3)
}}
''', encoding="utf-8")
        for compiler in [work / "target/debug/andlang", self_hosted]:
            for command in ["check", "test"]:
                args = [compiler, command, "--error-format=short", *flags, app]
                run = subprocess.run(args, cwd=work, env=env, capture_output=True, text=True)
                case = f"std/{name}.and: {compiler.name} {command} ({mode})"
                if run.returncode or (command == "test" and not run.stdout.endswith(PASSED)):
                    raise SystemExit(f"{case}: exit {run.returncode}\n{run.stdout}{run.stderr}")
                print(f"{case}: ok", flush=True)
    source.write_bytes(original)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("self_hosted", type=Path, help="self-hosted compiler built from this checkout")
    compiler = parser.parse_args().self_hosted.resolve(strict=True)
    with tempfile.TemporaryDirectory() as tmp:
        work = Path(tmp)
        for name in ["stage0/src", "stage0/std", "stage0/runtime", "docs/spec"]:
            shutil.copytree(ROOT / name, work / name)
        for name in ["Cargo.toml", "Cargo.lock", "stage0/Cargo.toml"]:
            shutil.copyfile(ROOT / name, work / name)
        env = dict(os.environ, CARGO_TARGET_DIR=str(work / "target"),
                   ANDLANG_STD_DIR=str(work / "stage0/std"), ANDLANG_RUNTIME_DIR=str(work / "stage0/runtime"),
                   ANDLANG_CACHE_DIR=str(work / "cache"))
        for name in ["env", "list"]:
            probe(work, name, compiler, env)


if __name__ == "__main__":
    main()
