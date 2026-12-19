#!/usr/bin/env python3
"""Evaluate every pinned ownership row with one compiler and list all
mismatches, not only the first.

    python3 tools/oc_pinscan.py ANDLANG

The cargo tests in stage0/tests/ownership_*.rs loop over their rows and stop
at the first failing assertion, so one failing row hides any later ones.
This scans all full-source rows:

- `ownership_batches/*.rs`: rows (name, source, want, census fate,
  checked, function), the census fate read for that function;
- the other ownership files: rows (name, source, want, checked) whose
  source is a whole program (rows built from a template are skipped).

For each row it runs `check`, `oc` and (batch rows) `oc-census`. It flags
any difference from the pin, and any row the checker rejects where `oc`
says true. It exits 1 if anything is flagged.
"""
import re
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TESTS = ROOT / 'stage0' / 'tests'
SIX = re.compile(r'\(\s*"(\w+)",\s*"((?:[^"\\]|\\.)*)",\s*"(\w+)",\s*"(\w+)",\s*(true|false),\s*"([^"]+)",?\s*\)', re.S)
FOUR = re.compile(r'\("(\w+)", "((?:[^"\\]|\\.)*)", "(true|false|refused)", (true|false)\)')


def unescape(text):
    return text.encode().decode('unicode_escape')


def judge(andc, path):
    checked = subprocess.run([andc, 'check', '--error-format=short', str(path)], capture_output=True).returncode == 0
    out = subprocess.run([andc, 'oc', '--error-format=short', str(path)], capture_output=True, text=True)
    text = out.stdout + out.stderr
    verdict = 'true' if 'result after = true.' in text else 'false' if 'result after = false.' in text else 'refused'
    return checked, verdict


def census_fate(andc, path, target):
    out = subprocess.run([andc, 'oc-census', '--error-format=short', str(path)], capture_output=True, text=True).stdout
    for line in out.splitlines():
        f = line.split('\t')
        if f[0] == 'CENSUS' and f[4].endswith(':' + target):
            return f[1]
    return '?'


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    andc = sys.argv[1]
    bad = rows = 0
    with tempfile.TemporaryDirectory(prefix='oc_pinscan_') as tmp:
        path = Path(tmp) / 'row.and'
        for test in sorted(TESTS.glob('ownership_batches/*.rs')):
            for m in SIX.finditer(test.read_text()):
                rows += 1
                name, want, fate, func = m.group(1), m.group(3), m.group(4), m.group(6)
                want_checked = m.group(5) == 'true'
                path.write_text(unescape(m.group(2)))
                checked, verdict = judge(andc, path)
                got_fate = census_fate(andc, path, func)
                unsafe = not checked and verdict == 'true'
                if (checked, verdict, got_fate) != (want_checked, want, fate) or unsafe:
                    bad += 1
                    print(f'{test.name}:{name}: pinned check={want_checked} oc={want} fate={fate}; '
                          f'got check={checked} oc={verdict} fate={got_fate}{" UNSAFE" if unsafe else ""}')
        for test in sorted(TESTS.glob('ownership_*.rs')):
            if test.name == 'ownership_batches.rs':
                continue
            for m in FOUR.finditer(test.read_text()):
                source = unescape(m.group(2))
                if 'fn main' not in source:
                    continue
                rows += 1
                path.write_text(source)
                checked, verdict = judge(andc, path)
                want, want_checked = m.group(3), m.group(4) == 'true'
                unsafe = not checked and verdict == 'true'
                if (checked, verdict) != (want_checked, want) or unsafe:
                    bad += 1
                    print(f'{test.name}:{m.group(1)}: pinned check={want_checked} oc={want}; '
                          f'got check={checked} oc={verdict}{" UNSAFE" if unsafe else ""}')
    print(f'{rows} rows, {bad} mismatches')
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main()
