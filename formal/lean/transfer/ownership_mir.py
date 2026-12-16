"""Replay the ownership MIR shadow pilot cases, separate from ordinary og.

The case manifest mirrors the source strings and verdicts of the upstream
ownership_mir.rs tests at the synchronized upstream revision, retaining
the formerly unsupported foreach, defer and guard cases as positive
regressions.
Hash the test source so fixture changes cannot silently leave this replay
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
    require(not set(selected) - data["cases"].keys(), "ownership MIR", "unknown case selection")
    trial = [check.PRELUDE, "From Core0 Require OgRejected.\n"]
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
Definition {name} (_ : unit) := GraphApply.validate10 {mod}.g {mod}.ifc {mod}.own {mod}.ph {mod}.evidence 0 {mod}.start {mod}.main_rows {mod}.result {mod}.after.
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
            locations[name] = (case, fn, pc)
            trial.append(f"""Example location_{case} : OgRejected.only_at {args} {pc} = true.
Proof. vm_compute. reflexivity. Qed.
Example wrong_{case} : OgRejected.only_at {args} {pc+1} = false.
Proof. vm_compute. reflexivity. Qed.
""")
    trial.append('Extraction "trial.json" both lost ' + " ".join(expected) + ".\n")
    Path("Trial.v").write_text("".join(trial))
    compile_rocq("Trial.v")
    print(f"Rocq checked {len(expected)} MIR graphs, {len(locations)} rejection locations; "
          f"{refused} unsupported exports (no graph)", flush=True)
    return expected, locations


def replay(compiler, jobs, selected):
    expected, locations = generate(compiler, selected)
    if not expected:
        return
    require(suite.render("trial.json", locations) == set(expected) | {"both", "lost"},
            "ownership MIR", "unexpected extraction")
    require(Path("Engine.lean").read_bytes() == (check.LEAN / "Pilot/Validator.lean").read_bytes(),
            "ownership MIR", "validator differs from the previously checked validator")
    os.environ["LEAN_PATH"] = str(Path.cwd())
    subprocess.run(["lean", "-DwarningAsError=true", "-o", "Engine.olean", "Engine.lean"],
                   check=True, timeout=300)
    with concurrent.futures.ThreadPoolExecutor(max_workers=jobs) as pool:
        actual = dict(zip(expected, pool.map(partial(check.run, replay=True), expected, expected.values())))
    require(actual == expected, "ownership MIR", "Lean verdict disagreement")
    print(f"Lean executed and kernel-replayed {len(expected)} MIR verdicts "
          f"({list(actual.values()).count('true')} accepted, {len(locations)} refused), "
          f"including {len(locations)} rejection locations and adjacent-point controls", flush=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--jobs", type=int, default=4)
    parser.add_argument("--case", action="append", default=[], help="replay only these named cases")
    args = parser.parse_args()
    sys.setrecursionlimit(20000)
    compiler = Path(os.environ["ANDC"]).resolve(strict=True)
    with tempfile.TemporaryDirectory() as work:
        os.chdir(work)
        replay(compiler, args.jobs, args.case)
