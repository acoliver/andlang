"""Trusted goal reconstruction for the fixed #324 signed-i64 fragment."""
from hashlib import sha256
from pathlib import Path

from decode import decode, require


CASES = Path(__file__).resolve().parents[1] / 'cases' / 'adequacy'
PINS = {
    'strong': ('a4054adb449057d99f88c1b1a7deaeb8167e0fc9325d8e5e66da0963f38a06ea',
               '8e2b9cc36e22abf0281074c4ad735b80ec63abb9a8fce10ca02e87c3e6aa1e90'),
    'weak': ('bf5750b86ae1573309f9a4fce8e5b1320dfdbc78b3e1a42572771b0d85d416dc',
             '9290aa0883fe4d688ea929f7ec62b945cc3262522da07ebb52c1ceb8e58b725a'),
    'stale': ('15622e47581da03ab70528799ff18b524537c8ef9bec61b54c8edb8fc69bd740',
              '1d91f2aaad31d57191b496a3992a99f376b76c8da634eb28eaef864d524a5077'),
}
PROFILE = 'debit-1/i64/checked/contracts-all/lean-4.10.0'
PREMISES = ['front', 'checked Core validator and listing decoder',
            'i64 and control-flow model corresponds to runtime']


def load(folder, case):
    module = 'application_debit_weak' if case == 'weak' else 'application_debit'
    source = (CASES / (module + '.and')).read_bytes()
    if case == 'stale':
        fee = b'ensures result >= 0 && result == balance - withdrawal - fee'
        require(source.count(fee) == 1, 'expected one fee clause')
        source = source.replace(fee, fee.removesuffix(b' - fee'))
    core = (folder / (case + '.core')).read_bytes()
    pins = sha256(source).hexdigest(), sha256(core).hexdigest()
    require(pins == PINS[case], 'unrecognized source or Core: ' + case)
    model = decode(source.decode(), core.decode(), module)
    require(model['args'] == [100, 30, 2], 'unexpected call')
    return dict(source=pins[0], core=pins[1], provider='u0:' + module + ':debit'), model


def fits(x):
    return f'(-9223372036854775808 ≤ {x} ∧ {x} ≤ 9223372036854775807)'


def both(*parts):
    return '(' + ' ∧ '.join(parts) + ')'


def lower(expr, env):
    """Return a total mathematical expression and its separate safety conditions."""
    if isinstance(expr, str):
        return env[expr], []
    if isinstance(expr, int):
        return f'({expr} : Int)', []
    op, left, right = expr
    a, da = lower(left, env)
    b, db = lower(right, env)
    if op == '&&':
        return both(a, b), da + [f'({a} → {check})' for check in db]
    symbol = {'>=': '≥', '<=': '≤', '<': '<', '>': '>', '==': '=', '-': '-'}[op]
    value = f'({a} {symbol} {b})'
    return value, da + db + ([fits(value)] if op == '-' else [])


def obligations(model, strong):
    a, b = model['requires']
    env = dict(b='b', w='w', f='f', r='r')
    pre0, d0 = lower(a, env)
    pre1, d1 = lower(b, env)
    body, db = lower(model['body'], env)
    post, dp = lower(model['ensures'], env)
    holds, _ = lower(model['ensures'], dict(env, r=body))
    inputs = both(*(fits(x) for x in 'bwf'))
    entry = both(inputs, pre0, pre1)
    any_result = both(entry, fits('r'))
    goals = {}

    def universal(name, premise, conclusion, variables='b w f'):
        goals[name] = f'∀ {variables} : Int, {premise} → {conclusion}'

    # Reads and i64 literals are total at a typed entry. Record even empty WDs.
    universal('requires0Defined', inputs, both(*d0) if d0 else 'True')
    universal('requires1Defined', both(inputs, pre0), both(*d1) if d1 else 'True')
    universal('bodyDefined', entry, both(*db) if db else fits(body))
    universal('ensures0Defined', any_result, both(*dp) if dp else 'True', 'b w f r')
    universal('ensures0Holds', entry, holds)
    if strong:
        # The policy comes from outside the provider and its postcondition.
        universal('feeLaw', both(any_result, post), 'r = b - w - f', 'b w f r')

    actual = {k: f'({n} : Int)' for k, n in zip('bwf', model['args'])}
    x, y, z = (actual[k] for k in 'bwf')
    p, checks0 = lower(a, actual)
    q, checks1 = lower(b, actual)
    value, checks = lower(model['body'], actual)
    goals['callAllowed'] = both(fits(x), fits(y), fits(z), *checks0, p, *checks1, q)
    expected = 68 if strong else 70
    on_return, safe = lower(model['ensures'], dict(actual, r=value))
    goals['returns'] = both(*checks, f'{value} = {expected}', *safe, on_return)
    for candidate in (68, 70):
        result = f'({candidate} : Int)'
        permitted, safe = lower(model['ensures'], dict(actual, r=result))
        verdict = f'¬ {permitted}' if strong and candidate == 70 else permitted
        relation = '=' if candidate == 68 else '≠'
        goals[f'candidate{candidate}'] = both(fits(result), *safe, verdict,
                                            f'{result} {relation} {x} - {y} - {z}')
    return goals
