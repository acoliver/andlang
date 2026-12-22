"""Observe gate-3 delta f8b44330, without crediting compiler verdicts as proofs.

The pin source and expectations are upstream; legal runtime outputs are
independently derived from the fixtures. Illegal pins are never executed.
Carry previous replay evidence only for unchanged graph bytes.
"""
import argparse
from collections import Counter
import concurrent.futures
import csv
import json
import os
import shutil
import subprocess
import sys
from pathlib import Path
import tempfile

import parser_group_delta as delta

UPSTREAM = "f8b443303f5dbf1224b9d630d92b7d602f1391a7"
PREVIOUS = "27ab04e7b9f139ab617321490d83ada9849184f5"

# Outputs calculated from the literal test inputs, not from the graph verdict.
# The compiler models pointer types as copy scalars, not pointee access.
OUTPUTS = {
    "calls_pc_t_cast_then_owner_moved": "1",
    "calls_pc_t_cast_twice": "true",
    "calls_pc_t_mut_pointer_cast": "false",
    "calls_pc_t_null_cast": "true",
    "calls_pc_t_param_cast": "true",
    "calls_pc_t_reassigned_var": "false",
    "calls_pc_u_pointer_to_usize": "0",
    "calls_pc_u_ref_to_pointer": "false",
    "calls_pc_u_usize_to_pointer": "true",
    "calls_nb_t_flag": "5",
    "calls_nb_t_flag_loop_push": "2",
    "calls_nb_t_flag_out": "5",
    "calls_nb_t_pair": "12",
    "calls_nb_t_twice": "8",
    "calls_na_t_elem_index": "3",
    "calls_na_t_elem_opt": "104",
    "calls_na_t_elem_text": "5",
    "calls_na_t_opt_name": "3",
    "calls_na_t_opt_out": "5",
    "calls_na_t_opt_then_wipe": "4",
    "calls_sf_t_or_static": "3",
    "calls_sf_t_or_then_wipe": str(3 + len("zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz")),
    "calls_sf_t_or_none": "4",
    "calls_sf_t_named_tested": "7",
    "calls_sf_t_named_then_write": "7",
    "calls_sf_t_named_in_loop": "7",
    "scoped_jb_t_array_of_options": "5",
    "scoped_jb_t_in_loop": "26",
    "scoped_jb_t_index_computed": "11",
    "scoped_jb_t_indexed": "6",
    "scoped_jb_t_iter_chars": "5",
    "scoped_jb_t_nested_loops": "27",
    "scoped_jb_t_option_text_part": "6",
    "scoped_jb_t_other_written": "a4bb5",
    "scoped_jb_t_owned_part": "9",
    "scoped_jb_t_param_text": "7",
    "scoped_jb_t_part_named": "7",
    "scoped_jb_t_text_and_int": "29",
    "scoped_jb_t_text_and_option": "one:1,2;",
    "scoped_jb_t_text_compared": "2",
    "scoped_jb_t_two_parts_one_call": "13",
    "scoped_tl_t_lines_owner": "4",
    "scoped_tl_t_lines_param": "4",
    "scoped_tl_t_map_skip_both": "1",
    "scoped_tl_t_map_skip_then_write": "1 2",
    "scoped_tl_t_nested_text_loops": "4",
    "scoped_tl_t_split_param": "true",
    "scoped_tl_t_split_push_owned": "2",
    "scoped_tl_t_split_sep_param": "3",
    "scoped_tl_t_wipe_after_loop": "5",
    "scoped_sp_t_caller_wipes_after": "17",
    "scoped_sp_t_computed_bounds": "wor",
    "scoped_sp_t_const_name": "long enough word",
    "scoped_sp_t_slice_of_name": "on",
    "scoped_sp_t_slice_param": "long enough word",
    "scoped_sp_t_trimmed_name": "a long enough word",
    "scoped_sp_u_var_name": "ng enough word",
    "views_bt_t_lent_directly": "12",
    "views_na_t_inner_block": "4",
    "views_na_t_line_or_part": "2",
    "views_na_t_renamed": "6",
    "views_na_t_renamed_in_branch": "3",
    "views_na_t_renamed_then_write": "4",
    "views_na_t_role_from_match": "7",
    "views_na_t_role_of_local": "7",
    "views_na_t_role_of_param": "7",
    "views_vf_t_lines_then_read": "saved=second line also long enough\nreplacement text that is long enough",
    "views_vf_t_array_const": "saved=bc",
    "views_vf_t_array_same_block": "0 saved=bc\n1 saved=bc",
}
OUTPUTS = {k: v + "\n" for k, v in OUTPUTS.items()}


def compare_one(row, old, exe, prior):
    name, source, pin, func = row
    with tempfile.TemporaryDirectory(prefix="tail_pin_") as tmp:
        path = Path(tmp) / ("OgPin_" + name + ".and")
        path.write_text(source)
        new, details = delta.observation(exe, path, name, pin, func)
        if old:
            delta.require(old["source_sha256"] == new["source_sha256"] and old["pin"] == pin,
                          (name, "unexpected source/expectation drift"))
            changes = {k: [old[k], new[k]] for k in new if old[k] != new[k]}
            if not changes:
                return old, None
            new["scope"] = "changed_upstream"
            new["evidence"] = ("no_graph" if new["oc"] == "refused" else
                               old["evidence"] if old["graph_sha256"] == new["graph_sha256"]
                               else "not_replayed")
            previous, before_details = delta.observation(prior, path, name, pin, func)
            delta.require(all(previous[k] == old[k] for k in previous),
                          (name, "prior ledger no longer reproduces", previous, old))
        else:
            new["scope"] = "new_upstream"
            new["evidence"] = "no_graph" if new["oc"] == "refused" else "not_replayed"
            previous, before_details = delta.observation(prior, path, name, pin, func)
            changes = None
        record = dict(name=name, before=previous, after=new, changes=changes,
                      before_details=before_details, after_details=details)
        # Never execute a fixture classified as illegal.
        if pin.startswith("Legal") and new["source_check"] == "true":
            expected = OUTPUTS.get(name)
            if expected is None:
                expected = delta.transfer.PIN_CONTROLS.get(name, {}).get(
                    "interpreter_stdout", delta.transfer.LEGAL_RUNTIME.get(name))
            runtime = {}
            for label, binary, obs in (("before", prior, previous), ("after", exe, new)):
                if obs["source_check"] != "true":
                    runtime[label] = dict(status="source_refused")
                    continue
                p = delta.run(binary, path, "interp")
                runtime[label] = dict(status=p.returncode, stdout=p.stdout.decode(),
                                      stderr=p.stderr.decode())
            record["interpreter"] = dict(expected=expected, **runtime)
        return new, record


def runtime_summary(records):
    passed, unsupported, mismatches = [], [], []
    for rec in records:
        r = rec.get("interpreter")
        if not r:
            continue
        b, a = r["before"], r["after"]
        if all(x["status"] == 0 and not x["stderr"] for x in (b, a)) and (
                b["stdout"] == a["stdout"] and
                (r["expected"] is None or a["stdout"] == r["expected"])):
            passed.append(rec["name"])
        elif all(x["status"] == 3 and x["stderr"].startswith("not yet ported: ")
                 and not x["stdout"] for x in (b, a)):
            unsupported.append(rec["name"])
        else:
            mismatches.append(rec["name"])
    return dict(passed=len(passed), unsupported=unsupported, mismatches=mismatches)


def pin_delta(args):
    exe = Path(os.environ["ANDC"]).resolve(strict=True)
    prior = args.before.resolve(strict=True)
    compiler_pair = dict(before=delta.digest(prior.read_bytes()),
                         after=delta.digest(exe.read_bytes()))
    with args.prior_ledger.open() as f:
        reader = csv.DictReader(f, delimiter="\t")
        columns = reader.fieldnames
        old = {r["name"]: r for r in reader}
    rows = list(delta.transfer.collect())
    names = {r[0] for r in rows}
    delta.require(len(names) == len(rows) and set(old) <= names, "pin set lost rows")
    legal = {n for n, _, p, _ in rows if n not in old and p.startswith("Legal")}
    delta.require(legal == set(OUTPUTS), ("unexpected new legal pins", legal ^ set(OUTPUTS)))
    observed, records = {}, []
    if args.reuse_focused:
        delta.require(not args.new_only, "cannot reuse with new-only")
        focused = json.loads(args.reuse_focused.read_text())
        delta.require(focused["upstream"] == UPSTREAM and focused["previous"] == PREVIOUS and
                      focused["compiler_pair"] == compiler_pair,
                      "focused revision or compiler mismatch")
        by_name = {r["name"]: r for r in focused["evidence"]}
        new_rows = {n: (s, p) for n, s, p, _ in rows if n not in old}
        delta.require(set(by_name) == set(new_rows), "focused source set mismatch")
        for n, (source, pin) in new_rows.items():
            rec = by_name[n]
            after = rec["after"]
            delta.require(after["source_sha256"] == delta.digest(source.encode())
                          and after["pin"] == pin and rec["changes"] is None,
                          ("focused input mismatch", n))
            observed[n] = after
            records.append(rec)
    scan = ([r for r in rows if r[0] not in old] if args.new_only else
            [r for r in rows if r[0] not in observed])
    with concurrent.futures.ThreadPoolExecutor(max_workers=args.jobs) as pool:
        for i, (row, record) in enumerate(
                pool.map(lambda r: compare_one(r, old.get(r[0]), exe, prior), scan), 1):
            observed[row["name"]] = row
            if record is not None:
                records.append(record)
            if i % 100 == 0:
                print("PINS", i, "/", len(scan), flush=True)
    ledger = ([observed[n] for n in old] if not args.new_only else []) + [
        observed[r[0]] for r in rows if r[0] not in old]
    if args.ledger:
        with args.ledger.open("w") as f:
            writer = csv.DictWriter(f, columns, delimiter="\t", lineterminator="\n")
            writer.writeheader()
            writer.writerows(ledger)
    mismatches = [r["name"] for r in ledger if r["upstream"] == "mismatch" or
                  (r["oc"] == "true" and r["source_check"] != "true")]
    report = dict(upstream=UPSTREAM, previous=PREVIOUS,
                  compiler_pair=compiler_pair, count=len(ledger), pin_counts=dict(Counter(r["upstream"] for r in ledger)),
                  new_count=sum(r["name"] not in old for r in ledger),
                  changed_count=sum(r["name"] in old for r in records),
                  named_count=sum(r["census"] != "-" for r in ledger),
                  mismatches=mismatches, runtime_summary=runtime_summary(records), evidence=records)
    args.evidence.write_text(json.dumps(report, indent=2) + "\n")
    print("PIN_SUMMARY", {k:v for k,v in report.items() if k != "evidence"}, flush=True)
    if mismatches or report["runtime_summary"]["mismatches"]:
        raise SystemExit("unresolved pin or interpreter mismatch")


def census_rows(path):
    raw = path.read_bytes()
    rows, summary = [], None
    for line in raw.decode().splitlines():
        if line.startswith("CENSUS\t"):
            _, fate, number, detail, key, kind = line.split("\t")
            rows.append((key, kind, fate, detail, int(number)))
        elif line.startswith("oc-census:"):
            summary = line
    delta.require(rows and summary and len({r[4] for r in rows}) == len(rows),
                  "incomplete census")
    return Counter(r[:4] for r in rows), dict(sha256=delta.digest(raw), summary=summary)


def census_delta(args):
    old, before = census_rows(args.census_before)
    new, after = census_rows(args.census_after)
    prior = json.loads(Path(__file__).with_name("scoped_emit_compiler_census.json").read_text())
    # Full census reproduced from the preceding compiler and compared with the
    # recorded summary/hash. Keep any hash discrepancy visible.
    def diff(a, b):
        return [dict(key=k[0], kind=k[1], fate=k[2], detail=k[3], count=n)
                for k,n in sorted((a-b).items())]
    removed, added = diff(old,new), diff(new,old)
    losses = [r for r in removed if r["fate"] == "valid" and r["detail"] == ""]
    report = dict(upstream=UPSTREAM, previous=PREVIOUS, before=before, after=after,
                  prior_hash_matches=before["sha256"] == prior["after"]["sha256"],
                  prior_summary_matches=before["summary"] == prior["after"]["summary"],
                  removed=removed, added=added, closed_row_losses=losses,
                  evidence="compiler_census_observation")
    args.evidence.write_text(json.dumps(report, indent=2) + "\n")
    print(before["summary"], after["summary"], "Raw closed row losses", losses, sep="\n")


def replay(args):
    delta.require(shutil.which("rocq") and shutil.which("lean"), "kernel replay unavailable")
    report = json.loads(args.replay.read_text())
    delta.require(report["upstream"] == UPSTREAM and report["previous"] == PREVIOUS,
                  "replay evidence revision mismatch")
    rows = {n: (src, pin) for n, src, pin, _ in delta.transfer.collect()}
    cases = []
    for rec in report["evidence"]:
        n, after = rec["name"], rec["after"]
        delta.require(n in rows and delta.digest(rows[n][0].encode()) == after["source_sha256"]
                      and rows[n][1] == after["pin"], ("replay source drift", n))
        if after["oc"] != "refused" and after["upstream"] != "mismatch":
            cases.extend(("--case", n))
    delta.require(cases, "no emitted graphs to replay")
    subprocess.run([sys.executable, "-B", str(Path(__file__).with_name("ownership_pins.py")),
                    "--jobs", str(args.jobs), *cases], check=True)


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--before", type=Path)
    p.add_argument("--prior-ledger", type=Path)
    p.add_argument("--ledger", type=Path)
    p.add_argument("--evidence", type=Path)
    p.add_argument("--marker-evidence", type=Path)
    p.add_argument("--replay", type=Path)
    p.add_argument("--jobs", type=int, default=6)
    p.add_argument("--new-only", action="store_true")
    p.add_argument("--reuse-focused", type=Path, help="reuse actual new-pin evidence from this compiler pair")
    p.add_argument("--census-before", type=Path)
    p.add_argument("--census-after", type=Path)
    args = p.parse_args()
    if args.replay:
        replay(args)
    elif args.marker_evidence:
        delta.marker_controls(args, Path(os.environ["ANDC"]).resolve(strict=True),
                              outputs={n: v for n, v in OUTPUTS.items()
                                       if n in delta.transfer.LOWERING_CONTROLS} |
                                      {"loops_b31_r_map_key_and_value": "2\n"}, count=10,
                              improved=("loops_b31_r_map_key_and_value",))
    elif args.census_before:
        census_delta(args)
    else:
        pin_delta(args)


if __name__ == "__main__":
    main()
