"""Build the complete typed validator and each exported invocation in Lean."""
from contextlib import redirect_stdout
from io import StringIO
from itertools import chain
import os
from pathlib import Path
import re
import sys

from stream import stream
from translate import decl, expr, ident, ty, reset

# Replays run in temporary directories, where elan would pick the user's default
# toolchain. Newer Lean makes `termination_by` definitions such as r_eval5
# irreducible, so the `rfl` verdict proofs cannot unfold validate11.
os.environ["ELAN_TOOLCHAIN"] = (Path(__file__).resolve().parents[1] / "lean-toolchain").read_text().strip()

HEADER = """-- Generated from the Rocq extraction by formal/lean/transfer.
import Std

namespace Validator
set_option linter.unusedVariables false
set_option maxRecDepth 8192
set_option maxHeartbeats 2000000
"""

CASE = """import Engine
open Validator
set_option maxRecDepth 16000
set_option linter.unusedVariables false
set_option maxHeartbeats 5000000
"""


def list_items(node):
    while node.get("name") == "Cons":
        head, node = node["args"]
        yield head
    if node.get("name") != "Nil":
        raise ValueError("nonliteral evidence")


def rows(d):
    # Name distinct rows so large evidence tables can share them and
    # elaboration never has to infer all nested products at once.
    shared = {}

    def table(node):
        items = []
        for item in list_items(node):
            s = expr(item)
            if s not in shared:
                shared[s] = "row_" + d["name"] + "_" + str(len(shared))
                print(f"def {shared[s]} : r_row8 := {s}")
            items.append(shared[s])
        return "[" + ", ".join(items) + "]"

    term = d["value"]["body"]
    if d["name"].startswith("evidence"):
        value = "[" + ", ".join(table(z) for z in list_items(term)) + "]"
    else:
        value = table(term)
    print(f'def {ident(d["name"])} : {ty(d["type"])} := {value}')


def normalize(text):
    # The extractor avoids names of every graph instance when naming
    # locals, so adding a graph otherwise renames variables throughout
    # the validator. Only rename local tokens, using a disjoint prefix.
    token = re.compile(r"\bx_r_(?:g|ifc|own|ph|start|evidence|main_rows|result|after)\d+\b")
    names = {}
    if "localPort" in text:
        raise ValueError("identifier conflict during normalization")

    def fresh(match):
        old = match[0]
        stem = old[4:].rstrip("0123456789")
        return names.setdefault(old, "localPort_" + stem + "_" + str(len(names)))

    return token.sub(fresh, text)


def render(path, locations=None, *, current_locations=False):
    reset()
    ds = stream(path)
    with StringIO() as dest, redirect_stdout(dest):
        print(HEADER)
        for x in ds:
            if x.get("name") == "g":
                break
            for d in x.get("fixlist", [x]):
                decl(d)
        else:
            raise ValueError("no graph")
        print("end Validator")
        with open("Engine.lean", "w") as out:
            out.write(normalize(dest.getvalue()))

    inputs = {}
    runs = {}
    for d in chain([x], ds):
        n = d["name"]
        if n in ("both", "lost") or n.startswith("runOg"):
            if n in runs:
                raise ValueError(n)
            runs[n] = d
            continue
        if n in inputs or not re.fullmatch(r"(g|ifc|own|ph|evidence|main_rows|start|result|after)\d*", n):
            raise ValueError(n)
        buf = StringIO()
        with redirect_stdout(buf):
            if n.startswith(("evidence", "main_rows")):
                rows(d)
            else:
                decl(d)
        inputs[n] = buf.getvalue()

    for name, run in runs.items():
        with open(name + ".lean", "w") as dest, redirect_stdout(dest):
            print(CASE)
            if name.startswith("runOg"):
                call = run["value"]["body"]
                if call["func"]["name"] != "validate11" or len(call["args"]) != 10:
                    raise ValueError("unexpected validator call")
                for i, arg in enumerate(call["args"]):
                    if i == 5 and arg.get("name") == "O":
                        continue
                    print(inputs.pop(arg["name"]), end="")
                if locations and name in locations:
                    _, fn, *pcs = locations[name]
                    pc = pcs[0]
                    args = " ".join(expr(call["args"][i]) for i in (0, 2, 3, 4))
                    location_code = Path(__file__).with_name("ElementLocation.lean.inc").read_text()
                    if current_locations:
                        location_code = location_code.replace("r_node9_ok", "r_node11_ok")
                    print(location_code)
                    if len(pcs) == 1:
                        print(f"theorem location : onlyAt {args} {fn} {pc} = true := by rfl")
                        print(f"theorem wrongPC : onlyAt {args} {fn} {pc+1} = false := by rfl")
                    elif len(pcs) == 2:
                        other = pcs[1]
                        print(f"theorem location : onlyAt2 {args} {fn} {pc} {other} = true := by rfl")
                        print(f"theorem wrongPC : onlyAt2 {args} {fn} {pc+1} {other} = false := by rfl")
                        print(f"theorem wrongPC2 : onlyAt2 {args} {fn} {pc} {other+1} = false := by rfl")
                        print(f"theorem singlePC1 : onlyAt {args} {fn} {pc} = false := by rfl")
                        print(f"theorem singlePC2 : onlyAt {args} {fn} {other} = false := by rfl")
                    else:
                        raise ValueError(f"unsupported rejection count for {name}")
            decl(run)
            print(f'def main : IO Unit := IO.println (toString ({ident(name)} ()))')
    if inputs:
        raise ValueError(f"unused inputs {list(inputs)}")
    return set(runs)


if __name__ == "__main__":
    sys.setrecursionlimit(20000)
    render(sys.argv[1])
