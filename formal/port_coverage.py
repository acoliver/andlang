"""Declaration map and omission checks for issue 268.

Text only. Nothing here runs Rocq or Lean or gives proof credit. A
``mapped-audit`` record says that port.py names a Lean target for one
audit member, or for every claim of its imported tuple, and that Replay.lean
requires each target. Equivalence is unreviewed.

The default mode prints the full map, built on demand. ``--check`` compares
the tree with coverage-baseline.json, which holds per-path hashes, replay
roots, audit members, resolved audit claims with their targets, retirements
and declaration pairs. coverage_audits.py expands imported audit tuples. Run
``--write-baseline`` only after reviewing what ``--check`` reports.

coverage_links.py pairs declarations from the porting tables. ``--rocq-globs``
and ``--lean-refs`` add declaration references to the printed map. They never
enter the baseline, which does not depend on build products.

The file list is tracked plus untracked files that the repository's
.gitignore files do not ignore. User and clone exclude settings are not read.
"""
import argparse
import copy
import hashlib
import json
from pathlib import Path
import posixpath
import re
import subprocess
import textwrap

import coverage_audits
import coverage_links
import coverage_rocq
import port

BASELINE_NAME = "coverage-baseline.json"
EXTERNAL_INPUTS = {
    "compiler/src/lexer.and": "b9c42f44e076048b4f5b19e942b931cd581b02b343d3ac2b3abbf0f8e7df1ef3",
}
PINS = {
    "main": "7454445e3151b590c0cdc0de87cd08564b36e027",
    "pilot": "6f3bc120d03b4c33edf78c297dc752d9d32fafc3",
    "conversion": "61a9b10470dc3842175d9856a4e27f0c0ae70f35",
}
_RETIREMENT = {
    "last_sha": "41bae15b49177e004bc636fcb29eb55f519c17a0",
    "removed_in": "d50cd4113dc6cb44aa9b634569e425ba10900c75",
    "replacement": "stage0/tests/ownership_graph.rs: unreached_let refuses dead code at export; OgRefEarlyBad retains the numbering control",
    "reviewer": "ChatGPT (conversion maintainer), technical scope only: https://github.com/acoliver/andlang/issues/268#issuecomment-7978476499",
}
# lean/Port.lean writes these modules. They are not scanned, so only their
# imports are recorded here and their declarations are a gap.
GENERATED_IMPORTS = {
    "lean/Pilot/Generated.lean": ("Pilot.Machine",),
    "lean/Pilot/Observed.lean": ("Pilot.Generated",),
}
# Kept out of _CoqProject on purpose. lean/transfer/application_debit_delta.py
# pins and checks these, and the baseline holds their hashes. Their declarations
# are not in the map.
STANDALONE = frozenset((
    "cases/adequacy/ApplicationDebit.v",
    "cases/adequacy/ApplicationDebitAssumptions.v",
))
RETIRED = [
    {"path": path, **_RETIREMENT}
    for path in ("theories/OgRefUnreachedBad.v", "oracle/og_ref_unreached_bad.and")
]

ROCQ_KINDS = frozenset((
    "Theorem Lemma Corollary Proposition Fact Remark Example Definition Fixpoint "
    "CoFixpoint Inductive CoInductive Record Structure Variant Class Instance "
    "Abbreviation Axiom Parameter Conjecture").split())
# Rocq gives these no ":=" body, so a proof script always follows.
ROCQ_SCRIPTED = frozenset("Theorem Lemma Corollary Proposition Fact Remark".split())
ROCQ_MUTUAL = frozenset(
    "Theorem Lemma Fixpoint CoFixpoint Inductive CoInductive Record".split())
ROCQ_PREMISES = frozenset("Hypothesis Hypotheses Variable Variables Context Let".split())
ROCQ_NO_PROOF = frozenset((
    "Inductive CoInductive Record Structure Variant Class Abbreviation "
    "Axiom Parameter Conjecture").split())
ROCQ_QUIET = frozenset(
    "From Require Import Export Open Print Check Eval Compute Search About Set Unset".split())
_ROCQ_PREFIX = re.compile(
    r"(?:(?:#\[[^\]]*\]|Local|Global|Program|Polymorphic|Monomorphic|Private|Time)\s+)*")

LEAN_KINDS = frozenset(
    "theorem lemma def abbrev inductive structure class instance axiom opaque".split())
LEAN_UNINDEXED = frozenset((
    "example attribute macro macro_rules syntax elab notation infix infixl infixr "
    "prefix postfix declare_syntax_cat initialize builtin_initialize package "
    "lean_lib lean_exe").split())
LEAN_SCOPES = frozenset("namespace section mutual end variable universe".split())
LEAN_QUIET = frozenset("import open set_option".split())
LEAN_CONTINUATIONS = frozenset("termination_by decreasing_by deriving where by".split())
_LEAN_LITERAL = r""""(?:\\.|[^"\\])*"|(?<![\w'])'(?:\\[^'\n]+|[^\\'\n])'"""
_LEAN_MODIFIERS = r"(?:private|protected|noncomputable|unsafe|partial|scoped|local|nonrec)"
_LEAN_ATTRIBUTE = r"@\[(?:[^\[\]]|\[(?:[^\[\]]|\[[^\[\]]*\])*\])*\]"
_LEAN_PREFIX = re.compile(
    rf"(?:(?:{_LEAN_ATTRIBUTE}|{_LEAN_MODIFIERS}\b"
    rf"|(?:open|set_option|universe)\b[^\n]*?\bin\b)\s*)*")
_LEAN_INDENTED = re.compile(
    rf"^[ \t]+({_LEAN_PREFIX.pattern})({'|'.join(sorted(LEAN_KINDS))})(?![\w'])", re.M)


def sha256(data):
    return hashlib.sha256(data.encode() if isinstance(data, str) else data).hexdigest()


def _normal_rocq(code):
    """Collapse layout outside strings."""
    return re.sub(r'("(?:""|[^"])*")|\s+', lambda m: m.group(1) or " ", code).strip()


def _normal_lean(code):
    """Drop blank lines and trailing space outside literals. Indentation is syntax."""
    return re.sub(rf"({_LEAN_LITERAL})|[^\S\n]+(?=\n|$)|\n(?=[^\S\n]*(?:\n|$))",
                  lambda m: m.group(1) or "", code)


def _premises(frames):
    premises = [p for frame in frames for p in frame["premises"]]
    return {"premises": premises,
            "premises_sha256": sha256("\n".join(premises)) if premises else ""}


def _sentences(skeleton):
    """Yield (start, end) offsets. A period followed by space ends a sentence."""
    start = 0
    for dot in re.finditer(r"\.(?=\s|$)", skeleton):
        lead = re.compile(r"[\s\-+*{}]*").match(skeleton, start).end()
        yield lead, dot.end()
        start = dot.end()
    if skeleton[start:].strip(" \t\r\n-+*{}"):
        raise ValueError(f"unterminated sentence: {skeleton[start:].strip()[:60]!r}")


def _mutual_names(sentence):
    """Names introduced by a top-level ``with``, which ``match`` also uses."""
    names, depth = [], 0
    for token in re.finditer(r"[(\[{)\]}]|(?<![\w'.])(?:match|end|with)(?![\w'])", sentence):
        word = token.group()
        depth += {"(": 1, "[": 1, "{": 1, "match": 1,
                  ")": -1, "]": -1, "}": -1, "end": -1}.get(word, 0)
        if word == "with" and not depth:
            name = re.compile(r"\s+([A-Za-z_][\w']*)").match(sentence, token.end())
            if name:
                names.append(name)
    return names


def _has_body(sentence):
    """Whether a ":=" gives a body, not one of a let, record or named argument."""
    depth, lets = 0, 0
    for token in re.finditer(r"[(\[{)\]}]|:=|(?<![\w'.])let(?![\w'])", sentence):
        word = token.group()
        if word in ("(", "[", "{"):
            depth += 1
        elif word in (")", "]", "}"):
            depth -= 1
        elif not depth:
            if word == "let":
                lets += 1
            elif lets:
                lets -= 1
            else:
                return True
    return False


class _Rocq:
    """Walk the sentences of one Rocq file."""

    def __init__(self, text, rel):
        self.rel = rel
        self.text = text
        self.code, self.skeleton = port.scrub(text, "rocq")
        self.frames = [{"name": None, "module": False, "premises": []}]
        self.rows, self.gaps, self.open_rows = [], [], []
        self.script = None

    def line(self, offset):
        return self.skeleton.count("\n", 0, offset) + 1

    def gap(self, start, command, reason):
        self.gaps.append({"source_path": self.rel, "line": self.line(start),
                          "command": command, "reason": reason})

    def scan(self):
        spans = list(_sentences(self.skeleton))
        for index, (start, end) in enumerate(spans):
            if self.script is not None:
                self.proof(start, end)
                continue
            following = self.skeleton[slice(*spans[index + 1])] if index + 1 < len(spans) else ""
            self.command(start, end, following)
        if self.script is not None:
            raise ValueError(f"unterminated proof in {self.rel}")
        if len(self.frames) > 1:
            raise ValueError(f"unclosed module or section in {self.rel}: {self.frames[-1]['name']}")
        return self.rows, self.gaps

    def proof(self, start, end):
        """Keep a transparent script as part of its declaration."""
        sentence = self.skeleton[start:end]
        self.script.append(_normal_rocq(self.code[start:end]))
        for row in self.open_rows:
            row.setdefault("proof_start_offset", start)
            row.setdefault("proof_start_byte", len(self.text[:start].encode()))
            row["proof_end_offset"] = end
            row["proof_end_byte"] = len(self.text[:end].encode())
            row["proof_end_line"] = self.line(end - 1)
        closed = re.match(r"(Qed|Defined|Admitted|Abort|Save)\b|Proof\s+(?!using\b|with\b)[^.\s]",
                          sentence[len(_ROCQ_PREFIX.match(sentence).group()):])
        if not closed:
            return
        word = closed.group(1)
        for row in self.open_rows:
            if word != "Qed":
                row["declaration_sha256"] = sha256(
                    row["declaration_sha256"] + "\n".join(self.script))
                row["end_line"] = self.line(end - 1)
        if word in ("Admitted", "Abort"):
            for row in self.open_rows:
                row["unfinished"] = word
            self.gap(start, word, "proof not completed")
        self.script = None

    def command(self, start, end, following):
        sentence = self.skeleton[start:end]
        prefix = _ROCQ_PREFIX.match(sentence).group()
        word = re.match(r"[A-Za-z_]*", sentence[len(prefix):]).group()
        rest = sentence[len(prefix) + len(word):]
        if word in ("Module", "Section", "End"):
            self.scope(start, word, rest)
        elif word in ROCQ_PREMISES:
            self.frames[-1]["premises"].append(_normal_rocq(self.code[start:end]))
            if len(self.frames) == 1:
                self.gap(start, word, "premise outside a section")
        elif word in ROCQ_KINDS:
            self.declare(start, end, word, rest, "Local" in prefix)
            if word not in ROCQ_NO_PROOF and (
                    word in ROCQ_SCRIPTED or not _has_body(sentence)
                    or re.match(r"Proof\b|Next\b", following)):
                self.script = []
        elif word not in ROCQ_QUIET:
            self.gap(start, word or sentence.split()[0], "not indexed")

    def scope(self, start, word, rest):
        name = re.match(r"\s+(?:(?:Import|Export|Type)\s+)?([\w']+)", rest)
        if not name:
            raise ValueError(f"unrecognized {word} in {self.rel}:{self.line(start)}")
        name = name.group(1)
        if word == "End":
            if self.frames[-1]["name"] != name:
                raise ValueError(f"unmatched End in {self.rel}: {name}")
            frame = self.frames.pop()
            for alias in frame.get("aliases", []):
                alias["scope_end_byte"] = len(self.text[:start].encode())
        elif ":=" in rest:
            self.gap(start, word, "module alias or functor body not expanded")
        else:
            self.frames.append({"name": name, "module": word == "Module", "premises": []})
            if re.match(r"\s+Type\b|\s+[\w']+\s*[(:<]", rest):
                self.gap(start, word, "module signature not expanded")

    def declare(self, start, end, kind, rest, local):
        # An anonymous declaration's proof must not extend the previous one.
        self.open_rows = []
        name = re.match(r"\s+([A-Za-z_][\w']*)", rest)
        if not name:
            self.gap(start, kind, "anonymous declaration")
            return
        names = [name]
        if kind in ROCQ_MUTUAL:
            names += _mutual_names(rest)
        modules = [f["name"] for f in self.frames if f["module"]]
        digest = sha256(_normal_rocq(self.code[start:end]))
        for declared in names:
            qualified = ".".join([self.rel[:-2], *modules, declared.group(1)])
            taken = {r["qualified_name"] for r in self.rows}
            # A section discards its abbreviations, so the next may reuse one.
            frame = self.frames[-1]
            if kind == "Abbreviation" and frame["name"] and not frame["module"]:
                base, ordinal = qualified, 1
                while qualified in taken:
                    ordinal += 1
                    qualified = f"{base}#{ordinal}"
            if qualified in taken:
                raise ValueError(f"duplicate Rocq declaration {qualified}")
            section_path = [f["name"] for f in self.frames
                            if f["name"] and not f["module"]]
            byte_start = len(self.text[:start].encode())
            byte_end = len(self.text[:end].encode())
            name_start = end - len(rest) + declared.start(1)
            byte_name = len(self.text[:name_start].encode())
            self.open_rows.append({
                "source_path": self.rel, "qualified_name": qualified,
                "section_path": section_path, "byte_start": byte_start,
                "byte_end": byte_end, "byte_name": byte_name,
                "kind": kind, "local": local,
                "line": self.line(start), "end_line": self.line(end - 1),
                "start_offset": start, "end_offset": end,
                "declaration_sha256": digest, **_premises(self.frames),
            })
            if kind == "Abbreviation" and section_path:
                frame.setdefault("aliases", []).append(self.open_rows[-1])
        self.rows += self.open_rows


def rocq_declarations(text, rel):
    """Return (rows, gaps) for one Rocq source.

    A digest covers the whole statement sentence, including its body when
    it has one and its script when the proof ends in ``Defined``. Section
    names are not part of qualified names.
    """
    return _Rocq(text, rel).scan()


def _lean_commands(code, skeleton):
    """Return (starts, strays): column-zero command offsets and unknown words."""
    starts, strays, offset, pending = [], [], 0, False
    known = LEAN_KINDS | LEAN_UNINDEXED | LEAN_SCOPES | LEAN_QUIET
    for line in skeleton.splitlines(keepends=True):
        prefix = _LEAN_PREFIX.match(line).group()
        word = re.match(r"[A-Za-z_]*", line[len(prefix):]).group()
        if line[:1].strip() and (prefix or word in known or line.startswith("#")):
            if not pending:
                starts.append(offset)
            pending = bool(prefix) and not line[len(prefix):].strip()
        elif pending:
            body = line.lstrip()
            pending = not body[_LEAN_PREFIX.match(body).end():].strip()
        elif re.match(r"[A-Za-z_]", line) and word not in LEAN_CONTINUATIONS:
            strays.append((offset, word))
        offset += len(line)
    return starts, strays


class _Lean:
    """Walk the column-zero commands of one Lean file."""

    def __init__(self, text, rel):
        self.rel = rel
        self.code, self.skeleton = port.scrub(text, "lean")
        self.frames = [{"name": None, "kind": "file", "premises": []}]
        self.rows, self.gaps = [], []
        self.mutual_rows, self.mutual_start = [], 0
        self.heads = set()

    def line(self, offset):
        return self.skeleton.count("\n", 0, offset) + 1

    def gap(self, start, command, reason, **flags):
        self.gaps.append({"source_path": self.rel, "line": self.line(start),
                          "command": command, "reason": reason, **flags})

    def scan(self):
        starts, strays = _lean_commands(self.code, self.skeleton)
        for offset, word in strays:
            self.gap(offset, word, "unrecognized column-zero line")
        for start, end in zip(starts, starts[1:] + [len(self.skeleton)]):
            # The skeleton blanks strings, so only the code shows where a command ends.
            self.command(start, start + len(self.code[start:end].rstrip()))
        for found in _LEAN_INDENTED.finditer(self.skeleton):
            if found.start(2) not in self.heads:
                private = "private" in found.group(1).split()
                self.gap(found.start(2), found.group(2), "indented declaration not indexed",
                         **({} if private else {"public_declaration": True}))
        if len(self.frames) > 1:
            raise ValueError(f"unclosed namespace or section in {self.rel}")
        return self.rows, self.gaps

    def command(self, start, end):
        chunk = self.skeleton[start:end]
        prefix = _LEAN_PREFIX.match(chunk).group()
        word = re.match(r"#?[A-Za-z_]*", chunk[len(prefix):]).group()
        rest = chunk[len(prefix) + len(word):]
        if word in ("namespace", "section", "mutual", "end"):
            self.scope(start, end, word, re.match(r"[ \t]*([\w.']*)", rest).group(1))
        elif word in ("variable", "universe"):
            self.frames[-1]["premises"].append(_normal_lean(self.code[start:end]))
        elif word in LEAN_KINDS:
            self.heads.add(start + len(prefix))
            self.declare(start, end, word, rest, "private" in prefix.split())
        elif word not in LEAN_QUIET:
            self.gap(start, word or "@[", "not indexed")

    def scope(self, start, end, word, name):
        if word == "namespace":
            self.frames += [{"name": part, "kind": word, "premises": []}
                            for part in name.split(".")]
        elif word in ("section", "mutual"):
            self.frames.append({"name": name or None, "kind": word, "premises": []})
            if word == "mutual":
                self.mutual_rows, self.mutual_start = [], start
        else:
            parts = name.split(".") if name else [None]
            closing = self.frames[-len(parts):]
            if len(self.frames) <= len(parts) or (
                    name and [f["name"] for f in closing] != parts):
                raise ValueError(f"unmatched end in {self.rel}:{self.line(start)}")
            del self.frames[-len(parts):]
            if closing[0]["kind"] == "mutual":
                block = sha256(_normal_lean(self.code[self.mutual_start:end]))
                for row in self.mutual_rows:
                    row["declaration_sha256"] = block
                self.mutual_rows = []

    def declare(self, start, end, kind, rest, private):
        name = re.match(r"\s+([^\s({\[:]+)", rest)
        if not name:
            self.gap(start, kind, "anonymous declaration")
            return
        namespace = [f["name"] for f in self.frames if f["kind"] == "namespace"]
        name = name.group(1)
        if name.startswith("_root_."):
            namespace, name = [], name[len("_root_."):]
        row = {
            "source_path": self.rel, "qualified_name": ".".join([*namespace, name]),
            "kind": kind, "private": private,
            "line": self.line(start), "end_line": self.line(end - 1),
            "declaration_sha256": sha256(_normal_lean(self.code[start:end])),
            **_premises(self.frames),
        }
        self.rows.append(row)
        if any(f["kind"] == "mutual" for f in self.frames):
            self.mutual_rows.append(row)


def lean_declarations(text, rel):
    """Return (rows, gaps) for one Lean source.

    A digest covers the whole command, statement and proof. Members of a
    ``mutual`` block share the digest of the block. Constructors, fields,
    ``where`` helpers and generated equation lemmas are not indexed.
    """
    return _Lean(text, rel).scan()


def _git(root, *args):
    return subprocess.run(["git", *args], cwd=root, capture_output=True, text=True)


def _check_provenance(root, record):
    """The path left history at ``removed_in``, a child of ``last_sha``."""
    path, last, removed = record["path"], record["last_sha"], record["removed_in"]
    for sha in (last, removed):
        if not re.fullmatch(r"[0-9a-f]{40}", sha):
            raise ValueError(f"retirement of {path} needs a full commit SHA, got {sha!r}")
        if _git(root, "cat-file", "-e", f"{sha}^{{commit}}").returncode:
            raise ValueError(f"unknown retirement commit for {path}: {sha}; "
                             "the check needs full Git history")
    if last not in _git(root, "rev-parse", f"{removed}^@").stdout.split():
        raise ValueError(f"retirement of {path}: {last} is not a parent of {removed}")
    if _git(root, "merge-base", "--is-ancestor", removed, "HEAD").returncode:
        raise ValueError(f"retirement of {path}: {removed} is not an ancestor of HEAD")
    if _git(root, "cat-file", "-e", f"{last}:./{path}").returncode:
        raise ValueError(f"retired path {path} is not present at last_sha {last}")
    if not _git(root, "cat-file", "-e", f"{removed}:./{path}").returncode:
        raise ValueError(f"retired path {path} is still present at removed_in {removed}")


def _unique_paths(records):
    paths = [r["path"] for r in records]
    repeated = sorted({p for p in paths if paths.count(p) > 1})
    if repeated:
        raise ValueError(f"duplicate retirement path: {', '.join(repeated)}")


def _check_retirements(root, records):
    """Every record is complete, reviewed and matches Git history.

    The reviewer is a statement in the record. Nothing authenticates it.
    """
    fields = {"path", "last_sha", "removed_in", "replacement", "reviewer"}
    for record in records:
        if set(record) != fields:
            raise ValueError(f"retirement record needs exactly {', '.join(sorted(fields))}")
        for field in sorted(fields):
            if not record[field].strip():
                raise ValueError(f"empty retirement {field}: {record['path']!r}")
        if record["reviewer"].strip() == "unapproved":
            raise ValueError(f"unapproved retirement: {record['path']}")
        # Another spelling of a path would pass the duplicate and presence checks.
        path = record["path"]
        if posixpath.normpath(path) != path or path.startswith(("/", "../")):
            raise ValueError(f"retirement path is not a plain relative path: {path!r}")
    _unique_paths(records)
    for record in records:
        _check_provenance(root, record)


def listed_files(root):
    out = subprocess.run(
        ["git", "ls-files", "-z", "--cached", "--others",
         "--exclude-per-directory=.gitignore", "--", "."],
        cwd=root, capture_output=True, text=True, check=True).stdout
    paths = sorted({p for p in out.split("\0")
                    if p and p != BASELINE_NAME and (root / p).is_file()})
    if not paths:
        raise ValueError("no files to inventory")
    return paths


def _imports(root, rel, language):
    skeleton = port.scrub((root / rel).read_text(), language)[1]
    if language == "lean":
        return re.findall(r"^import\s+([\w.]+)", skeleton, re.M)
    found = re.findall(r"\bRequire\s+(?:Import\s+|Export\s+)?((?:[^.]|\.(?!\s|$))*)\.",
                       skeleton)
    return [name for group in found for name in group.split()]


def _outdent_mutual(text):
    """Move indented ``mutual`` members to column zero, keeping line numbers.

    Pair tables name these members, so the index needs a row for each.
    """
    return re.sub(r"^(mutual\n)(.*?)(^end$)",
                  lambda m: m.group(1) + textwrap.dedent(m.group(2)) + m.group(3),
                  text, flags=re.M | re.S)


def _lean_index(root, files):
    """Index Lean sources and walk the library imports from Pilot.lean."""
    rows, gaps = [], []
    sources = [p for p in files if p.startswith("lean/") and p.endswith(".lean")]
    for rel in sources:
        found, missed = lean_declarations(_outdent_mutual((root / rel).read_text()), rel)
        rows += found
        gaps += missed
    library = {p for p in sources if p == "lean/Pilot.lean" or p.startswith("lean/Pilot/")}
    declared = {}
    for row in rows:
        if row["source_path"] in library and not row["private"]:
            if row["qualified_name"] in declared:
                raise ValueError(f"duplicate Lean declaration {row['qualified_name']}")
            declared[row["qualified_name"]] = row
    reached, todo = set(), ["lean/Pilot.lean"]
    while todo:
        rel = todo.pop()
        if rel in reached:
            continue
        reached.add(rel)
        if rel in GENERATED_IMPORTS:
            gaps.append({"source_path": rel, "line": 0, "command": "import",
                         "reason": "generated module not scanned"})
            modules = GENERATED_IMPORTS[rel]
        elif rel in library:
            modules = _imports(root, rel, "lean")
        else:
            raise ValueError(f"imported Lean module has no listed source: {rel}")
        todo += ["lean/" + m.replace(".", "/") + ".lean"
                 for m in modules if m.split(".")[0] == "Pilot"]
    declared = {n: r for n, r in declared.items() if r["source_path"] in reached}
    return rows, gaps, declared, sorted(library - reached)


def audit_members(root, manifests, rows=None):
    """Return (member records, claim occurrences) with imported tuples expanded."""
    if rows is None:
        rows = [row for rel in manifests
                for row in rocq_declarations((root / rel).read_bytes().decode(), rel)[0]]

    def imports(rel):
        return _imports(root, rel, "rocq")

    resolver = coverage_audits.Resolver(root, manifests, rows, imports)
    audits = port.audit_records(root, manifests)
    return audits, coverage_audits.map_members(resolver, audits)


def _targets(roots, declared, claims):
    """Reverse records: every replay root and the audit claims naming it."""
    targets = {}
    for name in sorted(roots):
        if name not in declared:
            raise ValueError(f"replay root has no declaration: {name}")
        row = declared[name]
        targets[name] = {"source_path": row["source_path"], "line": row["line"],
                         "declaration_sha256": row["declaration_sha256"], "sources": []}
    for record in claims:
        for name in record["lean_targets"]:
            # A replay root may be any declaration, but an audit claims a proof.
            if declared[name]["kind"] not in ("theorem", "lemma"):
                raise ValueError(f"audit target is not a theorem: {name}")
            targets[name]["sources"].append(
                {k: record[k] for k in ("source_path", "audit_command", "member", "declaration")})
    return targets


def _link(root, coverage, manifests, roots):
    """Add declaration pairs, reverse records and totals by module."""
    records, reverse, gaps = coverage_links.correspond(
        root, coverage["files"], manifests, coverage["rows"], coverage["lean"],
        coverage["unreached_lean_modules"], roots, coverage["gaps"])
    coverage["gaps"] = sorted(coverage["gaps"] + gaps,
                              key=lambda g: (g["source_path"], g["line"], g["command"]))

    def imports(rel, language):
        return _imports(root, rel, language)

    coverage_links.add_imports(records, imports)
    paired = {r["rocq"]: r["status"] for r in records}
    for row in coverage["rows"]:
        found = paired.get(row["qualified_name"])
        row["correspondence"] = found or "unpaired"
        if found:
            row["blocker"] = "paired by a porting table, equivalence not certified"
    for name, target in coverage["targets"].items():
        target["declarations"] = reverse.get(name, {}).get("rocq", [])
    coverage.update(correspondence=records, lean_targets=reverse)
    coverage["modules"] = coverage_links.module_totals(
        manifests, coverage["rows"], coverage["lean"], coverage["audits"],
        coverage["gaps"], records, reverse)


def _check_external_inputs(root):
    for rel, digest in EXTERNAL_INPUTS.items():
        external = root.parent / rel
        if not external.is_file():
            raise ValueError(f"coverage baseline drift: external input missing: {rel}")
        if sha256(external.read_bytes()) != digest:
            raise ValueError(f"coverage baseline drift: external input changed: {rel}")


def _summary(coverage, manifests):
    audits = coverage["audits"]
    commands = {}
    for record in audits:
        key = record["source_path"], record["audit_command"]
        commands[key] = commands.get(key, True) and record["status"] == "mapped-audit"
    members = sum(r["status"] == "mapped-audit" for r in audits)
    targets = coverage["targets"].values()
    records = coverage["correspondence"]
    statuses = [r["status"] for r in records]
    return {
        "manifest_sources": len(manifests),
        "audit_files": len({r["source_path"] for r in audits}),
        "audit_commands": len(commands),
        "audit_commands_mapped": sum(commands.values()),
        "audit_commands_unmapped": len(commands) - sum(commands.values()),
        "audit_members": len(audits),
        "audit_members_mapped": members,
        "audit_members_unmapped": len(audits) - members,
        **coverage_audits.totals(audits, coverage["audit_claims"], records),
        "declarations": len(coverage["rows"]),
        "lean_declarations": len(coverage["lean"]),
        "replay_roots": len(coverage["targets"]),
        "replay_roots_without_audit_mapping": sum(not t["sources"] for t in targets),
        "files": len(coverage["files"]),
        "gaps": len(coverage["gaps"]),
        "retired": len(RETIRED),
        "replay_roots_without_mapping_lean_only": sum(
            not t["sources"] and coverage["lean_targets"].get(name, {}).get("lean_only_in")
            is not None for name, t in coverage["targets"].items()),
        "replay_roots_without_mapping_unclassified": sum(
            not t["sources"] and name not in coverage["lean_targets"]
            for name, t in coverage["targets"].items()),
        "replay_roots_without_any_mapping": sum(
            not t["sources"] and name not in coverage["lean_targets"]
            for name, t in coverage["targets"].items()),
        "paired_declarations": len(records),
        "unpaired_declarations": len(coverage["rows"]) - len(records),
        "paired_replay_listed": statuses.count("paired-replay-listed"),
        "paired_imported": statuses.count("paired-imported"),
        "paired_unimported": statuses.count("paired-unimported"),
        "lean_only_declarations": sum(
            not t["rocq"] for t in coverage["lean_targets"].values()),
        **{f"paired_with_{language}_references": sum(
            r["dependencies"][language]["reference_evidence"] != "unknown" for r in records)
           for language in ("rocq", "lean")},
    }


def _verify_fresh_lean_references(root, records, lean):
    """Compare supplied Lean edges with an independent read of the current kernel terms."""
    import coverage_refs

    fresh = coverage_refs.generate(root)
    expected = copy.deepcopy(records)
    coverage_links.add_lean_references(root, fresh, expected, lean)
    fields = ("statement_references", "body_references", "axioms")
    by_name = {record["rocq"]: record for record in expected}
    for record in records:
        name = record["rocq"]
        supplied = record["dependencies"]["lean"]
        actual = by_name[name]["dependencies"]["lean"]
        for field in fields:
            if supplied[field] != actual[field]:
                raise ValueError(
                    f"Lean {field.replace('_', ' ')} differ from fresh extraction for {name}: "
                    f"supplied {supplied[field]!r}, current {actual[field]!r}")


def build_coverage(root, rocq_globs=None, lean_refs=None, require_linked=False):
    """Build the full map for a formal directory, or raise on an omission.

    ``rocq_globs`` is a directory of .glob files laid out like ``root``.
    ``lean_refs`` is the parsed output of coverage_refs.py.
    """
    root = Path(root)
    _check_external_inputs(root)
    _check_retirements(root, RETIRED)
    manifests = port.manifest(root)
    files = listed_files(root)
    loose = sorted(p for p in set(files) - set(manifests) - STANDALONE if p.endswith(".v"))
    if loose:
        raise ValueError(f"unmanifested Rocq source: {', '.join(loose)}")
    for record in RETIRED:
        if record["path"] in files:
            raise ValueError(f"retired path is present: {record['path']}")
    rows, gaps = [], []
    for rel in manifests:
        found, missed = rocq_declarations((root / rel).read_bytes().decode(), rel)
        rows += [{**row, "status": "unmapped", "blocker": "no declaration mapping"}
                 for row in found]
        gaps += missed
    lean, missed, declared, unreached = _lean_index(root, files)
    gaps += missed
    gaps += [{"source_path": p, "line": 0, "command": "include",
              "reason": "Lean fragment not scanned"} for p in files if p.endswith(".lean.inc")]
    audits, claims = audit_members(root, manifests, rows)
    roots = port.replay_roots(root)
    coverage = {
        "pins": dict(PINS),
        "files": {p: sha256((root / p).read_bytes()) for p in files},
        "rows": rows,
        "lean": lean,
        "audits": audits,
        "audit_claims": claims,
        "targets": _targets(roots, declared, claims),
        "gaps": gaps,
        "unreached_lean_modules": unreached,
        "retired": RETIRED,
    }
    _link(root, coverage, manifests, roots)
    records = coverage["correspondence"]
    coverage_audits.check_targets(claims, records, coverage["lean_targets"])
    if rocq_globs is not None:
        coverage_links.add_rocq_references(root, Path(rocq_globs), records, rows)
    if lean_refs is not None:
        coverage_links.add_lean_references(root, lean_refs, records, lean)
    if require_linked:
        if rocq_globs is None or lean_refs is None:
            raise ValueError("linked verification requires both --rocq-globs and --lean-refs")
        for record in records:
            source = record["source"]["source_path"]
            if record["dependencies"]["rocq"]["reference_evidence"] == "unknown":
                raise ValueError(
                    f"missing Rocq glob references for paired declaration {record['rocq']} ({source})")
            if record["dependencies"]["lean"]["reference_evidence"] == "unknown":
                raise ValueError(f"missing Lean references for paired declaration {record['rocq']}")
        _verify_fresh_lean_references(root, records, lean)
        coverage_rocq.compare_references(
            records, coverage_rocq.fresh_references(root, records, rows))
    coverage_links.add_known_limits(records)
    coverage["summary"] = _summary(coverage, manifests)
    return coverage


def _snapshot(coverage):
    """The part of the map that is checked in."""
    members = {}
    for record in coverage["audits"]:
        members.setdefault(record["source_path"], []).append(
            f"{record['audit_command']} {record['member']}")
    return {
        "pins": coverage["pins"],
        "retired": coverage["retired"],
        "replay_roots": sorted(coverage["targets"]),
        "audit_members": members,
        "audit_claims": _claim_pins(coverage["audit_claims"]),
        "files": coverage["files"],
        "correspondence": {r["rocq"]: _pair_entry(r) for r in coverage["correspondence"]},
    }


def _claim_pins(claims):
    """Identity chain and target list of every occurrence, keyed by written names."""
    pins = {}
    for claim in claims:
        key = (f"{claim['source_path']} {claim['audit_command']} "
               f"{' > '.join(claim['names'])}")
        pins.setdefault(key, []).append(
            [[*claim["chain"], claim["declaration"]], claim["lean_targets"]])
    return pins


def _pair_entry(record):
    """Target name and one digest over both declarations and their premises."""
    digests = [record[end]["declaration_sha256"] for end in ("source", "target")]
    digests += [record["premises_sha256"][language] for language in ("rocq", "lean")]
    return [record["target"]["name"], sha256(" ".join(digests))]


def _retirements(snapshot):
    _unique_paths(snapshot["retired"])
    return {r["path"]: r for r in snapshot["retired"]}


def _keyed_drift(label, old, new):
    problems = [f"{label} removed: {n}" for n in sorted(old.keys() - new.keys())]
    problems += [f"{label} added: {n}" for n in sorted(new.keys() - old.keys())]
    return problems + [f"{label} changed: {n}"
                       for n in sorted(old.keys() & new.keys()) if old[n] != new[n]]


def _diff(expected, actual):
    problems = []
    if expected["pins"] != actual["pins"]:
        problems.append("pins changed")
    before, after = _retirements(expected), _retirements(actual)
    problems += [f"retirement record changed: {p}"
                 for p in sorted(before.keys() | after.keys()) if before.get(p) != after.get(p)]

    def members(snapshot):
        return {f"{p} {m}" for p, found in snapshot["audit_members"].items() for m in found}

    for label, items in (("replay root", lambda s: set(s["replay_roots"])),
                         ("audit member", members),
                         ("file", lambda s: set(s["files"]))):
        old, new = items(expected), items(actual)
        problems += [f"{label} removed: {x}" for x in sorted(old - new)]
        problems += [f"{label} added: {x}" for x in sorted(new - old)]
    problems += [f"file changed: {p}" for p, digest in expected["files"].items()
                 if actual["files"].get(p, digest) != digest]
    for label, key in (("audit claim", "audit_claims"), ("correspondence", "correspondence")):
        problems += _keyed_drift(label, expected.get(key, {}), actual[key])
    return problems


def check_baseline(root=port.FORMAL):
    """Return the current snapshot, or raise listing the drift."""
    root = Path(root)
    path = root / BASELINE_NAME
    if not path.is_file():
        raise ValueError(f"missing reviewed baseline: {path}")
    actual = _snapshot(build_coverage(root))
    problems = _diff(json.loads(path.read_text()), actual)
    if problems:
        more = f"\n... {len(problems) - 40} more" if len(problems) > 40 else ""
        raise ValueError("coverage baseline drift:\n" + "\n".join(problems[:40]) + more)
    return actual


def write_baseline(root=port.FORMAL):
    """Write the snapshot. Refuses to drop a retirement."""
    path = Path(root) / BASELINE_NAME
    snapshot = _snapshot(build_coverage(root))
    if path.is_file():
        before, after = _retirements(json.loads(path.read_text())), _retirements(snapshot)
        # A changed record was validated by the build. A dropped one has no reviewer.
        refused = sorted(before.keys() - after.keys())
        if refused:
            raise ValueError(f"unapproved retirement change: {', '.join(refused)}")
    path.write_text(json.dumps(snapshot, indent=1, sort_keys=True) + "\n")
    return path


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=port.FORMAL)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--check", action="store_true")
    mode.add_argument("--write-baseline", action="store_true")
    mode.add_argument("--output", type=Path, help="write the full map outside the tree")
    parser.add_argument("--rocq-globs", type=Path, metavar="DIR",
                        help="add Rocq references from .glob files under DIR")
    parser.add_argument("--lean-refs", type=Path, metavar="FILE",
                        help="add Lean references written by coverage_refs.py")
    parser.add_argument("--verify-linked", action="store_true",
                        help="require Rocq glob and Lean references for every paired declaration")
    args = parser.parse_args(argv)
    if (args.check or args.write_baseline) and (args.rocq_globs or args.lean_refs or args.verify_linked):
        parser.error("reference evidence applies only to the printed map")
    if args.verify_linked and (args.rocq_globs is None or args.lean_refs is None):
        parser.error("--verify-linked requires both --rocq-globs and --lean-refs")
    if args.output and args.output.resolve().is_relative_to(args.root.resolve()):
        raise SystemExit("--output must be outside the inventoried tree")
    try:
        if args.write_baseline:
            print(f"wrote {write_baseline(args.root)}")
        elif args.check:
            check_baseline(args.root)
            print("coverage baseline matches")
        else:
            refs = json.loads(args.lean_refs.read_text()) if args.lean_refs else None
            coverage = build_coverage(args.root, args.rocq_globs, refs, args.verify_linked)
            text = json.dumps(coverage, indent=1, sort_keys=True) + "\n"
            if args.output:
                args.output.write_text(text)
            else:
                print(text, end="")
    except ValueError as error:
        print(error)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
