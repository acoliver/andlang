"""Validate the upstream host binding signature gate; replay only new graphs.

The upstream census pins are normative. Invalid ABI declarations are
checked by compiler diagnostics/graph refusal only, never executed.
A caller graph does not discharge any runtime or foreign-provider premise.
"""
import argparse
import csv
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
import sys

import check
import suite
import batch

ROOT = check.FORMAL.parent
QUOTED = r'"(?:[^"\\]|\\.)*"'
CASE = re.compile(r'\(\s*(' + QUOTED + r'),\s*(' + QUOTED + r'),\s*('
                  + QUOTED + r'),\s*(None|Some\((' + QUOTED + r')\))\s*\)')


def digest(b):
    return hashlib.sha256(b).hexdigest()


def observe(compiler, path, command, library=None):
    env = os.environ.copy()
    if library:
        env["ANDLANG_STD_DIR"] = str(library)
    return subprocess.run([compiler, command, "--error-format=short", path],
                          cwd=ROOT, env=env, capture_output=True, timeout=180)


def checked(compiler, path, library=None):
    r = observe(compiler, path, "check", library)
    if r.returncode:
        raise ValueError(f"{path.name}: unexpectedly rejected source {r.stderr!r}")


def refuse(r, *needles):
    if r.returncode != 3 or r.stdout or not all(n.encode() in r.stderr for n in needles):
        raise ValueError(f"expected status-3 refusal {needles}: {r.returncode} {r.stderr!r}")


def rows(r):
    if r.returncode or r.stderr:
        raise ValueError(f"census failed: {r.returncode} {r.stderr!r}")
    return [l.split("\t") for l in r.stdout.decode().splitlines() if l.startswith("CENSUS\t")]


def fate(census, name):
    found = [r[1:4:2] for r in census if r[4].endswith(":" + name)]
    if len(found) != 1:
        raise ValueError(f"missing/ambiguous census row {name}")
    return tuple(found[0])


def positive_graph(r):
    if r.returncode or r.stderr or re.findall(rb"main_rows result after = (true|false)\.", r.stdout) != [b"true"]:
        raise ValueError(f"expected accepting graph: {r.returncode} {r.stderr!r}")
    return r.stdout


def graph_row(name, source, oc, census, og, runtime, evidence):
    return [name, digest(source.encode()), digest(oc) if oc else "-", census,
            str(og), runtime, evidence]


def check_cases(compiler, work, fixture):
    section = fixture.split("fn a_runtime_symbol_is_a_binding_only_with_the_library_types()", 1)[1]
    cases = CASE.findall(section.split("for (tag, source, symbol, refusal)", 1)[0])
    if len(cases) != 18:
        raise ValueError("upstream host signature table changed; review its new cases")
    records, graphs = [], []
    for tag, literal, sym, option, reason in cases:
        name, source, symbol = map(json.loads, (tag, literal, sym))
        if not re.fullmatch(r"[a-z][a-z0-9_]*", name):
            raise ValueError(name)
        path = work / ("OgHost_" + name + ".and")
        path.write_text(source)
        checked(compiler, path)
        census = fate(rows(observe(compiler, path, "oc-census")), "main")
        oc = observe(compiler, path, "oc")
        og = observe(compiler, path, "og")
        if option == "None":
            if census != ("valid", ""):
                raise ValueError(f"{name}: expected closed caller, got {census}")
            graph = positive_graph(oc)
            graphs.append((name, graph))
            # User-supplied declarations are not the interpreter's library
            # binding. Do not execute them or claim provider semantics.
            if og.returncode not in (0, 3):
                raise ValueError(f"{name}: unexpected old lowering status")
            evidence = graph_row(name, source, graph, "valid_closed", og.returncode,
                                 "not_run_user_decl", "pending_kernel")
        else:
            message = json.loads(reason)
            symbol_text = "the runtime's `" + symbol + "`"
            if census[0] != "refused" or not all(s in census[1] for s in (symbol_text, message)):
                raise ValueError(f"{name}: wrong census refusal: {census}")
            refuse(oc, symbol_text, message)
            # The old lowering need not provide the new detailed OC reason,
            # but must not grant a verdict to an incompatible declaration.
            refuse(og, "not yet ported:")
            evidence = graph_row(name, source, None, "refused", og.returncode,
                                 "not_run_invalid_decl", "no_graph")
        records.append(evidence)
        print("HOST_CASE", name, evidence[3:], flush=True)

    source = json.loads(re.search(r"let wrapped = (" + QUOTED + r");", section).group(1))
    name = "wrapper"
    path = work / ("OgHost_" + name + ".and")
    path.write_text(source)
    checked(compiler, path)
    census = rows(observe(compiler, path, "oc-census"))
    what, why = fate(census, "wrapper")
    if what != "refused" or "with other types than the library's" not in why or fate(census, "main") != ("valid", "open"):
        raise ValueError("wrapper refusal did not propagate to open caller")
    refuse(observe(compiler, path, "oc"), "with other types than the library's")
    og = observe(compiler, path, "og")
    refuse(og, "not yet ported:")
    records.append(graph_row(name, source, None, "wrapper_refused_main_open", og.returncode,
                             "not_run_invalid_decl", "no_graph"))
    print("HOST_CASE wrapper refused; main open", flush=True)
    return records, graphs


def library_controls(compiler, work):
    imports = "import std.io\nimport std.fs\nimport std.env\nimport std.process\nfn main() {}\n"
    plain = 'fn main() { println("ok") }\n'
    path = work / "host_table.and"
    path.write_text(imports)
    rows(observe(compiler, path, "oc-census"))
    decls = observe(compiler, path, "decls")
    for sym in ("stream_flush", "fs_exists", "env_var", "command_wait",
                "cstr_len", "arena_generation"):
        if decls.returncode or ("@and_rt_" + sym + " extern").encode() not in decls.stdout:
            raise ValueError(f"binding not loaded: {sym}")
    library = next(p for p in (ROOT / "std", ROOT / "stage0/std") if p.is_dir())
    for tag, file, old, new, loaded, expected_unloaded in (
        ("io", "io.and", "fn and_rt_stream_flush(fd: i32) -> i32",
         "fn and_rt_stream_flush(take fd: i32) -> i32", imports, 0),
        ("ffi", "ffi.and", "fn and_rt_cstr_len(p: *u8) -> usize",
         "fn and_rt_cstr_len(take p: *u8) -> usize", plain, 3),
    ):
        copied = work / ("std_" + tag)
        shutil.copytree(library, copied)
        edited = copied / file
        text = edited.read_text()
        if text.count(old) != 1:
            raise ValueError("upstream library control changed")
        edited.write_text(text.replace(old, new))
        path.write_text(loaded)
        checked(compiler, path, copied)
        for command in ("oc-census", "oc", "og"):
            refuse(observe(compiler, path, command, copied),
                   "the library's declaration", "differs from the host table's")
        path.write_text(plain)
        result = observe(compiler, path, "oc-census", copied)
        if result.returncode != expected_unloaded:
            raise ValueError(f"{tag}: unloaded module behavior changed")
        print("LIBRARY_CONTROL", tag, "loaded refused; plain status", expected_unloaded, flush=True)


def actual_runtime_control(compiler, work):
    name = "library_runtime"
    source = 'import std.process\nfn main() { println("{process.id() > 0}") }\n'
    path = work / ("OgHost_" + name + ".and")
    path.write_text(source)
    checked(compiler, path)
    runtime = observe(compiler, path, "interp")
    if runtime.returncode or runtime.stderr or runtime.stdout != b"true\n":
        raise ValueError(f"actual library binding interpreter control failed {runtime.stderr!r}")
    graph = positive_graph(observe(compiler, path, "oc"))
    main = fate(rows(observe(compiler, path, "oc-census")), "main")
    if main != ("valid", ""):
        raise ValueError("actual library binding caller is not closed")
    og = observe(compiler, path, "og")
    print("LIBRARY_RUNTIME actual interpreter matched true", flush=True)
    return graph_row(name, source, graph, "valid_closed", og.returncode,
                     "interpreter_true", "pending_kernel"), (name, graph)


def replay(graphs):
    """Extract actual Rocq-checked compiler graphs and replay in Lean kernel."""
    trial = [check.PRELUDE]
    expected = {}
    for name, graph in graphs:
        mod = "OgHost_" + name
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
        raise ValueError("host graph extraction set changed")
    if Path("Engine.lean").read_bytes() != (check.LEAN / "Pilot/Validator.lean").read_bytes():
        raise ValueError("host validator differs from reviewed extraction")
    os.environ["LEAN_PATH"] = str(Path.cwd())
    subprocess.run(["lean", "-DwarningAsError=true", "-o", "Engine.olean",
                    "Engine.lean"], check=True, timeout=300)
    batch.replay("Hosts", expected)


def write_evidence(path, records):
    if path:
        with path.open("w", newline="") as f:
            writer = csv.writer(f, delimiter="\t", lineterminator="\n")
            writer.writerow(("name", "source_sha256", "graph_sha256", "census",
                             "og_status", "runtime", "evidence"))
            writer.writerows(records)


def main():
    args = argparse.ArgumentParser()
    args.add_argument("--evidence", type=Path, help="optional TSV output")
    args.add_argument("--observe-only", action="store_true",
                      help="run compiler checks; leave all new graph proofs pending (nonzero)")
    opt = args.parse_args()
    compiler = Path(os.environ["ANDC"]).resolve(strict=True)
    fixture = (ROOT / "stage0/tests/ownership_census.rs").read_text()
    with tempfile.TemporaryDirectory() as tmp:
        work = Path(tmp)
        records, graphs = check_cases(compiler, work, fixture)
        library_controls(compiler, work)
        row, graph = actual_runtime_control(compiler, work)
        records.append(row)
        graphs.append(graph)
    write_evidence(opt.evidence, records)
    if not opt.observe_only:
        if not shutil.which("rocq") or not shutil.which("lean"):
            print("HOST_KERNEL_PENDING: missing Rocq or Lean", flush=True)
        else:
            for offset in range(0, len(graphs), 2):
                group = graphs[offset:offset+2]
                with tempfile.TemporaryDirectory() as tmp:
                    old = Path.cwd()
                    try:
                        os.chdir(tmp)
                        replay(group)
                    finally:
                        os.chdir(old)
                completed = {name for name, _ in group}
                for row in records:
                    if row[0] in completed:
                        row[-1] = "replayed"
                write_evidence(opt.evidence, records)
    pending = sum(r[-1] == "pending_kernel" for r in records)
    print(f"HOST_CASES {len(records)}: {len(graphs)-pending} kernel-replayed, {pending} pending", flush=True)
    return int(bool(pending))


if __name__ == "__main__":
    sys.exit(main())
