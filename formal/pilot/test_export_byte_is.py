#!/usr/bin/env python3
"""Negative parser controls, starting from a real positive Core dump."""

from pathlib import Path
import re
import sys

from export_byte_is import Unsupported, translate


def main(dump):
    translate(dump)  # Check the unmodified fixture first.
    parent = re.search(r'^  owner (\d+) "u0:lexer:Lexer.byte_is"$', dump, re.M)[1]
    helper = re.search(r'^  owner (\d+) "u0:lexer:Lexer.byte_is.predicate.ensures.0"$', dump, re.M)[1]
    clause = re.search(rf'^  predicate {helper} clause (\d+)$', dump, re.M)[1]
    begin = dump.index(f"  fn {parent} Lexer.byte_is ")
    end = dump.index("\n  fn ", begin) + 1
    body = dump[begin:end]

    def reject(label, edited, expected):
        assert edited != dump, label
        try:
            translate(edited)
        except Unsupported as exc:
            assert expected in str(exc), (label, str(exc))
            print(f"rejected {label}: {exc}")
        else:
            raise AssertionError(f"accepted {label}")

    edits = (
        ("unknown primitive", "text.ByteAt(", "text.At(", "instruction or operands"),
        ("wrong field", "get s0.0", "get s0.1", "instruction or operands"),
        ("loan operand", "text.Len(v1)", "text.Len(mut s1)", "instruction or operands"),
        ("extra operand", "lt(v0, v2)", "lt(v0, v2, v1)", "instruction or operands"),
        ("ill-typed operand", "lt(v0, v2)", "lt(v1, v2)", "need usize"),
        ("undefined operand", "eq(v6, v7)", "eq(v6, v99)", "undefined operand v99"),
        ("out-of-frame destination", "v8 = eq(", "v99 = eq(", "invalid or duplicate v99"),
        ("bad block target", "branch v3 ? 3 : 4", "branch v3 ? 999 : 4", "bad branch target"),
        ("wrong call target", f"call f{helper}(", f"call f{parent}(", "not to the linked ensures"),
        ("wrong failure clause", f"contract_fail(clause {clause},",
         "contract_fail(clause 99999,", "not of the linked ensures clause"),
    )
    for label, old, new, expected in edits:
        reject(label, dump[:begin] + body.replace(old, new, 1) + dump[end:], expected)
    link = f"  predicate {helper} clause {clause}\n"
    reject("missing predicate link", dump.replace(link, "", 1), "helper predicate link")
    reject("missing check site", re.sub(rf"^  site {parent}:[^\n]+\n", "", dump, count=1, flags=re.M),
           "check-site mismatch")


if __name__ == "__main__":
    main(Path(sys.argv[1]).read_text(encoding="utf-8"))
