"""Resolve audit members to the Rocq claims behind them.

A member may name an imported tuple. Each inner name is resolved the same way,
so every claim has a qualified identity and the tuples it came through. Only a
parenthesised tuple of names is read as an aggregate. Text only, no Rocq run.
"""
from pathlib import Path
import re

import coverage_links
import port

ASSUMPTIONS = frozenset(("Axiom", "Parameter", "Conjecture"))
_NAME = r"[A-Za-z_][\w.']*"
# A body that is one name or a tuple of names, with any parentheses.
_NAMES = re.compile(rf"[\s()]*@?{_NAME}(?:[\s()]*,[\s()]*@?{_NAME})*[\s()]*")


def _states_type(sentence):
    """Whether a type precedes any body. ``Example x := (a, b).`` has none."""
    depth = 0
    for token in re.finditer(r"[(\[{)\]}]|:=|:", sentence):
        word = token.group()
        if word in ("(", "[", "{"):
            depth += 1
        elif word in (")", "]", "}"):
            depth -= 1
        elif not depth:
            return word == ":"
    return False


class Resolver:
    """Resolve names to Rocq declarations through ``Require`` lines."""

    def __init__(self, root, manifests, rows, imports):
        self.root, self.read_imports = root, imports
        self.modules = {Path(p).stem: p for p in manifests}
        self.rows, self.by_name = {}, {}
        self.imports, self.closures, self.skeletons = {}, {}, {}
        for row in rows:
            self.rows.setdefault(row["source_path"], []).append(row)
            self.by_name[row["qualified_name"]] = row

    def direct(self, rel):
        if rel not in self.imports:
            stems = [n.split(".")[-1] for n in self.read_imports(rel)]
            self.imports[rel] = [self.modules[s] for s in stems if s in self.modules]
        return self.imports[rel]

    def closure(self, rel):
        if rel not in self.closures:
            seen, todo = set(), list(self.direct(rel))
            while todo:
                path = todo.pop()
                if path not in seen:
                    seen.add(path)
                    todo += self.direct(path)
            self.closures[rel] = sorted(seen)
        return self.closures[rel]

    def resolve(self, rel, member):
        """Qualified names that ``member`` may mean in ``rel``, never none."""
        found = self.candidates(rel, member)
        if not found:
            raise ValueError(f"ghost audit member in {rel}: {member}")
        return found

    def candidates(self, rel, member):
        """Declarations that ``member`` may name in ``rel``."""
        for scope in ([rel, *self.direct(rel)], [rel, *self.closure(rel)]):
            # "File.Module.name", which a member may give with or without File.
            dotted = [(r["qualified_name"].split("/")[-1], r["qualified_name"])
                      for p in scope for r in self.rows.get(p, ())]
            for match in (lambda n: member in (n, n.partition(".")[2]),
                          lambda n: n.endswith("." + member)):
                found = sorted({full for name, full in dotted if match(name)})
                if found:
                    return found
        return []

    def sentence(self, row):
        """The declaration's first sentence, without comments or strings."""
        rel = row["source_path"]
        if rel not in self.skeletons:
            self.skeletons[rel] = port.scrub((self.root / rel).read_bytes().decode(), "rocq")[1]
        return re.split(r"\.(?=\s|$)", self.skeletons[rel][
            row["start_offset"]:row["end_offset"]], maxsplit=1)[0]

    def is_alias(self, row):
        """Whether the body names another declaration, alone or in a tuple."""
        _, assign, body = self.sentence(row).rpartition(":=")
        return bool(assign and _NAMES.fullmatch(body)) and any(
            self.candidates(row["source_path"], name) for name in re.findall(_NAME, body))

    def _inner_names(self, row):
        """The names listed by an aggregate declaration."""
        name = row["qualified_name"]
        if row["kind"] != "Definition":
            raise ValueError(f"unsupported audit aggregate: {name} is {row['kind']}")
        sentence = self.sentence(row)
        head = re.search(
            rf"\bDefinition\s+{re.escape(name.rsplit('.', 1)[1])}(?![\w'])"
            r"\s*(?::(?!=)[^=]*?)?:=", sentence)
        if not head:
            raise ValueError(f"unsupported audit aggregate: {name} is not a plain tuple")
        return port.tuple_members(sentence[head.end():], name)

    def claims(self, declaration, names, chain=()):
        """Return (written names, aggregate chain, row) for each leaf claim."""
        row = self.by_name[declaration]
        if row["kind"] in ASSUMPTIONS or (row["kind"] in coverage_links.STATEMENTS
                                          and _states_type(self.sentence(row))):
            return [(names, list(chain), row)]
        if declaration in chain:
            raise ValueError(f"audit tuple cycle: {declaration}")
        found = []
        for member in self._inner_names(row):
            inner = self.resolve(row["source_path"], member)
            if len(inner) != 1:
                raise ValueError(f"ambiguous audit tuple member in {declaration}: "
                                 f"{member} may be {', '.join(inner)}")
            found += self.claims(inner[0], [*names, member], [*chain, declaration])
        return found


def _claim(record, names, chain, row):
    """One occurrence. A tuple member takes targets only from ``port.LEAVES``."""
    targets = (port.LEAVES.get(row["qualified_name"], "").split() if chain
               else record["lean_targets"])
    blocker = "" if targets else "no mapping"
    if row is None:
        blocker = record["blocker"]
    elif row["kind"] in ASSUMPTIONS:
        if targets:
            raise ValueError(f"audited Rocq assumption cannot be mapped as a proof: "
                             f"{row['qualified_name']} is {row['kind']}")
        blocker = "Rocq assumption, not a proof"
    elif "unfinished" in row:
        if targets:
            raise ValueError(f"audit counterpart has no completed proof: "
                             f"{row['qualified_name']} ends in {row['unfinished']}")
        blocker = f"no completed proof: {row['unfinished']}"
    return {
        "source_path": record["source_path"], "audit_command": record["audit_command"],
        "member": record["member"], "names": names, "chain": chain,
        "declaration": row and row["qualified_name"], "kind": row and row["kind"],
        "status": "mapped-audit" if targets else "unmapped",
        "lean_targets": list(targets), "blocker": blocker,
    }


def map_members(resolver, records):
    """Annotate member ``records`` and return every claim occurrence."""
    claims = []
    for record in records:
        found = resolver.resolve(record["source_path"], record["member"])
        record["declaration"] = found[0] if len(found) == 1 else None
        record["blocker"] = "" if record["lean_targets"] else "no mapping"
        if len(found) > 1:
            record.update(status="unmapped", lean_targets=[],
                          blocker=f"ambiguous declaration: {', '.join(found)}")
            claims.append(_claim(record, [record["member"]], [], None))
            continue
        leaves = resolver.claims(found[0], [record["member"]])
        imported = any(chain for _, chain, _ in leaves)
        if imported and record["lean_targets"]:
            raise ValueError(f"imported audit tuple cannot be mapped as one claim: "
                             f"{record['source_path']}: {record['member']}")
        made = [_claim(record, *leaf) for leaf in leaves]
        if imported:
            _cover(record, made)
        claims += made
    _check_leaves(resolver, claims)
    return claims


def _cover(record, claims):
    """A tuple member is covered when every claim behind it has a target."""
    open_claims = sum(not c["lean_targets"] for c in claims)
    record["status"] = "unmapped" if open_claims else "mapped-audit"
    record["blocker"] = (f"imported tuple, {open_claims} of {len(claims)} claims have no mapping"
                         if open_claims else "")


def _check_leaves(resolver, claims):
    """Each leaf mapping names a claim some tuple still holds and a required root."""
    imported = {c["declaration"] for c in claims if c["chain"]}
    stale = sorted(set(port.LEAVES) - imported)
    if stale:
        raise ValueError(f"stale imported leaf mapping: {', '.join(stale)}")
    for name in sorted(port.LEAVES):
        if resolver.is_alias(resolver.by_name[name]):
            raise ValueError(f"alias or tuple cannot be mapped as a proof: {name}")
    missing = ({t for targets in port.LEAVES.values() for t in targets.split()}
               - set(port.replay_roots(resolver.root)))
    if missing:
        raise ValueError(f"missing required replay roots {sorted(missing)}")


def _check_exclusive(claims):
    """A theorem standing for an imported claim cannot stand for another."""
    claimed = {}
    for claim in claims:
        for target in claim["lean_targets"]:
            claimed.setdefault(target, set()).add(claim["declaration"])
    for claim in claims:
        for target in claim["lean_targets"] if claim["chain"] else ():
            if len(claimed[target]) > 1:
                raise ValueError(f"imported claim shares a Lean target: {target} is claimed by "
                                 f"{', '.join(sorted(claimed[target]))}")


def check_targets(claims, pairs, lean_targets):
    """Audit targets must agree with the porting tables and with each other."""
    paired = {r["rocq"]: r["target"]["name"] for r in pairs}
    owners = {target: rocq for rocq, target in paired.items()}
    seen = {}
    for claim in claims:
        targets, declaration = claim["lean_targets"], claim["declaration"]
        if not targets:
            continue
        where = f"{claim['source_path']}: {claim['member']}"
        expected = paired.get(declaration)
        if expected and targets != [expected]:
            raise ValueError(
                f"audit target disagrees with its declaration pair at {where}: {declaration} "
                f"is paired with {expected}, mapped to {' '.join(targets)}")
        for target in targets:
            if owners.get(target, declaration) != declaration:
                raise ValueError(f"audit target of another declaration at {where}: {target} "
                                 f"is paired with {owners[target]}, not {declaration}")
            table = lean_targets.get(target, {}).get("lean_only_in")
            if table:
                raise ValueError(f"audit target is listed as Lean-only at {where}: "
                                 f"{target} in {table}")
        if seen.setdefault(declaration, targets) != targets:
            raise ValueError(f"conflicting audit targets for {declaration} at {where}")
    _check_exclusive(claims)


def totals(records, claims, pairs):
    """Separate occurrences from unique declarations."""
    paired = {r["rocq"] for r in pairs}
    # An ambiguous member has no identity, so each stays its own claim.
    unique = {c["declaration"] or (c["source_path"], c["member"]) for c in claims}
    mapped = {c["declaration"] for c in claims if c["lean_targets"]}
    aggregates = {(c["source_path"], c["audit_command"], c["member"])
                  for c in claims if c["chain"]}
    return {
        "audit_files_off_suffix": len({r["source_path"] for r in records
                                       if not r["source_path"].endswith("Assumptions.v")}),
        "audit_claim_occurrences": len(claims),
        "audit_claim_occurrences_nested": sum(bool(c["chain"]) for c in claims),
        "audit_claim_occurrences_mapped": sum(bool(c["lean_targets"]) for c in claims),
        "audit_claims_unique": len(unique),
        "audit_claims_unique_mapped": len(mapped),
        "audit_claims_unique_mapped_without_pair": len(mapped - paired),
        "audit_aggregate_members": len(aggregates),
        "audit_aggregate_declarations": len({d for c in claims for d in c["chain"]}),
    }
