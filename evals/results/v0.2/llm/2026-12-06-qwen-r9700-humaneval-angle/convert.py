# `[...]` -> `<...>` after a generic name: the std generic types, the core
# reference's generic functions (largest, get_unchecked, parse) and `fn f[`.
import re
NAMES=r'(?:List|Map|Set|Option|Result|Box|Arena|Id|Rc|Vec|largest|get_unchecked|parse)'
def close_of(t,i):
    d=0
    for j in range(i,len(t)):
        if t[j]=='[': d+=1
        elif t[j]==']':
            d-=1
            if d==0: return j
    return None
def convert(t):
    out=list(t); pat=re.compile(r'(?<![\w.])(?:'+NAMES+r'|fn \w+)\[|(?<=\.)(?:parse)\[')
    i=0
    while True:
        m=pat.search(t,i)
        if not m: break
        o=m.end()-1; c=close_of(t,o)
        if c is not None:
            out[o]='<'; out[c]='>'
        i=m.end()
    return ''.join(out)
