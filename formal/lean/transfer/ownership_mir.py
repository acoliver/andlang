"""Replay the ownership MIR shadow pilot cases, separate from ordinary og.

The case manifest mirrors the source strings and verdicts of the upstream
ownership_mir.rs tests at the synchronized upstream revision, retaining
the formerly unsupported foreach, defer and guard cases as positive
regressions. It also includes affected template-built ownership_elements.rs
cases from Gate 3 S3/S4.
Hash each test source so fixture changes cannot silently leave this replay
behind. The rejection PCs and operations
are pinned separately from compiler diagnostics. Status 3 has no graph
and receives no proof credit.
"""
import argparse
import concurrent.futures
from functools import partial
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile

import check
import suite
import batch
import row_proof

ROOT = check.FORMAL.parent
MANIFEST = Path(__file__).with_name("ownership_mir_cases.json")


def compiler_run(compiler, command, source):
    return subprocess.run(
        [compiler, command, "--error-format=short", source],
        cwd=ROOT, capture_output=True, timeout=120,
    )


def require(condition, name, detail):
    if not condition:
        raise ValueError(f"{name}: {detail}")


def compile_rocq(path):
    subprocess.run([
        "rocq", "compile", "-q", "-Q", check.FORMAL / "theories", "Core0",
        "-Q", ".", "OwnershipMir", path,
    ], check=True, timeout=300)


def generate(compiler, selected):
    data = json.loads(MANIFEST.read_text())
    fixture = ROOT / "stage0/tests/ownership_mir.rs"
    require(hashlib.sha256(fixture.read_bytes()).hexdigest() == data["fixture_sha256"],
            "ownership MIR", "upstream fixture changed; review and update the case manifest")
    # S3/S4 also replay the affected template-built ownership_elements
    # sources. Reject stale copied templates if an upstream fixture changes.
    for path, digest in data.get("additional_fixtures", {}).items():
        require(hashlib.sha256((ROOT / path).read_bytes()).hexdigest() == digest,
                "ownership MIR", f"{path} changed; review affected template cases")
    require(not set(selected) - data["cases"].keys(), "ownership MIR", "unknown case selection")
    trial = [check.PRELUDE, """From Core0 Require OgRejected.
Open Scope bool_scope.
Definition only_at11 g own ph (evidence : list (list GraphIndex.row8)) fn pc :=
  match nth_error (CallGraph.functions g) fn, nth_error evidence fn with
  | Some (d,_), Some rows =>
      let ok := GraphHandoff.node11_ok (GraphCallback.inst g own ph) d rows (GraphForward.give3_fn d) in
      forallb (fun r => OgRejected.at_pc pc r || ok r) rows &&
        existsb (fun r => OgRejected.at_pc pc r && negb (ok r)) rows
  | _, _ => false
  end.
Definition only_at2_11 g own ph (evidence : list (list GraphIndex.row8)) fn pc1 pc2 :=
  match nth_error (CallGraph.functions g) fn, nth_error evidence fn with
  | Some (d,_), Some rows =>
      let ok := GraphHandoff.node11_ok (GraphCallback.inst g own ph) d rows (GraphForward.give3_fn d) in
      forallb (fun r => OgRejected.at_pc pc1 r || OgRejected.at_pc pc2 r || ok r) rows &&
        existsb (fun r => OgRejected.at_pc pc1 r && negb (ok r)) rows &&
        existsb (fun r => OgRejected.at_pc pc2 r && negb (ok r)) rows
  | _,_ => false
  end.
"""]
    expected = {}
    locations = {}
    refused = 0
    for case, entry in data["cases"].items():
        if selected and case not in selected:
            continue
        require(re.fullmatch(r"[a-z][a-z0-9_]*", case), case, "invalid case name")
        mod = "OgOc_" + case
        name = "run" + mod
        source = Path(mod + ".and").resolve()
        source.write_text(entry["source"] if "source" in entry else (ROOT / entry["path"]).read_text())
        out = compiler_run(compiler, "oc", source)
        err, graph = out.stderr.decode(), out.stdout.decode()
        if "check" in entry:
            admission = compiler_run(compiler, "check", source)
            require((admission.returncode == 0) == entry["check"], case, admission.stderr)
            if "source_diagnostics" in entry:
                observed = re.findall(r":(\d+):(\d+): error\[(E\d+)\]", admission.stderr.decode())
                require([list(x) for x in observed] == entry["source_diagnostics"], case, admission.stderr)
        if "interpreter_stdout" in entry:
            require(entry["want"] == "true", case, "interpreter control must be accepting")
            run = compiler_run(compiler, "interp", source)
            require(run.returncode == 0 and run.stdout.decode() == entry["interpreter_stdout"],
                    case, f"interpreter: {run.stdout!r} {run.stderr!r}")
        want = entry["want"]
        if want == "3":
            require(out.returncode == 3 and not graph and err.strip() == entry["diagnostic"]
                    and "not yet ported: oc: " in err, case, err)
            refused += 1
            continue
        require(want in ("true", "false") and out.returncode == 0
                and f"main_rows result after = {want}." in graph, case, err)
        if "graph_contains" in entry:
            require(entry["graph_contains"] in graph, case, "expected restored grant")
        path = source.with_suffix(".v")
        path.write_bytes(out.stdout)
        compile_rocq(path)
        expected[name] = want
        trial.append(f"""From OwnershipMir Require {mod}.
Definition {name} (_ : unit) := GraphHandoff.validate11 {mod}.g {mod}.ifc {mod}.own {mod}.ph {mod}.evidence 0 {mod}.start {mod}.main_rows {mod}.result {mod}.after.
Example same_{case} : {name} tt = {want}.
Proof. exact {mod}.verdict. Qed.
""")
        if want == "false":
            fn, pc = entry["location"]
            require(f"rejected at PC {pc} (function {fn})" in err, case, err)
            node = graph.split("List.nth_error [")[1].splitlines()[pc + 1].strip()
            require(node == entry["operation"], case, node)
            if "node_contains" in entry:
                require(entry["node_contains"] in node, case, node)
            args = f"{mod}.g {mod}.own {mod}.ph {mod}.evidence {fn}"
            if "second_pc" in entry:
                other = entry["second_pc"]
                if "second_operation" in entry:
                    other_node = graph.split("List.nth_error [")[1].splitlines()[other + 1].strip()
                    require(other_node == entry["second_operation"], case, other_node)
                locations[name] = (case, fn, pc, other)
                trial.append(f"""Example location_{case} : only_at2_11 {args} {pc} {other} = true.
Proof. vm_compute. reflexivity. Qed.
Example wrong_{case} : only_at2_11 {args} {pc+1} {other} = false.
Proof. vm_compute. reflexivity. Qed.
Example wrong2_{case} : only_at2_11 {args} {pc} {other+1} = false.
Proof. vm_compute. reflexivity. Qed.
Example single1_{case} : only_at11 {args} {pc} = false.
Proof. vm_compute. reflexivity. Qed.
Example single2_{case} : only_at11 {args} {other} = false.
Proof. vm_compute. reflexivity. Qed.
""")
            else:
                locations[name] = (case, fn, pc)
                trial.append(f"""Example location_{case} : only_at11 {args} {pc} = true.
Proof. vm_compute. reflexivity. Qed.
Example wrong_{case} : only_at11 {args} {pc+1} = false.
Proof. vm_compute. reflexivity. Qed.
""")
    trial.append('Extraction "trial.json" both lost ' + " ".join(expected) + ".\n")
    Path("Trial.v").write_text("".join(trial))
    compile_rocq("Trial.v")
    print(f"Rocq checked {len(expected)} MIR graphs, {sum(len(loc)-2 for loc in locations.values())} rejection locations; "
          f"{refused} unsupported exports (no graph)", flush=True)
    return expected, locations


def replay(compiler, jobs, selected, batch_size=0):
    expected, locations = generate(compiler, selected)
    if not expected:
        return
    require(suite.render("trial.json", locations, current_locations=True) == set(expected) | {"both", "lost"},
            "ownership MIR", "unexpected extraction")
    require(Path("Engine.lean").read_bytes() == (check.LEAN / "Pilot/Validator.lean").read_bytes(),
            "ownership MIR", "validator differs from the previously checked validator")
    os.environ["LEAN_PATH"] = str(Path.cwd())
    subprocess.run(["lean", "-DwarningAsError=true", "-o", "Engine.olean", "Engine.lean"],
                   check=True, timeout=300)
    # These graphs exceed Lean's memory limit when reduced in one proof.
    cases = json.loads(MANIFEST.read_text())["cases"]
    split = [name for name in expected if cases[name.removeprefix("runOgOc_")].get("split_rows")]
    for name in split:
        require(expected[name] == "true", name, "only an accepted graph can be split by row")
        row_proof.replay(name)
    whole = {name: want for name, want in expected.items() if name not in split}
    if batch_size:
        groups = [dict(list(whole.items())[i:i+batch_size]) for i in range(0, len(whole), batch_size)]
        for i, group in enumerate(groups):
            batch.replay("MirBatch" + str(i), group, locations)
        actual = expected
    else:
        with concurrent.futures.ThreadPoolExecutor(max_workers=jobs) as pool:
            actual = dict(zip(whole, pool.map(partial(check.run, replay=True), whole, whole.values())))
        actual.update((name, "true") for name in split)
    require(actual == expected, "ownership MIR", "Lean verdict disagreement")
    print(f"Lean executed and kernel-replayed {len(expected)} MIR verdicts "
          f"({list(actual.values()).count('true')} accepted, {len(locations)} refused), "
          f"including {sum(len(loc)-2 for loc in locations.values())} rejection locations and adjacent-point controls", flush=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--jobs", type=int, default=4)
    parser.add_argument("--case", action="append", default=[], help="replay only these named cases")
    parser.add_argument("--batch-size", type=int, default=0, help="kernel replay multiple graph modules together")
    args = parser.parse_args()
    if args.batch_size < 0:
        parser.error("batch size must be nonnegative")
    sys.setrecursionlimit(20000)
    compiler = Path(os.environ["ANDC"]).resolve(strict=True)
    # Bound each Rocq extraction too: one enormous JSON includes every
    # constructor of every graph and can dominate the replay's memory.
    selected = args.case or list(json.loads(MANIFEST.read_text())["cases"])
    if len(selected) != len(set(selected)):
        parser.error("duplicate case selection")
    group_size = 3 * args.batch_size if args.batch_size else len(selected)
    groups = [selected[i:i+group_size] for i in range(0, len(selected), group_size)]
    for group in groups:
        with tempfile.TemporaryDirectory() as work:
            os.chdir(work)
            replay(compiler, args.jobs, group, args.batch_size)
