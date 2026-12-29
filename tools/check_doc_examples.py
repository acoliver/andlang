#!/usr/bin/env python3
"""Parse every ```andlang code block in the docs with the tree-sitter grammar.

Spec: docs/spec/full/02-grammar.md [gram.check].

Conventions for code blocks:
  ```andlang            must parse as a complete file
  ```andlang-fragment   not checked (deliberately partial code)
  ```andlang-api        not checked (API signature listings, e.g. `fn fs.read(...)`)
  first line `// error: Exxxx`   must NOT parse cleanly or is a semantic error
                                 example; skipped by this check

Placeholders: `{ ... }` bodies and lines consisting only of `...` are
replaced with `todo()` before parsing, so examples can elide bodies.

Usage: tools/check_doc_examples.py [-v] [--stage0 PATH] [--stage2 PATH]

With --stage0, every block that tree-sitter accepts is also given to the
stage0 compiler (`check --syntax-only`); its first diagnostic must be E0200
("not yet supported") or none, never a syntax error ([gram.check]).

With --stage2, every block that tree-sitter accepts is also given to the
self-hosted compiler as `parse`. `parse` runs the lexer and parser only,
the same front end stage0's `check --syntax-only` stops after, and never
runs the checker, so it is the syntax-only equivalent for stage2, which
has no `--syntax-only` option. As with --stage0 and stage0's
syntax_corpus test, only the first error diagnostic is judged: it must
be E0200 ("not yet supported") or there must be none. Later diagnostics
are recovery fallout after an unsupported construct, not new syntax
judgments. Warnings do not fail the gate, matching `phase_dump` in
compiler/src/main.and.

Exit status 0 if every block parses, 1 otherwise.
"""

import os
import pathlib
import re
import subprocess
import sys
import tempfile

ROOT = pathlib.Path(__file__).resolve().parent.parent
GRAMMAR = ROOT / "grammar" / "tree-sitter-andlang"
FENCE = re.compile(r"^```andlang\s*$")


def blocks():
    files = sorted((ROOT / "docs").rglob("*.md")) + [ROOT / "README.md"]
    for path in files:
        lines = path.read_text().splitlines()
        i = 0
        while i < len(lines):
            if FENCE.match(lines[i]):
                start = i + 1
                j = start
                while j < len(lines) and not lines[j].startswith("```"):
                    j += 1
                yield path.relative_to(ROOT), start + 1, "\n".join(lines[start:j])
                i = j + 1
            else:
                i += 1


DECL_HEAD = re.compile(
    r"^\s*((pub|pkg)\s+)?(unsafe\s+)?(copy\s+|scoped\s+)*(struct|enum|trait|impl)\b"
)


def elide_bodies(code):
    out = []
    for line in code.splitlines():
        body = "{}" if DECL_HEAD.match(line) else "{ todo() }"
        out.append(re.sub(r"\{\s*\.\.\.\s*\}", body, line))
    return "\n".join(out)


def wrap_in_function(code):
    """Hoist imports and wrap everything else in a function body, so that
    examples mixing items and statements parse (items are allowed in blocks)."""
    imports, rest = [], []
    for line in code.splitlines():
        (imports if line.startswith("import ") else rest).append(line)
    body = "\n".join(re.sub(r"^(pub|pkg) ", "", l) for l in rest)
    return "\n".join(imports) + "\nfn __example() {\n" + body + "\n}\n"


def prepare(code):
    code = elide_bodies(code)
    code = re.sub(r"(?m)^(\s*)\.\.\.\s*$", r"\1todo()", code)
    code = re.sub(r"(?m)^(\s*)// \.\.\.\s*$", r"\1todo()", code)
    # A block of bare statements (no top-level item) is wrapped in a function.
    has_item = re.search(
        r"(?m)^(pub |pkg )?(@\w|import |fn |pure fn|unsafe fn|comptime fn|struct |copy |scoped |enum |trait |impl|const [A-Z_]+:|static |type |extern )",
        code,
    )
    if not has_item:
        code = "fn __example() {\n" + code + "\n}\n"
    return code


def parses(path):
    r = subprocess.run(
        ["npx", "--no-install", "tree-sitter", "parse", "--quiet", str(path)],
        cwd=GRAMMAR,
        capture_output=True,
        text=True,
    )
    out = r.stdout + r.stderr
    return r.returncode == 0 and "ERROR" not in out and "MISSING" not in out, out


def stage0_first_code(stage0, path):
    r = subprocess.run(
        [stage0, "check", "--syntax-only", "--error-format=short", str(path)],
        capture_output=True,
        text=True,
    )
    for line in r.stderr.splitlines():
        m = re.search(r": (?:error|warning)\[(E\d+)\]", line)
        if m:
            return m.group(1), r.stderr
    if r.returncode != 0:
        return "crash", r.stderr
    return None, ""


def stage2_first_error(stage2, path):
    """Run `stage2 parse path` and return its first error diagnostic.

    `parse` prints one `error CODE START END` line per lexer or parser
    diagnostic on stdout and exits 1 when any diagnostic has an `E` code.
    Warnings (for example W0201) also print but do not fail, as in
    compiler/src/main.and's phase_dump. Only the first error is judged,
    as stage0's syntax_corpus test judges the first diagnostic: when an
    unsupported construct (E0200) aborts a parse, the recovery that
    follows reports further errors that are not new syntax judgments.
    The return is (code, output) with code None when there is no error,
    or "crash" when the run produced no error line and a nonzero exit
    status, such as an unreadable file.
    """
    r = subprocess.run(
        [stage2, "parse", str(path)],
        capture_output=True,
        text=True,
        env={**os.environ, "ANDLANG_CACHE_DIR": str(path.parent)},
    )
    out = r.stdout + r.stderr
    for line in r.stdout.splitlines():
        m = re.match(r"error ([EW]\d+) \d+ \d+$", line)
        if m and m.group(1).startswith("E"):
            return m.group(1), out
    if r.returncode != 0:
        return "crash", out
    return None, ""


def main():
    verbose = "-v" in sys.argv
    stage0 = None
    if "--stage0" in sys.argv:
        stage0 = str(pathlib.Path(sys.argv[sys.argv.index("--stage0") + 1]).resolve())
    stage2 = None
    if "--stage2" in sys.argv:
        stage2 = str(pathlib.Path(sys.argv[sys.argv.index("--stage2") + 1]).resolve())
    stage0_failures = []
    stage2_failures = []
    found = list(blocks())
    failures = []
    with tempfile.TemporaryDirectory() as tmp:
        for n, (src, line, code) in enumerate(found):
            first = code.lstrip().splitlines()[0] if code.strip() else ""
            if first.startswith("// error:"):
                continue
            p = pathlib.Path(tmp) / f"b{n:04}.and"
            p.write_text(prepare(code) + "\n")
            ok, out = parses(p)
            if not ok:
                p.write_text(wrap_in_function(elide_bodies(code)))
                ok, out = parses(p)
            if not ok:
                failures.append((src, line, p.read_text(), out.strip()))
            else:
                if stage0:
                    code, err = stage0_first_code(stage0, p)
                    if code not in (None, "E0200"):
                        stage0_failures.append((src, line, p.read_text(), err.strip()))
                if stage2:
                    code, err = stage2_first_error(stage2, p)
                    if code not in (None, "E0200"):
                        stage2_failures.append((src, line, p.read_text(), err.strip()))
    for src, line, code, out in failures:
        print(f"FAIL {src}:{line}")
        if verbose:
            print(code)
            print(out)
            print("-" * 60)
    for src, line, code, out in stage0_failures:
        print(f"STAGE0 {src}:{line}")
        if verbose:
            print(code)
            print(out)
            print("-" * 60)
    for src, line, code, out in stage2_failures:
        print(f"STAGE2 {src}:{line}")
        if verbose:
            print(code)
            print(out)
            print("-" * 60)
    total = len(found)
    print(f"{total - len(failures)}/{total} andlang blocks parse")
    if stage0:
        print(f"stage0: {len(stage0_failures)} blocks rejected with a non-E0200 diagnostic")
    if stage2:
        print(f"stage2: {len(stage2_failures)} blocks rejected with a non-E0200 diagnostic")
    return 1 if failures or stage0_failures or stage2_failures else 0


if __name__ == "__main__":
    sys.exit(main())
