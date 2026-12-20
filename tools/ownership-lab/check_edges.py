"""Check the label End identity on every 3-node binary CFG and one bit.
Liveness is pointwise in name, so test arbitrary live-in masks without
depending on a particular fixed-point calculation.
"""
from itertools import product

def compare(edges,live):
    other=[[] for _ in edges]
    for targets in edges:
        for target in targets:
            other[target].extend(x for x in targets if x!=target)
    for i in range(len(edges)):
        old=any(live[t] for succ in edges if i in succ for t in succ)
        new=any(live[t] for t in other[i])
        assert (old and not live[i])==(new and not live[i]),(edges,live,i)

if __name__=='__main__':
    count=0
    successors=[case for n in range(3) for case in product(range(3),repeat=n)]
    for edges in product(successors,repeat=3):
        for live in product([False,True],repeat=3):
            compare(edges,live)
            count+=3
    print(count,'label decisions matched')
