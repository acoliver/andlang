"""Check the upstream String-representative delta without giving proof credit.

The census edges tell which concrete instances must be settled together.
They do not prove that a String instance is a sound representative of all
substitutions. Whole-program graphs replay separately via ownership_pins.
"""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import tempfile

import ownership_pins as pins
import oc_census_sharded as sharded

# Expected graph-function order and call edges, from the fixtures' source
# calls plus the dependency on the all-String representative. Each row
# is (owner, local fate, unchecked generic, outgoing graph indices).
def row(owner, calls=(), fate="valid", unchecked=False):
    return (owner, fate, unchecked, tuple(calls))


def pair(owner, fate="valid"):
    return [row("main", (1, 2)), row(owner, fate=fate),
            row(owner, (1,), fate=fate)]


CASES = {
    "calls_gd_t_drain": [row("main", (1,)), row("drain")],
    "calls_gd_t_two_instances": pair("keep"),
    "calls_gd_t_nested_generic_calls": [
        row("main", (1, 2)), row("wrap", (3,)), row("wrap", (4, 1)),
        row("keep"), row("keep", (3,))],
    "calls_gd_t_clone_bound": pair("twice"),
    "calls_gd_t_formatted": pair("show"),
    "calls_gd_t_compared": pair("same"),
    "calls_gd_f_moved_twice": pair("dup", "rejected"),
    "calls_gd_f_moved_in_a_loop": [row("main", (1,)), row("rep", fate="rejected")],
    "calls_gd_f_formatted_after_move": pair("show", "rejected"),
    "calls_gd_f_compared_after_move": pair("same", "rejected"),
    "calls_gd_f_list_pushed_while_lent": pair("grow", "rejected"),
    "calls_gd_f_element_moved_out": [
        row("main", (1, 2)), row("first", fate="refused"), row("first", (1,))],
    "calls_gd_r_only_at_a_copy_type": [row("main", (1,)), row("keep", unchecked=True)],
    "calls_gd_r_string_and_a_copy_type": [row("main", (1,)), row("two", unchecked=True)],
    "calls_gd_r_copied_at_the_copy_type": [row("main", (1,)), row("two", unchecked=True)],
    "calls_gd_r_copy_associated_type": [
        row("main", (2,)), row("W.get (impl Src)"), row("two", (1,), unchecked=True)],
    # Prior cases whose new/changed definition edges came from this delta.
    "calls_b65_r_holds_t": [row("main", (1, 2)), row("keep", (2,)), row("keep")],
    "calls_b65_r_local_of_t_option": [row("main", (1,)), row("mk")],
    "calls_b65_t_none_of_t": [
        row("main", (1, 2)), row("P.word", (3,)), row("P.num", (4,)),
        row("P.fail"), row("P.fail", (3,))],
    "calls_b65_t_branchy_none": pair("none_if"),
}
REFUSED = {
    "calls_gd_f_element_moved_out": "oc: a move out of a list element",
    "calls_gd_r_only_at_a_copy_type": "oc: a generic definition",
    "calls_gd_r_string_and_a_copy_type": "oc: a generic definition",
    "calls_gd_r_copied_at_the_copy_type": "oc: a generic definition",
    "calls_gd_r_copy_associated_type": "oc: a generic definition",
}
# The type identities are checked on actual legal elaborated IR, indexed
# by the source function number from SHARD, not inferred from row order.
# One marker set for each generic instance, in emitted function order.
STRING = ("String",)
COPY = ("i64",)
MIXED = ("String", "i64")
TYPES = {
    "calls_gd_t_drain": [STRING],
    "calls_gd_t_two_instances": [STRING, COPY],
    "calls_gd_t_nested_generic_calls": [STRING, COPY, STRING, COPY],
    "calls_gd_t_clone_bound": [STRING, COPY],
    "calls_gd_t_formatted": [STRING, COPY],
    "calls_gd_t_compared": [STRING, COPY],
    "calls_gd_r_only_at_a_copy_type": [COPY],
    "calls_gd_r_string_and_a_copy_type": [MIXED],
    "calls_b65_r_holds_t": [COPY, STRING],
    "calls_b65_r_local_of_t_option": [STRING],
    "calls_b65_t_none_of_t": [STRING, COPY],
    "calls_b65_t_branchy_none": [STRING, COPY],
}


def require(test, message):
    if not test:
        raise ValueError(message)


def digest(value):
    return hashlib.sha256(value.encode()).hexdigest()


def parse_shards(output):
    rows = []
    for line in output.splitlines():
        if not line.startswith("SHARD\t"):
            continue
        _, k, fate, number, detail, key, kind, unchecked, calls, foreign = line.split("\t")
        require(int(k) == len(rows), "unexpected shard index")
        rows.append(dict(index=int(k), number=int(number), key=key, kind=kind,
                         fate=fate, detail=detail, unchecked=unchecked == "1",
                         calls=[int(c) for c in calls.split(",") if c], foreign=foreign))
    require(rows, "no shard rows")
    require(all(0 <= c < len(rows) for r in rows for c in r["calls"]), "invalid edge")
    return rows


def check_closure(rows, serial):
    # Independently check reachability rather than treating a locally
    # valid instance as closed. These fixtures have no foreign premises.
    require(not any(r["foreign"] for r in rows), "unexpected foreign premise")
    census = {int(a[2]): (a[1], a[3]) for l in serial.splitlines()
              if l.startswith("CENSUS\t") and (a := l.split("\t"))[1] != "generic"}
    require(len(census) == len(rows), "serial/shard row set differs")
    for r in rows:
        seen, stack = set(), [r["index"]]
        while stack:
            i = stack.pop()
            if i not in seen:
                seen.add(i)
                stack.extend(rows[i]["calls"])
        closed = all(rows[i]["fate"] == "valid" and not rows[i]["unchecked"] for i in seen)
        fate, detail = census[r["number"]]
        require(fate == r["fate"], (r["key"], fate, r["fate"]))
        if fate == "valid":
            require(detail == ("" if closed else "open"), (r["key"], "closure", detail))
        r["closed"] = closed


def check_types(name, ir, rows):
    instances = [r for r in rows if r["kind"] == "instance"]
    require(len(instances) == len(TYPES[name]), (name, "wrong instance count"))
    for r, markers in zip(instances, TYPES[name]):
        m = re.search(rf"^  fn {r['number']} .+ instance .+\n((?:    local .*\n)*)",
                      ir, re.M)
        require(m is not None, (name, r["number"], "instance missing in IR"))
        # Parameter and result types (plus the local Option[String] in mk).
        # A concrete i64 input may still produce String as its result.
        params = [l.split(" param ")[0] for l in m[1].splitlines() if " param " in l]
        generic_owner = r["key"].rsplit(":", 1)[-1]
        if generic_owner in ("P.fail", "mk", "none_if"):
            text = m[0].splitlines()[0]
        else:
            text = "\n".join(params)
        for marker in markers:
            require(re.search(rf"\b{marker}\b", text), (name, r["number"], marker, text))
        if markers == STRING:
            require(not re.search(r"\bi64\b", text), (name, "copy type in String representative"))
        r["typed_markers"] = list(markers)


def observe(compiler, pinrow, current):
    name, src, pin, target = pinrow
    control = pins.PIN_CONTROLS[name]
    legal = pin.startswith("Legal")
    with tempfile.TemporaryDirectory(prefix="generic_string_") as tmp:
        path = Path(tmp) / ("OgPin_" + name + ".and")
        path.write_text(src)

        def run(mode, *args):
            return subprocess.run([compiler, mode, "--error-format=short", *args, path],
                                  cwd=pins.ROOT, text=True, capture_output=True, timeout=180)

        c = run("check")
        checked = c.returncode == 0
        require(checked == legal and (checked or (c.returncode == 1 and "error[" in c.stderr)),
                (name, "source verdict", c.stderr))
        if "source_error" in control:
            require(control["source_error"] in c.stderr, (name, "wrong source diagnostic"))
        oc = run("oc")
        verdict = "true" if legal else "false"
        if oc.returncode == 0:
            require(re.findall(r"main_rows result after = (true|false)\.", oc.stdout) == [verdict],
                    (name, "wrong graph verdict"))
            graph_hash = digest(oc.stdout)
            mir = run("oc-mir")
            require(mir.returncode == 0 and mir.stdout, (name, "missing MIR"))
            mir_hash = digest(mir.stdout)
        elif oc.returncode == 3 and not oc.stdout and oc.stderr.startswith("not yet ported: "):
            verdict, graph_hash, mir_hash = "refused", "-", "-"
        else:
            raise ValueError((name, "unexpected OC outcome", oc.returncode, oc.stderr))
        if current:
            require((verdict == "refused") == (name in REFUSED), (name, verdict))
            if name in REFUSED:
                require(oc.stderr.startswith("not yet ported: " + REFUSED[name]),
                        (name, "wrong refusal boundary", oc.stderr))

        serial = run("oc-census", "--blockers")
        shard = run("oc-census", "--shard", "0/1")
        require(serial.returncode == shard.returncode == 0 and not serial.stderr and not shard.stderr,
                (name, "census failed"))
        require(sharded.merge([shard.stdout]) == serial.stdout, (name, "shard merge differs"))
        rows = parse_shards(shard.stdout)
        check_closure(rows, serial.stdout)
        if current:
            actual = [row(r["key"].rsplit(":", 1)[-1], r["calls"], r["fate"], r["unchecked"])
                      for r in rows]
            require(actual == CASES[name], (name, "representative edges differ", actual))

        runtime = None
        if legal:
            actual = run("interp")
            expect = control["interpreter_stdout"]
            require(actual.returncode == 0 and actual.stdout == expect,
                    (name, "interpreter disagreement", actual.stdout, actual.stderr))
            runtime = actual.stdout
            ir = run("ir")
            require(ir.returncode == 0, (name, "IR failed"))
            check_types(name, ir.stdout, rows)

        census = [a[1:] for l in serial.stdout.splitlines()
                  if l.startswith("CENSUS\t") and (a := l.split("\t"))]
        target_row = next(r for r in census if r[3].endswith(":" + target))
        classification = pins.pins.classify(pin, checked, verdict, target_row[0])
        if current:
            require(classification != "mismatch", (name, "pin mismatch"))
        return dict(name=name, source_sha256=digest(src), pin=pin,
                    source_check=str(checked).lower(), oc=verdict, graph_sha256=graph_hash,
                    mir_sha256=mir_hash, census=target_row[0], upstream=classification,
                    interpreter_stdout=runtime, graph_diagnostic=oc.stderr.strip(),
                    census_rows=census, shard_rows=rows)


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--before", type=Path)
    ap.add_argument("--evidence", type=Path)
    args = ap.parse_args()
    compiler = Path(os.environ["ANDC"]).resolve(strict=True)
    before = args.before.resolve(strict=True) if args.before else None
    rows = [r for r in pins.collect() if r[0] in CASES]
    require({r[0] for r in rows} == CASES.keys() and len(rows) == len(CASES),
            "fixture inventory changed")
    results = []
    for source in rows:
        current = observe(compiler, source, True)
        old = observe(before, source, False) if before else None
        if old:
            require(old["source_check"] == current["source_check"], (source[0], "admission changed"))
            require(old["interpreter_stdout"] == current["interpreter_stdout"], (source[0], "runtime changed"))
        results.append(dict(current=current, before=old))
        print(current["name"], current["oc"], current["upstream"], flush=True)
    if args.evidence:
        args.evidence.write_text(json.dumps(results, indent=2) + "\n")
    print("Concrete graph and representative-edge observations only; no generic-soundness proof.")


if __name__ == "__main__":
    main()
