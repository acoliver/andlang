"""Observe the map-key formatting leaf delta at upstream 0adee6db.

Only new/changed graph identities need new kernel replay; never execute an
Illegal or IllegalHole fixture even if the source checker admits it.
"""
import argparse
import json
import os
import re
import subprocess
import tempfile
from pathlib import Path

import parser_group_delta as delta
import gate3_tail_delta as tail
import scoped_tail_delta as scoped
import trait_view_delta as trait
import ownership_mir as mir

UPSTREAM = "0adee6dbccc926467edcfb0850b57ed7faa79843"
PREVIOUS = "4d3cb9c10f4a3f791905e1031fca86b1c50c5efb"
OUTPUTS = {"loops_t_format_key_then_wipe":
           'Pt { name: "first value long enough to be on the heap", y: 2 } 1\n'}

def census(args):
    old,before=tail.census_rows(args.census_before)
    new,after=tail.census_rows(args.census_after)
    expected=json.loads(Path(__file__).with_name("supertrait_census_evidence.json").read_text())["after"]
    delta.require(before==expected,"prior census drift")
    def changes(a,b):
        return [dict(key=k[0],kind=k[1],fate=k[2],detail=k[3],count=n)
                for k,n in sorted((a-b).items())]
    removed,added=changes(old,new),changes(new,old)
    report=dict(upstream=UPSTREAM,previous=PREVIOUS,before=before,after=after,
                removed=removed,added=added,
                closed_row_losses=[r for r in removed if r["fate"]=="valid" and not r["detail"]],
                evidence="compiler census observation, not proof")
    args.evidence.write_text(json.dumps(report,indent=2)+"\n")
    print(before,after,flush=True)

def enum_control(args):
    exe=Path(os.environ["ANDC"]).resolve(strict=True)
    prior=args.before.resolve(strict=True)
    case=json.loads(mir.MANIFEST.read_text())["cases"]["map_enum_key_format"]
    with tempfile.TemporaryDirectory(prefix="map_enum_key_") as tmp:
        path=Path(tmp)/"OgOc_map_enum_key_format.and"
        path.write_text(case["source"])
        def observe(binary):
            check=trait.result(binary,path,"check")
            out=delta.run(binary,path,"oc")
            m=re.search(rb"main_rows result after = (true|false)\.",out.stdout)
            return dict(check=check,oc_status=out.returncode,
                        graph_sha256=delta.digest(out.stdout) if out.stdout else None,
                        verdict=m.group(1).decode() if m else None,diagnostic=out.stderr.decode(),
                        interpreter=trait.result(binary,path,"interp") if check["status"] == 0 else None,
                        census=trait.result(binary,path,"oc-census"))
        before,after=observe(prior),observe(exe)
    want=dict(status=0,stdout=case["interpreter_stdout"],stderr="")
    passed=(before["check"]["status"]==after["check"]["status"]==0
            and before["oc_status"]==after["oc_status"]==0
            and before["verdict"]=="false" and after["verdict"]=="true"
            and before["interpreter"]==after["interpreter"]==want
            and not after["diagnostic"])
    report=dict(upstream=UPSTREAM,previous=PREVIOUS,
                source_sha256=delta.digest(case["source"].encode()),expected=case["interpreter_stdout"],
                before=before,after=after,passed=passed,
                evidence="compiler graph observation and legal interpreter only; kernel replay pending")
    args.evidence.write_text(json.dumps(report,indent=2)+"\n")
    print("enum key",passed,after["graph_sha256"],flush=True)
    if not passed: raise SystemExit(1)

def main():
    p=argparse.ArgumentParser(description=__doc__)
    for name in ("before","prior-ledger","ledger","evidence","census-before","census-after","replay","reuse-focused"):
        p.add_argument("--"+name,type=Path)
    p.add_argument("--jobs",type=int,default=6)
    p.add_argument("--new-only",action="store_true")
    p.add_argument("--mir-delta",action="store_true")
    p.add_argument("--enum-control",action="store_true")
    a=p.parse_args()
    if a.enum_control:
        enum_control(a)
    elif a.mir_delta:
        scoped.UPSTREAM,scoped.PREVIOUS=UPSTREAM,PREVIOUS
        # Compare the exact previous manifest, not the new enum case.
        manifest=subprocess.check_output(["git","show",
            "5eebe0fc44e93b3bee2932253e42004de8c37cf7:formal/lean/transfer/ownership_mir_cases.json"],
            cwd=delta.ROOT)
        with tempfile.TemporaryDirectory(prefix="map_key_prior_manifest_") as tmp:
            mir.MANIFEST=Path(tmp)/"ownership_mir_cases.json"
            mir.MANIFEST.write_bytes(manifest)
            scoped.mir_delta(a)
    elif a.census_before:
        census(a)
    elif a.replay:
        trait.UPSTREAM,trait.PREVIOUS=UPSTREAM,PREVIOUS
        trait.replay(a)
    else:
        tail.UPSTREAM,tail.PREVIOUS=UPSTREAM,PREVIOUS
        tail.OUTPUTS=OUTPUTS
        tail.pin_delta(a)

if __name__=="__main__":
    main()
