"""Select the admission goal from the listing, then replay local proof objects."""
from hashlib import sha256
import os
from pathlib import Path
import sys

from reconstruct import HERE, PINS, reconstruct, require


PROFILE = 'amounts-v1/checked/all/usize64/Lean4.10.0'
SOURCES = {'Model': HERE.parent / 'batch', 'Proofs': HERE.parent / 'batch',
           'AmountsModel': HERE, 'AmountsProofs': HERE}


def evidence(identity):
    pins = [sha256((d / (n + '.lean')).read_bytes()).hexdigest() for n, d in SOURCES.items()]
    return '\n'.join([PROFILE, identity, *pins, 'Amounts.admitted', ''])


def main():
    mode, folder, bundle = sys.argv[1:]
    low, high, identity = reconstruct(Path(folder))
    if mode == 'submit':
        require((low, high) == (1, 100), 'no admission proof for these bounds')
        with Path(bundle).open('x') as out:
            out.write(evidence(identity))
        return
    require(mode == 'check', 'expected submit or check')
    data = Path(bundle).read_text()
    lines = data.splitlines()
    require(len(lines) == 7 and data == evidence(lines[1]), 'wrong profile, model or proof')
    require(lines[1] in {s + ':' + c for s, c in PINS.items()}, 'unknown evidence identity')
    for name, folder in SOURCES.items():
        require(Path(name + '.lean').read_bytes() == (folder / (name + '.lean')).read_bytes(),
                'wrong build source')
    os.environ['LEAN_PATH'] = str(Path.cwd())
    os.execvp('lean', ['lean', '-j1', '-M1536', '-DwarningAsError=true', '--run',
                       str(HERE / 'AmountsReplay.lean'), str(low), str(high), identity, lines[1]])


if __name__ == '__main__':
    main()
