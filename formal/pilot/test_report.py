#!/usr/bin/env python3
"""Run ledger completeness controls against a saved `andlang core compiler` dump."""

from contextlib import redirect_stderr
from copy import deepcopy
from io import StringIO
from pathlib import Path
import sys

from report import build_report, guarded, load_ledger


def main(dump):
    ledger = load_ledger()
    build_report(dump, ledger)
    identity = ledger["functions"][0]["goals"][0]["identity"]

    def reject(label, changed_dump, changed_ledger, missing=identity):
        err = StringIO()
        with redirect_stderr(err):
            status = guarded(lambda: build_report(changed_dump, changed_ledger))
        assert status == 2 and missing in err.getvalue(), (label, status, err.getvalue())
        print(f"{label}: exit {status}; {err.getvalue().strip()}")

    edited = deepcopy(ledger)
    del edited["functions"][0]["goals"][0]
    reject("unclaimed site", dump, edited)

    edited = deepcopy(ledger)
    goals = edited["functions"][0]["goals"]
    phantom = identity + " #99"
    goals.append(dict(goals[0], identity=phantom))
    reject("phantom site", dump, edited, phantom)

    edited = deepcopy(ledger)
    edited["functions"][0]["goals"][0]["kind"] = "call-permitted"
    reject("wrong site kind", dump, edited)

    edited_dump = "\n".join(line for line in dump.split("\n")
                            if not (line.startswith("  site ") and line.endswith(f' "{identity}"')))
    assert edited_dump != dump
    reject("deleted dump site", edited_dump, ledger)


if __name__ == "__main__":
    main(Path(sys.argv[1]).read_text(encoding="utf-8"))
