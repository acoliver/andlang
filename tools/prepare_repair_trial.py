#!/usr/bin/env python3
"""Freeze the prompts and provenance for a paired repair trial without model calls."""

import argparse
import hashlib
import json
import subprocess
import tempfile
from contextlib import ExitStack
from pathlib import Path

from check_repair_pilot import (
    MANIFEST, ROOT, load_cases, load_unambiguous_json, new_output_file, repair_prompt, scoring_files_sha256,
    resolve_source_fixture, validate_settings, verify_case,
)
from summarize_repair_pilot import MAX_ROUNDS


def read_settings(path):
    try:
        text = path.read_bytes().decode("utf-8")
    except UnicodeDecodeError as exc:
        raise ValueError(f"{path}: settings must be UTF-8 JSON") from exc
    return validate_settings(load_unambiguous_json(text))


def git_revision():
    def git(*args):
        return subprocess.run(
            ["git", "-C", ROOT, *args], check=True, capture_output=True, text=True
        ).stdout

    if git("status", "--porcelain", "--untracked-files=no", "--ignore-submodules=none"):
        raise ValueError("commit tracked changes before preparing a trial")
    return git("rev-parse", "HEAD").strip()


def sha256(data):
    return hashlib.sha256(data).hexdigest()


def prepare(compiler, settings, output):
    validate_settings(settings)
    if output.exists() or output.is_symlink():
        raise FileExistsError(f"trial output already exists: {output}")
    revision = git_revision()
    manifest = MANIFEST.read_bytes()
    cases = load_cases(manifest)
    case_ids = [case["id"] for case in cases]
    fixtures = {}
    for case in cases:
        source_path = case.get("source")
        try:
            path = resolve_source_fixture(ROOT, source_path)
            if source_path not in fixtures:
                fixtures[source_path] = (path, sha256(path.read_bytes()))
        except (ValueError, OSError) as exc:
            raise ValueError(f"{case['id']}: {exc}") from exc
    spec_path = ROOT / "docs/spec/core/language.md"
    spec_bytes = spec_path.read_bytes()
    spec = spec_bytes.decode("utf-8").replace("\r\n", "\n").replace("\r", "\n")
    compiler_hash = sha256(compiler.read_bytes())
    scoring_hashes = scoring_files_sha256()
    prompts = {"json": [], "short": []}
    with tempfile.TemporaryDirectory(prefix="andlang-repair-trial-") as tmp:
        for index, case in enumerate(cases):
            try:
                row = verify_case(
                    compiler, case, Path(tmp).resolve() / str(index),
                    expected_fixture=fixtures[case["source"]], expected_compiler_digest=compiler_hash,
                )
            except (ValueError, OSError, subprocess.TimeoutExpired) as exc:
                raise ValueError(f"{case['id']}: {exc}") from exc
            for arm, records in prompts.items():
                prompt = repair_prompt(
                    spec, row["filename"], row["source"], row["diagnostics"][arm], row.get("requirement")
                )
                records.append({"id": row["id"], "prompt": prompt})
    if git_revision() != revision or sha256(compiler.read_bytes()) != compiler_hash:
        raise ValueError("checkout or compiler changed during preflight")

    if MANIFEST.read_bytes() != manifest:
        raise ValueError("corpus manifest changed during preflight")
    if spec_path.read_bytes() != spec_bytes:
        raise ValueError("language reference changed during preflight")

    for source_path, (path, digest) in fixtures.items():
        if resolve_source_fixture(ROOT, source_path) != path or sha256(path.read_bytes()) != digest:
            raise ValueError(f"{source_path}: source fixture changed during trial preparation")

    if scoring_files_sha256() != scoring_hashes:
        raise ValueError("scoring tools changed during preflight")

    payloads = {
        f"{arm}-prompts.jsonl": "".join(json.dumps(row) + "\n" for row in records).encode("utf-8")
        for arm, records in prompts.items()
    }
    trial = {
        "version": 1,
        "corpus_revision": revision,
        "manifest_sha256": sha256(manifest),
        "language_reference_sha256": sha256(spec_bytes),
        "source_fixture_sha256_by_case": {case["id"]: fixtures[case["source"]][1] for case in cases},
        "compiler_sha256": compiler_hash,
        "scoring_files_sha256": scoring_hashes,
        "settings": settings,
        "max_rounds": MAX_ROUNDS,
        "case_ids": case_ids,
        "seed_error_codes": {case["id"]: case["error"]["code"] for case in cases},
        "prompt_files_sha256": {name: sha256(data) for name, data in payloads.items()},
    }
    payloads["trial.json"] = (json.dumps(trial, indent=2) + "\n").encode("utf-8")
    output.mkdir()
    with ExitStack() as rollback:
        rollback.callback(output.rmdir)
        for name, data in payloads.items():
            path = output / name
            with new_output_file(path, "xb") as stream:
                stream.write(data)
            rollback.callback(path.unlink, missing_ok=True)
        rollback.pop_all()
    return len(cases)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--stage0", type=Path, required=True, help="built andlang executable")
    parser.add_argument("--settings", type=Path, required=True, help="non-secret JSON model and sampling settings")
    parser.add_argument("--output", type=Path, required=True, help="new directory for the trial files")
    args = parser.parse_args()
    try:
        count = prepare(args.stage0.resolve(), read_settings(args.settings), args.output)
    except (ValueError, OSError, subprocess.CalledProcessError) as exc:
        parser.exit(1, f"cannot prepare trial: {exc}\n")
    print(f"Prepared {count} paired cases in {args.output} (no model run)")


if __name__ == "__main__":
    main()
