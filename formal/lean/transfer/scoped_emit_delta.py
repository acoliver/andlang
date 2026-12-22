"""Observe the gate-3 scoped result/argument lowering delta.

Re-use the actual source/graph/census observations and legal-only
interpreter controls from parser_group_delta. All new graph observations
remain pending independent kernel replay.
"""
import argparse
from collections import Counter
import json
import os
import shutil
import tempfile
from pathlib import Path

import parser_group_delta as delta

UPSTREAM = "27ab04e7b9f139ab617321490d83ada9849184f5"
PREVIOUS = "5b78d002f8208c7157def5c1fd834406ffa0dc8f"
TEXT = "a long enough to be stored on the heap"
OUTPUTS = {
    "scoped_em_t_is_none_right_of_and": "2\n",
    "scoped_em_t_match_ref_formatted": "n3\n",
    "scoped_em_t_match_text_formatted": "xoney\n",
    "scoped_em_t_some_slice_scalar": "1\n",
    "scoped_em_t_some_slice_then_write": "2\n",
    "scoped_em_t_some_slice_tuple": "2\n",
    "scoped_em_t_some_slice_two": "2\n",
    "scoped_em_t_some_str": "38\n",
    "scoped_em_t_unwrap_first_copy": "2\n",
    "scoped_em_t_unwrap_get_text": "x" + TEXT + "y\n",
    "scoped_em_t_unwrap_ref_added": "4\n",
    "scoped_em_t_unwrap_ref_formatted": "n3\n",
    "scoped_em_t_unwrap_ref_in_loop": "9\n",
    "scoped_em_t_unwrap_ref_then_insert": "n34\n",
    "scoped_em_t_unwrap_text_formatted": "xoney\n",
    "scoped_em_t_unwrap_text_len": "3\n",
    "scoped_em_t_unwrap_view_formatted": "x" + TEXT + "y\n",
    "scoped_em_t_unwrap_view_then_write": "38\n",
}


# Focused legal variants exercise the newly supported lowering paths:
# the false/true sides of &&, None on a match, two live shared payloads,
# release-before-owner mutation, and scalar/text extraction.
VARIANTS = (
    ("scoped_em_t_is_none_right_of_and", "none_rhs", (('f("a")', 'f("c")'),), "1\n"),
    ("scoped_em_t_is_none_right_of_and", "short_circuit", (('f("a")', 'f("z")'),), "2\n"),
    ("scoped_em_t_match_ref_formatted", "missing_ref", (('s.name("a")', 's.name("b")'),), "\n"),
    ("scoped_em_t_match_text_formatted", "other_text", (('f("a")', 'f("b")'),), "xtwoy\n"),
    ("scoped_em_t_match_text_formatted", "missing_text", (('f("a")', 'f("c")'),), "\n"),
    ("scoped_em_t_some_slice_then_write", "two_owned_copies", (
        ('all.push(s.to_string())', 'all.push(s.to_string())\n    all.push("extra".to_string())'),), "3\n"),
    ("scoped_em_t_some_slice_two", "two_shared_args", (
        ('all.push("{s} long")', 'all.push("{s} long")\n    all.push("extra".to_string())'),), "3\n"),
    ("scoped_em_t_unwrap_first_copy", "copy_scalar", (('f("a")', 'f("abc")'),), "4\n"),
    ("scoped_em_t_unwrap_ref_then_insert", "write_after_copy", (
        ('m.insert("a".to_string(), 3)', 'm.insert("a".to_string(), 7)'),
        ('st.index.insert(k.clone(), 4)', 'st.index.insert(k.clone(), 9)')), "n79\n"),
    ("scoped_em_t_unwrap_get_text", "text_payload", (('f("a")', 'f("abc")'),),
     "xabc long enough to be stored on the heapy\n"),
    ("scoped_em_t_unwrap_view_then_write", "pending_view_release", (('f("a")', 'f("abc")'),), "40\n"),
)


def variants():
    fixtures = {n: (src, pin, func) for n, src, pin, func in delta.transfer.collect()}
    for name, label, edits, expected in VARIANTS:
        src, pin, func = fixtures[name]
        delta.require(pin.startswith("Legal"), (name, "not a legal variant"))
        for old, new in edits:
            delta.require(src.count(old) == 1, (name, "fixture marker changed", old))
            src = src.replace(old, new, 1)
        yield name, label, src, pin, func, expected


def path_controls(args, exe, prior):
    report = []
    for name, label, src, pin, func, expected in variants():
        with tempfile.TemporaryDirectory(prefix="emit_path_") as tmp:
            path = Path(tmp) / ("OgPin_emit_path_" + label + ".and")
            path.write_text(src)
            before, before_details = delta.observation(prior, path, name, pin, func)
            after, after_details = delta.observation(exe, path, name, pin, func)
            delta.require(before["source_check"] == after["source_check"] == "true",
                          (label, "legal source refused"))
            delta.require(after["upstream"] != "mismatch", (label, after, after_details))
            delta.require(delta.runtime(prior, path, expected) == delta.runtime(exe, path, expected),
                          (label, "runtime mismatch"))
            report.append(dict(case=name, variant=label, expected=expected,
                               before=before, after=after, before_details=before_details,
                               after_details=after_details,
                               evidence="no_graph" if after["oc"] == "refused" else "not_replayed"))
    args.path_evidence.write_text(json.dumps(report, indent=2) + "\n")
    print("PATH_CONTROLS", len(report), "legal interpreter controls", flush=True)


def replay_paths(exe, jobs):
    delta.require(shutil.which("rocq") and shutil.which("lean"), "kernel replay unavailable")
    pending = set()
    cwd = Path.cwd()
    for _, label, source, pin, func, _ in variants():
        with tempfile.TemporaryDirectory(prefix="emit_path_replay_") as tmp:
            try:
                os.chdir(tmp)
                pending |= delta.transfer.replay(exe, [("emit_path_" + label, source, pin, func)], jobs)
            finally:
                os.chdir(cwd)
    if pending:
        raise SystemExit("Unresolved path expectations: " + ", ".join(sorted(pending)))


def census_rows(path):
    data = path.read_bytes()
    rows, summary = [], None
    for line in data.decode().splitlines():
        if line.startswith("CENSUS\t"):
            _, fate, num, detail, key, kind = line.split("\t")
            rows.append((key, kind, fate, detail, int(num)))
        elif line.startswith("oc-census:"):
            summary = line
    delta.require(rows and summary and len({r[4] for r in rows}) == len(rows),
                  "incomplete census")
    target_keys = {
        "u0:core_site_dump:dump_fn_sites",
        "u0:emit_closure:Globals.em_closure_signature",
        "u0:emit_text:Globals.em_int_intrinsic",
        "u0:emit_unit:Globals.em_thunk",
        "u0:emit_walk:Strings.name",
    }
    targets = [dict(key=r[0], kind=r[1], fate=r[2], detail=r[3], number=r[4])
               for r in rows if r[0] in target_keys]
    delta.require(len(targets) == len(target_keys) and
                  {r["key"] for r in targets} == target_keys, "incomplete emit-group targets")
    return Counter(r[:4] for r in rows), dict(sha256=delta.digest(data), summary=summary,
                                             targets=targets)


def census_delta(args):
    old, before = census_rows(args.census_before)
    new, after = census_rows(args.census_after)
    # The preceding full census is the exact input revision of this delta.
    # Require the previously committed output hash, not an inferred baseline.
    previous_ledger = json.loads(Path(__file__).with_name("parser_group_compiler_census.json").read_text())
    delta.require(before["sha256"] == previous_ledger["after"]["sha256"],
                  "prior census does not match the preceding recorded observation")

    def diff(a, b):
        return [dict(key=k[0], kind=k[1], fate=k[2], detail=k[3], count=n)
                for k, n in sorted((a-b).items())]
    removed, added = diff(old, new), diff(new, old)
    lost = [r for r in removed if r["fate"] == "valid" and r["detail"] == ""]
    report = dict(upstream=UPSTREAM, previous=PREVIOUS, before=before, after=after,
                  removed=removed, added=added, closed_row_losses=lost,
                  evidence="compiler_census_observation")
    args.census_evidence.write_text(json.dumps(report, indent=2) + "\n")
    print(before["summary"], after["summary"], "Raw closed row losses", lost, sep="\n")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--before", type=Path)
    parser.add_argument("--prior-ledger", type=Path)
    parser.add_argument("--ledger", type=Path)
    parser.add_argument("--evidence", type=Path)
    parser.add_argument("--jobs", type=int, default=4)
    parser.add_argument("--path-evidence", type=Path)
    parser.add_argument("--marker-evidence", type=Path)
    parser.add_argument("--replay-paths", action="store_true")
    parser.add_argument("--census-before", type=Path)
    parser.add_argument("--census-after", type=Path)
    parser.add_argument("--census-evidence", type=Path)
    args = parser.parse_args()
    if args.census_before:
        census_delta(args)
    elif args.replay_paths:
        replay_paths(Path(os.environ["ANDC"]).resolve(strict=True), args.jobs)
    elif args.marker_evidence:
        delta.marker_controls(args, Path(os.environ["ANDC"]).resolve(strict=True), outputs=OUTPUTS, count=7)
    elif args.path_evidence:
        path_controls(args, Path(os.environ["ANDC"]).resolve(strict=True),
                      args.before.resolve(strict=True))
    else:
        delta.observe_pins(args, Path(os.environ["ANDC"]).resolve(strict=True),
                           args.before.resolve(strict=True), outputs=OUTPUTS,
                           upstream=UPSTREAM, prior_upstream=PREVIOUS)


if __name__ == "__main__":
    main()
