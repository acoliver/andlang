"""Independently rebuild Rocq glob evidence for strict linked verification."""
import os
from pathlib import Path
import shlex
import shutil
import subprocess
import tempfile

import coverage_links
import port


def fresh_references(root, records, rows):
    """Build the pinned formal source closure in isolation and return glob refs."""
    root = Path(root)
    rocq = os.environ.get("ROCQ", "rocq")
    compiler = shutil.which(rocq)
    if compiler is None:
        raise ValueError(f"Rocq compiler not found on PATH: {rocq!r} (set ROCQ to its executable)")
    manifests = port.manifest(root)
    project = (root / "_CoqProject").read_text().splitlines()
    loadpath = [argument for line in project if line.startswith("-Q ")
                for argument in shlex.split(line)]
    sources = [line for line in project
               if line.startswith(("theories/", "pilot/")) and line.endswith(".v")]
    if sources != manifests:
        raise ValueError("_CoqProject Rocq source list differs from the formal manifest")
    with tempfile.TemporaryDirectory(prefix="andlang-rocq-globs-") as temporary:
        work = Path(temporary) / "formal"
        work.mkdir()
        for rel in manifests:
            source = root / rel
            target = work / rel
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(source, target)
        shutil.copyfile(root / "_CoqProject", work / "_CoqProject")
        for rel in sources:
            command = [compiler, "compile", "-q", *loadpath, rel]
            try:
                result = subprocess.run(command, cwd=work, check=False,
                                        capture_output=True, text=True)
            except OSError as error:
                raise ValueError(f"could not run Rocq compiler {rocq!r}: {error}") from error
            if result.returncode:
                details = (result.stderr or result.stdout).strip()
                raise ValueError(
                    f"fresh Rocq compile failed for {rel} (exit {result.returncode}): {details}")
        missing = [rel[:-2] + ".glob" for rel in sources
                   if not (work / (rel[:-2] + ".glob")).is_file()]
        if missing:
            raise ValueError("fresh Rocq compile did not produce .glob files: " +
                             ", ".join(missing))
        fresh = [{**record, "dependencies": {"rocq": {"references": None}}}
                 for record in records]
        fresh_rows = rows
        coverage_links.add_rocq_references(root, work, fresh, fresh_rows)
        return {record["rocq"]: record["dependencies"]["rocq"]["references"]
                for record in fresh}


def compare_references(records, fresh):
    """Reject any supplied declaration dependency omitted from a fresh glob."""
    for record in records:
        name = record["rocq"]
        supplied = record["dependencies"]["rocq"]["references"]
        actual = fresh[name]
        if supplied != actual:
            raise ValueError(
                f"Rocq references differ from fresh extraction for {name}: "
                f"supplied {supplied!r}, current {actual!r}")
