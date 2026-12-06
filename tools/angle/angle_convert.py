# Prototype (#6): rewrite every generic bracket `[...]` the bracket-mode
# compiler reports (parser + checker marks) to `<...>` in a mirror tree.
import subprocess, pathlib, shutil, collections, os, sys
from concurrent.futures import ThreadPoolExecutor
R=pathlib.Path('/Users/acoliver/projects/andlang'); M=pathlib.Path('/tmp/angle')
os.chdir(R)
def programs():
    out=[]
    for k in ['run','maturity','compile_fail','check']:
        for p in sorted((R/'tests'/k).rglob('*.and')):
            if any((q/'andlang.toml').exists() for q in p.relative_to(R).parents if q!=pathlib.Path('.')): continue
            out.append(str(p.relative_to(R)))
        for t in sorted((R/'tests'/k).rglob('andlang.toml')):
            d=t.parent
            if any((q/'andlang.toml').exists() for q in d.relative_to(R).parents if q!=pathlib.Path('.')): continue
            out.append(str(d.relative_to(R)))
    return out+['compiler']
def real(prog, shown):
    if shown.startswith('std/'): return 'stage0/'+shown
    if (R/prog).is_dir():
        c=pathlib.Path(prog)/shown
        return str(c) if (R/c).exists() else None
    return shown if (R/shown).exists() else None
marks=collections.defaultdict(set); unknown=collections.Counter()
def run(p):
    r=subprocess.run(['/tmp/andc_angle','check','--error-format=short',p],capture_output=True,text=True,env=dict(os.environ,ANDLANG_MARK_GENERICS='1',ANDLANG_CACHE_DIR='/tmp/anglecache'))
    return p,r.stdout
progs=programs()
with ThreadPoolExecutor(12) as ex:
    for p,out in ex.map(run,progs):
        for l in out.splitlines():
            if not l.startswith('MARK '): continue
            _,shown,off=l.rsplit(' ',2) if l.count(' ')>=2 else (None,None,None)
            shown=l[5:].rsplit(' ',1)[0]; off=int(l.rsplit(' ',1)[1])
            f=real(p,shown)
            if f is None: unknown[shown]+=1; continue
            marks[f].add(off)
shutil.rmtree(M, ignore_errors=True)
for d in ['tests','compiler','stage0/std']:
    shutil.copytree(R/d, M/d)
def close_of(t, i):
    depth=0; j=i; n=len(t)
    while j<n:
        c=t[j:j+1]
        if t.startswith(b'//',j):
            j=t.find(b'\n',j); j=n if j<0 else j; continue
        if c==b'"':
            j+=1
            while j<n and t[j:j+1]!=b'"':
                j+= 2 if t[j:j+1]==b'\\' else 1
            j+=1; continue
        if c==b"'" and j+2<n and (t[j+2:j+3]==b"'" or t[j+1:j+2]==b'\\'):
            k=t.find(b"'",j+2 if t[j+1:j+2]!=b'\\' else j+3); j=k+1; continue
        if c==b'[': depth+=1
        elif c==b']':
            depth-=1
            if depth==0: return j
        j+=1
    return None
bad=[]; total=0
for f,offs in sorted(marks.items()):
    t=(R/f).read_bytes(); b=bytearray(t)
    for o in sorted(offs):
        if t[o:o+1]!=b'[': bad.append((f,o,t[o:o+12])); continue
        c=close_of(t,o)
        if c is None: bad.append((f,o,'no close')); continue
        b[o]=ord('<'); b[c]=ord('>'); total+=1
    (M/f).write_bytes(bytes(b))
print(f'programs {len(progs)}; files rewritten {len(marks)}; brackets {total}; bad {len(bad)}; unknown paths {sum(unknown.values())}')
for x in bad[:10]: print('BAD',x)
for k,v in unknown.most_common(5): print('UNKNOWN',v,k)
