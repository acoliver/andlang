#!/usr/bin/env python3
"""Scan full programs in the ownership tables with one compiler.

    python3 tools/oc_pinscan.py ANDLANG

Templates assembled by Rust stay in the cargo tests. Batch rows also name
one function to inspect with oc-census. See ownership_batches/pin.rs for
the same coverage rules. Only mismatches make the scan fail.
"""
import ast
from collections import Counter
from pathlib import Path
import re
import subprocess
import sys
import tempfile

TESTS = Path(__file__).resolve().parents[1] / 'stage0' / 'tests'
ROW = re.compile(
    r'\(\s*"(\w+)",\s*("(?:[^"\\]|\\.)*"),\s*'
    r'(Legal|LegalPending|LegalPendingExit|Illegal|IllegalHole|IllegalUnbuilt|IllegalUnbuiltHole)'
    r'(?:,\s*"([^"]+)")?,?\s*\)')


def programs():
    for test in sorted(TESTS.glob('ownership_batches/*.rs')) + sorted(TESTS.glob('ownership_*.rs')):
        for name, literal, pin, func in ROW.findall(test.read_text()):
            source = ast.literal_eval(literal)
            if func or 'fn main' in source:
                yield test.name, name, source, pin, func


def run(andc, command, path):
    return subprocess.run([andc, command, '--error-format=short', str(path)],
                          capture_output=True, text=True)


def judge(andc, path):
    check = run(andc, 'check', path)
    if check.returncode != 0 and not (check.returncode == 1 and 'error[' in check.stderr):
        raise ValueError(f'no check verdict ({check.returncode}): {check.stderr.strip()}')
    out = run(andc, 'oc', path)
    yes = 'main_rows result after = true.' in out.stdout
    no = 'main_rows result after = false.' in out.stdout
    if out.returncode == 0 and yes != no:
        return check.returncode == 0, 'true' if yes else 'false'
    if out.returncode == 3 and out.stderr.startswith('not yet ported: ') and not (yes or no):
        return check.returncode == 0, 'refused'
    raise ValueError(f'no oc verdict ({out.returncode}): {out.stderr.strip()}')


def census_fate(andc, path, target):
    out = run(andc, 'oc-census', path)
    if out.returncode == 0:
        for line in out.stdout.splitlines():
            f = line.split('\t')
            if len(f) > 4 and f[0] == 'CENSUS' and f[4].endswith(':' + target):
                if f[1] in ('valid', 'rejected', 'refused', 'generic'):
                    return f[1]
                break
    raise ValueError(f'no census verdict for {target} ({out.returncode}): {out.stderr.strip()}')


def classify(pin, checked, oc, fate):
    if pin.startswith('Legal'):
        if not checked or (oc == 'true' and fate not in (None, 'valid')):
            return 'mismatch'
        if oc != 'true':
            return 'mismatch' if pin == 'Legal' else 'pending'
        return 'improved' if pin.startswith('LegalPending') else 'ok'
    if oc == 'true' or fate == 'valid' or (oc == 'refused' and 'Unbuilt' not in pin):
        return 'mismatch'
    if checked:
        return 'pending'
    if pin.endswith('Hole') or ('Unbuilt' in pin and oc == 'false'):
        return 'improved'
    return 'ok'


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    andc = sys.argv[1]
    counts = Counter()
    with tempfile.TemporaryDirectory(prefix='oc_pinscan_') as tmp:
        path = Path(tmp) / 'row.and'
        for test, name, source, pin, func in programs():
            path.write_text(source)
            try:
                checked, oc = judge(andc, path)
                fate = census_fate(andc, path, func) if func else None
                result = classify(pin, checked, oc, fate)
                detail = f'check={checked} oc={oc}' + (f' fate={fate}' if func else '')
            except ValueError as err:
                result, detail = 'mismatch', str(err)
            counts[result] += 1
            if result in ('mismatch', 'improved'):
                print(f'{test}:{name}: {result}: {pin}; {detail}')
    rows = sum(counts.values())
    if not rows:
        sys.exit('no ownership rows found')
    print(f"{rows} rows, {counts['mismatch']} mismatches, "
          f"{counts['improved']} improved, {counts['pending']} pending")
    return 1 if counts['mismatch'] else 0


if __name__ == '__main__':
    sys.exit(main())
