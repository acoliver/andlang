"""Observe upstream static text-tuple match/if lowering, without proof credit.

Run verify-conversion.sh pins --prefix scoped_tp_ and the six exact
CHANGED_PRIOR names for kernel replay.
"""
import argparse
import csv
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import tempfile

import ownership_pins as pins


PREFIX = "scoped_tp_"
# Number of value-producing arms and the paths of their tuple components.
SHAPES = {
    "match": (2, ("0", "1")),
    "match_three_parts": (3, ("0", "1.0", "1.1")),
    "passed_on": (2, ("0", "1")),
    "if": (2, ("0", "1")),
    "early_return": (2, ("0", "1")),
    "moved_in_an_arm": (2, ("0", "1")),
    "moved_before_the_scrutinee": (2, ("0", "1")),
    "guard_clears_the_slices_list": (3, ("0", "1")),
}

CHANGED_PRIOR = {
    "ownership_rules_b22_t_if_literal_tuple",
    "ownership_rules_b22_t_match_literal_tuple",
    "ownership_rules_b22_t_fixed_tuple_then_write",
    "ownership_rules_b23_t_typed_literal_tuple",
    "ownership_rules_b23_t_enum_literal_tuple",
    "ownership_rules_b23_f_uninit_literal_choice",
}

def require(test, reason):
    if not test:
        raise ValueError(reason)


def digest(s):
    return hashlib.sha256(s.encode()).hexdigest()


def check_shape(name, target, mir):
    chunks = re.split(r"^fn [0-9]+ (\S+)\n", mir, flags=re.M)
    bodies = [body for fn, body in zip(chunks[1::2], chunks[2::2]) if fn == target]
    require(len(bodies) == 1, f"{name}: ambiguous target MIR")
    blocks = re.split(r"^(L\d+):\n", bodies[0], flags=re.M)
    labelled = dict(zip(blocks[1::2], blocks[2::2]))
    expected_arms, paths = ((2, ("0", "1")) if name in CHANGED_PRIOR
                            else SHAPES[name.removeprefix(PREFIX)])
    candidates = []
    for label, body in labelled.items():
        copies = re.findall(r"^  s\d+ = copy (s\d+)\.([0-9.]+)$", body, re.M)
        for slot, path in copies:
            if path != paths[0]:
                continue
            # Each tuple component is read from the joined owned temporary,
            # either as a copy or an enum read via a stand-in.
            reads = {p for s, p in copies if s == slot}
            reads.update(re.findall(rf"^  s\d+ = stand \d+\(lend {slot}\.([0-9.]+)\)$", body, re.M))
            if not set(paths) <= reads:
                continue
            assignments = [
                re.findall(rf"^  {slot}\.([0-9.]+) = .+$", arm, re.M)
                for arm in labelled.values()
                if re.search(rf"^  fall {label}$", arm, re.M)
            ]
            # Complete component assignments occur in each incoming arm,
            # not in a fixed placeholder outside the branch.
            if len(assignments) == expected_arms and all(tuple(es) == paths for es in assignments):
                candidates.append((label, slot))
    require(len(candidates) == 1, f"{name}: no unique tuple join with complete arms")
    if name == PREFIX + "early_return":
        join, slot = candidates[0]
        require(any("  return = lit\n" in body and f"  fall {join}\n" not in body
                    and not re.search(rf"^  {slot}\.", body, re.M)
                    for label, body in labelled.items() if label != join),
                f"{name}: early return not kept out of tuple initialization")
    if name == PREFIX + "passed_on":
        join, _ = candidates[0]
        require(re.search(r"^  return = call f\d+\(lend s\d+, lend s\d+\)$", labelled[join], re.M),
                f"{name}: joined tuple values not forwarded")
    return f"arms:{expected_arms};paths:{','.join(paths)}"


def observe(compiler, row):
    name, src, pin, target = row
    legal = pin.startswith("Legal")
    control = pins.PIN_CONTROLS.get(name, {})
    # The older cases have no upstream named census target. Observe f
    # independently without changing the upstream-pin census field.
    focus = target or "f"
    with tempfile.TemporaryDirectory(prefix="static_text_tuple_") as tmp:
        path = Path(tmp) / ("OgPin_" + name + ".and")
        path.write_text(src)

        def run(command):
            return subprocess.run([compiler, command, "--error-format=short", path],
                                  cwd=pins.ROOT, capture_output=True, text=True, timeout=120)

        admission = run("check")
        checked = admission.returncode == 0
        require(checked or (admission.returncode == 1 and "error[" in admission.stderr), f"{name}: missing source verdict")
        if "source_error" in control:
            require(not checked and control["source_error"] in admission.stderr, f"{name}: wrong source rejection")
        graph = run("oc")
        want = "true" if legal else "false"
        require(graph.returncode == 0 and re.findall(r"main_rows result after = (true|false)\.", graph.stdout) == [want],
                f"{name}: wrong graph verdict")
        census = run("oc-census")
        targets = [r for r in (line.split("\t") for line in census.stdout.splitlines() if line.startswith("CENSUS\t"))
                   if r[4].endswith(":" + focus)]
        fate = "valid" if legal else "rejected"
        require(census.returncode == 0 and len(targets) == 1 and targets[0][1] == fate, f"{name}: wrong named census fate")
        require(not legal or (checked and targets[0][3] == ""), f"{name}: unclosed legal graph")
        result = pins.pins.classify(pin, checked, want, fate if target else None)
        require(result in ("ok", "improved", "pending"), f"{name}: upstream pin mismatch")
        mir = run("oc-mir")
        require(mir.returncode == 0, f"{name}: missing MIR")
        shape = check_shape(name, focus, mir.stdout)
        output = "-"
        if legal:
            require(checked and "interpreter_stdout" in control, f"{name}: no legal runtime control")
            runtime = run("interp")
            require(runtime.returncode == 0 and runtime.stdout == control["interpreter_stdout"], f"{name}: interpreter output differs")
            output = json.dumps(runtime.stdout)
        return dict(name=name, source_sha256=digest(src), graph_sha256=digest(graph.stdout), pin=pin,
                    source_check=str(checked).lower(), oc=want, census=fate if target else "-", upstream=result,
                    evidence="not_replayed", scope="changed_upstream" if name in CHANGED_PRIOR else "new_upstream",
                    mir_sha256=digest(mir.stdout), target=focus, target_fate=fate,
                    shape=shape, census_detail=targets[0][3], interpreter_stdout=output)


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--evidence", type=Path)
    opt = ap.parse_args()
    compiler = Path(os.environ["ANDC"]).resolve(strict=True)
    rows = [r for r in pins.collect() if r[0].startswith(PREFIX) or r[0] in CHANGED_PRIOR]
    require(len(rows) == len(SHAPES) + len(CHANGED_PRIOR)
            and {r[0] for r in rows} == {PREFIX + n for n in SHAPES} | CHANGED_PRIOR,
            "upstream fixture set changed; review new obligations")
    ledger = [observe(compiler, row) for row in rows]
    if opt.evidence:
        with opt.evidence.open("w", newline="") as f:
            w = csv.DictWriter(f, fieldnames=ledger[0], delimiter="\t", lineterminator="\n")
            w.writeheader()
            w.writerows(ledger)
    for row in ledger:
        print(row["name"], row["oc"], row["census"], row["upstream"], row["shape"], row["interpreter_stdout"], row["evidence"])
    print("Observation only; independent kernel replay is separate.")


if __name__ == "__main__":
    main()
