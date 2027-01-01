"""Check the decoded transition below the byte pins. No compiler calls."""
from pathlib import Path
import sys

from reconstruct import decode, reconstruct, require


def check(current, waived, bundle, relabeled):
    before, old = reconstruct(current)
    after, new = reconstruct(waived)
    require(before and not after and old != new, 'fee selector')
    text = (current / 'batch.core').read_text()
    for original, edit in (
        ('ge(v1, v2)', 'ge(v2, v1)'),
        ('branch v13 ? 10 : 11', 'branch v13 ? 11 : 10'),
        ('bound(v15, v16)', 'bound(v14, v16)'),
        ('get s1.0@[v17]', 'get s1.0@[v15]'),
        ('sub.i64(v14, v18)', 'sub.i64(v18, v14)'),
        ('lit 14 int 2 i64', 'lit 14 int 1 i64'),
        ('store s2, v21', 'store s2, v19'),
        ('add.usize(v23, v22)', 'add.usize(v23, v15)'),
        ('block 12\n      goto 9', 'block 12\n      goto 13'),
        ('ret v25', 'ret v24'),
    ):
        require(text.count(original) == 1, 'expected one site')
        try:
            decode(text.replace(original, edit))
        except ValueError as error:
            print('rejected', repr(edit), str(error).split(':')[0])
        else:
            raise AssertionError('accepted ' + edit)
    data = bundle.read_text()
    require(data.count(old) == 1, 'missing current identity')
    with relabeled.open('x') as out:
        out.write(data.replace(old, new))


if __name__ == '__main__':
    check(*map(Path, sys.argv[1:]))
