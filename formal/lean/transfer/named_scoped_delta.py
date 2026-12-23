"""Observe the named scoped-call lowering delta (b872a3f6).

Reuse the previous full-source pin and independent graph replay machinery.
No runtime execution of illegal pins or proof credit for compiler verdicts.
"""
import argparse
import json
import os
import re
import shutil
import tempfile
from pathlib import Path

import gate3_tail_delta as tail
import parser_group_delta as delta

UPSTREAM = "b872a3f63bd669316a7b92c881af9e17ff0f144a"
PREVIOUS = "7454445e3151b590c0cdc0de87cd08564b36e027"

# The literal map text is 23 bytes; the list text is 22 bytes. Compute
# expected results from the source inputs, not from either interpreter.
OUTPUTS = {
    "scoped_oe_t_local_wiped_after_use": "23 0",
    "scoped_oe_t_other_field": "first value long enough\n23",
    "scoped_oe_t_shared_none_then_some": "8 0",
    "scoped_oe_t_shared_self_loop": "1",
    "scoped_oe_t_shared_text": "23 0",
    "scoped_oe_t_alternatives": str(22 + 1 + 22 + 2),
    "scoped_oe_t_copy_part_kept": "8",
    "scoped_oe_t_in_block": "22",
    "scoped_oe_t_in_loop_break": "23",
    "scoped_oe_t_is_value": "true",
    "scoped_oe_t_tail_if": "22",
    "scoped_oe_t_tail_match": "23",
    "scoped_oe_t_tail_unit": "list value long enough\n1",
    "scoped_oe_t_two_names": "45",
    "scoped_oe_t_two_names_crossed": "45",
    "scoped_oe_t_unused": "0",
    "scoped_of_t_crossed": "first value long enough\nother value long enough",
    "scoped_of_t_wipe_and_leave": "first value long enough",
    "scoped_of_t_loop_break": "first value long enough",
}
OUTPUTS = {k: v + "\n" for k, v in OUTPUTS.items()}


# Ordered MIR markers: the names must hold their originating storage until
# their own and derived uses finish. An early-exit edge is distinct from
# the lexical release in dead code after return. These checks do not
# establish CFG correspondence, but detect omission of the key ops.
MIR_MARKERS = {
    "scoped_oe_t_local_wiped_after_use": (
        "bind #0 s5 = stand 3(lend s1.1, lend p0)", "branch s5.0",
        "use n3", "release #0", "_ = stand 5(lend s1.1)"),
    "scoped_oe_t_copy_part_kept": (
        "bind #0", "branch s5.0", "exit #0", "return = move s6",
        "use n2", "held #0", "release #0", "_ = stand 4(lend s0.0)"),
    "scoped_oe_t_tail_match": (
        "bind #0", "branch s4.0", "use n2", "exit #0",
        "return = move s5", "release #0"),
    "scoped_oe_t_two_names": (
        "bind #0", "bind #1", "exit #1", "exit #0", "return = move s8",
        "exit #1", "exit #0", "return = move s9", "use n3", "use n4",
        "exit #1", "exit #0", "return = move s10"),
    "scoped_oe_t_two_names_crossed": (
        "bind #0 s7 = stand 6(lend s0.1.1.0)",
        "bind #1 s9 = stand 7(lend s0.1.0, lend s8)", "use n3", "release #1",
        "use n5", "release #0", "_ = stand 5(lend s0.1.1.0)",
        "_ = stand 4(lend s0.1.0)"),
    "scoped_oe_t_in_loop_break": (
        "bind #0", "exit #0", "again L3", "exit #0", "break L0",
        "use n4", "release #0", "again L3"),
    "scoped_oe_t_unused": (
        "bind #0 s2 = stand 6(lend s0.1.1.0)", "release #0",
        "_ = stand 5(lend s0.1.1.0)"),
    "scoped_of_t_crossed": (
        "bind #0", "bind #1", "use n3", "_ = stand 3(lend s0.0)",
        "use n4", "exit #1", "exit #0"),
    "scoped_of_t_wipe_and_leave": (
        "bind #0", "_ = stand 3(lend s0.0)", "exit #0", "return = lit",
        "use n2", "exit #0", "return = move s6"),
    "scoped_of_t_loop_break": (
        "bind #0", "use n2", "_ = stand 3(lend s0.0)", "break L0", "exit #0"),
}


def markers(args):
    exe = Path(os.environ["ANDC"]).resolve(strict=True)
    rows = {n: (s, p, fn) for n, s, p, fn in delta.transfer.collect()}
    evidence = []
    for name, ordered in MIR_MARKERS.items():
        source, pin, fn = rows[name]
        with tempfile.TemporaryDirectory(prefix="named_mir_") as tmp:
            path = Path(tmp) / ("OgPin_" + name + ".and")
            path.write_text(source)
            obs, details = delta.observation(exe, path, name, pin, fn)
            want = "true" if pin == "Legal" else "false"
            delta.require(obs["oc"] == want and obs["source_check"] == "true",
                          (name, obs, details))
            mir = delta.run(exe, path, "oc-mir")
            delta.require(mir.returncode == 0 and not mir.stderr, (name, mir.stderr))
            # Restrict marker order to the pinned function, not its helpers.
            bodies = re.split(r"^fn \d+ ([^\n]+)\n", mir.stdout.decode(), flags=re.M)
            matches = [body for key, body in zip(bodies[1::2], bodies[2::2]) if key == fn]
            delta.require(len(matches) == 1, (name, "missing pinned MIR body"))
            body = matches[0]
            pos = 0
            for marker in ordered:
                found = body.find(marker, pos)
                delta.require(found >= 0, (name, "missing ordered MIR marker", marker))
                pos = found + len(marker)
            evidence.append(dict(name=name, function=fn,
                                 source_sha256=obs["source_sha256"],
                                 graph_sha256=obs["graph_sha256"],
                                 mir_sha256=delta.digest(mir.stdout),
                                 ordered_markers=ordered, graph=want,
                                 evidence="not_replayed"))
    args.marker_evidence.write_text(json.dumps(evidence, indent=2) + "\n")
    print("MIR MARKER CONTROLS", len(evidence))



# Input-only mutations of three legal fixtures: exercise the absent second
# name, the early return under a loan, and the shared-receiver loop exit.
PATHS = (
    ("scoped_oe_t_two_names", 't.insert(1, "first value long enough"',
     't.insert(2, "first value long enough"', "1\n"),
    ("scoped_oe_t_shared_self_loop", "ks.push(1)", "ks.push(6)", "none\n"),
    ("scoped_of_t_wipe_and_leave", 'm: one("other value long enough")',
     "m: List[String].new()", ""),
)


def paths(args):
    exe = Path(os.environ["ANDC"]).resolve(strict=True)
    prior = args.before.resolve(strict=True)
    rows = {n: (s, p, fn) for n, s, p, fn in delta.transfer.collect()}
    evidence = []
    for name, old, new, expected in PATHS:
        source, pin, fn = rows[name]
        delta.require(pin.startswith("Legal") and source.count(old) == 1,
                      (name, "variant anchor"))
        with tempfile.TemporaryDirectory(prefix="named_path_") as tmp:
            path = Path(tmp) / ("OgPin_" + name + "_path.and")
            path.write_text(source.replace(old, new, 1))
            before, bd = delta.observation(prior, path, name, pin, fn)
            after, ad = delta.observation(exe, path, name, pin, fn)
            delta.require(before["source_check"] == after["source_check"] == "true"
                          and after["upstream"] != "mismatch", (name, before, after, ad))
            for binary in (prior, exe):
                delta.runtime(binary, path, expected)
            evidence.append(dict(case=name, old=old, new=new, expected_stdout=expected,
                                 before=before, after=after,
                                 before_details=bd, after_details=ad,
                                 evidence="no_graph" if after["oc"] == "refused" else "not_replayed"))
    args.path_evidence.write_text(json.dumps(evidence, indent=2) + "\n")
    print("PATH CONTROLS", len(evidence), "real interpreter outcomes")



def replay_paths(args):
    delta.require(shutil.which("rocq") and shutil.which("lean"), "kernel replay unavailable")
    exe = Path(os.environ["ANDC"]).resolve(strict=True)
    rows = {n: (s, p, fn) for n, s, p, fn in delta.transfer.collect()}
    unresolved = set()
    for name, old, new, expected in PATHS:
        source, pin, fn = rows[name]
        delta.require(pin.startswith("Legal") and source.count(old) == 1,
                      (name, "variant anchor"))
        cwd = Path.cwd()
        with tempfile.TemporaryDirectory(prefix="named_path_replay_") as tmp:
            try:
                os.chdir(tmp)
                pending = delta.transfer.replay(exe, [(name + "_path",
                    source.replace(old, new, 1), pin, fn)], args.jobs)
            finally:
                os.chdir(cwd)
        unresolved |= pending
    if unresolved:
        raise SystemExit("Unresolved path expectations: " + ", ".join(sorted(unresolved)))



def census(args):
    old, before = tail.census_rows(args.census_before)
    new, after = tail.census_rows(args.census_after)
    prior = json.loads(Path(__file__).with_name("or_pattern_compiler_census.json").read_text())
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
    print(before["summary"], after["summary"], "Raw closed row losses: " + str(losses), sep="\n")


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--before", type=Path)
    p.add_argument("--prior-ledger", type=Path)
    p.add_argument("--ledger", type=Path)
    p.add_argument("--evidence", type=Path)
    p.add_argument("--replay", type=Path)
    p.add_argument("--marker-evidence", type=Path)
    p.add_argument("--path-evidence", type=Path)
    p.add_argument("--replay-paths", action="store_true")
    p.add_argument("--jobs", type=int, default=6)
    p.add_argument("--new-only", action="store_true")
    p.add_argument("--reuse-focused", type=Path)
    p.add_argument("--census-before", type=Path)
    p.add_argument("--census-after", type=Path)
    args = p.parse_args()
    # Configure the shared runner for this exact delta without editing prior
    # evidence, replay roots, or historical inventory.
    tail.UPSTREAM, tail.PREVIOUS, tail.OUTPUTS = UPSTREAM, PREVIOUS, OUTPUTS
    if args.replay:
        tail.replay(args)
    elif args.replay_paths:
        replay_paths(args)
    elif args.path_evidence:
        paths(args)
    elif args.marker_evidence:
        markers(args)
    elif args.census_before:
        census(args)
    else:
        tail.pin_delta(args)


if __name__ == "__main__":
    main()
