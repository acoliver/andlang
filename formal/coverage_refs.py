"""Write Lean declaration references for the paired modules.

Builds the modules that hold a pair target, then reads their kernel terms with
coverage_refs.lean. The build writes to lean/.lake. The output pins the source
hash of every module read, and port_coverage.py --lean-refs rejects it once
one of them changes. Building a module is not an independent replay.
"""
import argparse
import json
from pathlib import Path
import re
import subprocess

import coverage_links
import port
import port_coverage


def _hashes(root):
    sources = [root / "lean" / name for name in ("lakefile.lean", "lean-toolchain")]
    sources += (root / "lean/Pilot").rglob("*.lean")
    return {p.relative_to(root).as_posix(): port_coverage.sha256(p.read_bytes())
            for p in sources if p.is_file()}


def _dependency_sources(root, targets):
    """Return target modules and their transitive in-tree imports, plus build pins."""
    found = {"lean/lakefile.lean", "lean/lean-toolchain"}
    todo = list(targets)
    while todo:
        rel = todo.pop()
        if rel in found:
            continue
        path = root / rel
        if not path.is_file():
            raise ValueError(f"missing Lean dependency source: {rel}")
        found.add(rel)
        for module in re.findall(r"^import\s+([\w.]+)", path.read_text(), re.M):
            if module.split(".")[0] == "Pilot":
                todo.append("lean/" + module.replace(".", "/") + ".lean")
    missing = sorted(rel for rel in found if not (root / rel).is_file())
    if missing:
        raise ValueError(f"missing Lean dependency source: {', '.join(missing)}")
    return found


def generate(root, lake="lake"):
    coverage = port_coverage.build_coverage(root)
    links = coverage_links.lean_links(coverage["correspondence"])
    paths = sorted({r["target"]["source_path"] for r in links})
    if not paths:
        raise ValueError("no paired Lean module to read")
    modules = [p[len("lean/"):-len(".lean")].replace("/", ".") for p in paths]
    before = _hashes(root)

    def run(*command, **options):
        return subprocess.run([lake, *command], cwd=root / "lean", check=True, **options)

    run("build", *("+" + m for m in modules))
    reader = Path(__file__).resolve().with_name("coverage_refs.lean")
    out = run("env", "lean", "--run", str(reader), *modules,
              capture_output=True, text=True).stdout
    constants = [json.loads(line) for line in out.splitlines()]
    read = _dependency_sources(root, paths)
    after = _hashes(root)
    changed = sorted(p for p in read if before[p] != after[p])
    if changed:
        raise ValueError(f"sources changed during the build: {', '.join(changed)}")
    return {"sources": {p: after[p] for p in sorted(read)},
            "constants": sorted(constants, key=lambda c: c["name"])}


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path, help="JSON file outside the tree")
    parser.add_argument("--root", type=Path, default=port.FORMAL)
    parser.add_argument("--lake", default="lake", help="lake for the pinned toolchain")
    args = parser.parse_args(argv)
    if args.output.resolve().is_relative_to(args.root.resolve()):
        raise SystemExit("output must be outside the inventoried tree")
    args.output.write_text(json.dumps(generate(args.root, args.lake), sort_keys=True) + "\n")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
