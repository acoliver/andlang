"""Check the actual 13-file std angle preview, including marked reload.

No modified library is installed. The all-imports fixture is checked but
not executed (it imports process APIs). A small, deterministic list
control is interpreted with both std spellings and its graph recorded.
"""
import argparse
import csv
import os
import re
from pathlib import Path
import shutil
import sys
import tempfile

import angle_generics as angle
import angle_package_delta as delta

ROOT = delta.ROOT
FILES = ("prelude.and", "primitives.and", "tuple_cmp.and", "tuple_clone_fmt_hash.and",
         "list.and", "map.and", "arena_id.and", "ffi.and", "env.and", "fs.and",
         "io.and", "path.and", "process.and")

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--evidence", type=Path)
    ap.add_argument("--observe-only", action="store_true")
    opt = ap.parse_args()
    compiler = Path(os.environ["ANDC"]).resolve(strict=True)
    constants = delta.rust_constants(delta.TESTS / "angle_package.rs")
    real = ROOT / "stage0/std"
    original_std = delta.snapshot(real)
    with tempfile.TemporaryDirectory() as tmp:
        work = Path(tmp)
        package = work / "app"
        manifest = '[package]\nname = "std_probe"\nversion = "1.0.0"\nedition = "2027"\n'
        delta.write(package, "andlang.toml", manifest)
        path = delta.write(package, "src/main.and", constants["STD_PROBE"])
        original = delta.snapshot(package)
        for rel, markers in {
            "std/prelude.and": ("pub enum Option<T>", "pub enum Result<T, E>", "impl<T> Option<T>"),
            "std/list.and": ("pub struct List<T>", "std.mem.alloc<T>(n)", "std.ptr.null<T>()"),
            "std/env.and": ("pub fn args() -> List<String>",)
        }.items():
            out = delta.require(delta.run(compiler, "fmt", package, extra=(rel,)), 0)
            assert not out.stderr and all(s.encode() in out.stdout for s in markers)
            assert delta.snapshot(package) == original
        for rel in ("std/fs.and", "std/arena.and", "std/nope.and", "std/sub/env.and", "std/env.rs",
                    "std/prelude.and ", "std//prelude.and", "src/../std/prelude.and"):
            out = delta.run(compiler, "fmt", package, extra=(rel,))
            assert out.returncode in (1, 2) and not out.stdout and out.stderr
            assert delta.snapshot(package) == original
        path.write_text(constants["STD_ALL_PROBE"])
        all_original = delta.snapshot(package)
        angle_std = work / "angle-std"
        angle_std.mkdir()
        original_ir = delta.require(delta.run(compiler, "ir", package), 0)
        for file in FILES:
            out = delta.require(delta.run(compiler, "fmt", package, extra=("std/" + file,)), 0)
            assert out.stdout and not out.stderr
            (angle_std / file).write_bytes(out.stdout)
        delta.write(angle_std, "language-version", "v0.2\n")
        assert delta.snapshot(package) == all_original
        out = delta.require(delta.run(compiler, "check", package, std=angle_std), 0)
        assert not out.stderr
        converted_ir = delta.require(delta.run(compiler, "ir", package, std=angle_std), 0)
        # Reformatting library files moves source byte spans in the typed IR.
        # Compare every other byte, including names, types and operation order.
        def without_spans(data):
            return re.sub(rb" @\d+:\d+(?= pattern$|$)", b"", data, flags=re.M)
        if without_spans(converted_ir.stdout) != without_spans(original_ir.stdout):
            import difflib
            print("\n".join(list(difflib.unified_diff(without_spans(original_ir.stdout).decode().splitlines(), without_spans(converted_ir.stdout).decode().splitlines()))[:80]), flush=True)
            raise ValueError("non-span IR difference")
        assert converted_ir.stderr == original_ir.stderr
        for rel in ("std/prelude.and", "std/list.and", "std/env.and"):
            out = delta.run(compiler, "fmt", package, std=angle_std, extra=(rel,))
            assert out.returncode and not out.stdout and b"already uses language-version v0.2" in out.stderr
        assert delta.snapshot(package) == all_original
        assert delta.snapshot(real) == original_std
        # Independently specified output; no foreign calls or process execution.
        probe = delta.write(work, "OgStdAngle.and", 'fn main() { var xs = List[i32].new(); xs.push(7); println("{xs.len()} {xs[0]}") }\n')
        before = delta.observe(compiler, probe)
        after = delta.observe(compiler, probe, std=angle_std)
        delta.equal(before, after, ("check", "oc", "oc-census", "interp"))
        assert without_spans(before["ir"].stdout) == without_spans(after["ir"].stdout)
        assert before["ir"].stderr == after["ir"].stderr
        graph = delta.graph(after, "1 7\n", "std_angle")
        assert graph is not None
        source_hash = angle.digest(probe.read_bytes())
        record = ("std_angle", delta.sha_snapshot(original_std), delta.sha_snapshot(delta.snapshot(angle_std)), graph)
        print("STD_PREVIEW_OK", len(FILES), "files; IR identical outside source spans; interpreter and graph matched", flush=True)
    status = "pending_kernel"
    def ledger():
        if opt.evidence:
            with opt.evidence.open("w", newline="") as f:
                w = csv.writer(f, delimiter="\t", lineterminator="\n")
                w.writerow(("name", "source_sha256", "original_std_sha256", "converted_std_sha256", "graph_sha256", "evidence"))
                w.writerow((record[0], source_hash, *record[1:3], angle.digest(graph), status))
    ledger()
    if not opt.observe_only and shutil.which("rocq") and shutil.which("lean"):
        with tempfile.TemporaryDirectory() as tmp:
            old = Path.cwd()
            try:
                os.chdir(tmp)
                angle.replay_graphs([record])
                status = "replayed"
            finally:
                os.chdir(old)
        ledger()
    return int(status != "replayed")

if __name__ == "__main__":
    sys.exit(main())
