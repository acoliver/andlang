"""Gate 5 syntax transfer: check the same programs under both source versions.

Replay only the new v0.2 graph inputs (and a mixed-package pair), without
replaying the old v0.1 migration backlog. A graphless legal input remains
pending even when parsing, typed IR, census and execution agree.
"""
import argparse
import csv
import hashlib
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile

import batch
import check
import ownership_pins as pins
import suite

ROOT = check.FORMAL.parent
EXISTING = (
    "calls_b65_t_none_of_t",
    "calls_b65_t_branchy_none",
    "calls_il_compare_some_max",
    "calls_il_tuple_part_as_index",
    "patterns_sl_param_list",
    "patterns_sl_body_changes_list_after_copy",
    "patterns_sl_guard_over_param_list",
)
# Small controls for the upstream angle-rewrite and angle-syntax tests.
DIRECT = {
    "angle_id_call": ('fn id[T](take x: T) -> T { x }\n'
                      'fn main() { println("{id[i32](1)} {id[i32](2)}") }\n',
                      "1 2\n", True),
    "angle_index_generic": ('fn id[T](take x: T) -> T { x }\n'
                            'fn main() { const a = [10, 20, 30]; const i = 1; '
                            'println("{id[i64](a[i])} {a[2]}") }\n',
                            "20 30\n", True),
    "angle_nested_types": ('fn main() { var outer = List[List[i32]].new(); '
                           'var inner = List[i32].new(); inner.push(7); '
                           'outer.push(take inner); println("{outer.len()}") }\n',
                           "1\n", False),
    "angle_comparisons": ('fn f(a: bool, b: bool) -> bool { a && b }\n'
                          'fn main() { const a = 1; const b = 2; const c = 3; '
                          'const d = 4; const ok = f((a < b), (c > (d))); '
                          'println("{ok}") }\n',
                          "false\n", False),
}
MODES = ("check", "ir", "oc", "oc-census", "interp")


def run(compiler, *args):
    return subprocess.run([compiler, *args], cwd=ROOT, capture_output=True,
                          timeout=120)


def observe(compiler, path, version=None):
    flags = [] if version is None else [f"--language-version={version}"]
    # Never execute an input whose source check did not succeed.
    out = {"check": run(compiler, "check", "--error-format=short", *flags, path)}
    if out["check"].returncode != 0:
        raise ValueError(f"{path.name}: legal source rejected")
    out.update({m: run(compiler, m, "--error-format=short", *flags, path)
                for m in MODES[1:]})
    return out


def digest(data):
    return hashlib.sha256(data).hexdigest()


def compare(name, before, after, expected, may_be_pending):
    for mode in MODES:
        a, b = before[mode], after[mode]
        if (a.returncode, a.stdout, a.stderr) != (b.returncode, b.stdout, b.stderr):
            raise ValueError(f"{name}: {mode} differs across versions")
    if after["ir"].returncode != 0 or after["interp"].returncode != 0:
        raise ValueError(f"{name}: legal input did not elaborate or execute")
    if after["interp"].stdout != expected.encode():
        raise ValueError(f"{name}: interpreter disagrees with independent expected output")
    graph = after["oc"]
    if graph.returncode == 0 and re.findall(
            rb"main_rows result after = (true|false)\.", graph.stdout) == [b"true"]:
        return graph.stdout
    if (may_be_pending and graph.returncode == 3 and not graph.stdout and
            graph.stderr.startswith(b"not yet ported: ")):
        print(f"ANGLE_PENDING {name}: {graph.stderr.decode().strip()}", flush=True)
        return None
    raise ValueError(f"{name}: no legal graph verdict")


def file_case(compiler, work, name, source, expected, may_be_pending=False):
    path = work / ("OgAngle_" + name + ".and")
    original = source.encode()
    path.write_bytes(original)
    before = observe(compiler, path, "v0.1")
    rewrite = run(compiler, "fmt", "--to-angle", path)
    if rewrite.returncode or rewrite.stderr or not rewrite.stdout:
        raise ValueError(f"{name}: legal rewrite refused")
    if path.read_bytes() != original:
        raise ValueError(f"{name}: preview edited its input")
    path.write_bytes(rewrite.stdout)
    after = observe(compiler, path, "v0.2")
    graph = compare(name, before, after, expected, may_be_pending)
    return (name, digest(original), digest(rewrite.stdout), graph)


def package_case(compiler, work):
    """Two mixed-language packages; swap the per-package versions."""
    app, dep = work / "app", work / "dep"
    def write_versions(app_version, dep_version):
        payload = []
        for folder, version, src in (
            (app, app_version, 'import dep\nfn main() { var xs = List[i32].new(); '
                               'xs.push(6); println("{dep.size(xs)}") }\n'),
            (dep, dep_version, 'pub fn size(xs: List[i32]) -> usize { xs.len() }\n'),
        ):
            (folder / "src").mkdir(parents=True, exist_ok=True)
            manifest = (f'[package]\nname = "{folder.name}"\nversion = "0.1.0"\n'
                        f'edition = "2027"\nlanguage-version = "{version}"\n')
            if folder == app:
                manifest += '[dependencies]\ndep = { path = "../dep" }\n'
            body = src.replace("List[i32]", "List<i32>") if version == "v0.2" else src
            (folder / "andlang.toml").write_text(manifest)
            (folder / "src" / ("main.and" if folder == app else "lib.and")).write_text(body)
            payload.extend((manifest.encode(), body.encode()))
        return digest(b"\0".join(payload))
    before_sha = write_versions("v0.1", "v0.2")
    before = observe(compiler, app)
    after_sha = write_versions("v0.2", "v0.1")
    after = observe(compiler, app)
    graph = compare("angle_mixed_package", before, after, "1\n", False)
    return ("angle_mixed_package", before_sha, after_sha, graph)


def syntax_controls(compiler, work):
    # A comparison which would be read as generics must not be rewritten.
    trap = work / "comparison_trap.and"
    trap.write_text('fn f(a: bool, b: bool) -> bool { a && b }\n'
                    'fn main() { const a = 1; const b = 2; const c = 3; '
                    'const d = 4; println("{f(a < b, c > (d))}") }\n')
    before = trap.read_bytes()
    if run(compiler, "check", "--error-format=short", trap).returncode:
        raise ValueError("legacy comparison must type-check")
    refused = run(compiler, "fmt", "--to-angle", trap)
    if (refused.returncode != 1 or refused.stdout or b"parenthesize" not in refused.stderr
            or trap.read_bytes() != before):
        raise ValueError("ambiguous comparison preview did not refuse without edits")
    # Compiler-supplied formatter fixtures for both versions.
    for stem, version in (("angle-boundaries", "v0.1"), ("v02/angle-v02", "v0.2")):
        prefix = ROOT / "tests/fmt" / stem
        path = work / (prefix.name + ".and")
        path.write_bytes(Path(str(prefix) + ".in.and").read_bytes())
        expected = Path(str(prefix) + ".out.and").read_bytes()
        for _ in range(2):
            result = run(compiler, "fmt", f"--language-version={version}", path)
            if result.returncode or path.read_bytes() != expected:
                raise ValueError(f"{stem}: formatter fixture disagreement")
        if run(compiler, "fmt", f"--language-version={version}", "--check", path).returncode:
            raise ValueError(f"{stem}: formatter output is not stable")
    print("ANGLE_SYNTAX_CONTROLS_OK", flush=True)


def replay_graphs(cases):
    """Use the same extraction and fresh-kernel replay as ownership_pins."""
    expected = {}
    trial = [check.PRELUDE]
    for name, _, _, graph in cases:
        mod = "OgAngle_" + name
        Path(mod + ".v").write_bytes(graph)
        subprocess.run(["rocq", "compile", "-q", "-Q", check.FORMAL / "theories",
                        "Core0", "-Q", ".", "Pin", mod + ".v"], check=True, timeout=300)
        root = "run" + mod
        expected[root] = "true"
        trial.append(f"""From Pin Require {mod}.
Definition {root} (_ : unit) := GraphHandoff.validate11 {mod}.g {mod}.ifc {mod}.own {mod}.ph {mod}.evidence 0 {mod}.start {mod}.main_rows {mod}.result {mod}.after.
Example same_{mod} : {root} tt = true.
Proof. exact {mod}.verdict. Qed.
""")
    trial.append('Extraction "trial.json" both lost ' + " ".join(expected) + ".\n")
    Path("Trial.v").write_text("".join(trial))
    subprocess.run(["rocq", "compile", "-q", "-Q", check.FORMAL / "theories",
                    "Core0", "-Q", ".", "Pin", "Trial.v"], check=True, timeout=300)
    if suite.render("trial.json") != set(expected) | {"both", "lost"}:
        raise ValueError("angle extraction graph set changed")
    if Path("Engine.lean").read_bytes() != (check.LEAN / "Pilot/Validator.lean").read_bytes():
        raise ValueError("angle validator differs from reviewed extraction")
    os.environ["LEAN_PATH"] = str(Path.cwd())
    subprocess.run(["lean", "-DwarningAsError=true", "-o", "Engine.olean",
                    "Engine.lean"], check=True, timeout=300)
    batch.replay("Angles", expected)


def main():
    arg = argparse.ArgumentParser()
    arg.add_argument("--evidence", type=Path, help="optional TSV output path")
    opt = arg.parse_args()
    evidence = opt.evidence.resolve() if opt.evidence else None
    compiler = Path(os.environ["ANDC"]).resolve(strict=True)
    sources = {n: (s, pin) for n, s, pin, _ in pins.collect()}
    cases = []
    with tempfile.TemporaryDirectory() as tmp:
        work = Path(tmp)
        syntax_controls(compiler, work)
        for name in EXISTING:
            source, pin = sources[name]
            if pin != "Legal":
                raise ValueError(f"{name}: expected legal upstream pin")
            expected = pins.PIN_CONTROLS[name]["interpreter_stdout"]
            cases.append(file_case(compiler, work, name, source, expected))
        for name, (source, expected, pending) in DIRECT.items():
            cases.append(file_case(compiler, work, name, source, expected, pending))
        cases.append(package_case(compiler, work))
    graphs = [r for r in cases if r[3] is not None]
    for start in range(0, len(graphs), 2):
        with tempfile.TemporaryDirectory() as tmp:
            old = Path.cwd()
            try:
                os.chdir(tmp)
                replay_graphs(graphs[start:start + 2])
            finally:
                os.chdir(old)
    if evidence:
        with evidence.open("w", newline="") as f:
            writer = csv.writer(f, delimiter="\t", lineterminator="\n")
            writer.writerow(("name", "original_sha256", "converted_sha256",
                             "graph_sha256", "evidence"))
            for name, before, after, graph in cases:
                writer.writerow((name, before, after, digest(graph) if graph else "-",
                                 "replayed" if graph else "no_graph"))
    print(f"ANGLE_CASES {len(cases)}: {len(graphs)} kernel-replayed; "
          f"{len(cases)-len(graphs)} graph expectations pending", flush=True)
    return int(len(graphs) != len(cases))


if __name__ == "__main__":
    sys.exit(main())
