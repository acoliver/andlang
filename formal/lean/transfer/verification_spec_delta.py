"""Replay the aecd5a10 specification/test-policy delta, not historical proofs.

Conditional interpreter observations do not certify the foreign provider.
Mocked ownership outcomes check the harness policy, not the compiler.
"""
import argparse
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import re
import subprocess
import shutil
import tempfile
from types import SimpleNamespace
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[3]
INTERP = ROOT / "stage0/tests/interpreter.rs"

def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def policy():
    directory = ROOT / "formal/cases/ownership"
    spec = importlib.util.spec_from_file_location("ownership_delta", directory / "check.py")
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    cases = json.loads((directory / "cases.json").read_text())
    known = "argument"
    unknown = next(n for n in cases if n not in mod.GAPS)
    def result(code=0, err=""):
        return subprocess.CompletedProcess([], code, "", err)
    def probe(name, baseline, outcome):
        with patch.object(mod, "invoke", side_effect=[result(), outcome]):
            return mod.check(SimpleNamespace(compiler="", positive=None, baseline=baseline),
                             directory, name, cases[name])
    path = directory / (known + ".bad.and")
    line = next(i for i, s in enumerate(path.read_text().splitlines(), 1) if "// conflict" in s)
    code = cases[known]["codes"][0]
    def diagnostic(p=path, l=line, c=code):
        return result(1, f"{p}:{l}:1: error[{c}]: diagnostic\n")
    checks = {
        "named_accepted_baseline": probe(known, True, result()),
        "named_accepted_strict": probe(known, False, result()),
        "unnamed_accepted_baseline": probe(unknown, True, result()),
        "named_correct_rejection": probe(known, True, diagnostic()),
        "wrong_line": probe(known, True, diagnostic(l=line+1)),
        "wrong_code": probe(known, True, diagnostic(c="E9999")),
        "wrong_path": probe(known, True, diagnostic(p=directory/"elsewhere.and")),
        "wrong_exit": probe(known, True, result(3)),
    }
    assert checks["named_accepted_baseline"] == (
        f"PENDING {mod.GAPS[known]} required: {'/'.join(cases[known]['codes'])} at line {line}; actual: accepted")
    assert checks["named_correct_rejection"] == "CLOSED"
    for name in checks.keys() - {"named_correct_rejection", "named_accepted_baseline"}:
        assert checks[name].startswith("FAIL "), (name, checks[name])
    return {k: v.split()[0] for k, v in checks.items()}

def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("compiler", type=Path)
    ap.add_argument("--output", type=Path)
    ap.add_argument("--replay", action="store_true", help="require exact Rocq and Lean kernel replay")
    args = ap.parse_args()
    compiler = args.compiler.resolve()
    source = INTERP.read_text()
    evidence = {"compiler_sha256": sha(compiler), "ownership_policy": policy(),
                "observations": {}, "inputs_sha256": {}}
    obs = evidence["observations"]
    graphs = []
    evidence["graphs"] = {}
    for name in ("stage0/tests/interpreter.rs", "stage0/tests/interpreter/models.rs",
                 "stage0/tests/library_packages.rs", "formal/cases/ownership/check.py",
                 "docs/verification.md", "docs/spec/full/02-grammar.md"):
        evidence["inputs_sha256"][name] = sha(ROOT/name)
    with tempfile.TemporaryDirectory(prefix="verification-spec-") as tmp:
        tmp = Path(tmp)
        env = dict(os.environ, ANDLANG_STD_DIR=str(ROOT/"std"),
                   ANDLANG_RUNTIME_DIR=str(ROOT/"runtime"), ANDLANG_CACHE_DIR=str(tmp/"cache"))
        def run(key, command, path, *program_args, model=False, cwd=ROOT):
            argv = [str(compiler), command, "--error-format=short"]
            if model:
                argv += ["--model=libc.abs.i32"]
            argv += [str(path)]
            if command in ("interp", "core", "run"):
                argv += ["--", *program_args]
            e = dict(env, CC="/nonexistent") if model else env
            p = subprocess.run(argv, cwd=cwd, env=e, capture_output=True, text=True, timeout=120)
            r = (p.returncode, p.stdout, p.stderr)
            obs[key] = {"status": r[0], "stdout": r[1], "stderr": r[2].replace(str(tmp), "<tmp>")}
            return r
        def write(name, body):
            path = tmp/(name+".and")
            path.write_text(body)
            return path
        def exact(got, want):
            assert got == want, (got, want)
        for name, prefix, n, argv, model_result in [
            ("REFUSAL_REACHED", "before 1\n", 2, (), "before 1\n3\nafter\n"),
            ("REFUSAL_IN_CLOSURE", "made 1\n", 2, (), "made 1\n3\nafter\n"),
            ("REFUSAL_NOT_REACHED", "", 1, ("x",), "3 3\ndone 2\n"),
        ]:
            body = re.search(r'const '+name+r': &str = r#"(.*?)"#;', source, re.S)[1]
            path = write(name.lower(), body)
            exact(run(name, "interp", path, *argv),
                  (3, prefix, f"not yet ported: interpreting the foreign function `abs`, which has no model (in function {n})\n"))
            exact(run(name+"_modeled", "interp", path, *argv, model=True), (0, model_result, ""))
            # New upstream fixture sources generate fresh conditional caller graphs.
            # Record their exact exports without claiming a compiler verdict is proof.
            result = subprocess.run([str(compiler), "oc", "--error-format=short", str(path)],
                                    cwd=ROOT, env=env, capture_output=True, timeout=120)
            assert result.returncode == 0
            assert result.stderr == b"ownership: under premises about the foreign functions abs\n"
            assert re.findall(rb"main_rows result after = (true|false)\.", result.stdout) == [b"true"]
            graphs.append((name, "true", result.stdout))
            evidence["graphs"][name] = {
                "source_sha256": sha(path),
                "graph_sha256": hashlib.sha256(result.stdout).hexdigest(),
                "compiler_verdict": "true", "foreign_symbol": "abs",
                "provider_premises": "undischarged",
                "kernel": "pending",
            }
            if name == "REFUSAL_NOT_REACHED":
                exact(run(name+"_unreached_native", "run", path), (0, "done 1\n", ""))
                exact(run(name+"_unreached_interp", "interp", path), (0, "done 1\n", ""))
            if name == "REFUSAL_IN_CLOSURE":
                status, dump, err = run(name+"_core", "core", path)
                assert status == 0 and not err
                assert ('  fn 1 main.closure source=2 params=[s0 s1] env slots=2 values=0 entry=0\n'
                        '    block 0\n      refuse("the foreign function `abs`, which has no model")\n') in dump
        pointer = re.search(r'const PROGRAM: &str = r#"(.*?)"#;',
                            source.split("fn a_pointer_to_text_is_read_or_refused()", 1)[1], re.S)[1]
        path = write("text_pointer", pointer)
        required = (0, "false false false 104 104\n", "")
        exact(run("text_pointer_native", "run", path), required)
        actual = run("text_pointer_interp", "interp", path)
        assert actual == required or (actual[0] == 3 and not actual[1] and
                                      actual[2].startswith("not yet ported: interpreting a pointer to the bytes of text"))
        names = re.findall(r'"(tests/run/[^"]+)"', source.split("const UNMODELED:",1)[1].split("];",1)[0])
        assert len(names) == 6 and len(set(names)) == 6
        for name in names:
            path = ROOT/name
            evidence["inputs_sha256"][name] = sha(path)
            default = run(name, "interp", path)
            if default[0] == 3:
                assert ", which has no model" in default[2].splitlines()[-1], default
                modeled = run(name+"_modeled", "interp", path, model=True)
            else:
                modeled = default
            if name == "tests/run/cfg/cfg_items.and":
                exact(modeled, (0, "true unix debug\n1\nunix point 3\n", ""))
                exact(run(name+"_native", "run", path), modeled)
            else:
                # No unmodelled native foreign call is executed by this transfer.
                if modeled[0] == 3:
                    assert ", which has no model" in modeled[2].splitlines()[-1], modeled
                else:
                    assert modeled[0] == 0 and not modeled[2], modeled
                    expected = re.search(r"^// stdout: (.*)$", path.read_text(), re.M)
                    if expected:
                        assert modeled[1] == expected[1].replace("\\n", "\n").replace("\\t", "\t"), modeled
        pkg = tmp/"one"
        (pkg/"src").mkdir(parents=True)
        (pkg/"andlang.toml").write_text('[package]\nname = "one"\nversion = "0.1.0"\nedition = "2027"\n')
        (pkg/"src/main.and").write_text('import self.helper\n\nfn main() {\n    println("{helper.one()}")\n}\n')
        (pkg/"src/helper.and").write_text('pub fn one() -> i32 { 1 }\n\n@test\nfn helper_test() {\n    assert_eq(one(), 1)\n}\n')
        status, stdout, stderr = run("non_root_test", "test", ".", cwd=pkg)
        assert (status == 0 and "helper_test ... ok\n" in stdout and " 1 passed; 0 failed" in stdout) or (
            status == 1 and not stdout and stderr ==
            "src/helper.and:4:4: error[E0200]: stage0 runs only the `@test` functions of the entry module\n")
        good = 'struct P { n: i64 }\nfn main() {\n    const x = P { n: 1 }\n    if (x is P { n: 1 }) { println("match") }\n}\n'
        path = write("pattern_condition", good)
        exact(run("parenthesized_pattern", "interp", path), (0, "match\n", ""))
        path = write("pattern_condition_bad", good.replace("(x is P { n: 1 })", "x is P { n: 1 }"))
        rejected = run("unparenthesized_pattern", "check", path)
        assert rejected[0] == 1 and "error[" in rejected[2], rejected
        for rel in ("tests/run/contract/trait_contract_repeated.and",
                    "tests/compile_fail/contract/trait_contracts.and"):
            evidence["inputs_sha256"][rel] = sha(ROOT/rel)
        for command in ("interp", "run"):
            exact(run("trait_contract_repeated_"+command, command,
                      ROOT/"tests/run/contract/trait_contract_repeated.and"), (0, "6\n", ""))
        status, stdout, stderr = run("trait_contracts_rejected", "check",
                                      ROOT/"tests/compile_fail/contract/trait_contracts.and")
        assert status == 1 and not stdout
        assert re.findall(r":(\d+:\d+): error\[(E\d+)\]", stderr) == [
            ("21:9", "E1104"), ("37:8", "E0200")], stderr
    if args.replay and shutil.which("lean") and shutil.which("rocq"):
        from foreign_calls import replay
        with tempfile.TemporaryDirectory() as work:
            old = Path.cwd()
            try:
                os.chdir(work)
                replay(graphs)
            finally:
                os.chdir(old)
        for graph in evidence["graphs"].values():
            graph["kernel"] = "caller_graph_replayed"
    doc = (ROOT/"docs/verification.md").read_text()
    row = json.loads(re.search(r'The refuted precondition has this row.*?```json\n(.*?)\n```', doc, re.S)[1])
    assert row["span"]["bytes"] == len("pay.charged(31, 30, 2)".encode()) == 22
    assert "%2F22.requires.1" in row["identity"] and row["id"].endswith(row["identity"])
    evidence["illustrative_span_bytes"] = 22
    out = json.dumps(evidence, indent=2, sort_keys=True) + "\n"
    if args.output:
        args.output.write_text(out)
    else:
        print(out, end="")
    if args.replay and any(g["kernel"] == "pending" for g in evidence["graphs"].values()):
        raise SystemExit("Kernel replay pending: pinned Rocq and Lean required")

if __name__ == "__main__":
    main()
