"""Observe returned-call view-copy lowering on the new upstream whole-source pins.

This is a compiler/interpreter observation, not a proof. The same sources and
runtime controls are replayed by ownership_pins.py --prefix patterns_ft_.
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


PREFIX = "patterns_ft_"
COPY_COUNTS = {
    "arena_two_copies": (2,),
    "indexed_owner_noncopy_enum": (2,),
    "copy_struct_part": (2,),
    "owner_written_in_body": (2,),
    "owner_written_in_else": (1,),
    "else_if_chain": (1, 2),
    "in_loop": (2,),
    "var_binding": (2,),
    "list_cleared_in_body": (2,),
    "moved_in_argument": (2,),
    "moved_in_body_used_after": (2,),
    "slice_read_after_clear": (2,),
    "argument_clears_the_slices_list": (2,),
    "guard_clears_in_body": (2,),
}
VIEW_PLACE_BASE = 1 << 40


def digest(value):
    return hashlib.sha256(value.encode()).hexdigest()


def require(condition, name, reason):
    if not condition:
        raise ValueError(f"{name}: {reason}")


def check_mir(name, target, mir):
    functions = re.split(r"^fn [0-9]+ (\S+)\n", mir, flags=re.M)
    bodies = [body for func, body in zip(functions[1::2], functions[2::2]) if func == target]
    require(len(bodies) == 1, name, "missing or ambiguous target MIR")
    lines = [line.strip() for line in bodies[0].splitlines()]
    counts = []
    for i, line in enumerate(lines):
        view = re.fullmatch(r"view #([0-9]+) = (?:stand|call) .+", line)
        if not view:
            continue
        handle = int(view[1])
        place = VIEW_PLACE_BASE + handle
        read = re.compile(rf"(s[0-9]+) = stand [0-9]+\(lend p{place}\)")
        temps = []
        j = i + 1
        while j < len(lines) and (m := read.fullmatch(lines[j])):
            temps.append(m[1])
            j += 1
        if not temps:
            continue  # other views in the same function are not this lowering
        require(len(temps) >= 2 and len(set(temps)) == len(temps), name,
                "test and owned copies must have separate temporaries")
        require(j < len(lines) and lines[j] == f"release #{handle}", name,
                "returned view not released immediately after its reads")
        # The lowering may also release an input view and insert a fall edge.
        # The returned handle must be released before either branch is entered.
        j += 1
        while j < len(lines) and re.fullmatch(r"(?:release #[0-9]+|fall L[0-9]+|L[0-9]+:)", lines[j]):
            j += 1
        branch = re.fullmatch(rf"branch {temps[0]} (L[0-9]+) (L[0-9]+)", lines[j]) if j < len(lines) else None
        require(branch is not None, name, "branch does not use the pre-release test")
        j += 1
        require(j < len(lines) and lines[j] == branch[1] + ":", name,
                "expected true-arm block")
        j += 1
        moves = []
        while j < len(lines) and not re.fullmatch(r"L[0-9]+:", lines[j]):
            m = re.fullmatch(r"(s[0-9]+) = move (s[0-9]+)", lines[j])
            if m and m[2] in temps[1:]:
                moves.append(m[2])
            j += 1
        require(moves == temps[1:], name, "true-arm copy bindings not moved from owned temporaries")
        counts.append(len(temps) - 1)
    require(tuple(counts) == COPY_COUNTS[name.removeprefix(PREFIX)], name,
            f"unexpected returned-view-copy shapes {counts}")
    return counts


def observe(compiler, row):
    name, src, pin, target = row
    control = pins.PIN_CONTROLS.get(name, {})
    with tempfile.TemporaryDirectory(prefix="call_view_copies_") as work:
        path = Path(work) / ("OgPin_" + name + ".and")
        path.write_text(src)

        def run(command):
            return subprocess.run([compiler, command, "--error-format=short", path],
                                  cwd=pins.ROOT, capture_output=True, text=True, timeout=120)

        admission = run("check")
        checked = admission.returncode == 0
        require(checked or (admission.returncode == 1 and "error[" in admission.stderr),
                name, "no source verdict")
        if "source_error" in control:
            require(not checked and control["source_error"] in admission.stderr,
                    name, "wrong source rejection")
        graph = run("oc")
        verdicts = re.findall(r"main_rows result after = (true|false)\.", graph.stdout)
        want = "true" if pin == "Legal" else "false"
        require(graph.returncode == 0 and verdicts == [want], name, "wrong graph verdict")
        census = run("oc-census")
        rows = [line.split("\t") for line in census.stdout.splitlines() if line.startswith("CENSUS\t")]
        targets = [fields for fields in rows if fields[4].endswith(":" + target)]
        fate = "valid" if want == "true" else "rejected"
        require(census.returncode == 0 and len(targets) == 1 and targets[0][1] == fate,
                name, "wrong named census verdict")
        if pin == "Legal":
            require(checked and targets[0][3] == "", name, "legal target is not closed")
        result = pins.pins.classify(pin, checked, want, fate)
        require(result in ("ok", "improved", "pending"), name, "upstream pin mismatch")
        mir = run("oc-mir")
        require(mir.returncode == 0, name, "no ownership MIR")
        counts = check_mir(name, target, mir.stdout)
        output = "-"
        if pin == "Legal":
            require("interpreter_stdout" in control, name, "legal pin must have a runtime control")
            actual = run("interp")
            require(actual.returncode == 0 and actual.stdout == control["interpreter_stdout"],
                    name, f"interpreter mismatch: {actual.stdout!r} {actual.stderr!r}")
            output = json.dumps(actual.stdout)
        return {
            "name": name, "source_sha256": digest(src), "graph_sha256": digest(graph.stdout),
            "pin": pin, "source_check": str(checked).lower(), "oc": want, "census": fate,
            "upstream": result, "evidence": "not_replayed", "scope": "new_upstream",
            "mir_sha256": digest(mir.stdout), "copy_counts": ",".join(map(str, counts)),
            "census_detail": targets[0][3], "interpreter_stdout": output,
        }


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--evidence", type=Path, help="write observation ledger (no kernel proof credit)")
    args = ap.parse_args()
    compiler = Path(os.environ["ANDC"]).resolve(strict=True)
    rows = [row for row in pins.collect() if row[0].startswith(PREFIX)]
    require(len(rows) == len(COPY_COUNTS) and {r[0].removeprefix(PREFIX) for r in rows} == set(COPY_COUNTS),
            PREFIX, "upstream case set changed; review new obligations")
    evidence = [observe(compiler, row) for row in rows]
    if args.evidence:
        with args.evidence.open("w", newline="") as f:
            writer = csv.DictWriter(f, fieldnames=evidence[0], delimiter="\t", lineterminator="\n")
            writer.writeheader()
            writer.writerows(evidence)
    for row in evidence:
        print(f'{row["name"]}: graph={row["oc"]} census={row["census"]} '
              f'source={row["source_check"]} pin={row["upstream"]} '
              f'interp={row["interpreter_stdout"]} kernel={row["evidence"]}')
    print("Observation only; run the focused pins command for independent kernel replay.")


if __name__ == "__main__":
    main()
