#!/usr/bin/env python3
"""Check relative Markdown links and spec label references in the docs.

Every `[a.b]` label used in text must be defined in a heading or in a table
row that starts with the label. Exit status 1 on any problem.
"""

import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
LABEL = re.compile(r"\[([a-z]+(?:\.[a-z_]+)+)\]")
LINK = re.compile(r"\]\(([^)#\s]+\.md)(#[^)]*)?\)")
# Labels defined inline in running text rather than in a heading.
INLINE = {"abi.closure", "abi.niche", "lex.literal.interp"}


def main():
    md = sorted(ROOT.rglob("*.md"))
    md = [p for p in md if "node_modules" not in p.parts]
    bad_links = []
    defined, used = set(), {}
    for p in md:
        text = p.read_text()
        for m in LINK.finditer(text):
            # An absolute URL is not a relative link.
            if "://" in m.group(1):
                continue
            target = (p.parent / m.group(1)).resolve()
            if not target.exists():
                bad_links.append(f"{p.relative_to(ROOT)}: {m.group(1)}")
        if ROOT / "docs" not in p.parents:
            continue
        fenced = False
        for line in text.splitlines():
            # Code blocks are examples (TOML tables look like labels).
            if line.lstrip().startswith(("```", "~~~")):
                fenced = not fenced
                continue
            if fenced:
                continue
            found = LABEL.findall(line)
            if line.lstrip().startswith("#") or line.startswith("| [") or line.startswith("| **"):
                defined.update(found)
            else:
                for f in found:
                    used.setdefault(f, str(p.relative_to(ROOT)))
    undefined = sorted(
        (u, where)
        for u, where in used.items()
        if u not in defined and u not in INLINE and not any(d.startswith(u + ".") for d in defined)
    )
    for b in bad_links:
        print("broken link:", b)
    for u, where in undefined:
        print(f"undefined label [{u}] used in {where}")
    print(f"{len(md)} files, {len(defined)} labels defined")
    return 1 if bad_links or undefined else 0


if __name__ == "__main__":
    sys.exit(main())
