"""Frozen external behavior and input corpus. Index UTF-8 bytes, never code points."""
from itertools import product

MAX = 2**64 - 1
TEXTS = [''.join(x) for n in range(6) for x in product('a\n', repeat=n)]
TEXTS.extend(['é\nx', 'a\r\nb', '界a\n', '\nλ\n'])


def cases():
    for text in TEXTS:
        size = len(text.encode())
        for start in range(size + 1):
            for limit in (*range(7), MAX):
                yield text, start, limit


def expected(text, start, limit):
    raw = text.encode()
    end = min(start + limit, len(raw))
    prefix, separator, _ = raw[start:end].partition(b'\n')
    stop = start + len(prefix)
    return end, stop, stop + len(separator)


# Overflow-boundary cases for arithmetic alone. No huge strings allocated.
ARITH = [(MAX, MAX, MAX), (MAX, MAX - 1, 20), (MAX, MAX - 1, 1),
         (MAX, 0, MAX), (MAX, MAX - 5, 4), (0, 0, MAX)]
