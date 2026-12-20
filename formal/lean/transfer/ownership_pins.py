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
# Gate 3 b61–b70: lowered copy/return branches, one-origin tuple bindings,
# parameter-free instances, guarded text reads, returned slice loans, static
# text arrays and sibling holds for partial stores,
# with refusal boundaries.
LOWERING_CONTROLS = json.loads(Path(__file__).with_name("lowering_pin_cases.json").read_text())
if GRANT_CONTROLS.keys() & LOWERING_CONTROLS.keys():
    raise ValueError("duplicate focused pin controls")
PIN_CONTROLS = {**GRANT_CONTROLS, **LOWERING_CONTROLS}
# New legal cases affected by b69/b70 whose current upstream pin tuples
# describe a limitation rather than the specified result. They are positive
# expectations, not regression requirements for the refusal/rejection.
# Scope is the new delta (CONTRIBUTING.md, #248); old rows are migration backlog.
LEGAL_PENDING = {
    "calls_b70_f_sibling_moved_then_store": "7\n",
    "calls_b70_f_nested_put_back_one_field": "3\n",
    "calls_b70_f_compound_after_put_back": "7\n",
    "text_b69_r_mixed_literal_and_view": "true\n",
    "text_b69_r_static_array_to_graph_callee": "2\n",
}
NEGATIVE_PENDING = {"text_b69_r_view_of_mixed_array_kept"}


def collect():
    tests = ROOT / "stage0/tests"
    for f in sorted(tests.glob("ownership_*.rs")) + sorted((tests / "ownership_batches").glob("*.rs")):
        regex = pins.SIX if f.parent.name == "ownership_batches" else pins.FOUR
        for m in regex.finditer(f.read_text()):
            if regex is pins.SIX:
                name, src, want, fate, checked, func = m.groups()
            else:
                name, src, want, checked = m.groups()
                fate = func = None
            src = pins.unescape(src)
            if "fn main" not in src:
                continue
            yield (f.stem + "_" + name, src, want, checked == "true", fate, func)


def verify(compiler, row):
    name, src, want, checked, fate, func = row
    if not re.fullmatch(r"[a-z][a-z0-9_]*", name):
        raise ValueError(name)
    path = Path("OgPin_" + name + ".and").resolve()
    path.write_text(src)
    def run(command):
        return subprocess.run([compiler, command, "--error-format=short", path],
                              cwd=ROOT, capture_output=True, text=True, timeout=120)
    admission = run("check")
    out = run("oc")
    if (admission.returncode == 0) != checked:
        raise ValueError(name + ": source check disagreement")
    control = PIN_CONTROLS.get(name, {})
    if "source_error" in control:
        if admission.returncode == 0 or control["source_error"] not in admission.stderr:
            raise ValueError(name + ": wrong source rejection reason")
    legal_pending = name in LEGAL_PENDING
    pending = False
    if legal_pending:
        if not checked:
            raise ValueError(name + ": legal positive expectation must pass source check")
        actual = run("interp")
        if actual.returncode != 0 or actual.stdout != LEGAL_PENDING[name]:
            raise ValueError(name + ": legal interpreter result disagrees")
        if out.returncode == 3 and not out.stdout and out.stderr.strip().startswith("not yet ported:"):
            print(f"{name}: expected true, observed unsupported: {out.stderr.strip()}", flush=True)
            return name, None, True
        if out.returncode != 0 or not out.stdout:
            raise ValueError(name + ": export failure is not a supported pending outcome")
        if "main_rows result after = false." in out.stdout:
            if not out.stderr.strip().startswith("ownership: rejected at PC "):
                raise ValueError(name + ": unexplained graph rejection")
            want = "false"
            pending = True
            print(f"{name}: expected true, observed false: {out.stderr.strip()}", flush=True)
        else:
            want = "true"
        # Census is an observation, not a proof. Do not require old rejected
        # or refused fates after a compiler fix.
        if not pending and pins.census_fate(compiler, path, func) != "valid":
            raise ValueError(name + ": accepting graph without valid caller census")
        fate = None
    if name in NEGATIVE_PENDING:
        if checked or "error[E0601]: `s` is passed as `mut` while `v` still borrows it" not in admission.stderr:
            raise ValueError(name + ": missing live view conflict in source check")
        if out.returncode == 3 and not out.stdout and out.stderr.strip().startswith("not yet ported:"):
            print(f"{name}: source rejected; expected false graph, observed unsupported: {out.stderr.strip()}", flush=True)
            return name, None, True
        # Allow correct negative graph coverage as soon as it is implemented.
        want, fate = "false", None
    if fate is not None:
        got = pins.census_fate(compiler, path, func)
        if got != fate:
            raise ValueError(f"{name}: census fate {got}, expected {fate}")
    if "census_rows" in control:
        census = run("oc-census")
        actual_rows = []
        for line in census.stdout.splitlines():
            if not line.startswith("CENSUS\t"):
                continue
            tag, status, index, detail, owner, kind = line.split("\t")
            actual_rows.append([status, detail, owner.rsplit(":", 1)[-1], kind])
        if census.returncode != 0 or sorted(actual_rows) != sorted(control["census_rows"]):
            raise ValueError(f"{name}: census closure/instance disagreement {actual_rows!r}")
    if want == "refused":
        if out.returncode != 3 or out.stdout:
            raise ValueError(name + ": expected actual status 3 and no graph")
        if "refusal_diagnostic" in control and out.stderr.strip() != control["refusal_diagnostic"]:
            raise ValueError(f"{name}: unexpected refusal diagnostic {out.stderr!r}")
        return name, None, False
    if want not in ("true", "false") or out.returncode != 0 or f"main_rows result after = {want}." not in out.stdout:
        raise ValueError(f"{name}: graph disagreement {out.stderr[:180]}")
    if not checked and want == "true":
        raise ValueError(name + ": graph accepts a source rejection")
    for marker in control.get("graph_contains", []):
        if marker not in out.stdout:
            raise ValueError(f"{name}: missing compiler-emitted graph marker {marker}")
    for marker, count in control.get("graph_occurrences", {}).items():
        if out.stdout.count(marker) != count:
            raise ValueError(f"{name}: expected {count} occurrences of {marker}")
    if "rejection_diagnostic" in control:
        if want != "false" or out.stderr.strip() != control["rejection_diagnostic"]:
            raise ValueError(f"{name}: unexpected rejection diagnostic {out.stderr!r}")
    if "interpreter_stdout" in control:
        if want != "true" or not checked:
            raise ValueError(name + ": interpreter control must be accepting")
        actual = run("interp")
        if actual.returncode != 0 or actual.stdout != control["interpreter_stdout"]:
            raise ValueError(f"{name}: interpreter disagreement {actual.stdout!r} {actual.stderr!r}")
    graph = path.with_suffix(".v")
    graph.write_text(out.stdout)
    subprocess.run(["rocq", "compile", "-q", "-Q", check.FORMAL / "theories", "Core0",
                    "-Q", ".", "Pin", graph], check=True, timeout=300)
    return path.stem, want, pending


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
    graph_names = {row[0] for row in all_rows if row[2] in ("true", "false")}
    refused_names = {row[0] for row in all_rows if row[2] == "refused"}
    for name, control in PIN_CONTROLS.items():
        if "refusal_diagnostic" in control:
            if name not in refused_names or set(control) - {"refusal_diagnostic", "census_rows"}:
                raise ValueError(f"{name}: missing or stale refusal control")
        elif name not in graph_names:
            raise ValueError(f"{name}: missing or unsupported graph control")
    if not (LEGAL_PENDING.keys() | NEGATIVE_PENDING) <= {row[0] for row in all_rows}:
        raise ValueError("pending positive pin missing")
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
        for name, src, want, *_ in group:
            want = "true" if name in LEGAL_PENDING else "false" if name in NEGATIVE_PENDING else want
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
            legal = [row for row in group if row[0] in unresolved]
            completed.extend(passed)
            pending_graph.extend(legal)
            report("PIN_VERIFIED", passed)
            report("PIN_PENDING_GRAPH", legal)

    for i in range(0, len(rows), opt.batch_size):
        bounded(rows[i:i+opt.batch_size])
    print(f"Completed {len(completed)}/{len(rows)} pins; {len(pending)} resource-limited; {len(pending_graph)} graph expectations pending",
          flush=True)
    if pending or pending_graph:
        sys.exit(1)
