"""Observe the #275 supertrait admission/substitution delta, not historical backfill.

A compiler graph verdict is not proof credit. Preserve replay labels only for
unchanged graph bytes; never execute illegal source.
"""
import argparse
import concurrent.futures
from collections import Counter
import json
import os
from pathlib import Path
import re
import subprocess
import tempfile

import parser_group_delta as delta
import trait_view_delta as trait
import gate3_tail_delta as tail
import ownership_mir as mir

UPSTREAM = "4d3cb9c10f4a3f791905e1031fca86b1c50c5efb"
PREVIOUS = "37b5758e7f4843505c7aeb4b249e70936711b751"

def fixtures(args):
    exe = Path(os.environ["ANDC"]).resolve(strict=True)
    prior = args.before.resolve(strict=True)
    bad = delta.ROOT / "tests/compile_fail/trait/supertraits.and"
    good = delta.ROOT / "tests/run/trait/supertrait_args.and"
    expected = Counter(re.findall(r"// expect-error: (E\d+) at (\d+:\d+)", bad.read_text()))
    def rejects(binary):
        return {c: trait.result(binary, bad, c) for c in ("check", "oc", "og", "oc-census")}
    before_bad, after_bad = rejects(prior), rejects(exe)
    def observed(x):
        return Counter((code, loc) for loc, code in re.findall(
            r":(\d+:\d+): error\[(E\d+)\]", x["stderr"]))
    bad_ok = all(x["status"] == 1 and not x["stdout"] and observed(x) == expected
                 for x in after_bad.values())
    def good_observe(binary):
        admission = trait.result(binary, good, "check")
        runtime = trait.result(binary, good, "interp") if admission["status"] == 0 else None
        oc = delta.run(binary, good, "oc")
        census = trait.result(binary, good, "oc-census")
        m = re.search(rb"main_rows result after = (true|false)\.", oc.stdout)
        return dict(admission=admission, interpreter=runtime, oc_status=oc.returncode,
                    oc_graph_sha256=delta.digest(oc.stdout) if oc.stdout else None,
                    oc_verdict=m.group(1).decode() if m else None,
                    oc_diagnostic=oc.stderr.decode(), census=census)
    before_good, after_good = good_observe(prior), good_observe(exe)
    expected_output = "3\n13\n5\n1\n"
    delta.require((good.with_suffix(".out")).read_text() == expected_output,
                  "upstream fixture output drift")
    with tempfile.TemporaryDirectory(prefix="supertrait_native_") as tmp:
        out = Path(tmp) / "run"
        built = subprocess.run([exe, "build", "--error-format=short", good, "-o", out],
                               cwd=delta.ROOT, capture_output=True, timeout=180)
        native = None
        if built.returncode == 0:
            p = subprocess.run([out], capture_output=True, timeout=30)
            native = dict(status=p.returncode, stdout=p.stdout.decode(), stderr=p.stderr.decode())
    want = dict(status=0, stdout=expected_output, stderr="")
    good_ok = (after_good["admission"]["status"] == 0 and after_good["interpreter"] == native == want
               and after_good["census"]["status"] == 0 and not after_good["census"]["stderr"]
               and "oc-census: 11 functions: valid 11 (3 with everything they reach valid)"
                   in after_good["census"]["stdout"])
    # A smaller concrete form exercises argument substitution during method
    # lookup without the generic functions which prevent a whole-program
    # OC graph for the upstream run fixture.
    case = json.loads(mir.MANIFEST.read_text())["cases"]["supertrait_concrete"]
    with tempfile.TemporaryDirectory(prefix="supertrait_concrete_") as tmp:
        path = Path(tmp) / "OgOc_supertrait_concrete.and"
        path.write_text(case["source"])
        def concrete(binary):
            check = trait.result(binary,path,"check")
            out = delta.run(binary,path,"oc")
            m = re.search(rb"main_rows result after = (true|false)\.",out.stdout)
            return dict(check=check, oc_status=out.returncode,
                        graph_sha256=delta.digest(out.stdout) if out.stdout else None,
                        verdict=m.group(1).decode() if m else None, diagnostic=out.stderr.decode(),
                        interpreter=trait.result(binary,path,"interp") if check["status"] == 0 else None)
        con_old, con_new = concrete(prior), concrete(exe)
    concrete_ok = (con_old["check"]["status"] == con_old["oc_status"] == 1
                   and "E0720" in con_old["check"]["stderr"] and not con_old["graph_sha256"]
                   and con_new["check"]["status"] == con_new["oc_status"] == 0
                   and con_new["verdict"] == "true" and not con_new["diagnostic"]
                   and con_new["interpreter"] == dict(status=0,stdout="3\n",stderr=""))
    report = dict(upstream=UPSTREAM, previous=PREVIOUS,
                  compiler_pair=dict(before=delta.digest(prior.read_bytes()), after=delta.digest(exe.read_bytes())),
                  rejection=dict(path=str(bad.relative_to(delta.ROOT)), sha256=delta.digest(bad.read_bytes()),
                                 expected=list(expected.elements()), before=before_bad, after=after_bad, passed=bad_ok),
                  runtime=dict(path=str(good.relative_to(delta.ROOT)), sha256=delta.digest(good.read_bytes()),
                               expected=expected_output, before=before_good, after=after_good, native=native,
                               build_status=built.returncode, build_stderr=built.stderr.decode(), passed=good_ok),
                  concrete=dict(name="supertrait_concrete", source_sha256=delta.digest(case["source"].encode()),
                                before=con_old,after=con_new,passed=concrete_ok))
    args.evidence.write_text(json.dumps(report, indent=2)+"\n")
    print("diagnostics", len(expected), "four modes", bad_ok, "runtime", good_ok,
          "graph", after_good["oc_status"], after_good["oc_verdict"], after_good["oc_diagnostic"], flush=True)
    print("concrete graph", concrete_ok, con_new["graph_sha256"], flush=True)
    if not (bad_ok and good_ok and concrete_ok): raise SystemExit(1)

def pins(args):
    # No new pin sources in #275. Reuse the comparison machinery without
    # invoking any historical proof work; record changed observations only.
    tail.UPSTREAM, tail.PREVIOUS = UPSTREAM, PREVIOUS
    tail.OUTPUTS = {}
    tail.pin_delta(args)

def census(args):
    old,before=tail.census_rows(args.census_before)
    new,after=tail.census_rows(args.census_after)
    expected=json.loads(Path(__file__).with_name("trait_view_census_evidence.json").read_text())["after"]
    delta.require(before==expected,"prior census drift")
    def changes(a,b):
        return [dict(key=k[0],kind=k[1],fate=k[2],detail=k[3],count=n) for k,n in sorted((a-b).items())]
    removed,added=changes(old,new),changes(new,old)
    added_foreign_keys={r["key"] for r in added if r["detail"]=="foreign"}
    foreign_additions=[]
    for line in args.census_after.read_text().splitlines():
        if line.startswith("FOREIGN\t"):
            _,key,symbols=line.split("\t")
            if key in added_foreign_keys:
                foreign_additions.append(dict(key=key,symbols=symbols.split(",")))
    delta.require({r["key"] for r in foreign_additions}==added_foreign_keys,"foreign census detail missing")
    report=dict(upstream=UPSTREAM,previous=PREVIOUS,before=before,after=after,
                removed=removed,added=added,foreign_additions=foreign_additions,closed_row_losses=[r for r in removed if r["fate"]=="valid" and not r["detail"]],
                evidence="compiler census observation, not proof")
    args.evidence.write_text(json.dumps(report,indent=2)+"\n")
    print(before,after,flush=True)

def mir_delta(args):
    # Compare the previous conversion manifest, excluding the new concrete
    # case handled independently by fixtures().
    manifest=subprocess.check_output(["git","show",
        "6787520a416dd58aa60e1df1a7d81716c9dc3922:formal/lean/transfer/ownership_mir_cases.json"],
        cwd=delta.ROOT)
    data=json.loads(manifest)
    exe=Path(os.environ["ANDC"]).resolve(strict=True)
    prior=args.before.resolve(strict=True)
    def observe(binary,path):
        out=mir.compiler_run(binary,"oc",path)
        m=re.search(rb"main_rows result after = (true|false)\.",out.stdout)
        return dict(code=out.returncode,sha256=delta.digest(out.stdout) if out.stdout else None,
                    verdict=m.group(1).decode() if m else None,diagnostic=out.stderr.decode().strip())
    def one(item):
        name,row=item
        src=row["source"] if "source" in row else (mir.ROOT/row["path"]).read_text()
        with tempfile.TemporaryDirectory(prefix="supertrait_mir_") as tmp:
            path=Path(tmp)/("OgOc_"+name+".and")
            path.write_text(src)
            before,after=observe(prior,path),observe(exe,path)
        if before!=after:
            return dict(name=name,source_sha256=delta.digest(src.encode()),want=row["want"],before=before,after=after)
    with concurrent.futures.ThreadPoolExecutor(max_workers=args.jobs) as pool:
        changes=[r for r in pool.map(one,data["cases"].items()) if r]
    args.evidence.write_text(json.dumps(dict(upstream=UPSTREAM,previous=PREVIOUS,
        manifest_sha256=delta.digest(manifest),compiler_pair=dict(before=delta.digest(prior.read_bytes()),
        after=delta.digest(exe.read_bytes())),count=len(data["cases"]),changed=changes,
        evidence="compiler observation only; not kernel replay"),indent=2)+"\n")
    print("MIR",len(data["cases"]),"observed;",len(changes),"changed")

def main():
    p=argparse.ArgumentParser(description=__doc__)
    for n in ("before","prior-ledger","ledger","evidence","census-before","census-after","replay","reuse-focused"):
        p.add_argument("--"+n,type=Path)
    for n in ("fixtures","mir-delta","new-only"):
        p.add_argument("--"+n,action="store_true")
    p.add_argument("--jobs",type=int,default=6)
    a=p.parse_args()
    if a.fixtures: fixtures(a)
    elif a.mir_delta:
        mir_delta(a)
    elif a.census_before: census(a)
    elif a.replay:
        # Check exact observed identities before dispatching the existing replay.
        trait.UPSTREAM,trait.PREVIOUS=UPSTREAM,PREVIOUS
        trait.replay(a)
    else: pins(a)

if __name__=="__main__": main()
