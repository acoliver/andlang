"""Replay closed Example equalities using fresh Lean proofs, without proof erasure credit."""
import argparse
from contextlib import redirect_stdout
from io import StringIO
from pathlib import Path
import re
import subprocess
import sys
import tempfile

import suite
import translate as tr
from stream import stream

LEAN = Path(__file__).resolve().parents[1]
ROOT = LEAN.parent

# A dedicated wrapper distinguishes equality of pairs from conjunction.
# Unsupported propositions become tt, never an equality or a Lean theorem.
HEADER = r"""From Stdlib Require Import List Extraction.
Extraction Language JSON.
Set Extraction Output Directory ".".
Set Printing Width 1000000.
Inductive comparison_case (A : Type) := CompareCase : A -> A -> comparison_case A.
Ltac split_obligation T :=
 lazymatch T with
 | @eq ?A ?x ?y => exact (@CompareCase A x y)
 | ?L /\ ?R =>
   let a := constr:(ltac:(split_obligation L)) in
   let b := constr:(ltac:(split_obligation R)) in
   exact (a,b)
 | _ => exact tt
 end.
Ltac operands th := let T := type of th in split_obligation T.
"""


def extract(work):
    source = [HEADER]
    names = {}
    for path in (ROOT / "_CoqProject").read_text().splitlines():
        if not path.startswith("theories/") or "Assumptions" in path or path.startswith("theories/Og"):
            continue
        mod = Path(path).stem
        if mod in ("Adequacy", "Determination"):
            continue
        code = (ROOT / path).read_text()
        if "Example " not in code:
            continue
        source.append(f"From Core0 Require {mod}.\n")
        index = (ROOT / path).with_suffix(".glob").read_text()
        ids = re.findall(r"^def \d+:\d+ (\S+) (\S+)$", index, re.M)
        for token in re.findall(r"^Example +([\w']+)", code, re.M):
            for space, ident in ids:
                if token != ident:
                    continue
                q = mod + "." + ("" if space == "<>" else space + ".") + token
                name = "test_" + q.replace(".", "_")
                if name == "portable_child":
                    continue
                if re.fullmatch(r"child_of[0-9]*", name):
                    if d["type"] != helper["type"]:
                        raise ValueError("child_of extraction type changed")
                    d = {**helper, "name": name}
                if name in names:
                    if names[name] != q:
                        raise ValueError(f"example collision {q}")
                    continue
                names[name] = q
                source.append(f"Definition {name} := ltac:(operands {q}).\n")
    # Keep the new cleanup-run operands executable, including the universal
    # integer argument. The propositions and certificate proofs are NOT
    # extracted; Lean must prove their executable counterparts.
    source.append("""From Stdlib Require Import ZArith.
From Core0 Require CleanupRuns OgClosureLoopBad CallGraph.
Definition cleanup_entry := CleanupRuns.Loop.comparison_entry.
Definition cleanup_printed_graph := OgClosureLoopBad.g.
Definition cleanup_code (pc : nat) := CallGraph.code OgClosureLoopBad.g pc.
Definition cleanup_literal := CleanupRuns.Loop.literal.
Definition cleanup_entered (z : Z) := CleanupRuns.run (CleanupRuns.Loop.with_result z).
Definition cleanup_rejected (z : Z) :=
  ltac:(let T := type of (CleanupRuns.Loop.rejected z) in
         lazymatch T with | ?lhs = ?rhs => exact lhs end).
""")
    # GraphHandoff vm-normalizes a still-symbolic function. Extracting
    # that expanded term introduces anonymous nested fixpoints. Recover
    # its exact source body and require the original Rocq definition to
    # be definitionally equal before directing JSON extraction at it.
    handoff = (ROOT / "theories/GraphHandoff.v").read_text()
    match = re.search(r"Definition child_of (.*?)\.\nDefinition bound", handoff, re.S)
    if match is None or match[1].count("Eval vm_compute in") != 1:
        raise ValueError("GraphHandoff child_of source changed")
    body = match[1].replace("Eval vm_compute in", "").replace("pin slot", "GraphHandoff.pin slot")
    source.append(handoff.split("(* Stage 2a", 1)[0])
    source.append(f"""
From Core0 Require GraphHandoff.
Definition portable_child {body}.
Lemma portable_child_eq : @portable_child = @GraphHandoff.Controls.child_of.
Proof. reflexivity. Qed.

""")
    # Extract the two parametrized executions and the operational
    # wrongness predicate's executable operand, not a computed verdict.
    # The Rocq equality below pins the predicate's exact meaning.
    source.append("""
Module H := GraphHandoff.Controls.
Definition handoff_run_lhs (a : Z) :=
  ltac:(let T := type of (H.runs a) in lazymatch T with | ?l = ?r => exact l end).
Definition handoff_run_rhs (a : Z) :=
  ltac:(let T := type of (H.runs a) in lazymatch T with | ?l = ?r => exact r end).
Definition handoff_eval gr (a : Z) := CallCases.run gr CallCases.never (H.store0 a).
Lemma handoff_wrong_meaning gr : H.wrong gr = (forall a, handoff_eval gr a = Some Effects.Wrong).
Proof. reflexivity. Qed.
Definition handoff_two_rhs (a : Z) : option (Effects.outcome CallGraph.control) :=
  Some (Effects.Done (Syntax.int_val 9)
    [Memory.occupied (Syntax.int_val a); Memory.empty_cells Syntax.int_ty; Memory.occupied (Syntax.int_val 9)] []).
Lemma handoff_two_rhs_control a : handoff_eval H.both_good a = handoff_two_rhs a.
Proof. exact ((proj1 (proj2 H.two_origins)) a). Qed.
Definition handoff_frozen_hand :=
  H.graphs [(H.mutcopy,4)] [H.call; H.read H.y (CallGraph.Store H.z 2); CallGraph.EndChild 3; H.read H.z CallGraph.Give]
    (H.cleanup CallGraph.Hand).
Definition handoff_frozen_give :=
  H.graphs [(H.mutcopy,4)] [H.call; H.read H.y (CallGraph.Store H.z 2); CallGraph.EndChild 3; H.read H.z CallGraph.Give]
    (H.cleanup CallGraph.Give).
Lemma handoff_frozen_hand_control : H.wrong handoff_frozen_hand.
Proof. exact (proj1 H.frozen). Qed.
Lemma handoff_frozen_give_control : H.wrong handoff_frozen_give.
Proof. exact (proj1 (proj2 H.frozen)). Qed.
""")
    handoff_roots = ["handoff_run_lhs", "handoff_run_rhs", "handoff_eval", "handoff_two_rhs",
                     "handoff_frozen_hand", "handoff_frozen_give"]
    for name in ("both_good", "late", "leave", "via", "esc", "onto", "lend_origin", "move_origin",
                 "write_bound", "move_bound", "both_bad", "plain_give"):
        source.append(f"Definition handoff_{name} := H.{name}.\n")
        handoff_roots.append("handoff_" + name)
    roots = ["portable_child", "cleanup_entry", "cleanup_printed_graph", "cleanup_code", "cleanup_literal", "cleanup_entered", "cleanup_rejected", *handoff_roots]
    source.append('Extraction "auto.json" ' + " ".join([*names, *roots]) + ".\n")
    (work / "Auto.v").write_text("".join(source))
    subprocess.run(["rocq", "compile", "-q", "-Q", ROOT / "theories", "Core0", "Auto.v"],
                   cwd=work, check=True)
    return names


def machine(d):
    n = d["name"]
    if n == "row_eq":
        # Validator.row_eq is a proof-defined decidable equality.
        print("""def r_row_eq (x y : r_row) : r_sumbool :=
  if x = y then .r_Left else .r_Right""")
    elif n == "chain":
        # Lift LastCases.chain's local recursive function to expose the
        # decreasing list. The recursive body and actual call are extracted.
        v = d["value"]["body"]
        fi, = v["nameval"]["funcs"]
        body = fi["body"]
        p, js = map(tr.var, body["argnames"])
        builder = tr.var(fi["name"])
        print(f"def {builder} ({p} : Nat) ({js} : List r_job0) : List r_node0 := {tr.expr(body['body'])}")
        arg = tr.var(d["value"]["argnames"][0])
        print(f"def r_chain ({arg} : List r_job0) : r_program2 := {tr.expr(v['body'])}")
    else:
        tr.decl(d)
    if n in ("origin", "field"):
        print("  deriving DecidableEq")


def parts(t, e):
    n = t["name"]
    if n == "unit" and e.get("name") == "Tt":
        return
    if n == "prod" and e.get("name") == "Pair":
        for a, b in zip(t["args"], e["args"], strict=True):
            yield from parts(a, b)
        return
    if n != "comparison_case" or e.get("name") != "CompareCase":
        raise ValueError(f"unrecognized example representation {n}")
    left, right = map(tr.expr, e["args"])
    yield f"({left} : {tr.ty(t['args'][0])}) = {right}"


def translate(work, names):
    tr.reset()
    model = StringIO()
    tests = {}
    # The checked equality above allows replacing only this definition's
    # expanded extraction with the extraction of its convertible body.
    helper, = (d for d in stream(work / "auto.json") if d.get("name") == "portable_child")
    with redirect_stdout(model):
        print(suite.HEADER.replace("Validator", "Machine"))
        print("set_option autoImplicit false")
        for group in stream(work / "auto.json"):
            for d in group.get("fixlist", [group]):
                name = d["name"]
                if name == "portable_child":
                    continue
                if re.fullmatch(r"child_of[0-9]*", name):
                    if d["type"] != helper["type"]:
                        raise ValueError("child_of extraction type changed")
                    d = {**helper, "name": name}
                if name in names:
                    tests[name] = list(parts(d["type"], d["value"]["body"]))
                else:
                    try:
                        machine(d)
                    except Exception as e:
                        raise ValueError(f"cannot translate {name}: {str(e)[:170]}") from None
        print("end Machine")
    if tests.keys() != names.keys():
        raise ValueError("lost example during extraction")
    proofs = ["-- Generated by transfer/examples.py", "import Pilot.Extracted", "",
              "namespace Machine", "set_option maxRecDepth 12000", "set_option maxHeartbeats 4000000"]
    for name, equations in tests.items():
        for i, equation in enumerate(equations):
            proofs.append(f"theorem {name}_{i} :\n    {equation} := by rfl")
    proofs.append("end Machine\n")
    covered = [names[n] for n in tests if tests[n]]
    count = sum(map(len, tests.values()))
    print(f"{count} equalities in {len(covered)} of {len(tests)} example statements "
          f"from {len({q.split('.')[0] for q in covered})} modules")
    if not count:
        raise ValueError("no equations extracted")
    return {"Extracted": model.getvalue(), "Equations": "\n".join(proofs)}


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--write", action="store_true", help="replace the reviewed snapshot for a new port")
    args = parser.parse_args()
    sys.setrecursionlimit(20000)
    with tempfile.TemporaryDirectory() as tmp:
        dest = Path(tmp)
        files = translate(dest, extract(dest))
    for key, content in files.items():
        path = LEAN / "Pilot" / (key + ".lean")
        if args.write:
            path.write_text(content)
        elif path.read_text() != content:
            raise ValueError(f"snapshot changed: {path}")
