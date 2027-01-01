"""Untrusted producer of the two small debit proof scripts."""
import json
import sys
from pathlib import Path

from goals import PREMISES, PROFILE, load, obligations


def submit(folder, case):
    identity, model = load(folder, case)
    proofs = {}
    for key, goal in obligations(model, case == 'strong').items():
        if goal.endswith('→ True'):
            script = 'intros; trivial'
        elif goal.startswith('∀'):
            script = 'intros; omega'
        else:
            script = 'decide'
        proofs[key] = dict(goal=goal, proof=script)
    return dict(profile=PROFILE, premises=PREMISES, identity=identity, proofs=proofs)


if __name__ == '__main__':
    core, output = map(Path, sys.argv[1:])
    with output.open('x') as dest:
        json.dump({k: submit(core, k) for k in ('strong', 'weak')}, dest, indent=2,
                  ensure_ascii=False)
        dest.write('\n')
