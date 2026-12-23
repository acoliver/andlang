"""Exercise the new #216 service/window fixtures, not proof of source semantics.

Only emitted ownership graphs are eligible for independent kernel replay.
A true graph is not a numeric bounds/overflow theorem, and concrete provider
outputs do not establish provider contracts, cache eligibility or specialization
equivalence. Missing graphs and unavailable kernels receive no proof credit.
"""
import argparse
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

import angle_generics

ROOT = Path(__file__).resolve().parents[3]
PREVIOUS = "64fafeb841b24253921552b57ca0f31c03547455"
UPSTREAM = "13416283b67e20cc91424f33af8a020f74463c83"
INPUTS = {
    "formal/cases/services/README.md": "50b9c098b643d0942131d4ef922358f53097c79a00f7bd08356dfb48326aebec",
    "formal/cases/services/providers.and": "0d0d3cd73634827921f92168e356c00c9a775c76ab1aa7d0b306c5c8e9664509",
    "formal/cases/services/window.and": "84d43bd35b22bce308a750247ecfacb558eec5056b172f2a42d25b91ea8d9e72",
    "stage0/tests/formal_cases.rs": "3ee13b903e7ed5994ab50239d974739be00c9194719ec1d79e7d1523015efa6d",
}


def sha(data):
    return hashlib.sha256(data).hexdigest()


def require(ok, detail):
    if not ok:
        raise ValueError(detail)


def replace_once(src, old, new):
    require(src.count(old) == 1, ("fixture edit changed", old))
    return src.replace(old, new)


def provider_output(fee):
    return f"fee {fee}\nbefore 100\nat {100-fee}\nafter {100-fee}\nmissing true\nskipped 100\nindependent 101\n"


def run(compiler, path, mode, cache):
    env = dict(os.environ, ANDLANG_STD_DIR=str(ROOT / "stage0/std"),
               ANDLANG_RUNTIME_DIR=str(ROOT / "stage0/runtime"),
               ANDLANG_CACHE_DIR=str(cache))
    return subprocess.run([compiler, mode, "--error-format=short",
                           "--contracts=none", path], cwd=ROOT,
                          env=env, capture_output=True, timeout=180)


def output_check(result, expected, failure):
    require(result.returncode == (101 if failure else 0) and
            result.stdout.decode().replace("\r\n", "\n") == expected and
            (not failure or failure.encode() in result.stderr),
            (result.args, result.returncode, result.stdout, result.stderr))
    return dict(status=result.returncode, stdout=expected, expected_panic=failure)


def observe(compiler, before, work):
    for path, want in INPUTS.items():
        require(sha((ROOT / path).read_bytes()) == want, ("upstream input drift", path))
    providers = (ROOT / "formal/cases/services/providers.and").read_text()
    window = (ROOT / "formal/cases/services/window.and").read_text()
    body = replace_once(providers, "Some(amount + 1)", "Some(amount + 2)")
    fixture = replace_once(providers, "Memory { fee: 2 }", "Memory { fee: 5 }")
    two = replace_once(providers, "Offset { tick: 9 }", "Fixed { tick: 10 }")
    one = replace_once(two, "Empty { fee: 2 }", "Memory { fee: 2 }")
    overflow = replace_once(window, "usize.MAX - 1", "usize.MAX")
    endpoint = replace_once(window, "element(data[..], 1)", "element(data[..], 2)")
    report = dict(upstream=UPSTREAM, previous=PREVIOUS, inputs=INPUTS,
                  contracts="none", runtime=[], specialization=[], exports=[])

    # Same path and cache per upstream edit test; reset to base at the end.
    for engine in ("run", "interp"):
        for group, cases in (
            ("edits", [("base", providers, provider_output(3), None),
                       ("body", body, provider_output(4), None),
                       ("fixture", fixture, provider_output(6), None),
                       ("reverted", providers, provider_output(3), None)]),
            ("window", [("base", window, "window ok\n", None),
                        ("overflow", overflow, "", "attempt to add with overflow"),
                        ("endpoint", endpoint, "", "index out of bounds")])):
            directory = work / group
            directory.mkdir(exist_ok=True)
            path = directory / "sample.and"
            for name, src, expected, failure in cases:
                path.write_text(src)
                out = output_check(run(compiler, path, engine, directory / "cache"),
                                   expected, failure)
                report["runtime"].append(dict(engine=engine, group=group, name=name,
                                               source_sha256=sha(src.encode()), **out))

    # Compile-only specialization variants. Preserve both output-size data and
    # the upstream bounds, without treating a body count as a semantic proof.
    directory = work / "sizes"
    directory.mkdir()
    path = directory / "sample.and"
    for pairs, src in ((1, one), (2, two), (4, providers)):
        path.write_text(src)
        out = run(compiler, path, "emit-c", directory / "cache")
        require(out.returncode == 0, out.stderr)
        lines = out.stdout.decode().splitlines()
        count = lambda name: sum(name in line and line.endswith(" {") for line in lines)
        fees, debits = count("fee_for_g"), count("debit_g")
        require(1 <= fees <= min(pairs, 2) and 1 <= debits <= pairs, (pairs, fees, debits))
        report["specialization"].append(dict(pairs=pairs, fee_bodies=fees, debit_bodies=debits,
                                             c_bytes=len(out.stdout)))

    # Independently observe each distinct source (including the two compile-only
    # specializations). Numeric panic controls are not illegal ownership cases.
    graphs = []
    for name, src in (("provider_base", providers), ("provider_body", body),
                      ("provider_fixture", fixture), ("provider_one", one),
                      ("provider_two", two), ("window_base", window),
                      ("window_overflow", overflow), ("window_endpoint", endpoint)):
        path = work / ("Svc_" + name + ".and")
        path.write_text(src)
        row = dict(name=name, source_sha256=sha(src.encode()))
        for mode in ("core", "og", "oc"):
            out = run(compiler, path, mode, work / "export_cache")
            if before:
                old = run(before, path, mode, work / "prior_export_cache")
                require((out.returncode, out.stdout, out.stderr) ==
                        (old.returncode, old.stdout, old.stderr), ("export drift", name, mode))
            if mode == "core":
                require(out.returncode == 0 and out.stdout and not out.stderr, (name, out.stderr))
            elif out.returncode == 3:
                require(not out.stdout and b"not yet ported:" in out.stderr,
                        ("invalid refusal", name, mode, out.stderr))
            else:
                require(mode == "oc" and name.startswith("window_") and out.returncode == 0
                        and not out.stderr and b"main_rows result after = true." in out.stdout,
                        ("unexpected graph", name, mode, out.returncode, out.stderr))
                graphs.append((name, None, None, out.stdout))
            row[mode] = dict(status=out.returncode, sha256=sha(out.stdout) if out.stdout else None,
                             diagnostic=out.stderr.decode().strip())
        row["ownership_evidence"] = "pending_kernel" if row["oc"]["status"] == 0 else "no_graph"
        report["exports"].append(row)
    report["compared_prior_exports"] = bool(before)
    return report, graphs


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--before", type=Path, help="optional preceding native compiler")
    parser.add_argument("--evidence", type=Path, required=True)
    parser.add_argument("--replay", action="store_true", help="require independent graph kernel replay")
    args = parser.parse_args()
    compiler = Path(os.environ["ANDC"]).resolve(strict=True)
    before = args.before.resolve(strict=True) if args.before else None
    evidence = args.evidence.resolve()
    sys.setrecursionlimit(20000)
    with tempfile.TemporaryDirectory(prefix="services_delta_") as tmp:
        report, graphs = observe(compiler, before, Path(tmp))
        report["kernel_replay"] = "not_run"
        evidence.write_text(json.dumps(report, indent=2) + "\n")
        print("SERVICES", len(report["runtime"]), "runtime checks;",
              len(report["specialization"]), "specialization counts;",
              len(graphs), "ownership graphs,", len(report["exports"])-len(graphs),
              "graphless cases", flush=True)
        if args.replay:
            require(shutil.which("rocq") and shutil.which("lean"), "kernel replay unavailable")
            # Reuse the existing accepting-graph extraction and validator
            # kernel replay; its temporary OgAngle naming is immaterial.
            os.chdir(tmp)
            for graph in graphs:
                angle_generics.replay_graphs([graph])
            os.chdir(ROOT)
            for row in report["exports"]:
                if row["ownership_evidence"] == "pending_kernel":
                    row["ownership_evidence"] = "graph_replayed"
            report["kernel_replay"] = "passed"
            evidence.write_text(json.dumps(report, indent=2) + "\n")


if __name__ == "__main__":
    main()
