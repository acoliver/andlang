"""Observe new scoped call-result const tuple destructuring without proof credit.

For compiler-produced graph kernel replay use verify-conversion.sh pins
--prefix views_ct_. Only upstream legal sources are interpreted.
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


PREFIX = "views_ct_"
# Extraction before release: no copied payload, scalar copy, or composite copy.
COPY_KIND = {
    "text_pair": "none", "passed_on": "none", "wildcard": "none",
    "copy_part": "scalar", "enum_part": "composite", "struct_part": "composite",
    "tuple_part": "composite", "in_a_loop": "scalar", "computed_argument": "scalar",
    "plain_argument_written": "scalar", "string_argument": "none",
    "string_moved_after_last_use": "none", "argument_moved": "none",
    "moved_before": "none", "moved_while_named": "none",
    "enum_part_moved_before": "composite", "enum_part_guard_clears_after": "composite",
    "guard_clears_a_slices_list_after": "scalar", "taken_apart_in_an_arm": "scalar",
}
BOUNDARY = "slice_part_live_over_write"
WATCH_COUNTS = {"string_argument": 2, "string_moved_after_last_use": 2,
                "moved_before": 2, "moved_while_named": 2, "enum_part_moved_before": 1}


def require(test, reason):
    if not test:
        raise ValueError(reason)


def digest(s):
    return hashlib.sha256(s.encode()).hexdigest()


def check_shape(name, target, mir):
    kind = COPY_KIND[name.removeprefix(PREFIX)]
    chunks = re.split(r"^fn [0-9]+ (\S+)\n", mir, flags=re.M)
    bodies = [body for fn, body in zip(chunks[1::2], chunks[2::2]) if fn == target]
    require(len(bodies) == 1, f"{name}: missing or ambiguous target MIR")
    lines = [line.strip() for line in bodies[0].splitlines()]
    binds = [(i, m) for i, line in enumerate(lines)
             if (m := re.fullmatch(r"bind #(\d+) (s\d+) = (?:call f|stand )\d+\(lend (s\d+|p\d+)\)", line))]
    require(len(binds) == 1, f"{name}: missing unique scoped call binding")
    i, binding = binds[0]
    hold, slot, argument = binding.groups()
    end = next((j for j in range(i + 1, len(lines)) if lines[j] == f"release #{hold}"), None)
    require(end is not None, f"{name}: no release for scoped call binding")
    inside = lines[i + 1:end]
    dest = None
    if kind == "none":
        require(not inside, f"{name}: unnecessary read under scoped call binding")
    else:
        pattern = (rf"(s\d+) = copy {slot}\.1" if kind == "scalar"
                   else rf"(s\d+) = stand \d+\(lend {slot}\.1\)")
        copy = re.fullmatch(pattern, inside[0]) if len(inside) == 1 else None
        require(copy is not None, f"{name}: expected copied payload under live binding")
        require(end + 2 < len(lines), f"{name}: no post-release copy binding")
        decl = re.fullmatch(r"declare (s\d+)", lines[end + 1])
        require(decl is not None and lines[end + 2] == f"{decl[1]} = move {copy[1]}",
                f"{name}: payload must move into its declared local after release")
        dest = copy[1]
        require(not any(re.search(rf"\b{dest}\b", line) for line in lines[end + 3:]),
                f"{name}: copied payload temporary reused after move")
    # No read or lend of the released result slot in the remaining function.
    require(not any(re.search(rf"\b{slot}(?:\.[0-9]+)*\b", l) for l in lines[end + 1:]),
            f"{name}: released scoped result still used")
    # Names on a nonplain lent place must watch the original place, not the
    # scoped result slot. Plain arguments do not acquire such name watches.
    watches = [(j, m[1]) for j, line in enumerate(lines[end + 1:], end + 1)
               if (m := re.fullmatch(rf"watch (n\d+) {argument}", line))]
    expected = WATCH_COUNTS.get(name.removeprefix(PREFIX), 0)
    require(len(watches) == expected and len({n for _, n in watches}) == expected,
            f"{name}: wrong origin-watch count")
    if name == PREFIX + "string_moved_after_last_use":
        move = next((j for j in range(end + 1, len(lines))
                     if re.search(rf"\bmove {argument}\b", lines[j])), None)
        require(move is not None and all(f"end {n}" in lines[j:move] for j, n in watches),
                f"{name}: source move did not follow end of both names")
    return f"copy:{kind};watches:{expected}"


def observe(compiler, row):
    name, src, pin, target = row
    legal = pin.startswith("Legal")
    control = pins.PIN_CONTROLS.get(name, {})
    with tempfile.TemporaryDirectory(prefix="scoped_tuple_call_") as tmp:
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
        elif name == PREFIX + BOUNDARY and graph.returncode == 3 and not graph.stdout and graph.stderr.startswith("not yet ported: "):
            verdict, graph_hash = "refused", "-"
        else:
            raise ValueError(f"{name}: wrong graph verdict")
        census = run("oc-census")
        targets = [r for r in (line.split("\t") for line in census.stdout.splitlines() if line.startswith("CENSUS\t"))
                   if r[4].endswith(":" + target)]
        fate = "valid" if legal else "rejected"
        require(census.returncode == 0 and len(targets) == 1 and targets[0][1] == fate, f"{name}: wrong census fate")
        require(not legal or (checked and targets[0][3] == ""), f"{name}: legal graph not closed")
        result = pins.pins.classify(pin, checked, verdict, fate)
        require(result in ("ok", "improved", "pending"), f"{name}: upstream pin mismatch")
        mir_hash, shape = "-", "-"
        if verdict != "refused":
            mir = run("oc-mir")
            require(mir.returncode == 0, f"{name}: missing emitted MIR")
            mir_hash = digest(mir.stdout)
            # If the boundary becomes built, review its slice-specific
            # shape, not the current text/copy assumptions.
            if name != PREFIX + BOUNDARY:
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
    expected = set(COPY_KIND) | {BOUNDARY}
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
