#!/usr/bin/env python3
"""Run `andlang oc-census --shard K/N` in N parallel processes and merge the
shards into the output of one serial `oc-census --blockers` run.

    python3 tools/oc_census_sharded.py ANDLANG TARGET OUT [N]

Each shard validates only the functions with `k % N == K` and prints one
`SHARD` line per function (fate, detail, key, kind, whether it is an
instance of an unchecked definition, callee indices, the C symbols it calls
itself under foreign premises). Shard 0 also prints
the program-wide `CENSUS generic` lines. This script only lays those out:
the closure ("everything they reach valid"), the `FOREIGN` lines and the
`BLOCKED` lines follow
compiler/src/oc_census.and (`closure`, `report`, `blocked`), and
stage0/tests/ownership_census.rs checks that the result is byte for byte the
serial output, so a change on either side that is not mirrored fails there.
Shard output goes through files, not pipes, so a large shard cannot block.
"""
import os
import subprocess
import sys
import tempfile
import time


def unfield(text):
    """Undo oc_census `field`: the census key in a `BLOCKED` line is raw."""
    out, i = [], 0
    while i < len(text):
        if text[i] == '\\' and i + 1 < len(text):
            out.append({'t': '\t', 'n': '\n', 'r': '\r', '\\': '\\'}.get(text[i + 1], text[i + 1]))
            i += 2
        else:
            out.append(text[i])
            i += 1
    return ''.join(out)


def run_shards(andc, target, n):
    tmp = tempfile.mkdtemp(prefix='oc_shard_')
    procs = []
    for i in range(n):
        out_path, err_path = os.path.join(tmp, f'{i}.out'), os.path.join(tmp, f'{i}.err')
        out, err = open(out_path, 'w'), open(err_path, 'w')
        p = subprocess.Popen([andc, 'oc-census', '--error-format=short', '--shard', f'{i}/{n}', target], stdout=out, stderr=err)
        procs.append((i, p, out, err, out_path, err_path))
    texts = []
    try:
        for i, p, out, err, out_path, err_path in procs:
            rc = p.wait()
            out.close()
            err.close()
            if rc != 0:
                sys.exit(f'shard {i}/{n} failed (status {rc}):\n{open(err_path).read()}')
            texts.append(open(out_path).read())
    finally:
        for _, _, _, _, out_path, err_path in procs:
            for path in (out_path, err_path):
                if os.path.exists(path):
                    os.unlink(path)
        os.rmdir(tmp)
    return texts


def reached(rows, k):
    """The functions `k` reaches, itself included."""
    seen, stack = {k}, [k]
    while stack:
        for c in rows[stack.pop()]['calls']:
            if c not in seen:
                seen.add(c)
                stack.append(c)
    return seen


def merge(texts):
    rows, generic = {}, []
    for text in texts:
        for line in text.splitlines():
            if line.startswith('CENSUS\tgeneric\t'):
                generic.append(line)
            elif line.startswith('SHARD\t'):
                f = line.split('\t')
                calls = [int(c) for c in f[8].split(',') if c]
                foreign = [s for s in f[9].split(',') if s]
                rows[int(f[1])] = {'what': f[2], 'fn': f[3], 'detail': f[4], 'key': f[5], 'kind': f[6], 'unchecked': f[7] == '1', 'calls': calls, 'foreign': foreign}
    n = len(rows)
    if set(rows) != set(range(n)):
        sys.exit(f'shards do not cover the functions: {sorted(set(range(max(rows, default=-1) + 1)) - set(rows))}')
    settled = [rows[k]['what'] == 'valid' and not rows[k]['unchecked'] for k in range(n)]
    closed = list(settled)
    changed = True
    while changed:
        changed = False
        for k in range(n):
            if closed[k] and any(not closed[c] for c in rows[k]['calls']):
                closed[k] = False
                changed = True
    anywhere = any(rows[k]['foreign'] for k in range(n))
    symbols = [sorted({s for j in reached(rows, k) for s in rows[j]['foreign']}) if anywhere else [] for k in range(n)]
    lines = list(generic)
    admitted = 0
    counts = dict.fromkeys(['valid', 'whole', 'rejected', 'budget', 'escapes', 'refused', 'unknown'], 0)
    library = 0
    for k in range(n):
        r = rows[k]
        if r['kind'].startswith('std '):
            library += 1
        detail = r['detail']
        if r['what'] == 'valid':
            under = closed[k] and bool(symbols[k])
            detail = 'foreign' if under else '' if closed[k] else 'open'
            admitted += under
            counts['whole'] += closed[k] and not under
        counts[r['what']] += 1
        lines.append(f"CENSUS\t{r['what']}\t{r['fn']}\t{detail}\t{r['key']}\t{r['kind']}")
    libs = f'; library functions {library}' if library else ''
    prem = f'; valid under foreign premises {admitted}' if admitted else ''
    lines.append(f"oc-census: {n} functions: valid {counts['valid']} ({counts['whole']} with everything they reach valid), "
                 f"rejected {counts['rejected']}, budget {counts['budget']}, escapes {counts['escapes']}, "
                 f"refused {counts['refused']}, unknown {counts['unknown']}; generic definitions {len(generic)}{libs}{prem}")
    for k in range(n):
        if symbols[k]:
            lines.append(f"FOREIGN\t{unfield(rows[k]['key'])}\t{','.join(symbols[k])}")
    for k in range(n):
        if closed[k]:
            continue
        # Every row lists its callees: a refused function's are read from
        # its source (oc_census `source_calls`), so a blocker behind one is
        # still found. The set is printed whole, in the census's order.
        text = ','.join(unfield(rows[j]['key']) for j in sorted(reached(rows, k)) if not settled[j])
        lines.append(f"BLOCKED\t{unfield(rows[k]['key'])}\t{text}")
    return '\n'.join(lines) + '\n'


def main():
    if len(sys.argv) not in (4, 5):
        sys.exit(__doc__)
    andc, target, out_file = sys.argv[1:4]
    n = int(sys.argv[4]) if len(sys.argv) == 5 else 8
    start = time.time()
    merged = merge(run_shards(andc, target, n))
    with open(out_file, 'w') as f:
        f.write(merged)
    summary = next(l for l in merged.splitlines() if l.startswith('oc-census:'))
    print(f'{n} shards in {time.time() - start:.1f}s: {summary}')


if __name__ == '__main__':
    main()
