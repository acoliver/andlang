"""Prove one accepted graph's verdict in small modules, a few rows at a time.

Reducing validate11 over a large graph in one `rfl` can exceed Lean's memory
limit. This checks the same rows in separate modules and assembles the
unchanged verdict theorem from them, then replays everything over Std.
"""
import os
from pathlib import Path
import re
import subprocess

HERE = Path(__file__).resolve().parent
ROWS_PER_MODULE = 4
OPERANDS = ("g", "ifc", "own", "ph", "evidence", "start", "main_rows", "result", "after")
LEAN = ["lean", "-DwarningAsError=true", "-j1", "-s65536"]
HEADER = """
open Validator
namespace RowProof
set_option maxRecDepth 16000
set_option maxHeartbeats 5000000

"""


def spine(items):
    return "[\n    " + ",\n    ".join(items) + "]"


def compose(steps, base):
    return "\n  ".join(step + " (" for step in steps) + "\n  " + base + ")" * len(steps)


def operands(graph, source):
    """The extraction's numbered name for each validator argument."""
    run = source.split(f"def r_{graph} ", 1)[1].split("def main ", 1)[0]
    if "r_validate11" not in run:
        raise ValueError(f"{graph}: unexpected validator call")
    names = {}
    for name in re.findall(r"\br_((?:" + "|".join(OPERANDS) + r")\d*)\b", run):
        names[name.rstrip("0123456789")] = name
    if set(names) != set(OPERANDS):
        raise ValueError(f"{graph}: unexpected operands {names}")
    return names


def generate(graph, source):
    """Return the proof modules in import order."""
    names = operands(graph, source)
    files = {"Original": source}

    def template(name):
        text = (HERE / f"RowProof{name}.lean.inc").read_text()
        text = re.sub(r"@(\w+)@", lambda m: graph if m[1] == "graph" else names[m[1]], text)
        files[name] = text

    def emit(name, imports, body):
        files[name] = ("".join(f"import {m}\n" for m in imports) + HEADER
                       + "\n\n".join(body) + "\n\nend RowProof\n")

    template("ListProof")
    template("Checks")

    evidence = names["evidence"]
    pcs = dict(re.findall(rf"^def (row_{evidence}_\d+) : r_row8 := "
                          r"\(Prod.mk \(Prod.mk \(Prod.mk (\d+) ", source, re.M))
    line = next(x for x in source.splitlines() if x.startswith(f"def r_{evidence} "))
    tables = [t.split(", ") for t in line.split(" := [[")[1].removesuffix("]]").split("], [")]
    # A row shared by two tables would need one proof for each function.
    if [r for rows in tables for r in rows] != list(pcs):
        raise ValueError(f"{graph}: unexpected evidence layout")

    data, pairs, entries = [], [], []
    for i, rows in enumerate(tables):
        data.append(f"def fn{i} : Fn := (functions r_{names['g']}).get ⟨{i}, by decide⟩")
        data.append(f"def rows{i} : Rows := " + spine(rows))
        pairs.append(f"(fn{i}, rows{i})")
        entries.append(f"theorem present{i} : entryPresent fn{i} rows{i} = true := by rfl")
    data.append("def pairs : List (Fn × Rows) := " + spine(pairs))
    data.append(f"theorem pairs_eq : r_combine (functions r_{names['g']}) r_{evidence} = pairs := rfl")
    emit("Operands", ["Checks"], data)
    emit("Entries", ["Operands"], entries)

    # The first module to prove a callback owns it, even across tables.
    owners = {}
    imports, proofs = ["Entries"], []
    for i, rows in enumerate(tables):
        parts = []
        for start in range(0, len(rows), ROWS_PER_MODULE):
            group = rows[start:start + ROWS_PER_MODULE]
            first = group[0].split("_")[-1]
            module = "Rows" + first
            deps, leaves, steps = ["Operands"], [], []
            for row in group:
                index, pc = row.split("_")[-1], pcs[row]
                if pc not in owners:
                    owners[pc] = module
                    leaves.append(f"theorem pc{pc} : atPc {pc} = true := by rfl")
                elif owners[pc] != module and owners[pc] not in deps:
                    deps.append(owners[pc])
                leaves.append(f"theorem node{index}_ok : node fn{i} rows{i} {row} = true := by rfl")
                steps.append(f"push (q := callback) node{index}_ok (show callback {row} = true from pc{pc})")
            proof = compose(steps, f"empty (node fn{i} rows{i}) callback")
            leaves.append(f"theorem part{first} : Both (node fn{i} rows{i}) callback {spine(group)} :=\n  {proof}")
            emit(module, deps, leaves)
            imports.append(module)
            parts.append("part" + first)
        if not parts:
            raise ValueError(f"{graph}: function {i} has no rows")
        body = compose(["joinRows " + p for p in parts[:-1]], parts[-1]).lstrip()
        proofs.append(f"theorem table{i}_ok : table (fn{i}, rows{i}) = true :=\n"
                      f"  table_ok fn{i} rows{i} present{i} ({body})")
    proofs.append("theorem pairs_ok : r_forallb table pairs = true :=\n  "
                  + compose([f"all_cons table{i}_ok" for i in range(len(tables))], "all_nil table"))
    proofs.append("theorem functionTablesCheck_ok : functionTablesCheck = true :=\n"
                  "  (congrArg (r_forallb table) pairs_eq).trans pairs_ok")
    emit("Tables", imports, proofs)
    template("Verdict")
    return files


def replay(graph):
    """Check a rendered graph in the current directory, beside Engine.olean."""
    source = Path(graph + ".lean").read_text()
    work = Path("rows_" + graph)
    work.mkdir()
    env = dict(os.environ, LEAN_PATH=f"{work.resolve()}:{Path.cwd()}")

    def lean(*args, **kwargs):
        return subprocess.run([*LEAN, *args], cwd=work, env=env, check=True, timeout=600, **kwargs)

    files = generate(graph, source)
    for name, text in files.items():
        (work / f"{name}.lean").write_text(text)
        lean("-o", f"{name}.olean", f"{name}.lean")
    out = lean("--run", "Original.lean", stdout=subprocess.PIPE, text=True).stdout
    if out.strip() != "true":
        raise ValueError(f"{graph}: compiled verdict disagreement: {out!r}")
    print(f"{graph}: compiled verdict matched; proof split into {len(files)} modules", flush=True)
    lean("--run", HERE / "ReplayBatch.lean", "Verdict", "verdict")
