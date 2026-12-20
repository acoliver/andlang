"""Source fragments for the trial. Only the scanner changes in revision B."""
from pathlib import Path

ROOT = Path(__file__).resolve().parent
CLAIMS = (ROOT / 'claims.and.in').read_text()
WINDOW = """    const remaining = size - start
    if limit >= remaining {
        return size
    }
    start + limit"""
SCAN_A = r"""    var pos = start
    while pos < end {
        if s.byte_at(pos) == b'\n' {
            break
        }
        pos += 1
    }
    pos"""
CLIENT = """    const end = window_end(s.len(), start, limit)
    const pos = line_end(s, start, end)
    if pos == end { pos } else { pos + 1 }"""


def source(scan=SCAN_A, window=WINDOW, client=CLIENT):
    return (CLAIMS.replace('@window_end@', window)
            .replace('@line_end@', scan).replace('@advance@', client))


# Traverse from the end and remember the last LF encountered in reverse.
SCAN_B = r"""    var best = end
    var cursor = end
    while cursor > start {
        cursor -= 1
        if s.byte_at(cursor) == b'\n' {
            best = cursor
        }
    }
    best"""
