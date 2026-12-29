#!/usr/bin/env python3
"""Verify a Gate 3 (`oc`) change on the current tree before it is pushed.

    python3 tools/oc_verify.py CANDIDATE BASE_CENSUS [--stage0 ANDLANG] [--out DIR]

CANDIDATE is a self-hosted compiler built from exactly this tree; BASE_CENSUS
is the `oc-census --blockers` output of main, which this tree is compared
against. Every stage must pass, in this order, and the first failure stops
the run with exit status 1:

1. both checkers accept `compiler/` (stage0, then the candidate);
2. `cargo fmt --check` and the size limits;
3. the ownership suites, run with the candidate (ANDLANG_TEST_STAGE1);
4. `cargo clippy --tests -- -D warnings`;
5. `oc` parity: no checked-in oracle (ORACLES in
   stage0/tests/ownership_graph.rs) whose verdict is false, and no
   `formal/cases/ownership/*.bad.and` pair, gets `result after = true`;
   the old lowering (`og`) still gives every good pair true and every bad
   pair false (or a checker error);
6. tools/oc_pinscan.py: every pinned row, with no mismatch;
7. the census of `compiler/` (tools/oc_census_sharded.py): no function
   valid in BASE_CENSUS is lost, and none becomes rejected or over budget.
   A function absent from the new census whose definition is gone from
   its module's source is reported as deleted, not lost.

It prints one line per stage and the measured numbers a commit message may
quote. Logs and the new census go to DIR (default target/oc-verify).
"""
import argparse
import concurrent.futures
import os
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SUITES = ['ownership_still', 'ownership_values', 'ownership_rules', 'ownership_batches',
          'ownership_elements', 'ownership_slices', 'ownership_census', 'ownership_foreign', 'ownership_mir',
          'ownership_graph', 'size_limits']
ORACLE = re.compile(r'\("([\w/.]+)", "(\w+)", "(true|false)"\)')
VERDICT = re.compile(r'result after = (true|false)\.')


def fail(what, log=None):
    print(f'FAIL {what}' + (f' (see {log})' if log else ''))
    sys.exit(1)


def run(args, log, env=None):
    with open(log, 'w') as f:
        return subprocess.run(args, cwd=ROOT, stdout=f, stderr=subprocess.STDOUT, env=env).returncode


def verdict(andc, mode, path):
    """`true`, `false`, `refused` (exit 3), or `error` (no verdict)."""
    r = subprocess.run([andc, mode, '--error-format=short', path], cwd=ROOT, capture_output=True, text=True)
    m = VERDICT.findall(r.stdout)
    if m:
        return m[-1]
    return 'refused' if r.returncode == 3 else 'error'


def parity(andc):
    text = (ROOT / 'stage0' / 'tests' / 'ownership_graph.rs').read_text()
    block = text[text.index('const ORACLES'):]
    block = block[:block.index('];')]
    oracles = ORACLE.findall(block)
    if len(oracles) != block.count('("') or not oracles:
        fail(f'parity: parsed {len(oracles)} of {block.count(chr(40) + chr(34))} ORACLES rows')
    pairs = sorted(p.name[:-len('.good.and')] for p in (ROOT / 'formal' / 'cases' / 'ownership').glob('*.good.and'))
    jobs = [('oc', f'formal/{src}.and') for src, _, _ in oracles]
    for p in pairs:
        for k in ('good', 'bad'):
            for mode in ('oc', 'og'):
                jobs.append((mode, f'formal/cases/ownership/{p}.{k}.and'))
    with concurrent.futures.ThreadPoolExecutor(max_workers=os.cpu_count() or 4) as ex:
        got = dict(zip(jobs, ex.map(lambda j: verdict(andc, j[0], j[1]), jobs)))
    unsafe, agree, false_reject, refused = [], 0, 0, 0
    for src, thy, want in oracles:
        v = got[('oc', f'formal/{src}.and')]
        if v == 'true' and want == 'false':
            unsafe.append(thy)
        elif v == want:
            agree += 1
        elif v in ('refused', 'error'):
            refused += 1
        else:
            false_reject += 1
    decided = agree + false_reject + len(unsafe)
    print(f'oracles: decided {decided} (agree {agree}, false-reject {false_reject}, UNSAFE {len(unsafe)}), refused {refused}')
    oc_bad = [p for p in pairs if got[('oc', f'formal/cases/ownership/{p}.bad.and')] == 'true']
    oc_good = sum(got[('oc', f'formal/cases/ownership/{p}.good.and')] == 'true' for p in pairs)
    og_off = [p for p in pairs if got[('og', f'formal/cases/ownership/{p}.good.and')] != 'true'
              or got[('og', f'formal/cases/ownership/{p}.bad.and')] not in ('false', 'error')]
    print(f'pairs: {len(pairs)}; oc good true {oc_good}, oc bad true {len(oc_bad)}; og as expected {len(pairs) - len(og_off)}/{len(pairs)}')
    if unsafe or oc_bad:
        fail(f'parity: oc certifies {unsafe + [p + ".bad" for p in oc_bad]}')
    if og_off:
        fail(f'parity: og pairs changed: {og_off}')


def load(path):
    d = {}
    for row in Path(path).read_text().splitlines():
        c = row.split('\t')
        if c[0] == 'CENSUS' and not c[4].startswith('std:'):
            d[(c[4], c[5])] = (c[1], c[3])
    return d


def defined(key):
    """Whether census key `u0:module:Type.name` still names a function
    defined in compiler/src/module.and."""
    parts = key.split(':')
    if len(parts) != 3:
        return True
    src = ROOT / 'compiler' / 'src' / f'{parts[1]}.and'
    if not src.exists():
        return False
    name = parts[2].rsplit('.', 1)[-1]
    return re.search(rf'\bfn {re.escape(name)}\b', src.read_text()) is not None


def census(andc, base, out):
    new = out / 'census'
    if run([sys.executable, 'tools/oc_census_sharded.py', andc, 'compiler', str(new), '8'], out / 'census.log'):
        fail('census', out / 'census.log')
    a, b = load(base), load(new)
    decided = lambda d: sum(1 for s, w in d.values() if s == 'valid' and w == '')
    deleted = [k[0] for k in a if k not in b and not defined(k[0])]
    lost = [k[0] for k, (s, _) in a.items() if s == 'valid' and b.get(k, ('', ''))[0] != 'valid' and k[0] not in deleted]
    worse = [k[0] for k, (s, _) in b.items() if s in ('rejected', 'budget') and a.get(k, ('', ''))[0] not in ('rejected', 'budget')]
    gone = f', deleted {len(deleted)} {deleted[:12]}' if deleted else ''
    print(f'census: decided {decided(a)} -> {decided(b)}, LOST {len(lost)}, newly rejected/budget {len(worse)}{gone} ({new})')
    if lost or worse:
        fail(f'census: lost {lost[:12]}, newly rejected/budget {worse[:12]}')


def main():
    sys.stdout.reconfigure(line_buffering=True)
    ap = argparse.ArgumentParser()
    ap.add_argument('candidate')
    ap.add_argument('base_census')
    ap.add_argument('--stage0', default=str(ROOT / 'target' / 'debug' / 'andlang'))
    ap.add_argument('--out', default=str(ROOT / 'target' / 'oc-verify'))
    a = ap.parse_args()
    andc = str(Path(a.candidate).resolve())
    out = Path(a.out)
    out.mkdir(parents=True, exist_ok=True)
    for name, cmd in [('stage0 check', [a.stage0, 'check', '--error-format=short', 'compiler']),
                      ('candidate check', [andc, 'check', '--error-format=short', 'compiler']),
                      ('fmt', ['cargo', 'fmt', '--check']),
                      ('size limits', ['cargo', 'test', '-q', '--test', 'size_limits'])]:
        log = out / (name.replace(' ', '_') + '.log')
        if run(cmd, log):
            fail(name, log)
        print(f'{name} ok')
    env = dict(os.environ, ANDLANG_TEST_STAGE1=andc)
    cmd = ['cargo', 'test', '--no-fail-fast'] + [x for s in SUITES for x in ('--test', s)] + ['--', '--test-threads=2']
    if run(cmd, out / 'suites.log', env):
        fail('suites', out / 'suites.log')
    print('suites exit 0')
    if run(['cargo', 'clippy', '-q', '--tests', '--', '-D', 'warnings'], out / 'clippy.log'):
        fail('clippy', out / 'clippy.log')
    print('clippy exit 0')
    parity(andc)
    if run([sys.executable, 'tools/oc_pinscan.py', andc], out / 'pinscan.log'):
        fail('pinscan', out / 'pinscan.log')
    print((out / 'pinscan.log').read_text().strip().splitlines()[-1])
    census(andc, a.base_census, out)
    print('VERIFY OK')


if __name__ == '__main__':
    main()
