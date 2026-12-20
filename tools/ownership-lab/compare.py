"""Compare ownership MIR and complete exported evidence for standalone literal fixtures.
Run from repo root with two compiler paths. No compiled fixture is executed.
"""
import argparse, collections, concurrent.futures, json, re, subprocess, tempfile
from pathlib import Path

def samples():
    seen=set()
    for suite in ['ownership_mir','ownership_rules','ownership_slices','ownership_census']:
        for line in Path(f'stage0/tests/{suite}.rs').read_text().splitlines():
            m=re.match(r'^\s*\("(\w+)", ("fn (?:\\.|[^"\\])*")\s*(?:,|\))',line)
            if not m: continue
            try: source=json.loads(m[2])
            except ValueError: continue
            if 'fn main()' not in source or source in seen: continue
            seen.add(source)
            yield (str(len(seen))+'_'+m[1],source)

def run_case(case):
    name,source=case
    p=root/(name+'.and')
    p.write_text(source)
    data={}
    for cmd in ['oc','oc-mir']:
        def get(exe):
            r=subprocess.run([exe,cmd,'--error-format=short',p],capture_output=True,timeout=40)
            if r.returncode not in (0,1,3):
                raise RuntimeError((name,exe,r.returncode,r.stderr[:250]))
            return r.returncode,r.stdout,r.stderr
        a=get(args.before)
        b=get(args.after)
        if a!=b:
            raise RuntimeError((name,cmd,'output mismatch'))
        data[cmd]=a
    code,out,err=data['oc']
    if code==0:
        m=re.search(rb'main_rows result after = (true|false)\.',out)
        if not m: raise RuntimeError((name,'missing verdict'))
        return m[1].decode()
    return 'refused' if code==3 else 'diagnostic'

if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('before')
    parser.add_argument('after')
    parser.add_argument('--jobs',type=int,default=3)
    args=parser.parse_args()
    with tempfile.TemporaryDirectory() as d, concurrent.futures.ThreadPoolExecutor(args.jobs) as pool:
        root=Path(d)
        outcomes=collections.Counter(pool.map(run_case,samples()))
        assert outcomes['true'] and outcomes['false']
        print(sum(outcomes.values()),'inputs with identical exit status, stdout and stderr in both commands',dict(outcomes))
