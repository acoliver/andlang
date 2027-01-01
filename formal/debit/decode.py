"""Decode only the checked, acyclic debit listings. No clause text as code."""
import re


CLAUSES = ('requires.0', 'requires.1', 'ensures.0')
NAMES = ('main', 'debit', *('debit.predicate.' + c for c in CLAUSES))
OPS = {'sub.i64': '-', 'le': '<=', 'lt': '<', 'ge': '>=', 'gt': '>', 'eq': '=='}


def require(ok, message):
    if not ok:
        raise ValueError(message)


def source_expr(expr):
    if isinstance(expr, int):
        return str(expr)
    if isinstance(expr, str):
        return dict(b='balance', w='withdrawal', f='fee', r='result')[expr]
    op, a, b = expr
    # The source fragment has left-associated subtraction and conjunction only.
    if op in ('-', '&&'):
        require(not isinstance(b, tuple) or b[0] != op, 'right association')
    return f'{source_expr(a)} {op} {source_expr(b)}'


class Listing:
    def __init__(self, text):
        self.rows = text.splitlines()
        self.i = 0

    def take(self, pattern):
        require(self.i < len(self.rows), 'truncated Core')
        line = self.rows[self.i]
        self.i += 1
        m = re.fullmatch(pattern, line)
        require(m, f'Core line {self.i}: {line!r}, expected {pattern}')
        return m.groups()

    def exact(self, text):
        self.take(re.escape(text))

    def at(self, prefix):
        return self.i < len(self.rows) and self.rows[self.i].startswith(prefix)

    def header(self, module, labels):
        self.exact('core entry=0')
        self.lits = []
        for i in range(7):
            n, = self.take(rf'  lit {i} int ([0-9]+) i64')
            require(int(n) < 2**63, 'literal outside i64')
            self.lits.append(int(n))
        for i, clause in enumerate(CLAUSES):
            self.exact(f'  clause {i} {clause} of u0:{module}:debit "{labels[i]}"')
        for i, name in enumerate(NAMES):
            self.exact(f'  owner {i} "u0:{module}:{name}"')
        for i in range(3):
            self.exact(f'  predicate {i+2} clause {i}')
        # Locations are covered by the listing pin. They are not operands.
        while self.at('  site '):
            self.take(r'  site [0-4]:\d+:\d+ "[^"]+"')

    def function(self, i, arity, slots):
        params = ' '.join(f's{j}' for j in range(arity))
        prefix = f'  fn {i} {NAMES[i]} source={int(i == 0)} params=[{params}] slots={slots}'
        n, = self.take(re.escape(prefix) + r' values=(\d+) entry=0')
        self.total = int(n)
        self.next = 0

    def end(self):
        require(self.total == self.next, 'wrong SSA frame size')

    def block(self, i):
        self.exact(f'    block {i}')

    def ins(self, text):
        self.exact('      ' + text)

    def value(self, rhs):
        name = f'v{self.next}'
        self.next += 1
        self.ins(f'{name} = {rhs}')
        return name

    def main(self):
        self.function(0, 0, 0)
        self.block(0)
        for i in range(3):
            self.value(f'const {i} [sem.desugar.literal]')
        self.value('call f1(v0, v1, v2) [sem.desugar.call]')
        self.ins('println(v3) [sem.desugar.print]')
        self.ins('ret')
        self.end()
        return self.lits[:3]

    def expression(self, args, comparison):
        # Each straight-line expression is a postfix tree. Consume every SSA
        # definition once, including intermediate checked subtractions.
        stack = []
        while self.at(f'      v{self.next} = '):
            name = f'v{self.next}'
            self.next += 1
            rhs, = self.take(rf'      {name} = (.+)')
            load = re.fullmatch(r'load s(\d+) \[sem.desugar.read\]', rhs)
            const = re.fullmatch(r'const (\d+) \[sem.desugar.literal\]', rhs)
            if load:
                require(int(load[1]) < len(args), 'slot outside parameters')
                expr = args[int(load[1])]
            elif const:
                require(int(const[1]) < len(self.lits), 'missing literal')
                expr = self.lits[int(const[1])]
            else:
                m = re.fullmatch(r'(sub\.i64|le|lt|ge|gt|eq)\((v\d+), (v\d+)\) \[sem.desugar.ops\]', rhs)
                require(m and len(stack) >= 2, 'unsupported expression: ' + rhs)
                right, b = stack.pop()
                left, a = stack.pop()
                require((left, right) == (m[2], m[3]), 'operand order')
                expr = (OPS[m[1]], a, b)
                if expr[0] != '-':
                    require(comparison and not stack, 'unexpected comparison')
                    return name, expr
            stack.append((name, expr))
        require(not comparison and len(stack) == 1, 'missing expression')
        return stack[0]

    def gate(self, start):
        flag = self.value('contracts_on.2() [sem.desugar.intrinsic]')
        self.ins(f'branch {flag} ? {start+1} : {start+2}')

    def check(self, index, start, slots):
        self.block(start+1)
        args, operands = [], []
        while self.at(f'      v{self.next} = load '):
            slot, = self.take(rf'      v{self.next} = load s([0-3]) \[sem.desugar.read\]')
            require(int(slot) < len(slots), 'unbound call argument')
            args.append(slots[int(slot)])
            operands.append(f'v{self.next}')
            self.next += 1
        result = self.value(f'call f{index+2}({", ".join(operands)}) [sem.desugar.call]')
        bad = self.value(f'not({result}) [sem.desugar.ops]')
        self.ins(f'branch {bad} ? {start+4} : {start+5}')
        self.block(start+2)
        self.ins(f'goto {start+3}')
        return args

    def joins(self, index, start):
        self.block(start+4)
        self.ins(f'contract_fail(clause {index}, debit)')
        self.block(start+5)
        self.ins(f'goto {start+6}')
        self.block(start+6)
        self.ins(f'goto {start+3}')

    def debit(self):
        self.function(1, 3, 5)
        slots = ['b', 'w', 'f']
        self.block(0)
        self.gate(0)
        first = self.check(0, 0, slots)
        self.block(3)
        self.gate(6)
        self.joins(0, 0)
        second = self.check(1, 6, slots)
        self.block(9)
        self.ins('goto 13')
        self.joins(1, 6)
        self.block(13)
        value, body = self.expression(slots, False)
        self.ins(f'store s4, {value} [sem.desugar.jump]')
        self.ins('goto 14')
        self.block(14)
        temp = self.value('load s4 [sem.desugar.loop]')
        self.ins(f'store s3, {temp} [sem.desugar.let]')
        self.gate(14)
        post = self.check(2, 14, slots + ['r'])
        self.block(17)
        ret = self.value('load s3 [sem.desugar.read]')
        self.ins(f'ret {ret}')
        self.joins(2, 14)
        self.end()
        return body, [first, second, post]

    def predicate(self, i, args):
        # The false edge retains the saved LHS. Only the true edge evaluates RHS.
        count = 2 if i == 2 else 1
        self.function(i, len(args), len(args) + count)
        self.block(0)
        value, expr = self.expression(args, True)
        for j in range(count):
            slot = len(args) + j
            join = 2*j + 2
            self.ins(f'store s{slot}, {value} [sem.desugar.logic]')
            self.ins(f'branch {value} ? {join-1} : {join}')
            self.block(join-1)
            other, rhs = self.expression(args, True)
            self.ins(f'store s{slot}, {other} [sem.desugar.logic]')
            self.ins(f'goto {join}')
            self.block(join)
            value = self.value(f'load s{slot} [sem.desugar.logic]')
            expr = ('&&', expr, rhs)
        self.ins(f'ret {value}')
        self.end()
        return expr


def decode(source, core, module):
    lines = source.splitlines()
    require(len(lines) == 11, 'unsupported source layout')
    listing = Listing(core)
    listing.header(module, [s.strip().split(' ', 1)[1] for s in lines[1:4]])
    args = listing.main()
    body, bindings = listing.debit()
    a, b, post = [listing.predicate(i+2, binding) for i, binding in enumerate(bindings)]
    require(listing.i == len(listing.rows), 'extra Core')
    expected = ('fn debit(balance: i64, withdrawal: i64, fee: i64) -> i64\n'
                f'    requires {source_expr(a)}\n    requires {source_expr(b)}\n'
                f'    ensures {source_expr(post)}\n{{\n    {source_expr(body)}\n}}\n\n'
                'fn main() {\n    println("{debit(' + ', '.join(map(str, args)) + ')}")\n}\n')
    require(source.rstrip('\n') == expected.rstrip('\n'), 'source and decoded Core disagree')
    return dict(args=args, requires=[a, b], body=body, ensures=post)
