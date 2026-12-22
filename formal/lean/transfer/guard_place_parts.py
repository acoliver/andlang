"""Observe place-part guard aliases in the new upstream full-program pins.

The shape checks describe emitted MIR, not lowering adequacy. Kernel replay
is separate: verify-conversion.sh pins --prefix patterns_gb_. Only upstream
legal cases are interpreted.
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


PREFIX = "patterns_gb_"
BUILT = {
    "mut_parameter", "shared_parameter", "local", "tuple_value",
    "written_after", "and_a_copy", "failed_guard", "in_a_loop",
    "two_arms", "two_parts", "written_in_the_arm", "list_moved_in_the_arm",
    "moved_before", "other_moved_in_the_arm", "later_conjunct_writes",
    "guard_clears_the_scrutinees_list", "slices_list_cleared_in_the_arm",
}
BOUNDARIES = {"later_conjunct_unread", "later_conjunct_read", "third_conjunct_read"}
REFUSAL = "oc: a guard with an `is` test that moves, has alternatives that bind, or binds a borrow (not yet)"


def require(test, reason):
    if not test:
        raise ValueError(reason)


def digest(s):
    return hashlib.sha256(s.encode()).hexdigest()


def check_shape(name, target, mir):
    chunks = re.split(r"^fn [0-9]+ (\S+)\n", mir, flags=re.M)
    bodies = [body for fn, body in zip(chunks[1::2], chunks[2::2]) if fn == target]
    require(len(bodies) == 1, f"{name}: missing or ambiguous target MIR")
    chunks = re.split(r"^(L\d+):\n", bodies[0], flags=re.M)
    blocks = {key: [line.strip() for line in body.splitlines() if line.strip()]
              for key, body in zip(["entry"] + chunks[1::2], chunks[::2])}
    watches = {}
    for label, lines in blocks.items():
        for i, line in enumerate(lines):
            if m := re.fullmatch(r"watch (n\d+) (s\d+|p\d+)", line):
                watches.setdefault(m[1], []).append((label, i, m[2]))
    leaf = name.removeprefix(PREFIX)
    if leaf == "shared_parameter":
        lines = [line for block in blocks.values() for line in block]
        require(not watches and sum(bool(re.fullmatch(r"s\d+ = copy p0", l)) for l in lines) >= 2
                and any(re.fullmatch(r"use n\d+", l) for l in lines),
                f"{name}: wrong shared grant alias shape")
        return "shared-grant:no-watch"

    def successors(label):
        lines = blocks[label]
        if not lines:
            return []
        return re.findall(r"L\d+", lines[-1]) if lines[-1].startswith(("fall ", "branch ", "again ")) else []

    def reaches(start, goal, avoid):
        todo, seen = [start], {avoid}
        while todo:
            label = todo.pop()
            if label in seen:
                continue
            if label == goal:
                return True
            seen.add(label)
            todo.extend(successors(label))
        return False

    duplicate = {n: sites for n, sites in watches.items() if len(sites) > 1}
    expected = 2 if leaf in ("two_parts", "two_arms") else 1
    require(len(duplicate) == expected, f"{name}: wrong guard alias count")
    for n, sites in duplicate.items():
        require(len(sites) == 2 and sites[0][0] != sites[1][0] and sites[0][2] == sites[1][2],
                f"{name}: {n} not reissued against the same origin on distinct edges")
        placeholder = []
        for label, i, _ in sites:
            block = blocks[label]
            branch = re.fullmatch(r"branch (s\d+) (L\d+) (L\d+)", block[-1])
            if branch and f"{branch[1]} = lit" in block[i + 1:-1]:
                placeholder.append((label, branch[2], branch[3]))
        require(len(placeholder) == 1, f"{name}: missing unique placeholder guard edge")
        fallback, join, fail = placeholder[0]
        real = next(label for label, _, _ in sites if label != fallback)
        require(reaches(real, join, fallback), f"{name}: real binding cannot reach common join")
        require(f"end {n}" in blocks[fail], f"{name}: failure path does not end alias")
        lines = blocks[join]
        require(f"use {n}" in lines and f"end {n}" in lines
                and lines.index(f"use {n}") < lines.index(f"end {n}"),
                f"{name}: success path does not use then end alias")
    return f"same-origin-aliases:{expected};join-use-end;failure-end"


def observe(compiler, row):
    name, src, pin, target = row
    legal = pin.startswith("Legal")
    control = pins.PIN_CONTROLS.get(name, {})
    with tempfile.TemporaryDirectory(prefix="guard_place_parts_") as tmp:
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
        if graph.returncode == 0 and re.findall(r"main_rows result after = (true|false)\.", graph.stdout) == [want]:
            verdict, graph_hash = want, digest(graph.stdout)
        elif name.removeprefix(PREFIX) in BOUNDARIES and graph.returncode == 3 and not graph.stdout and graph.stderr.startswith("not yet ported: " + REFUSAL):
            verdict, graph_hash = "refused", "-"
        else:
            raise ValueError(f"{name}: wrong graph verdict")
        census = run("oc-census")
        targets = [r for r in (line.split("\t") for line in census.stdout.splitlines() if line.startswith("CENSUS\t"))
                   if r[4].endswith(":" + target)]
        fate = "refused" if verdict == "refused" else ("valid" if legal else "rejected")
        require(census.returncode == 0 and len(targets) == 1 and targets[0][1] == fate, f"{name}: wrong census fate")
        require(not legal or (checked and (verdict == "refused" or targets[0][3] == "")), f"{name}: legal graph not closed")
        require(verdict != "refused" or targets[0][3] == REFUSAL, f"{name}: wrong census refusal")
        result = pins.pins.classify(pin, checked, verdict, fate)
        require(result in ("ok", "improved", "pending"), f"{name}: upstream pin mismatch")
        mir_hash, shape = "-", "-"
        if verdict != "refused":
            mir = run("oc-mir")
            require(mir.returncode == 0, f"{name}: missing emitted MIR")
            mir_hash = digest(mir.stdout)
            # Newly built conjunction positions need their own shape controls.
            if name.removeprefix(PREFIX) in BUILT:
                shape = check_shape(name, target, mir.stdout)
        output = "-"
        if legal:
            require(checked and "interpreter_stdout" in control, f"{name}: missing runtime control")
            runtime = run("interp")
            require(runtime.returncode == 0 and runtime.stdout == control["interpreter_stdout"], f"{name}: interpreter disagreement")
            output = json.dumps(runtime.stdout)
        return dict(name=name, source_sha256=digest(src), graph_sha256=graph_hash, pin=pin,
                    source_check=str(checked).lower(), oc=verdict, census=fate, upstream=result,
                    evidence="no_graph" if verdict == "refused" else "not_replayed", scope="new_upstream",
                    mir_sha256=mir_hash, shape=shape, census_detail=targets[0][3],
                    refusal=graph.stderr.strip() if verdict == "refused" else "-", interpreter_stdout=output)


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--evidence", type=Path)
    opt = ap.parse_args()
    compiler = Path(os.environ["ANDC"]).resolve(strict=True)
    rows = [r for r in pins.collect() if r[0].startswith(PREFIX)]
    expected = BUILT | BOUNDARIES
    require(len(rows) == len(expected) and {r[0].removeprefix(PREFIX) for r in rows} == expected,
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
