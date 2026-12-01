#!/usr/bin/env python3
"""Freeze the prompts and provenance for a paired repair trial without model calls."""

import argparse
import hashlib
import json
import subprocess
import tempfile
from pathlib import Path

from check_repair_pilot import MANIFEST, ROOT, repair_prompt, scoring_files_sha256, verify_case
from summarize_repair_pilot import MAX_ROUNDS


def unique_settings_object(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            raise ValueError(f"duplicate settings key: {key!r}")
        result[key] = value
    return result


def read_settings(path):
    return validate_settings(json.loads(path.read_bytes(), object_pairs_hook=unique_settings_object))


def validate_settings(settings):
    if not isinstance(settings, dict) or settings.keys() != {"provider", "model", "revision", "sampling"}:
        raise ValueError("settings must contain provider, model, revision, and sampling")
    for key in ("provider", "model", "revision"):
        if not isinstance(settings[key], str) or not settings[key].strip():
            raise ValueError(f"settings.{key} must be a nonempty string")
    if not isinstance(settings["sampling"], dict) or not settings["sampling"]:
        raise ValueError("settings.sampling must record the actual decoding settings")
    try:
        json.dumps(settings, allow_nan=False)
    except (TypeError, ValueError) as exc:
        raise ValueError("settings must be JSON-serializable and contain only finite numbers") from exc
    return settings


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
    revision = git_revision()
    manifest = MANIFEST.read_bytes()
    cases = json.loads(manifest)
    case_ids = [case["id"] for case in cases]
    if not case_ids or len(set(case_ids)) != len(case_ids):
        raise ValueError("repair manifest must have nonempty, unique case IDs")
    spec = (ROOT / "docs/spec/core/language.md").read_text(encoding="utf-8")
    compiler_hash = sha256(compiler.read_bytes())
    scoring_hashes = scoring_files_sha256()
    prompts = {"json": [], "short": []}
    with tempfile.TemporaryDirectory(prefix="andlang-repair-trial-") as tmp:
        for index, case in enumerate(cases):
            try:
                row = verify_case(compiler, case, Path(tmp).resolve() / str(index))
            except (ValueError, OSError, subprocess.TimeoutExpired) as exc:
                raise ValueError(f"{case['id']}: {exc}") from exc
            for arm, records in prompts.items():
                prompt = repair_prompt(
                    spec, row["filename"], row["source"], row["diagnostics"][arm], row.get("requirement")
                )
                records.append({"id": row["id"], "prompt": prompt})
    if git_revision() != revision or sha256(compiler.read_bytes()) != compiler_hash:
        raise ValueError("checkout or compiler changed during preflight")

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
        "compiler_sha256": compiler_hash,
        "scoring_files_sha256": scoring_hashes,
        "settings": settings,
        "max_rounds": MAX_ROUNDS,
        "case_ids": case_ids,
        "seed_error_codes": {case["id"]: case["error"]["code"] for case in cases},
        "prompt_files_sha256": {name: sha256(data) for name, data in payloads.items()},
    }
    output.mkdir()
    for name, data in payloads.items():
        (output / name).write_bytes(data)
    (output / "trial.json").write_text(json.dumps(trial, indent=2) + "\n", encoding="utf-8")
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
