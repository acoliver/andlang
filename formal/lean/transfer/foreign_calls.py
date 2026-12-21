"""Transfer the upstream direct-foreign-call delta, not foreign providers.

The source fixtures are normative; compiler graphs and the symbol sidecar
are separately checked. No unmodelled foreign program is linked or executed.
Even a kernel-replayed true graph is only caller-graph evidence, conditional
on all named providers; it discharges none of their four premises.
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
import sys
import tempfile

import batch
import check
import suite

ROOT = check.FORMAL.parent
sys.path.insert(0, str(ROOT / "tools"))
import oc_census_sharded as shards

FIXTURE = ROOT / "stage0/tests/ownership_foreign.rs"
Q = r'"(?:[^"\\]|\\.)*"'
PREMISES = "abi_and_valid_values,ordinary_return,tracked_state_preserved,no_callback"
OLD = 'extern "C" {\n    @safe fn outside(x: i32) -> i32\n}\n\nfn main() {\n    println("{outside(0)}")\n}\n'

def table(text, function, columns):
    part = text.split("fn " + function + "()", 1)[1].split("for (name,", 1)[0]
    pattern = r"\(\s*" + r"\s*,\s*".join("(" + Q + ")" for _ in range(columns)) + r"\s*\)"
    return [tuple(json.loads(x) for x in row) for row in re.findall(pattern, part)]

def call_source(text, name):
    return json.loads(re.search(r'let ' + name + r' = text\(&run\(&\["oc-census"\], "' + name + r'", (' + Q + r')\)\)', text)[1])

def run(compiler, path, *args):
    return subprocess.run([compiler, *args, "--error-format=short", path],
                          cwd=ROOT, capture_output=True, timeout=180)

def expect(r, status, need=()):
    if r.returncode != status or any(x.encode() not in r.stderr for x in need):
        raise ValueError((r.args, r.returncode, r.stderr))
    return r

def sha(b):
    return hashlib.sha256(b).hexdigest()

def census(r):
    expect(r, 0)
    assert not r.stderr
    rows, symbols = {}, {}
    for line in r.stdout.decode().splitlines():
        f = line.split("\t")
        if f[0] == "CENSUS" and f[1] != "generic":
            assert f[4] not in rows
            rows[f[4]] = (f[1], f[3])
        elif f[0] == "FOREIGN":
            assert f[1] not in symbols
            symbols[f[1]] = f[2].split(",")
            assert symbols[f[1]] == sorted(set(symbols[f[1]]))
    return rows, symbols

def fate(rows, symbols, name, want):
    key, = [k for k in rows if k.endswith(":" + name)]
    got = (*rows[key], ",".join(symbols.get(key, [])))
    assert got == want, (name, got, want)

def verify_reach(compiler, path, source_expected):
    serial = expect(run(compiler, path, "oc-census", "--blockers"), 0)
    actual, names = census(serial)
    for name, want in source_expected.items():
        fate(actual, names, name, want)
    for n in (1, 2, 3):
        results = [expect(run(compiler, path, "oc-census", "--shard", f"{i}/{n}"), 0).stdout.decode()
                   for i in range(n)]
        rows = {}
        for text in results:
            for line in text.splitlines():
                if line.startswith("SHARD\t"):
                    f = line.split("\t")
                    assert len(f) == 10 and int(f[1]) not in rows
                    rows[int(f[1])] = (shards.unfield(f[5]), f[2], f[7] == "0",
                                       {int(c) for c in f[8].split(",") if c},
                                       set(s for s in f[9].split(",") if s))
        assert set(rows) == set(range(len(rows)))
        # Independent least fixed point, not the compiler's DFS or shard merge.
        reaches = {k: {k} | r[3] for k, r in rows.items()}
        while True:
            expanded = {k: seen | set().union(*(reaches[j] for j in seen)) for k, seen in reaches.items()}
            if expanded == reaches:
                break
            reaches = expanded
        expected = {}
        closed = conditional = 0
        for k, (key, verdict, _, _, _) in rows.items():
            syms = sorted(set().union(*(rows[j][4] for j in reaches[k])))
            all_valid = all(rows[j][1] == "valid" and rows[j][2] for j in reaches[k])
            if syms:
                expected[key] = syms
            if verdict == "valid":
                detail = "foreign" if all_valid and syms else "" if all_valid else "open"
                assert actual[key] == (verdict, detail)
                closed += detail == ""
                conditional += detail == "foreign"
        assert expected == names
        summary = next(x for x in serial.stdout.decode().splitlines() if x.startswith("oc-census:"))
        assert f"({closed} with everything they reach valid)" in summary
        assert (f"; valid under foreign premises {conditional}" in summary) if conditional else ("; valid under foreign premises" not in summary)
        assert shards.merge(results).encode() == serial.stdout
    print("FOREIGN_CENSUS", path.name, "shards 1/2/3", flush=True)

def graph_case(compiler, path, name, source, verdict, symbols, diagnostic=None):
    path.write_text(source)
    c = run(compiler, path, "check")
    if verdict == "true":
        expect(c, 0)
    else:
        expect(c, 1, (diagnostic,))
    oc = expect(run(compiler, path, "oc"), 0)
    assert re.findall(rb"main_rows result after = (true|false)\.", oc.stdout) == [verdict.encode()]
    notes = re.findall(r"ownership: under premises about the foreign functions (.*)", oc.stderr.decode())
    assert notes == [", ".join(symbols)], (name, oc.stderr)
    return [name, sha(source.encode()), verdict, sha(oc.stdout), ",".join(symbols),
            PREMISES, "undischarged", "not_executed", "pending_kernel"], (name, verdict, oc.stdout)

def replay(graphs):
    # Exact compiler graph + checked Rocq verdict + extraction + fresh Lean replay.
    trial = [check.PRELUDE]
    expected = {}
    for name, want, graph in graphs:
        mod = "OgForeign_" + name
        Path(mod + ".v").write_bytes(graph)
        subprocess.run(["rocq", "compile", "-q", "-Q", check.FORMAL / "theories",
                        "Core0", "-Q", ".", "Pin", mod + ".v"], check=True, timeout=300)
        root = "run" + mod
        expected[root] = want
        trial.append(f"""From Pin Require {mod}.
Definition {root} (_ : unit) := GraphHandoff.validate11 {mod}.g {mod}.ifc {mod}.own {mod}.ph {mod}.evidence 0 {mod}.start {mod}.main_rows {mod}.result {mod}.after.
Example same_{mod} : {root} tt = {want}.
Proof. exact {mod}.verdict. Qed.
""")
    trial.append('Extraction "trial.json" both lost ' + " ".join(expected) + ".\n")
    Path("Trial.v").write_text("".join(trial))
    subprocess.run(["rocq", "compile", "-q", "-Q", check.FORMAL / "theories",
                    "Core0", "-Q", ".", "Pin", "Trial.v"], check=True, timeout=300)
    assert suite.render("trial.json") == set(expected) | {"both", "lost"}
    assert Path("Engine.lean").read_bytes() == (check.LEAN / "Pilot/Validator.lean").read_bytes()
    os.environ["LEAN_PATH"] = str(Path.cwd())
    subprocess.run(["lean", "-DwarningAsError=true", "-o", "Engine.olean", "Engine.lean"], check=True, timeout=300)
    batch.replay("ForeignCalls", expected)

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--evidence", type=Path)
    ap.add_argument("--observe-only", action="store_true")
    opt = ap.parse_args()
    compiler = Path(os.environ["ANDC"]).resolve(strict=True)
    evidence = opt.evidence.resolve() if opt.evidence else None
    text = FIXTURE.read_text()
    allowed = table(text, "a_call_of_scalars_and_pointers_is_admitted_under_premises", 2)
    refused = table(text, "other_foreign_calls_stay_refused", 3)
    rejected = table(text, "the_callers_operations_are_still_checked", 3)
    shard_cases = table(text, "foreign_lines_survive_sharding", 2)
    assert (len(allowed), len(refused), len(rejected), len(shard_cases)) == (20, 7, 3, 4)
    rows, graphs = [], []
    with tempfile.TemporaryDirectory() as tmp:
        work = Path(tmp)
        for name, source in allowed + [("previous_foreign", OLD)]:
            path = work / ("ofr_" + name + ".and")
            symbol, = re.findall(r'extern "C"\s*\{\s*(?:@safe\s*)?fn (\w+)', source)
            row, graph = graph_case(compiler, path, name, source, "true", [symbol])
            r, s = census(run(compiler, path, "oc-census"))
            fate(r, s, "main", ("valid", "foreign", symbol))
            o = expect(run(compiler, path, "og"), 3)
            assert not o.stdout
            rows.append(row)
            graphs.append(graph)
            print("FOREIGN_GRAPH", name, "true", symbol, flush=True)
        for name, why, source in refused:
            path = work / ("ofr_" + name + ".and")
            path.write_text(source)
            expect(run(compiler, path, "check"), 0)
            assert not expect(run(compiler, path, "oc"), 3, (why,)).stdout
            _, syms = census(run(compiler, path, "oc-census"))
            assert not syms
            rows.append([name, sha(source.encode()), "refused", "-", "-", "-", "-", "not_executed", "no_graph"])
        for name, diagnostic, source in rejected:
            path = work / ("ofr_" + name + ".and")
            sym, = re.findall(r'extern "C"\s*\{\s*(?:@safe\s*)?fn (\w+)', source)
            row, graph = graph_case(compiler, path, name, source, "false", [sym], diagnostic)
            rows.append(row)
            graphs.append(graph)
            print("FOREIGN_GRAPH", name, "false", sym, flush=True)
        lib = work / "lib.and"
        lib.write_text("fn main() {}\n")
        expect(run(compiler, lib, "oc", "--lib"), 2)
        pkg = work / "app"
        (pkg / "src").mkdir(parents=True)
        (pkg / "andlang.toml").write_text('[package]\nname = "app"\nversion = "0.1.0"\nedition = "2027"\n')
        (pkg / "src/main.and").write_text('import self.spare\nextern "C" { @safe fn c_same(x: i32) -> i32 }\nfn main() { println("{c_same(1)}") }\n')
        for prefix, want in [('extern "C" ', ("refused", "oc: a call of a function outside the graph", "")), ("", ("valid", "foreign", "c_same"))]:
            (pkg / "src/spare.and").write_text(prefix + "fn never_called() -> i32 { 42 }\n")
            a, b = census(run(compiler, pkg, "oc-census"))
            fate(a, b, "main", want)
        expectations = {
            "two": {"lib_shape": ("valid", "", ""), "wrap_one": ("valid", "foreign", "c_one"),
                    "wrap_two": ("valid", "foreign", "c_two"), "main": ("valid", "foreign", "c_one,c_two")},
            "pair": {"even": ("valid", "foreign", "c_one,c_two"), "odd": ("valid", "foreign", "c_one,c_two")},
            "instance": {"through": ("valid", "open", "c_one")},
            "rejected": {"main": ("valid", "open", "c_one")},
            "open": {"opened": ("valid", "open", "c_one")}
        }
        for name, want in expectations.items():
            source = call_source(text, name)
            path = work / (name + ".and")
            path.write_text(source)
            a, b = census(run(compiler, path, "oc-census"))
            if name == "rejected":
                k, = [k for k in a if k.endswith(":bad")]
                assert a[k][0] == "rejected" and b[k] == ["c_one"]
            verify_reach(compiler, path, want)
            if name in ("two", "pair", "rejected"):
                verdict = "false" if name == "rejected" else "true"
                syms = ["c_one"] if name == "rejected" else ["c_one", "c_two"]
                row, g = graph_case(compiler, path, "census_" + name, source,
                                    verdict, syms, "E0505" if verdict == "false" else None)
                rows.append(row)
                graphs.append(g)
            else:
                why = "a generic definition" if name == "instance" else "this kind of pattern"
                assert not expect(run(compiler, path, "oc"), 3, (why,)).stdout
                rows.append(["census_" + name, sha(source.encode()), "refused", "-", "c_one",
                             PREMISES, "undischarged", "not_executed", "no_graph"])
        for (name, source), upstream in zip(shard_cases, ("two", "pair", "rejected", "open")):
            assert source == call_source(text, upstream), name
    def ledger():
        if evidence:
            with evidence.open("w", newline="") as f:
                out = csv.writer(f, delimiter="\t", lineterminator="\n")
                out.writerow(("name", "source_sha256", "graph_verdict", "graph_sha256", "symbols",
                              "premises_per_symbol", "provider_status", "runtime", "graph_evidence"))
                out.writerows(rows)
    ledger()
    if not opt.observe_only and shutil.which("rocq") and shutil.which("lean"):
        for i in range(0, len(graphs), 2):
            group = graphs[i:i+2]
            with tempfile.TemporaryDirectory() as tmp:
                old = Path.cwd()
                try:
                    os.chdir(tmp)
                    replay(group)
                finally:
                    os.chdir(old)
            for row in rows:
                if row[0] in {g[0] for g in group}:
                    row[-1] = "caller_graph_replayed"
            ledger()
    pending = sum(r[-1] == "pending_kernel" for r in rows)
    print("FOREIGN_CASES", len(rows), "graphs", len(graphs), "kernel pending", pending, "providers undischarged", flush=True)
    return int(bool(pending))

if __name__ == "__main__":
    sys.exit(main())
