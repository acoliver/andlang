"""Check checkout pins and, when supplied, external ownership MIR fixtures."""
import os

tmp = os.environ['TMPDIR']
os.environ.update(TMPDIR=tmp, TMP=tmp, TEMP=tmp)

import argparse
import hashlib
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
LEAN = HERE.parent
ROOT = LEAN.parents[1]
sys.path.insert(0, str(LEAN))
import mode11


def check(path: Path, expected: str) -> None:
    if hashlib.sha256(path.read_bytes()).hexdigest() != expected:
        raise ValueError(f'{path}: SHA-256 mismatch')


def inventory(base: Path, manifest: Path, count: int) -> None:
    paths = set()
    for line in manifest.read_text().splitlines():
        digest, name = line.split('  ')
        path = (base / name).resolve()
        if Path(name).is_absolute() or not path.is_relative_to(ROOT) or path in paths:
            raise ValueError(f'{manifest}: unexpected path {name}')
        check(path, digest)
        paths.add(path)
    if len(paths) != count:
        raise ValueError(f'{manifest}: expected {count} paths')
    print(f'PASS {manifest.name}: {count} files')


def selection(group: Path | None) -> None:
    rows = [line.split('\t') for line in (HERE / 'g38.tsv').read_text().splitlines()[1:]]
    if [r[0] for r in rows] != list(mode11.CASES)[375:385]:
        raise ValueError('g38: wrong manifest order')
    for name, want, source, graph in rows:
        case = mode11.CASES[name]
        if case['want'] != want or hashlib.sha256(case['source'].encode()).hexdigest() != source:
            raise ValueError(f'{name}: wrong verdict or source')
        if group and name == 'map_enum_key_format':
            check(group / f'OgOc_{name}.and', source)
            check(group / f'OgOc_{name}.v', graph)
            print(f'PASS {name}: source and graph')
    print('PASS g38: ten sources and expected outcomes in manifest order')


def focus(directory: Path) -> None:
    mode11.verify_focus(directory)
    # Selection follows FOCUS. The renderer numbers operands in manifest order.
    for i, name in enumerate(c for c in mode11.CASES if c in mode11.FOCUS):
        text = (directory / f'runOgOc_{name}.lean').read_text()
        suffix = str(i - 1) if i else ''
        if f'(r_validate11 r_g{suffix} ' not in text:
            raise ValueError(f'{name}: unexpected extraction order')
    print('PASS focus: six source, graph and rendering triples, extraction order and rejection controls')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--focus', type=Path, help='directory with the six Mode11.tsv triples')
    parser.add_argument('--map', type=Path, help='directory with the map_enum_key_format .and and .v files')
    args = parser.parse_args()
    if any(p and not p.is_absolute() for p in (args.focus, args.map)):
        parser.error('use absolute paths')
    inventory(LEAN, LEAN / 'GraphSupport.sha256', 33)
    inventory(ROOT, HERE / 'compiler-inputs.sha256', 312)
    selection(args.map)
    if args.focus:
        focus(args.focus)
