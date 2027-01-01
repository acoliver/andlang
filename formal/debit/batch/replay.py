"""Reconstruct from the selected inputs, never from a submitted fee or goal."""
from hashlib import sha256
import os
from pathlib import Path
import sys

from reconstruct import PINS, reconstruct, require


HERE = Path(__file__).resolve().parent
PROFILE = 'batch-v1/checked/all/usize64/Lean4.10.0'


def digest(path):
    return sha256(path.read_bytes()).hexdigest()


def evidence(identity):
    return '\n'.join([PROFILE, identity, digest(HERE / 'Model.lean'),
                      digest(HERE / 'Proofs.lean'), 'Batch.preserve', ''])


def main():
    mode, folder, bundle = sys.argv[1:]
    charged, identity = reconstruct(Path(folder))
    if mode == 'submit':
        require(charged, 'no preservation proof for waived fee')
        with Path(bundle).open('x') as out:
            out.write(evidence(identity))
        return
    require(mode == 'check', 'expected submit or check')
    data = Path(bundle).read_text()
    lines = data.splitlines()
    require(len(lines) == 5 and data == evidence(lines[1]), 'wrong profile, model or proof')
    require(lines[1] in {s + ':' + c for s, c in PINS.items()}, 'unknown evidence identity')
    # Objects must be built from the local sources in a fresh directory by
    # the verifier. No search path, module or executable comes from evidence.
    for name in ('Model', 'Proofs'):
        require(Path(name + '.lean').read_bytes() == (HERE / (name + '.lean')).read_bytes(),
                'wrong build source')
    os.environ['LEAN_PATH'] = str(Path.cwd())
    os.execvp('lean', ['lean', '-j1', '-M1536', '-DwarningAsError=true', '--run',
                       str(HERE / 'Replay.lean'), 'charged' if charged else 'waived',
                       identity, lines[1]])


if __name__ == '__main__':
    main()
