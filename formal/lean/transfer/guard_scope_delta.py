"""Observe upstream 962e60f2 guard-local move boundary, not a proof.

Reclassify only explicit upstream changed pins. Preserve old bit-identical
observations; never execute illegal fixtures. Exact graph replay is separate.
"""
import argparse
from collections import Counter
import concurrent.futures
import csv
import json
import os
from pathlib import Path
import subprocess
import tempfile

import parser_group_delta as delta

UPSTREAM = "962e60f2de906ba0fadb176be4003af67ba5e5f6"
PREVIOUS = "548d53f1af81359353168e6f94bf81409e660055"
BASE = "8dc65aa8c13576d6323319418c742a9a9b787fe7"
RECLASSIFIED = {
    "ownership_rules_b15_f_guard_move": "IllegalHole",
    "ownership_rules_b15_f_guard_move_nested": "IllegalHole",
    "patterns_sl_guard_takes_local": "IllegalHole",
    "patterns_ig_f_or_guard_moves": "IllegalUnbuiltHole",
    "patterns_ig_f_or_moves_guard": "IllegalUnbuiltHole",
    "patterns_pg_g_moves": "IllegalUnbuiltHole",
}
X = "old string long enough to require a heap allocation"
OUTPUTS = {
    "patterns_gm_t_own_local": "",
    "patterns_gm_t_body_moves": "",
    "patterns_gm_t_defer_own_local": f"eat {X}\n{X}\n",
    "patterns_gm_t_defer_outside": f"eat {X}\n",
    "patterns_gm_t_closure_own_local": "local to check\nnext\n",
}

def compare(row, old, before, after):
    name, source, pin, func = row
    with tempfile.TemporaryDirectory(prefix="guard_scope_pin_") as tmp:
        path = Path(tmp) / ("OgPin_" + name + ".and")
        path.write_text(source)
        obs, detail = delta.observation(after, path, name, pin, func)
        if old:
            delta.require(old["source_sha256"] == obs["source_sha256"], (name, "unexpected changed source"))
            delta.require(old["pin"] == RECLASSIFIED.get(name, pin), (name, "unexpected policy drift"))
            if all(old[k] == v for k,v in obs.items()):
                return old,None
        prev, prev_detail = delta.observation(before, path, name, old["pin"] if old else pin, func)
        if old:
            delta.require(all(old[k] == v for k,v in prev.items()), (name, "prior ledger differs", prev, old))
        obs["scope"] = "changed_upstream" if old else "new_upstream"
        obs["evidence"] = ("no_graph" if obs["graph_sha256"] == "-" else
                           old["evidence"] if old and old["graph_sha256"] == obs["graph_sha256"]
                           else "not_replayed")
        rec = dict(name=name,before=prev,after=obs,before_details=prev_detail,after_details=detail)
        if name in OUTPUTS:
            delta.require(pin == "Legal" and obs["source_check"] == "true", (name,obs))
            p = delta.run(after,path,"interp")
            rec["interpreter"] = dict(expected=OUTPUTS[name], status=p.returncode,stdout=p.stdout.decode(),stderr=p.stderr.decode())
        return obs,rec

def pins(a):
    after = Path(os.environ["ANDC"]).resolve(strict=True)
    before = a.before.resolve(strict=True)
    with a.prior_ledger.open() as f:
        r=csv.DictReader(f,delimiter="\t"); columns=r.fieldnames; old={x["name"]:x for x in r}
    rows=list(delta.transfer.collect())
    names={r[0] for r in rows}
    delta.require(len(rows)==len(names) and set(old)<=names, "pin set drift")
    delta.require({n for n,s,p,f in rows if n in old and p!=old[n]["pin"]}==set(RECLASSIFIED),"policy delta drift")
    delta.require({n for n,s,p,f in rows if n not in old and p.startswith("Legal")}==set(OUTPUTS),"legal delta drift")
    if a.focused: rows=[r for r in rows if r[0] not in old or r[0] in RECLASSIFIED]
    records=[]; observed={}
    with concurrent.futures.ThreadPoolExecutor(max_workers=a.jobs) as pool:
        for obs,rec in pool.map(lambda r:compare(r,old.get(r[0]),before,after),rows):
            observed[obs["name"]]=obs
            if rec: records.append(rec)
    blockers=[n for n,r in observed.items() if r["upstream"]=="mismatch" or r["oc"]=="true" and r["source_check"]!="true"]
    runtime=[r["name"] for r in records if "interpreter" in r and (r["interpreter"]["status"]!=0 or r["interpreter"]["stderr"] or r["interpreter"]["stdout"]!=r["interpreter"]["expected"])]
    with a.ledger.open("w") as f:
        w=csv.DictWriter(f,fieldnames=columns,delimiter="\t",lineterminator="\n");w.writeheader()
        # Keep old row order to avoid unrelated historical ledger churn.
        order = [n for n in old if n in observed] + [n for n in observed if n not in old]
        w.writerows(observed[n] for n in order)
    a.evidence.write_text(json.dumps(dict(upstream=UPSTREAM,previous=PREVIOUS,
        before_sha256=delta.digest(before.read_bytes()),after_sha256=delta.digest(after.read_bytes()),
        compared=len(rows),counts=dict(Counter(r["upstream"] for r in observed.values())),
        new=sum(n not in old for n in observed),changed=sum(r["name"] in old for r in records),
        blockers=blockers,runtime_mismatches=runtime,evidence=records,
        note="compiler observation only; new/changed graph replay pending"),indent=2)+"\n")
    print(len(rows),"pins",Counter(r["upstream"] for r in observed.values()),"changed/new",len(records),
          "blockers",blockers,"runtime mismatches",runtime,flush=True)
    if blockers or runtime:
        raise SystemExit(1)

if __name__=="__main__":
    p=argparse.ArgumentParser(description=__doc__)
    for x in ("before","prior-ledger","ledger","evidence"):
        p.add_argument("--"+x,type=Path,required=True)
    p.add_argument("--jobs",type=int,default=6)
    p.add_argument("--focused",action="store_true")
    pins(p.parse_args())
