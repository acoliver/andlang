"""Summarize actual compiler census output for the String-definition delta.

Use tools/oc_census_sharded.py on the two respective compiler source trees.
Keys are clause owners and kinds; repeated generic instance keys are
counted as a multiset, not mistaken for identical function IDs.
Compiler census closure is not an independent kernel proof.
"""
import argparse
from collections import Counter
import hashlib
import json
from pathlib import Path


def read(path):
    data = path.read_bytes()
    rows = []
    summary = None
    for line in data.decode().splitlines():
        if line.startswith("CENSUS\t"):
            _, fate, number, detail, key, kind = line.split("\t")
            rows.append(dict(fate=fate, number=int(number), detail=detail, key=key, kind=kind))
        elif line.startswith("oc-census:"):
            summary = line
    if not rows or not summary:
        raise ValueError("incomplete compiler census")
    if len({r["number"] for r in rows}) != len(rows):
        raise ValueError("duplicate function numbers")
    counts = Counter((r["key"], r["kind"], r["fate"], r["detail"]) for r in rows)
    targets = [r for r in rows if r["kind"] != "template" and
               r["key"].endswith((":parser:drain", ":Parser.apply_attrs"))]
    if len(targets) != 8:
        raise ValueError(f"expected eight targeted rows, got {len(targets)}")
    return counts, dict(sha256=hashlib.sha256(data).hexdigest(), summary=summary,
                        targets=targets)


def differences(a, b):
    return [dict(key=k[0], kind=k[1], fate=k[2], detail=k[3], count=n)
            for k, n in sorted((a-b).items())]


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--after", type=Path, required=True)
    ap.add_argument("--before", type=Path)
    ap.add_argument("--evidence", type=Path, required=True)
    args = ap.parse_args()
    after_counts, after = read(args.after)
    if not all(r["fate"] == "valid" and r["detail"] == "" for r in after["targets"]):
        raise ValueError("targeted merged rows are not closed")
    report = dict(after=after, evidence="compiler_census_observation")
    if args.before:
        before_counts, before = read(args.before)
        if not all(r["fate"] == "valid" and r["detail"] == "open" for r in before["targets"]):
            raise ValueError("prior targeted rows not all open")
        report.update(before=before, removed=differences(before_counts, after_counts),
                      added=differences(after_counts, before_counts))
        report["closed_row_losses"] = [
            r for r in report["removed"] if r["fate"] == "valid" and r["detail"] == ""]
    args.evidence.write_text(json.dumps(report, indent=2) + "\n")
    print(after["summary"])
    if args.before:
        print(before["summary"])
        print("Closed row losses by owner/kind:", report["closed_row_losses"])


if __name__ == "__main__":
    main()
