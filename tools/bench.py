#!/usr/bin/env python3
"""Performance suite runner (docs/evals/performance.md).

For each benchmark directory under tests/maturity that has an Andlang
program (main.and, or a package with andlang.toml), main.c and main.rs, builds all three, checks that their stdout is byte-identical,
and times them with hyperfine. Writes a Markdown report. On a loaded
machine, `--interleave` runs the variants round-robin instead and reports
each one's minimum (and median) time, which load affects least.

Builds:
  andlang  `andlang build --release` (stage0: C at -O2, overflow checks on)
  c        `cc -O2 -ffp-contract=off` (no fused multiply-add: the same IEEE
           results as Andlang and Rust; clang fuses by default)
  rust     `rustc -C opt-level=3 -C codegen-units=1 -C panic=abort`
           (the suite's settings; release Rust does not check overflow)
  rust-oc  the same with `-C overflow-checks=on`, which matches Andlang's
           semantics (decision D008); informational

Usage: tools/bench.py [--andlang PATH] [--out FILE] [--runs N] [--interleave] [names...]
"""

import argparse
import json
import math
import os
import platform
import shutil
import statistics
import subprocess
import sys
import tempfile
import time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MATURITY = os.path.join(ROOT, "tests", "maturity")

VARIANTS = ["andlang", "c", "rust", "rust-oc"]


def run(cmd, **kw):
    r = subprocess.run(cmd, capture_output=True, text=True, **kw)
    if r.returncode != 0:
        sys.exit(f"command failed: {' '.join(cmd)}\n{r.stdout}{r.stderr}")
    return r.stdout


def tool_version(cmd):
    try:
        return subprocess.run(cmd, capture_output=True, text=True).stdout.splitlines()[0].strip()
    except (OSError, IndexError):
        return "unknown"


def is_package(src):
    return os.path.exists(os.path.join(src, "andlang.toml"))


def has_benchmark(src):
    andlang = is_package(src) or os.path.exists(os.path.join(src, "main.and"))
    return andlang and all(os.path.exists(os.path.join(src, f)) for f in ("main.c", "main.rs"))


def build(name, andlang, outdir):
    src = os.path.join(MATURITY, name)
    exes = {v: os.path.join(outdir, f"{name}-{v}") for v in VARIANTS}
    program = src if is_package(src) else os.path.join(src, "main.and")
    run([andlang, "build", "--release", program, "-o", exes["andlang"]])
    run(["cc", "-O2", "-ffp-contract=off", os.path.join(src, "main.c"), "-o", exes["c"], "-lm"])
    rust = ["rustc", "--edition=2021", "-C", "opt-level=3", "-C", "codegen-units=1", "-C", "panic=abort"]
    run(rust + [os.path.join(src, "main.rs"), "-o", exes["rust"]])
    run(rust + ["-C", "overflow-checks=on", os.path.join(src, "main.rs"), "-o", exes["rust-oc"]])
    return exes


def check_outputs(name, exes):
    expected = open(os.path.join(MATURITY, name, "expected.out")).read()
    for v, exe in exes.items():
        out = run([exe])
        if out != expected:
            sys.exit(f"{name}: {v} output differs from expected.out")


def time_all(exes, runs):
    with tempfile.NamedTemporaryFile(suffix=".json", delete=False) as f:
        path = f.name
    cmd = ["hyperfine", "-N", "--warmup", "3", "--runs", str(runs), "--export-json", path]
    for v in VARIANTS:
        cmd += ["-n", v, exes[v]]
    run(cmd)
    data = json.load(open(path))
    os.unlink(path)
    return {r["command"]: r for r in data["results"]}


def time_interleaved(exes, runs):
    """Round-robin timing for a loaded machine: each round runs every
    variant once, in rotating order, so load changes hit all variants
    alike. Returns per-variant results in hyperfine's shape, with `mean`
    replaced by the minimum (the least load-sensitive statistic) and
    `stddev` by the median."""
    times = {v: [] for v in VARIANTS}
    for r in range(runs):
        order = VARIANTS[r % len(VARIANTS):] + VARIANTS[: r % len(VARIANTS)]
        for v in order:
            t0 = time.perf_counter()
            subprocess.run([exes[v]], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, check=True)
            times[v].append(time.perf_counter() - t0)
    return {v: {"mean": min(ts), "stddev": statistics.median(ts)} for v, ts in times.items()}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--andlang", default=os.path.join(ROOT, "target", "release", "andlang"))
    ap.add_argument("--out", default=None)
    ap.add_argument("--runs", type=int, default=20)
    ap.add_argument("--interleave", action="store_true", help="round-robin runs; report minimum (median)")
    ap.add_argument("names", nargs="*")
    a = ap.parse_args()
    if not a.interleave and not shutil.which("hyperfine"):
        sys.exit("hyperfine is required")
    names = a.names or sorted(d for d in os.listdir(MATURITY) if has_benchmark(os.path.join(MATURITY, d)))
    rows = []
    with tempfile.TemporaryDirectory() as tmp:
        for name in names:
            exes = build(name, a.andlang, tmp)
            check_outputs(name, exes)
            res = time_interleaved(exes, a.runs) if a.interleave else time_all(exes, a.runs)
            sizes = {v: os.path.getsize(exes[v]) for v in VARIANTS}
            rows.append((name, res, sizes))
            print(f"{name}: " + ", ".join(f"{v} {res[v]['mean'] * 1000:.1f} ms" for v in VARIANTS), file=sys.stderr)

    lines = []
    lines.append(f"Machine: {platform.machine()} {platform.system()} {platform.release()}")
    lines.append(f"Compilers: `{tool_version(['cc', '--version'])}`; `{tool_version(['rustc', '--version'])}`")
    lines.append("")
    if a.interleave:
        lines.append("Interleaved runs: minimum wall time (median in parentheses), in milliseconds.")
    else:
        lines.append("Mean wall time (± standard deviation) over the runs, in milliseconds.")
    lines.append("Ratios are Andlang's time divided by the other's.")
    lines.append("")
    lines.append("| Benchmark | Andlang | C | Rust | Rust + overflow checks | vs C | vs Rust | vs Rust + checks |")
    lines.append("|---|---|---|---|---|---|---|---|")
    ratios = {"c": [], "rust": [], "rust-oc": []}
    for name, res, _ in rows:
        fmt = "{:.1f} ({:.1f})" if a.interleave else "{:.1f} ± {:.1f}"
        cells = [fmt.format(res[v]["mean"] * 1000, res[v]["stddev"] * 1000) for v in VARIANTS]
        rs = []
        for v in ("c", "rust", "rust-oc"):
            r = res["andlang"]["mean"] / res[v]["mean"]
            ratios[v].append(r)
            rs.append(f"{r:.2f}×")
        lines.append(f"| `{name}` | " + " | ".join(cells + rs) + " |")
    geo = {v: math.exp(sum(map(math.log, rs)) / len(rs)) for v, rs in ratios.items() if rs}
    lines.append(
        "| **geomean** | | | | | " + " | ".join(f"**{geo[v]:.2f}×**" for v in ("c", "rust", "rust-oc")) + " |"
    )
    lines.append("")
    lines.append("Binary sizes (bytes):")
    lines.append("")
    lines.append("| Benchmark | Andlang | C | Rust | Rust + overflow checks |")
    lines.append("|---|---|---|---|---|")
    for name, _, sizes in rows:
        lines.append(f"| `{name}` | " + " | ".join(str(sizes[v]) for v in VARIANTS) + " |")
    report = "\n".join(lines) + "\n"
    if a.out:
        open(a.out, "w").write(report)
    print(report)


if __name__ == "__main__":
    main()
