"""Offline shadow experiment. Never used to approve a build.
Only supports main, local shared views and the exact straight-line/diamond
operations in the fixtures. Rejects unsupported operations. No Rocq replay.
"""
import argparse, collections, itertools, re, subprocess, tempfile
from pathlib import Path

def run(exe,command,path):
    return subprocess.run([exe,command,path],capture_output=True,text=True,check=True,timeout=90)

def source(n,write=''):
    return ('fn main() {\n    var a = "a".to_string()\n    var b = "b".to_string()\n'
            '    const flag = a.len() > 0\n'+
            ''.join(f'    const v{i} = if flag {{ a.as_str() }} else {{ b.as_str() }}\n' for i in range(n))+
            (f'    {write}.push_str("!")\n' if write else '')+
            ''.join(f'    println(v{i})\n' for i in range(n))+'}\n')

def nodes(graph):
    raw=graph.split('List.nth_error [\n',1)[1].split('] pc)',1)[0]
    return [line.strip().rstrip(';') for line in raw.splitlines()]

def expected(mir):
    # The supported single-entry programs have a wrapper at 0, main at
    # 1 and stand-ins starting at function index 1. The explicit prologue
    # precedes the MIR dump. No fields, loops, grants or callbacks.
    first,*lines=mir.strip().splitlines()
    if first!='fn 0 main': raise ValueError(first)
    lines=[s.strip() for s in lines]
    pc=2
    labels={}
    for s in lines:
        if re.fullmatch(r'L\d+:',s):
            if s[:-1] in labels: raise ValueError('duplicate label')
            labels[s[:-1]]=pc
        else: pc+=2 if s.startswith('release ') else 1
    code=['(CallGraph.Eval (Core2.Call 0 []) CallGraph.Give)','(CallGraph.Open Exit.Block 2)']
    def owner(x): return f'(Syntax.Owner ({x}, []))'
    def atom(x): return f'(Core2.Atom (Syntax.CopyInt {owner(x)}))'
    def literal(k): return f'(@Syntax.{k} Syntax.carrier '+('tt)' if k=='Unit' else '(0)%Z)')
    def arg(x):
        if m:=re.fullmatch(r'lend s(\d+)',x): return f'(Core2.Lend {owner(m[1])})'
        if m:=re.fullmatch(r'move s(\d+)',x): return f'(Core2.TakeMove ({m[1]}, []))'
        if x=='lit': return f'(Core2.TakeLiteral {literal("Int")})'
        raise ValueError(x)
    def job(v,q): return f'Perform (CallGraph.{v}) {q}'
    holds=[]
    for s in lines:
        q=len(code)+1
        if s.endswith(':'): continue
        if s=='open block': op=f'Open Exit.Block {q}'
        elif m:=re.fullmatch(r'declare s(\d+)',s): op=f'Declare {m[1]} {q}'
        elif m:=re.fullmatch(r'fall (L\d+)',s): op=f'FallTo {labels[m[1]]}'
        elif m:=re.fullmatch(r'branch s(\d+) (L\d+) (L\d+)',s):
            op=f'Eval {atom(m[1])} (CallGraph.Test {labels[m[2]]} {labels[m[3]]})'
        elif m:=re.fullmatch(r'watch n(\d+) s(\d+)',s): op=job(f'Watch {m[1]} ({m[2]}, []) []',q)
        elif m:=re.fullmatch(r'alias n(\d+) = n(\d+)',s): op=job(f'Alias {m[1]} {m[2]}',q)
        elif m:=re.fullmatch(r'(touch|end) n(\d+)',s):
            op=job(('Touch ' if m[1]=='touch' else 'Last ')+m[2],q)
        elif m:=re.fullmatch(r'hold #(\d+) shared s(\d+)',s):
            holds.append(m[1])
            op=f'Borrow Syntax.Shared {owner(m[2])} {q}'
        elif m:=re.fullmatch(r'release #(\d+)',s):
            if not holds or holds.pop()!=m[1]: raise ValueError(s)
            code.append(f'(CallGraph.EndChild {q})')
            op=f'FallTo {q+1}'
        elif m:=re.fullmatch(r'(return|_|s\d+) = (.+)',s):
            dest,v=m.groups()
            if v=='lit' and dest=='return':
                rhs=f'(Core2.Atom (Syntax.Lit {literal("Unit")}))'
            elif c:=re.fullmatch(r'copy s(\d+)',v): rhs=atom(c[1])
            elif c:=re.fullmatch(r'stand (\d+)\((.*)\)',v):
                args='; '.join(arg(x) for x in c[2].split(', ')) if c[2] else ''
                rhs=f'(Core2.Call {1+int(c[1])} [{args}])'
            else: raise ValueError(s)
            sink='CallGraph.Give' if dest=='return' else f'(CallGraph.Ignore {q})' if dest=='_' else f'(CallGraph.Store {owner(dest[1:])} {q})'
            op=f'Eval {rhs} {sink}'
        else: raise ValueError(s)
        code.append(f'(CallGraph.{op})')
    if holds or not lines[-1].startswith('return = '): raise ValueError('incomplete body')
    return code

def compare(mir,graph):
    code=expected(mir)
    got=nodes(graph)
    # Use the independent descriptor boundary as well as sequential PCs.
    entries=list(map(int,re.findall(r', (\d+)\)',graph.split('CallGraph.Program [',1)[1].split(']\n',1)[0])))
    if not entries or entries[:2]!=[1,len(code)]: raise ValueError(('entry mismatch',entries,len(code)))
    for pc,(e,g) in enumerate(itertools.zip_longest(code,got[:entries[1]])):
        if e!=g: raise ValueError((pc,e,g))
    return code

def mutations(code):
    # Each edit changes exactly one property in a previously matched graph.
    for kind,pattern,subst in [
        ('origin',r'Watch (\d+) \(0,',r'Watch \1 (1,'),
        ('edge',r'Test (\d+) (\d+)',r'Test \2 \1'),
        ('operand',r'Lend \(Syntax.Owner \(0,','Lend (Syntax.Owner (1,'),
        ('release',r'Last (\d+)',r'Touch \1'),
        ('alias',r'Alias (\d+) (\d+)',r'Alias \2 \1'),
        ('read',r'Touch (\d+)',r'Last \1'),
        ('mode',r'Borrow Syntax.Shared','Borrow Syntax.Exclusive'),
        ('move',r'TakeMove \((\d+),','TakeMove (999,'),
        ('call',r'Core2.Call 1 ','Core2.Call 999 ')]:
        for node in code:
            changed=re.sub(pattern,subst,node,count=1)
            if changed!=node:
                yield kind,node,changed
                break

def check_fixture(exe,path):
    mir=run(exe,'oc-mir',path).stdout
    g=run(exe,'oc',path).stdout
    code=compare(mir,g)
    checks=[]
    for kind,node,changed in mutations(code):
        try: compare(mir,g.replace(node,changed,1))
        except ValueError: checks.append(kind)
        else: raise AssertionError(kind)
    return checks

def shape(n):
    # For this family only. Each new borrow chooses an owner in {a,b}.
    # Product representation at a join. No conditional moves, cleanup,
    # branch-local effects or alias dependencies may cross these joins.
    exact={()}
    summary=[]
    for _ in range(n):
        exact={t+(owner,) for t in exact for owner in 'ab'}
        summary.append(frozenset('ab'))
    peak=len(exact)
    while summary:
        for w in 'abc':
            assert all(w not in t for t in exact)==all(w not in s for s in summary)
        assert exact==set(itertools.product(*summary))
        exact={t[1:] for t in exact}
        summary.pop(0)
    assert exact=={()}
    return peak


LOAN=re.compile(r'\((\d+), \(GraphNames\.SLoan \(GraphForward\.Loc \((\d+), \[\]\)\)\)\)')
def exact_product(points):
    # Equality of cardinalities is enough once every point occurs in
    # the product of its coordinate projections. Expand again as a control.
    import math
    domains=[set(x) for x in zip(*points)]
    if math.prod(map(len,domains))!=len(points):
        return None
    assert set(itertools.product(*domains))==points
    return domains

def factor(table,end):
    # Read actual emitted rows. Keep PC, facts, levels, jobs, names and
    # suffixes fixed. Group only differing local root slot IDs of SLoan.
    buckets=collections.defaultdict(set)
    total=0
    for line in table.splitlines():
        m=re.match(r'^\s+\((\d+), \[',line)
        if not m or not 1<=int(m[1])<end: continue
        raw=line.strip().rstrip(';').removesuffix(']].')
        key=LOAN.sub(lambda x:'(root '+x[1]+')',raw)
        values=tuple(int(val) for _,val in LOAN.findall(raw))
        buckets[key].add(values)
        total+=1
    assert total==sum(map(len,buckets.values()))
    return sum(1 if exact_product(group) is not None else len(group) for group in buckets.values())

def main(exe):
    assert exact_product({(0,1),(1,0)}) is None
    cases=Path(__file__).resolve().parent/'cases'
    for p in sorted(cases.glob('*.and')):
        print(p.name,'mismatches caught',check_fixture(exe,p))
    with tempfile.TemporaryDirectory() as root:
        p=Path(root)/'example.and'
        for n in range(1,10):
            p.write_text(source(n))
            r=run(exe,'oc',p)
            code=compare(run(exe,'oc-mir',p).stdout,r.stdout)
            table=r.stdout.split('Definition evidence :',1)[1].split('Definition main_rows',1)[0]
            counts=collections.Counter(int(x) for x in re.findall(r'^\s+\((\d+), \[',table,re.M) if 1<=int(x)<len(code))
            budget='outgrew its budget' in r.stderr
            peak=shape(n)
            if not budget:
                assert max(counts.values())==peak and 'result after = true.' in r.stdout
            else: assert 'result after = false.' in r.stdout
            compact=factor(table,len(code)) if not budget else 'incomplete'
            print(n,'views',sum(counts.values()),'rows',max(counts.values()),'max per PC',peak,'abstract choices',compact,'factored records',('budget' if budget else 'accepted'))
        for origin in 'ab':
            p.write_text(source(3,origin))
            bad=run(exe,'oc',p)
            assert 'result after = false.' in bad.stdout and 'rejected at PC' in bad.stderr
            compare(run(exe,'oc-mir',p).stdout,bad.stdout)
        print('Both writes to possible owners rejected')
if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('compiler')
    main(parser.parse_args().compiler)
