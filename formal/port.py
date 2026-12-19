"""Inventory Rocq audit entry points and their explicit Lean replay requirements.

This migration tool reports correspondence claims, never equivalence or certification.
The kernel, not this inventory, checks the Lean theorems. Give no credit for Z3.
"""
import argparse
from collections import Counter
from pathlib import Path
import re
import subprocess

FORMAL = Path(__file__).resolve().parent
# Keys are actual Rocq identifiers. Repeated report aliases do not add obligations.
MAP = {
    "core0_safety": "Core0.core0_safety",
    "byte_is_body": "Pilot.bodyAll Pilot.bodyExact",
    "byte_is_predicate": "Pilot.clauseAll Pilot.exactClause",
    "byte_is_ensures": "Pilot.ensuresOnReturn",
    "byte_is_adequate": "Pilot.determination",
    "same_bytes_full": "Pilot.sameFull",
    "same_bytes_rejects_requires": "Pilot.sameRejects",
    "same_bytes_boundary": "Pilot.Boundary.correct",
    "bytes_at_body": "Pilot.Window.correct",
    "bytes_at_rejects_requires": "Pilot.Window.rejects",
    "bytes_at_predicate": "Pilot.Window.predicate",
    "bytes_at_ensures": "Pilot.Window.ensures",
    "bytes_at_adequate": "Pilot.Window.determined",
}
MAP["byte_is_evidence"] = " ".join(v for k, v in MAP.items() if k.startswith("byte_is_"))
# A mapping is specific to a module. Never let a repeated local name like
# 'audited' accidentally count for every importer.
DIRECT = {
    "theories/Assumptions.v": {"core0_safety"},
    "pilot/ByteIsAssumptions.v": {"byte_is_evidence"},
    "pilot/SameBytesAssumptions.v": {"same_bytes_boundary"},
    "pilot/SameBytesFullAssumptions.v": {"same_bytes_full"},
    "pilot/SameBytesRequiresAssumptions.v": {"same_bytes_rejects_requires"},
    "pilot/BytesAtAssumptions.v": {k for k in MAP if k.startswith("bytes_at_")},
}


GROUPS = {
    "theories/GraphHandoffAssumptions.v": {
        "validate11_conservative": "Validator.Handoff.validate11_conservative",
    },
    "theories/OriginsAssumptions.v": {
        "audited": (
            "Origins.originSafety Origins.invalidationExact Origins.exactCheck"
        ),
    },
    "theories/WitnessAssumptions.v": {
        "witness_safety": (
            "Origins.witnessSafety"
        ),
    },
    "theories/ValidatorAssumptions.v": {
        "audited": (
            "Origins.validateExact Origins.validatedSafety"
        ),
    },
    "theories/ExitAssumptions.v": {
        "audited": (
            "Core0.Exit.exitSafety Core0.Exit.exitsExact Core0.Exit.noIteration "
            "Core0.Exit.routeExact"
        ),
    },
    "theories/DeferredAssumptions.v": {
        "defer_safety": (
            "Core0.Deferred.deferSafety"
        ),
    },
    "theories/DestructionAssumptions.v": {
        "audited": (
            "Core0.Destruction.destructionOrder Core0.Destruction.legalTrace"
        ),
    },
    "theories/CapturesAssumptions.v": {
        "audited": (
            "Core0.Captures.captureSafety Core0.Captures.footprint"
        ),
    },
    "theories/AdequacyAssumptions.v": {
        "audited": (
            "D028.Finite.exactCheck D028.Finite.forbiddenExact D028.Finite.cleanExact "
            "D028.Finite.Boundary.controls D028.Debit.implementation D028.Debit.refinement "
            "D028.Debit.goodBodyWeakSummary D028.Debit.unique D028.Debit.direct "
            "D028.Debit.alternate D028.Debit.controls D028.Lease.conditional D028.Lease.controls "
            "D028.Lease.sameResult D028.Lease.lyingDriver D028.Caller.filtered D028.Caller.gap "
            "D028.Interleaving.cyclicOrder D028.Interleaving.controls"
        ),
    },
    "theories/GraphIndexAssumptions.v": {"audited": "Validator.Row.present8In"},
    "theories/GraphJoinAssumptions.v": {
        "audited": (
            "Validator.Join.bothRequired Validator.Join.distinctJobs Validator.Join.identicalJobs "
            "Machine.test_GraphJoin_branch_traces_0 Machine.test_GraphJoin_branch_traces_1"
        ),
    },
    "theories/DeterminationAssumptions.v": {
        "proof_audit": (
            "D028.Bounded.outputPairsIff D028.Bounded.candidatesIff D028.Bounded.candidateOkIff "
            "D028.Bounded.searchSound D028.Bounded.noWitnessUniversal D028.Bounded.noWitnessNone "
            "D028.Bounded.strictAcceptance"
        ),
        "controls": (
            "D028.DebitControls.weakSpec D028.DebitControls.moneySpec D028.DebitControls.feePair "
            "D028.DebitControls.rejectWeak D028.DebitControls.forgetAmount "
            "D028.DebitControls.positive D028.DebitControls.deterministicWrong "
            "D028.Choice.intentional D028.Choice.noVacuity"
        ),
    },
}


def inventory(root, verbose=False):
    paths = []
    for line in (root / "_CoqProject").read_text().splitlines():
        if not line.strip() or line.startswith(("-Q ", "#")):
            continue
        if not re.fullmatch(r"(?:theories|pilot)/\w+\.v", line) or not (root / line).is_file():
            raise ValueError(f"unexpected manifest entry {line!r}")
        paths.append(line)
    if not paths or len(paths) != len(set(paths)):
        raise ValueError("empty or duplicated manifest")
    audits = {p for p in paths if p.endswith("Assumptions.v")}
    report = "pilot/ReportAssumptions.v"
    if not (set(DIRECT) | set(GROUPS) | {report}) <= audits:
        raise ValueError("mapped audit disappeared")
    replay = (root / "lean/Replay.lean").read_text().split("for root in [", 1)[1].split("] do", 1)[0]
    roots = set(re.findall(r"`([\w.]+)", replay))
    pending = []
    mapped = 0
    for path in paths:
        if path not in audits:
            continue
        code = (root / path).read_text()
        names = re.findall(r"^Print Assumptions ([\w.]+)\.$", code, re.M)
        if not names or len(names) != code.count("Print Assumptions"):
            raise ValueError(f"unrecognized audit in {path}")
        if path == report:
            pairs = re.findall(r"^Definition (report_evidence_\d+) : \w+ := (\w+)\.$", code, re.M)
            if Counter(names) != Counter(k for k, _ in pairs):
                raise ValueError("report aliases changed")
            direct = {k: v for k, v in pairs}
        else:
            direct = {k: k for k in DIRECT.get(path, set())}
            if not (direct.keys() | GROUPS.get(path, {}).keys()) <= set(names):
                raise ValueError(f"mapped root disappeared from {path}")
        for name in names:
            key = direct.get(name)
            target = GROUPS.get(path, {}).get(name, MAP.get(key))
            if not target:
                pending.append((path, name))
                continue
            missing = set(target.split()) - roots
            if missing:
                raise ValueError(f"missing required replay roots {missing}")
            if verbose:
                print(path, name, "->", target)
            mapped += 1
    print(f"{len(paths)} sources, {len(audits)} audit files")
    print(f"{mapped} mapped Print Assumptions commands including aliases, {len(pending)} pending")
    print("Commands can audit tuples or repeat a claim. Counts do not measure proof parity.")
    return pending


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--pending", action="store_true")
    parser.add_argument("--mapped", action="store_true")
    parser.add_argument("--require-all", action="store_true")
    parser.add_argument("--since", metavar="REV", help="report upstream changes relative to REV")
    args = parser.parse_args()
    todo = inventory(FORMAL, args.mapped)
    if args.pending:
        for path, name in todo:
            print(path, name)
    if args.since:
        rev = subprocess.check_output(["git", "rev-parse", "--verify", "--end-of-options",
                                       args.since + "^{commit}"], cwd=FORMAL, text=True).strip()
        subprocess.run(["git", "diff", "--name-status", rev, "HEAD", "--", "formal/_CoqProject",
                        "formal/theories", "formal/pilot", "formal/oracle", "compiler/src"],
                       cwd=FORMAL.parent, check=True)
    if todo and args.require_all:
        raise SystemExit(1)
