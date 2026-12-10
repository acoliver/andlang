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


def projected_controls(compiler, tmp):
    source = tmp / "receiver.and"
    evidence = tmp / "receiver.json"
    prefix = """scoped struct Window { padding: bool, contents: str }
impl Window {
    fn inspect(self, i: usize, b: u8) -> bool
"""

    def run(*args):
        return subprocess.run([compiler, "interp", "--error-format=short", *args, source], cwd=ROOT,
                              capture_output=True, timeout=20, check=False)

    def observe(*args):
        return run("--observe", "Window.inspect", "-o", evidence, *args)

    source.write_text(prefix + r'''
    ensures result == (i < self.contents.len() && self.contents.byte_at(i) == b)
    { i < self.contents.len() && self.contents.byte_at(i) == b }
}
fn main() {
    const s = Window { padding: false, contents: "é\0" }
    println("{s.inspect(1, 169)} {s.inspect(usize.MAX, 255)}")
}
''')
    actual = observe("--alternative", "false")
    assert actual.returncode == 0 and actual.stdout == b"true false\n", actual
    report = json.loads(evidence.read_text())
    evidence.unlink()
    assert report["arguments"][0]["field"] == "contents"
    assert report["texts"] == ["c3a900"]
    assert [row["args"] for row in report["calls"]] == [[0, "1", "169"], [0, str(2**64 - 1), "255"]]
    actual = observe()
    assert actual.returncode == 0, actual
    rows = json.loads(evidence.read_text())["calls"]
    assert all(row["alternative"] is None and row["ensures"][0]["alternative"] is None
               and row["weak"] is False for row in rows)
    evidence.unlink()

    source.write_text(prefix + """
    ensures result || self.contents.byte_at(i) == b
    { true }
}
fn main() {
    const s = Window { padding: false, contents: "X" }
    println("{s.inspect(0, 88)} {s.inspect(1, 88)}")
}
""")
    normal = run()
    stopped = observe("--alternative", "false")
    assert normal.returncode == 0 and stopped.returncode == 4, (normal, stopped)
    assert normal.stdout == stopped.stdout and b"alternative evaluation stopped" in stopped.stderr, stopped
    assert b"panicked at" not in stopped.stderr and not evidence.exists()

    source.write_text(prefix + """
    ensures result == (i < self.contents.len() && self.contents.byte_at(i) == b)
    ensures result || old(b) == b
    { i < self.contents.len() && self.contents.byte_at(i) == b }
}
fn main() {
    const s = Window { padding: false, contents: "X" }
    println("{s.inspect(0, 88)}")
}
""")
    assert run().returncode == 0
    unsupported = observe("--alternative", "false")
    assert unsupported.returncode == 4 and b"not extracted" in unsupported.stderr, unsupported
    assert not evidence.exists()


def projected(compiler, stage0, tmp):
    source = tmp / "lexer-input.and"
    data = b"/**/ /"  # No newline: the final slash probes exactly at EOF.
    source.write_bytes(data)

    def run(exe, *args):
        return subprocess.run(
            [exe, *args], cwd=ROOT, capture_output=True, timeout=180, check=False,
        )

    expected = run(stage0, "lex", source)
    assert expected.returncode == 0, expected
    command = ["interp", "--error-format=short"]
    guest = ["compiler", "--", "lex", source]
    normal = run(compiler, *command, *guest)
    assert (normal.returncode, normal.stdout, normal.stderr) == (0, expected.stdout, expected.stderr), normal
    evidence = tmp / "projected.json"

    def observe(target, *opts):
        return run(compiler, *command, "--observe", target, *opts, "-o", evidence, *guest)

    observed = observe("Lexer.byte_is", "--alternative", "false")
    assert (observed.returncode, observed.stdout, observed.stderr) == (0, expected.stdout, expected.stderr), observed
    report = json.loads(evidence.read_text())
    evidence.unlink()
    assert report["schema"] == "andlang-observed-projected-calls-v1"
    assert report["function"] == "Lexer.byte_is"
    assert report["arguments"] == [
        {"abi": 0, "kind": "receiver_field", "field": "src", "type": "str"},
        {"abi": 1, "kind": "scalar", "type": "usize"},
        {"abi": 2, "kind": "scalar", "type": "u8"},
    ]
    assert [bytes.fromhex(text) for text in report["texts"]] == [data]
    # From the branch order of stage0's skip_trivia/block_comment. Stage0
    # makes byte_at probes rather than calling the self-hosted method.
    probes = [(1, ord("/")), (1, ord("*")), (3, ord("/")), (6, ord("/")), (6, ord("*"))]
    assert len(report["calls"]) == len(probes)
    for row, (i, b) in zip(report["calls"], probes):
        actual = i < len(data) and data[i] == b
        assert row == {
            "args": [0, str(i), str(b)], "requires_passed": True,
            "result": actual, "alternative": False, "weak": False,
            "ensures": [{"index": 0, "actual": True, "alternative": not actual}],
        }, row

    unsupported = observe("Lexer.bytes_at", "--alternative", "false")
    assert unsupported.returncode == 4 and b"observation error:" in unsupported.stderr, unsupported
    assert not evidence.exists()
    evidence.write_text("already here")
    occupied = observe("Lexer.byte_is", "--alternative", "false")
    assert occupied.returncode == 4 and b"already exists" in occupied.stderr, occupied
    assert evidence.read_text() == "already here"


if __name__ == "__main__":
    with tempfile.TemporaryDirectory(prefix="andlang-observed-calls-") as path:
        controls(Path(sys.argv[1]).resolve(), Path(path))
        projected_controls(Path(sys.argv[1]).resolve(), Path(path))
        if len(sys.argv) > 2:
            projected(Path(sys.argv[1]).resolve(), Path(sys.argv[2]).resolve(), Path(path))
    print("observed call controls passed")
