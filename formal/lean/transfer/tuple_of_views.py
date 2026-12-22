"""Observe one-source tuple view splitting in the new upstream pins.

The graph and MIR observations are not a lowering proof. Kernel replay is
separate: verify-conversion.sh pins --prefix views_ts_. Only upstream legal
sources are interpreted.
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


PREFIX = "views_ts_"
BUILT = {
    "two", "three", "with_a_copy", "compared", "slices", "in_a_loop",
    "from_names", "written_after", "early_return", "written_first_used",
    "written_second_used", "moved", "moved_before", "later_element_writes",
    "written_in_a_loop", "returned_one_parameter", "guard_clears_under_the_first",
    "guard_clears_under_the_second", "middle_element_clears", "cleared_in_an_arm",
}
BOUNDARIES = {
    "two_lists", "other_list_written", "literal_beside", "returned_beside_another",
    "returned_from_names", "returned_of_three",
}
MULTIPLE = "oc: a tuple of views of more than one place (not yet)"
MIXED = "a value of `(str, str)`, which is scoped"


def require(test, reason):
    if not test:
        raise ValueError(reason)


def digest(s):
    return hashlib.sha256(s.encode()).hexdigest()


def check_shape(name, target, mir):
    chunks = re.split(r"^fn [0-9]+ (\S+)\n", mir, flags=re.M)
    leaf = name.removeprefix(PREFIX)
    # oc-mir prints the unqualified method name, census the qualified one.
    target = target.rsplit(".", 1)[-1]
    bodies = [body for fn, body in zip(chunks[1::2], chunks[2::2]) if fn == target]
    require(len(bodies) == 1, f"{name}: missing or ambiguous target MIR")
    lines = [line.strip() for line in bodies[0].splitlines() if line.strip()]
    if leaf == "returned_one_parameter":
        require([l for l in lines if l.startswith("return ")] == ["return view p0.1"]
                and not any(l.startswith(("watch ", "alias ")) for l in lines),
                f"{name}: returned view lost its shared parameter provenance")
        return "shared-return:p0.1;no-watch"

    origins, created, first_touch = {}, {}, {}
    alias_count = 0
    for i, line in enumerate(lines):
        if m := re.fullmatch(r"watch (n\d+) (s\d+|p\d+)", line):
            require(m[1] not in created, f"{name}: duplicate watch for tuple name")
            origins[m[1]], created[m[1]] = m[2], i
        elif m := re.fullmatch(r"alias (n\d+) = (n\d+)", line):
            require(m[2] in origins and m[1] not in created,
                    f"{name}: unresolved alias origin")
            origins[m[1]], created[m[1]] = origins[m[2]], i
            alias_count += 1
        elif m := re.fullmatch(r"touch (n\d+)", line):
            first_touch.setdefault(m[1], i)

    expected = 3 if leaf == "three" else 2
    names = list(first_touch)
    require(len(names) == expected and all(n in origins for n in names),
            f"{name}: tuple completion touches not found")
    require(len({origins[n] for n in names}) == 1,
            f"{name}: tuple touches do not protect the same storage")
    # The trailing tuple construction reads happen after all view names
    # have been bound, even when a middle element has its own control flow.
    require(max(created[n] for n in names) < min(first_touch.values()),
            f"{name}: tuple completion read before last view binding")
    require([created[n] for n in names] == sorted(created[n] for n in names),
            f"{name}: tuple completion touches not in binding order")
    for n in names:
        require(f"end {n}" not in lines[created[n]:first_touch[n]],
                f"{name}: tuple name ended before its completion read")
    require(alias_count == (2 if leaf == "from_names" else 0),
            f"{name}: unexpected alias count")

    # In the legal linear and loop bodies both names must end before
    # the later write. For the early return, each ends on the return edge.
    origin = origins[names[0]]
    if leaf in ("written_after", "in_a_loop"):
        writes = [i for i, l in enumerate(lines)
                  if i > max(first_touch.values()) and
                  (re.fullmatch(rf"s\d+ = call f\d+\(lend {origin}\)", l)
                   or re.fullmatch(rf"_ = stand \d+\(lend {origin}, move s\d+\)", l))]
        require(len(writes) == 1 and all(f"end {n}" in lines[first_touch[n]:writes[0]] for n in names),
                f"{name}: later write before end of both tuple names")
    if leaf == "early_return":
        ret = next((i for i,l in enumerate(lines) if re.fullmatch(rf"return = call f\d+\(lend {origin}\)", l)), None)
        require(ret is not None, f"{name}: no early return call")
        start = max(i for i in range(ret) if re.fullmatch(r"L\d+:", lines[i]))
        require(all(f"end {n}" in lines[start:ret] for n in names),
                f"{name}: early return edge retains a tuple name")
    return f"same-origin-names:{expected};aliases:{alias_count};completion-touch"


def observe(compiler, row):
    name, src, pin, target = row
    legal = pin.startswith("Legal")
    control = pins.PIN_CONTROLS.get(name, {})
    with tempfile.TemporaryDirectory(prefix="tuple_of_views_") as tmp:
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
        elif name.removeprefix(PREFIX) in BOUNDARIES and graph.returncode == 3 and not graph.stdout and graph.stderr.startswith("not yet ported: "):
            verdict, graph_hash = "refused", "-"
        else:
            raise ValueError(f"{name}: wrong graph verdict")
        census = run("oc-census")
        targets = [r for r in (line.split("\t") for line in census.stdout.splitlines() if line.startswith("CENSUS\t"))
                   if r[4].endswith(":" + target)]
        fate = "refused" if verdict == "refused" else ("valid" if legal else "rejected")
        require(census.returncode == 0 and len(targets) == 1 and targets[0][1] == fate, f"{name}: wrong census fate")
        require(not legal or (checked and (verdict == "refused" or targets[0][3] == "")), f"{name}: legal graph not closed")
        if verdict == "refused":
            reason = MIXED if name == PREFIX + "literal_beside" else MULTIPLE
            require(targets[0][3] == reason and graph.stderr.startswith("not yet ported: " + reason),
                    f"{name}: wrong refusal boundary")
        result = pins.pins.classify(pin, checked, verdict, fate)
        require(result in ("ok", "improved", "pending"), f"{name}: upstream pin mismatch")
        mir_hash, shape = "-", "-"
        if verdict != "refused":
            mir = run("oc-mir")
            require(mir.returncode == 0, f"{name}: missing emitted MIR")
            mir_hash = digest(mir.stdout)
            # Newly built mixed-origin shapes need their own shape controls.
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
