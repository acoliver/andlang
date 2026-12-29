#!/usr/bin/env python3
"""Generate the D030 lexer pilot's contract report from a single Core dump."""

import argparse
from collections import defaultdict
import json
from pathlib import Path
import re
import subprocess
import sys
from tempfile import TemporaryDirectory

# Invoked directly by the freshness check, without writing into the pilot.
sys.dont_write_bytecode = True
import export_byte_is as byte_is
import export_bytes_at as bytes_at
import export_same_bytes as same_bytes
from export_byte_is import N, ROOT, dump_sections, owner_id, require

PILOT = Path(__file__).resolve().parent
EXPORTERS = {m.__name__: m for m in (byte_is, same_bytes, bytes_at)}
PREMISES = ["core-export", "core-fragment", "str-length", "usize-64"]
CLASSIFICATIONS = {"not-requested", "unsupported", "unknown"}
IDENT = r"[A-Za-z_][A-Za-z0-9_]*"
SCHEMA = "andlang-contract-report-v1"


class Contradiction(ValueError):
    pass


def load_ledger():
    return json.loads((PILOT / "goals.json").read_bytes())


def insert(mapping, key, value, label):
    require(key not in mapping, f"duplicate {label}")
    mapping[key] = value


class CoreInventory:
    def __init__(self, dump):
        self.meta, lines, headers = dump_sections(dump)
        self.bodies = {}
        self.owners = {}
        self.clauses = {}
        self.predicates = {}
        self.sites = defaultdict(list)
        for start, end in zip(headers, headers[1:]):
            fid = int(lines[start].split()[1])
            insert(self.bodies, fid, lines[start + 1:end], f"function body f{fid}")
        for row in self.meta:
            if row.startswith("  owner "):
                m = re.fullmatch(rf'  owner {N} "(.*)"', row)
                require(m, f"malformed owner: {row}")
                insert(self.owners, int(m[1]), m[2], row)
            elif row.startswith("  clause "):
                m = re.fullmatch(rf'  clause {N} ([a-z]+)\.{N} of (.+?) ".*"', row)
                require(m, f"malformed clause: {row}")
                insert(self.clauses, int(m[1]), (m[2], int(m[3]), m[4]), row)
            elif row.startswith("  predicate "):
                m = re.fullmatch(rf"  predicate {N} clause {N}", row)
                require(m, f"malformed predicate link: {row}")
                fid, cid = map(int, m.groups())
                insert(self.predicates, fid, cid, row)
            elif row.startswith("  site "):
                m = re.fullmatch(rf'  site {N}:{N}:{N} "(.* (sem\.desugar\.[a-z_-]+)(?: [^"]*)?)"', row)
                require(m, f"malformed site: {row}")
                self.sites[int(m[1])].append((int(m[2]), int(m[3]), m[4], m[5]))
        for fid, cid in self.predicates.items():
            require(fid in self.owners and fid in self.bodies and cid in self.clauses,
                    f"unresolved predicate link f{fid} clause {cid}")
        self.requires = {owner for kind, _, owner in self.clauses.values() if kind == "requires"}

    def ensures(self, owner):
        return [(cid, index) for cid, (kind, index, who) in self.clauses.items()
                if who == owner and kind == "ensures"]

    def goals(self, owner):
        body = owner_id(self.meta, owner)
        ensures = self.ensures(owner)
        expected = {}
        for _, index in ensures:
            identity = f"{owner} ensures.{index}"
            insert(expected, identity, {"clause-holds"}, identity)
        if set(cid for cid, _ in ensures) & set(self.predicates.values()):
            expected[owner] = {"determined"}
        helpers = [fid for fid, cid in self.predicates.items() if self.clauses[cid][2] == owner]
        require(body not in self.predicates, f"{owner}: pilot body is a predicate")
        for fid in [body, *helpers]:
            for identity, kind in self.site_goals(fid, fid != body):
                insert(expected, identity, kind, f"site identity {identity}")
        return expected

    def site_goals(self, fid, is_clause):
        blocks = {}
        require(fid in self.bodies, f"{self.owners[fid]}: no Core body")
        current = None
        for line in self.bodies[fid]:
            if line.startswith("    block "):
                block = int(line.split()[1])
                current = []
                insert(blocks, block, current, f"block {block} in {self.owners[fid]}")
            elif line.startswith("      "):
                require(current is not None, f"{self.owners[fid]}: instruction outside a block")
                current.append(line.strip())
        locations = set()
        for block, offset, identity, rule in self.sites[fid]:
            require(identity.startswith(self.owners[fid] + " " + rule), f"site owner mismatch: {identity}")
            require((block, offset) not in locations, f"duplicate site location: {identity}")
            locations.add((block, offset))
            require(block in blocks and offset < len(blocks[block]), f"unresolved site: {identity}")
            if rule == "sem.desugar.panic":
                continue
            if rule == "sem.desugar.call":
                call = re.match(rf"(?:v{N} = )?call f{N}\(", blocks[block][offset])
                require(call and int(call[2]) in self.owners and int(call[2]) in self.bodies,
                        f"unresolved direct call: {identity}")
                if self.owners[int(call[2])] in self.requires:
                    yield identity, {"call-permitted"}
            else:
                yield identity, {"clause-defined"} if is_clause else {"site-safe", "clause-defined"}


def check_goals(inventory, function):
    owner = function["owner"]
    unclaimed = inventory.goals(owner)
    for goal in function["goals"]:
        identity, kind = goal["identity"], goal["kind"]
        expected = unclaimed.pop(identity, None)
        require(expected, f"{identity}: no such unclaimed goal for {owner}")
        require(kind in expected, f"{identity}: expected {' or '.join(sorted(expected))}, got {kind}")
        require(goal["judgment"] == ("A" if kind == "determined" else "I"), f"{identity}: wrong judgment")
        require(("evidence" in goal) != ("classification" in goal), f"{identity}: expected evidence or classification")
        if "evidence" in goal:
            require(isinstance(goal["evidence"], list) and goal["evidence"], f"{identity}: empty evidence")
        else:
            classification = goal["classification"]
            require(classification["status"] in CLASSIFICATIONS and isinstance(classification["reason"], str)
                    and classification["reason"].strip(), f"{identity}: invalid classification")
    require(not unclaimed, f"{owner}: missing ledger goals: {', '.join(unclaimed)}")


def build_report(dump, ledger):
    inventory = CoreInventory(dump)
    functions = ledger["functions"]
    require(sorted(f["owner"] for f in functions) == sorted(m.OWNER for m in EXPORTERS.values()),
            "ledger must list the three pilot owners exactly once")
    for function in functions:
        check_goals(inventory, function)
    artifacts = {f["owner"]: (ROOT / f["artifact"]).read_bytes() for f in functions}
    entries, rows, fresh = [], [], {}
    for function in functions:
        owner, artifact = function["owner"], function["artifact"]
        exporter = EXPORTERS[function["exporter"]]
        require(exporter.OWNER == owner, f"{owner}: wrong exporter {function['exporter']}")
        fresh[owner] = exporter.translate(dump).encode("utf-8") == artifacts[owner]
        entries.append({"owner": owner, "artifact": artifact, "core": "fresh" if fresh[owner] else "differs"})
        for goal in function["goals"]:
            row = {key: goal[key] for key in ("judgment", "kind", "identity")}
            row["function"] = owner
            if "classification" in goal:
                row.update({k: goal["classification"][k] for k in ("status", "reason")})
            elif fresh[owner]:
                row.update(status="conditional", premises=PREMISES, evidence=goal["evidence"])
            else:
                row.update(status="not-requested",
                           reason=f"The checked proofs are about {artifact}, which this Core does not match.")
            rows.append(row)
    # BytesAtCore names the linked callee but does not serialize its code.
    require(not fresh[bytes_at.OWNER] or fresh[same_bytes.OWNER],
            f"{bytes_at.OWNER}: fresh export depends on stale {same_bytes.OWNER} artifact")
    for gap in ledger["source_gaps"]:
        require(any(row["identity"] == gap["identity"] and row["function"] == gap["function"] for row in rows),
                f"{gap['identity']}: source gap does not name a report row")
    return {"schema": SCHEMA, "functions": entries, "rows": rows, "source_gaps": ledger["source_gaps"]}, inventory


def rocq_bindings(ledger):
    modules, pairs = {}, {}
    for function in ledger["functions"]:
        artifact = (ROOT / function["artifact"]).read_text(encoding="utf-8")
        for module in function["modules"]:
            require(re.fullmatch(IDENT, module), f"invalid Rocq module {module}")
            modules[module] = None
        for row in function["goals"]:
            for evidence in row.get("evidence", []):
                goal, theorem = evidence["goal"], evidence["theorem"]
                require(re.fullmatch(IDENT, goal) and re.fullmatch(IDENT, theorem),
                        f"{row['identity']}: invalid Rocq evidence name")
                require(re.search(rf"^Definition {goal} : Prop\s*:=", artifact, re.M),
                        f"{row['identity']}: {goal} is not a generated Prop in {function['artifact']}")
                pairs[goal, theorem] = None
    lines = ["(* Generated by report.py from goals.json; do not edit. *)",
             f"From ContractPilot Require Import {' '.join(modules)}."]
    for k, (goal, theorem) in enumerate(pairs, 1):
        lines.extend(["", f"Definition report_evidence_{k} : {goal} := {theorem}.",
                      f"Print Assumptions report_evidence_{k}."])
    return ("\n".join(lines) + "\n").encode("utf-8")


def observed_witness(trace, function, owner, alternative, ensures):
    has_text_param = owner == bytes_at.OWNER
    schema = f"andlang-observed-projected-calls-v{2 if has_text_param else 1}"
    layout = [{"abi": 0, "kind": "receiver_field", "field": "src", "type": "str"},
              {"abi": 1, "kind": "scalar", "type": "usize"},
              {"abi": 2, "kind": "text_parameter", "type": "str"} if has_text_param else
              {"abi": 2, "kind": "scalar", "type": "u8"}]
    require((trace["schema"], trace["function"], trace["owner"]) == (schema, function, owner),
            f"{owner}: unexpected observation schema, function or owner")
    arguments, texts, calls = (trace[key] for key in ("arguments", "texts", "calls"))
    require(arguments == layout and all(type(arg["abi"]) is int for arg in arguments),
            f"{owner}: unexpected observation arguments layout")
    require(isinstance(texts, list) and all(isinstance(t, str) and re.fullmatch(r"(?:[0-9a-f]{2})*", t) for t in texts),
            f"{owner}: invalid observation text table")
    require(isinstance(calls, list) and calls and ensures, f"{owner}: observation missing calls or ensures")
    witness = None
    for i, call in enumerate(calls):
        label = f"{owner} observation call {i}"
        args = call["args"]
        require(isinstance(args, list) and len(args) == len(arguments), f"{label}: wrong argument count")
        for arg, arg_layout in zip(args, arguments):
            if arg_layout["type"] == "str":
                require(type(arg) is int and 0 <= arg < len(texts), f"{label}: invalid text index")
            else:
                limit = 2**64 if arg_layout["type"] == "usize" else 256
                require(isinstance(arg, str) and re.fullmatch(r"0|[1-9][0-9]{0,19}", arg)
                        and int(arg) < limit, f"{label}: invalid scalar argument")
        checks = call["ensures"]
        require(isinstance(checks, list) and all(type(c["index"]) is int and type(c["actual"]) is bool
                and type(c["alternative"]) is bool for c in checks)
                and sorted(c["index"] for c in checks) == ensures, f"{label}: incomplete or malformed ensures")
        require(type(call["requires_passed"]) is bool and type(call["result"]) is bool
                and call["alternative"] is alternative, f"{label}: invalid requires, result or alternative")
        weak = (call["requires_passed"] and call["result"] != alternative
                and all(c["actual"] and c["alternative"] for c in checks))
        require(call["weak"] is weak, f"{label}: inconsistent weak flag")
        if weak and witness is None:
            witness = {"schema": schema, "alternative": alternative, "call": call,
                       "arguments": arguments, "texts": texts}
    return witness


def run_observation(command, path):
    result = subprocess.run(command, capture_output=True, check=True, timeout=180)
    require(path.is_file(), "interpreter succeeded without publishing its observation")
    return result, json.loads(path.read_bytes())


def add_observation(report, inventory, args):
    targets = [row for row in report["rows"] if row["kind"] == "determined"
               and row["function"] == "u0:lexer:" + args.observe]
    require(len(targets) == 1, f"{args.observe}: no pilot determination goal")
    row = targets[0]
    owner = row["function"]
    with TemporaryDirectory(prefix="andlang-contract-report-") as tmp:
        path = Path(tmp) / "calls.json"
        _, trace = run_observation(
            [args.compiler.resolve(), "interp", "--error-format=short", "--observe", args.observe,
             "--alternative", args.alternative, "-o", path, args.package.resolve(), "--", "lex", args.lex.resolve()], path)
    witness = observed_witness(trace, args.observe, owner, args.alternative == "true",
                               sorted(index for _, index in inventory.ensures(owner)))
    if witness:
        if row["status"] == "conditional":
            raise Contradiction(f"{owner}: observed weak result contradicts checked determination evidence")
        row.pop("reason", None)
        row.update(status="weak", witness=witness)


def compare(path, data):
    if not path.is_file() or path.read_bytes() != data:
        print(f"stale generated artifact: {path}", file=sys.stderr)
        return 1
    return 0


def generate(args):
    ledger = load_ledger()
    dump = subprocess.check_output([args.compiler.resolve(), "core", "--error-format=short", args.package.resolve()])
    report, inventory = build_report(dump.decode("utf-8"), ledger)
    bindings = rocq_bindings(ledger)
    if args.observe is not None:
        add_observation(report, inventory, args)
    data = (json.dumps(report, indent=2, sort_keys=True) + "\n").encode("utf-8")
    stale = 0
    if args.check is not None:
        stale |= compare(args.check, data)
    if args.check_rocq is not None:
        stale |= compare(args.check_rocq, bindings)
    if not stale:
        if args.emit_rocq:
            sys.stdout.buffer.write(bindings)
        elif args.check is None and args.check_rocq is None:
            sys.stdout.buffer.write(data)
    return stale


def guarded(action):
    try:
        return action()
    except Contradiction as exc:
        print(f"tool-error: {exc}", file=sys.stderr)
        return 3
    except (OSError, ValueError, KeyError, TypeError, subprocess.SubprocessError, RecursionError) as exc:
        print(f"tool-error: {exc}", file=sys.stderr)
        if isinstance(exc, subprocess.CalledProcessError) and exc.stderr:
            print(exc.stderr.decode("utf-8", errors="replace").rstrip(), file=sys.stderr)
        return 2


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("compiler", type=Path, metavar="ANDC")
    parser.add_argument("--package", type=Path, default=ROOT / "compiler")
    parser.add_argument("--check", type=Path, metavar="REPORT.json")
    parser.add_argument("--check-rocq", type=Path, metavar="FILE.v")
    parser.add_argument("--emit-rocq", action="store_true")
    parser.add_argument("--observe", metavar="FUNCTION")
    parser.add_argument("--alternative", choices=("true", "false"))
    parser.add_argument("--lex", type=Path, metavar="FILE")
    args = parser.parse_args(argv)
    observation_args = (args.observe, args.alternative, args.lex)
    if any(x is not None for x in observation_args) and not all(x is not None for x in observation_args):
        parser.error("--observe, --alternative and --lex must be used together")
    return guarded(lambda: generate(args))


if __name__ == "__main__":
    sys.exit(main())
