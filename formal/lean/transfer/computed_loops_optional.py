"""Focused source/graph/MIR/interpreter observations for two upstream deltas.

The compiler emits the graphs; this runner never fabricates a proof or
executes an illegal pin. For kernel replay use verify-conversion.sh pins
with --prefix loops_as_, --prefix params_os_, and the exact case
scoped_fx_copy_parts_wrapped.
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


PREFIXES = ("loops_as_", "params_os_")
# Named boundaries are still unconverted; do not require a refusal forever.
BOUNDARIES = {"params_os_local_slice_still_refused", "params_os_caller_clears_the_list"}
IMPROVED = "scoped_fx_copy_parts_wrapped"
HOLES = {"loops_as_guard_drains_the_slices_list", "params_os_guard_clears_a_list_beside"}


def require(test, reason):
    if not test:
        raise ValueError(reason)


def digest(s):
    return hashlib.sha256(s.encode()).hexdigest()


def functions(mir):
    chunks = re.split(r"^fn [0-9]+ (\S+)\n", mir, flags=re.M)
    return {name: body for name, body in zip(chunks[1::2], chunks[2::2])}


def computed_holders(name, mir):
    target = "drained" if name == "loops_as_guard_drains_the_slices_list" else "f"
    lines = [line.strip() for line in functions(mir)[target].splitlines()]
    holders = []
    for i, line in enumerate(lines):
        if not line.startswith("open loop "):
            continue
        head = lines[i - 1].removesuffix(":")
        j = i + 1
        while lines[j].startswith("declare "):
            j += 1
        test = re.fullmatch(r"(s\d+) = stand \d+\(lend (s\d+)\)", lines[j])
        if not test:
            continue  # the surrounding numeric-range loop is not a consuming list
        state, holder = test.groups()
        branch = re.fullmatch(rf"branch {state} (L\d+) L\d+", lines[j + 1])
        require(branch is not None and lines[j + 2] == branch[1] + ":",
                f"{name}: missing consuming branch")
        item = re.fullmatch(r"declare (s\d+)", lines[j + 3])
        require(item is not None and re.fullmatch(rf"{item[1]} = stand \d+\(lend {holder}\)", lines[j + 4]),
                f"{name}: no fresh element from holder")
        # A call or unwrap populates the holder before the loop header.
        # A conditional source can have multiple mutually exclusive writes.
        init = re.compile(rf"{holder} = (?:call|stand) .+")
        require(any(init.fullmatch(l) for l in lines[:i - 1]), f"{name}: holder not initialized before head")
        back = next((k for k in range(j + 5, len(lines)) if lines[k] == f"again {head}"), None)
        require(back is not None, f"{name}: missing loop back edge")
        require(not any(re.match(rf"{holder}(?:\.[0-9]+)* = ", l) for l in lines[i:back]),
                f"{name}: holder initialized or overwritten during iteration")
        holders.append(holder)
    count = 2 if name == "loops_as_nested" else 1
    require(len(set(holders)) == len(holders) == count, f"{name}: wrong number of distinct holders {holders}")
    return "holders:" + str(count)


def fixed_optional(name, target, mir):
    fns = functions(mir)
    fn = fns[target]
    if name == IMPROVED:
        callee = fns["see"]
        temp = re.search(r"^  (s\d+) = lit\n  branch \1\.0 L\d+ L\d+$", callee, re.M)
        require(temp is not None
                and re.search(rf"^  s\d+ = copy {temp[1]}\.1\.1\.0$", callee, re.M)
                and re.search(rf"^  s\d+ = copy {temp[1]}\.1\.1\.1$", callee, re.M)
                and "(lend p0.1.1.0)" in callee,
                f"{name}: nested copy and view must preserve the shared path")
        return "fixed-nested-param-path"
    if name == "params_os_is_none":
        test = re.search(r"^  (s\d+) = lit\n  (s\d+) = stand \d+\(lend \1\)$", fn, re.M)
        require(test is not None and re.search(rf"^  branch {test[2]} L\d+ L\d+$", fn[test.end():], re.M),
                f"{name}: fixed no-binding test not lowered")
        return "fixed-test"
    temp = re.search(r"^  (s\d+) = lit\n  branch \1\.0 L\d+ L\d+$", fn, re.M)
    require(temp is not None and re.search(rf"^  s\d+ = copy {temp[1]}\.1\.1$", fn[temp.end():], re.M),
            f"{name}: expected fixed discriminant and payload read")
    if name == "params_os_wrapped_again":
        # Rewrapping is passed through another fixed value; the receiving
        # function must retain the path in its own shared parameter.
        require(re.search(r"^  (s\d+) = lit\n  return = call f\d+\(lend \1\)$", fn, re.M),
                f"{name}: rewrapped argument not materialized")
        require(re.search(r"\(lend p0\.1\.1\)", fns["g"]), f"{name}: rewrapped callee loses the parameter path")
        return "rewrapped-path"
    origin = "p0.1.1" if name == "params_os_text" else "p1.1.1"
    require(re.search(rf"\(lend {re.escape(origin)}\)", fn[temp.end():]),
            f"{name}: view read or forwarding lost shared parameter path")
    return "fixed-param-path"


def observe(compiler, row):
    name, src, pin, target = row
    control = pins.PIN_CONTROLS.get(name, {})
    legal = pin.startswith("Legal")
    with tempfile.TemporaryDirectory(prefix="loop_optional_") as work:
        path = Path(work) / ("OgPin_" + name + ".and")
        path.write_text(src)

        def run(command):
            return subprocess.run([compiler, command, "--error-format=short", path],
                                  cwd=pins.ROOT, capture_output=True, text=True, timeout=120)

        check = run("check")
        checked = check.returncode == 0
        require(checked or (check.returncode == 1 and "error[" in check.stderr), f"{name}: missing source verdict")
        if "source_error" in control:
            require(not checked and control["source_error"] in check.stderr, f"{name}: wrong source rejection")
        graph = run("oc")
        verdicts = re.findall(r"main_rows result after = (true|false)\.", graph.stdout)
        if graph.returncode == 0 and len(verdicts) == 1:
            verdict = verdicts[0]
            graph_hash = digest(graph.stdout)
        elif graph.returncode == 3 and not graph.stdout and graph.stderr.startswith("not yet ported: "):
            verdict, graph_hash = "refused", "-"
        else:
            raise ValueError(f"{name}: no graph verdict")
        census = run("oc-census")
        rows = [line.split("\t") for line in census.stdout.splitlines() if line.startswith("CENSUS\t")]
        targets = [r for r in rows if r[4].endswith(":" + target)]
        require(census.returncode == 0 and len(targets) == 1, f"{name}: missing census target")
        fate, detail = targets[0][1], targets[0][3]
        result = pins.pins.classify(pin, checked, verdict, fate)
        require(result in ("ok", "improved", "pending"), f"{name}: upstream mismatch")
        if verdict == "true":
            require(legal and checked and fate == "valid" and detail == "", f"{name}: unclosed legal graph")
        elif verdict == "false" and not legal:
            require(fate == "rejected", f"{name}: missing named rejection")
        mir_hash, shape = "-", "-"
        if verdict != "refused":
            mir = run("oc-mir")
            require(mir.returncode == 0, f"{name}: missing emitted MIR")
            mir_hash = digest(mir.stdout)
            # A future port of a boundary needs new shape controls rather
            # than assuming that the current shared-parameter path applies.
            if name.startswith("loops_as_"):
                shape = computed_holders(name, mir.stdout)
            elif name not in BOUNDARIES:
                shape = fixed_optional(name, target, mir.stdout)
        output = "-"
        if legal:
            require(checked and "interpreter_stdout" in control, f"{name}: missing legal runtime control")
            run_result = run("interp")
            require(run_result.returncode == 0 and run_result.stdout == control["interpreter_stdout"],
                    f"{name}: runtime result differs from source control")
            output = json.dumps(run_result.stdout)
        return dict(name=name, source_sha256=digest(src), graph_sha256=graph_hash, pin=pin,
                    source_check=str(checked).lower(), oc=verdict, census=fate, upstream=result,
                    evidence="no_graph" if verdict == "refused" else "not_replayed", scope="changed_upstream" if name == IMPROVED else "new_upstream",
                    mir_sha256=mir_hash, shape=shape, census_detail=detail, interpreter_stdout=output)


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--evidence", type=Path)
    opt = ap.parse_args()
    compiler = Path(os.environ["ANDC"]).resolve(strict=True)
    rows = [row for row in pins.collect() if row[0].startswith(PREFIXES) or row[0] == IMPROVED]
    expected = {n for n in pins.PIN_CONTROLS if n.startswith(PREFIXES)} | BOUNDARIES | HOLES | {IMPROVED}
    require(len(rows) == len(expected) and {r[0] for r in rows} == expected,
            "upstream fixture set changed; review new obligations")
    ledger = [observe(compiler, row) for row in rows]
    if opt.evidence:
        with opt.evidence.open("w", newline="") as f:
            writer = csv.DictWriter(f, fieldnames=ledger[0], delimiter="\t", lineterminator="\n")
            writer.writeheader()
            writer.writerows(ledger)
    for row in ledger:
        print(row["name"], row["oc"], row["census"], row["upstream"], row["shape"],
              row["interpreter_stdout"], row["evidence"])
    print("Observation only; independent kernel replay is separate.")


if __name__ == "__main__":
    main()
