#!/usr/bin/env python3
"""Refresh the D030 lexer observations and their executable Rocq examples."""

import argparse
from dataclasses import dataclass
import json
from pathlib import Path
import re
import subprocess
import sys
from tempfile import TemporaryDirectory

PILOT = Path(__file__).resolve().parent
ROOT = PILOT.parents[1]
OBSERVED = PILOT / "observed"
ROCQ = PILOT / "ObservedCalls.v"


@dataclass(frozen=True)
class Probe:
    name: str  # stem of the input file
    function: str  # unqualified method name

    def record(self, alternative):
        return f"{self.name}.{alternative}.json"


PROBES = (
    Probe("byte_is", "byte_is"),
    Probe("bytes_at", "bytes_at"),
    Probe("bytes_at_prefix", "bytes_at"),
)
RECORDS = tuple((probe, alternative) for probe in PROBES for alternative in ("false", "true"))


def require(ok, message):
    if not ok:
        raise ValueError(message)


def unique_object(pairs):
    obj = {}
    for key, value in pairs:
        require(key not in obj, f"duplicate field {key!r}")
        obj[key] = value
    return obj


def fields(obj, names, label):
    require(type(obj) is dict and obj.keys() == set(names.split()), f"unexpected {label} fields")


def decimal(value, bits):
    require(type(value) is str and re.fullmatch(r"0|[1-9][0-9]{0,19}", value),
            f"expected a decimal u{bits} string")
    number = int(value)
    require(number < 2**bits, f"decimal value outside u{bits}")
    return number


def text_at(texts, index):
    require(type(index) is int and 0 <= index < len(texts), "invalid text table index")
    return texts[index]


def validate_call(row, texts, with_pattern, alternative):
    fields(row, "args requires_passed result alternative ensures weak", "call")
    require(row["requires_passed"] is True, "expected a checked return")
    require(type(row["result"]) is bool and type(row["weak"]) is bool, "expected bool result and weak flag")
    require(row["alternative"] is (alternative == "true"), "wrong call alternative")
    clauses = row["ensures"]
    require(type(clauses) is list and len(clauses) == 1, "expected one ensures clause")
    clause = clauses[0]
    fields(clause, "index actual alternative", "ensures")
    require(type(clause["index"]) is int and clause["index"] == 0, "expected ensures index 0")
    require(clause["actual"] is True and type(clause["alternative"]) is bool, "invalid ensures outcomes")
    args = row["args"]
    require(type(args) is list and len(args) == 3, "expected three call arguments")
    return (
        text_at(texts, args[0]),
        decimal(args[1], 64),
        text_at(texts, args[2]) if with_pattern else decimal(args[2], 8),
    )


def load_record(path, probe, alternative):
    """Validate the pilot's particular projection and decode its call arguments."""
    try:
        raw = path.read_bytes()
        report = json.loads(raw.decode("utf-8"), object_pairs_hook=unique_object)
        fields(report, "schema function owner arguments texts calls", "report")
        with_pattern = probe.function == "bytes_at"
        schema = "andlang-observed-projected-calls-v" + ("2" if with_pattern else "1")
        function = f"Lexer.{probe.function}"
        require(report["schema"] == schema, "unexpected schema")
        require(report["function"] == function, "unexpected function")
        require(report["owner"] == f"u0:lexer:{function}", "unexpected owner")
        layout = [
            {"abi": 0, "kind": "receiver_field", "field": "src", "type": "str"},
            {"abi": 1, "kind": "scalar", "type": "usize"},
            ({"abi": 2, "kind": "text_parameter", "type": "str"} if with_pattern else
             {"abi": 2, "kind": "scalar", "type": "u8"}),
        ]
        # In Python's ordinary equality, e.g. true and 1 compare equal.
        require(report["arguments"] == layout and all(type(arg["abi"]) is int for arg in report["arguments"]),
                "unexpected ABI argument layout")
        texts = report["texts"]
        require(type(texts) is list and all(type(text) is str and re.fullmatch(r"(?:[0-9a-f]{2})*", text)
                                           for text in texts), "invalid lowercase hex text table")
        require(len(texts) == len(set(texts)), "duplicate text table entry")
        texts = [bytes.fromhex(text) for text in texts]
        rows = report["calls"]
        require(type(rows) is list and rows, "expected at least one call")
        return raw, [(validate_call(row, texts, with_pattern, alternative), row) for row in rows]
    except (OSError, ValueError) as exc:
        raise ValueError(f"{path}: {exc}") from exc


def nat_list(data):
    return "[" + "; ".join(map(str, data)) + "]"


def bool_literal(value):
    return "true" if value else "false"


def call_examples(name, function, args, row):
    src, i, last = args
    helper = f"{function}_ensures_0"
    if function == "byte_is":
        # ByteIsCore has 11 body blocks and 3 clause blocks (Fragment.v bounds).
        terms = f"{nat_list(src)} {i} {last}"
        body = f"body_run 14 true byte_is {helper} {terms}"
        clause = f"predicate_run 3 true {helper} {terms}"
        wf = f"well_formed {terms}"
    else:
        # The concrete bytes_at_fuel and bytes_at_predicate_fuel from BytesAtSpec.v.
        terms = f"{nat_list(src)} {i} {nat_list(last)}"
        body = f"bytes_at_run {24 + 4 * len(last) + 15 * (1 + len(last))} true bytes_at {helper} same_bytes {terms}"
        clause = f"bytes_at_predicate_run {2 + 15 * (1 + len(last))} true {helper} same_bytes {terms}"
        wf = f"bytes_at_wf {terms} /\\ bytes_at_requires {i} {nat_list(last)}"
    result, alternate = bool_literal(row["result"]), bool_literal(row["alternative"])
    ensures = row["ensures"][0]
    goals = [
        ("body", body, row["result"]),
        ("actual", f"{clause} {result}", ensures["actual"]),
        ("alternative", f"{clause} {alternate}", ensures["alternative"]),
    ]
    return wf, [f"Example {name}_{kind} :\n  {run} = Returned {bool_literal(outcome)}.\n"
                f"Proof. {'reduce_checked_entry. ' if function == 'bytes_at' and kind == 'body' else ''}"
                "vm_compute. reflexivity. Qed.\n" for kind, run, outcome in goals]


def render(records):
    parts = ["""(* Generated by observed_calls.py; do not edit.
   The exported Core agrees with the reference interpreter's result and both
   clause outcomes for these concrete, checked lexer calls only. This finite
   differential check does not prove correctness of the fragment or export. *)
From Stdlib Require Import List Arith Lia NArith.
From ContractPilot Require Import Fragment ByteIsCore BytesAtSpec BytesAtCore
  SameBytesCore SameBytesBoundary SameBytesProof BytesAtProof.
Import ListNotations.

Local Ltac prove_entry :=
  unfold bytes_at_requires; apply Nat.compare_le_iff;
  rewrite Nat2N.inj_compare, Nat2N.inj_sub, N2Nat.id; vm_compute; discriminate.

(* Reduce the checked usize.MAX guard without materializing its unary nat.
   These rewrites justify the arithmetic only; the generated entry blocks
   still have to reduce, and the remaining body and clause compute directly. *)
Local Ltac reduce_checked_entry :=
  lazymatch goal with
  | |- bytes_at_run _ true bytes_at bytes_at_ensures_0 same_bytes _ ?i ?p = _ =>
      let room := fresh "room" in
      let sub := fresh "sub" in
      let within := fresh "within" in
      assert (room : bytes_at_requires i p) by prove_entry;
      assert (sub : checked_sub (N.to_nat usize_max) (length p) =
                    Some (N.to_nat usize_max - length p))
        by (apply sub_fits;
            [apply Nat.compare_le_iff; rewrite Nat2N.inj_compare, N2Nat.id; vm_compute; discriminate
            |apply max_fit; apply Nat.le_refl]);
      assert (within : (i <=? N.to_nat usize_max - length p) = true)
        by (apply Nat.leb_le; exact room);
      unfold bytes_at_run; reduce_bytes;
      rewrite linked_step; reduce_bytes;
      rewrite linked_step; reduce_bytes;
      change 18446744073709551615%N with usize_max;
      rewrite (proj1 max_facts); reduce_bytes;
      cbn [length] in sub, within;
      rewrite sub; reduce_bytes;
      let test := type of within in
      let reduced := eval cbn [Nat.leb] in test in
      change reduced in within;
      rewrite within; reduce_bytes;
      (* The remaining code never reads these guard temporaries. Generalize
         them rather than forcing their values during strict VM evaluation. *)
      let n := eval cbn [length] in (length p) in
      generalize (N.to_nat usize_max - n), (N.to_nat usize_max); intros
  end.
"""]
    for probe, alternative, calls in records:
        name = f"{probe.name}_{alternative}"
        parts.append(f"(* observed/{probe.record(alternative)}; calls in return order, indexed from zero. *)")
        domain = []
        for index, (args, row) in enumerate(calls):
            wf, examples = call_examples(f"{name}_{index}", probe.function, args, row)
            domain.append(f"({wf})")
            parts.extend(examples)
        parts.append(f"Example {name}_entries :\n  " + " /\\\n  ".join(domain) + ".\n"
                     "Proof.\n"
                     "  unfold well_formed, bytes_at_wf, bytes64.\n"
                     "  repeat match goal with\n"
                     "  | |- _ /\\ _ => split\n"
                     "  | |- Forall _ _ => constructor\n"
                     "  | |- usize64 _ => unfold usize64; vm_compute; reflexivity\n"
                     "  | |- bytes_at_requires _ _ => prove_entry\n"
                     "  | |- _ => solve [lia]\n"
                     "  end.\n"
                     "Qed.\n")
    return ("\n".join(parts).rstrip("\n") + "\n").encode("utf-8")


def refresh(andc, check):
    stale = []
    records = []
    evidence = []
    with TemporaryDirectory(prefix="andlang-pilot-observed-") as tmp:
        for probe, alternative in RECORDS:
            name = probe.record(alternative)
            path, rerun = OBSERVED / name, Path(tmp) / name
            source = OBSERVED / f"{probe.name}.and"
            proc = subprocess.run(
                [andc, "interp", "--error-format=short", "--contracts=all", "--observe", f"Lexer.{probe.function}",
                 "--alternative", alternative, "-o", rerun, "compiler", "--", "lex", source],
                cwd=ROOT, capture_output=True, timeout=180, check=False,
            )
            require(proc.returncode == 0, f"{name}: interpreter exited {proc.returncode}:\n"
                    f"{proc.stdout.decode(errors='replace')}{proc.stderr.decode(errors='replace')}")
            fresh, calls = load_record(rerun, probe, alternative)
            if check:
                if path.exists():
                    recorded, calls = load_record(path, probe, alternative)
                    if recorded != fresh:
                        stale.append(path)
                else:
                    stale.append(path)
            else:
                evidence.append((path, fresh))
            records.append((probe, alternative, calls))
    # In refresh mode these are the exact validated bytes that will be written.
    generated = render(records)
    if check:
        if not ROCQ.exists() or ROCQ.read_bytes() != generated:
            stale.append(ROCQ)
        for path in stale:
            print(f"stale: {path.relative_to(ROOT)}", file=sys.stderr)
        return 1 if stale else 0
    for path, raw in evidence:
        path.write_bytes(raw)
    ROCQ.write_bytes(generated)
    return 0


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("andc", type=Path, help="path to the self-hosted compiler")
    parser.add_argument("--check", action="store_true", help="check the records and Rocq file without writing")
    args = parser.parse_args()
    try:
        return refresh(args.andc.resolve(), args.check)
    except (OSError, ValueError, subprocess.SubprocessError) as exc:
        print(f"observed calls: {exc}", file=sys.stderr)
        return 2


if __name__ == "__main__":
    sys.exit(main())
