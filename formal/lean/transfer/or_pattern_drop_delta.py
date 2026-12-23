"""Observe selected-alternative destruction; not a destructor proof.

Run only legal source. The previous native C execution is intentionally not
attempted: the fixed bug included destruction of the wrong variant payload.
Record Core and C emission hashes as diagnostic evidence, never as proof.
"""
import argparse
import hashlib
import json
from pathlib import Path
import subprocess
import sys
import tempfile

import gate3_tail_delta as tail
import parser_group_delta as delta

ROOT = Path(__file__).resolve().parents[3]
UPSTREAM = "7454445e3151b590c0cdc0de87cd08564b36e027"
PREVIOUS = "f8b443303f5dbf1224b9d630d92b7d602f1391a7"
CASES = ("or_guard", "or_nested_under_ref", "or_part_kept", "or_same_variant")

# Two of three alternatives move the same field. Its destruction exception
# must hold for either selected alternative, but not for the third one.
REPEATED_SOURCE = """struct T { n: i64 }
impl Drop for T {
    fn drop(mut self) { println("drop {self.n}") }
}
fn t(n: i64) -> T { T { n } }
enum E { A(i64, T, T) }
fn make(k: i64, n: i64) -> E { E.A(k, t(n), t(n + 1)) }
fn taken(take e: E) -> i64 {
    match take e {
        .A(0, x, _) | .A(1, x, _) | .A(_, _, x) => x.n,
    }
}
fn main() {
    println("{taken(make(0, 10))}")
    println("{taken(make(1, 12))}")
    println("{taken(make(2, 14))}")
}
"""
REPEATED_OUTPUT = "drop 10\ndrop 11\n10\ndrop 12\ndrop 13\n12\ndrop 15\ndrop 14\n15\n"


def digest(data):
    return hashlib.sha256(data).hexdigest()


def run(exe, mode, source):
    result = subprocess.run([str(exe), mode, "--error-format=short", str(source)],
                            cwd=ROOT, capture_output=True, timeout=180)
    return result


def capture(result):
    return dict(exit=result.returncode, stdout=result.stdout.decode(),
                stderr=result.stderr.decode())


def observe(before, after, source, expected):
    record = dict(case=source.stem, source_sha256=digest(source.read_bytes()),
                  expected_stdout=expected, before={}, after={})
    for exe, phase in ((before, "before"), (after, "after")):
        obs = record[phase]
        obs["check"] = capture(run(exe, "check", source))
        obs["interp"] = capture(run(exe, "interp", source))
        obs["oc"] = capture(run(exe, "oc", source))
        # The current graph emitter explicitly refuses destructors. Do not
        # silently turn changed graph support into an already-replayed proof.
        delta.require(obs["oc"]["exit"] == 3 and not obs["oc"]["stdout"] and
                      "has a destructor" in obs["oc"]["stderr"],
                      (source.stem, "unexpected graph observation", obs["oc"]))
        if phase == "after":
            obs["run"] = capture(run(exe, "run", source))
            delta.require(obs["check"] == dict(exit=0, stdout="", stderr=""),
                          (source.stem, obs["check"]))
            for mode in ("interp", "run"):
                delta.require(obs[mode] == dict(exit=0, stdout=expected, stderr=""),
                              (source.stem, mode, obs[mode]))
        for mode in ("core", "emit-c"):
            result = run(exe, mode, source)
            obs[mode] = dict(exit=result.returncode, stdout_sha256=digest(result.stdout),
                             bytes=len(result.stdout), stderr=result.stderr.decode())
            if phase == "after":
                delta.require(result.returncode == 0 and result.stdout and not result.stderr,
                              (source.stem, mode, obs[mode]))
    record["proof"] = "no_graph"
    return record


def focused(args):
    before, after = args.before.resolve(strict=True), args.after.resolve(strict=True)
    rows = []
    for name in CASES:
        source = ROOT / "tests" / "run" / "drop" / (name + ".and")
        rows.append(observe(before, after, source, source.with_suffix(".out").read_text()))
    with tempfile.TemporaryDirectory(prefix="or_pattern_") as tmp:
        source = Path(tmp) / "or_repeated_origin.and"
        source.write_text(REPEATED_SOURCE)
        rows.append(observe(before, after, source, REPEATED_OUTPUT))
    # User verification documentation now cites this existing contract
    # demonstration. Replay it in the real interpreter (including --observe).
    witness = subprocess.run([sys.executable, "-B", str(ROOT / "formal/cases/adequacy/replay.py"),
                              str(after)], cwd=ROOT, capture_output=True, timeout=180)
    delta.require(witness.returncode == 0 and not witness.stderr, capture(witness))
    evidence = dict(upstream=UPSTREAM, previous=PREVIOUS,
                    cases=rows, adequacy_interpreter=json.loads(witness.stdout),
                    kernel_replay="blocked: destructor graphs not emitted",
                    solver_credit="none")
    args.evidence.write_text(json.dumps(evidence, indent=2) + "\n")
    print("FOCUSED", len(rows), "legal cases, both current engines match; adequacy witness replayed")
    for row in rows:
        print(row["case"], "prior interpreter", "matched" if
              row["before"]["interp"] == dict(exit=0, stdout=row["expected_stdout"], stderr="")
              else "different", "current graph refused")


def census(args):
    old, before = tail.census_rows(args.census_before)
    new, after = tail.census_rows(args.census_after)
    prior = json.loads(Path(__file__).with_name("gate3_tail_compiler_census.json").read_text())
    delta.require(before == prior["after"], "prior census differs from recorded hash or summary")

    def diff(a, b):
        return [dict(key=k[0], kind=k[1], fate=k[2], detail=k[3], count=n)
                for k, n in sorted((a - b).items())]

    removed, added = diff(old, new), diff(new, old)
    losses = [r for r in removed if r["fate"] == "valid" and r["detail"] == ""]
    report = dict(upstream=UPSTREAM, previous=PREVIOUS, before=before, after=after,
                  prior_hash_matches=True, prior_summary_matches=True,
                  removed=removed, added=added, closed_row_losses=losses,
                  evidence="compiler_census_observation")
    args.evidence.write_text(json.dumps(report, indent=2) + "\n")
    print(before["summary"], after["summary"],
          "Raw closed row losses: " + str(losses), sep="\n")


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--before", type=Path)
    p.add_argument("--after", type=Path)
    p.add_argument("--prior-ledger", type=Path)
    p.add_argument("--ledger", type=Path)
    p.add_argument("--census-before", type=Path)
    p.add_argument("--census-after", type=Path)
    p.add_argument("--evidence", type=Path, required=True)
    p.add_argument("--jobs", type=int, default=6)
    args = p.parse_args()
    if args.census_before:
        census(args)
    elif args.prior_ledger:
        delta.observe_pins(args, args.after.resolve(strict=True), args.before.resolve(strict=True),
                           outputs={}, upstream=UPSTREAM, prior_upstream=PREVIOUS)
    else:
        focused(args)


if __name__ == "__main__":
    main()
