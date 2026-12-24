"""Observe and track MIR graph identities from the guard-local move delta.

The two previous exact-site reports are from compiler-3's independent replay,
not the compiler diagnostic. A refused export has no graph or proof credit.
"""
import argparse
import concurrent.futures
import json
import os
import re
from pathlib import Path
import subprocess
import tempfile

import guard_defer_delta as guard
import parser_group_delta as delta
from guard_scope_delta import UPSTREAM, PREVIOUS, BASE

FIXTURE = "stage0/tests/ownership_mir.rs"
VALUES = "stage0/tests/ownership_values.rs"
DESTRUCTOR_CONTROLS = {"up_match_guard_is_dropped", "up_pattern_binding_parts"}
EXPECTED_REFUSALS = {"defer_jump_guard_bad","ic_guard_move_bad","up_match_guard_move"}
SECOND_SITES = {"defer_jump_guard_bad": (1,83,16), "defer_jump_move_cont_bad": (1,30,25)}
REPORT = "https://github.com/acoliver/andlang/issues/268#issuecomment-8038992274"

def previous_file(p):
    return subprocess.check_output(["git","show",f"{PREVIOUS}:{p}"],cwd=delta.ROOT).decode()

def template(given, fallback):
    return f"""enum E {{ A(i64), B(i64) }}
fn eat(take s: String) {{}}
fn f(e: E) {{
    const s = "v".to_string()
    match e {{
        .A(n) | .B(n) if {{ eat({given}); n > 0 }} => (),
        _ => {fallback},
    }}
}}
fn main() {{}}
"""

def inputs():
    res={}
    for name in ("match_guard_is_dropped","pattern_binding_parts"):
        p=f"tests/run/own/{name}.and"
        res["up_"+name]=dict(path=p,check=True,
                             interpreter_stdout=(delta.ROOT/p).with_suffix(".out").read_text())
    res["pat_guard_move"]=dict(source="fn consume(take x: String) -> bool { false }\nfn f(mut xs: List[String]) { match xs.pop() { Some(x) if consume(take x) => (), _ => (), } }\nfn main() {}\n",check=False,want="3")
    for n,g,f,legal in (("pat_guard_once","take s","()",False),
                        ("pat_guard_again","take s","eat(take s)",False),
                        ("pat_guard_clone","s.clone()","eat(take s)",True)):
        res[n]=dict(source=template(g,f),check=legal,want="true" if legal else "3",
                    **({"interpreter_stdout":""} if legal else {}))
    return res

def reported_sites(binary,path,n,rec):
    fn,pc,other=SECOND_SITES[n]
    if rec.get("location")!=[fn,pc]:
        return None
    o=delta.run(binary,path,"oc")
    rows=o.stdout.decode().split("List.nth_error [")[1].splitlines()
    return dict(function=fn,first_pc=pc,first_operation=rows[pc+1].strip(),
                second_pc=other,second_operation=rows[other+1].strip(),
                report=REPORT,graph_sha256=rec["graph_sha256"])

def inspect(n,e,prior,old,new):
    source=e["source"] if "source" in e else (delta.ROOT/e["path"]).read_text()
    earlier=previous_file(e["path"]) if n in prior and "path" in e else source
    legal=e.get("check")==True and "interpreter_stdout" in e
    # Observe both runs without executing illegal fixtures. Changed conformance
    # sources must be compared against their own prior bytes, not substituted.
    with tempfile.TemporaryDirectory(prefix="guard_scope_mir_") as t:
        path=Path(t)/("OgOc_"+n+".and")
        path.write_text(earlier)
        b=guard.observe(old,path,False)
        if n in SECOND_SITES: b["reported_sites"]=reported_sites(old,path,n,b)
        path.write_text(source)
        a=guard.observe(new,path,legal)
        if n in SECOND_SITES: a["reported_sites"]=reported_sites(new,path,n,a)
    return dict(before=b,after=a,old_source_sha256=delta.digest(earlier.encode()),
                new_source_sha256=delta.digest(source.encode()))

def index_control(old,new):
    # The unchanged source of the ordinary OG refusal got an updated
    # explanation upstream. Compare both graph interfaces, not just the
    # changed comment, and retain the old OC graph identity as history.
    path = delta.ROOT / "stage0/tests/ownership_graph.rs"
    src = json.loads(re.search(r'"owned_field_index",\s*("(?:[^"\\]|\\.)*")', path.read_text()).group(1))
    assert src == json.loads(re.search(r'"owned_field_index",\s*("(?:[^"\\]|\\.)*")', previous_file(str(path.relative_to(delta.ROOT)))).group(1))
    result = {}
    with tempfile.TemporaryDirectory(prefix="guard_scope_index_") as t:
        p = Path(t) / "Og_owned_field_index.and"
        p.write_text(src)
        for label, binary in [("before",old),("after",new)]:
            o=guard.observe(binary,p)
            q=delta.run(binary,p,"og")
            o.update(og_status=q.returncode,og_stderr=q.stderr.decode(),
                     og_sha256=delta.digest(q.stdout) if q.stdout else None)
            result[label]=o
    result["source_sha256"]=delta.digest(src.encode())
    return result

def run(args):
    old=args.before.resolve(strict=True)
    new=Path(os.environ["ANDC"]).resolve(strict=True)
    raw=subprocess.check_output(["git","show",f"{BASE}:formal/lean/transfer/ownership_mir_cases.json"],cwd=delta.ROOT)
    data=json.loads(raw)
    prior=data["cases"].copy()
    cases={**prior,**inputs()}
    with concurrent.futures.ThreadPoolExecutor(max_workers=args.jobs) as pool:
        results=dict(zip(cases,pool.map(lambda n:inspect(n,cases[n],prior,old,new),cases)))
    changes={n:r for n,r in results.items() if n not in prior or r["before"]!=r["after"] or r["old_source_sha256"]!=r["new_source_sha256"] or n in SECOND_SITES}
    # Interpreter fields are an additional observation; do not count identical
    # graph/source admissions as changes solely because interpreter was run.
    def graph_fields(r):
        return {k:v for k,v in r.items() if k!="interpreter"}
    changes={n:r for n,r in changes.items() if n not in prior or graph_fields(r["before"])!=graph_fields(r["after"]) or r["old_source_sha256"]!=r["new_source_sha256"] or n in SECOND_SITES or n=="up_match_guard_assigns"}
    blockers=[]
    for n,r in changes.items():
        e=cases[n].copy(); z=r["after"]; prev=r["before"]
        want=z["verdict"] if z["oc_status"]==0 else "3" if z["oc_status"]==3 else None
        if want not in {"true","false","3"}:
            blockers.append([n,"unusable result",want]); continue
        if n in EXPECTED_REFUSALS and want!="3":
            blockers.append([n,"expected upstream refusal",want]); continue
        if e.get("check") is not None and (z["check_status"]==0)!=e["check"]:
            blockers.append([n,"source admission changed",z["check_status"]]); continue
        if e.get("want") not in {None,want} and n not in EXPECTED_REFUSALS:
            blockers.append([n,"changed expectation",e.get("want"),want]); continue
        if "interpreter_stdout" in e and (z.get("interpreter")!=dict(status=0,stdout=e["interpreter_stdout"],stderr="")):
            # The changed fixture's upstream expected output is authoritative.
            if n=="up_match_guard_assigns":
                e["interpreter_stdout"]=(delta.ROOT/e["path"]).with_suffix(".out").read_text()
            if z.get("interpreter")!=dict(status=0,stdout=e["interpreter_stdout"],stderr=""):
                blockers.append([n,"interpreter mismatch",z.get("interpreter")]); continue
        e["want"]=want
        if want=="3" and "E0530" in z["check_diagnostic"]:
            e["source_diagnostics"]=[list(x) for x in re.findall(r":(\d+):(\d+): error\[(E\d+)\]",z["check_diagnostic"])]
        if n in DESTRUCTOR_CONTROLS:
            # These upstream runtime fixtures have no MIR graph. The older
            # replay driver's refusal gate accepts OC-specific refusals only;
            # keep this exact non-OC destructor refusal and real interpreter
            # result in this delta's independent conformance evidence.
            if want!="3" or z.get("graph_sha256") or z["diagnostic"]!="not yet ported: a value of `D`, which has a destructor (in function 0)":
                blockers.append([n,"destructor refusal changed",z])
            continue
        if want=="3":
            if z.get("graph_sha256") or not z["diagnostic"].startswith("not yet ported: oc: "):
                blockers.append([n,"malformed refusal"]);continue
            for k in ("location","operation","second_pc","second_operation","node_contains","graph_contains","interpreter_stdout"):
                e.pop(k,None)
            e["diagnostic"]=z["diagnostic"]
        elif want=="false":
            if not z.get("location"):
                blockers.append([n,"no rejection location"]);continue
            if "second_pc" in e and (e["location"]!=z["location"] or prev["graph_sha256"]!=z["graph_sha256"]):
                blockers.append([n,"prior multi-site identity changed; needs kernel replay"]);continue
            if "node_contains" in e and e["node_contains"] not in z["operation"]:
                blockers.append([n,"prior operation constraint changed"]);continue
            e["location"],e["operation"]=z["location"],z["operation"]
            if n=="defer_jump_move_cont_bad":
                if not z["reported_sites"] or prev["graph_sha256"]!=z["graph_sha256"]:
                    blockers.append([n,"reported two-site graph changed"]);continue
                e["second_pc"]=z["reported_sites"]["second_pc"]
                e["second_operation"]=z["reported_sites"]["second_operation"]
        data["cases"][n]=e
    index = index_control(old,new)
    b,a = index["before"],index["after"]
    if not (b["check_status"]==a["check_status"]==1 and "E0530" in a["check_diagnostic"]
            and a["oc_status"]==3 and not a["graph_sha256"]
            and b["og_status"]==a["og_status"]==3 and b["og_stderr"]==a["og_stderr"]
            and not b["og_sha256"] and not a["og_sha256"]):
        blockers.append(["owned_field_index", "changed OG/OC boundary", index])
    data["fixture_sha256"]=delta.digest((delta.ROOT/FIXTURE).read_bytes())
    data["additional_fixtures"][VALUES]=delta.digest((delta.ROOT/VALUES).read_bytes())
    args.candidate.write_text(json.dumps(data,indent=2)+"\n")
    args.evidence.write_text(json.dumps(dict(upstream=UPSTREAM,previous=PREVIOUS,prior_count=len(prior),
        compared=len(cases),changed=changes,blockers=blockers,owned_field_index=index,
        before_sha256=delta.digest(old.read_bytes()),after_sha256=delta.digest(new.read_bytes()),
        note="Compiler diagnostics, graph bytes and interpreter observations only; independent changed graph replay not credited."),indent=2)+"\n")
    print("MIR",len(cases),"compared",len(changes),"changed/new; blockers",blockers,flush=True)
    if blockers:
        raise SystemExit(1)

if __name__=="__main__":
    p=argparse.ArgumentParser(description=__doc__)
    for n in ("before","candidate","evidence"):
        p.add_argument("--"+n,type=Path,required=True)
    p.add_argument("--jobs",type=int,default=8)
    run(p.parse_args())
