"""Observe the 64fafeb8 interpreter-group delta, not a proof of lowering.

Reuse the pinned source table and kernel replay path. Raw-pointer premises are
never discharged by a graph verdict. In particular the intentionally dangling
raw pointer pin is check-only, despite its upstream Legal graph expectation.
"""
import argparse
import json
import os
from pathlib import Path
import re
import shutil
import tempfile

import gate3_tail_delta as tail
import parser_group_delta as delta
import foreign_calls

UPSTREAM = "64fafeb841b24253921552b57ca0f31c03547455"
PREVIOUS = "b872a3f63bd669316a7b92c881af9e17ff0f144a"
OUTPUTS = {
    "calls_ih_t2_condition_then_write": "0 new",
    "calls_ih_t2_field_of_owner": "two:2 t",
    "calls_ih_t2_in_loop": "3",
    "calls_ih_t2_in_loop_push": "2 two:2",
    "calls_ih_t2_index_by_element": "two:2",
    "calls_ih_t2_name_lent": "two",
    "calls_ih_t2_other_list_wiped": "two0 1",
    "calls_ih_t2_text_len": "3",
    "calls_ih_t_elem_copy_then_move": "2",
    "calls_ih_t_elem_field_clone": "one",
    "calls_ih_t_elem_field_copy": "2",
    "calls_ih_t_elem_index_reads_list": "two:2",
    "calls_ih_t_elem_lent": "two:2",
    "calls_ih_t_elem_scalar": "5",
    "calls_ih_t_elem_then_wipe": "one:1 0 1",
    "calls_ih_t_elem_two_args": "3",
    "calls_rp_t_add_in_loop": "7",
    "calls_rp_t_free": "1",
    "calls_rp_t_null_tested": "7",
    "calls_rp_t_offset": "7",
    "calls_rp_t_param": "7",
    "calls_rp_t_pointer_to_pointer": "7",
    "calls_rp_t_pushed": "3",
    "calls_rp_t_read_then_move": "9",
    "calls_rp_t_twice": "14",
    "calls_rp_u_write": "1 3",
    "calls_strip_t_field": "bcdef",
    "calls_strip_t_if_is": "cdef",
    "calls_strip_t_in_loop": "bcdef",
    "calls_strip_t_is_some": "10 true",
    "calls_strip_t_len": "2",
    "calls_strip_t_literal_prefix": "c",
    "calls_strip_t_literal_receiver": "bc",
    "calls_strip_t_named_option": "cdef",
    "calls_strip_t_named_view": "",
    "calls_strip_t_none_wipes": "10",
    "calls_strip_t_owned_receiver": "cdef",
    "calls_strip_t_param_text": "bc",
    "calls_strip_t_rest_named": "cdef",
    "calls_strip_t_temporary_receiver": "cdef",
    "calls_strip_t_wiped_after": "cdef 10",
    "patterns_ig_t_or_guard_reads": "4\n103\n0",
    "patterns_ig_t_or_moves": "4\n3\n0",
    "patterns_ig_t_or_moves_both": "52",
    "patterns_ig_t_or_moves_guard": "7",
    "patterns_ig_t_or_moves_inbody": "2",
    "patterns_ig_t_or_moves_noreturn": "2",
    "patterns_ig_t_or_moves_second": "6\n3\n0",
    "patterns_ig_t_or_unused_binding": "4\n3\n0",
    "patterns_ig_t_never_arm": "10",
    "patterns_ig_t_never_first_arm": "10",
    "patterns_ig_t_never_named": "1",
    "patterns_ig_t_never_named_arm": "3",
    "patterns_ig_t_never_arg_moved": "3",
    "patterns_ig_t_never_mut_param_viewed": "abcdefghijklmnopqrstuvwxyz\n34",
    "scoped_nt_c_match_user": "abc long enough to be on the heap",
    "scoped_nt_c_match_strip": "bc long enough to be on the heap",
    "scoped_nt_c_if_user_owner": "abc long enough to be on the heap",
    "scoped_nt_c_if_strip_owner": "bc long enough to be on the heap",
    "scoped_nt_c_if_strip_lit": "bc",
}
OUTPUTS = {k: v + "\n" for k, v in OUTPUTS.items()}
CHECK_ONLY = {"calls_rp_ub_dangling_list": "deliberately invalid raw-pointer access"}


def compare_one(row, old, exe, prior):
    name, source, pin, func = row
    with tempfile.TemporaryDirectory(prefix="interpreter_pin_") as tmp:
        path = Path(tmp) / ("OgPin_" + name + ".and")
        path.write_text(source)
        new, details = delta.observation(exe, path, name, pin, func)
        if old:
            delta.require(old["source_sha256"] == new["source_sha256"] and old["pin"] == pin,
                          (name, "source/expectation drift"))
            changes = {k: [old[k], new[k]] for k in new if old[k] != new[k]}
            if not changes:
                return old, None
            new["scope"] = "changed_upstream"
            new["evidence"] = ("no_graph" if new["oc"] == "refused" else
                old["evidence"] if old["graph_sha256"] == new["graph_sha256"] else "not_replayed")
        else:
            changes = None
            new["scope"] = "new_upstream"
            new["evidence"] = "no_graph" if new["oc"] == "refused" else "not_replayed"
        previous, bd = delta.observation(prior, path, name, pin, func)
        if old:
            delta.require(all(previous[k] == old[k] for k in previous),
                          (name, "prior ledger does not reproduce", previous, old))
        record = dict(name=name, before=previous, after=new, changes=changes,
                      before_details=bd, after_details=details)
        if name in CHECK_ONLY:
            record["runtime_exclusion"] = CHECK_ONLY[name]
        elif pin.startswith("Legal") and new["source_check"] == "true":
            expected = OUTPUTS.get(name)
            if expected is None:
                expected = delta.transfer.PIN_CONTROLS.get(name, {}).get(
                    "interpreter_stdout", delta.transfer.LEGAL_RUNTIME.get(name))
            # Do not run a historical fixture newly affected by raw-pointer
            # lowering merely because its ownership graph says Legal.
            if old and ("every use of a raw pointer" in details["graph_diagnostic"] or
                        "raw-pointer" in (details["named_census"] or {}).get("detail", "")):
                record["runtime_exclusion"] = "historical raw-pointer premise not independently discharged"
            elif expected is None and old:
                record["runtime_exclusion"] = "changed historical pin lacks independently specified runtime output"
            else:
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


def census(args):
    old, before = tail.census_rows(args.census_before)
    new, after = tail.census_rows(args.census_after)
    prior = json.loads(Path(__file__).with_name("named_scoped_compiler_census.json").read_text())
    delta.require(before == prior["after"], "prior census hash or summary differs")
    def diff(a, b):
        return [dict(key=k[0], kind=k[1], fate=k[2], detail=k[3], count=n)
                for k, n in sorted((a-b).items())]
    removed, added = diff(old, new), diff(new, old)
    losses = [r for r in removed if r["fate"] == "valid" and r["detail"] == ""]
    report = dict(upstream=UPSTREAM, previous=PREVIOUS, before=before, after=after,
                  prior_hash_matches=True, prior_summary_matches=True, removed=removed,
                  added=added, closed_row_losses=losses, evidence="compiler_census_observation",
                  raw_pointer_rows=[line.split("\t")[1] for line in
                    args.census_after.read_text().splitlines()
                    if line.startswith("FOREIGN\t") and
                    "raw-pointer" in line.split("\t")[2].split(",")])
    args.evidence.write_text(json.dumps(report, indent=2)+"\n")
    print(before["summary"], after["summary"], "closed row losses: "+str(losses), sep="\n")


def foreign(args):
    # The upstream foreign tests intentionally include undefined accesses and
    # unlinked C symbols. They must never be interpreted or natively executed.
    src = (delta.ROOT / "stage0/tests/ownership_foreign.rs").read_text()
    match = re.search(r'fn a_use_of_a_raw_pointer_is_a_premise\(\) \{\s*let source = ("(?:[^"\\]|\\.)*");', src)
    cases = [("raw", json.loads(match.group(1)))]
    cases += [(n, json.loads(s)) for n, s in re.findall(r'\("(raw_(?:place|builtin)_[a-z_]+)", ("(?:[^"\\]|\\.)*")\)', src)]
    delta.require(len(cases) == 12, "foreign fixture count")
    exe = Path(os.environ["ANDC"]).resolve(strict=True)
    records = []
    graphs = []
    for name, source in cases:
        with tempfile.TemporaryDirectory(prefix="raw_premise_") as tmp:
            path = Path(tmp) / (name + ".and")
            path.write_text(source)
            record = dict(name=name, source_sha256=delta.digest(path.read_bytes()))
            for label, binary in (("before", args.before.resolve(strict=True)), ("after", exe)):
                c = delta.run(binary, path, "oc-census")
                o = delta.run(binary, path, "oc")
                delta.require(c.returncode == 0 and not c.stderr, (name, c.stderr))
                verdicts = re.findall(rb"main_rows result after = (true|false)\.", o.stdout)
                delta.require((o.returncode == 0 and len(verdicts) == 1) or
                              (o.returncode == 3 and not o.stdout and
                               o.stderr.startswith(b"not yet ported: ")), (name, o.stderr))
                if label == "after" and o.returncode == 0:
                    graphs.append((name, verdicts[0].decode(), o.stdout))
                record[label] = dict(census=c.stdout.decode(), census_stderr=c.stderr.decode(),
                    graph_exit=o.returncode, graph_verdict=verdicts[0].decode() if verdicts else None, graph_sha256=delta.digest(o.stdout) if o.stdout else None,
                    graph_diagnostic=o.stderr.decode())
            rows = {r[4].rsplit(":", 1)[-1]: (r[1], r[3]) for r in
                    (line.split("\t") for line in record["after"]["census"].splitlines()
                     if line.startswith("CENSUS\t"))}
            symbols = {r[1].rsplit(":", 1)[-1]: r[2] for r in
                       (line.split("\t") for line in record["after"]["census"].splitlines()
                        if line.startswith("FOREIGN\t"))}
            # Check actual premise strings below, without assuming a verdict
            # or pretending refused graphs are evidence of validity.
            if name == "raw":
                delta.require(record["after"]["graph_verdict"] == "true", (name, record))
                for key in ("first","moved","both","main"):
                    delta.require(rows[key] == ("valid","foreign") and "raw-pointer" in symbols[key].split(","), (name,rows))
                delta.require(rows["taken"] == ("valid","") and "taken" not in symbols, (name,rows))
                for key in ("both","main"):
                    delta.require(symbols[key] == "c_same,raw-pointer", (name,rows))
                delta.require("under premises about the foreign functions c_same\n" in record["after"]["graph_diagnostic"], (name, record))
                delta.require("under the premise that every use of a raw pointer is defined" in
                              record["after"]["graph_diagnostic"], (name,record))
            else:
                for key in ("f","main"):
                    delta.require(symbols[key] == "raw-pointer", (name,rows))
            # Independently reconstruct transitive premise sets from shard
            # edges and compare the serialized census, including refused rows.
            expected = {k: (*rows[k], symbols.get(k, "")) for k in rows}
            foreign_calls.verify_reach(exe, path, expected)
            record["shard_reachability"] = "independent_fixed_point_1_2_3_shards"
            record["evidence"] = "compiler_observation_only"
            records.append(record)
    if args.replay_foreign:
        delta.require(shutil.which("rocq") and shutil.which("lean"), "kernel replay unavailable")
        cwd = Path.cwd()
        with tempfile.TemporaryDirectory(prefix="raw_graph_replay_") as tmp:
            try:
                os.chdir(tmp)
                foreign_calls.replay(graphs)
            finally:
                os.chdir(cwd)
        for record in records:
            if record["after"]["graph_verdict"] is not None:
                record["evidence"] = "conditional_kernel_replay"
    args.evidence.write_text(json.dumps(dict(upstream=UPSTREAM,previous=PREVIOUS,
        cases=records, runtime="not executed", solver_credit="none"),indent=2)+"\n")
    print("raw-pointer premise controls:",len(records))


def main():
    p = argparse.ArgumentParser(description=__doc__)
    for arg in ("before","prior-ledger","ledger","evidence","replay","reuse-focused",
                "census-before","census-after"):
        p.add_argument("--"+arg,type=Path)
    p.add_argument("--new-only",action="store_true")
    p.add_argument("--foreign",action="store_true")
    p.add_argument("--replay-foreign",action="store_true")
    p.add_argument("--jobs",type=int,default=6)
    args=p.parse_args()
    if args.replay_foreign and not args.foreign:
        p.error("--replay-foreign requires --foreign")
    tail.UPSTREAM,tail.PREVIOUS = UPSTREAM,PREVIOUS
    tail.OUTPUTS = OUTPUTS | CHECK_ONLY
    tail.compare_one = compare_one
    if args.replay:
        tail.replay(args)
    elif args.census_before:
        census(args)
    elif args.foreign:
        foreign(args)
    else:
        tail.pin_delta(args)


if __name__ == "__main__":
    main()
