"""Damage the listing below the byte pins. No compiler calls."""
from pathlib import Path
import sys

from reconstruct import decode, reconstruct, require


def check(current, weakened, bundle, relabeled):
    *before, old = reconstruct(current)
    *after, new = reconstruct(weakened)
    require(before == [1, 100] and after == [1, 200] and old != new, 'bound selector')
    text = (current / 'amounts.core').read_text()
    for original, edit, reason in (
        ('store s2, v25', 'store s1, v25', 'write to a parameter'),
        ('store s1, v20', 'store s0, v20', 'write to a parameter'),
        ('v22 = get s1.0@[v21]', 'v22 = addr s1[v21]', 'address taken'),
        ('call f2(v10)', 'call f0(v10)', 'unexpected call'),
        ('branch v12 ? 12 : 13', 'branch v12 ? 13 : 12', 'shape line'),
        ('branch v9 ? 9 : 10', 'branch v9 ? 10 : 10', 'shape line'),
        ('v9 = lt(v7, v8)', 'v9 = lt(v8, v7)', 'shape line'),
        ('branch v16 ? 8 : 9', 'branch v16 ? 9 : 8', 'shape line'),
        ('lit 16 int 0 usize', 'lit 16 int 1 usize', 'shape line'),
        ('lit 19 bool false', 'lit 19 bool true', 'shape line'),
        ('lit 14 int 2 i64', 'lit 14 int 1 i64', 'shape line'),
    ):
        require(text.count(original) == 1, 'expected one site: ' + original)
        try:
            decode(text.replace(original, edit))
        except ValueError as error:
            require(str(error).startswith(reason), f'wrong reason for {edit}: {error}')
            print('rejected', repr(edit), error)
        else:
            raise AssertionError('accepted ' + edit)
    data = bundle.read_text()
    require(data.count(old) == 1, 'missing current identity')
    with relabeled.open('x') as out:
        out.write(data.replace(old, new))


if __name__ == '__main__':
    check(*map(Path, sys.argv[1:]))
