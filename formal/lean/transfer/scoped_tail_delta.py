"""Observe the new scoped tuple, pure guard and text-array ownership delta.

Keep the source checker, emitted graph, interpreter outcomes and proof status
distinct. Reuse the prior ledger only for byte-identical graphs; no historical
backfill or execution of illegal cases. Three explicitly reviewed upstream pin
promotions preserve identical fixture text.
"""
import argparse
import concurrent.futures
import re
import json
import os
from pathlib import Path
import tempfile

import gate3_tail_delta as tail
import parser_group_delta as delta

UPSTREAM = "7108dd2be1c35cd005ceff9c1887da3c35cb0fc1"
PREVIOUS = "13416283b67e20cc91424f33af8a020f74463c83"
A = "first value long enough to be on the heap"
B = "second value long enough to be on the heap"
C = "a text long enough to be on the heap"
D = "first value long enough"
E = "other value long enough"
# Derived from source literals, loop counts and return expressions, not from
# the compiler's observed result. The overflow guard is an intentional trap.
OUTPUTS = {
    "calls_tb_t_arr_held": f"[{A}] 1\n[x] 1\n1 {A}",
    "calls_tb_t_arr_places": f"[{A}] 1\n[x] 1\n[{B}] 1\n1 {A}",
    "calls_tb_t_arr_temps": f"[{A}] 1\n[t{len(A)}] 1\n[{B}] 1\n1",
    "calls_tb_t_arr_then_wiped": f"[{A}] 1\n[{B}] 1\n1 2 zz",
    "calls_tb_t_array_slice_arg": f"[{A}] 0\n[lit] 0\n1",
    "loops_ta_t_direct_empty": "5",
    "loops_ta_t_direct_loop": "5",
    "loops_ta_t_direct_named": "5",
    "loops_ta_t_direct_nested": "20",
    "loops_ta_t_direct_owned_copy": "abcde\n5",
    "loops_ta_t_direct_returned": "cde",
    "loops_ta_t_loop_literal_array": f"{D}\n{E}\n1",
    "loops_ta_t_param_loop": "5",
    "loops_ta_t_param_loop_break": "3",
    "loops_ta_t_param_loop_nested": "20",
    "loops_ta_t_param_loop_other_wiped": "7",
    "loops_ta_t_param_loop_twice": "10",
    "loops_ta_t_param_item_named": "5",
    "loops_ta_t_param_item_returned": "cde",
    "loops_ta_t_param_item_kept": "cde\n3",
    "loops_tl_t_loop_break": f"[{A}]\n{len(A)} 2",
    "loops_tl_t_loop_held": f"[{A}]\n[{B}]\n{len(A)+len(B)}",
    "loops_tl_t_loop_places": f"[{A}]\n[x]\n[{B}]\n{len(A)+1+len(B)} 2",
    "patterns_pg_g_arm_wipes": "2",
    "patterns_pg_g_changes_flag": "3",
    "patterns_pg_g_compare": "2",
    "patterns_pg_g_flag": "2",
    "patterns_pg_g_wild_pure": "2",
    "patterns_po_l_pure_all": f"2 {A}",
    "patterns_po_l_pure_arm_moves": "41",
    "patterns_po_l_pure_arm_wipes": "1 zz",
    "patterns_po_l_loop_wipes": "1 zz\n3 zz\n1 zz",
    "patterns_po_l_temp_owner": "1 zz",
    "patterns_po_l_struct_owner_replaced": "2 other",
    "patterns_po_l_guard_overflow": "",
    "scoped_ln_t_loop_fresh": D,
    "scoped_ln_t_match_then_clear": D,
    "scoped_ln_t_other_field": D,
    "scoped_r5_t_field_panic": "19",
    "scoped_r5_t_index_panic": "19",
    "scoped_r5_t_ref_panic": "19",
    "scoped_r5_t_ref_call": "19",
    "scoped_r5_t_ref_call_mut": "19",
    "scoped_r5_t_ref_call_two": "30",
    "scoped_r5_t_arm_effect": "43\n14",
    "scoped_r5_t_early_return": "19 0",
    "scoped_r5_t_nested": "46",
    "scoped_r5_t_owned_part": "19",
    "scoped_r5_t_ref_in_block_used_inside": "19",
    "scoped_r5_t_text": f"{C}\nnone\n{len(C)+6} 4",
    "scoped_r5_t_two_arms": "19",
    "scoped_r5_t_two_refs_same_loop": "37",
    "scoped_r6_t_both_self": "nn",
    "scoped_r6_t_text_chosen": "ab",
}
PANICS = {"patterns_po_l_guard_overflow": "attempt to add with overflow"}
OUTPUTS = {k: (v if k in PANICS else v+"\n") for k,v in OUTPUTS.items()}
PROMOTED = {
    "scoped_of_t_crossed": D+"\n"+E+"\n",
    "scoped_of_t_wipe_and_leave": D+"\n",
    "scoped_of_t_loop_break": D+"\n",
}


def compare_one(row, old, exe, prior):
    name, source, pin, func = row
    with tempfile.TemporaryDirectory(prefix="scoped_tail_pin_") as tmp:
        path = Path(tmp) / ("OgPin_" + name + ".and")
        path.write_text(source)
        new, details = delta.observation(exe, path, name, pin, func)
        if old:
            delta.require(old["source_sha256"] == new["source_sha256"], (name, "source drift"))
            if name in PROMOTED:
                delta.require(old["pin"] == "LegalPending" and pin == "Legal",
                              (name, "promotion drift"))
            else:
                delta.require(old["pin"] == pin, (name, "pin drift"))
            changes = {k:[old[k],new[k]] for k in new if old[k] != new[k]}
            if not changes:
                return old, None
            new["scope"] = "changed_upstream"
            new["evidence"] = ("no_graph" if new["oc"] == "refused" else
                old["evidence"] if old["graph_sha256"] == new["graph_sha256"] else "not_replayed")
        else:
            changes = None
            new["scope"] = "new_upstream"
            new["evidence"] = "no_graph" if new["oc"] == "refused" else "not_replayed"
        previous, bd = delta.observation(prior, path, name, old["pin"] if old else pin, func)
        if old:
            delta.require(all(previous[k] == old[k] for k in previous),
                          (name, "prior ledger does not reproduce", previous, old))
        rec = dict(name=name, before=previous, after=new, changes=changes,
                   before_details=bd, after_details=details)
        # Only new legal cases and reviewed promoted fixtures run. Old
        # affected graphs are inventoried, not executed as historical tests.
        expected = OUTPUTS.get(name, PROMOTED.get(name))
        if expected is not None and pin.startswith("Legal"):
            runtime = {}
            for label,binary,obs in (("before", prior, previous), ("after", exe, new)):
                if obs["source_check"] != "true":
                    runtime[label] = dict(status="source_refused")
                else:
                    p = delta.run(binary, path, "interp")
                    runtime[label] = dict(status=p.returncode, stdout=p.stdout.decode(),
                                          stderr=p.stderr.decode())
            rec["interpreter"] = dict(expected=expected, panic=PANICS.get(name), **runtime)
        return new, rec


def runtime_summary(records):
    passed, panics, unsupported, mismatches, before_mismatches = [], [], [], [], []
    for rec in records:
        r = rec.get("interpreter")
        if not r:
            continue
        def matches(x):
            return (x.get("status") == (101 if r["panic"] else 0) and
                    x.get("stdout") == r["expected"] and
                    (r["panic"] in x.get("stderr","") if r["panic"] else not x.get("stderr")))
        if not matches(r["before"]):
            before_mismatches.append(rec["name"])
        a = r["after"]
        if matches(a):
            (panics if r["panic"] else passed).append(rec["name"])
        elif a["status"] == 3 and a.get("stderr","").startswith("not yet ported: ") and not a.get("stdout"):
            unsupported.append(rec["name"])
        elif a["status"] == "source_refused" and rec["after"]["pin"] == "LegalPending":
            unsupported.append(rec["name"])
        else:
            mismatches.append(rec["name"])
    return dict(passed=len(passed), expected_panics=panics, unsupported=unsupported,
                mismatches=mismatches, prior_nonmatching=before_mismatches)


def census(args):
    from collections import Counter
    old,before=tail.census_rows(args.census_before)
    new,after=tail.census_rows(args.census_after)
    prior=json.loads(Path(__file__).with_name("interpreter_group_compiler_census.json").read_text())
    delta.require(before == prior["after"], "prior census does not reproduce")
    def changes(a,b):
        return [dict(key=k[0],kind=k[1],fate=k[2],detail=k[3],count=n)
                for k,n in sorted((a-b).items())]
    removed,added=changes(old,new),changes(new,old)
    lost=[r for r in removed if r["fate"]=="valid" and r["detail"]==""]
    args.evidence.write_text(json.dumps(dict(upstream=UPSTREAM,previous=PREVIOUS,
        before=before,after=after,removed=removed,added=added,closed_row_losses=lost,
        evidence="compiler_census_observation"),indent=2)+"\n")
    print(before["summary"],after["summary"],"closed row losses:",len(lost),sep="\n")


def mir_delta(args):
    # Compare the existing manifest read-only; the topic owns historical
    # proof backfill and its manifest corrections. Never execute illegal pins.
    import ownership_mir as mir
    manifest = mir.MANIFEST.read_bytes()
    data = json.loads(manifest)
    exe = Path(os.environ["ANDC"]).resolve(strict=True)
    prior = args.before.resolve(strict=True)
    def observe(binary, path):
        out = mir.compiler_run(binary, "oc", path)
        m = re.search(rb"main_rows result after = (true|false)\.", out.stdout)
        return dict(code=out.returncode,
                    sha256=delta.digest(out.stdout) if out.stdout else None,
                    verdict=m.group(1).decode() if m else None,
                    diagnostic=out.stderr.decode().strip())
    def one(item):
        name, row = item
        src = row["source"] if "source" in row else (mir.ROOT / row["path"]).read_text()
        with tempfile.TemporaryDirectory(prefix="scoped_tail_mir_") as tmp:
            path = Path(tmp) / ("OgOc_" + name + ".and")
            path.write_text(src)
            before, after = observe(prior, path), observe(exe, path)
        if before != after:
            return dict(name=name, source_sha256=delta.digest(src.encode()),
                        want=row["want"], before=before, after=after)
    with concurrent.futures.ThreadPoolExecutor(max_workers=args.jobs) as pool:
        changes = [r for r in pool.map(one, data["cases"].items()) if r]
    args.evidence.write_text(json.dumps(dict(upstream=UPSTREAM, previous=PREVIOUS,
        manifest_sha256=delta.digest(manifest),
        compiler_pair=dict(before=delta.digest(prior.read_bytes()),
                           after=delta.digest(exe.read_bytes())),
        count=len(data["cases"]), changed=changes,
        evidence="compiler observation only; not kernel replay"), indent=2)+"\n")
    print("MIR", len(data["cases"]), "observed;", len(changes), "changed")



def main():
    parser=argparse.ArgumentParser(description=__doc__)
    for arg in ("before","prior-ledger","ledger","evidence","replay","reuse-focused",
                "census-before","census-after"):
        parser.add_argument("--"+arg,type=Path)
    parser.add_argument("--new-only",action="store_true")
    parser.add_argument("--mir-delta",action="store_true")
    parser.add_argument("--jobs",type=int,default=6)
    args=parser.parse_args()
    tail.UPSTREAM,tail.PREVIOUS=UPSTREAM,PREVIOUS
    tail.OUTPUTS=OUTPUTS
    tail.compare_one,tail.runtime_summary=compare_one,runtime_summary
    if args.replay:
        tail.replay(args)
    elif args.census_before:
        census(args)
    elif args.mir_delta:
        mir_delta(args)
    else:
        tail.pin_delta(args)


if __name__ == "__main__":
    main()
