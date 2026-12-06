#!/usr/bin/env python3
"""Summarizes runs of measure.py: per run, the median time of each kind of
step for each arm, the range, and the median load; then the ratios that the
write-up quotes, each computed from the medians of one run.

    python3 tools/one_crate/summarize.py RUN.txt [RUN.txt ...]

A run whose steps did not all pass their checks is refused.
"""

import json
import statistics
import sys
from pathlib import Path

ARMS = ["rust", "andlang-shared", "rust-shared", "andlang-static"]


def load(path):
    rows, host = [], None
    for line in Path(path).read_text().splitlines():
        if line.startswith('{"arm"'):
            rows.append(json.loads(line))
        elif line.startswith('{"host"'):
            host = json.loads(line)
    if not rows or not all(r["ok"] for r in rows):
        sys.exit(f"{path}: not every step passed its checks")
    return rows, host


def median(rows, arm, kind, key="total_s"):
    values = [r[key] for r in rows if r["arm"] == arm and r["kind"] == kind]
    return statistics.median(values) if values else None


def summarize(path):
    rows, host = load(path)
    print(f"## {Path(path).name}: {host['rustc']}, incremental {host['incremental']}, {len(rows)} steps, all checked\n")
    print("| Arm | Edit | n | Median s | Min–max s | Provider s | Cargo build s | Cargo test s | Median load |")
    print("| --- | --- | --- | --- | --- | --- | --- | --- | --- |")
    for arm in ARMS:
        for kind in ("cold", "provider", "caller"):
            sel = [r for r in rows if r["arm"] == arm and r["kind"] == kind]
            if not sel:
                continue
            t = [r["total_s"] for r in sel]
            parts = [statistics.median(r[k] for r in sel) for k in ("provider_s", "build_s", "test_s")]
            loads = statistics.median(r["load"] for r in sel)
            print(
                f"| {arm} | {kind} | {len(t)} | {statistics.median(t):.2f} | {min(t):.2f}–{max(t):.2f} | "
                + " | ".join(f"{p:.2f}" for p in parts)
                + f" | {loads:.1f} |"
            )
    rust = median(rows, "rust", "provider")
    print()
    for arm in ARMS[1:]:
        m = median(rows, arm, "provider")
        if m:
            print(f"- provider edit, rust / {arm}: {rust / m:.1f}x ({rust:.2f} s / {m:.2f} s)")
    a, r = median(rows, "andlang-shared", "provider", "provider_s"), median(rows, "rust-shared", "provider", "provider_s")
    if a and r:
        print(f"- building the shared provider: Andlang {a * 1000:.0f} ms, rustc {r * 1000:.0f} ms")
    for arm in ARMS:
        c = [x for x in rows if x["arm"] == arm and x["kind"] == "cold"]
        if c:
            print(f"- cold {arm}: {c[0]['total_s']:.1f} s, target {c[0]['target_mib']:.0f} MiB (load {c[0]['load']:.1f})")
    print()


for p in sys.argv[1:]:
    summarize(p)
