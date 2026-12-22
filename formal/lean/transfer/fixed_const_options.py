"""Observe const fixed-view options; observation only, not kernel replay."""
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


PREFIX = "scoped_ip_"
PRIOR = "params_sv_const_from_match"
POSITIVE = {
    "literal", "none", "param_text", "from_match", "in_a_loop",
    "used_twice", "copied", "param_copied", "compared", "nested_if",
    "arm_returns", "closure", "loop_const", "name_in_block", "within_ref",
    "ref_outside_block", "copied_out", "slice_name_out",
}
BUILT = POSITIVE | {
    "moved_in_one_arm", "alternatives_move", "moved_in_arm",
    "slice_beside_wiped", "arm_wipes",
}
BOUNDARIES = {
    'matched': 'a value of type `str`',
    'match_lent': 'a value of `Option[str]`, which is scoped',
    'returned_other': 'a value of type `str`',
    'returned_mixed': 'a value of type `str`',
    'local_written': 'oc: a `const` option of a view that may change (not yet)',
    'mut_param_written': 'oc: a `const` option of a view that may change (not yet)',
    'local_slice_wiped': 'oc: a `const` option of a view that may change (not yet)',
    'mut_param_wiped': 'oc: a `const` option of a view that may change (not yet)',
    'local_in_block': 'oc: a `const` option of a view that may change (not yet)',
    'outlives_ref': 'oc: a `const` option of a view that may outlive the `ref` it is made through (not yet)',
    'outlives_ref_by_const': 'oc: a `const` option of a view that may outlive the `ref` it is made through (not yet)',
    'outlives_ref_in_if': 'oc: a `const` option of a view that may outlive the `ref` it is made through (not yet)',
    'outlives_slice_item': 'oc: a `const` option of a view that may change (not yet)',
    'returned_whole': 'oc: a scoped result other than a literal of static text or of a struct whose scoped fields are `str` (not yet)',
    'name_returned': 'a value of type `str`',
    'name_renamed_returned': 'a value of type `str`',
    'literal_name_returned': 'a value of type `str`',
    'name_as_block_value': 'a value of type `str`',
    'option_of_name_outlives': 'a value of type `str`',
    'second_const_name_returned': 'a value of type `str`',
    'method_name_returned': 'a value of type `str`',
    'two_steps_wiped': 'oc: a `const` option of a view that may change (not yet)',
}


def require(test, reason):
    if not test:
        raise ValueError(reason)


def digest(s):
    return hashlib.sha256(s.encode()).hexdigest()


def check_shape(name, target, mir):
    leaf = "from_match" if name == PRIOR else name.removeprefix(PREFIX)
    chunks = re.split(r"^fn [0-9]+ (\S+)\n", mir, flags=re.M)
    target = target.rsplit(".", 1)[-1]
    require(chunks[1::2].count(target) == 1, f"{name}: target missing or ambiguous")
    lines = [l.strip() for l in chunks[chunks.index(target)+1].splitlines() if l.strip()]
    reads = []
    for i, line in enumerate(lines[:-2]):
        m = re.fullmatch(r"hold #(\d+) shared (s\d+)", line)
        fresh = re.fullmatch(r"(s\d+) = lit", lines[i+2])
        if m and lines[i+1] == f"release #{m[1]}" and fresh:
            reads.append((i, m[2], fresh[1]))
    expected = {"used_twice": 2, "copied": 3, "copied_out": 2,
                "ref_outside_block": 2, "loop_const": 2}.get(leaf, 1)
    require(len(reads) == expected, f"{name}: wrong number of whole-slot reads")
    i, slot, _ = reads[0]
    whole, payload = {
        "none": (1, 0), "param_copied": (1, 0), "param_text": (1, 1),
        "name_in_block": (1, 1), "slice_name_out": (1, 1),
        "nested_if": (3, 2), "arm_returns": (1, 1),
    }.get(leaf, (2, 1))
    require(lines[:i].count(f"{slot} = lit") == whole,
            f"{name}: incorrect whole-slot initialization count")
    require(lines[:i].count(f"{slot}.1.1 = lit") == payload,
            f"{name}: wrong payload writes")
    blocks, block = [], "entry"
    for l in lines:
        if re.fullmatch(r"L\d+:", l):
            block = l
        blocks.append(block)
    if whole > 1:
        init_blocks = {blocks[k] for k in range(i) if lines[k] == f"{slot} = lit"}
        require(len(init_blocks) == whole and blocks[i] not in init_blocks,
                f"{name}: fixed initialization arms or join collapsed")
    if leaf == "arm_returns":
        require("return = lit" in lines[:i], f"{name}: early return missing")
    used, copied = set(), set()
    for j, src, dst in reads:
        require(dst != src and dst not in used and f"{src} = lit" in lines[:j],
                f"{name}: no distinct initialized storage")
        used.add(dst)
        tail = lines[j+3:]
        require(not any(re.search(rf"\bmove {dst}\b", l) or
                        re.match(rf"{dst}(?:\.\d+)* = ", l) for l in tail),
                f"{name}: fixed temporary moved or overwritten")
        if any(k > j and origin == dst for k, origin, _ in reads):
            copied.add(dst)
        else:
            require(any(re.search(rf"\blend {dst}\b", l) for l in tail),
                    f"{name}: read result is not lent")
    require(len(copied) == int(leaf in ("copied", "copied_out", "ref_outside_block")),
            f"{name}: missing or unexpected local copy")
    if leaf in ("used_twice", "loop_const"):
        require(all(src == slot for _, src, _ in reads),
                f"{name}: repeated read changed origin")
    if leaf in ("within_ref", "ref_outside_block"):
        holder = next((m[1] for l in lines if
                       (m := re.fullmatch(r"(s\d+) = call f\d+ as stand \d+\(lend p0, lend s\d+\)", l))), None)
        require(holder is not None, f"{name}: missing still holder")
        require(re.search(rf"hold #(\d+) shared {holder}\.1\.0\.1\nrelease #\1\n{slot}\.1\.1 = lit",
                          "\n".join(lines[:i])), f"{name}: still-slot read missing")
    return f"fixed-slot-init:{whole};payload:{payload};whole-reads:{expected};copies:{len(copied)}"


def observe(compiler, row):
    name, src, pin, target = row
    legal = pin.startswith("Legal")
    control = pins.PIN_CONTROLS.get(name, {})
    with tempfile.TemporaryDirectory(prefix="fixed_const_option_") as tmp:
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
            reason = BOUNDARIES[name.removeprefix(PREFIX)]
            require(targets[0][3] == reason and graph.stderr.startswith("not yet ported: " + reason),
                    f"{name}: wrong refusal boundary")
        result = pins.pins.classify(pin, checked, verdict, fate)
        require(result in ("ok", "improved", "pending"), f"{name}: upstream pin mismatch")
        mir_hash, shape = "-", "-"
        if verdict != "refused":
            mir = run("oc-mir")
            require(mir.returncode == 0, f"{name}: missing emitted MIR")
            mir_hash = digest(mir.stdout)
            # Apply shape controls only to the currently built legal cases.
            if name == PRIOR or name.removeprefix(PREFIX) in POSITIVE:
                shape = check_shape(name, target, mir.stdout)
        output = "-"
        if legal:
            require(checked and "interpreter_stdout" in control, f"{name}: missing runtime control")
            runtime = run("interp")
            require(runtime.returncode == 0 and runtime.stdout == control["interpreter_stdout"], f"{name}: interpreter disagreement")
            output = json.dumps(runtime.stdout)
        return dict(name=name, source_sha256=digest(src), graph_sha256=graph_hash, pin=pin,
                    source_check=str(checked).lower(), oc=verdict, census=fate, upstream=result,
                    evidence="no_graph" if verdict == "refused" else "not_replayed", scope="changed_upstream" if name == PRIOR else "new_upstream",
                    mir_sha256=mir_hash, shape=shape, census_detail=targets[0][3],
                    refusal=graph.stderr.strip() if verdict == "refused" else "-", interpreter_stdout=output)


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--evidence", type=Path)
    opt = ap.parse_args()
    compiler = Path(os.environ["ANDC"]).resolve(strict=True)
    rows = [r for r in pins.collect() if r[0].startswith(PREFIX)]
    expected = BUILT | set(BOUNDARIES)
    require(len(rows) == len(expected) and {r[0].removeprefix(PREFIX) for r in rows} == expected,
            "upstream fixture set changed; review new obligations")
    prior = [r for r in pins.collect() if r[0] == PRIOR]
    require(len(prior) == 1, "prior changed fixture missing")
    ledger = [observe(compiler, row) for row in rows + prior]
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
