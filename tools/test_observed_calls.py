#!/usr/bin/env python3
"""Focused D030 CLI controls. Run from any directory with a stage1 binary."""

import json
from pathlib import Path
import subprocess
import sys
import tempfile


ROOT = Path(__file__).resolve().parents[1]
WITHDRAW = ROOT / "formal/cases/adequacy/withdraw.and"


def controls(compiler, tmp):
    evidence = tmp / "call.json"

    def run(source, *options):
        return subprocess.run(
            [compiler, "interp", "--error-format=short", *options, source],
            cwd=ROOT, capture_output=True, timeout=20, check=False,
        )

    def observe(source, target="charged", alternative="70", *options, output=evidence):
        alt = [] if alternative is None else ["--alternative", alternative]
        return run(source, "--observe", target, *alt, "-o", output, *options)

    def success(source, alternative="70"):
        normal = run(source)
        observed = observe(source, "charged", alternative)
        assert normal.returncode == observed.returncode == 0, (normal, observed)
        assert (normal.stdout, normal.stderr) == (observed.stdout, observed.stderr)
        report = json.loads(evidence.read_text())
        evidence.unlink()
        assert report["schema"] == "andlang-observed-calls-v1"
        return report["calls"]

    def program(name, body):
        path = tmp / f"{name}.and"
        path.write_text(body)
        return path

    [weak] = success(WITHDRAW)
    assert weak["args"] == [100, 30, 2] and weak["result"] == 68
    assert weak["alternative"] == 70 and weak["weak"] is True
    assert weak["requires_passed"] is True
    assert [(c["actual"], c["alternative"]) for c in weak["ensures"]] == [(True, True)]
    assert success(WITHDRAW, "68")[0]["weak"] is False
    actual_only = success(WITHDRAW, None)[0]
    assert actual_only["alternative"] is None and actual_only["weak"] is False

    exact = program("exact", """fn charged(balance: i64, withdrawal: i64, fee: i64) -> i64
    ensures balance >= 0
    ensures balance - withdrawal - fee == result
    ensures 0 <= fee && balance > result
{
    balance - withdrawal - fee
}
fn main() { println("{charged(100, 30, 2)}") }
""")
    [call] = success(exact)
    assert call["result"] == 68 and call["weak"] is False
    assert [(c["actual"], c["alternative"]) for c in call["ensures"]] == [
        (True, True), (True, False), (True, True),
    ]

    fallback = program("fallback", """fn charged(n: i64) -> i64
    ensures result >= 0
    ensures result == old(n)
{ n }
fn main() { println("{charged(68)}") }
""")
    assert run(fallback).returncode == 0
    refused = observe(fallback)
    assert refused.returncode == 4 and b"not extracted" in refused.stderr, refused
    assert not evidence.exists()

    risky = program("risky", """fn charged(n: i64) -> i64
    ensures n / (70 - result) >= 0
{ 68 }
fn main() { println("{charged(100)}") }
""")
    refused = observe(risky)
    assert refused.returncode == 4 and b"alternative" in refused.stderr, refused
    assert refused.stdout == run(risky).stdout and b"panicked at" not in refused.stderr
    assert not evidence.exists()

    for alt, extra in [("9223372036854775808", ()), ("70", ("--contracts=none",))]:
        out = observe(WITHDRAW, "charged", alt, *extra)
        assert out.returncode == 4 and not evidence.exists(), out

    bool_calls = program("bool_calls", """fn charged(n: bool) -> bool
    ensures n || result
{ true }
fn main() {
    println("{charged(true)} {charged(false)}")
}
""")
    cases = success(bool_calls, "false")
    assert [(c["args"], c["result"], c["weak"]) for c in cases] == [
        ([True], True, True), ([False], True, False),
    ]
    assert success(exact, "-9223372036854775808")[0]["alternative"] == -(2**63)

    prefix = """fn charged(n: i64) -> i64
    requires n > 0
    ensures result >= 0
{ n }
"""
    for name, body, status in [
        ("unseen", 'if env.args().len() > 1 { println("{charged(68)}") }', 4),
        ("panic", 'println("{charged(68)}")\npanic("guest stops here")', 101),
        ("precondition", 'println("{charged(0)}")', 101),
        ("exited", 'println("{charged(68)}")\nstd.process.exit(0)', 0),
        ("refused", 'println("{charged(68)}")\nunsafe { unmodeled() }', 3),
    ]:
        foreign = '\nextern "C" { fn unmodeled() }\n' if name == "refused" else ""
        if name == "unseen":
            foreign = "\nimport std.env\n"
        source = program(name, foreign + prefix + "fn main() {\n" + body + "\n}\n")
        normal, observed = run(source), observe(source)
        assert observed.returncode == status and not evidence.exists(), observed
        assert normal.stdout == observed.stdout
        if name != "unseen":
            assert (normal.returncode, normal.stderr) == (observed.returncode, observed.stderr)

    no_ensures = program("no_ensures", """fn charged(n: i64) -> i64 { n }
fn main() { println("{charged(68)}") }
""")
    out = observe(no_ensures)
    assert out.returncode == 4 and b"has no ensures" in out.stderr and not evidence.exists(), out

    package = tmp / "ambiguous"
    src = package / "src"
    src.mkdir(parents=True)
    (package / "andlang.toml").write_text(
        '[package]\nname = "ambiguous"\nversion = "0.1.0"\nedition = "2027"\n'
    )
    (src / "duplicate.and").write_text("pub " + prefix)
    (src / "main.and").write_text("import self.duplicate\n" + prefix + """fn main() {
    println("{charged(68)} {duplicate.charged(68)}")
}
""")
    ambiguous = package
    baseline = run(ambiguous)
    assert baseline.returncode == 0, baseline
    out = observe(ambiguous)
    assert out.returncode == 4 and b"ambiguous target" in out.stderr and not evidence.exists(), out

    original = exact.read_bytes()
    for occupied in [exact, evidence]:
        out = observe(exact, output=occupied)
        assert out.returncode == 4 and b"already exists" in out.stderr, out
        assert exact.read_bytes() == original
        if occupied == exact:
            evidence.write_text("stale evidence")
        else:
            assert evidence.read_text() == "stale evidence"
            evidence.unlink()
    evidence.symlink_to(tmp / "missing")
    out = observe(exact)
    assert out.returncode == 4 and evidence.is_symlink() and not evidence.exists(), out
    evidence.unlink()


if __name__ == "__main__":
    with tempfile.TemporaryDirectory(prefix="andlang-observed-calls-") as path:
        controls(Path(sys.argv[1]).resolve(), Path(path))
    print("observed call controls passed")
