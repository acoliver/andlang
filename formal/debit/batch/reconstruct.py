"""Recognize the two checked post loops. Only the fee instruction may vary."""
from hashlib import sha256
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from decode import Listing, require


PINS = {
    '061555a867ac3acf7fea58b6ae616597199355b20fbb921848afc0049e0daeed':
        'd7be765de3da5129d073b0f120a290457d9c1dc5c449dadef08bdafb2b161bed',
    '16a4796c497cb951681d82ee0e4c5112108b11a5b8cd2115240531dbec739e44':
        'b0fd1c188035e25cc3a1752b368362845e98a803a566e593f43143a4a9be7235',
}
MAIN = '32c34c514e392ba3cbf72d2f96ce4f3dc0663522ee9c82d5484aa704622f02f0'


def decode(text):
    head, main_start, rest = text.partition('  fn 0 ')
    main, post_start, post = rest.partition('  fn 1 ')
    require(sha256((main_start + main).encode()).hexdigest() == MAIN, 'unrecognized calls')
    header = Listing(head)
    header.exact('core entry=0')
    pool = []
    while header.at('  lit '):
        value, kind = header.take(rf'  lit {len(pool)} int (\d+) (i64|usize)')
        pool.append((int(value), kind))
    require(pool[:11] == [(30, 'i64'), (30, 'i64'), (10, 'i64')] + [
        item for n in (1, 2) for item in ((408, 'i64'), (0, 'usize'), (n, 'usize'), (0, 'usize'))
    ], 'unexpected slice witnesses')
    header.exact('  clause 0 requires.0 of u0:batch:post "opening >= 408 && xs.len() <= 4"')
    header.exact('  owner 0 "u0:batch:main"')
    header.exact('  owner 1 "u0:batch:post"')
    while header.at('  site '):
        header.take(r'  site [01]:\d+:\d+ "[^"]+"')
    require(header.i == len(header.rows), 'extra header')

    p = Listing(post_start + post)
    count, = p.take(r'  fn 1 post source=0 params=\[s0 s1\] slots=5 values=(\d+) entry=0')
    p.total, p.next = int(count), 0
    used = set()

    def literal(value, kind):
        index, = p.take(rf'      v{p.next} = const (\d+) \[sem.desugar.literal\]')
        k = int(index)
        require(11 <= k < len(pool) and pool[k] == (value, kind), 'wrong typed literal')
        used.add(k)
        p.next += 1
        return f'v{p.next-1}'

    p.block(0)
    p.value('contracts_on.2() [sem.desugar.intrinsic]')
    p.ins('branch v0 ? 1 : 2')
    p.block(1)
    p.value('load s0 [sem.desugar.read]')
    literal(408, 'i64')
    p.value('ge(v1, v2) [sem.desugar.ops]')
    p.ins('store s4, v3 [sem.desugar.logic]')
    p.ins('branch v3 ? 4 : 5')
    p.block(2)
    p.ins('goto 3')
    p.block(3)
    # Printed block order differs from SSA numbering at the contract join.
    p.next = 9
    p.value('load s0 [sem.desugar.read]')
    p.ins('store s2, v9 [sem.desugar.let]')
    literal(0, 'usize')
    p.ins('store s3, v10 [sem.desugar.let]')
    p.ins('goto 9')
    p.next = 4
    p.block(4)
    p.value('get s1.1 [sem.desugar.place]')
    literal(4, 'usize')
    p.value('le(v4, v5) [sem.desugar.ops]')
    p.ins('store s4, v6 [sem.desugar.logic]')
    p.ins('goto 5')
    p.block(5)
    p.value('load s4 [sem.desugar.logic]')
    p.value('not(v7) [sem.desugar.ops]')
    p.ins('branch v8 ? 6 : 7')
    p.block(6)
    p.ins('contract_fail(clause 0, post)')
    p.block(7)
    p.ins('goto 8')
    p.block(8)
    p.ins('goto 3')
    p.next = 11
    p.block(9)
    p.value('load s3 [sem.desugar.read]')
    p.value('get s1.1 [sem.desugar.place]')
    p.value('lt(v11, v12) [sem.desugar.ops]')
    p.ins('branch v13 ? 10 : 11')
    p.block(10)
    p.value('load s2 [sem.desugar.read]')
    p.value('load s3 [sem.desugar.read]')
    p.value('get s1.1 [sem.desugar.place]')
    p.value('bound(v15, v16) [sem.desugar.place]')
    p.value('get s1.0@[v17] [sem.desugar.place]')
    balance = p.value('sub.i64(v14, v18) [sem.desugar.ops]')
    charged = p.at('      v20 = const ')
    if charged:
        fee = literal(2, 'i64')
        balance = p.value(f'sub.i64({balance}, {fee}) [sem.desugar.ops]')
    p.ins(f'store s2, {balance} [sem.desugar.assign]')
    one = literal(1, 'usize')
    idx = p.value('load s3 [sem.desugar.compound-assign]')
    successor = p.value(f'add.usize({idx}, {one}) [sem.desugar.compound-assign]')
    p.ins(f'store s3, {successor} [sem.desugar.compound-assign]')
    p.ins('goto 12')
    p.block(11)
    p.ins('goto 13')
    p.block(12)
    p.ins('goto 9')
    p.block(13)
    result = p.value('load s2 [sem.desugar.read]')
    p.ins(f'ret {result}')
    p.end()
    require(p.i == len(p.rows) and used == set(range(11, len(pool))), 'extra Core')
    return charged


def reconstruct(folder):
    source = (folder / 'batch.and').read_bytes()
    listing = (folder / 'batch.core').read_bytes()
    src, core = (sha256(data).hexdigest() for data in (source, listing))
    require(PINS.get(src) == core, 'unknown or mismatched source and Core')
    charged = decode(listing.decode())
    expected = Path(__file__).with_name('batch.and').read_bytes()
    if not charged:
        expected = expected.replace(b'left - xs[i] - 2', b'left - xs[i]')
    require(source == expected, 'source disagrees with decoded update')
    return charged, src + ':' + core
