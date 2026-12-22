"""Re-observe the upstream batch preview and scratch migration delta.

This checks actual compiler output, not semantic equivalence or kernel proof.
Run with --replay only when the independent Rocq and Lean kernels are installed.
"""
import argparse
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
import time

import angle_generics as angle

ROOT = angle.ROOT
TEST = ROOT / "stage0/tests/angle_scratch_migration.rs"
STD = ROOT / ("std" if (ROOT / "std").is_dir() else "stage0/std")


def require(ok, details):
    if not ok:
        raise ValueError(details)


def run(exe, *args, std=None, status=0):
    env = os.environ.copy()
    env.pop("ANDLANG_RUNTIME_DIR", None)
    env.pop("ANDLANG_STD_DIR", None)
    if std is not None:
        env["ANDLANG_STD_DIR"] = str(std)
    r = subprocess.run([exe, *args], cwd=ROOT, env=env,
                       capture_output=True, timeout=240)
    require(r.returncode == status and (status == 0 or not r.stdout),
            (args, r.returncode, r.stderr[:2000], r.stdout[:200]))
    if status == 0:
        require(not r.stderr, (args, r.stderr[:2000]))
    return r


def write(root, rel, data):
    path = root / rel
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(data)
    return path


def snapshot(root):
    return {str(p.relative_to(root)): angle.digest(p.read_bytes())
            for p in sorted(root.rglob("*"))
            if p.is_file() and ".andlang-cache" not in p.relative_to(root).parts}


def split_frames(data, count):
    at, frames = 0, []
    while at < len(data):
        nl = data.find(b"\n", at)
        require(nl >= at, "missing length terminator")
        digits = data[at:nl]
        require(re.fullmatch(rb"0|[1-9][0-9]*", digits), ("invalid length", digits))
        n = int(digits)
        at = nl + 1
        require(at + n <= len(data), "truncated frame")
        body = data[at:at+n]
        body.decode("utf-8", errors="strict")
        frames.append(body)
        at += n
    require(len(frames) == count, ("frame count", count, len(frames)))
    return frames


def normalized_ir(data):
    # Mirror the upstream final-span rule, preserving the program header
    # and the final pattern suffix. Byte-based; do not strip other whitespace.
    return b"\n".join(line if line.startswith(b"program ") else
                      re.sub(rb" @[0-9]+:[0-9]+( pattern)?$", rb" @\1", line)
                      for line in data.split(b"\n"))


def preview(exe, package, rel, **kwargs):
    return run(exe, "fmt", "--to-angle", package, rel, **kwargs)


def batch(exe, package, rels, **kwargs):
    return run(exe, "fmt", "--to-angle", "--batch", package, *rels, **kwargs)


def ir(exe, package, **kwargs):
    result = run(exe, "ir", "--error-format=short", package, **kwargs).stdout
    require(result, "empty IR")
    return result


def with_version(manifest):
    require(b"[package]\n" in manifest and b"language-version" not in manifest,
            "unexpected manifest")
    return manifest.replace(b"[package]\n", b'[package]\nlanguage-version = "v0.2"\n', 1)


def corpus(exe, work):
    compiler = ROOT / "compiler"
    before = snapshot(compiler), snapshot(STD)
    source = TEST.read_text()
    names = re.search(r"const ALL_STD_FILES:.*?= \[(.*?)\];", source, re.S)
    std_names = ["std/" + s for s in re.findall(r'"([^"]+\.and)"', names[1])]
    require(len(std_names) == 13, "upstream std list changed")
    require(not (STD / "language-version").exists(), "std already converted")
    rels = sorted(str(p.relative_to(compiler)) for p in
                  (compiler / "src").rglob("*.and")) + std_names
    start = time.monotonic()
    out = batch(exe, compiler, rels).stdout
    elapsed = time.monotonic() - start
    converted, scratch_std = work / "converted-compiler", work / "scratch-std"
    frames = split_frames(out, len(rels))
    for rel, body in zip(rels, frames):
        if rel.startswith("std/"):
            write(scratch_std, rel[4:], body)
        else:
            write(converted, rel, body)
    write(scratch_std, "language-version", b"v0.2\n")
    write(converted, "andlang.toml", with_version((compiler / "andlang.toml").read_bytes()))
    original = ir(exe, compiler)
    real = ir(exe, converted)
    scratch = ir(exe, converted, std=scratch_std)
    for std in (None, scratch_std):
        run(exe, "check", "--error-format=short", converted, std=std)
    for name, data in (("real_std", real), ("scratch_std", scratch)):
        require(normalized_ir(original) == normalized_ir(data),
                ("normalized compiler IR mismatch", name))
    require(before == (snapshot(compiler), snapshot(STD)), "checked-in sources edited")
    print("CORPUS", len(rels), "frames, normalized IR equal", flush=True)
    return dict(compiler_sources=len(rels)-len(std_names), std_sources=len(std_names),
                batch_seconds=round(elapsed, 3), framed_bytes=len(out),
                frame_sha256=angle.digest(out),
                files=[dict(path=r, sha256=angle.digest(b)) for r,b in zip(rels,frames)],
                normalized_ir_sha256=angle.digest(normalized_ir(original)),
                actual_ir_sha256={k: angle.digest(v) for k,v in
                                  (("original", original), ("real_std", real), ("scratch_std", scratch))},
                original_tree_unchanged=True)


def package(root, name, main, sibling=None, version=False):
    manifest = (f'[package]\nname = "{name}"\nversion = "1.0.0"\nedition = "2027"\n').encode()
    write(root, "andlang.toml", with_version(manifest) if version else manifest)
    write(root, "src/main.and", main)
    if sibling is not None:
        write(root, "src/sibling.and", sibling)
    return root


def observe_legal(exe, root, expected, key, graphs):
    run(exe, "check", "--error-format=short", root)
    output = run(exe, "interp", "--error-format=short", root).stdout
    require(output == expected, (key, "interpreter mismatch", output, expected))
    r = subprocess.run([exe, "oc", "--error-format=short", root], cwd=ROOT,
                       capture_output=True, timeout=120)
    if r.returncode == 0:
        require(not r.stderr and re.findall(rb"main_rows result after = (true|false)\.", r.stdout) == [b"true"],
                (key, "unexpected graph", r.stderr))
        graphs.append((key, "", "", r.stdout))
        observation = dict(evidence="pending_kernel", graph_sha256=angle.digest(r.stdout))
    else:
        require(r.returncode == 3 and not r.stdout and r.stderr.startswith(b"not yet ported: "),
                (key, "unexpected graph refusal", r.returncode, r.stderr))
        observation = dict(evidence="no_graph", refusal=r.stderr.decode().strip())
    census = run(exe, "oc-census", root).stdout
    require(census, (key, "empty census"))
    return dict(case=key, interpreter_stdout=output.decode(),
                census_sha256=angle.digest(census), **observation)


def probes(exe, prior, work, graphs):
    # Exact upstream two-file BOM/non-ASCII fixture.
    main = ('\ufeffimport self.sibling.{first}\n\nfn main() {\n'
            '    const xs = [1, 2]\n    println("{first[i64](xs[..])} café")\n}\n').encode()
    sibling = b"pub fn first[T: Clone](xs: [T]) -> T { xs[0].clone() }\n"
    root = package(work / "batch-app", "batch_app", main, sibling)
    snapshot_before = snapshot(root)
    rels = ["src/main.and", "src/sibling.and"]
    frames = split_frames(batch(exe, root, rels).stdout, len(rels))
    for i, rel in enumerate(rels):
        require(frames[i] == preview(exe, root, rel).stdout == preview(prior, root, rel).stdout,
                ("independent preview mismatch", rel))
    require(frames[0].startswith(b"\xef\xbb\xbf") and b"first<i64>(xs[..])" in frames[0]
            and "café".encode() in frames[0] and b"fn first<T: Clone>" in frames[1],
            "BOM, non-ASCII, or generic notation lost")
    require(split_frames(batch(exe, root, rels[::-1] + rels[:1]).stdout, 3)
            == [frames[1], frames[0], frames[0]], "request order or duplicate lost")
    failure = batch(exe, root, [rels[0], "src/unused.and"], status=1)
    single = preview(exe, root, "src/unused.and", status=1)
    require(failure.stderr == single.stderr and b"src/unused.and cannot be converted" in failure.stderr,
            "refusal diagnostic differs")
    missing = work / "no-such-package"
    batch(exe, missing, rels[:1], status=1)
    invalid = [["main.and"], ["/tmp/abs.and"], ["src/../src/main.and"],
               ["src/main.rs"], ["std/sub/env.and"], [rels[0], "src/../src/main.and"], []]
    for request in invalid:
        result = batch(exe, missing, request, status=2)
        require(result.stderr.startswith(b"usage: "), ("missing usage", request))
    require(snapshot(root) == snapshot_before, "batch edited the original")
    converted = package(work / "batch-converted", "batch_app", *frames, version=True)
    require(normalized_ir(ir(exe, root)) == normalized_ir(ir(exe, converted)),
            "batch package IR mismatch")
    observed = [observe_legal(exe, p, "1 café\n".encode(), "batch_" + k, graphs)
                for k,p in (("original", root), ("converted", converted))]
    # Exact upstream annotation-looking literal fixture and tamper controls.
    source = b'fn id[T](take v: T) -> T { v }\nfn main() {\n    const x = id[i64](41)\n    println("{x} @12:34")\n}\n'
    orig = package(work / "neg_probe", "neg_probe", source)
    before = snapshot(orig)
    converted_source = preview(exe, orig, "src/main.and").stdout
    require(converted_source == preview(prior, orig, "src/main.and").stdout and
            b"id<i64>(41)" in converted_source and b"@12:34" in converted_source,
            "single preview changed")
    require(snapshot(orig) == before, "preview edited the original")
    conv = package(work / "neg_conv", "neg_probe", converted_source, version=True)
    norm = normalized_ir(ir(exe, orig))
    require(norm == normalized_ir(ir(exe, conv)), "clean migration IR differs")
    for key, old, new, expected in (
        ("semantic", b"id<i64>(41)", b"id<i64>(42)", b"42 @12:34\n"),
        ("string", b"@12:34", b"@99:99", b"41 @99:99\n"),
    ):
        tampered = converted_source.replace(old, new, 1)
        require(tampered != converted_source, "tamper did not apply")
        pkg = package(work / ("neg_" + key), "neg_probe", tampered, version=True)
        require(norm != normalized_ir(ir(exe, pkg)), (key, "tamper concealed"))
        observed.append(observe_legal(exe, pkg, expected, "probe_" + key, graphs))
    for key, pkg in (("original", orig), ("converted", conv)):
        observed.append(observe_legal(exe, pkg, b"41 @12:34\n", "probe_" + key, graphs))
    # Exercise the exact normalization boundary independently of compiler spans.
    pairs = [(b'x @5:6', b'x @9:10', True),
             (b'x @5:6', b'x', False),
             (b'int 1 : i64 @5:6', b'int 2 : i64 @5:6', False),
             (b'str "@12:34" : str @5:6', b'str "@12:34" : str @9:10', True),
             (b'str "@12:34" : str @5:6', b'str "@99:99" : str @5:6', False),
             (b'x @5:6 pattern', b'x @9:10 pattern', True),
             (b'program p main=1 link=a @12:34', b'program p main=1 link=a @99:99', False),
             (b'x @5:6 y', b'x @9:10 y', False),
             (b'x @5:6y', b'x @9:10y', False)]
    for a,b,eq in pairs:
        require((normalized_ir(a) == normalized_ir(b)) == eq, (a,b,eq))
    for data, count in ((b"03\nabc",1),(b"-1\na",1),(b"5\nabc",1),
                        (b"1\naX",1),(b"1\na",2),(b"1\n\xff",1)):
        try:
            split_frames(data,count)
        except (ValueError, UnicodeError):
            pass
        else:
            raise ValueError(("accepted malformed frame",data,count))
    print("PROBES", len(observed), "legal interpreter cases; batch contracts and tamper controls", flush=True)
    return dict(frames=[dict(path=r, sha256=angle.digest(b), bytes=len(b)) for r,b in zip(rels,frames)],
                invalid_requests=len(invalid), later_refusal=True, duplicate_order=True,
                normalizer_pairs=len(pairs), malformed_frames=6, observations=observed)


def target_frames(exe):
    names = ["to_angle_command", "standalone", "package_file", "valid_rel",
             "batch", "convert_loaded", "formatted_preview", "check_uses", "check_file_options"]
    r = run(exe, "oc-census", "--function", ",".join(names), ROOT / "compiler")
    parts = re.split(rb"^OC-FUNCTION\t", r.stdout, flags=re.M)
    require(not parts[0] and len(parts) > 1, "no targeted compiler frames")
    result = []
    for section in parts[1:]:
        header, body = section.split(b"\n", 1)
        result.append(dict(header=header.decode(), node_lines=len(body.splitlines()),
                           node_sha256=angle.digest(body), evidence="targeted_frame_observation"))
    owners = {r["header"].split("\t", 1)[0] for r in result}
    want = {"u0:angle_rewrite:" + n for n in names if n != "check_file_options"}
    want.add("u0:main:check_file_options")
    require(owners == want and len(result) == len(want),
            ("incomplete targeted frame set", owners, want))
    return result


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--before", type=Path, required=True)
    parser.add_argument("--evidence", type=Path, required=True)
    parser.add_argument("--replay", action="store_true")
    args = parser.parse_args()
    exe = Path(os.environ["ANDC"]).resolve(strict=True)
    prior = args.before.resolve(strict=True)
    graphs = []
    with tempfile.TemporaryDirectory(prefix="andlang_angle_batch_") as tmp:
        work = Path(tmp)
        controls = probes(exe, prior, work, graphs)
        whole = corpus(exe, work)
    frames = target_frames(exe)
    report = dict(probes=controls, corpus=whole, compiler_frames=frames)
    args.evidence.write_text(json.dumps(report, indent=2) + "\n")
    if args.replay:
        require(shutil.which("rocq") and shutil.which("lean"), "kernel replay unavailable")
        with tempfile.TemporaryDirectory(prefix="angle_batch_replay_") as tmp:
            cwd = Path.cwd()
            try:
                os.chdir(tmp)
                angle.replay_graphs(graphs)
            finally:
                os.chdir(cwd)
        for row in controls["observations"]:
            if row["evidence"] == "pending_kernel":
                row["evidence"] = "replayed"
        args.evidence.write_text(json.dumps(report, indent=2) + "\n")


if __name__ == "__main__":
    main()
