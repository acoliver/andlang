"""Observe only the trait-signature, saturating scalar and view-lifetime delta.

New and changed emitted graphs require independent kernel replay; this scan
only records their identities. Run legal fixtures in the actual interpreter
against manually reviewed outputs. Never execute illegal source.
"""
import argparse
from collections import Counter
import concurrent.futures
import csv
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile

import parser_group_delta as delta
import gate3_tail_delta as tail

UPSTREAM = "37b5758e7f4843505c7aeb4b249e70936711b751"
PREVIOUS = "d2b34be82f793e0b2931e639c1f4edadfb627fd3"
A = "abcdefghijklmnopqrstuvwxyz0123456789"
B = "a long enough text to be on the heap"
Q = "Q" * 44
Z = "z" * 52
Z48 = "z" * 48
Z36 = "z" * 36
RETIRED = {"ownership_elements_trait_mode", "ownership_elements_elem_trait_mode"}
OUTPUTS = {
    "ownership_elements_trait_mut_receiver": "2 a",
    "ownership_elements_trait_shared_receiver_under_view": "1 a",
    "calls_t_saturating_scalars": "10 abcdef",
    "text_ts_t_store_in_branch": A,
    "text_ts_t_index_before_view": Q,
    "text_ts_t_match_store": A,
    "text_ts_t_read_in_defer": A+"\n"+A,
    "text_ts_t_array_in_loop": A+"\n"+Q,
    "text_ts_t_repeat": A,
    "text_ts_t_element_argument": A+"\n36",
    "text_ts_t_len_branch": B+"\n"+Z,
    "text_li_t_in_loop": A+"\n"+Q,
    "text_li_t_insert": A+"\n"+Q,
    "text_li_t_new_only": "0",
    "text_li_t_push_branch": A+"\n"+Q,
    "text_li_t_push_len": "2 bc\n0",
    "text_li_t_push_static": "x",
    "text_li_t_push_view": B+"\n"+B+Z48,
    "text_li_t_sort_before": A+"\n"+Q,
    "text_li_t_store_view": B+"\n"+B+Z48,
    "views_dv_t_const": "d\n"+B+"\n"+Z,
    "views_dv_t_defer_reads": B+"\n"+B,
    "views_dv_t_other_wiped": B+"\n"+Z,
    "views_dv_t_var": "d\n"+B,
    "views_dv_t_store": "d\n"+B,
    "views_dv_t_static": "fixed\n"+Z,
    "views_dv_t_branch": "d\n"+B,
    "views_mv_t_copied": B,
    "views_mv_t_early_return": B,
    "views_mv_t_else_if": B+"\n"+Z,
    "views_mv_t_if": B+"\n"+Z,
    "views_mv_t_lent": B,
    "views_mv_t_loop": "none\n"+Z+"\n"+Z,
    "views_mv_t_match": B+"\n"+Z,
    "views_mv_t_param": B+"\nparam",
    "views_mv_t_text_first": B+"\n"+Z,
    "views_rd_t_local_wiped": A,
    "views_rd_t_no_defer": A,
    "views_rd_t_other_field": "a"*32,
    "views_rd_t_reads": "36\n"+A,
    "views_rd_t_shared": "d\n"+A,
    "views_rd_t_shared_return": "d\n"+A,
    "views_rd_t_static": "fixed",
    "views_rd_t_wiped_before": "d\n"+Z48,
    "views_rd_t_changed_then_view": "d\nthird third third third third\n0",
    "views_rd_t_index_other_param": "second second second second second\n"+Z36,
    "views_rd_t_index_read_defer": "2\n"+"abcdef"*6,
    "views_rd_t_wiped_after_use": "abcdef"*6+"\n"+Z36,
}
OUTPUTS = {k:v+"\n" for k,v in OUTPUTS.items()}

def result(binary,path,command):
    p=delta.run(binary,path,command)
    return dict(status=p.returncode, stdout=p.stdout.decode(), stderr=p.stderr.decode())

def observe(binary,path,name,pin,func):
    # Reuse shared scanner rules. A source-level rejection by all commands,
    # notably new E0716, is not an OC verdict. Preserve it as a blocker if
    # the live upstream pin still expects a graph or exporter refusal.
    try:
        return delta.observation(binary,path,name,pin,func)
    except ValueError as err:
        check,oc = (result(binary,path,c) for c in ("check","oc"))
        census=result(binary,path,"oc-census") if func else None
        return dict(name=name,source_sha256=delta.digest(path.read_bytes()),
                    graph_sha256="-",pin=pin,source_check=str(check["status"]==0).lower(),
                    oc="no_observation",census="-",upstream="mismatch"),dict(
                    observation_error=repr(err),check=check,oc=oc,census=census)

def compare(row,old,exe,prior):
    name,source,pin,func=row
    with tempfile.TemporaryDirectory(prefix="trait_view_pin_") as tmp:
        path=Path(tmp)/("OgPin_"+name+".and")
        path.write_text(source)
        new,details=observe(exe,path,name,pin,func)
        if old:
            delta.require(old["source_sha256"]==new["source_sha256"] and old["pin"]==pin,
                          (name,"unreviewed source or expectation drift"))
            changes={k:[old[k],new[k]] for k in new if old[k]!=new[k]}
            if not changes:
                return old,None
            new["scope"]="changed_upstream"
            new["evidence"]=("no_graph" if new["graph_sha256"]=="-" else
                old["evidence"] if old["graph_sha256"]==new["graph_sha256"] else "not_replayed")
        else:
            changes=None
            new["scope"]="new_upstream"
            new["evidence"]="no_graph" if new["graph_sha256"]=="-" else "not_replayed"
        before,bd=observe(prior,path,name,pin,func)
        rec=dict(name=name,before=before,after=new,changes=changes,before_details=bd,after_details=details,
                 prior_matches=None if old is None else all(before[k]==old[k] for k in before))
        if name in OUTPUTS and new["source_check"]=="true":
            # Only reviewed legal fixtures, not historical or rejected cases.
            rec["interpreter"]=dict(expected=OUTPUTS[name],after=result(exe,path,"interp"))
        return new,rec

def pins(args):
    exe=Path(os.environ["ANDC"]).resolve(strict=True)
    prior=args.before.resolve(strict=True)
    with args.prior_ledger.open() as f:
        r=csv.DictReader(f,delimiter="\t");cols=r.fieldnames;old={a["name"]:a for a in r}
    rows=list(delta.transfer.collect())
    names={r[0] for r in rows}
    delta.require(len(rows)==len(names) and set(old)-names==RETIRED, "unexpected retirement")
    delta.require({n for n,s,p,f in rows if n not in old and p.startswith("Legal")}==set(OUTPUTS),
                  "new legal fixture set drift")
    # Reproduce removed cases under the new checker without running them.
    # Their old source remains in the upstream Git history at PREVIOUS.
    import ast
    raw=subprocess.check_output(["git","show",PREVIOUS+":stage0/tests/ownership_elements.rs"],cwd=delta.ROOT,text=True)
    retirement=[]
    for n,s,p,f in delta.transfer.pins.ROW.findall(raw):
        name="ownership_elements_"+n
        if name not in RETIRED: continue
        src=ast.literal_eval(s)
        delta.require(delta.digest(src.encode())==old[name]["source_sha256"],name)
        with tempfile.TemporaryDirectory(prefix="trait_retired_") as tmp:
            path=Path(tmp)/("OgPin_"+name+".and");path.write_text(src)
            obs={c:result(exe,path,c) for c in ("check","oc","oc-census")}
            delta.require(all(x["status"]==1 and not x["stdout"] and "E0716" in x["stderr"]
                              for x in obs.values()),(name,obs))
            retirement.append(dict(name=name,old=old[name],source=src,after=obs,
                                   reason="E0716 source rejection replaces mismatched trait receiver pin"))
    delta.require({r["name"] for r in retirement}==RETIRED,"retirement missing")
    records=[];observed={}
    with concurrent.futures.ThreadPoolExecutor(max_workers=args.jobs) as pool:
        for i,(row,rec) in enumerate(pool.map(lambda r:compare(r,old.get(r[0]),exe,prior),rows),1):
            observed[row["name"]]=row
            if rec: records.append(rec)
            if i%100==0: print("PINS",i,"/",len(rows),flush=True)
    ordered=[observed[n] for n in old if n not in RETIRED]+[observed[n] for n,*_ in rows if n not in old]
    with args.ledger.open("w") as f:
        w=csv.DictWriter(f,cols,delimiter="\t",lineterminator="\n");w.writeheader();w.writerows(ordered)
    runtime=[r for r in records if "interpreter" in r]
    wrong=[r["name"] for r in runtime if r["interpreter"]["after"]!=dict(status=0,stdout=r["interpreter"]["expected"],stderr="")]
    report=dict(upstream=UPSTREAM,previous=PREVIOUS,compiler_pair=dict(before=delta.digest(prior.read_bytes()),after=delta.digest(exe.read_bytes())),
                count=len(ordered),pin_counts=dict(Counter(r["upstream"] for r in ordered)),
                new_count=len(names-set(old)),changed_count=sum(r["name"] in old for r in records),
                retired=retirement,mismatches=[r["name"] for r in ordered if r["upstream"]=="mismatch" or (r["oc"]=="true" and r["source_check"]!="true")],
                prior_nonmatching=[r["name"] for r in records if r["prior_matches"] is False],
                runtime_count=len(runtime),runtime_mismatches=wrong,evidence=records)
    args.evidence.write_text(json.dumps(report,indent=2)+"\n")
    print({k:v for k,v in report.items() if k not in ("evidence","retired")},flush=True)
    if report["mismatches"] or wrong or report["prior_nonmatching"]: raise SystemExit(1)

def census(args):
    old,before=tail.census_rows(args.census_before)
    new,after=tail.census_rows(args.census_after)
    expected=json.loads(Path(__file__).with_name("bootstrap_delta_census_evidence.json").read_text())["after"]
    delta.require(before==expected,"prior census drift")
    def changes(a,b):
        return [dict(key=k[0],kind=k[1],fate=k[2],detail=k[3],count=n) for k,n in sorted((a-b).items())]
    removed,added=changes(old,new),changes(new,old)
    report=dict(upstream=UPSTREAM,previous=PREVIOUS,before=before,after=after,
                removed=removed,added=added,closed_row_losses=[r for r in removed if r["fate"]=="valid" and not r["detail"]],
                evidence="compiler census observation, not proof")
    args.evidence.write_text(json.dumps(report,indent=2)+"\n")
    print(before,after,flush=True)

def fixtures(args):
    exe=Path(os.environ["ANDC"]).resolve(strict=True)
    prior=args.before.resolve(strict=True)
    cases=[]
    for rel in ("tests/compile_fail/fn/missing_body.and",
                "tests/compile_fail/ref/return_matched_tuple_local.and",
                "tests/compile_fail/trait/impl_signature.and"):
        path=delta.ROOT/rel
        expected=re.findall(r"// expect-error: (E\d+) at (\d+:\d+)",path.read_text())
        old,new=(result(b,path,"check") for b in (prior,exe))
        # Short format: path:line:col: error[E...], checked against exact
        # upstream locations, not inferred from the old checker.
        actual=re.findall(r":(\d+:\d+): error\[(E\d+)\]",new["stderr"])
        if not actual:
            actual=[(loc,code) for code,loc in re.findall(r"error\[(E\d+)\].*?:(\d+:\d+)",new["stderr"])]
        passed=(new["status"]==1 and not new["stdout"] and
                Counter(expected)==Counter((code,loc) for loc,code in actual))
        cases.append(dict(path=rel,sha256=delta.digest(path.read_bytes()),expected=expected,
                          actual=actual,before=old,after=new,passed=passed))
    for rel,expected in (("tests/run/ref/return_view_through_matched_tuple.and","16\n5\n7\n"),
                        ("tests/run/trait/impl_signature.and","7\n12\ntrue\n4\n7\n3\n")):
        path=delta.ROOT/rel
        admission=result(exe,path,"check")
        interpreter=result(exe,path,"interp") if admission["status"]==0 else None
        with tempfile.TemporaryDirectory(prefix="trait_view_run_") as tmp:
            binary=Path(tmp)/"run"
            built=subprocess.run([exe,"build","--error-format=short",path,"-o",binary],
                                 cwd=delta.ROOT,capture_output=True,timeout=180)
            native=None
            if built.returncode==0:
                out=subprocess.run([binary],capture_output=True,timeout=30)
                native=dict(status=out.returncode,stdout=out.stdout.decode(),stderr=out.stderr.decode())
        want=dict(status=0,stdout=expected,stderr="")
        cases.append(dict(path=rel,sha256=delta.digest(path.read_bytes()),expected=expected,
                          admission=admission,interpreter=interpreter,native=native,
                          build_status=built.returncode,build_stderr=built.stderr.decode(),
                          passed=admission["status"]==0 and interpreter==native==want))
    # The upstream graph-only signature controls moved from graph refusal to
    # front-end rejection. All graph commands must reject without emitting
    # a graph; do not treat admission failure as a kernel verdict.
    import ast
    rust=(delta.ROOT/"stage0/tests/ownership_graph.rs").read_text()
    names={"never_trait_mismatch","never_wrapped_mismatch","trait_receiver_mode","call_view_receiver_mode"}
    parsed={name:ast.literal_eval(src) for name,src in re.findall(r'"(\w+)",\s*("(?:[^"\\]|\\.)*")',rust) if name in names}
    delta.require(set(parsed)==names,"trait graph fixture set changed")
    for name,src in sorted(parsed.items()):
        with tempfile.TemporaryDirectory(prefix="trait_view_gate_") as tmp:
            path=Path(tmp)/("OgSignature_"+name+".and");path.write_text(src)
            observed={c:result(exe,path,c) for c in ("check","oc","og","oc-census")}
        passed=all(x["status"]==1 and not x["stdout"] and "E0716" in x["stderr"] for x in observed.values())
        cases.append(dict(path=name,source_sha256=delta.digest(src.encode()),
                          expected="E0716 source rejection, no graph",observed=observed,passed=passed))
    args.evidence.write_text(json.dumps(dict(upstream=UPSTREAM,previous=PREVIOUS,cases=cases),indent=2)+"\n")
    print([(c["path"],c["passed"]) for c in cases],flush=True)
    if not all(c["passed"] for c in cases): raise SystemExit(1)


def mir_controls(args):
    import ownership_mir as mir
    exe=Path(os.environ["ANDC"]).resolve(strict=True)
    prior=args.before.resolve(strict=True)
    entries=json.loads(mir.MANIFEST.read_text())["cases"]
    prior_width=json.loads(Path(__file__).with_name("bootstrap_delta_saturating_evidence.json").read_text())
    source=prior_width["source"]
    controls=[(n,entries[n]["source"],entries[n]["want"],entries[n].get("interpreter_stdout")) for n in ("pt_or_view_bad","pt_or_view_good")]
    controls.append(("diag_width",source,"true","4 1 1 1 2\n"))
    cases=[]
    for name,src,verdict,output in controls:
        with tempfile.TemporaryDirectory(prefix="trait_view_mir_") as tmp:
            path=Path(tmp)/("OgOc_"+name+".and" if name!="diag_width" else "OgDiagSaturating.and")
            path.write_text(src)
            def sample(binary):
                check=result(binary,path,"check")
                oc=result(binary,path,"oc")
                m=re.search(r"main_rows result after = (true|false)\.",oc["stdout"])
                info=dict(check=check,graph_status=oc["status"],
                          graph_sha256=delta.digest(oc["stdout"].encode()) if oc["stdout"] else None,
                          verdict=m.group(1) if m else None,diagnostic=oc["stderr"].strip())
                if output is not None and check["status"]==0: info["interpreter"]=result(binary,path,"interp")
                return info
            before,after=sample(prior),sample(exe)
            passed=after["graph_status"]==0 and after["verdict"]==verdict
            if output is not None: passed &= after.get("interpreter")==dict(status=0,stdout=output,stderr="")
            else: passed &= after["check"]["status"]==1
            cases.append(dict(name=name,source_sha256=delta.digest(src.encode()),before=before,after=after,
                              expected_verdict=verdict,expected_output=output,passed=passed))
    args.evidence.write_text(json.dumps(dict(upstream=UPSTREAM,previous=PREVIOUS,cases=cases,
                evidence="compiler observation and real legal interpreter; independent replay pending"),indent=2)+"\n")
    print([(c["name"],c["passed"]) for c in cases],flush=True)
    if not all(c["passed"] for c in cases): raise SystemExit(1)

def replay(args):
    delta.require(shutil.which("rocq") and shutil.which("lean"),"kernel replay unavailable")
    report=json.loads(args.replay.read_text())
    exe=Path(os.environ["ANDC"]).resolve(strict=True)
    delta.require(report["upstream"]==UPSTREAM and report["previous"]==PREVIOUS,
                  "replay revision mismatch")
    rows={n:(n,s,p,f) for n,s,p,f in delta.transfer.collect()}
    for rec in report["evidence"]:
        after=rec["after"]
        if after["graph_sha256"]=="-" or after["upstream"]=="mismatch": continue
        n,s,p,f=rows[rec["name"]]
        with tempfile.TemporaryDirectory(prefix="trait_view_replay_") as tmp:
            path=Path(tmp)/("OgPin_"+n+".and");path.write_text(s)
            actual,_=delta.observation(exe,path,n,p,f)
            delta.require(all(actual[k]==after[k] for k in actual),(n,"replay observation drift"))
    tail.UPSTREAM,tail.PREVIOUS=UPSTREAM,PREVIOUS
    tail.replay(args)

def main():
    p=argparse.ArgumentParser(description=__doc__)
    for name in ("before","prior-ledger","ledger","evidence","census-before","census-after","replay"):
        p.add_argument("--"+name,type=Path)
    p.add_argument("--jobs",type=int,default=6)
    p.add_argument("--fixtures",action="store_true")
    p.add_argument("--mir-controls",action="store_true")
    a=p.parse_args()
    if a.mir_controls: mir_controls(a)
    elif a.fixtures: fixtures(a)
    elif a.census_before: census(a)
    elif a.replay:
        replay(a)
    else: pins(a)

if __name__=="__main__": main()
