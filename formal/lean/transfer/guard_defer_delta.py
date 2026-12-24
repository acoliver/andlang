"""Observe 548d53f1 defer jump/failed-guard delta; no compiler verdict proof credit."""
import argparse
import concurrent.futures
import json
import os
from pathlib import Path
import re
import subprocess
import tempfile

import gate3_tail_delta as tail
import parser_group_delta as delta
import trait_view_delta as trait
import ownership_mir as mir

UPSTREAM = "548d53f1af81359353168e6f94bf81409e660055"
PREVIOUS = "0adee6dbccc926467edcfb0850b57ed7faa79843"
BASE = "6e4a5b296708aba71b83941e6652872fc13c8a34"
FIXTURE = "stage0/tests/ownership_mir.rs"
LEGAL = {"defer_jump_break_good": "1\n", "defer_jump_cont_good": "",
         "defer_jump_outer_good": "a\na\na\n"}
BAD = {"defer_jump_guard_bad", "defer_jump_move_break_bad",
       "defer_jump_move_cont_bad", "defer_jump_read_moved_bad"}
CONFORMANCE = {
    "up_defer_assigns_before_jump": ("tests/run/own/defer_assigns_before_jump.and", True),
    "up_match_guard_assigns": ("tests/run/own/match_guard_assigns.and", True),
    "up_defer_move_before_jump": ("tests/compile_fail/own/defer_move_before_jump.and", False),
    "up_match_guard_move": ("tests/compile_fail/own/match_guard_move.and", False),
}
# Retain the three removed upstream refusal strings as controls: the same
# sources must be reconsidered, rather than erased with their old test names.
RETIRED = {"defer_ref_jump_break", "defer_ref_jump_cont", "defer_ref_loop_break_bad"}

def observe(binary, path, legal=False):
    c = delta.run(binary, path, "check")
    o = delta.run(binary, path, "oc")
    m = re.search(rb"main_rows result after = (true|false)\.", o.stdout)
    err = o.stderr.decode().strip()
    record = dict(check_status=c.returncode, check_diagnostic=c.stderr.decode().strip(),
                  oc_status=o.returncode, graph_sha256=delta.digest(o.stdout) if o.stdout else None,
                  verdict=m.group(1).decode() if m else None, diagnostic=err)
    if m and m.group(1)==b"false":
        loc = re.search(r"rejected at PC (\d+) \(function (\d+)\)", err)
        if loc:
            pc, fn = map(int,loc.groups())
            record["location"] = [fn,pc]
            record["operation"] = o.stdout.decode().split("List.nth_error [")[1].splitlines()[pc+1].strip()
    if legal and c.returncode == 0:
        p = delta.run(binary,path,"interp")
        record["interpreter"] = dict(status=p.returncode,stdout=p.stdout.decode(),stderr=p.stderr.decode())
    return record

def mir_delta(a):
    exe = Path(os.environ["ANDC"]).resolve(strict=True)
    old = a.before.resolve(strict=True)
    raw = subprocess.check_output(["git","show",f"{BASE}:formal/lean/transfer/ownership_mir_cases.json"],cwd=delta.ROOT)
    data = json.loads(raw)
    prior = data["cases"].copy()
    fixture = (delta.ROOT/FIXTURE).read_bytes()
    strings = {n:json.loads(s) for n,s in re.findall(r'\("([a-z0-9_]+)", ("(?:[^"\\]|\\.)*")\)', fixture.decode())}
    additions = {n:dict(source=strings[n],check=n in LEGAL,want="true" if n in LEGAL else "false",
                         **({"interpreter_stdout":LEGAL[n]} if n in LEGAL else {}))
                 for n in sorted(set(LEGAL)|BAD)}
    for n,(p,legal) in CONFORMANCE.items():
        additions[n] = dict(path=p,check=legal)
        if legal:
            additions[n]["interpreter_stdout"]=(delta.ROOT/p).with_suffix(".out").read_text()
    # Compare identical source and module identities. Comments in source paths
    # are not removed. Never run any rejected or historically invalid fixture.
    all_cases = {**prior,**additions}
    if a.focused:
        all_cases = {n:e for n,e in all_cases.items() if n in additions or n in RETIRED or n=="ic_guard_move_bad"}
    def one(item):
        n,e = item
        src = e.get("source") if "source" in e else (delta.ROOT/e["path"]).read_text()
        legal = (n in LEGAL or n in CONFORMANCE and CONFORMANCE[n][1]
                 or n in {"defer_ref_jump_break","defer_ref_jump_cont"})
        with tempfile.TemporaryDirectory(prefix="guard_defer_") as tmp:
            path=Path(tmp)/("OgOc_"+n+".and")
            path.write_text(src)
            b=observe(old,path,legal)
            z=observe(exe,path,legal)
        return n,dict(source_sha256=delta.digest(src.encode()),before=b,after=z)
    with concurrent.futures.ThreadPoolExecutor(max_workers=a.jobs) as pool:
        results=dict(pool.map(one,all_cases.items()))
    changes={n:v for n,v in results.items() if n not in prior or v["before"]!=v["after"]}
    # Generate candidate fixture expectations only. Exact-site proofs remain
    # pending until ownership_mir.py runs both kernels. A diagnostic is not a
    # proof that this is the only rejected site.
    blockers=[]
    for n,v in changes.items():
        e=all_cases[n]; z=v["after"]; b=v["before"]
        legal=e.get("check") if n in additions else None
        if n in RETIRED:
            legal=n!="defer_ref_loop_break_bad"
        if n=="ic_guard_move_bad":
            legal=False
        if legal is not None and (z["check_status"]==0)!=legal:
            blockers.append([n,"source admission differs from upstream obligation"])
        want=z["verdict"] if z["oc_status"]==0 else "3" if z["oc_status"]==3 else None
        if want not in {"true","false","3"}:
            blockers.append([n,"no usable graph/refusal",want])
            continue
        if n in additions and n not in CONFORMANCE and e["want"]!=want:
            blockers.append([n,"unexpected upstream verdict",e["want"],want])
        if n in prior and n not in RETIRED and e["want"]!=want:
            blockers.append([n,"changed historical expectation requires review",e["want"],want])
            continue
        if n in CONFORMANCE and want=="true" and not legal:
            blockers.append([n,"rejected source accepted in graph"])
            continue
        if n in CONFORMANCE and legal and want!="true":
            # Keep graphless legal controls in the refusal manifest, never
            # give them graph credit. Their runtime is checked in this runner.
            expected=e.pop("interpreter_stdout")
            if want!="3" or z.get("interpreter")!=dict(status=0,stdout=expected,stderr=""):
                blockers.append([n,"legal conformance graph/runtime unresolved",z])
                continue
        e["want"]=want
        if legal is not None: e["check"]=legal
        if want=="3":
            e["diagnostic"]=z["diagnostic"]
        else:
            e.pop("diagnostic",None)
        if want=="false":
            if "location" not in z:
                blockers.append([n,"missing diagnostic location"])
                continue
            if "second_pc" in e and (e.get("location")!=z["location"]):
                blockers.append([n,"multi-site rejection changed; requires fresh replay"])
                continue
            if "node_contains" in e and e["node_contains"] not in z["operation"]:
                blockers.append([n,"existing rejection operation constraint changed"])
                continue
            e["location"],e["operation"]=z["location"],z["operation"]
        if n in RETIRED and legal:
            expected="1\n" if n.endswith("break") else ""
            if z.get("interpreter")!=dict(status=0,stdout=expected,stderr=""):
                blockers.append([n,"retained legal refusal interpreter mismatch",z.get("interpreter")])
            if want=="true": e["interpreter_stdout"]=expected
        if want=="true":
            if n in additions or n in RETIRED:
                if z.get("interpreter")!=dict(status=0,stdout=e["interpreter_stdout"],stderr=""):
                    blockers.append([n,"interpreter mismatch",z.get("interpreter")])
        data["cases"][n]=e
    # Do not publish a candidate with unexpected regressions. Retain the
    # previous manifest and record any outstanding changed identities explicitly.
    report=dict(upstream=UPSTREAM,previous=PREVIOUS,prior_manifest_sha256=delta.digest(raw),
                new_fixture_sha256=delta.digest(fixture),prior_count=len(prior),
                compared=len(all_cases),changed=changes,blockers=blockers,
                evidence="compiler diagnostics and graph identities only; independent exact-site replay pending")
    a.evidence.write_text(json.dumps(report,indent=2)+"\n")
    if a.candidate:
        data["fixture_sha256"]=delta.digest(fixture)
        a.candidate.write_text(json.dumps(data,indent=2)+"\n")
    print("MIR",len(all_cases),"compared",len(changes),"changed/new; blockers",blockers,flush=True)

def main():
    p=argparse.ArgumentParser(description=__doc__)
    for n in ("before","prior-ledger","ledger","evidence","candidate","replay"):
        p.add_argument("--"+n,type=Path)
    p.add_argument("--jobs",type=int,default=6)
    p.add_argument("--mir",action="store_true")
    p.add_argument("--focused",action="store_true")
    p.add_argument("--reuse-focused",type=Path)
    p.add_argument("--new-only",action="store_true")
    a=p.parse_args()
    if a.mir: mir_delta(a)
    elif a.replay:
        trait.UPSTREAM,trait.PREVIOUS=UPSTREAM,PREVIOUS
        trait.replay(a)
    else:
        tail.UPSTREAM,tail.PREVIOUS=UPSTREAM,PREVIOUS
        tail.OUTPUTS={}
        tail.pin_delta(a)

if __name__=="__main__": main()
