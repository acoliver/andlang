#!/usr/bin/env python3
"""Parser controls using the real same_bytes dump, not a second evaluator."""

from pathlib import Path
import re
import sys

from export_byte_is import Unsupported, dump_sections, owner_id
from export_same_bytes import OWNER, NAME, translate


def main(dump):
    positive = translate(dump)
    meta, _, _ = dump_sections(dump)
    fid = owner_id(meta, OWNER)
    other = owner_id(meta, "u0:lexer:Lexer.byte_is")
    start = dump.index(f"  fn {fid} {NAME} ")
    end = dump.index("\n  fn ", start) + 1
    body = dump[start:end]
    lid = re.search(r" = const (\d+) \[", body)[1]
    lit = re.search(rf"^  lit {lid} int (\d+) usize$", dump, re.M)

    def reject(label, edited, expected):
        assert edited != dump, label
        try:
            translate(edited)
        except Unsupported as exc:
            assert expected in str(exc), (label, str(exc))
            print(f"rejected {label}: {exc}")
        else:
            raise AssertionError(f"accepted {label}")

    def edit_body(old, new):
        edited, count = re.subn(old, new, body, count=1)
        assert count == 1
        return dump[:start] + edited + dump[end:]

    reject("wrong call target", edit_body(rf"call f{fid}\(", f"call f{other}("),
           "call target is not the selected same_bytes")
    reject("extra call operand", edit_body(rf"(call f{fid}\(v\d+), ", r"\1, v0, "),
           "instruction or operands")
    reject("ill-typed recursive operand", edit_body(rf"(call f{fid}\(v\d+, )v\d+", r"\g<1>v0"),
           "need usize")
    reject("missing literal", dump[:lit.start()] + dump[lit.end() + 1:], f"expected exactly one literal {lid}")
    reject("wrong literal type", dump.replace(lit[0], lit[0].replace(" usize", " u8"), 1),
           "invalid usize literal")
    reject("nonrepresentable literal", dump.replace(lit[0], f"  lit {lid} int {2**64} usize", 1),
           "invalid usize literal")
    reject("missing check site", re.sub(rf"^  site {fid}:[^\n]+\n", "", dump, count=1, flags=re.M),
           "check-site mismatch")

    # A well-typed change to the referenced literal is not rejected or ignored.
    changed = int(lit[1]) + 1
    altered = translate(dump.replace(lit[0], f"  lit {lid} int {changed} usize", 1))
    assert altered == re.sub(rf"(ConstUsize \d+ ){lit[1]}\)", rf"\g<1>{changed})", positive, count=1)
    assert altered != positive
    print("reflected changed typed literal in generated Core")


if __name__ == "__main__":
    main(Path(sys.argv[1]).read_text(encoding="utf-8"))
