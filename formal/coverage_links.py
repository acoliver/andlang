"""Declaration pairs from the porting tables, with linked dependency evidence.

A table is a lean/Backfill*.md with a "## Declaration map" section. Pairs come
only from the exact names it lists. Both ends must exist and the Rocq source
must be the one the table pins. A pair is the porter's claim. It gives no
proof or equivalence credit.

Declaration references are "unknown" unless the caller supplies evidence:
Rocq .glob files, or the JSON that coverage_refs.py writes from built Lean
modules. Imports are read from the sources and are listed separately.
"""
from collections import Counter, defaultdict
import hashlib
import re

import coverage_members
import port

_SECTION = re.compile(r"^## Declaration map$(.*?)(?=^## |\Z)", re.M | re.S)
_BLOCK = re.compile(r"\s*^### `([\w.]+)` \((\d+)\)\n\s*^```text\n(.*?)^```$", re.M | re.S)
_PAIR = re.compile(r"([\w.']+(?:#\d+)?)(?: \[section=([\w.']+); byte=(\d+)\])? -> ([\w.']+)( \[emitLoans\])?")
_CONTRACT = re.compile(r"\s+lifted: ([\w.]+) consumer: ([\w.]+)")
_MEMBERS = re.compile(r"\s+(constructors|fields): ((?:[\w']+=[\w']+ ?)+)")
_SOURCE = re.compile(
    r"^\| `formal/([\w/]+\.v)` \| `([0-9a-f]{40})` \| `([0-9a-f]{64})` \|$", re.M)
_BASE = re.compile(r"^Base `([0-9a-f]{40})`", re.M)
STATEMENTS = frozenset(
    "Theorem Lemma Corollary Proposition Fact Remark Example".split())
# Lean kinds that can carry each Rocq kind. A Rocq kind that is absent cannot be
# paired, so an assumption such as Axiom never counts as ported.
_TARGET_KINDS = {
    **dict.fromkeys(STATEMENTS, ("theorem", "lemma")),
    "Definition": ("def", "abbrev"), "Fixpoint": ("def",), "Abbreviation": ("abbrev",),
    "Instance": ("instance",), "Inductive": ("inductive",), "Variant": ("inductive",),
    "Record": ("structure",), "Structure": ("structure",), "Class": ("class",),
}
_GLOB_KINDS = frozenset(
    "abbrev class constr def defax ex ind inst lib meth prf prfax proj rec scheme thm var".split())
_GLOB_DECLARATION_KINDS = frozenset(
    "abbrev class def defax ex ind inst prf rec scheme thm".split())
_GLOB_REFERENCE_KINDS = _GLOB_KINDS - frozenset("lib mod not var".split())
TRANSFER = "manual translation, paired by name in a porting table"
# The list lean/Replay.lean enforces.
APPROVED_AXIOMS = frozenset(("propext", "Classical.choice", "Quot.sound"))


def _domain_limit(name):
    if name.startswith("Core0.Exit."):
        return (
            "narrower domain: Rocq accepts @region True, but Lean's Type u argument "
            "cannot be True; full equivalence is blocked for the direct interface. "
            "Section Route has separate Sort u contracts using PLift")
    if name in ("Generate.words", "Generate.inWords"):
        return (
            "Rocq @words True corresponds to a Sort u alphabet with PLift storage; "
            "only the Lean-only ordinary-list adapters require Type u")
    if name in _LIST_PAYLOAD_LIMITS:
        return (
            "narrower list payload domain: Lean's List requires A : Type u. Prop is "
            "allowed as A, but True itself has type Prop and cannot be A; Rocq accepts "
            "proposition-valued list elements by cumulativity")
    if name in _TREE_PAYLOAD_LIMITS:
        return (
            "narrower family payload domain: Lean's F : Type → Type u allows Prop as "
            "a payload type, but not True itself. The domain also fixes the input "
            "universe to Type, excluding families on Type 1. Trees store only F Int "
            "and F Unit; this does not exclude pairs of Type u payloads")
    return None


_LIST_PAYLOAD_LIMITS = frozenset((
    "Core1.nthShift", "Core1.relatedApp", "Core1.replaceLocalShift", "Core1.replaceLocalSame",
    "Core0.GraphCheck.inCombineLeft", "Core0.GraphCall.somes", "Core0.GraphCall.somesMap",
    "Core0.GraphCall.somesNth", "Core0.GraphForward.somesIndex", "Core0.GraphForward.somesIn",
    "Core0.GraphRegion.listEqb", "Core0.GraphRegion.listEqbSpec",
    "Core0.GraphNested.inSomes", "Pilot.Memory.replaceLocal", "Pilot.Memory.relatedNth",
    "Pilot.Memory.relatedReplaceLocal"))
_TREE_PAYLOAD_LIMITS = frozenset((
    "Core0.GraphCheck.getFieldsApp", "Core1.putGetSameFields", "Core1.putGetSame",
    "Core1.getFieldsApp", "Pilot.Memory.Tree", "Pilot.Memory.treeMap", "Pilot.Memory.shape",
    "Pilot.Memory.getFields", "Pilot.Memory.setFields", "Pilot.Memory.get", "Pilot.Memory.put",
    "Pilot.Memory.TreeRel", "Pilot.Memory.MemRel", "Pilot.Memory.relatedShape",
    "Pilot.Memory.relatedGetFields", "Pilot.Memory.relatedGet", "Pilot.Memory.relatedSetFields",
    "Pilot.Memory.relatedPut"))


def _sha256(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def _blob(data):
    return hashlib.sha1(b"blob %d\0" % len(data) + data).hexdigest()


def _is_table(path):
    return path.startswith("lean/Backfill") and path.endswith(".md")


def _block_pairs(rel, module, body, first_line):
    pairs = []
    for offset, line in enumerate(body.splitlines()):
        found, members = _PAIR.fullmatch(line), _MEMBERS.fullmatch(line)
        if found:
            if not found.group(1).startswith(module + "."):
                raise ValueError(f"{rel}: {found.group(1)} is outside {module}")
            pairs.append({"rocq": found.group(1), "lean": found.group(4),
                          "line": first_line + offset, "members": {},
                          "generated": bool(found.group(5)),
                          "section": found.group(2), "byte": int(found.group(3)) if found.group(3) else None})
        elif pairs and (contract := _CONTRACT.fullmatch(line)):
            if "contract" in pairs[-1]:
                raise ValueError(f"{rel}: repeated lifted contract")
            pairs[-1]["contract"] = contract.groups()
        elif members and pairs:
            if members.group(1) in pairs[-1]["members"]:
                raise ValueError(f"{rel}: repeated {members.group(1)} list at {line.strip()!r}")
            pairs[-1]["members"][members.group(1)] = [
                item.split("=") for item in members.group(2).split()]
        else:
            raise ValueError(f"{rel}: unrecognized map line {line!r}")
    return pairs


def read_table(root, rel):
    """Return one parsed table, or None if the file has no declaration map."""
    text = (root / rel).read_text()
    section = _SECTION.search(text)
    if not section:
        return None
    body, pairs, pos = section.group(1).rstrip(), [], 0
    while pos < len(body):
        block = _BLOCK.match(body, pos)
        if not block:
            raise ValueError(f"{rel}: unrecognized declaration map block")
        module, count, lines = block.groups()
        first = text.count("\n", 0, section.start(1) + block.start(3)) + 1
        found = _block_pairs(rel, module, lines, first)
        if len(found) != int(count):
            raise ValueError(f"{rel}: {module} heading says {count}, lists {len(found)}")
        pairs += found
        pos = block.end()
    lean_only = [name for paragraph in re.split(r"\n\s*\n", text)
                 if "Lean-only declaration" in paragraph
                 for name in re.findall(r"`([\w.']+)`", paragraph)]
    base = _BASE.search(text)
    sources = {path: (blob, sha) for path, blob, sha in _SOURCE.findall(text)}
    if not (base and sources and pairs):
        raise ValueError(f"{rel}: needs a Base line, a source table and pairs")
    return {"path": rel, "base": base.group(1), "sources": sources,
            "pairs": pairs, "lean_only": lean_only}


def _module_dirs(root):
    """Rocq logical roots from the ``-Q directory Name`` lines."""
    found = re.findall(r"^-Q (\S+) (\S+)$", (root / "_CoqProject").read_text(), re.M)
    return {name: directory for directory, name in found}


def _rocq_id(name, dirs):
    """``Core0.File.x`` to the inventory name ``theories/File.x``, else None."""
    top, _, rest = name.partition(".")
    return f"{dirs[top]}/{rest}" if top in dirs else None


def _check_sources(root, table, manifest):
    for path, (blob, sha) in table["sources"].items():
        if path not in manifest:
            raise ValueError(f"{table['path']}: dangling source {path}")
        data = (root / path).read_bytes()
        if (_blob(data), hashlib.sha256(data).hexdigest()) != (blob, sha):
            raise ValueError(f"stale mapping table {table['path']}: {path} changed")


class _Linker:
    """Pair table rows with scanned declarations."""

    def __init__(self, root, rows, lean, unreached, roots):
        self.root, self.roots, self.unreached = root, set(roots), set(unreached)
        self.dirs = _module_dirs(root)
        self.rocq = {r["qualified_name"]: r for r in rows}
        self.alias_counts = Counter(r["qualified_name"].partition("#")[0] for r in rows
                                    if r["kind"] == "Abbreviation")
        self.lean = {r["qualified_name"]: r for r in lean
                     if r["source_path"].startswith("lean/Pilot") and not r["private"]}
        self.records, self.targets, self.skeletons = {}, set(), {}

    def skeleton(self, rel, language):
        if rel not in self.skeletons:
            path = self.root / rel
            text = path.read_bytes().decode() if language == "rocq" else path.read_text()
            self.skeletons[rel] = port.scrub(text, language)[1]
        return self.skeletons[rel]

    def members(self, table, pair, source, target):
        """Listed names must be exactly the members of both declarations."""
        def fail(problem):
            raise ValueError(f"{table['path']}: {problem} at {pair['rocq']}")

        if source["kind"] not in coverage_members.ROCQ_TYPES:
            if pair["members"]:
                fail(f"{source['kind']} takes no member list")
            return
        sentence = self.skeleton(source["source_path"], "rocq")[
            source["start_offset"]:source["end_offset"]]
        lines = self.skeleton(target["source_path"], "lean").split("\n")
        try:
            rocq = coverage_members.rocq_members(
                sentence, source["qualified_name"].rsplit(".", 1)[1])
            lean, implicit = coverage_members.lean_members(
                "\n".join(lines[target["line"] - 1:target["end_line"]]))
        except ValueError as error:
            fail(error)
        for kind in ("constructors", "fields"):
            listed = pair["members"].get(kind, [])
            for column, declared, optional in (
                    (0, rocq[kind], []), (1, lean[kind], implicit.get(kind, []))):
                names = [item[column] for item in listed]
                for problem, found in (
                        ("repeated", [n for n, count in Counter(names).items() if count > 1]),
                        ("dangling", sorted(set(names) - set(declared) - set(optional))),
                        ("unlisted", sorted(set(declared) - set(names)))):
                    if found:
                        fail(f"{problem} {kind} name {found[0]}")

    def pair(self, table, pair):
        where = f"{table['path']}:{pair['line']}"
        source = self.rocq.get(_rocq_id(pair["rocq"], self.dirs))
        target = self.lean.get(pair["lean"])
        if source is None:
            raise ValueError(f"{where}: dangling Rocq name {pair['rocq']}")
        identity = source["qualified_name"].split("#", 1)[0]
        repeated_abbreviation = self.alias_counts[identity] > 1
        if repeated_abbreviation and pair["byte"] is None:
            raise ValueError(f"{where}: missing section abbreviation identity for {pair['rocq']}")
        if pair["byte"] is not None and (
                source["kind"] != "Abbreviation" or pair["byte"] != source["byte_name"]
                or pair["section"] != ".".join(source["section_path"])):
            raise ValueError(f"{where}: section abbreviation identity differs for {pair['rocq']}")
        if repeated_abbreviation:
            module = pair["rocq"].rsplit(".", 1)[0]
            expected = ".".join((module, pair["section"], pair["rocq"].split(".")[-1].split("#")[0]))
            if pair["lean"] != expected:
                raise ValueError(f"{where}: section abbreviation target differs for {pair['rocq']}")
        if target is None:
            raise ValueError(f"{where}: dangling Lean name {pair['lean']}")
        name = source["qualified_name"]
        if name in self.records:
            raise ValueError(f"{where}: {pair['rocq']} is paired twice")
        if "unfinished" in source:
            raise ValueError(
                f"{where}: {pair['rocq']} has no completed proof: {source['unfinished']}")
        if source["source_path"] not in table["sources"]:
            raise ValueError(f"{where}: no source pin for {source['source_path']}")
        if target["source_path"] == "lean/Pilot/Loans.lean":
            # emitLoans preserves identifiers, unlike the manual ports.
            expected = "Core0.Syntax." + pair["lean"].rsplit(".", 1)[-1]
            if not pair["generated"] or pair["rocq"] != expected:
                raise ValueError(f"{where}: expected {expected} with emitLoans label")
        elif pair["generated"]:
            raise ValueError(f"{where}: unexpected emitLoans label")
        statement = source["kind"] in STATEMENTS
        if target["kind"] not in _TARGET_KINDS.get(source["kind"], ()):
            raise ValueError(f"{where}: {source['kind']} paired with {target['kind']}")
        if target["kind"] in ("theorem", "lemma") and (
                target["source_path"] in self.unreached or pair["lean"] not in self.roots):
            raise ValueError(
                f"{where}: paired theorem {pair['lean']} is not a required imported replay root")
        if pair["lean"] in self.targets:
            raise ValueError(f"{where}: {pair['lean']} is paired twice")
        self.targets.add(pair["lean"])
        self.members(table, pair, source, target)
        self.records[name] = self.record(table, pair, source, target, statement)

        if (source["source_path"] == "theories/Exit.v" and
                source["section_path"] == ["Route"] and statement):
            self.exit_contract(pair, where, self.records[name])
        elif "contract" in pair:
            raise ValueError(f"{where}: lifted contract outside Exit.Route")

    def exit_contract(self, pair, where, record):
        """Keep one Rocq row and the existing primary audit target."""
        head, *tail = record["rocq"].split(".")[-1].split("_")
        suffix = head + "".join(word.capitalize() for word in tail)
        direct = "Core0.Exit." + suffix
        lifted = "Core0.Exit.Lifted." + suffix
        consumer = "Core0.Exit.Contracts." + suffix
        if pair["lean"] != direct or pair.get("contract") != (lifted, consumer):
            raise ValueError(f"{where}: expected {direct} with {lifted} and {consumer}")
        for role, name, module, uses in (
                ("lifted", lifted, "BackfillExitSort", direct),
                ("consumer", consumer, "BackfillExitContracts", lifted)):
            row = self.lean.get(name)
            path = f"lean/Pilot/{module}.lean"
            if not row or row["source_path"] != path or row["kind"] != "theorem":
                raise ValueError(f"{where}: missing {role} theorem {name} in {path}")
            if path in self.unreached or name not in self.roots:
                raise ValueError(f"{where}: {name} is not a required imported replay root")
            if name in self.targets:
                raise ValueError(f"{where}: repeated target {name}")
            self.targets.add(name)
            if not any(p.startswith("variable {A : Sort u}") for p in row["premises"]):
                raise ValueError(f"{where}: {name} requires A : Sort u")
            fields = ("source_path", "line", "kind", "declaration_sha256")
            record[role] = {
                "rocq": record["rocq"], "role": role, "requires_body_reference": uses,
                "target": {**{k: row[k] for k in fields}, "name": name,
                           "file_sha256": _sha256(self.root / path), "replay_root": True},
                "premises": row["premises"], "premises_sha256": row["premises_sha256"],
            }

    def record(self, table, pair, source, target, statement):
        imported = target["source_path"] not in self.unreached
        root = pair["lean"] in self.roots
        status = ("paired-unimported" if not imported else
                  "paired-replay-listed" if root else "paired-imported")
        limits = ["equivalence is not machine-checked",
                  "no independent review of the pair is recorded",
                  "Rocq assumptions of this declaration are not checked here",
                  f"divergences described in {table['path']} are not attached to rows"]
        name = pair["lean"]
        if name == "Core0.present":
            limits.append("Lean payloads may be Prop, but not True itself, unlike Rocq's Type domain")
        domain_limit = _domain_limit(name)
        if domain_limit:
            limits.append(domain_limit)
        if name.startswith("D028.DebitControls."):
            limits.append("the debit examples use mathematical naturals and explicit models")
        if name.startswith("D028.Lease.Driver"):
            limits.append("the driver theorem requires its release premise")
        if name.startswith("D028.Bounded."):
            limits.append("determination is quantified only over the supplied lists and observation")
        if pair["generated"]:
            limits.append("the map does not run Port.lean or check the rewrite")
        if not imported:
            limits.append("Lean module is not imported by Pilot.lean")
        if statement and not root:
            limits.append("Lean theorem is not a required replay root")
        evidence = [f"listed at {table['path']}:{pair['line']}",
                    "Rocq source blob and SHA-256 match the table"]
        if root:
            evidence.append("name is in the Replay.lean root list, which this map does not run")
        fields = ("source_path", "line", "kind", "declaration_sha256")
        return {
            "rocq": source["qualified_name"],
            "source": {**{k: source[k] for k in fields},
                       "section_path": source["section_path"],
                       "byte_start": source["byte_start"],
                       "byte_end": source["byte_end"], "byte_name": source["byte_name"],
                       "proof_start_byte": source.get("proof_start_byte"),
                       "proof_end_byte": source.get("proof_end_byte"),
                       "proof_start_offset": source.get("proof_start_offset"),
                       "proof_end_offset": source.get("proof_end_offset"),
                       "glob_byte": pair["byte"],
                       "git_blob": table["sources"][source["source_path"]][0],
                       "file_sha256": table["sources"][source["source_path"]][1],
                       "table_base": table["base"]},
            "target": {**{k: target[k] for k in fields}, "name": pair["lean"],
                       "file_sha256": _sha256(self.root / target["source_path"]),
                       "replay_root": root},
            "members": pair["members"],
            "premises": {"rocq": source["premises"], "lean": target["premises"]},
            "premises_sha256": {"rocq": source["premises_sha256"],
                                "lean": target["premises_sha256"]},
            "category": "translated-statement" if statement else "definition-port",
            "transfer_method": ("generated by Port.lean emitLoans" if pair["generated"]
                                else TRANSFER),
            "status": status, "evidence": evidence, "limitations": limits,
        }

    def complete(self, table):
        """Every declaration of a pinned source needs a pair."""
        missing = sorted(n for n, r in self.rocq.items()
                         if r["source_path"] in table["sources"] and n not in self.records)
        if missing:
            raise ValueError(f"{table['path']}: unpaired Rocq declaration {', '.join(missing)}")


def lean_links(records):
    """Visit primary targets and the additional roots without recounting Rocq rows."""
    for record in records:
        yield record
        if "lifted" in record:
            yield record["lifted"]
            yield record["consumer"]


def _reverse(linker, tables, scan_gaps):
    """Classify every public declaration in paired and Lean-only modules."""
    reverse = {}
    for record in lean_links(linker.records.values()):
        target = record["target"]
        entry = reverse.setdefault(target["name"], {
            "source_path": target["source_path"], "rocq": [], "lean_only_in": None})
        entry["rocq"].append(record["rocq"])
        if "role" in record:
            entry["role"] = record["role"]
    for table in tables:
        for name in table["lean_only"]:
            if name not in linker.lean:
                raise ValueError(f"{table['path']}: dangling Lean-only name {name}")
            if reverse.get(name, {}).get("rocq"):
                raise ValueError(f"{table['path']}: {name} is both paired and Lean-only")
            reverse[name] = {"source_path": linker.lean[name]["source_path"],
                             "rocq": [], "lean_only_in": table["path"]}
    files = {entry["source_path"] for entry in reverse.values()}
    hidden = [f"{g['source_path']}:{g['line']}" for g in scan_gaps
              if g.get("public_declaration") and g["source_path"] in files]
    if hidden:
        raise ValueError(
            f"unindexed public Lean declaration in a paired module: {', '.join(hidden)}")
    orphans = sorted(n for n, r in linker.lean.items()
                     if r["source_path"] in files and n not in reverse)
    if orphans:
        raise ValueError(f"unclassified Lean declaration: {', '.join(orphans)}")
    for name, entry in reverse.items():
        entry["replay_root"] = name in linker.roots
    return reverse


def correspond(root, files, manifest, rows, lean, unreached, roots, scan_gaps):
    """Return (records, reverse, gaps) for the pairs of every listed table."""
    tables, gaps = [], []
    for path in filter(_is_table, files):
        table = read_table(root, path)
        if table:
            tables.append(table)
        else:
            gaps.append({"source_path": path, "line": 0, "command": "table",
                         "reason": "no declaration map, so its rows are not paired"})
    linker = _Linker(root, rows, lean, unreached, roots)
    for table in tables:
        _check_sources(root, table, manifest)
        for pair in table["pairs"]:
            linker.pair(table, pair)
    for table in tables:
        linker.complete(table)
    return ([linker.records[n] for n in sorted(linker.records)],
            _reverse(linker, tables, scan_gaps), gaps)


def add_imports(records, imports):
    """Attach import lists, with declaration references still unknown."""
    for record in lean_links(records):
        deps = record["dependencies"] = {}
        if "source" in record:
            deps["rocq"] = {"imports": imports(record["source"]["source_path"], "rocq"),
                            "references": None, "reference_evidence": "unknown"}
        deps["lean"] = {"imports": imports(record["target"]["source_path"], "lean"),
                        "statement_references": None, "body_references": None,
                        "axioms": None, "reference_evidence": "unknown"}
        if "lifted" in record:
            deps["rocq"]["consumers"] = None
        if "lifted" in record or "role" in record:
            deps["lean"]["body_consumers"] = None


def _glob_references(path, data, dirs):
    """Return declaration and reference records if the .glob matches ``data``."""
    lines = path.read_text().splitlines()
    if not lines or lines[0] != f"DIGEST {hashlib.md5(data).hexdigest()}":
        raise ValueError(f"stale Rocq glob: {path}")
    found, current_module = [], None
    for line in lines:
        if line.startswith("F"):
            current_module = line[1:]
            continue
        declaration = re.fullmatch(r"(\w+) (\d+):(\d+) (\S+) (\S+)", line)
        if declaration and current_module:
            kind, offset, _, section, name = declaration.groups()
            full = ".".join(p for p in (current_module, section, name) if p != "<>")
            if _rocq_id(full, dirs):
                found.append((int(offset), _rocq_id(full, dirs), full, kind, False))
        fields = line.split()
        if not line.startswith("R") or len(fields) != 5 or fields[4] not in _GLOB_KINDS:
            continue
        offset, module, section, name, _ = fields
        # Members of a mutual block refer to each other as "name:N".
        kind = fields[4]
        name = name.split(":")[0]
        full = ".".join(p for p in (module, section, name.split(":")[0]) if p != "<>")
        found.append((int(offset[1:].split(":")[0]), _rocq_id(full, dirs), full, kind, True))
    return found


def add_rocq_references(root, globs, records, rows):
    """Fill references from ``globs``, a tree laid out like formal/.

    These are the names each declaration and its script write, as Rocq
    resolved them. Constants that automation chose are not in a .glob.
    """
    by_name = {r["qualified_name"]: r for r in rows}
    # A .glob records module and name but omits the lexical section. Its
    # offsets refer to the original UTF-8 bytes, including comments.
    aliases = defaultdict(list)
    declarations = defaultdict(Counter)
    for row in rows:
        if row["kind"] == "Abbreviation":
            name = row["qualified_name"].partition("#")[0]
            declarations[row["source_path"]][name, row["byte_name"]] += 1
            if row["section_path"]:
                aliases[name].append(row)
    dirs, found, texts = _module_dirs(root), {}, {}
    for rel in sorted({r["source"]["source_path"] for r in records}):
        path = globs / (rel[:-2] + ".glob")
        if path.is_file():
            texts[rel] = (root / rel).read_bytes().decode()
            found[rel] = _glob_references(path, (root / rel).read_bytes(), dirs)
    if records and not found:
        raise ValueError(f"no .glob for any paired source under {globs}")
    for rel, references in found.items():
        actual = Counter((name, at) for at, name, _, kind, ref in references
                         if not ref and kind == "abbrev")
        expected = declarations[rel]
        if actual != expected:
            raise ValueError(f"Rocq abbreviation records differ for {rel}: "
                             f"missing {expected - actual}, extra {actual - expected}")
        source = port.scrub(texts[rel], "rocq")[1]
        if re.search(r"\bRequire\s+(?:Import\s+|Export\s+)?", source) and not any(
                is_reference and kind in _GLOB_REFERENCE_KINDS
                for _, _, _, kind, is_reference in references):
            raise ValueError(
                f"incomplete Rocq glob: {rel} has no meaningful reference records")
    consumers = defaultdict(set)
    for record in records:
        rel = record["source"]["source_path"]
        if rel not in found:
            continue
        row = by_name[record["rocq"]]
        first, last = row["byte_start"], row.get("proof_end_byte", row["byte_end"])
        # Abbreviations were checked together, before assigning #N identities.
        if row["kind"] != "Abbreviation" and not any(
                first <= at < row["byte_end"] and name == record["rocq"]
                and kind in _GLOB_DECLARATION_KINDS and not ref
                for at, name, _, kind, ref in found[rel]):
            raise ValueError(
                f"incomplete Rocq glob: {rel} lacks declaration record {record['rocq']}")
        references = set()
        for at, name, _, kind, is_reference in found[rel]:
            if not is_reference or kind == "var" or name is None or not first <= at < last:
                continue
            if kind == "abbrev" and name in aliases:
                visible = [a for a in aliases[name] if a["source_path"] == rel
                           and a["byte_end"] <= at < a["scope_end_byte"]
                           and row["section_path"][:len(a["section_path"])] == a["section_path"]]
                if len(visible) != 1:
                    raise ValueError(f"ambiguous or out-of-scope abbreviation {name} at byte {at}")
                name = visible[0]["qualified_name"]
            if name != record["rocq"]:
                references.add(name)
        record["dependencies"]["rocq"].update(
            references=sorted(references),
            reference_evidence="rocq .glob: names written in source; automation not covered")
        for name in references:
            consumers[name].add(record["rocq"])
    for record in records:
        side = record["dependencies"]["rocq"]
        if "lifted" in record and side["references"] is not None:
            side["consumers"] = sorted(consumers[record["rocq"]])


def _local_references(names, constants, indexed, scanned):
    """Follow constructors and auxiliaries until a declaration is reached."""
    found, seen, todo = set(), set(), list(names)
    while todo:
        name = todo.pop()
        constant = constants.get(name)
        if name in seen:
            continue
        seen.add(name)
        if name in indexed:
            found.add(name)
        elif constant and constant["parent"]:
            todo.append(constant["parent"])
        elif constant and constant["module"] not in scanned and not constant["internal"]:
            found.add(name)
        elif constant:
            todo += constant["type"] + constant["value"]
    return found


def _module_path(module):
    return "lean/" + module.replace(".", "/") + ".lean"


def add_lean_references(root, evidence, records, lean):
    """Fill references and axioms from kernel terms of built modules."""
    required = {"lean/lakefile.lean", "lean/lean-toolchain"}
    records = list(lean_links(records))
    todo = [r["target"]["source_path"] for r in records]
    while todo:
        rel = todo.pop()
        if rel in required:
            continue
        if not (root / rel).is_file():
            raise ValueError(f"missing Lean dependency source: {rel}")
        required.add(rel)
        text = port.scrub((root / rel).read_text(), "lean")[1]
        for module in re.findall(r"^import\s+([\w.]+)", text, re.M):
            if module.split(".")[0] == "Pilot":
                todo.append(_module_path(module))
    for rel in sorted(required - evidence["sources"].keys()):
        raise ValueError(f"Lean references lack source hash: {rel}")
    generated = {"lean/Pilot/Generated.lean", "lean/Pilot/Observed.lean"}
    missing_generated = sorted(p for p in generated & evidence["sources"].keys()
                               if not (root / p).is_file())
    if missing_generated:
        raise ValueError("missing Lean dependency source: " + ", ".join(missing_generated))
    for rel, digest in evidence["sources"].items():
        if not (root / rel).is_file() or _sha256(root / rel) != digest:
            raise ValueError(f"stale Lean references: {rel} changed")
    constants = {c["name"]: c for c in evidence["constants"]}
    if len(constants) != len(evidence["constants"]):
        raise ValueError("duplicate Lean reference constant")
    indexed = {r["qualified_name"] for r in lean
               if r["source_path"].startswith("lean/Pilot") and not r["private"]}
    paths = {r["source_path"] for r in lean}
    scanned = {c["module"] for c in constants.values() if _module_path(c["module"]) in paths}
    consumers = {r["target"]["name"]: set() for r in records
                 if "body_consumers" in r["dependencies"]["lean"]}
    for name in indexed.intersection(constants):
        caller = constants[name]
        for used in consumers.keys() & set(caller["value"]):
            if _module_path(caller["module"]) not in evidence["sources"]:
                raise ValueError(f"missing Lean consumer source for {name}")
            if used != name:
                consumers[used].add(name)
    for record in records:
        target = record["target"]
        if target["source_path"] not in evidence["sources"]:
            continue
        constant = constants.get(target["name"])
        if constant is None:
            raise ValueError(f"Lean references lack target {target['name']}")

        deps = record["dependencies"]["lean"]
        if "body_consumers" in deps:
            if _module_path(constant["module"]) != target["source_path"]:
                raise ValueError(f"wrong Lean module for {target['name']}")
            deps["body_consumers"] = sorted(consumers[target["name"]])
        required_use = record.get("requires_body_reference")
        if required_use and required_use not in constant["value"]:
            raise ValueError(f"{target['name']} must use {required_use} in its proof body")
        refused = sorted(set(constant["axioms"]) - APPROVED_AXIOMS)
        if refused:
            raise ValueError(f"unapproved axiom under {target['name']}: {', '.join(refused)}")

        def local(kind):
            found = _local_references(constant[kind], constants, indexed, scanned)
            return sorted(found - {target["name"]})

        deps.update(
            statement_references=local("type"), body_references=local("value"),
            axioms=sorted(constant["axioms"]),
            reference_evidence="lean kernel terms of built modules; project names only")


def add_known_limits(records):
    for record in records:
        for language, side in record["dependencies"].items():
            if side["reference_evidence"] == "unknown":
                record["limitations"].append(f"{language} declaration references are unknown")


def module_totals(manifest, rows, lean, audits, gaps, records, reverse):
    """Totals by source file and status, for both languages."""
    modules = {}

    def entry(path):
        return modules.setdefault(path, {
            "declarations": 0, "status": Counter(), "audit_members": Counter(), "gaps": 0})

    for path in manifest:
        entry(path)
    statuses = {r["rocq"]: r["status"] for r in records}
    for row in rows:
        total = entry(row["source_path"])
        total["declarations"] += 1
        total["status"][statuses.get(row["qualified_name"], "unpaired")] += 1
    for row in lean:
        total, found = entry(row["source_path"]), reverse.get(row["qualified_name"])
        total["declarations"] += 1
        if row["private"]:
            status = "private"
        elif found is None or found["source_path"] != row["source_path"]:
            status = "unclassified"
        else:
            status = "paired-target" if found["rocq"] else "lean-only"
        total["status"][status] += 1
    for record in audits:
        entry(record["source_path"])["audit_members"][record["status"]] += 1
    for gap in gaps:
        entry(gap["source_path"])["gaps"] += 1
    return modules
