#!/usr/bin/env python3
"""Measures the self-hosted compiler's self-build time (v0.1 criterion 5,
docs/evals/compile-speed.md): the compiler COMPILER builds `compiler/`
from a copy of its sources.

    python3 tools/self_build_time.py COMPILER [--samples N] [--release]

Scenarios, each sampled N times after three warmups, reporting the median
and the range of wall time for the whole `build` (front end, C emission,
writing C, the C compiler and the linker):

- cold: an empty build cache;
- noop: nothing changed since the last build;
- body_edit: one function body changed since the last build (a string in
  driver.and, different in every sample, so no sample finds its unit in
  the cache).

Run it from the repository root on an otherwise idle machine. It prints
the machine, the C compiler and the revision with the results.
"""
import argparse
import os
import pathlib
import platform
import shutil
import statistics
import subprocess
import tempfile
import time

ROOT = pathlib.Path(__file__).resolve().parent.parent
EDIT_FILE = "compiler/src/driver.and"
EDIT_TEXT = "cannot create cache directory"


def copy_sources(work):
    """The compiler's sources (andlang.toml and .and files) only."""
    for p in (ROOT / "compiler").rglob("*"):
        rel = p.relative_to(ROOT)
        if ".andlang-cache" in rel.parts or not p.is_file():
            continue
        if p.suffix == ".and" or p.name == "andlang.toml":
            (work / rel).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy(p, work / rel)


def build(compiler, work, cache, release):
    env = dict(os.environ, ANDLANG_CACHE_DIR=str(cache), ANDLANG_STD_DIR=str(ROOT / "stage0/std"),
               ANDLANG_RUNTIME_DIR=str(ROOT / "stage0/runtime"))
    args = [compiler, "build", "--error-format=short", "compiler", "-o", str(work / "andc")]
    if release:
        args.insert(2, "--release")
    start = time.perf_counter()
    r = subprocess.run(args, cwd=work, env=env, capture_output=True, text=True)
    elapsed = time.perf_counter() - start
    if r.returncode != 0:
        raise SystemExit(f"build failed:\n{r.stderr}")
    return elapsed


def edit(work, n):
    """Changes one string in one function body, differently for each n."""
    p = work / EDIT_FILE
    text = p.read_text()
    marker = f"{EDIT_TEXT} (edit {n - 1})" if n > 1 else EDIT_TEXT
    assert marker in text, marker
    p.write_text(text.replace(marker, f"{EDIT_TEXT} (edit {n})", 1))


def sample(name, n, run):
    for _ in range(3):
        run()
    times = [run() for _ in range(n)]
    print(f"{name:10} median {statistics.median(times):6.2f} s  "
          f"min {min(times):6.2f} s  max {max(times):6.2f} s  ({n} samples)")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("compiler")
    ap.add_argument("--samples", type=int, default=10)
    ap.add_argument("--release", action="store_true")
    a = ap.parse_args()
    compiler = str(pathlib.Path(a.compiler).resolve())
    rev = subprocess.run(["git", "rev-parse", "--short", "HEAD"], cwd=ROOT, capture_output=True, text=True)
    cc = subprocess.run([os.environ.get("CC", "cc"), "--version"], capture_output=True, text=True)
    print(f"revision {rev.stdout.strip()}, {platform.machine()} {platform.platform()}, "
          f"{os.cpu_count()} cores, {cc.stdout.splitlines()[0]}, {'--release' if a.release else 'debug'}")
    with tempfile.TemporaryDirectory() as tmp:
        work = pathlib.Path(tmp)
        copy_sources(work)
        cache = work / "cache"

        def cold():
            shutil.rmtree(cache, ignore_errors=True)
            return build(compiler, work, cache, a.release)

        sample("cold", a.samples, cold)
        sample("noop", a.samples, lambda: build(compiler, work, cache, a.release))
        edits = iter(range(1, 1000))

        def body_edit():
            edit(work, next(edits))
            return build(compiler, work, cache, a.release)

        sample("body_edit", a.samples, body_edit)
        size = sum(f.stat().st_size for f in cache.rglob("*") if f.is_file())
        print(f"cache after the samples: {size / 1e6:.0f} MB")


if __name__ == "__main__":
    main()
