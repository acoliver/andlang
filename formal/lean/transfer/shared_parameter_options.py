"""Observe fixed options of views of shared parameters.

The compiler's graph and MIR verdicts are observations, not a proof. Kernel
replay is separate: verify-conversion.sh pins --prefix params_sv_. Only
upstream legal sources are interpreted.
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


PREFIX = "params_sv_"
POSITIVE = {
    "eq_literal", "text", "list", "pattern_alias", "eq_text_part", "field",
    "loop_item", "text_field", "other_param_written", "returned_self",
    "two_parts", "ref_one_origin", "ref_two_origins", "ref_other_written",
}
BUILT = POSITIVE | {"caller_wipes", "returned_other_param", "slice_beside_wiped"}
BOUNDARIES = {
    "local_list": "a value of `Option[[A]]`, which is scoped",
    "const_from_match": "a value of `Option[str]`, which is scoped",
    "ref_named": "a value of type `[A]`",
    "take_param_moved": "a value of `Option[[A]]`, which is scoped",
    "returned_mixed": "oc: a returned view of more than one place (not yet)",
    "returned_chosen": "a value of `Option[str]`, which is scoped",
    "ref_named_returned": "a value of type `[A]`",
    "mut_param_wiped": "a value of `Option[[K]]`, which is scoped",
    "local_wiped": "a value of `Option[[K]]`, which is scoped",
    "mut_param_written": "a value of `Option[str]`, which is scoped",
    "local_written": "a value of `Option[str]`, which is scoped",
    "ref_local_wiped": "a value of `Option[[A]]`, which is scoped",
    "ref_mut_param_wiped": "a value of `Option[[A]]`, which is scoped",
}


def require(test, reason):
    if not test:
        raise ValueError(reason)


def digest(s):
    return hashlib.sha256(s.encode()).hexdigest()


def check_shape(name, target, mir):
    chunks = re.split(r"^fn [0-9]+ (\S+)\n", mir, flags=re.M)
    leaf = name.removeprefix(PREFIX)
    target = target.rsplit(".", 1)[-1]
    bodies = {fn: [line.strip() for line in body.splitlines() if line.strip()]
              for fn, body in zip(chunks[1::2], chunks[2::2])}
    require(sum(fn == target for fn in chunks[1::2]) == 1,
            f"{name}: missing or ambiguous target MIR")
    lines = bodies[target]

    def reads(origin):
        return [i for i, line in enumerate(lines[:-1])
                if (m := re.fullmatch(rf"hold #(\d+) shared {re.escape(origin)}", line))
                and lines[i + 1] == f"release #{m[1]}"]

    def fixed_after(i):
        # A whole literal temporary after the read is lent, never moved.
        # In the slice-bound case there are two discarded bound reads first.
        j = i + 2
        while j < len(lines) and lines[j] == "_ = lit":
            j += 1
        init = re.fullmatch(r"(s\d+) = lit", lines[j])
        require(init is not None, f"{name}: missing fixed temporary after shared read")
        slot = init[1]
        require(not any(re.match(rf"{slot}(?:\.[0-9]+)* = ", l) for l in lines[j+1:]),
                f"{name}: fixed temporary overwritten")
        require(any(re.search(rf"\blend {slot}\b", l)
                    for l in lines[j+1:]),
                f"{name}: fixed temporary is not lent")
        require(not any(re.search(rf"\bmove {slot}\b", l) for l in lines[j+1:]),
                f"{name}: fixed temporary moved")
        return j, slot

    if leaf == "eq_literal":
        held = re.search(r"hold #(\d+) shared p0\n(s\d+) = lit\n(s\d+) = stand \d+\(held #\1, lend \2\)\nrelease #\1",
                         "\n".join(lines))
        require(held is not None, f"{name}: fixed comparison lost shared operand")
        require(re.search(r"(s\d+) = lit\nreturn = call f\d+\(lend \1\)", "\n".join(bodies["go"])),
                f"{name}: fixed argument not borrowed by caller")
        return "fixed-comparison;borrowed-argument"
    if leaf == "returned_self":
        r = reads("p0.0")
        require(len(r) == 1, f"{name}: shared return origin not read")
        init = re.fullmatch(r"(s\d+) = lit", lines[r[0] + 2])
        require(init is not None and re.fullmatch(rf"branch {init[1]}\.0 L\d+ L\d+", lines[r[0] + 3]),
                f"{name}: fixed discriminant test lost")
        require(any(re.fullmatch(rf"s\d+ = copy {init[1]}\.1\.1", l) for l in lines),
                f"{name}: fixed payload not read")
        require([l for l in lines if l.startswith("return view ")] == ["return view p0.0"] * 2,
                f"{name}: return escaped shared receiver origin")
        return "fixed-pattern;return:p0.0"
    if leaf == "other_param_written":
        r = reads("p0.0")
        require(len(r) == 1, f"{name}: shared view origin not read")
        j = r[0] + 2
        init = re.fullmatch(r"(s\d+) = lit", lines[j])
        require(init is not None and re.fullmatch(rf"branch {init[1]}\.0 L\d+ L\d+", lines[j+1]),
                f"{name}: fixed discriminant test lost")
        payload = next((k for k in range(j+2, len(lines))
                        if re.fullmatch(rf"s\d+ = copy {init[1]}\.1\.1", lines[k])), None)
        require(payload is not None, f"{name}: missing shared option payload read")
        require(re.search(r"_ = stand \d+\(lend p1\)\n(s\d+) = lit\ns\d+ = call f\d+\(lend \1\)",
                          "\n".join(lines[payload+1:])),
                f"{name}: independent parameter operation and rewrap not found")
        return "fixed-pattern;independent-p1;rewrap"
    if leaf.startswith("ref_"):
        holder = next((m[1] for l in lines
                       if (m := re.fullmatch(r"(s\d+) = call f\d+ as stand \d+\(lend p0(?:, lend s\d+)?\)", l))), None)
        require(holder is not None, f"{name}: missing still holder")
        origin = holder + ".1.0.1"
        r = reads(origin)
        require(len(r) == 1, f"{name}: missing shared read of still part")
        watch = next((m[1] for l in lines[:r[0]]
                      if (m := re.fullmatch(rf"watch (n\d+) {re.escape(origin)}", l))), None)
        require(watch is not None, f"{name}: missing still part watch")
        j, slot = fixed_after(r[0])
        require(f"end {watch}" in lines[j+1:], f"{name}: still alias did not end")
        call = next(i for i in range(j+1,len(lines)) if re.search(rf"\bcall f\d+\(lend {slot}\b",lines[i]))
        require(f"end {watch}" in lines[j+1:call],
                f"{name}: still alias escapes its fixed argument construction")
        if leaf == "ref_other_written":
            require(any(re.fullmatch(r"s\d+ = call f\d+\(lend p1\)", l) for l in lines[j+1:call]),
                    f"{name}: expected independent parameter operation")
        return "still-part-read;fixed-borrow;alias-ended"

    origins = ("p0.0", "p0.1") if leaf == "two_parts" else ("p0",)
    for origin in origins:
        matches = reads(origin)
        require(matches, f"{name}: missing shared read of {origin}")
        fixed_after(matches[-1])
    if leaf == "eq_text_part":
        require(re.search(r"hold #(\d+) shared p1[\s\S]+stand \d+\(held #\1, lend s\d+\)\nrelease #\1",
                          "\n".join(lines)), f"{name}: fixed comparison lost shared operand")
    return "shared-read:" + ",".join(origins) + ";fixed-borrow"


def observe(compiler, row):
    name, src, pin, target = row
    legal = pin.startswith("Legal")
    control = pins.PIN_CONTROLS.get(name, {})
    with tempfile.TemporaryDirectory(prefix="shared_option_") as tmp:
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
            if name.removeprefix(PREFIX) in POSITIVE:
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
    expected = BUILT | set(BOUNDARIES)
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
