"""Replay the additional upstream Gate 3 full-program pins.

Use the upstream pin scanner's own parsing rules; do not infer verdicts
from the compiler's output. Each exported graph also gets a Rocq theorem
and an independent Lean kernel replay. Refusals have no graph and no
proof credit. Template-built rows and census-only tests remain separate.
"""
import argparse
import concurrent.futures
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile

import batch
import check
import suite

ROOT = check.FORMAL.parent
sys.path.insert(0, str(ROOT / "tools"))
import oc_pinscan as pins

# Gate 3 S1–S4: require actual compiler-emitted symbolic parameter grant jobs,
# not merely a verdict from a graph that omits the named access.
GRANT_CONTROLS = json.loads(Path(__file__).with_name("grant_pin_cases.json").read_text())
# Gate 3 b61–S5k: lowered copy/return branches, one-origin tuple bindings,
# parameter-free instances, guarded text reads, returned slice loans, static
# text arrays and sibling holds for partial stores,
# with refusal boundaries.
LOWERING_CONTROLS = json.loads(Path(__file__).with_name("lowering_pin_cases.json").read_text())
if GRANT_CONTROLS.keys() & LOWERING_CONTROLS.keys():
    raise ValueError("duplicate focused pin controls")
PIN_CONTROLS = {**GRANT_CONTROLS, **LOWERING_CONTROLS}
# Keep previously explicit positive runtime controls; the upstream Pin
# enum now supplies the normative graph expectation for every row.
LEGAL_RUNTIME = {
    "calls_b70_f_sibling_moved_then_store": "7\n",
    "calls_b70_f_nested_put_back_one_field": "3\n",
    "calls_b70_f_compound_after_put_back": "7\n",
    "text_b69_r_mixed_literal_and_view": "true\n",
    "text_b69_r_static_array_to_graph_callee": "2\n",
}


def collect():
    # Use the upstream parser and preserve historical top-level-then-batch
    # ordering for source-identified replay evidence.
    programs = list(pins.programs())
    tests = ROOT / "stage0/tests"
    order = [f.name for f in sorted(tests.glob("ownership_*.rs"))]
    order += [f.name for f in sorted((tests / "ownership_batches").glob("*.rs"))]
    for test, name, src, pin, func in sorted(programs, key=lambda row: order.index(row[0])):
        if "fn main" in src:
            yield Path(test).stem + "_" + name, src, pin, func


def verify(compiler, row):
    name, src, pin, func = row
    if not re.fullmatch(r"[a-z][a-z0-9_]*", name):
        raise ValueError(name)
    path = Path("OgPin_" + name + ".and").resolve()
    path.write_text(src)

    def run(command):
        return subprocess.run([compiler, command, "--error-format=short", path],
                              cwd=ROOT, capture_output=True, text=True, timeout=120)

    admission = run("check")
    checked = admission.returncode == 0
    if not checked and (admission.returncode != 1 or "error[" not in admission.stderr):
        raise ValueError(f"{name}: no source verdict: {admission.stderr}")
    out = run("oc")
    verdicts = re.findall(r"main_rows result after = (true|false)\.", out.stdout)
    if out.returncode == 0 and len(verdicts) == 1:
        observed = verdicts[0]
    elif out.returncode == 3 and not out.stdout and out.stderr.startswith("not yet ported: "):
        observed = "refused"
    else:
        raise ValueError(f"{name}: no graph verdict: {out.stderr}")
    fate = pins.census_fate(compiler, path, func) if func else None
    result = pins.classify(pin, checked, observed, fate)
    if result == "mismatch" or (observed == "true" and not checked):
        raise ValueError(f"{name}: {pin}: check={checked} graph={observed} census={fate}")
    # A rejected source with no graph cannot receive any kernel proof credit.
    pending = result == "pending" or observed == "refused"
    control = PIN_CONTROLS.get(name, {})
    if "source_error" in control:
        if checked or control["source_error"] not in admission.stderr:
            raise ValueError(name + ": wrong source rejection reason")
    expected = "true" if pin.startswith("Legal") else "false"
    output = control.get("interpreter_stdout", LEGAL_RUNTIME.get(name))
    if output is not None:
        if expected != "true" or not checked:
            raise ValueError(name + ": interpreter control must be legal")
        actual = run("interp")
        if actual.returncode != 0:
            raise ValueError(f"{name}: interpreter failed {actual.stdout!r} {actual.stderr!r}")
        if actual.stdout != output:
            # Some newly specified legal cases have a known runtime semantics
            # gap as well as a pending graph. Keep the correct expected output,
            # not the observed defect; a later fix passes immediately.
            if not (control.get("interpreter_pending") and pin.startswith("LegalPending")):
                raise ValueError(f"{name}: interpreter disagreement {actual.stdout!r} {actual.stderr!r}")
            pending = True
            print(f"{name}: interpreter expectation pending: expected {output!r}, "
                  f"observed {actual.stdout!r}", flush=True)
    if pending:
        print(f"{name}: {pin}, expected {expected}, observed {observed}, "
              f"check={checked}, census={fate}: {out.stderr.strip()}", flush=True)
    if observed == "refused":
        # A historical refusal diagnostic is an observation, not an obligation
        # to keep refusing. A later correct graph must be accepted.
        return name, None, True
    if observed == expected:
        for marker in control.get("graph_contains", []):
            if marker not in out.stdout:
                raise ValueError(f"{name}: missing compiler-emitted graph marker {marker}")
        for marker, count in control.get("graph_occurrences", {}).items():
            if out.stdout.count(marker) != count:
                raise ValueError(f"{name}: expected {count} occurrences of {marker}")
        if "rejection_diagnostic" in control:
            if observed != "false" or out.stderr.strip() != control["rejection_diagnostic"]:
                raise ValueError(f"{name}: unexpected rejection diagnostic {out.stderr!r}")
        if "census_rows" in control and "refusal_diagnostic" not in control:
            census = run("oc-census")
            actual_rows = []
            for line in census.stdout.splitlines():
                if line.startswith("CENSUS\t"):
                    _, status, _, detail, owner, kind = line.split("\t")
                    actual_rows.append([status, detail, owner.rsplit(":", 1)[-1], kind])
            if census.returncode != 0 or sorted(actual_rows) != sorted(control["census_rows"]):
                raise ValueError(f"{name}: census closure/instance disagreement {actual_rows!r}")
    graph = path.with_suffix(".v")
    graph.write_text(out.stdout)
    subprocess.run(["rocq", "compile", "-q", "-Q", check.FORMAL / "theories", "Core0",
                    "-Q", ".", "Pin", graph], check=True, timeout=300)
    return path.stem, observed, pending


def replay(compiler, rows, jobs):
    with concurrent.futures.ThreadPoolExecutor(max_workers=jobs) as ex:
        outputs = list(ex.map(lambda row: verify(compiler, row), rows))
    expected = {}
    trial = [check.PRELUDE]
    unresolved = {mod.removeprefix("OgPin_") for mod, _, pending in outputs if pending}
    for mod, want, _ in outputs:
        if want is None:
            continue
        name = "run" + mod
        expected[name] = want
        trial.append(f"""From Pin Require {mod}.
Definition {name} (_ : unit) := GraphHandoff.validate11 {mod}.g {mod}.ifc {mod}.own {mod}.ph {mod}.evidence 0 {mod}.start {mod}.main_rows {mod}.result {mod}.after.
Example same_{mod} : {name} tt = {want}.
Proof. exact {mod}.verdict. Qed.
""")
    print(f"Pins: {len(rows)}, graphs: {len(expected)}, unsupported: {len(rows)-len(expected)}", flush=True)
    if not expected:
        return unresolved
    trial.append('Extraction "trial.json" both lost ' + " ".join(expected) + ".\n")
    Path("Trial.v").write_text("".join(trial))
    subprocess.run(["rocq", "compile", "-q", "-Q", check.FORMAL / "theories", "Core0",
                    "-Q", ".", "Pin", "Trial.v"], check=True, timeout=300)
    if suite.render("trial.json") != set(expected) | {"both", "lost"}:
        raise ValueError("pin extraction graph set changed")
    if Path("Engine.lean").read_bytes() != (check.LEAN / "Pilot/Validator.lean").read_bytes():
        raise ValueError("pin validator differs from the reviewed extraction")
    os.environ["LEAN_PATH"] = str(Path.cwd())
    subprocess.run(["lean", "-DwarningAsError=true", "-o", "Engine.olean", "Engine.lean"],
                   check=True, timeout=300)
    batch.replay("Pins", expected)
    for mod, want, _ in outputs:
        if want is not None:
            name = mod.removeprefix("OgPin_")
            digest = hashlib.sha256(next(src.encode() for row, src, *_ in rows if row == name)).hexdigest()
            print(f"PIN_GRAPH_REPLAYED {name} {want} {digest}", flush=True)
    print(f"Kernel-replayed {len(expected)} pin verdicts", flush=True)
    return unresolved


if __name__ == "__main__":
    args = argparse.ArgumentParser()
    args.add_argument("--prefix", default="", help="select source stem/name prefix")
    args.add_argument("--case", action="append", default=[], help="select exact pin name (repeatable)")
    args.add_argument("--batch-size", type=int, default=8)
    args.add_argument("--jobs", type=int, default=4)
    args.add_argument("--start", type=int, default=0)
    args.add_argument("--limit", type=int)
    opt = args.parse_args()
    sys.setrecursionlimit(20000)
    compiler = Path(os.environ["ANDC"]).resolve(strict=True)
    all_rows = list(collect())
    if not (PIN_CONTROLS.keys() | LEGAL_RUNTIME.keys()) <= {row[0] for row in all_rows}:
        raise ValueError("focused pin missing from upstream table")
    rows = [row for row in all_rows if row[0].startswith(opt.prefix)]
    if opt.case:
        if opt.start or opt.limit is not None or opt.prefix:
            raise ValueError("combine neither prefix nor range with exact names")
        if len(set(opt.case)) != len(opt.case) or set(opt.case) - {row[0] for row in rows}:
            raise ValueError("unknown or duplicated exact pin name")
        rows = [row for row in rows if row[0] in opt.case]
    if opt.start < 0 or (opt.limit is not None and opt.limit < 1):
        raise ValueError("bad selection range")
    rows = rows[opt.start:None if opt.limit is None else opt.start+opt.limit]
    if not rows or opt.batch_size < 1 or len({r[0] for r in rows}) != len(rows):
        raise ValueError("empty or duplicated pin selection")
    print(f"Selected {len(rows)} full-source pins", flush=True)
    completed = []
    pending = []
    pending_graph = []

    def report(label, group):
        # A source digest makes retry evidence unambiguous when upstream
        # inserts/reorders pins. Status-3 rows still have no graph/proof.
        for name, src, pin, _ in group:
            want = "true" if pin.startswith("Legal") else "false"
            digest = hashlib.sha256(src.encode()).hexdigest()
            print(f"{label} {name} {want} {digest}", flush=True)

    def bounded(group):
        try:
            with tempfile.TemporaryDirectory() as work:
                os.chdir(work)
                unresolved = replay(compiler, group, opt.jobs)
        except (subprocess.CalledProcessError, subprocess.TimeoutExpired) as e:
            if isinstance(e, subprocess.CalledProcessError) and e.returncode != -9:
                raise
            if len(group) == 1:
                # Do not turn a resource exhaustion into a passing test.
                # Keep checking other independent pins, then exit nonzero.
                pending.extend(group)
                report("PIN_PENDING_RESOURCE", group)
                return
            print("Resource limit: retrying the same pins in smaller batches", flush=True)
            half = len(group) // 2
            bounded(group[:half])
            bounded(group[half:])
        else:
            passed = [row for row in group if row[0] not in unresolved]
            unresolved_rows = [row for row in group if row[0] in unresolved]
            completed.extend(passed)
            pending_graph.extend(unresolved_rows)
            report("PIN_VERIFIED", passed)
            report("PIN_PENDING_GRAPH", unresolved_rows)

    for i in range(0, len(rows), opt.batch_size):
        bounded(rows[i:i+opt.batch_size])
    print(f"Completed {len(completed)}/{len(rows)} pins; {len(pending)} resource-limited; {len(pending_graph)} graph expectations pending",
          flush=True)
    if pending or pending_graph:
        sys.exit(1)
