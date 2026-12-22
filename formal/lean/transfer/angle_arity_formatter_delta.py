"""Observe the upstream angle-arity diagnostic and formatter corpus delta.

No source-rejected case is run. Formatting happens only on scratch copies.
The targeted compiler census is an observation, not a kernel replay.
"""
import argparse
import collections
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile

import angle_generics as angle

import angle_package_delta as previous

ROOT = previous.ROOT
BATCH = 64


def require(test, message):
    if not test:
        raise ValueError(message)


def run(compiler, *args):
    return subprocess.run([compiler, *args], cwd=ROOT, capture_output=True,
                          text=True, timeout=180)


def diagnostic_cases():
    text = (ROOT / "stage0/tests/angle_syntax/checker.rs").read_text()
    text = text.split("fn v02_trap_restores_by_type_arg_count() {", 1)[1]
    rows = re.findall(r'\("([^"]+)", "([^"]+)", (\d+), (\d+)\)', text)
    template = re.search(r'let program = format!\(\s*("(?:\\.|[^"\\])*")', text)
    require(len(rows) == 6 and template, "upstream diagnostic fixture set changed")
    program = json.loads(template[1])
    for name, call, e0204, e0402 in rows:
        yield name, program.format(call=call), (int(e0204), int(e0402))


def diagnostics(compiler, before, work):
    ledger = []
    for name, source, expected in diagnostic_cases():
        path = work / (name + ".and")
        path.write_text(source)

        def observed(exe, mode):
            out = run(exe, mode, "--error-format=short", "--language-version=v0.2", path)
            require(out.returncode == 1 and not out.stdout,
                    (name, mode, out.returncode, out.stdout, out.stderr))
            return tuple(out.stderr.count(f"error[{code}]") for code in ("E0204", "E0402"))

        for mode in ("check", "ir", "oc"):
            actual = observed(compiler, mode)
            require(actual == expected, (name, mode, expected, actual))
            old = observed(before, mode) if before else None
            ledger.append(dict(case=name, mode=mode, expected=expected, observed=actual,
                               before=old, source_sha256=hashlib.sha256(source.encode()).hexdigest()))
    controls = work / "previous"
    controls.mkdir()
    previous.diagnostics(compiler, controls)
    return ledger



def repaired_controls(compiler, before, work):
    """Parenthesize the comparisons in precisely these six upstream cases.

    The four exact restorations are legal. The short and over-restored
    cases must still reject on their genuine arity errors after repair.
    """
    rows, graphs = [], []
    for name, source, (_, arity) in diagnostic_cases():
        repaired = re.sub(r"\b[abc] < [bcd]\b|\bd > \(a\)", r"(\g<0>)", source)
        require(repaired != source, (name, "no repair"))
        repaired = repaired.rstrip().removesuffix("}") + '    println("{trap}")\n}\n'
        path = work / ("OgAngle_" + name.replace("-", "_") + ".and")
        path.write_text(repaired)
        source_hash = angle.digest(repaired.encode())
        if arity:
            for exe in (compiler, before) if before else (compiler,):
                for mode in ("check", "ir", "oc"):
                    out = run(exe, mode, "--error-format=short", "--language-version=v0.2", path)
                    require(out.returncode == 1 and not out.stdout and
                            out.stderr.count("error[E0402]") == 1 and "error[E0204]" not in out.stderr,
                            (name, mode, out.returncode, out.stderr))
            rows.append(dict(case=name, source_sha256=source_hash,
                             admission="rejected", evidence="no_graph"))
            continue
        actual = previous.observe(compiler, path, "v0.2")
        if before:
            previous.equal(previous.observe(before, path, "v0.2"), actual, angle.MODES)
        graph = previous.graph(actual, "true\n", name)
        require(graph is not None, (name, "no emitted legal graph"))
        key = name.replace("-", "_")
        graphs.append((key, source_hash, source_hash, graph))
        rows.append(dict(case=name, source_sha256=source_hash,
                         admission="accepted", graph_sha256=angle.digest(graph),
                         interpreter_stdout=actual["interp"].stdout.decode(),
                         evidence="pending_kernel"))
    return rows, graphs


def compiler_functions(compiler, source):
    names = "Globals.trap_e0204,Globals.trap_restored"
    out = run(compiler, "oc-census", "--function", names, source)
    require(out.returncode == 0 and not out.stderr, (out.returncode, out.stderr))
    results = []
    sections = re.split(r"^OC-FUNCTION\t", out.stdout, flags=re.M)
    require(not sections[0], "unexpected function dump header")
    for section in sections[1:]:
        header, nodes = section.split("\n", 1)
        key, index, fate, _place = header.split("\t")
        require(key.rsplit(":", 1)[-1] in names.split(",") and fate == "valid" and nodes,
                ("unexpected targeted function result", header))
        results.append(dict(key=key, index=int(index), fate=fate,
                            node_lines=len(nodes.splitlines()),
                            node_sha256=hashlib.sha256(nodes.encode()).hexdigest(),
                            evidence="targeted_frame_observation"))
    require(results, "no targeted function results")
    return results


def v02(path):
    # Mirror stage0/tests/fixtures::is_v02, including its header and manifest
    # rules. Formatter files themselves need not be valid typed programs.
    known = {"spec", "since", "until", "language-version", "profile", "stdout",
             "stdout-file", "stderr", "stderr-contains", "exit", "args", "stdin",
             "command", "stdin-file", "expect-error", "expect-warning", "no-other-diagnostics"}
    spec, version, valid = False, None, True
    for line in path.read_text(encoding="utf-8-sig").splitlines():
        if not line.startswith("// "):
            break
        key, _, value = line[3:].partition(":")
        key, value = key.strip(), value.strip()
        if key not in known:
            break
        if key == "spec":
            spec = True
        elif key == "language-version":
            version = value
        elif key in ("stdin-file", "stdout-file") and not (path.parent / value).is_file():
            valid = False
        elif key == "exit" and not re.fullmatch(r"[+-]?\d+", value):
            valid = False
        elif key == "command" and value != "test":
            valid = False
    if spec and valid and version == "v0.2":
        return True
    for parent in path.parents:
        manifest = parent / "andlang.toml"
        if manifest.is_file():
            return any(l.strip() == 'language-version = "v0.2"'
                       for l in manifest.read_text().splitlines())
    return False


def grouped(paths):
    for angle in (False, True):
        group = [p for p in paths if v02(p) == angle]
        flags = ("--language-version=v0.2",) if angle else ()
        for i in range(0, len(group), BATCH):
            yield group[i:i+BATCH], flags


def phase(compiler, name, paths, flags):
    out = run(compiler, name, *flags, *paths)
    require(out.returncode in (0, 1) and not out.stderr, (name, out.returncode, out.stderr))
    if len(paths) == 1:
        sections = [(paths[0], out.stdout)]
    else:
        chunks = re.split(r"^== (.+)\n", out.stdout, flags=re.M)
        require(not chunks[0], (name, "output before first header"))
        sections = [(Path(p), s) for p, s in zip(chunks[1::2], chunks[2::2])]
    require([p for p, _ in sections] == paths, (name, "incorrect batch paths"))
    errors = {p: m[1] for p, s in sections
              if (m := re.search(r"^error (E\S+) ", s, flags=re.M))}
    require((out.returncode == 1) == bool(errors), (name, "phase error status"))
    return errors


def fmt(compiler, paths, flags):
    out = run(compiler, "fmt", *flags, *paths)
    refusals = {}
    for line in out.stderr.splitlines():
        if not line:
            continue
        m = re.fullmatch(r"andlang fmt: (.+) is not formatted: (.+)", line)
        require(m, ("unexpected formatter stderr", line))
        p = Path(m[1])
        require(p not in refusals, ("duplicate refusal", p))
        refusals[p] = m[2]
    require(not out.stdout and out.returncode == int(bool(refusals)),
            ("format status", out.returncode, out.stdout, out.stderr))
    return refusals


def copy_files(paths, work):
    copies = [work / p.relative_to(ROOT) for p in paths]
    for source, copy in zip(paths, copies):
        copy.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(source, copy)
    return copies


def idempotent(compiler, paths, flags):
    if not paths:
        return
    before = [p.read_bytes() for p in paths]
    require(not fmt(compiler, paths, flags), "format refused on second pass")
    require(before == [p.read_bytes() for p in paths], "non-idempotent formatter")
    out = run(compiler, "fmt", *flags, "--check", *paths)
    require(out.returncode == 0 and not out.stdout and not out.stderr,
            ("fmt --check", out.returncode, out.stdout, out.stderr))


def formatter(compiler, work):
    # The newly included tools root (all tracked .and files), and the
    # compiler source changed by this delta. The other valid roots were
    # already covered by upstream; we do not rerun unrelated valid files.
    tracked = subprocess.check_output(["git", "ls-files", "-z", "tools"], cwd=ROOT)
    tools = sorted(ROOT / p.decode() for p in tracked.split(b"\0") if p.endswith(b".and"))
    require(tools, "empty tools corpus")
    sources = tools + [ROOT / "compiler/src/check_angle.and"]
    formatted = []
    for batch, flags in grouped(sources):
        copies = copy_files(batch, work / "valid")
        require(not fmt(compiler, copies, flags), "valid tools/changed source refused")
        idempotent(compiler, copies, flags)
        formatted.extend(dict(path=str(p.relative_to(ROOT)), version="v0.2" if flags else "v0.1",
                              original_sha256=hashlib.sha256(p.read_bytes()).hexdigest(),
                              formatted_sha256=hashlib.sha256(q.read_bytes()).hexdigest())
                         for p, q in zip(batch, copies))
    # Reproduce the strengthened lexical/syntax distinction over the
    # compile_fail corpus, not just one synthetic sample.
    failed = sorted((ROOT / "tests/compile_fail").rglob("*.and"))
    counts = collections.Counter()
    for batch, flags in grouped(failed):
        lex = phase(compiler, "lex", batch, flags)
        parse = phase(compiler, "parse", batch, flags)
        copies = copy_files(batch, work / "compile_fail")
        refusals = fmt(compiler, copies, flags)
        accepted = []
        for p, q in zip(batch, copies):
            kind = "lexical" if p in lex else "syntax" if p in parse else "accepted"
            want = None if kind == "accepted" else f"it has {kind} errors"
            require(refusals.pop(q, None) == want, (p, "wrong refusal", want))
            counts[kind] += 1
            if want:
                require(p.read_bytes() == q.read_bytes(), (p, "refused file changed"))
            else:
                accepted.append(q)
        require(not refusals, ("unmatched refusals", refusals))
        idempotent(compiler, accepted, flags)
    require(sum(counts.values()) == len(failed) and all(counts[k] > 0 for k in
            ("lexical", "syntax", "accepted")), ("empty compile_fail category", counts))
    return dict(valid=formatted, compile_fail=dict(counts))


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--before", type=Path)
    ap.add_argument("--before-source", type=Path, help="prior compiler source tree for targeted census")
    ap.add_argument("--observe-only", action="store_true")
    ap.add_argument("--evidence", type=Path)
    args = ap.parse_args()
    require(not args.before_source or args.before, "--before-source requires --before")
    compiler = Path(os.environ["ANDC"]).resolve(strict=True)
    before = args.before.resolve(strict=True) if args.before else None
    with tempfile.TemporaryDirectory(prefix="angle_arity_fmt_") as tmp:
        work = Path(tmp)
        diagnostics_result = diagnostics(compiler, before, work)
        print("DIAGNOSTICS", len(diagnostics_result), "phase checks", flush=True)
        repaired, graphs = repaired_controls(compiler, before, work)
        print("REPAIRED", len(graphs), "legal interpreter controls; two genuine arity errors", flush=True)
        formatter_result = formatter(compiler, work)
        print("FORMATTER", len(formatter_result["valid"]), formatter_result["compile_fail"], flush=True)
    functions = compiler_functions(compiler, ROOT / "compiler")
    require({r["key"].rsplit(":", 1)[-1] for r in functions} ==
            {"Globals.trap_e0204", "Globals.trap_restored"} and len(functions) == 2,
            "expected changed checker and new helper")
    prior_functions = compiler_functions(before, args.before_source.resolve(strict=True)) if args.before_source and before else None
    if prior_functions is not None:
        require(len(prior_functions) == 1 and
                prior_functions[0]["key"].endswith(":Globals.trap_e0204"),
                "prior target set changed")
    report = dict(diagnostics=diagnostics_result, repaired=repaired,
                  formatter=formatter_result, compiler_functions=functions,
                  prior_compiler_functions=prior_functions)

    def save():
        if args.evidence:
            args.evidence.write_text(json.dumps(report, indent=2) + "\n")
    save()
    if not args.observe_only:
        if not (shutil.which("rocq") and shutil.which("lean")):
            raise SystemExit("kernel replay unavailable; observations retained")
        with tempfile.TemporaryDirectory(prefix="angle_arity_replay_") as tmp:
            cwd = Path.cwd()
            try:
                os.chdir(tmp)
                angle.replay_graphs(graphs)
            finally:
                os.chdir(cwd)
        for row in repaired:
            if row["evidence"] == "pending_kernel":
                row["evidence"] = "replayed"
        save()


if __name__ == "__main__":
    main()
