#!/usr/bin/env python3
"""Negative reflection controls on the actual self-hosted bytes_at dump."""

from pathlib import Path
import re
import sys

from export_byte_is import Unsupported, dump_sections, owner_id
from export_bytes_at import NAME, OWNER, translate


def main(dump):
    translate(dump)
    meta, _, _ = dump_sections(dump)
    fid = owner_id(meta, OWNER)
    other = owner_id(meta, "u0:lexer:Lexer.byte_is")
    start = dump.index(f"  fn {fid} {NAME} ")
    end = dump.index("\n  fn ", start) + 1
    body = dump[start:end]

    def edit_body(old, new):
        edited, count = re.subn(old, new, body, flags=re.M)
        assert count > 0 and edited != body
        return dump[:start] + edited + dump[end:]

    def reject(label, edited, expected):
        assert edited != dump, label
        try:
            translate(edited)
        except Unsupported as exc:
            assert expected in str(exc), (label, str(exc))
            print(f"rejected {label}: {exc}")
        else:
            raise AssertionError(f"accepted {label}")

    reject("wrong call target", edit_body(r"call f\d+\(", f"call f{other}("),
           "call target is not the selected same_bytes")
    req, ens = (re.search(rf"^  clause (\d+) {kind}\.0 of {re.escape(OWNER)} ", dump, re.M)[1]
                for kind in ("requires", "ensures"))
    reject("swapped labels on both failures",
           edit_body(r"contract_fail\(clause (\d+),", lambda m:
                     f"contract_fail(clause {ens if m[1] == req else req},"), "outside its gate")
    lid = re.search(r"v34 = const (\d+) ", body)[1]  # Increment's literal operand.
    wrong = re.sub(rf"^  lit {lid} int 1 usize$", f"  lit {lid} bool true", dump, flags=re.M)
    reject("bool in place of usize", wrong, "need usize")
    reject("out-of-range back edge", edit_body(r"(branch v38 \? )12 : 14", r"\g<1>999999 : 14"),
           "bad branch target")
    reject("disconnected block", edit_body(r"^    block 17\n      goto 13$",
                                          "    block 17\n      goto 12"), "disconnected block")
    reject("inconsistent slot type carried around the back edge",
           edit_body(r"^(      branch v38 \? 12 : 14)$",
                     r"      store s7, v38 [sem.desugar.for]\n\1"), "undefined operand")
    reject("missing check site", re.sub(rf"^  site {fid}:[^\n]+\n", "", dump, count=1, flags=re.M),
           "check-site mismatch")


if __name__ == "__main__":
    main(Path(sys.argv[1]).read_text(encoding="utf-8"))
