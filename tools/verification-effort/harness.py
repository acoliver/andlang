"""Exercise the frozen domain compactly, without generating thousands of functions."""
import json
import oracle

HARNESS = r"""
fn sample(s: str, start: usize, limit: usize) {
    const end = window_end(s.len(), start, limit)
    const stop = line_end(s, start, end)
    const next = advance(s, start, limit)
    println("{end} {stop} {next}")
}

fn exercise(s: str) {
    for start in 0..(s.len() + 1) {
        for limit in 0..7 {
            sample(s, start, limit)
        }
        sample(s, start, usize.MAX)
    }
}

fn edge(size: usize, start: usize, limit: usize) {
    const v = window_end(size, start, limit)
    println("{v}")
}

fn main() {
"""


def harness():
    calls = ['    exercise(' + json.dumps(s, ensure_ascii=False) + ')' for s in oracle.TEXTS]
    calls += [f'    edge({n}, {i}, {cap})' for n, i, cap in oracle.ARITH]
    return HARNESS + '\n'.join(calls) + '\n}\n'


def expected_lines():
    return ([' '.join(map(str, oracle.expected(*case))) for case in oracle.cases()]
            + [str(min(n, i + cap)) for n, i, cap in oracle.ARITH])
