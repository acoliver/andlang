"""Run the frozen v1 trial with a self-hosted Andlang compiler. Python 3.10+."""
import argparse
import difflib
import hashlib
import json
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

import harness
import oracle
import reader as r

ROOT = Path(__file__).resolve().parent
REPO = ROOT.parents[1]
LOCK = {
    'claims.and.in': '9ac6942f8f5a4d2d862ebc9930d8444f624a8c6e3a94f384f0242932fd67f4ae',
    'oracle.py': '486e01fc0867e7e9443aa38f89578dbc4e83f4041475d14009a7780541857eba',
    'protocol.md': 'ec22e65c3bc3e8f8890c0596e2b3c7565b6bd999b9f350a37f414225d3a149a7',
}
EARLY = r.SCAN_A.replace('break', 'return pos')
APPLICATIONS = {'forward': r.source(), 'reverse': r.source(r.SCAN_B), 'early': r.source(EARLY)}
FAULTS = {
    'window_end': r.source(window=r.WINDOW.replace('return size', 'return start')),
    'line_end': r.source(r.SCAN_A.replace('break', 'return end')),
    'advance': r.source(client=r.CLIENT.replace('pos + 1', 'pos')),
}
INVALID = {'window_end': 'window_end(0, 1, 1)', 'line_end': 'line_end("", 0, 1)',
           'advance': 'advance("", 1, 1)'}


def require(ok, detail):
    if not ok:
        raise RuntimeError(str(detail))


def digest(text):
    return hashlib.sha256(text.encode()).hexdigest()


def loc(src):
    return sum(bool(line.strip()) for line in src.splitlines())


def edits(old, new):
    diff = list(difflib.ndiff(old.splitlines(), new.splitlines()))
    return {k: sum(s.startswith(sign) for s in diff)
            for k, sign in [('added', '+ '), ('removed', '- ')]}


def metrics():
    helpers, code = r.source().split('fn window_end(', 1)
    clauses = [x for x in code.splitlines() if x.strip().startswith(('requires ', 'ensures '))]
    app = loc(code) - len(clauses)
    return dict(application_loc=app, direct_clauses=len(clauses), helper_loc=loc(helpers),
                direct_clauses_per_100_loc=round(100 * len(clauses) / app, 2),
                all_spec_loc_per_100_loc=round(100 * (len(clauses) + loc(helpers)) / app, 2),
                forward_to_reverse=edits(r.source(), r.source(r.SCAN_B)),
                forward_to_early=edits(r.source(), r.source(EARLY)))


class Trial:
    def __init__(self, compiler, tmp):
        self.exe, self.tmp = compiler, tmp

    def write(self, name, text):
        path = self.tmp / (name + '.and')
        path.write_text(text)
        return path

    def run(self, path, cmd, *flags, codes=(0,)):
        p = subprocess.run([self.exe, cmd, '--error-format=short', *flags, path],
                           capture_output=True, text=True, timeout=120, cwd=self.tmp)
        require(p.returncode in codes, (cmd, path.name, p.returncode, p.stderr[:500]))
        return p

    def ownership(self, path):
        result = self.run(path, 'oc', codes=(0, 3))
        if result.returncode == 3:
            require('not yet ported:' in result.stderr, result.stderr)
            return {'status': 'unsupported', 'reason': result.stderr.strip()}
        verdict = re.findall(r'main_rows result after = (true|false)\.', result.stdout)
        require(len(verdict) == 1, 'missing or ambiguous ownership verdict')
        if verdict[0] == 'true':
            require('ownership:' not in result.stderr, result.stderr)
            return {'status': 'accepted'}
        require('rejected at PC' in result.stderr, result.stderr)
        return {'status': 'rejected', 'reason': result.stderr.strip()}

    def exercise(self, path, cmd, level):
        return self.run(path, cmd, '--contracts=' + level).stdout.splitlines()

    def failure(self, path, kind, name):
        p = self.run(path, 'interp', '--contracts=all', codes=(101,))
        require('panic: ' + kind + ' failed:' in p.stderr and 'in ' + name + ',' in p.stderr,
                p.stderr)
        return p.stderr.splitlines()[0]

    def positive(self, path, expected):
        self.run(path, 'check')
        pilot = self.ownership(path)
        census = self.run(path, 'oc-census').stdout.splitlines()
        rows = [line.split('\t') for line in census if line.startswith('CENSUS\t')]
        require(len(rows) >= 5 and census[-1].startswith('oc-census:'), census)
        for cmd in ('interp', 'run'):
            for level in ('all', 'none'):
                lines = self.exercise(path, cmd, level)
                require(lines == expected, (path.name, cmd, level, 'oracle mismatch'))
        return dict(check='passed', ownership=pilot, census=census[-1],
                    open=[a[4].split(':')[-1] for a in rows if a[3] == 'open'],
                    passed=['interp/all', 'interp/none', 'run/all', 'run/none'])

    def controls(self, cases, expected):
        out = {}
        for name, body in FAULTS.items():
            path = self.write('bad_' + name, body + harness.harness())
            self.run(path, 'check')
            lines = self.exercise(path, 'interp', 'none')
            require(len(lines) == len(expected), 'missing output')
            wrong = [i for i, (x, y) in enumerate(zip(lines, expected)) if x != y]
            require(wrong and wrong[0] < len(cases), 'missed fault in ' + name)
            i = wrong[0]
            msg = self.failure(path, 'postcondition', name)
            bad = self.write('pre_' + name, r.source() +
                             '\nfn main() {\n    const n = ' + INVALID[name] +
                             '\n    println("{n}")\n}\n')
            pre = self.failure(bad, 'precondition', name)
            out[name] = dict(ownership=self.ownership(path), postcondition=msg,
                             precondition=pre, mismatches=len(wrong),
                             first_input=cases[i], expected=expected[i], observed=lines[i])
        path = self.write('borrow', (ROOT / 'bad-borrow.and').read_text())
        check = self.run(path, 'check', codes=(1,))
        require('E0601' in check.stderr, check.stderr)
        borrow = self.ownership(path)
        require(borrow['status'] == 'rejected', borrow)
        return out, borrow

    def measure(self):
        cases = list(oracle.cases())
        expected = harness.expected_lines()
        require(len(cases) == 2736 and len(expected) == 2742, 'domain changed')
        sources = {k: self.write(k, v + harness.harness()) for k, v in APPLICATIONS.items()}
        rows = {k: self.positive(p, expected) for k, p in sources.items()}
        print('Application runs complete', file=sys.stderr)
        controls, borrow = self.controls(cases, expected)
        inv = r.source().replace('while pos < end {',
                                 'while pos < end\n        invariant start <= pos && pos <= end\n    {')
        path = self.write('invariant', inv + harness.harness())
        check = self.run(path, 'check', codes=(0, 1))
        if check.returncode:
            require('E0200' in check.stderr and 'loop contracts' in check.stderr, check.stderr)
        # A new verifier needs its own replay adapter. Refuse to guess its verdict format.
        v = self.run(sources['forward'], 'verify', codes=(0, 1, 2, 3))
        require(v.returncode == 2 and 'unknown command `verify`' in v.stderr,
                'verify changed. Add goal identities and replay checks before scoring.')
        return dict(schema=1, frozen=LOCK, metrics=metrics(), cases=len(cases),
                    arithmetic_edges=len(oracle.ARITH), oracle_sha256=digest('\n'.join(expected)),
                    revisions=rows, functional_controls=controls, borrow_control=borrow,
                    loop_invariant='unsupported E0200' if check.returncode else 'parsed',
                    static=dict(status='verify unavailable', requested_functions=list(INVALID),
                                generated_obligations=None, automatic_discharge_percent=None,
                                proof_maintenance_edits=None))


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('compiler', type=Path)
    ap.add_argument('--emit', choices=APPLICATIONS)
    args = ap.parse_args()
    for path, sha in LOCK.items():
        require(digest((ROOT / path).read_text()) == sha, 'changed protocol input ' + path)
    snapshot = (ROOT / 'reader.and').read_text()
    require(snapshot.startswith(APPLICATIONS['forward'] + '\nfn main()'), 'stale example')
    if args.emit:
        print(APPLICATIONS[args.emit] + harness.harness(), end='')
        return
    os.environ.setdefault('ANDLANG_STD_DIR', str(REPO / 'stage0/std'))
    os.environ.setdefault('ANDLANG_RUNTIME_DIR', str(REPO / 'stage0/runtime'))
    with tempfile.TemporaryDirectory() as tmp:
        results = Trial(args.compiler.resolve(), Path(tmp)).measure()
        print(json.dumps(results, indent=2, sort_keys=True))


if __name__ == '__main__':
    main()
