#!/usr/bin/env python3
"""Evaluate every pinned ownership row with one compiler and list all
mismatches, not only the first.

    python3 tools/oc_pinscan.py ANDLANG

The cargo tests in stage0/tests/ownership_*.rs loop over their rows and stop
at the first failing assertion, so one failing row hides any later ones.
This scans all full-source rows:

- `ownership_batches.rs`: rows (name, source, want, census fate, checked),
  where the census fate is read for the function the test names;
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
FIVE = re.compile(r'\("(\w+)", "((?:[^"\\]|\\.)*)", "(\w+)", "(\w+)", (true|false)\)')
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
        for test in sorted(TESTS.glob('ownership_*.rs')):
            text = test.read_text()
            batches = test.name == 'ownership_batches.rs'
            for chunk in re.split(r'\n#\[test\]\nfn ', text)[1:]:
                func = chunk.split('(')[0]
                target = re.search(r'census_fate\(name, source, "([^"]+)"\)', chunk)
                for m in (FIVE if batches else FOUR).finditer(chunk):
                    source = unescape(m.group(2))
                    if not batches and 'fn main' not in source:
                        continue
                    rows += 1
                    path.write_text(source)
                    checked, verdict = judge(andc, path)
                    if batches:
                        want, fate, want_checked = m.group(3), m.group(4), m.group(5) == 'true'
                        got_fate = census_fate(andc, path, target.group(1)) if target else '?'
                    else:
                        want, fate, want_checked = m.group(3), None, m.group(4) == 'true'
                        got_fate = None
                    unsafe = not checked and verdict == 'true'
                    if (checked, verdict, got_fate) != (want_checked, want, fate) or unsafe:
                        bad += 1
                        print(f'{test.name}:{func}:{m.group(1)}: pinned check={want_checked} oc={want}'
                              f'{" fate=" + fate if fate else ""}; got check={checked} oc={verdict}'
                              f'{" fate=" + got_fate if got_fate else ""}{" UNSAFE" if unsafe else ""}')
    print(f'{rows} rows, {bad} mismatches')
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main()
