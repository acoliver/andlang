#!/usr/bin/env python3
"""Reflect the full Lexer.bytes_at Core and its checked same_bytes link."""

from collections import deque
import re
import sys

from export_byte_is import (
    N, OPS, TERMS, V, Unsupported, dump_sections, export_main, get_func,
    one, owner_id, render_fn, require, targets, validate_op,
)
import export_same_bytes as same

NAME = "Lexer.bytes_at"
BODY_TERMS = TERMS[:-1] + (("ContractFail", rf"contract_fail\(clause {N}, {re.escape(NAME)}\)"),)
OWNER = "u0:lexer:" + NAME
SIG = ("receiver", "usize", "text")
OPS = tuple(pair for pair in OPS if pair[0] != "CallEnsures") + tuple(
    pair for pair in same.OPS if pair[0] in ("Le", "AddUsize", "SubUsize")
) + (
    ("Gt", rf"{V} = gt\({V}, {V}\)"),
    ("Ge", rf"{V} = ge\({V}, {V}\)"),
    ("Const", rf"{V} = const {N}"),
    ("CallLinked", rf"{V} = call f{N}\({V}, {V}, {V}, {V}\)"),
)
RULES = {
    "Load": {"read", "for", "loop", "logic", "temp"}, "GetSrc": {"place"},
    "Store": {"let", "for", "jump", "logic", "temp"}, "Const": {"literal"},
    "Len": {"intrinsic"}, "ByteAt": {"intrinsic"}, "ContractsOn": {"intrinsic"},
    "Lt": {"for"}, "Le": {"ops"}, "Gt": {"ops"}, "Ge": {"ops"},
    "Eq": {"ops"}, "Ne": {"ops"}, "Not": {"ops"}, "SubUsize": {"ops"},
    "AddUsize": {"ops", "for"}, "CallLinked": {"call"},
}


def validate_cfg(f, sig):
    # Each SSA destination has exactly one static definition, but that
    # definition may be executed repeatedly. Check all edges up front.
    written = set()
    for ops, term in f.blocks:
        for op, args, _ in ops:
            if op != "Store":
                require(args[0] not in written, f"duplicate v{args[0]}")
                written.add(args[0])
        for dest in targets(term):
            require(dest < len(f.blocks), f"bad branch target {dest}")

    # Unseen blocks start at top. The entry has a real incoming edge from
    # the initial frame. A new predecessor can only remove facts after the
    # first visit. Replay transfer on each change, checking reads again;
    # at convergence each incoming fact holds on *all* paths, even back edges.
    states = {f.entry: dict(zip((("s", s) for s in f.params), sig))}
    work = deque([f.entry])
    while work:
        b = work.popleft()
        state = states[b].copy()
        ops, (term, args) = f.blocks[b]
        local = set()
        for k, (op, a, _) in enumerate(ops):
            try:
                validate_op(op, a, state, local, f)
            except Unsupported as exc:
                raise Unsupported(f"{f.owner} block {b}:{k}: {exc}") from exc
        if term in ("Ret", "Branch"):
            require(state.get(("v", args[0])) == "bool", f"block {b}: {term} needs a defined bool")
        for dest in targets((term, args)):
            old = states.get(dest)
            new = state if old is None else {k: t for k, t in old.items() if state.get(k) == t}
            if old != new:
                states[dest] = new
                work.append(dest)
    require(len(states) == len(f.blocks), "disconnected block")


def check_clause_paths(f, failures):
    # The first gate is at entry. The second gate selects the postcondition.
    # On every syntactic path, a failure must be reached through the enabled
    # arm of its own gate. This identifies failures even if the IDs are swapped.
    gates = {}
    calls = []
    for b, (ops, (term, args)) in enumerate(f.blocks):
        for k, (op, a, _) in enumerate(ops):
            if op == "ContractsOn":
                require(k == len(ops) - 1 and term == "Branch" and a == args[:1],
                        "expected a contracts gate")
                gates[b] = args[1:]
            if op == "CallLinked":
                calls.append(b)
    entry = f.entry
    require(len(gates) == 2 and entry in gates, "expected entry and postcondition gates")
    post = one((b for b in gates if b != entry), "postcondition gate")
    call = one(calls, "same_bytes call")
    seen = set()
    work = [(entry, None, None)]
    while work:
        b, pre_on, post_on = work.pop()
        key = b, pre_on, post_on
        if key in seen:
            continue
        seen.add(key)
        if b == failures["requires"]:
            require(pre_on is True and post_on is None, "requires failure outside its gate")
        if b in (failures["ensures"], call):
            require(post_on is True, "ensures failure or call outside its gate")
        if b == entry:
            require(pre_on is None, "reentered requires gate")
            yes, no = gates[b]
            work.extend(((yes, True, None), (no, False, None)))
        elif b == post:
            require(post_on is None, "reentered ensures gate")
            yes, no = gates[b]
            work.extend(((yes, pre_on, True), (no, pre_on, False)))
        else:
            work.extend((dest, pre_on, post_on) for dest in targets(f.blocks[b][1]))


def extract(dump):
    meta, rows, headers = dump_sections(dump)
    fid, callee = owner_id(meta, OWNER), owner_id(meta, same.OWNER)
    require(fid < 2**32 and fid != callee, "invalid function IDs")
    same.extract(dump)  # Validate the selected callee's header, signature and body too.
    declarations = [r for r in meta if re.match(rf"  clause {N} \S+ of {re.escape(OWNER)} ", r)]
    require(len(declarations) == 2, "expected two bytes_at clauses")
    ids, texts = {}, {}
    for kind in ("requires", "ensures"):
        row = one((r for r in declarations if f" {kind}.0 of {OWNER} " in r), kind + ".0")
        m = re.fullmatch(rf'  clause {N} {kind}\.0 of {re.escape(OWNER)} "([^"\\]+)"', row)
        require(m and int(m[1]) < 2**32 and not any(x in m[2] for x in ("(*", "*)")),
                f"bad clause row: {row!r}")
        ids[kind], texts[kind] = int(m[1]), m[2]
        one((r for r in meta if r.startswith(f"  clause {m[1]} ")), f"clause ID {m[1]}")
    require(not any(r.startswith("  predicate ") and
                    (r.startswith(f"  predicate {fid} ") or
                     any(r.endswith(f" clause {c}") for c in ids.values())) for r in meta),
            "expected two inline clauses, not predicate helpers")

    def resolve(op, args, rule):
        if op == "ContractFail":
            require(args[0] in ids.values(), "failure of an unrelated clause")
            # Keep the classification until after checking the guard paths.
            return op, args, "sem.desugar.panic"
        if rule is None:
            return op, args, None

        require(rule.removeprefix("sem.desugar.") in RULES[op], f"{op}: unexpected rule {rule}")
        if op == "CallLinked":
            require(args[1] == callee, "call target is not the selected same_bytes")
            args = args[:1] + args[2:]
        if op == "Const":
            dst, lid = args
            require(lid < 2**32, "literal ID out of range")
            row = one((r for r in meta if r.startswith(f"  lit {lid} ")), f"literal {lid}")
            lit = re.fullmatch(rf"  lit {lid} int (0|[1-9][0-9]{{0,19}}) usize", row)
            if lit:
                require(int(lit[1]) < 2**64, f"nonrepresentable usize literal: {row!r}")
                return "ConstUsize", (dst, int(lit[1])), None
            lit = re.fullmatch(rf"  lit {lid} bool (true|false)", row)
            require(lit, f"unsupported literal: {row!r}")
            return "ConstBool", (dst, lit[1]), None
        return op, args, rule if op in ("ByteAt", "AddUsize", "SubUsize", "CallLinked") else None

    body, source, sites = get_func(meta, rows, headers, fid, NAME, OWNER, SIG, OPS, BODY_TERMS,
                                   resolve, validate_cfg)
    require(source < 2**32, "source ID out of range")
    failures = {kind: one((b for b, (_, term) in enumerate(body.blocks)
                           if term == ("ContractFail", (cid,))), f"{kind} failure")
                for kind, cid in ids.items()}
    check_clause_paths(body, failures)
    for kind, b in failures.items():
        body.blocks[b] = body.blocks[b][0], ("RequiresFail" if kind == "requires" else "ContractFail", ())
    return body, sites, texts


def translate(dump):
    body, sites, texts = extract(dump)
    return "\n\n".join((
        "(* Generated by export_bytes_at.py from `andlang core compiler`; do not edit. *)\n"
        "From Stdlib Require Import List NArith.\n"
        "From ContractPilot Require Import Fragment BytesAtSpec SameBytesCore.\n"
        "Import ListNotations.",
        "\n".join(f"(* {kind}.0 of {OWNER}: {text} *)" for kind, text in texts.items())
        + "\n" + render_fn("bytes_at", body, sites),
        "Definition u0_lexer_Lexer_bytes_at_body : Prop :=\n"
        "  bytes_at_correct bytes_at same_bytes.\n",
    ))


if __name__ == "__main__":
    sys.exit(export_main(translate, "bytes_at", __doc__))
