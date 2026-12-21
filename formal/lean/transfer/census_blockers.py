"""Focused transfer checks for upstream full-set census blocker reporting.

These are compiler/reporting checks, not a new ownership theorem or a
claim that the call metadata describes all possible native calls.
"""
import argparse
import csv
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tools"))
import oc_census_sharded as shards

# Five distinct potential blockers, including four behind a refused body.
# The repeated leaf_a edge must not duplicate a reported blocker.
LEGAL = """fn leaf_a(n: i64) -> i64 { match n { k @ 1..=3 => k, _ => 0, } }
fn leaf_b(n: i64) -> i64 { match n { k @ 1..=3 => k, _ => 0, } }
fn leaf_c(n: i64) -> i64 { match n { k @ 1..=3 => k, _ => 0, } }
fn leaf_d(n: i64) -> i64 { match n { k @ 1..=3 => k, _ => 0, } }
fn outer(n: i64) -> i64 {
    match n { k @ 1..=3 => leaf_a(k) + leaf_b(k) + leaf_c(k) + leaf_d(k), _ => 0, }
}
fn wrap(n: i64) -> i64 { outer(n) + leaf_a(n) }
fn main() { println("{wrap(2)}") }
"""
EDGES = {
    **{f"leaf_{c}": set() for c in "abcd"},
    "outer": {f"leaf_{c}" for c in "abcd"},
    "wrap": {"outer", "leaf_a"},
    "main": {"wrap"},
}


def run(compiler, path, *args):
    r = subprocess.run([compiler, *args, "--error-format=short", str(path)],
                       cwd=ROOT, capture_output=True, timeout=150)
    return r.returncode, r.stdout, r.stderr


def successful(result):
    code, out, err = result
    if code or err:
        raise ValueError(f"command failed/warned: {code} {err.decode()}")
    return out.decode()


def read_rows(texts):
    rows = {}
    for text in texts:
        for line in text.splitlines():
            if line.startswith("SHARD\t"):
                f = line.split("\t")
                k = int(f[1])
                if k in rows:
                    raise ValueError(f"duplicate shard row {k}")
                rows[k] = (shards.unfield(f[5]), f[2] == "valid" and f[7] == "0",
                           {int(c) for c in f[8].split(",") if c})
    if set(rows) != set(range(len(rows))) or not rows:
        raise ValueError("missing shard rows")
    return rows


def expected_blockers(rows):
    # Independent least fixed point of the finite reachability relation.
    # Unlike the compiler and the shard merge, this is not a DFS traversal.
    reaches = {k: {k} | calls for k, (_, _, calls) in rows.items()}
    while True:
        expanded = {k: seen | set().union(*(reaches[j] for j in seen))
                    for k, seen in reaches.items()}
        if expanded == reaches:
            break
        reaches = expanded
    lines = []
    for k, (key, _, _) in rows.items():
        waits = [rows[j][0] for j in sorted(reaches[k]) if not rows[j][1]]
        if waits:
            lines.append((k, f"BLOCKED\t{key}\t{','.join(waits)}"))
    return [line for _, line in sorted(lines)]


def check_source_edges(rows):
    by_name = {key.rsplit(":", 1)[-1]: k for k, (key, _, _) in rows.items()}
    if set(EDGES) - by_name.keys():
        raise ValueError("missing legal control function")
    relevant = {by_name[name] for name in EDGES}
    for name, expected in EDGES.items():
        actual = rows[by_name[name]][2] & relevant
        if actual != {by_name[c] for c in expected}:
            raise ValueError(f"{name}: source-call metadata disagrees with control")
    return by_name


def check_case(compiler, before, path, legal):
    plain = successful(run(compiler, path, "oc-census"))
    serial = successful(run(compiler, path, "oc-census", "--blockers"))
    actual = [l for l in serial.splitlines() if l.startswith("BLOCKED\t")]
    stripped = [l for l in serial.splitlines() if not l.startswith("BLOCKED\t")]
    if stripped != plain.splitlines():
        raise ValueError("blocker reporting changed the ordinary census")
    if any(l.endswith("\t*") for l in actual):
        raise ValueError("full blocker sets must not be elided")
    last_rows = None
    for n in (1, 3, 4):
        texts = [successful(run(compiler, path, "oc-census", "--shard", f"{i}/{n}"))
                 for i in range(n)]
        rows = read_rows(texts)
        if actual != expected_blockers(rows) or shards.merge(texts) != serial:
            raise ValueError(f"{n} shards disagree with serial or reachability oracle")
        if last_rows is not None and rows != last_rows:
            raise ValueError(f"{n} shards changed the call metadata")
        last_rows = rows
    if legal:
        names = check_source_edges(last_rows)
        # Assert the caller-side result independently of the report.
        checked = run(compiler, path, "check")
        if checked[0] or run(compiler, path, "interp") != (0, b"10\n", b""):
            raise ValueError("legal control failed actual source check or interpreter")
        # Coverage is separate from verdict agreement: the control may cease
        # exercising refused traversal if a future compiler ports ranges.
        outer = names["outer"]
        unsettled_leaves = sum(not last_rows[names[f"leaf_{c}"]][1] for c in "abcd")
        print(f"LEGAL_CONTROL outer_settled={last_rows[outer][1]} "
              f"unsettled_leaves={unsettled_leaves}", flush=True)
    else:
        # Mirror the normative blocker relationships of the upstream fixture.
        # This fixture includes a rejected function: never interpret it.
        names = {key.rsplit(":", 1)[-1]: k for k, (key, _, _) in last_rows.items()}
        blocked = {l.split("\t")[1].rsplit(":", 1)[-1]:
                   {key.rsplit(":", 1)[-1] for key in l.split("\t")[2].split(",")}
                   for l in actual}
        if (not any(l.startswith("CENSUS\trejected\t") and ":nested\t" in l
                    for l in plain.splitlines())
                or blocked.get("nested") != {"nested"}
                or {"rename", "name_len", "clean"} & blocked.keys()):
            raise ValueError("upstream fixture's rejected/closed expectations changed")
        if not last_rows[names["ranged"]][1] and blocked.get("calls_refused") != {"ranged"}:
            raise ValueError("ranged blocker missing")
        if not last_rows[names["opt"]][1] and "opt" not in blocked.get("uses_opt", set()):
            raise ValueError("blocker beyond a refused caller missing")
    if before:
        for mode in ("check", "ir", "oc", "oc-census"):
            if run(before, path, mode) != run(compiler, path, mode):
                raise ValueError(f"{mode} changed on {path.name}")
        if legal and run(before, path, "interp") != (0, b"10\n", b""):
            raise ValueError("baseline interpreter disagrees")
    print(f"BLOCKER_CASE {path.name}: {len(last_rows)} rows, "
          f"{len(actual)} blocker sets; shards 1/3/4 matched", flush=True)


def carried_graph_control(compiler, before, work):
    # The angle replay ledger already contains a kernel-checked graph
    # for this exact v0.2 input. Check bytes, not new proof credit.
    import angle_generics as angle
    name = "angle_nested_types"
    source, expected, _ = angle.DIRECT[name]
    path = work / ("OgAngle_" + name + ".and")
    path.write_text(source)
    preview = subprocess.run([compiler, "fmt", "--to-angle", path], cwd=ROOT,
                             capture_output=True, timeout=150)
    converted = successful((preview.returncode, preview.stdout, preview.stderr)).encode()
    path.write_bytes(converted)
    with (Path(__file__).parent / "angle_evidence.tsv").open() as f:
        evidence = next(row for row in csv.DictReader(f, delimiter="\t")
                        if row["name"] == name)
    if (evidence["evidence"] != "replayed" or
            hashlib.sha256(converted).hexdigest() != evidence["converted_sha256"]):
        raise ValueError("historical graph regression source changed")
    flags = ("--language-version=v0.2",)
    graph = run(compiler, path, "oc", *flags)
    if (graph[0] or graph[2] or
            hashlib.sha256(graph[1]).hexdigest() != evidence["graph_sha256"]):
        raise ValueError("previous kernel-checked graph bytes changed")
    for tool in [compiler] + ([before] if before else []):
        if (run(tool, path, "oc", *flags) != graph or
                run(tool, path, "interp", *flags) != (0, expected.encode(), b"")):
            raise ValueError("carried graph/actual interpreter changed")
    print("CARRIED_GRAPH exact prior kernel-replayed digest; runtime matched", flush=True)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--before", type=Path, help="optional compiler from the pre-delta checkout")
    args = parser.parse_args()
    compiler = Path(os.environ["ANDC"]).resolve(strict=True)
    before = args.before.resolve(strict=True) if args.before else None
    fixture = (ROOT / "stage0/tests/ownership_census.rs").read_text()
    source = json.loads(re.search(r'const SOURCE: &str = ("(?:[^"\\]|\\.)*");',
                                 fixture).group(1))
    with tempfile.TemporaryDirectory() as tmp:
        for name, body, legal in (("upstream_census", source, False),
                                  ("legal_full_sets", LEGAL, True)):
            path = Path(tmp) / (name + ".and")
            path.write_text(body)
            check_case(compiler, before, path, legal)
        carried_graph_control(compiler, before, Path(tmp))


if __name__ == "__main__":
    main()
