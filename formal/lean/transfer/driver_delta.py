"""Focused observations for d93fd88d, not historical proof backfill."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[3]
HERE = Path(__file__).resolve().parent
UPSTREAM = "d93fd88dc6cd1de5b10a98eaf0e5f13de940ed8e"
PINS = {
    ".github/workflows/docs.yml": "17c9abd1245bea9fe9c7ce332663b4e6fc5af261",
    ".github/workflows/stage0.yml": "2e9ea7f8f2ccf396156ee677b4faf4d327972288",
    "compiler/src/angle_rewrite.and": "0108cc5a3496c9fed8d9f5091f9c8cf0d2322c88",
    "compiler/src/check_main.and": "d1c0a09cf7326b603cefa470b7ff35e390e31bb2",
    "compiler/src/check_ops.and": "1eeefa12741935b7f6a088fcca85c3f486fec5ca",
    "compiler/src/const_values.and": "c8b1e9b7e280681e38c2dbfed1a4010f5722e9d2",
    "compiler/src/driver.and": "b7da0e8e2e3f1f7013c410cb6e5afde3f5c5479c",
    "compiler/src/facts.and": "43f7ffc3e2752d5fda75639d6c516f7a28f803d6",
    "compiler/src/interp_main.and": "f930c54127b0e42aefd83cd8e53f960d1111ad78",
    "compiler/src/loader.and": "1c3b0e7d4cb1ee1b58fb1b03d988691bf62d8782",
    "compiler/src/main.and": "f256035aaeaa48aa56e7ce49b4621f4cc3572001",
    "compiler/src/timings.and": "07ef046f435d2598ec4124870b38c42515c05f7e",
    "docs/design/tooling.md": "54879e5f05589a7e97d55496b0681dfbf8123e46",
    "docs/evals/compile-speed.md": "af90e65ce6fb2b3fb647a119cacbea6f66f509c1",
    "runtime/andlang_rt.h": "62ef16480e638f77d16ecc04cf31acb3191abecd",
    "stage0/tests/conformance.rs": "994765bb373fdece962a985518b2651190d49f83",
    "stage0/tests/diagnostics.rs": "57f8d7646e4537e8258643255cbd4632f866ea8c",
    "stage0/tests/fixtures/compiler.rs": "8134b2bd9ac771ec121b5d0cb3af26846fe530f4",
    "stage0/tests/formal_cases.rs": "d1a28e7210bf7a1e944e4d9c3e7ecd6a91891a5c",
    "stage0/tests/interpreter/scalar_clauses.rs": "1fc47bcbda0826db82639f4cdd412d7cc3760cf2",
    "stage0/tests/library_packages.rs": "5f32ceac7341aebb5d24333ae2a960015f27462e",
    "stage0/tests/module_parity.rs": "2340b58ab7d92296520efe0e345ca0856f8e180d",
    "stage0/tests/provider_deps.rs": "035623ad869acd7e9550e878c0413b4bab439f2c",
    "stage0/tests/self_host.rs": "d716cbb7c1101d28d07ccd5e3dee915e51086bc8",
    "stage0/tests/tooling.rs": "0141410a525d79f544d10d30042b4265a1912a08",
    "stage0/tests/tooling/stages.rs": "7f389757c7c314de659f4adbdc97e2f5d9db29bb",
    "tools/check_doc_examples.py": "8313eb80432681a6a06540cf9de4dde57e8bd886"
}

def blob(data):
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()

def require_pins():
    for path, want in PINS.items():
        got = blob((ROOT / path).read_bytes())
        if got != want:
            raise ValueError(f"upstream pin mismatch: {path}: {got} != {want}")
    print(f"Exact {UPSTREAM} delta: {len(PINS)} inputs checked")

def run(args, cwd, env=None, timeout=180):
    return subprocess.run([str(x) for x in args], cwd=cwd, env=env,
                          capture_output=True, timeout=timeout)

def require(result):
    if result.returncode:
        raise RuntimeError(f"{result.args}: status={result.returncode}\n"
                           f"{result.stdout!r}\n{result.stderr!r}")
    return result.stdout

def lean_check(tmp):
    version = require(run(["lean","--version"], tmp)).decode()
    if not version.startswith("Lean (version 4.10.0,"):
        raise ValueError(f"Lean 4.10.0 required: {version}")
    source = (HERE/"DriverDelta.lean").read_text()
    if re.search(r"\b(?:axiom|unsafe|partial|sorry|admit)\b", source):
        raise ValueError("source-level proof escape")
    for name in ("DriverDelta.lean","DriverDeltaStatements.lean","DriverDeltaReplay.lean"):
        shutil.copyfile(HERE/name,tmp/name)
    (tmp/"Wrong.lean").write_text(
        'import DriverDelta\nopen DriverDelta\n'
        'example (id : Nat) : resolveConst (some id) "None" (some id) = .noneVariant id :=\n'
        '  declared_shadows id "None" (some id)\n')
    env = dict(os.environ, LEAN_PATH=str(tmp))
    def lean(*args):
        return run(["lean","-DwarningAsError=true",*args],tmp,env)
    require(lean("-o","DriverDelta.olean","DriverDelta.lean"))
    require(lean("DriverDeltaStatements.lean"))
    print(require(lean("--run","DriverDeltaReplay.lean")).decode(),end="")
    wrong = lean("Wrong.lean")
    if wrong.returncode != 1 or b"type mismatch" not in wrong.stdout+wrong.stderr:
        raise ValueError(f"shadow-precedence negative control did not fail by type mismatch: {wrong}")
    print("Frozen statements and shadow-precedence negative control passed.")

def upstream_sources():
    # Take the actual Rust test's generated sources, not a rewritten example.
    conform = (ROOT/"stage0/tests/conformance.rs").read_text()
    diag = (ROOT/"stage0/tests/diagnostics.rs").read_text()
    section = conform.split("fn static_none_uses_the_declared_option_type()",1)[1]
    source, = re.findall(r'let source = r#"(.*?)"#;',section,re.S)
    receiver, = re.findall(r'scratch\("receiver\.and", r#"(.*?)"#\)',diag,re.S)
    paths, = re.findall(r'"paths\.and",\s*r#"(.*?)"#',diag,re.S)
    return source,receiver,paths

def runtime_check(tmp, compiler):
    env = dict(os.environ, ANDLANG_STD_DIR=str(ROOT/"std"),
               ANDLANG_RUNTIME_DIR=str(ROOT/"runtime"),
               ANDLANG_CACHE_DIR=str(tmp/"cache"))
    findings = {}
    blockers = []
    def observe(key, args, extra=None):
        result = run([compiler,*args],ROOT,env if extra is None else dict(env,**extra))
        findings[key] = {"status":result.returncode,"stdout_sha256":hashlib.sha256(result.stdout).hexdigest(),
                         "stdout":result.stdout.decode("utf-8","replace")[:1200],
                         "stderr":result.stderr.decode("utf-8","replace")}
        return result
    def outcome(r):
        return r.returncode,r.stdout,r.stderr
    def expect(key, condition):
        if not condition:
            blockers.append(key)
        print(("MATCH " if condition else "PENDING ")+key,flush=True)
    def source(name, body):
        p = tmp/name
        p.write_text(body)
        return p
    def stage_observation(key, r, names, status, stdout=None, diagnostic=None):
        rows = []
        messages = []
        seen_timing = False
        for line in r.stderr.splitlines():
            if line.startswith(b"timing "):
                seen_timing = True
                match = re.fullmatch(rb"timing ([a-z-]+) ([0-9]+) ns", line)
                if not match or int(match[2]) > 2**64-1:
                    return expect(key,False)
                rows.append(match[1].decode())
            else:
                if seen_timing:
                    return expect(key,False)
                messages.append(line)
        expect(key,r.returncode==status and rows==names and
               (stdout is None or r.stdout==stdout) and
               (not messages if diagnostic is None else diagnostic(b"\n".join(messages))))
    valid, receiver, paths = upstream_sources()
    none = source("static-none.and",valid)
    typo = source("static-none-typo.and",valid.replace("None","Nnoe",1))
    recv = source("receiver.and",receiver)
    qualified = source("paths.and",paths)
    for key, path, want in (("static-none",none,b"true\n"),("paths",qualified,b"a/b 1 2\n")):
        c=observe(key+"-check",["check","--error-format=short",path])
        expect(key+"-check",outcome(c)==(0,b"",b""))
        core=observe(key+"-core",["core","--error-format=short",path])
        expect(key+"-core",core.returncode==0 and bool(core.stdout) and not core.stderr)
        for engine in ("interp","run"):
            r=observe(key+"-"+engine,[engine,"--error-format=short",path])
            expect(key+"-"+engine,outcome(r)==(0,want,b""))
    bad=observe("none-typo",["check","--error-format=short",typo])
    expect("none-typo",bad.returncode==1 and not bad.stdout and
           re.fullmatch(rb".+:1:18: error\[E0305\]: unknown name \x60Nnoe\x60(?: \([^\n]*\))?\n",bad.stderr) is not None)
    bad=observe("receiver",["check","--format=json",recv])
    try:
        j=json.loads(bad.stderr)
        exact=(j["code"]=="E0305" and j["message"]=="unknown name \x60missing\x60" and
               j["span"]=={"start":22,"end":29,"line":1,"column":23} and
               len(bad.stderr.splitlines())==1)
    except (ValueError,KeyError,TypeError):
        exact=False
    expect("receiver",bad.returncode==1 and not bad.stdout and exact)

    hello="tests/run/hello.and"
    unknown="tests/compile_fail/unknown_function.and"
    front=["load","lex","parse","expand","check","flow","borrow"]
    no_cc={"CC":"andlang-driver-delta-no-such-cc","ANDLANG_CACHE_DIR":str(tmp/"no-codegen-cache")}
    r=observe("timed-check",["check","--timings",hello],no_cc)
    stage_observation("timed-check",r,front,0,b"")
    expect("check-no-codegen-cache",not (tmp/"no-codegen-cache").exists())
    r=observe("timed-emit",["emit-c","--timings",hello])
    stage_observation("timed-emit",r,front+["emit-c"],0)
    expect("emit-c-nonempty",bool(r.stdout))
    normal=observe("untimed-emit",["emit-c",hello])
    expect("timing-preserves-emitted-c",outcome(normal)==(0,r.stdout,b""))
    timed_run=observe("timed-run",["run","--timings",hello])
    stage_observation("timed-run",timed_run,front+["emit-c","build-executable"],0,b"Hello, world!\n")
    normal_run=observe("untimed-run",["run",hello])
    expect("untimed-run",outcome(normal_run)==(0,b"Hello, world!\n",b""))
    interp=observe("hello-interpreter",["interp",hello])
    expect("hello-interpreter",outcome(interp)==(0,b"Hello, world!\n",b""))
    quiet=observe("untimed-check",["check",hello])
    expect("untimed-check",outcome(quiet)==(0,b"",b""))
    r=observe("syntax-only",["check","--syntax-only","--timings",unknown])
    stage_observation("syntax-only",r,["load","lex","parse"],0,b"")
    r=observe("lex-failure",["check","--timings","tests/compile_fail/unterminated_string.and"])
    stage_observation("lex-failure",r,["load","lex"],1,b"",lambda d:bool(d))
    for key,args,msg in (
        ("wrong-command",["run","--syntax-only",hello],b"\x60--syntax-only\x60 applies to check, not \x60run\x60"),
        ("wrong-timing",["ir","--timings",hello],b"\x60--timings\x60 applies to check, emit-c, build, run and compiled tests"),
        ("json-conflict",["check","--format=json","--timings",hello],b"cannot combine \x60--timings\x60 with JSON diagnostics")):
        r=observe(key,args)
        expect(key,r.returncode==2 and not r.stdout and msg in r.stderr and b"\ntiming " not in r.stderr)

    app=tmp/"app"
    (app/"src").mkdir(parents=True)
    (app/"andlang.toml").write_text('[package]\nname = "app"\nversion = "0.1.0"\nedition = "2027"\n')
    (app/"src/main.and").write_text('import self.util\n\nfn main() {\n    println("{util.one()}")\n}\n')
    util=app/"src/util.and"
    util.write_text("pub fn one() -> i32 { 1 }\n")
    r=observe("package-check",["check","--timings",app])
    stage_observation("package-check",r,["load-manifests","load-package","expand","check","flow","borrow"],0,b"")
    util.write_text('pub fn one() -> i32 { "no" }\n')
    r=observe("package-type-error",["check",app])
    expect("package-type-error",r.returncode==1 and not r.stdout and bool(r.stderr))
    r=observe("package-syntax-only",["check","--syntax-only","--timings",app])
    stage_observation("package-syntax-only",r,["load-manifests","load-package"],0,b"")
    util.write_text("pub fn one( {\n")
    r=observe("package-syntax-error",["check","--syntax-only","--error-format=short",app])
    expect("package-syntax-error",r.returncode==1 and not r.stdout and r.stderr.startswith(b"src/util.and:1:"))
    print(json.dumps({"upstream":UPSTREAM,"compiler_sha256":hashlib.sha256(compiler.read_bytes()).hexdigest(),
                      "cases":findings,"blockers":blockers},indent=2))
    if blockers:
        raise SystemExit(1)

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--lean",action="store_true")
    p.add_argument("--compiler",type=Path)
    args=p.parse_args()
    require_pins()
    upstream_sources()
    with tempfile.TemporaryDirectory(prefix="driver-delta-") as work:
        if args.lean:
            lean_check(Path(work))
        if args.compiler:
            runtime_check(Path(work),args.compiler.resolve(strict=True))

if __name__=="__main__":
    main()
