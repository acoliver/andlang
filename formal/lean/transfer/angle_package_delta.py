"""Focused transfer checks for the package preview, std marker and angle diagnostics.

Use upstream test sources, then check actual typed IR, ownership output and
interpreter results for legal controls. New true graph observations require
fresh kernel replay; no graph is proof credit without that replay.
"""
import argparse
import csv
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile

import angle_generics as angle

ROOT = angle.ROOT
TESTS = ROOT / "stage0/tests"

def run(compiler, mode, path, version=None, std=None, extra=(), fmt="short"):
    flags = [] if version is None else ["--language-version=" + version]
    if mode == "fmt":
        args = [mode, "--to-angle", path, *extra]
    else:
        args = [mode, "--error-format=" + fmt, *flags, path, *extra]
    env = os.environ.copy()
    if std is not None:
        env["ANDLANG_STD_DIR"] = str(std)
    else:
        env.pop("ANDLANG_STD_DIR", None)
    return subprocess.run([compiler, *args], cwd=ROOT, env=env,
                          capture_output=True, timeout=180)

def write(root, rel, source):
    p = root / rel
    p.parent.mkdir(parents=True, exist_ok=True)
    p.write_text(source)
    return p

def observe(compiler, path, version=None, std=None):
    result = {"check": run(compiler, "check", path, version, std)}
    require(result["check"], 0)
    for mode in ("ir", "oc", "oc-census", "interp"):
        result[mode] = run(compiler, mode, path, version, std)
    for mode in ("ir", "oc-census", "interp"):
        require(result[mode], 0)
    return result

def require(result, status, wanted=(), absent=()):
    if (result.returncode != status or
        any(s.encode() not in result.stderr for s in wanted) or
        any(s.encode() in result.stderr for s in absent) or
        (status != 0 and result.stdout)):
        raise ValueError((result.args, result.returncode, result.stdout[:300], result.stderr))
    return result

def equal(a, b, modes):
    for mode in modes:
        x, y = a[mode], b[mode]
        if (x.returncode, x.stdout, x.stderr) != (y.returncode, y.stdout, y.stderr):
            raise ValueError(f"{mode} differs: {x.stderr!r} vs {y.stderr!r}")

def graph(observed, expected, name):
    if observed["interp"].stdout != expected.encode():
        raise ValueError(("interpreter", observed["interp"].stdout, expected))
    out = observed["oc"]
    if out.returncode == 0 and re.findall(rb"main_rows result after = (true|false)\.", out.stdout) == [b"true"]:
        return out.stdout
    if out.returncode == 3 and not out.stdout and out.stderr.startswith(b"not yet ported: "):
        print("GRAPH_PENDING", name, out.stderr.decode().strip(), flush=True)
        return None
    raise ValueError(("ownership graph", out.returncode, out.stderr))

def named_sources():
    text = (TESTS / "angle_syntax/checker.rs").read_text()
    return {n: raw if raw else json.loads(quoted, strict=False)
            for n, raw, quoted in re.findall(
            r'scratch\(\s*"([^"]+\.and)",\s*(?:r#"(.*?)"#|("(?:\\.|[^"\\])*"))', text, re.S)}

def rust_constants(path):
    text = path.read_text()
    return {n: raw if raw else json.loads(quoted, strict=False)
            for n, raw, quoted in re.findall(
            r'const ([A-Z_]+): &str =\s*(?:r#"(.*?)"#|("(?:\\.|[^"\\])*"));', text, re.S)}

def snapshot(root):
    return {p.relative_to(root).as_posix(): p.read_bytes()
            for p in sorted(root.rglob("*")) if p.is_file()}

def sha_snapshot(files):
    return angle.digest(b"\0".join(k.encode() + b"\0" + v for k, v in sorted(files.items())))

def diagnostics(compiler, work):
    sources = named_sources()
    # Reproduce the new diagnostic distinctions from the upstream checker fixture.
    cases = {
        "missing-call.and": (("error[E0305]: unknown name `missing`",), ("error[E0204]",)),
        "missing-uncalled.and": (("error[E0305]: unknown name `missing`",), ("error[E0204]",)),
        "missing-field-call.and": (("error[E0403]: `R` has no field `z`",), ("error[E0204]",)),
        "missing-field-uncalled.and": (("error[E0403]: `R` has no field `z`",), ("error[E0204]",)),
        "nongeneric-call.and": (("error[E0204]", "for comparisons, parenthesize them"), ("error[E0402]",)),
        "local-call.and": (("error[E0204]",), ("error[E0402]",)),
        "field-call.and": (("error[E0204]",), ("error[E0402]",)),
        "nongeneric-uncalled.and": (("error[E0204]",), ("because `>(` follows",)),
        "local-uncalled.and": (("error[E0204]",), ("because `>(` follows",)),
        "trap-only.and": (("error[E0204]",), ("error[E0402]",)),
        "trap-and-arity.and": (("error[E0204]", ":8:17: error[E0402]"), ()),
        "trap-then-arity.and": (("error[E0204]", ":8:17: error[E0402]"), ()),
        "trap-missing.and": (("error[E0204]", "error[E0305]: unknown name `missing`"), ("error[E0402]",)),
        "trap-nested-arity.and": (("error[E0204]", ":7:32: error[E0402]"), ("`f` takes 2 arguments",)),
        "valid-generic-two-args.and": (("error[E0402]: `take2` takes 2 arguments but 1 was given",), ("error[E0204]",)),
        "valid-generic-zero-args.and": (("error[E0402]: `nothing` takes 0 arguments but 1 was given",), ("error[E0204]",)),
        "cell.and": ((":3:26: error[E0202]: generic arguments do not belong on a struct literal in v0.2",), ("comparison operators cannot be chained",)),
    }
    for name, (wanted, absent) in cases.items():
        path = write(work, name, sources[name])
        for mode in ("check", "ir", "oc"):
            require(run(compiler, mode, path, "v0.2"), 1, wanted, absent)
    require(run(compiler, "check", work / "cell.and", "v0.2", fmt="json"), 1,
            ('"help":"for example: write `const p: Cell<i32> = Cell { value: 0 }`"',))
    chained = write(work, "chained.and", "fn main() {\n    const a = 1\n    const b = a < 2 < 3\n}\n")
    for version in ("v0.1", "v0.2"):
        require(run(compiler, "check", chained, version), 1,
                (":3:21: error[E0202]: comparison operators cannot be chained",))
    print("DIAGNOSTICS", len(cases), "angle cases and two chain versions", flush=True)

def package(compiler, before_compiler, work):
    c = rust_constants(TESTS / "angle_package.rs")
    app = work / "app"
    for rel, key in (("andlang.toml", "ROOT_MANIFEST"), ("src/main.and", "MAIN"),
                     ("src/sibling.and", "SIBLING"), ("helper/andlang.toml", "DEP_MANIFEST"),
                     ("helper/src/lib.and", "DEP_LIB")):
        write(app, rel, c[key])
    original = snapshot(app)
    before = observe(compiler, app)
    if before_compiler:
        equal(observe(before_compiler, app), before, angle.MODES)
    previews = {}
    for rel, needles in (
        ("src/main.and", ("first<i64>(xs[..])", "helper.twice<i64>(41)", "List<i64>", "pick<i64>(take ys)", "first<T>(xs)")),
        ("src/sibling.and", ("fn first<T: Clone>", "xs[0].clone()"))):
        out = require(run(compiler, "fmt", app, extra=(rel,)), 0)
        if out.stderr or any(n.encode() not in out.stdout for n in needles) or snapshot(app) != original:
            raise ValueError(("package preview", rel, out.stderr))
        previews[rel] = out.stdout
    for rel in ("src/unused.and", "helper/src/lib.and"):
        write(app, "src/unused.and", "pub fn unused[T](take v: T) -> T { v }\n")
        snap = snapshot(app)
        out = run(compiler, "fmt", app, extra=(rel,))
        assert out.returncode in (1, 2) and not out.stdout and out.stderr
        assert snapshot(app) == snap
    (app / "src/unused.and").unlink()
    for rel in ("main.and", "/tmp/abs.and", "src/../src/main.and", "src/main.rs", "src/main.and "):
        require(run(compiler, "fmt", app, extra=(rel,)), 2)
        assert snapshot(app) == original
    # Test-only marks in a sibling, followed by an inactive cfg refusal.
    sibling = c["SIBLING"].replace("pub fn pick", "@cfg(test)\npub fn probe[T: Clone](xs: [T]) -> T { first[T](xs) }\n\npub fn pick")
    write(app, "src/sibling.and", sibling)
    snap = snapshot(app)
    out = require(run(compiler, "fmt", app, extra=("src/sibling.and",)), 0)
    assert b"first<T>(xs)" in out.stdout and b"fn probe<T: Clone>" in out.stdout and snapshot(app) == snap
    write(app, "src/sibling.and", c["SIBLING"])
    dormant = c["MAIN"].replace("@cfg(test)\nfn test_only", '@cfg(target_os = "nowhere")\nfn dormant[T](take v: T) -> T { v }\n\n@cfg(test)\nfn test_only')
    write(app, "src/main.and", dormant)
    snap = snapshot(app)
    require(run(compiler, "fmt", app, extra=("src/main.and",)), 1)
    assert snapshot(app) == snap
    write(app, "src/main.and", c["MAIN"])
    assert snapshot(app) == original
    for rel, data in previews.items():
        (app / rel).write_bytes(data)
    write(app, "andlang.toml", c["ROOT_MANIFEST"].replace("[dependencies]", 'language-version = "v0.2"\n\n[dependencies]'))
    converted = snapshot(app)
    after = observe(compiler, app)
    equal(before, after, angle.MODES)
    require(run(compiler, "fmt", app, extra=("src/main.and",)), 1)
    assert snapshot(app) == converted
    standalone = write(work, "dormant.and", 'fn id[T](take v: T) -> T { v }\n\nfn main() { const x = id[i32](1) }\n\n@cfg(target_os = "nowhere")\nfn dormant[T](take v: T) -> T { id[T](v) }\n')
    original_standalone = standalone.read_bytes()
    for args in ((standalone, ()), (work / "no-such.and", ()), (work / "no-such-package", ("src/main.and",))):
        failed = run(compiler, "fmt", args[0], extra=args[1])
        assert failed.returncode in (1, 2) and not failed.stdout and failed.stderr
    assert standalone.read_bytes() == original_standalone
    print("PACKAGE_PREVIEW_OK", flush=True)
    return "package_preview", sha_snapshot(original), sha_snapshot(converted), graph(after, "10 41 1\n", "package_preview")

def cast_and_repairs(compiler, before_compiler, work):
    cases = []
    src = 'struct Id { index: u32 }\nfn f(id: Id) -> bool { id.index as usize < 3 }\nfn main() { println("{f(Id { index: 1 })}") }\n'
    path = write(work, "cast.and", src)
    for bad in (src, src.replace("id.index as usize < 3", "(id.index as usize < 3)")):
        path.write_text(bad)
        require(run(compiler, "check", path, "v0.1"), 0)
        require(run(compiler, "fmt", path), 1, ("cast", "parenthesize"))
        assert path.read_text() == bad
    fixed = src.replace("id.index as usize < 3", "(id.index as usize) < 3")
    path.write_text(fixed)
    before = observe(compiler, path, "v0.1")
    if before_compiler:
        equal(observe(before_compiler, path, "v0.1"), before, angle.MODES)
    out = require(run(compiler, "fmt", path), 0)
    assert b"(id.index as usize) < 3" in out.stdout and path.read_text() == fixed
    path.write_bytes(out.stdout)
    after = observe(compiler, path, "v0.2")
    equal(before, after, angle.MODES)
    cases.append(("cast_repair", angle.digest(fixed.encode()), angle.digest(out.stdout), graph(after, "true\n", "cast_repair")))
    for name, expected in (("cell-repaired.and", "0\n"), ("derive.and", "true\n")):
        source = named_sources()[name]
        path = write(work, name, source)
        observed = observe(compiler, path, "v0.2")
        if before_compiler:
            equal(observe(before_compiler, path, "v0.2"), observed, angle.MODES)
        sha = angle.digest(source.encode())
        cases.append((name.removesuffix(".and").replace("-", "_"), sha, sha, graph(observed, expected, name)))
    print("CAST_AND_REPAIRS_OK", flush=True)
    return cases

def std_markers(compiler, work):
    c = rust_constants(TESTS / "std_language_version.rs")
    lib = work / "std"
    plain = write(work, "plain.and", 'fn main() { println("ok") }\n')
    imported = write(work, "import-fs.and", 'import std.fs\nfn main() { println("ok") }\n')
    def set_std(angle_notation, marker):
        if lib.exists():
            shutil.rmtree(lib)
        key = "ANGLE" if angle_notation else "BRACKET"
        write(lib, "prelude.and", c[key + "_PRELUDE"])
        write(lib, "fs.and", c[key + "_FS"])
        for file in ("primitives", "tuple_cmp", "tuple_clone_fmt_hash", "list", "map", "arena_id", "ffi"):
            write(lib, file + ".and", "pub fn scratch_probe() {}\n")
        if marker is not None:
            write(lib, "language-version", marker)
    for marker in (None, "v0.1", "v0.1\n", "v0.2", "v0.2\n"):
        set_std(marker in ("v0.2", "v0.2\n"), marker)
        require(run(compiler, "check", imported, std=lib), 0)
    set_std(False, "v0.2")
    require(run(compiler, "check", plain, std=lib), 1, ("std/prelude.and",))
    set_std(True, "v0.1\n")
    require(run(compiler, "check", plain, std=lib), 1, ("std/prelude.and",))
    set_std(True, "v0.2")
    write(lib, "fs.and", c["BRACKET_FS"])
    require(run(compiler, "check", imported, std=lib), 1, ("std/fs.and",))
    set_std(True, "v0.2")
    probe = write(work, "v01-caller.and", 'fn id[T](take v: T) -> T { v }\nfn main() { const n = id[i32](1); println("{n}") }\n')
    require(run(compiler, "check", probe, "v0.1", lib), 0)
    for marker in ("v0.3", "v0.3\n", "garbage", "", "v0.2 extra", "v0.2\n\n"):
        set_std(False, marker)
        for mode in ("check", "ir", "oc"):
            require(run(compiler, mode, plain, std=lib), 1, ("unknown language version",))
    set_std(False, None)
    (lib / "language-version").mkdir()
    require(run(compiler, "check", plain, std=lib), 1, ("cannot read", "language-version"))
    real = ROOT / "stage0/std"
    require(run(compiler, "check", imported, std=real), 0)
    shutil.rmtree(lib)
    shutil.copytree(real, lib)
    write(lib, "fs.and", c["ANGLE_FS"])
    require(run(compiler, "check", imported, std=lib), 1, ("std/fs.and",))
    print("STD_MARKERS_OK (scratch library checks only)", flush=True)

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--before", type=Path)
    parser.add_argument("--evidence", type=Path)
    parser.add_argument("--observe-only", action="store_true")
    opt = parser.parse_args()
    compiler = Path(os.environ["ANDC"]).resolve(strict=True)
    before = opt.before.resolve(strict=True) if opt.before else None
    with tempfile.TemporaryDirectory() as tmp:
        work = Path(tmp)
        diagnostics(compiler, work)
        records = [package(compiler, before, work)]
        records.extend(cast_and_repairs(compiler, before, work))
        std_markers(compiler, work)
    statuses = {r[0]: "pending_kernel" if r[3] else "no_graph" for r in records}
    def ledger():
        if opt.evidence:
            with opt.evidence.open("w", newline="") as f:
                writer = csv.writer(f, delimiter="\t", lineterminator="\n")
                writer.writerow(("name", "original_sha256", "converted_sha256", "graph_sha256", "evidence"))
                for n, a, b, g in records:
                    writer.writerow((n, a, b, angle.digest(g) if g else "-", statuses[n]))
    ledger()
    if not opt.observe_only and shutil.which("rocq") and shutil.which("lean"):
        for record in records:
            if record[3] is None:
                continue
            with tempfile.TemporaryDirectory() as tmp:
                old = Path.cwd()
                try:
                    os.chdir(tmp)
                    angle.replay_graphs([record])
                    statuses[record[0]] = "replayed"
                finally:
                    os.chdir(old)
            ledger()
    print("ANGLE_PACKAGE_DELTA", statuses, flush=True)
    return int(any(s != "replayed" for s in statuses.values()))

if __name__ == "__main__":
    sys.exit(main())
