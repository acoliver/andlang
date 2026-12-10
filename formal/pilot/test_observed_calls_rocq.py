#!/usr/bin/env python3
"""Manual positive and mutation controls; run with the same ANDC as observed_calls.py."""

import argparse
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
from tempfile import TemporaryDirectory
from time import perf_counter

sys.dont_write_bytecode = True
import observed_calls as pilot


DEPENDENCIES = (
    "Fragment", "ByteIsCore", "SameBytesBoundary", "SameBytesSpec",
    "SameBytesCore", "SameBytesProof", "SameBytesFullProof", "BytesAtSpec", "BytesAtCore", "BytesAtProof",
)


def run_rocq(rocq, formal, name):
    return subprocess.run([rocq, "compile", "-q", "-Q", "pilot", "ContractPilot", f"pilot/{name}.v"],
                          cwd=formal, capture_output=True, text=True, check=False)


def regenerate(observed):
    return pilot.render((probe, alt, pilot.load_record(observed / probe.record(alt), probe, alt)[1])
                        for probe, alt in pilot.RECORDS)


def change_result(row):
    row["result"] = not row["result"]


def change_clause(row):
    clause = row["ensures"][0]
    clause["alternative"] = not clause["alternative"]


def change_byte(row):
    # The first recorded probe tests '/' at index 1, which holds '*'.
    pilot.require(row["args"][1:] == ["1", "47"] and row["result"] is False, "first probe changed")
    row["args"][2] = "42"


def controls(scratch, andc, rocq):
    formal = scratch / "formal"
    work = formal / "pilot"
    work.mkdir(parents=True)
    observed = work / "observed"
    shutil.copytree(pilot.OBSERVED, observed)
    source = work / pilot.ROCQ.name
    shutil.copyfile(pilot.ROCQ, source)
    for name in DEPENDENCIES:
        shutil.copyfile(pilot.PILOT / f"{name}.v", work / f"{name}.v")
        proc = run_rocq(rocq, formal, name)
        pilot.require(proc.returncode == 0, proc.stdout + proc.stderr)

    baseline = source.read_bytes()
    pilot.require(regenerate(observed) == baseline, "unmodified records produce different Rocq source")
    started = perf_counter()
    proc = run_rocq(rocq, formal, "ObservedCalls")
    pilot.require(proc.returncode == 0, proc.stdout + proc.stderr)
    print(f"Unmodified ObservedCalls.v compiled in {perf_counter() - started:.3f} s", flush=True)

    record = observed / "byte_is.false.json"
    original = record.read_bytes()
    for mutate, kind in [(change_result, "body"), (change_clause, "alternative"), (change_byte, "body")]:
        report = json.loads(original)
        mutate(report["calls"][0])
        record.write_text(json.dumps(report), encoding="utf-8")
        generated = regenerate(observed)
        source.write_bytes(generated)
        proc = run_rocq(rocq, formal, "ObservedCalls")
        name = f"byte_is_false_0_{kind}"
        # The proof is two lines after the Example declaration.
        lines = generated.decode().splitlines()
        proof_line = lines.index(f"Example {name} :") + 3
        pilot.require(proc.returncode != 0 and re.search(rf"line {proof_line},", proc.stderr)
                      and "Unable to unify" in proc.stderr, proc.stdout + proc.stderr)
        print(f"{mutate.__name__}: rejected at {name} (line {proof_line})\n{proc.stderr.strip()}", flush=True)

    # The last record mutation is still in place. Restore the Rocq file so
    # the CLI is checking against the original, passing snapshot pair.
    source.write_bytes(baseline)
    shutil.copyfile(pilot.PILOT / "observed_calls.py", work / "observed_calls.py")
    shutil.copytree(pilot.ROOT / "compiler", scratch / "compiler")
    env = dict(os.environ, ANDLANG_CACHE_DIR=str(scratch / "cache"))
    env.setdefault("ANDLANG_STD_DIR", str(pilot.ROOT / "stage0/std"))
    env.setdefault("ANDLANG_RUNTIME_DIR", str(pilot.ROOT / "stage0/runtime"))
    proc = subprocess.run([sys.executable, work / "observed_calls.py", andc, "--check"],
                          cwd=scratch, env=env, capture_output=True, text=True, check=False)
    pilot.require(proc.returncode == 1 and "stale: formal/pilot/observed/byte_is.false.json" in proc.stderr,
                  f"expected stale record (status 1), got {proc.returncode}:\n{proc.stdout}{proc.stderr}")
    print(f"Stale record rejected (status 1)\n{proc.stderr.strip()}", flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("andc", type=Path)
    parser.add_argument("--rocq", default="rocq")
    args = parser.parse_args()
    try:
        with TemporaryDirectory(prefix="andlang-pilot-control-") as tmp:
            controls(Path(tmp), args.andc.resolve(), args.rocq)
    except (OSError, ValueError) as exc:
        print(f"observed calls control: {exc}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
