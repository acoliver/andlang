"""Reproduce the map_enum_key_format proof sources without running Lean."""
import os

tmp = os.environ['TMPDIR']
os.environ.update(TMPDIR=tmp, TMP=tmp, TEMP=tmp)

import argparse
import hashlib
from pathlib import Path
import re

HERE = Path(__file__).resolve().parent
VERDICT = b'theorem verdict : r_runOgOc_map_enum_key_format () = true := by rfl\n'
HEADER = '''
open Validator
namespace RowProof
set_option maxRecDepth 16000
set_option maxHeartbeats 5000000

'''


def spine(items: list[str]) -> str:
    return '[\n    ' + ',\n    '.join(items) + ']'


def compose(steps: list[str], base: str) -> str:
    return '\n  '.join(step + ' (' for step in steps) + '\n  ' + base + ')' * len(steps)


def generate(rendered: Path, output: Path) -> None:
    if not rendered.is_absolute() or not output.is_absolute():
        raise ValueError('use absolute paths for rendered input and scratch output')
    if HERE.parent in output.resolve().parents:
        raise ValueError('choose a scratch directory outside formal/lean')

    pins = {}
    for line in (HERE / 'sources.sha256').read_text().splitlines():
        digest, filename = line.split('  ')
        pins[filename] = digest
    files = {}

    def add(filename: str, content: bytes) -> None:
        if hashlib.sha256(content).hexdigest() != pins[filename]:
            raise ValueError(f'{filename}: SHA-256 mismatch')
        files[filename] = content

    def emit(name: str, imports: list[str], body: list[str]) -> None:
        text = ''.join(f'import {mod}\n' for mod in imports) + HEADER
        text += '\n\n'.join(body) + '\n\nend RowProof\n'
        add(f'{name}.lean', text.encode())

    add('Engine.lean', (HERE.parent / 'Pilot/Validator.lean').read_bytes())
    add('ListProof.lean', (HERE / 'ListProof.lean.inc').read_bytes())
    add('Original.lean', rendered.read_bytes().removesuffix(VERDICT))
    add('Checks.lean', (HERE / 'Checks.lean.inc').read_bytes())
    source = files['Original.lean'].decode()
    pcs = dict(re.findall(r'^def (row_evidence4_\d+) : r_row8 := \(Prod.mk \(Prod.mk \(Prod.mk (\d+) ', source, re.M))
    evidence = next(line for line in source.splitlines() if line.startswith('def r_evidence4 '))
    tables = [part.split(', ') for part in evidence.split(' := [[')[1].removesuffix(']]').split('], [')]
    if len(tables) != 27 or [r for rows in tables for r in rows] != list(pcs) or len(pcs) != 320:
        raise ValueError('table shape')

    data, pairs, entries = [], [], []
    for i, rows in enumerate(tables):
        data.append(f'def fn{i} : Fn := (functions r_g4).get ⟨{i}, by decide⟩')
        data.append(f'def rows{i} : Rows := ' + spine(rows))
        pairs.append(f'(fn{i}, rows{i})')
        entries.append(f'theorem present{i} : entryPresent fn{i} rows{i} = true := by rfl')
    data.append('def pairs : List (Fn × Rows) := ' + spine(pairs))
    data.append('theorem pairs_eq : r_combine (functions r_g4) r_evidence4 = pairs := rfl')
    emit('Operands', ['Checks'], data)
    emit('Entries', ['Operands'], entries)

    # The first group to prove a callback owns it, even across table boundaries.
    owners: dict[str, str] = {}
    imports, proofs = ['Entries'], []
    for i, rows in enumerate(tables):
        parts = []
        for start in range(0, len(rows), 4):
            group = rows[start:start + 4]
            first = group[0].split('_')[-1]
            name = 'Rows' + first
            deps, leaves, steps = ['Operands'], [], []
            for row in group:
                index = row.split('_')[-1]
                pc = pcs[row]
                if pc not in owners:
                    owners[pc] = name
                    leaves.append(f'theorem pc{pc} : atPc {pc} = true := by rfl')
                elif owners[pc] not in deps and owners[pc] != name:
                    deps.append(owners[pc])
                leaves.append(f'theorem node{index}_ok : node fn{i} rows{i} {row} = true := by rfl')
                steps.append(f'push (q := callback) node{index}_ok (show callback {row} = true from pc{pc})')
            proof = compose(steps, f'empty (node fn{i} rows{i}) callback')
            leaves.append(f'theorem part{first} : Both (node fn{i} rows{i}) callback {spine(group)} :=\n  {proof}')
            emit(name, deps, leaves)
            imports.append(name)
            parts.append('part' + first)
        body = compose(['joinRows ' + p for p in parts[:-1]], parts[-1]).lstrip()
        proofs.append(f'theorem table{i}_ok : table (fn{i}, rows{i}) = true :=\n  table_ok fn{i} rows{i} present{i} ({body})')
    proof = compose([f'all_cons table{i}_ok' for i in range(len(tables))], 'all_nil table')
    proofs.append('theorem pairs_ok : r_forallb table pairs = true :=\n  ' + proof)
    proofs.append('theorem functionTablesCheck_ok : functionTablesCheck = true :=\n  (congrArg (r_forallb table) pairs_eq).trans pairs_ok')
    emit('Tables', imports, proofs)
    add('Verdict.lean', (HERE / 'Verdict.lean.inc').read_bytes())
    add('order.txt', ''.join(f'{Path(f).stem}\n' for f in files).encode())
    if list(files) != list(pins):
        raise ValueError('unexpected proof source order')

    output.mkdir()
    for filename, content in files.items():
        (output / filename).write_bytes(content)
    print(f'Wrote {len(files) - 1} modules and order.txt to {output}')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('rendered', type=Path, help='runOgOc_map_enum_key_format.lean, with or without verdict')
    parser.add_argument('output', type=Path, help='new scratch directory under an existing parent')
    args = parser.parse_args()
    generate(args.rendered, args.output)
