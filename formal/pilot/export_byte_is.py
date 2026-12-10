#!/usr/bin/env python3
"""Translate only the compiler's Lexer.byte_is Core and its linked ensures."""

import argparse
from dataclasses import dataclass
from pathlib import Path
import re
import subprocess
import sys


ROOT = Path(__file__).resolve().parents[2]
OWNER = "u0:lexer:Lexer.byte_is"
NAME = "Lexer.byte_is"
SUFFIX = ".predicate.ensures.0"
N = r"(0|[1-9][0-9]{0,9})"
V, S = "v" + N, "s" + N
HEADER = rf"  fn {N} (\S+) source={N} params=\[([^\]]*)\] slots={N} values={N} entry={N}"
RULE = r" \[(sem\.desugar\.[a-z_]+)\]"
# Constructor and operand grammar. No wildcard primitive, path or input.
OPS = (
    ("Load", rf"{V} = load {S}"),
    ("GetSrc", rf"{V} = get {S}\.0"),
    ("Store", rf"store {S}, {V}"),
    ("Len", rf"{V} = text\.Len\({V}\)"),
    ("ByteAt", rf"{V} = text\.ByteAt\({V}, {V}\)"),
    ("Lt", rf"{V} = lt\({V}, {V}\)"),
    ("Eq", rf"{V} = eq\({V}, {V}\)"),
    ("Ne", rf"{V} = ne\({V}, {V}\)"),
    ("Not", rf"{V} = not\({V}\)"),
    ("ContractsOn", rf"{V} = contracts_on\.2\(\)"),
    ("CallEnsures", rf"{V} = call f{N}\({V}, {V}, {V}, {V}\)"),
)
TERMS = (
    ("Goto", rf"goto {N}"),
    ("Branch", rf"branch {V} \? {N} : {N}"),
    ("Ret", rf"ret {V}"),
    ("ContractFail", rf"contract_fail\(clause {N}, {re.escape(NAME)}\)"),
)


class Unsupported(ValueError):
    pass


def require(ok, detail):
    if not ok:
        raise Unsupported(detail)


def one(items, label):
    items = list(items)
    require(len(items) == 1, f"expected exactly one {label}, found {len(items)}")
    return items[0]


@dataclass
class Function:
    owner: str
    params: tuple
    slots: int
    values: int
    entry: int
    blocks: list
    sites: list


def instruction(text, patterns, suffix):
    for op, pattern in patterns:
        m = re.fullmatch(pattern + suffix, text)
        if m:
            args = m.groups()[:-1] if suffix else m.groups()
            return op, tuple(map(int, args)), m.groups()[-1] if suffix else None
    raise Unsupported(f"instruction or operands: {text!r}")


def parse_function(rows, fid, name, owner, sig, ops, terms, resolve, validate=None):
    h = re.fullmatch(HEADER, rows[0])
    require(h and int(h[1]) == fid and h[2] == name, f"function header: {rows[0]!r}")
    params = tuple(f"s{i}" for i in range(len(sig)))
    require(tuple(h[4].split(" ")) == params, f"{owner}: parameter ABI")
    f = Function(owner, tuple(range(len(params))), *map(int, h.groups()[4:]), [], [])
    require(len(params) <= f.slots < 2**32 and f.values < 2**32, f"{owner}: frame size")
    current = None
    for row in rows[1:]:
        b = re.fullmatch(r"    block " + N, row)
        if b:
            require(current is None and int(b[1]) == len(f.blocks), f"{owner}: block order or missing terminator")
            current = []
            continue
        require(current is not None and row.startswith("      "), f"{owner}: misplaced line {row!r}")
        block, offset = len(f.blocks), len(current)
        try:
            if re.fullmatch(r".*" + RULE, row[6:]):
                op, args, rule = instruction(row[6:], ops, RULE)
                op, args, check = resolve(op, args, rule)
                if check:
                    f.sites.append(((block, offset), check))
                current.append((op, args, rule))
            else:
                op, args, _ = instruction(row[6:], terms, "")
                op, args, check = resolve(op, args, None)
                if check:
                    f.sites.append(((block, offset), check))
                f.blocks.append((current, (op, args)))
                current = None
        except Unsupported as exc:
            raise Unsupported(f"{owner} block {block}:{offset}: {exc}") from exc
    require(current is None and f.entry < len(f.blocks), f"{owner}: missing terminator or invalid entry")
    (validate or validate_operands)(f, sig)
    return f, int(h[3])


def targets(term):
    op, a = term
    return a if op == "Goto" else a[1:] if op == "Branch" else ()


def validate_operands(f, sig):
    # Topological order from the entry. Every block must be checked, including
    # both arms of branches; cycles and disconnected blocks are unsupported.
    visiting, done, order = set(), set(), []

    def visit(b):
        require(b < len(f.blocks), f"{f.owner}: bad branch target {b}")
        require(b not in visiting, f"{f.owner}: cyclic CFG")
        if b not in done:
            visiting.add(b)
            for dest in targets(f.blocks[b][1]):
                visit(dest)
            visiting.remove(b)
            done.add(b)
            order.append(b)

    visit(f.entry)
    require(len(done) == len(f.blocks), f"{f.owner}: disconnected block")
    states = {f.entry: dict(zip((("s", s) for s in f.params), sig))}
    written = set()
    for b in reversed(order):
        state = states[b].copy()
        ops, (term, args) = f.blocks[b]
        for k, (op, a, _) in enumerate(ops):
            try:
                validate_op(op, a, state, written, f)
            except Unsupported as exc:
                raise Unsupported(f"{f.owner} block {b}:{k}: {exc}") from exc
        if term in ("Ret", "Branch"):
            require(state.get(("v", args[0])) == "bool", f"{f.owner} block {b}: {term} needs a defined bool v{args[0]}")
        for dest in targets((term, args)):
            # Definite initialization and consistent types across predecessors.
            old = states.get(dest, state)
            states[dest] = {key: ty for key, ty in old.items() if state.get(key) == ty}


def validate_op(op, a, state, written, f):
    def read(kind, i, ty=None):
        got = state.get((kind, i))
        require(got is not None and (ty is None or got == ty), f"{op}: unexpected or undefined operand {kind}{i} (need {ty})")
        return got

    dest, *src = a
    if op == "Store":
        require(len(f.params) <= dest < f.slots, f"Store: invalid scratch destination s{dest}")
        state["s", dest] = read("v", src[0])
        return
    require(dest < f.values and dest not in written, f"{op}: invalid or duplicate v{dest}")
    if op in ("ConstUsize", "ConstBool"):
        ty = {"ConstUsize": "usize", "ConstBool": "bool"}[op]
    elif op == "Load":
        ty = read("s", src[0])
    elif op == "GetSrc":
        require(src == [0], "GetSrc: expected shared receiver s0.0")
        read("s", src[0], "receiver")
        ty = "text"
    elif op in ("Eq", "Ne"):
        left, right = (read("v", i) for i in src)
        require(left == right and left in ("bool", "byte", "usize"), f"{op}: incompatible scalars")
        ty = "bool"
    else:
        inputs, ty = {
            "Len": (("text",), "usize"),
            "ByteAt": (("text", "usize"), "byte"),
            "Lt": (("usize", "usize"), "bool"),
            "Gt": (("usize", "usize"), "bool"),
            "Ge": (("usize", "usize"), "bool"),
            "Le": (("usize", "usize"), "bool"),
            "AddUsize": (("usize", "usize"), "usize"),
            "SubUsize": (("usize", "usize"), "usize"),
            "Not": (("bool",), "bool"),
            "ContractsOn": ((), "bool"),
            "CallEnsures": (("bool", "usize", "text", "byte"), "bool"),
            "CallTextEnsures": (("bool", "usize", "text", "text"), "bool"),
            "CallLinked": (("text", "usize", "text", "usize"), "bool"),
            "CallSelf": (("text", "usize", "text", "usize"), "bool"),
        }[op]
        require(len(src) == len(inputs), f"{op}: wrong arity")
        for i, needed in zip(src, inputs):
            read("v", i, needed)
    state["v", dest] = ty
    written.add(dest)


def dump_sections(dump):
    rows = dump.split("\n")
    require(re.fullmatch(r"core entry=" + N, rows[0]) and rows[-1] == "", "not a complete Core dump")
    headers = [i for i, row in enumerate(rows) if row.startswith("  fn ")] + [len(rows) - 1]
    require(len(headers) > 1, "no Core functions")
    return rows[:headers[0]], rows, headers


def owner_id(meta, owner):
    row = one((r for r in meta if r.startswith("  owner ") and r.endswith(f' "{owner}"')), owner)
    m = re.fullmatch(rf'  owner {N} "{re.escape(owner)}"', row)
    require(m, f"bad owner row: {row!r}")
    fid = int(m[1])
    one((r for r in meta if r.startswith(f"  owner {fid} ")), f"owner ID {fid}")
    return fid


def get_func(meta, rows, headers, fid, name, owner, sig, ops, terms, resolve, validate=None):
    start, end = one(((a, z) for a, z in zip(headers, headers[1:]) if rows[a].startswith(f"  fn {fid} ")), owner + " body")
    f, source = parse_function(rows[start:end], fid, name, owner, sig, ops, terms, resolve, validate)
    sites = {}
    for r in meta:
        if r.startswith(f"  site {fid}:"):
            m = re.fullmatch(rf'  site {fid}:{N}:{N} "({re.escape(owner)} (sem\.desugar\.[a-z_]+)(?: \+[0-9]+:[0-9]+/[0-9]+)?(?: #[0-9]+)?)"', r)
            require(m, f"bad site: {r!r}")
            key = (int(m[1]), int(m[2]))
            require(key not in sites, f"duplicate site: {r!r}")
            sites[key] = (m[3], m[4])
    require({k: v[1] for k, v in sites.items()} == dict(f.sites), f"{owner}: check-site mismatch")
    return f, source, sites


def clause_decl(meta, owner, kind):
    c = one((r for r in meta if re.match(rf"  clause {N} \S+ of {re.escape(owner)} ", r)), "clause of " + owner)
    cm = re.fullmatch(rf'  clause {N} {re.escape(kind)}\.0 of {re.escape(owner)} "([^"\\]+)"', c)
    require(cm, f"bad clause row: {c!r}")
    clause, clause_text = int(cm[1]), cm[2]
    require("(*" not in clause_text and "*)" not in clause_text, "unsupported characters in clause text")
    one((r for r in meta if r.startswith(f"  clause {clause} ")), f"clause ID {clause}")
    return clause, clause_text


def extract(dump):
    meta, rows, headers = dump_sections(dump)
    parent, helper = owner_id(meta, OWNER), owner_id(meta, OWNER + SUFFIX)
    require(parent != helper, "aliased function IDs")
    clause, clause_text = clause_decl(meta, OWNER, "ensures")
    link = one((r for r in meta if r.startswith(f"  predicate {helper} ")), "helper predicate link")
    require(link == f"  predicate {helper} clause {clause}", "helper links to wrong clause")
    require(not any(r.startswith(f"  predicate {parent} ") for r in meta), "parent is itself a predicate")
    one((r for r in meta if r.startswith("  predicate ") and r.endswith(f" clause {clause}")), "predicate for clause")

    def resolver(fid):
        def resolve(op, args, rule):
            if op == "CallEnsures":
                require(fid != helper and args[1] == helper, "call is not to the linked ensures helper")
                return op, args[:1] + args[2:], rule  # The only helper in the Rocq program.
            if op == "ContractFail":
                require(fid != helper and args == (clause,), "failure is not of the linked ensures clause")
                return op, (), "sem.desugar.panic"
            return op, args, rule if op == "ByteAt" else None
        return resolve

    body, source, body_sites = get_func(meta, rows, headers, parent, NAME, OWNER,
                                       ("receiver", "usize", "byte"), OPS, TERMS, resolver(parent))
    pred, helper_source, pred_sites = get_func(meta, rows, headers, helper, NAME + SUFFIX, OWNER + SUFFIX,
                                              ("bool", "usize", "text", "byte"), OPS, TERMS, resolver(helper))
    require(source == helper_source and source < 2**32, "parent/helper source mismatch")
    require(sum(op == "CallEnsures" for ops, _ in body.blocks for op, _, _ in ops) == 1, "expected one ensures call")
    require(sum(term == "ContractFail" for _, (term, _) in body.blocks) == 1, "expected one contract failure")
    return body, pred, body_sites, pred_sites, clause_text


def rocq(name, args):
    return "(" + " ".join((name, *map(str, args))) + ")" if args else name


def render_fn(name, f, sites):
    params = "; ".join(map(str, f.params))
    text = [f"(* {f.owner} *)", f"Definition {name} : code :=",
            f"  Code [{params}] {f.slots} {f.values} {f.entry} ["]
    for b, (ops, (term, a)) in enumerate(f.blocks):
        text.append(f"    (* block {b} *) Block [")
        for k, (op, args, rule) in enumerate(ops):
            comment = sites.get((b, k), (rule,))[0]
            text.append(f"      {rocq(op, args)}{';' if k + 1 < len(ops) else ''} (* {comment} *)")
        comment = sites.get((b, len(ops)))
        trailer = f" (* {comment[0]} *)" if comment else ""
        text.append(f"    ] {rocq(term, a)}{';' if b + 1 < len(f.blocks) else ''}{trailer}")
    return "\n".join(text + ["  ]."])


def translate(dump):
    body, pred, body_sites, pred_sites, clause_text = extract(dump)
    return "\n\n".join((
        "(* Generated by export_byte_is.py from `andlang core compiler`; do not edit. *)\n"
        "From Stdlib Require Import List.\n"
        "From ContractPilot Require Import Fragment.\n"
        "Import ListNotations.",
        render_fn("byte_is", body, body_sites),
        f"(* ensures.0 of {OWNER}: {clause_text} *)\n"
        + render_fn("byte_is_ensures_0", pred, pred_sites),
        "Definition u0_lexer_Lexer_byte_is_body : Prop :=\n"
        "  body_correct byte_is byte_is_ensures_0.",
        "Definition u0_lexer_Lexer_byte_is_ensures_0 : Prop :=\n"
        "  predicate_exact byte_is_ensures_0.",
        "Definition u0_lexer_Lexer_byte_is_ensures_0_determined : Prop :=\n"
        "  predicate_determined byte_is_ensures_0.",
        "Definition u0_lexer_Lexer_byte_is_ensures_0_on_return : Prop :=\n"
        "  ensures_on_return byte_is byte_is_ensures_0.\n",
    ))


def export_main(translate, label, description):
    parser = argparse.ArgumentParser(description=description)
    parser.add_argument("compiler", type=Path, help="self-hosted andlang executable")
    parser.add_argument("--package", type=Path, default=ROOT / "compiler")
    parser.add_argument("--check", type=Path, help="compare bytes instead of emitting to stdout")
    args = parser.parse_args()
    try:
        dump = subprocess.check_output([args.compiler.resolve(), "core", "--error-format=short", args.package.resolve()])
        fresh = translate(dump.decode("utf-8")).encode("utf-8")
        if args.check is None:
            sys.stdout.buffer.write(fresh)
        elif args.check.read_bytes() != fresh:
            print(f"stale generated Core: {args.check}", file=sys.stderr)
            return 1
        else:
            print(f"fresh generated Core matches {args.check}")
    except (Unsupported, UnicodeError, OSError, subprocess.CalledProcessError, RecursionError) as exc:
        print(f"{label} export unsupported: {exc}", file=sys.stderr)
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(export_main(translate, "byte_is", __doc__))
