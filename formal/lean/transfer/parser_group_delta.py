"""Observe the three upstream parser-group lowering rules and carry pin evidence.

Never execute an illegal fixture, even when the source checker admits it.
A changed or newly emitted graph requires a fresh independent kernel replay;
a compiler verdict or census observation is not certification.
"""
import argparse
from collections import Counter
import concurrent.futures
import csv
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile

import ownership_pins as transfer

ROOT = transfer.ROOT
UPSTREAM = "5b78d002f8208c7157def5c1fd834406ffa0dc8f"
PREVIOUS = "2d50d64e972d863de84ed2693e639a58e94fa516"
# Independently computed from the test inputs (the big() string has 46
# ASCII bytes; "first" has five chars; "second" has six).
OUTPUTS = {
    "patterns_pj_t_and_arm_reads_then_wipes": "5 0 0\n",
    "patterns_pj_t_and_else_wipes": "0 0 0\n",
    "patterns_pj_t_and_arm_wipes_only": "3 0 0\n",
    "patterns_pj_t_decl_in_loop_write_last": "1 2 0\n",
    "patterns_pr_t_then_writes_after_last_use": "46 true\n",
    "patterns_pr_t_write_before_declaration": "46\n",
    "patterns_pr_t_declared_in_loop": "138\n",
    "views_pj_t_match_nested_else_returns": "5 1 0\n",
    "views_pj_t_match_other_arm_returns": "5 1 0\n",
    "views_pj_t_return_arm_then_loop": "0 1 0\n",
    "views_pj_t_return_arm_writes": "5 1 0\n",
    "views_pj_t_return_arm_writes_in_value": "5 0 0\n",
    "views_pj_t_owned_local_in_arm": "5 0 0\n",
    "views_pj_t_owned_local_returned": "5 0 0\n",
    "views_pj_t_owned_pattern_returned": "5 0 0\n",
    "views_pj_t_two_returns": "5 0 0\n",
    "views_pj_t_return_in_loop": "5 0 0\n",
    "views_pj_t_match_arm_return": "3 0 0\n",
    "views_pj_t_chars_then_return": "5 0 0\n",
    "views_pr_t_return_block_writes_owner": "46 7 true\n",
    "views_pr_t_nested_returns_write": "46 6 5\n",
    "views_pr_t_return_in_match_arm_writes": "46 5\n",
    "views_pr_t_two_views_return_writes": "92 5\n",
}


def require(condition, message):
    if not condition:
        raise ValueError(message)


def digest(value):
    return hashlib.sha256(value).hexdigest()


def run(exe, path, mode):
    return subprocess.run([exe, mode, "--error-format=short", path], cwd=ROOT,
                          capture_output=True, timeout=180)


def observation(exe, path, name, pin, func):
    c = run(exe, path, "check")
    require(c.returncode in (0, 1) and (c.returncode == 0 or b"error[" in c.stderr),
            (name, "source checking failed", c.returncode, c.stderr))
    checked = c.returncode == 0
    o = run(exe, path, "oc")
    if o.returncode == 0:
        verdicts = re.findall(rb"main_rows result after = (true|false)\.", o.stdout)
        require(len(verdicts) == 1, (name, "graph lacks verdict", o.stderr))
        verdict, sha = verdicts[0].decode(), digest(o.stdout)
    else:
        require(o.returncode == 3 and not o.stdout and o.stderr.startswith(b"not yet ported: "),
                (name, "graph failed", o.returncode, o.stderr))
        verdict, sha = "refused", "-"
    census, named = "-", None
    if func:
        f = run(exe, path, "oc-census")
        require(f.returncode == 0, (name, "census failed", f.stderr))
        matches = [line.split("\t") for line in f.stdout.decode().splitlines()
                   if line.startswith("CENSUS\t") and
                   len(line.split("\t")) > 4 and
                   line.split("\t")[4].endswith(":" + func)]
        require(matches, (name, "no named census", func))
        _, census, _, detail, key, kind = matches[0]
        require(census in ("valid", "refused", "rejected", "generic"), (name, census))
        named = dict(key=key, fate=census, detail=detail, kind=kind)
    row = dict(name=name, source_sha256=digest(path.read_bytes()), graph_sha256=sha,
               pin=pin, source_check=str(checked).lower(), oc=verdict, census=census,
               upstream=transfer.pins.classify(pin, checked, verdict, None if census == "-" else census))
    details = dict(source_diagnostic=c.stderr.decode(), graph_diagnostic=o.stderr.decode(),
                   named_census=named)
    return row, details


def runtime(exe, path, expected=None):
    p = run(exe, path, "interp")
    require(p.returncode == 0 and not p.stderr, (path.name, "interpreter", p.returncode, p.stderr))
    actual = p.stdout.decode()
    require(expected is None or actual == expected,
            (path.name, "interpreter expectation", expected, actual))
    return actual


def compare_one(row, old, exe, prior, outputs=OUTPUTS):
    name, source, pin, func = row
    expected = outputs.get(name)
    with tempfile.TemporaryDirectory(prefix="parser_pin_") as tmp:
        path = Path(tmp) / ("OgPin_" + name + ".and")
        path.write_text(source)
        new, details = observation(exe, path, name, pin, func)
        require(new["upstream"] != "mismatch", (name, new, details))
        require(not (new["oc"] == "true" and new["source_check"] != "true"), (name, new))
        if old:
            require(old["source_sha256"] == new["source_sha256"] and old["pin"] == pin,
                    (name, "unexpected source/expectation drift"))
            changes = {k: [old[k], new[k]] for k in new if old[k] != new[k]}
            new["scope"] = "changed_upstream" if changes else old["scope"]
            # Keep prior kernel replay provenance only for unchanged graph bytes.
            new["evidence"] = ("no_graph" if new["oc"] == "refused" else
                               old["evidence"] if old["graph_sha256"] == new["graph_sha256"]
                               else "not_replayed")
            if not changes:
                return new, None
            # Reobserve the changed prior row with the previous compiler to
            # distinguish real upstream delta from stale historical evidence.
            previous, before_details = observation(prior, path, name, pin, func)
            require(all(previous[k] == old[k] for k in previous),
                    (name, "prior ledger no longer reproduces", previous, old))
        else:
            changes = None
            new["scope"] = "new_upstream"
            new["evidence"] = "no_graph" if new["oc"] == "refused" else "not_replayed"
            previous, before_details = observation(prior, path, name, pin, func)
        evidence = dict(name=name, before=previous, after=new, changes=changes,
                        before_details=before_details, after_details=details)
        # Runtime tests only for specified legal programs.
        if pin.startswith("Legal") and new["source_check"] == "true":
            require(previous["source_check"] == "true", (name, "prior legal admission differs"))
            if expected is None:
                expected = transfer.PIN_CONTROLS.get(name, {}).get("interpreter_stdout",
                                                                  transfer.LEGAL_RUNTIME.get(name))
            if expected is None:
                expected = runtime(prior, path)
            else:
                runtime(prior, path, expected)
            evidence["interpreter_stdout"] = runtime(exe, path, expected)
        return new, evidence


def observe_pins(args, exe, previous, *, outputs=OUTPUTS,
                 upstream=UPSTREAM, prior_upstream=PREVIOUS):
    with args.prior_ledger.open() as f:
        reader = csv.DictReader(f, delimiter="\t")
        columns = reader.fieldnames
        old = {r["name"]: r for r in reader}
    rows = list(transfer.collect())
    all_names = {r[0] for r in rows}
    require(len(all_names) == len(rows) and set(old) <= all_names, "pin set lost rows")
    new_legal = {n for n, _, pin, _ in rows if n not in old and pin.startswith("Legal")}
    require(new_legal == set(outputs), ("unexpected new legal fixtures", new_legal))
    evidence, ledger = [], []
    with concurrent.futures.ThreadPoolExecutor(max_workers=args.jobs) as pool:
        for n, result in enumerate(pool.map(lambda r: compare_one(r, old.get(r[0]), exe, previous, outputs), rows), 1):
            after, details = result
            ledger.append(after)
            if details is not None:
                evidence.append(details)
            if n % 100 == 0:
                print("PINS", n, "/", len(rows), flush=True)
    # Preserve prior ledger order, appending the new pins in source order;
    # source-identified evidence does not depend on upstream table positions.
    by_name = {r["name"]: r for r in ledger}
    ordered = [by_name[n] for n in old] + [r for r in ledger if r["name"] not in old]
    with args.ledger.open("w") as f:
        writer = csv.DictWriter(f, columns, delimiter="\t", lineterminator="\n")
        writer.writeheader()
        writer.writerows(ordered)
    report = dict(upstream=upstream, previous=prior_upstream,
                  count=len(ledger), pin_counts=dict(Counter(r["upstream"] for r in ledger)),
                  new_count=sum(r["name"] not in old for r in ledger),
                  changed_count=sum(r["name"] in old for r in evidence),
                  named_count=sum(r["census"] != "-" for r in ledger),
                  evidence=evidence)
    args.evidence.write_text(json.dumps(report, indent=2) + "\n")
    print("PIN_SUMMARY", {k: v for k,v in report.items() if k != "evidence"}, flush=True)



# Input-only variants of upstream legal controls exercise the return arms
# that the original "first" input does not take. No illegal source is run.
PATH_CONTROLS = (
    ("views_pj_t_match_nested_else_returns", "long_else", "firsttext", "1 0 0\n"),
    ("views_pj_t_match_other_arm_returns", "other_match", None, "1 0 0\n"),
    ("views_pj_t_return_arm_then_loop", "early_return", "firsttext", "7 1 0\n"),
    ("views_pj_t_return_arm_writes", "early_write", "firsttext", "7 1 0\n"),
    ("views_pj_t_return_arm_writes_in_value", "return_expr", "firsttext", "1 0 0\n"),
    ("views_pj_t_owned_local_in_arm", "owned_local", "firsttext", "7 1 0\n"),
    ("views_pj_t_owned_local_returned", "owned_return", "firsttext", "9 1 0\n"),
    ("views_pj_t_owned_pattern_returned", "pattern_return", "firsttext", "9 1 0\n"),
    ("views_pj_t_two_returns", "first_return", "firsttext", "7 1 0\n"),
    ("views_pj_t_two_returns", "second_return", "firsttex", "8 1 0\n"),
    ("views_pj_t_return_in_loop", "loop_return_pending", "fizst", "7 1 0\n"),
    ("views_pj_t_match_arm_return", "fallthrough", "second", "6 0 0\n"),
    ("views_pj_t_chars_then_return", "unicode_chars", "fírst", "5 0 0\n"),
)


def path_sources():
    fixtures = {n: (src, pin, func) for n, src, pin, func in transfer.collect()}
    for name, variant, value, expected in PATH_CONTROLS:
        source, pin, func = fixtures[name]
        require(pin.startswith("Legal"), (name, "not legal"))
        old = 'Tk.Id("first".to_string())'
        replacement = 'Tk.End' if value is None else f'Tk.Id("{value}".to_string())'
        require(source.count(old) == 1, (name, "input marker changed"))
        modified = source.replace(old, replacement, 1)
        yield name, variant, value, expected, modified, pin, func


def path_controls(args, exe, prior):
    report = []
    for name, variant, value, expected, modified, pin, func in path_sources():
        with tempfile.TemporaryDirectory(prefix="parser_path_") as tmp:
            path = Path(tmp) / ("OgParserPath_" + variant + ".and")
            path.write_text(modified)
            before, before_details = observation(prior, path, name, pin, func)
            after, after_details = observation(exe, path, name, pin, func)
            require(before["source_check"] == after["source_check"] == "true",
                    (variant, "legal input refused by source checker"))
            require(after["upstream"] != "mismatch", (variant, after, after_details))
            require(runtime(prior, path, expected) == runtime(exe, path, expected),
                    (variant, "runtime changed"))
            report.append(dict(case=name, variant=variant, input=value, expected=expected,
                               before=before, after=after, before_details=before_details,
                               after_details=after_details,
                               evidence="no_graph" if after["oc"] == "refused" else "not_replayed"))
    args.path_evidence.write_text(json.dumps(report, indent=2) + "\n")
    print("PATH_CONTROLS", len(report), "legal interpreter checks")





def replay_path_controls(exe, jobs):
    # Use the existing fresh Rocq extraction and Lean kernel replay. A
    # legal pending false graph may itself replay while the source-level
    # obligation remains unresolved, so do not convert that to success.
    require(shutil.which("rocq") and shutil.which("lean"), "kernel replay unavailable")
    pending = set()
    cwd = Path.cwd()
    for _, variant, _, _, source, pin, func in path_sources():
        with tempfile.TemporaryDirectory(prefix="parser_path_replay_") as tmp:
            try:
                os.chdir(tmp)
                pending |= transfer.replay(exe, [("parser_path_" + variant, source, pin, func)], jobs)
            finally:
                os.chdir(cwd)
    if pending:
        raise SystemExit("Unresolved path expectations: " + ", ".join(sorted(pending)))



def marker_controls(args, exe, *, outputs=OUTPUTS, count=5, improved=()):
    evidence = []
    for name, src, pin, _ in transfer.collect():
        if name not in outputs:
            continue
        wanted = transfer.LOWERING_CONTROLS[name].get("graph_occurrences", {})
        if not wanted:
            continue
        require(pin == "Legal" or (name in improved and pin == "LegalPending"),
                (name, "marker control is not legal"))
        with tempfile.TemporaryDirectory(prefix="parser_markers_") as tmp:
            path = Path(tmp) / ("OgPin_" + name + ".and")
            path.write_text(src)
            c = run(exe, path, "check")
            require(c.returncode == 0, (name, "source check", c.stderr))
            graph = run(exe, path, "oc")
            require(graph.returncode == 0 and
                    re.findall(rb"main_rows result after = (true|false)\.", graph.stdout) == [b"true"],
                    (name, "missing true graph", graph.stderr))
            actual = {marker: graph.stdout.count(marker.encode()) for marker in wanted}
            require(actual == wanted, (name, actual, wanted))
            evidence.append(dict(case=name, source_sha256=digest(path.read_bytes()),
                                 graph_sha256=digest(graph.stdout), occurrences=actual,
                                 evidence="not_replayed"))
    require(len(evidence) == count, ("marker controls changed", len(evidence)))
    args.marker_evidence.write_text(json.dumps(evidence, indent=2) + "\n")
    print("MARKER_CONTROLS", len(evidence), "actual emitted graphs")



def census_rows(path):
    data = path.read_bytes()
    rows, summary = [], None
    for line in data.decode().splitlines():
        if line.startswith("CENSUS\t"):
            _, fate, num, detail, key, kind = line.split("\t")
            rows.append((key, kind, fate, detail, int(num)))
        elif line.startswith("oc-census:"):
            summary = line
    require(rows and summary and len({r[4] for r in rows}) == len(rows), "incomplete census")
    counts = Counter(r[:4] for r in rows)
    targets = [dict(key=r[0], kind=r[1], fate=r[2], detail=r[3], number=r[4])
               for r in rows if r[0].endswith((":Parser.jump", ":Parser.cfg_pred", ":Parser.member"))]
    require(len(targets) == 3, ("target count", targets))
    return counts, dict(sha256=digest(data), summary=summary, targets=targets)


def census_delta(args):
    old, before = census_rows(args.census_before)
    new, after = census_rows(args.census_after)
    def diff(a,b):
        return [dict(key=k[0], kind=k[1], fate=k[2], detail=k[3], count=n)
                for k,n in sorted((a-b).items())]
    removed, added = diff(old,new), diff(new,old)
    lost = [r for r in removed if r["fate"] == "valid" and r["detail"] == ""]
    # views_through moved modules verbatim (apart from visibility) in
    # this specific delta. Preserve the raw key-based loss and account
    # for the relocation only after checking the actual source and fate.
    old_src = subprocess.check_output(
        ["git", "show", PREVIOUS + ":compiler/src/oc_view.and"], cwd=ROOT)
    new_src = (ROOT / "compiler/src/oc_release.and").read_bytes()
    pattern = rb"(?m)^(?:pub )?(fn views_through\(.*?^})"
    a = re.search(pattern, old_src, re.S)
    b = re.search(pattern, new_src, re.S)
    require(a and b and a[1] == b[1], "views_through was not moved verbatim")
    previous_row = dict(key="u0:oc_view:views_through", kind="normal",
                        fate="valid", detail="", count=1)
    current_row = dict(key="u0:oc_release:views_through", kind="normal",
                       fate="valid", detail="", count=1)
    require(previous_row in lost and current_row in added, "relocation rows changed")
    unexplained = [r for r in lost if r != previous_row]
    report = dict(before=before, after=after, removed=removed, added=added,
                  closed_row_losses=lost,
                  relocated_closed=[dict(before=previous_row, after=current_row,
                                        body_sha256=digest(a[1]))],
                  unexplained_closed_row_losses=unexplained,
                  evidence="compiler_census_observation")
    args.census_evidence.write_text(json.dumps(report, indent=2) + "\n")
    print(before["summary"], after["summary"],
          "Unexplained closed-row losses", unexplained, sep="\n")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--before", type=Path)
    parser.add_argument("--prior-ledger", type=Path)
    parser.add_argument("--ledger", type=Path)
    parser.add_argument("--evidence", type=Path)
    parser.add_argument("--jobs", type=int, default=4)
    parser.add_argument("--path-evidence", type=Path)
    parser.add_argument("--replay-paths", action="store_true")
    parser.add_argument("--marker-evidence", type=Path)
    parser.add_argument("--census-before", type=Path)
    parser.add_argument("--census-after", type=Path)
    parser.add_argument("--census-evidence", type=Path)
    args = parser.parse_args()
    if args.census_before:
        census_delta(args)
    elif args.replay_paths:
        replay_path_controls(Path(os.environ["ANDC"]).resolve(strict=True), args.jobs)
    elif args.marker_evidence:
        marker_controls(args, Path(os.environ["ANDC"]).resolve(strict=True))
    elif args.path_evidence:
        path_controls(args, Path(os.environ["ANDC"]).resolve(strict=True),
                      args.before.resolve(strict=True))
    else:
        observe_pins(args, Path(os.environ["ANDC"]).resolve(strict=True),
                     args.before.resolve(strict=True))


if __name__ == "__main__":
    main()
