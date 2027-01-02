"""Match the checked listing to one reviewed shape and read its two bounds."""
from hashlib import sha256
from pathlib import Path
import re


HERE = Path(__file__).resolve().parent
PINS = {
    'c37a1c35fb6ebe6055cd685afa42edb23a7e970ee0a05ef48a594ff6305c842e':
        '56f2f5a6bedf5ba6926a548ad58df5e2f7626ec59e2717fcb2428ba446296a24',
    'f4bdeda28a83de682adca97abea18ddf20935a92b8707d1522b6059727831804':
        'a758b2441b8517ac17843e1e14c8f7eb14c9736ae165212b70aba204974db6fe',
}


def require(ok, message):
    if not ok:
        raise ValueError(message)


def resolve(text):
    """Inline typed literals. Sites are source positions, not operands."""
    pool, rows = [], []
    for line in text.splitlines():
        if m := re.fullmatch(r'  lit (\d+) (int \d+ (?:i64|usize)|bool (?:true|false))', line):
            require(int(m[1]) == len(pool), 'literal order')
            pool.append(m[2])
        elif not re.fullmatch(r'  site [012]:\d+:\d+ "[^"]+"', line):
            m = re.fullmatch(r'(      v\d+ = const )(\d+)( \[sem\.desugar\.literal\]| \[sem\.desugar\.compound-assign\])', line)
            if m:
                require(int(m[2]) < len(pool), 'literal index')
                line = m[1] + pool[int(m[2])] + m[3]
            rows.append(line)
    return rows


def readonly(rows):
    """post and payable write only their own locals and call only payable."""
    params = None
    for line in rows:
        if m := re.match(r'  fn \d+ (\w+) source=\d+ params=\[([^]]*)\]', line):
            params = None if m[1] == 'main' else len(m[2].split())
        elif params is not None:
            require(' = addr ' not in line, 'address taken: ' + line.strip())
            if line.startswith('      store '):
                m = re.match(r'      store s(\d+), v\d+ ', line)
                require(m and int(m[1]) >= params, 'write to a parameter: ' + line.strip())
            if ' = call ' in line:
                require(' = call f2(v10) ' in line, 'unexpected call: ' + line.strip())


def decode(text):
    rows = resolve(text)
    readonly(rows)
    shape = (HERE / 'shape.core').read_text().splitlines()
    require(len(rows) == len(shape), 'wrong listing length')
    found = {}
    for i, (line, want) in enumerate(zip(rows, shape), 1):
        hole = re.search('LOW|HIGH', want)
        if hole:
            before, after = want.split(hole[0])
            m = re.fullmatch(re.escape(before) + r'(\d+)' + re.escape(after), line)
            require(m, f'shape line {i}')
            found[hole[0]] = int(m[1])
        else:
            require(line == want, f'shape line {i}')
    return found['LOW'], found['HIGH']


def reconstruct(folder):
    source, listing = ((folder / n).read_bytes() for n in ('amounts.and', 'amounts.core'))
    src, core = (sha256(data).hexdigest() for data in (source, listing))
    require(PINS.get(src) == core, 'unknown or mismatched source and Core')
    low, high = decode(listing.decode())
    expected = (HERE / 'amounts.and').read_bytes().replace(
        b'xs[j] < 1 || xs[j] > 100', f'xs[j] < {low} || xs[j] > {high}'.encode())
    require(source == expected, 'source disagrees with decoded bounds')
    return low, high, src + ':' + core
