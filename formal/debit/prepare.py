"""Reconstruct the fixed selection, then elaborate only a closed proof language.

Success here means ready for Lean, never an evidence verdict. See Replay.lean.
"""
import json
import sys
from pathlib import Path

from goals import PREMISES, PROFILE, load, obligations


class Stale(ValueError):
    pass


def unique(pairs):
    obj = dict(pairs)
    if len(obj) != len(pairs):
        raise ValueError('duplicate key')
    return obj


def fields(obj, keys):
    if not isinstance(obj, dict) or set(obj) != set(keys):
        raise ValueError('unexpected record fields')


def reconstruct(folder, bundle, fee_edit=False):
    fields(bundle, ('strong', 'weak'))
    goals = ['import Std', 'namespace DebitGoal']
    proofs = ['import Goals', 'namespace DebitProof']
    for case in ('strong', 'weak'):
        edited = fee_edit and case == 'strong'
        identity, model = load(folder, 'stale' if edited else case)
        inventory = obligations(model, case == 'strong')
        record = bundle[case]
        fields(record, ('identity', 'premises', 'profile', 'proofs'))
        if identity != record['identity'] or record['profile'] != PROFILE:
            raise Stale(case + ': source, Core, provider or profile changed')
        if record['premises'] != PREMISES:
            raise ValueError('premises changed')
        submitted = record['proofs']
        fields(submitted, inventory)
        for key, proposition in inventory.items():
            row = submitted[key]
            fields(row, ('goal', 'proof'))
            name = case + '_' + key
            if row['goal'] != proposition:
                raise ValueError('substituted goal: ' + name)
            # No submitted names, declarations, imports or tactic extensions.
            script = row['proof']
            if script not in ('decide', 'intros; trivial', 'intros; omega'):
                raise ValueError('unsupported proof instruction: ' + name)
            goals.append(f'def {name} : Prop := {proposition}')
            proofs.append(f'theorem {name} : DebitGoal.{name} := by\n'
                          f'  unfold DebitGoal.{name}\n  {script}')
    return '\n'.join(goals + ['end DebitGoal', '']), '\n'.join(proofs + ['end DebitProof', ''])


if __name__ == '__main__':
    import argparse
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('core', type=Path)
    parser.add_argument('evidence', type=Path)
    parser.add_argument('fresh', type=Path)
    parser.add_argument('--fee-edit', action='store_true')
    args = parser.parse_args()
    try:
        data = json.loads(args.evidence.read_bytes(), object_pairs_hook=unique)
        targets, terms = reconstruct(args.core, data, args.fee_edit)
    except Stale as error:
        sys.exit('uncovered: stale evidence: ' + str(error))
    except (ValueError, OSError) as error:
        print('tool-error:', error, file=sys.stderr)
        sys.exit(3)
    args.fresh.mkdir()
    (args.fresh / 'Goals.lean').write_text(targets)
    (args.fresh / 'Proofs.lean').write_text(terms)
    print('pending kernel replay; open:', '; '.join(PREMISES))
