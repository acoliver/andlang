"""Negative replay cases. Use only external inputs. Never invoke a compiler."""
import copy
import json
import sys
from pathlib import Path

from decode import decode, require
from goals import CASES, load, obligations
from prepare import Stale, reconstruct, unique


def reject(label, action, reason, error=ValueError):
    try:
        action()
    except error as exc:
        require(reason in str(exc), f'{label}: unexpected reason: {exc}')
        print(f'rejected {label}: {exc}')
        return
    raise AssertionError(f'accepted {label}')


def controls(folder, bundle):
    identity, edit = load(folder, 'stale')
    _, original = load(folder, 'strong')
    require([k for k in edit if edit[k] != original[k]] == ['ensures'], 'edit scope')
    before, after = obligations(original, True), obligations(edit, True)
    changed = {k for k in before if before[k] != after[k]}
    require(changed == {'ensures0Defined', 'ensures0Holds', 'feeLaw', 'returns',
                        'candidate68', 'candidate70'}, 'wrong goal dependency set')
    print('changed:', ', '.join(sorted(changed)))
    reject('fee edit', lambda: reconstruct(folder, bundle, True), 'changed', Stale)
    relabeled = copy.deepcopy(bundle)
    relabeled['strong']['identity'] = identity
    reject('new pins with old proof', lambda: reconstruct(folder, relabeled, True),
           'substituted goal: strong_ensures0Defined')
    relabeled['strong']['proofs']['ensures0Defined']['goal'] = after['ensures0Defined']
    reject('stale clause under new pins', lambda: reconstruct(folder, relabeled, True),
           'substituted goal: strong_ensures0Holds')

    swapped = copy.deepcopy(bundle)
    swapped['strong'] = bundle['weak']
    reject('provider swap', lambda: reconstruct(folder, swapped), 'changed', Stale)
    missing = copy.deepcopy(bundle)
    del missing['strong']['proofs']['feeLaw']
    reject('missing fee law', lambda: reconstruct(folder, missing), 'unexpected record')
    hidden = copy.deepcopy(bundle)
    hidden['weak']['premises'].remove('front')
    reject('hidden front', lambda: reconstruct(folder, hidden), 'premises changed')
    forged = copy.deepcopy(bundle)
    forged['strong']['proofs']['returns']['proof'] = 'sorry'
    reject('arbitrary Lean', lambda: reconstruct(folder, forged), 'unsupported proof')

    # Exercise the decoder below the file pins. Preserve clause text and sites.
    module = 'application_debit'
    source = (CASES / (module + '.and')).read_text()
    core = (folder / 'strong.core').read_text()
    for old, new, reason in [
        ('v14 = load s2', 'v14 = load s1', 'source and decoded Core disagree'),
        ('v7 = load s3', 'v7 = load s2', 'source and decoded Core disagree'),
        ('call f3(v6, v7, v8)', 'call f3(v7, v6, v8)', 'expected'),
        ('branch v0 ? 1 : 2', 'branch v0 ? 2 : 1', 'expected'),
        ('predicate 4 clause 2', 'predicate 4 clause 1', 'expected'),
        ('ret v24', 'ret v23', 'expected'),
    ]:
        require(core.count(old) == 1, 'not a single edit: ' + old)
        reject(new, lambda: decode(source, core.replace(old, new), module), reason)


if __name__ == '__main__':
    directory, evidence = map(Path, sys.argv[1:])
    controls(directory, json.loads(evidence.read_bytes(), object_pairs_hook=unique))
