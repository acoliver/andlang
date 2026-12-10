#!/usr/bin/env python3
"""Negative reflection controls on the actual self-hosted bytes_at dump."""

from pathlib import Path
import re
import sys

from export_byte_is import Unsupported, dump_sections, owner_id
from export_bytes_at import NAME, OWNER, SUFFIX, translate


def main(dump):
    translate(dump)
    meta, _, _ = dump_sections(dump)
    fid = owner_id(meta, OWNER)
    other = owner_id(meta, "u0:lexer:Lexer.byte_is")
    helper = owner_id(meta, OWNER + SUFFIX)

    def section(fn, name):
        start = dump.index(f"  fn {fn} {name} ")
        end = dump.index("\n  fn ", start) + 1
        return dump[start:end]

    body = section(fid, NAME)
    predicate = section(helper, NAME + SUFFIX)

    def edit(section, old, new):
        edited, count = re.subn(old, new, section, flags=re.M)
        assert count > 0 and edited != section
        return dump.replace(section, edited, 1)

    def edit_body(old, new):
        return edit(body, old, new)

    def reject(label, edited, expected):
        assert edited != dump, label
        try:
            translate(edited)
        except Unsupported as exc:
            assert expected in str(exc), (label, str(exc))
            print(f"rejected {label}: {exc}")
        else:
            raise AssertionError(f"accepted {label}")

    reject("wrong helper call target", edit_body(r"call f\d+\(", f"call f{other}("),
           "call target is not the selected ensures helper")
    reject("wrong same_bytes call target", edit(predicate, r"call f\d+\(", f"call f{other}("),
           "call target is not the selected same_bytes")
    reject("wrong helper parameter order", edit(predicate, r"params=\[s0 s1 s2 s3\]",
                                               "params=[s0 s1 s3 s2]"), "parameter ABI")
    req, ens = (re.search(rf"^  clause (\d+) {kind}\.0 of {re.escape(OWNER)} ", dump, re.M)[1]
                for kind in ("requires", "ensures"))
    reject("helper links to requires instead of ensures",
           dump.replace(f"  predicate {helper} clause {ens}\n", f"  predicate {helper} clause {req}\n"),
           "helper links to wrong clause")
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
    for fn, name in ((fid, "parent"), (helper, "helper")):
        reject(f"missing {name} check site", re.sub(rf"^  site {fn}:[^\n]+\n", "", dump, count=1, flags=re.M),
               "check-site mismatch")


if __name__ == "__main__":
    main(Path(sys.argv[1]).read_text(encoding="utf-8"))
