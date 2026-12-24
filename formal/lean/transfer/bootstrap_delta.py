"""Observe the C-seed cutover and diagnostic-renderer delta.

The library/runtime move is byte-preserving. Revalidate existing graph
identities (not historical kernel replay) and exercise new diagnostic
controls on actual compiler binaries. A fixed point, diagnostic result
or compiler graph verdict is not independent certification.
"""
import argparse
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile

import gate3_tail_delta as tail
import parser_group_delta as delta
import scoped_tail_delta as scoped

ROOT = delta.ROOT
UPSTREAM = "86e5a420e562eea527d6f5a77389c7f1ed54b76e"
PREVIOUS = "7108dd2be1c35cd005ceff9c1887da3c35cb0fc1"

def write_report(args, report):
    args.evidence.write_text(json.dumps(dict(upstream=UPSTREAM, previous=PREVIOUS,
        **report), indent=2)+"\n")

def census(args):
    old, before = tail.census_rows(args.census_before)
    new, after = tail.census_rows(args.census_after)
    prior = json.loads(Path(__file__).with_name("scoped_tail_compiler_census.json").read_text())
    delta.require(before == prior["after"], "prior census does not reproduce")
    def changes(a,b):
        return [dict(key=k[0],kind=k[1],fate=k[2],detail=k[3],count=n)
                for k,n in sorted((a-b).items())]
    removed, added = changes(old,new), changes(new,old)
    lost = [r for r in removed if r["fate"] == "valid" and r["detail"] == ""]
    write_report(args, dict(before=before, after=after, removed=removed, added=added,
                            closed_row_losses=lost, evidence="compiler_census_observation"))
    print(before["summary"], after["summary"], "closed row losses:",len(lost),sep="\n")

def diagnostics(args):
    exe = Path(os.environ["ANDC"]).resolve(strict=True)
    prior = args.before.resolve(strict=True)
    cases = []
    env = dict(os.environ, ANDLANG_STD_DIR=str(ROOT/"std"), ANDLANG_RUNTIME_DIR=str(ROOT/"runtime"))
    def trial(binary,path,fmt,fix,work):
        p = subprocess.run([binary,"check", *(["--fix"] if fix else []),
                            *(["--error-format="+fmt] if fmt else []), str(path)],
                           cwd=ROOT, env=dict(env, ANDLANG_CACHE_DIR=str(work/"cache")),
                           capture_output=True, timeout=180)
        # Use a stable path placeholder in recorded diagnostics, not in comparisons.
        return dict(status=p.returncode, stdout=p.stdout.decode(), stderr=p.stderr.decode())
    def verify(path,status,markers,work):
        row = dict(name=str(path).replace(str(work),"<scratch>"),status=status, formats={})
        if (ROOT/path).is_file():
            row["source_sha256"] = delta.digest((ROOT/path).read_bytes())
        for fmt in (None,"human","short","json"):
            a = trial(exe,path,fmt,False,work)
            b = trial(prior,path,fmt,False,work)
            delta.require(a["status"] == status and not a["stdout"], (path,fmt,a))
            if fmt in (None,"human"):
                delta.require(all(x in a["stderr"] for x in markers),(path,fmt,a))
                if str(path).endswith("unknown_function.and"):
                    expected = ('error[E0305]: unknown name `printn`\n'
                        ' --> tests/compile_fail/unknown_function.and:6:5\n'
                        '  |\n6 |     printn("typo")\n  |     ^^^^^^\n'
                        '  = help: a similar name exists: `print`\n\n')
                    delta.require(a["stderr"] == expected,(path,a))
            if fmt == "short":
                delta.require(a == b,(path,fmt,"short-format drift",b,a))
            if fmt == "json":
                for line in a["stderr"].splitlines():
                    obj = json.loads(line)
                    delta.require(obj["version"] == 1,(path,obj))
                # New handling of newlines in missing filenames is explicitly
                # changed upstream; all other JSON observations must match.
                if "\n" not in str(path):
                    delta.require(a == b,(path,fmt,"JSON-format drift",b,a))
                else:
                    obj = json.loads(a["stderr"])
                    delta.require(obj["path"] == str(path) and obj["span"] is None and
                                  str(path) in obj["message"],(path,obj))
            row["formats"][fmt or "default"] = {
                label:{**x,"stderr":x["stderr"].replace(str(work),"<scratch>")}
                for label,x in (("before",b),("after",a))}
        delta.require(row["formats"]["default"]["after"] == row["formats"]["human"]["after"],
                      (path,"default/human disagreement"))
        if not (ROOT/path).is_file():
            delta.require(row["formats"]["short"]["after"] == row["formats"]["human"]["after"],
                          (path,"driver format disagreement"))
        if not markers:
            delta.require(all(not x["after"]["stderr"] for x in row["formats"].values()),row)
        cases.append(row)
    with tempfile.TemporaryDirectory(prefix="bootstrap_diag_") as tmp:
        work=Path(tmp)
        for path,status,markers in (
            ("tests/compile_fail/unknown_function.and",1,["E0305","^^^^^^","= help:"]),
            ("tests/check/bitwise_comparison_warning.and",0,["warning[W0201]","8 |     const w = flags & 4 == 4","^^^^^^^^^","add parentheses"]),
            ("tests/compile_fail/own/live_defer_match_guard_registrations.and",1,["E0601",":16:26","16 |                 grow(mut text)",":9:18: `text` is borrowed here","use the view for the last time"]),
            ("tests/compile_fail/let_keyword.and",1,["E0108",'5 |     let x = "no"',"^^^","= fix: replace `let` with `const`"]),
            ("tests/run/hello.and",0,[]),
            ("tests/tooling-no-such-file.and",1,["error[E0003]: cannot read"]),
            ("tests/compile_fail/unterminated_string.and",1,["error["," --> ","  |\n","^"]),
            ("tests/compile_fail/own/take_marker_required.and",1,["E0507","14 | fn relay", "= fix: replace `` with `take `"]),
            ("tests/tooling-no\nsuch-file.and",1,["error[E0003]: cannot read"]),
        ):
            verify(path,status,markers,work)
        for name,source,markers in (
            ("tab",'fn main() {\n\tprintn("x")\n}\n', ['2 | \tprintn("x")\n  | \t^^^^^^\n']),
            ("gutter",'fn main() {\n'+'    const _ = 1\n'*10+'    printn("x")\n}\n', ['  --> ','12 |     printn("x")\n','   |     ^^^^^^\n']),
            ("crlf",'fn main() {\r\n\tprintln("café"); printn("x")\r\n}\r\n', [':2:19\n','2 | \tprintln("café"); printn("x")\n','  | \t                 ^^^^^^\n']),
        ):
            p=work/(name+".and")
            p.write_bytes(source.encode())
            verify(p,1,markers,work)
        fixes=[]
        original="fn main() {\n    let x = 1\n    let mut y = 2\n    y += x\n}\n"
        fixed="fn main() {\n    const x = 1\n    var y = 2\n    y += x\n}\n"
        for fmt in (None,"human","short","json"):
            path=work/"fix.and"
            path.write_text(original)
            a=trial(exe,path,fmt,True,work)
            delta.require(a["status"]==1 and not a["stdout"] and "E0108" in a["stderr"] and
                          "applied 2 fix(es)" in a["stderr"] and path.read_text()==fixed,(fmt,a))
            b=trial(exe,path,fmt,False,work)
            delta.require(b==dict(status=0,stdout="",stderr=""),(fmt,b))
            fixes.append(dict(format=fmt or "default",before_sha256=delta.digest(original.encode()),
                              after_sha256=delta.digest(path.read_bytes()),first_status=1,recheck_status=0))
        for fmt in ("human","json"):
            a=trial(exe,"tests/tooling-no-such-file.and",fmt,True,work)
            delta.require(a["status"]==1 and not a["stdout"] and len(a["stderr"].splitlines())==1 and
                          "E0003" in a["stderr"],a)
        single=work/"single.and"
        single.write_text('fn main() {\n    let x = "no"\n}\n')
        a=trial(exe,single,None,True,work)
        delta.require(a["status"]==1 and "= fix: replace `let` with `const`" in a["stderr"] and
                      "applied 1 fix(es)" in a["stderr"] and
                      single.read_text()=='fn main() {\n    const x = "no"\n}\n',a)
        delta.require(trial(exe,single,None,False,work)["status"]==0,"single fix recheck")
    write_report(args,dict(compiler_pair=dict(before=delta.digest(prior.read_bytes()),after=delta.digest(exe.read_bytes())),
        fixture_sha256=delta.digest((ROOT/"stage0/tests/human_diagnostics.rs").read_bytes()),
        cases=cases, fixes=fixes, single_fix=True, missing_fix_controls=2,
        evidence="actual compiler diagnostics; no Rust-stage0 parity or proof credit"))
    print("DIAGNOSTICS",len(cases),"cases x four formats, five fixes and two missing-file fix controls")

def saturating_control(args):
    # The new diag.carets reaches the already unsupported SaturatingSub
    # operation. This is a finite arithmetic control derived from its
    # width calculation, not correspondence with the renderer.
    source = 'fn width(line_len: usize, start: usize, end: usize, col: u32) -> usize {\n    var n = end.saturating_sub(start)\n    if n < 1 { n = 1 }\n    const past = if col >= 1 { col - 1 } else { 0 }\n    var room = line_len.saturating_sub(past as usize)\n    if room < 1 { room = 1 }\n    if n > room { n = room }\n    n\n}\nfn main() {\n    println("{width(9, 3, 7, 3)} {width(9, 7, 3, 3)} {width(0, 0, 0, 0)} {width(2, 0, 9, 9)} {width(3, 0, 9, 2)}")\n}\n'
    exe = Path(os.environ["ANDC"]).resolve(strict=True)
    prior = args.before.resolve(strict=True)
    runs={}
    with tempfile.TemporaryDirectory() as tmp:
        path=Path(tmp)/"OgDiagSaturating.and"
        path.write_text(source)
        for label,binary in (("before",prior),("after",exe)):
            results={}
            for mode in ("check","interp","oc","oc-census"):
                out=delta.run(binary,path,mode)
                results[mode]=dict(status=out.returncode,stdout=out.stdout.decode(),
                                   stderr=out.stderr.decode())
            delta.require(results["check"]==dict(status=0,stdout="",stderr=""),results)
            delta.require(results["interp"]==dict(status=0,stdout="4 1 1 1 2\n",stderr=""),results)
            delta.require(results["oc"]["status"]==3 and not results["oc"]["stdout"] and
                          "SaturatingSub" in results["oc"]["stderr"],results)
            delta.require(results["oc-census"]["status"]==0 and
                          "refused 1" in results["oc-census"]["stdout"],results)
            runs[label]=results
    delta.require(runs["before"]==runs["after"],"saturating control drift")
    write_report(args,dict(source=source,source_sha256=delta.digest(source.encode()),
        compiler_pair=dict(before=delta.digest(prior.read_bytes()),after=delta.digest(exe.read_bytes())),
        expected_stdout="4 1 1 1 2\n",runs=runs,evidence="interpreter control and graph refusal; no proof credit"))
    print("SATURATING CONTROL: interpreter matched; both OC exports refused")


def docs_parser(args):
    # The subsequent #269 merge is documentation only; inactive examples
    # do not become active syntax or proven programs.
    from collections import Counter
    docs_head = "d2b34be82f793e0b2931e639c1f4edadfb627fd3"
    sys.path.insert(0, str(ROOT / "tools"))
    import check_doc_examples as docs
    files=set(subprocess.check_output(["git","diff","--name-only",UPSTREAM,docs_head],
                                     cwd=ROOT,text=True).splitlines())
    exe=str(Path(os.environ["ANDC"]).resolve(strict=True))
    rows=[]
    with tempfile.TemporaryDirectory() as tmp:
        for i,(src,line,code) in enumerate(docs.blocks()):
            if str(src) not in files or code.lstrip().startswith("// error:"):
                continue
            p=Path(tmp)/f"b{i}.and"
            p.write_text(docs.prepare(code)+"\n")
            result,err=docs.stage2_first_error(exe,p)
            if result not in (None,"E0200"):
                p.write_text(docs.wrap_in_function(docs.elide_bodies(code)))
                result,err=docs.stage2_first_error(exe,p)
            rows.append(dict(path=str(src),line=line,first_error=result,
                             diagnostic=err[:300] if result not in (None,"E0200") else ""))
    summary=dict(Counter(str(r["first_error"]) for r in rows))
    args.evidence.write_text(json.dumps(dict(upstream=docs_head,cases=rows,summary=summary,
        scope="changed documentation files only; parser only, not tree-sitter"),indent=2)+"\n")
    print("DOCS PARSER",len(rows),summary)
    delta.require(all(r["first_error"] in (None,"E0200") for r in rows),"unexpected active example syntax error")


def main():
    p=argparse.ArgumentParser(description=__doc__)
    for name in ("before","prior-ledger","ledger","evidence","replay","census-before","census-after"):
        p.add_argument("--"+name,type=Path)
    p.add_argument("--jobs",type=int,default=6)
    p.add_argument("--mir-delta",action="store_true")
    p.add_argument("--diagnostics",action="store_true")
    p.add_argument("--docs-parser",action="store_true")
    p.add_argument("--saturating-control",action="store_true")
    args=p.parse_args()
    if args.saturating_control:
        saturating_control(args)
    elif args.docs_parser:
        docs_parser(args)
    elif args.diagnostics:
        diagnostics(args)
    elif args.census_before:
        census(args)
    elif args.mir_delta:
        scoped.UPSTREAM,scoped.PREVIOUS=UPSTREAM,PREVIOUS
        scoped.mir_delta(args)
    else:
        tail.UPSTREAM,tail.PREVIOUS=UPSTREAM,PREVIOUS
        if args.replay:
            tail.replay(args)
            return
        # No new ownership fixtures; status/hash drift only. In particular,
        # don't reexecute historical or illegal cases during this comparison.
        scoped.OUTPUTS,scoped.PROMOTED,scoped.PANICS={}, {}, {}
        tail.OUTPUTS={}
        tail.compare_one,tail.runtime_summary=scoped.compare_one,scoped.runtime_summary
        args.new_only=False
        args.reuse_focused=None
        tail.pin_delta(args)

if __name__=="__main__":
    main()
