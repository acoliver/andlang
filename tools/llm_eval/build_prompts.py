#!/usr/bin/env python3
"""Builds the HumanEval prompts and tests for the LLM eval
(docs/evals/llm.md) in Andlang and in Rust, with MultiPL-E's own driver:
its Rust translator, and ours for Andlang (humaneval_to_andlang.py).

    python3 tools/llm_eval/build_prompts.py --multipl-e DIR --out DIR

DIR is a checkout of https://github.com/nuprl/MultiPL-E (the results
record its commit). Prompts use MultiPL-E's defaults for its published
datasets: doctests transformed and Python terms reworded. Writes
humaneval-and.jsonl and humaneval-rs.jsonl (name, language, prompt,
tests, stop_tokens) and prints which problems each language skipped.

MultiPL-E's license forbids using its contents as training data; the
generated files are for evaluation only and are not committed.
"""

import argparse
import contextlib
import io
import json
import os
import pathlib
import subprocess
import sys

HERE = pathlib.Path(__file__).resolve().parent


def build(gt, translator, lang, originals):
    out, skipped = [], []
    for num, path in sorted(gt.list_originals(originals).items()):
        log = io.StringIO()
        with contextlib.redirect_stdout(log):
            try:
                r = gt.translate_prompt_and_tests(path, translator, "transform", "reworded")
            except Exception as e:  # a problem the translator cannot express
                print(e)
                r = None
        name = path.stem
        if r is None:
            reason = log.getvalue().strip().splitlines()
            skipped.append((name, reason[-1] if reason else "not translated"))
            continue
        prompt, tests = r
        out.append({"name": name, "language": lang, "prompt": prompt, "tests": tests,
                    "stop_tokens": gt.get_stop_from_translator(translator)})
    return out, skipped


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--multipl-e", required=True, type=pathlib.Path)
    ap.add_argument("--out", required=True, type=pathlib.Path)
    ap.add_argument("--originals", default="originals-with-cleaned-doctests")
    args = ap.parse_args()
    builder = (args.multipl_e / "dataset_builder").resolve()
    sys.path[:0] = [str(builder), str(HERE)]
    out = args.out.resolve()
    # MultiPL-E's driver reads terms.csv and the originals relative to its
    # own directory.
    os.chdir(builder)
    import warnings
    warnings.filterwarnings("ignore", category=SyntaxWarning)
    import generic_translator as gt
    import humaneval_to_rs
    import humaneval_to_andlang
    # Python's vocabulary in the docstrings, reworded for Andlang (the
    # columns of MultiPL-E's terms.csv: array, list, tuple, dictionary,
    # None, True, False).
    gt.lang_dict["and"] = {"Python": "Andlang", "py": "and", "array": "List", "list": "List",
                           "tuple": "tuple", "dictionary": "Map", "None": "None", "True": "true",
                           "False": "false"}
    commit = subprocess.run(["git", "-C", str(args.multipl_e), "rev-parse", "--short", "HEAD"],
                            capture_output=True, text=True).stdout.strip()
    out.mkdir(parents=True, exist_ok=True)
    for lang, translator in [("and", humaneval_to_andlang.Translator()), ("rs", humaneval_to_rs.Translator())]:
        problems, skipped = build(gt, translator, lang, args.originals)
        with open(out / f"humaneval-{lang}.jsonl", "w") as f:
            for p in problems:
                f.write(json.dumps(p) + "\n")
        print(f"{lang}: {len(problems)} problems, {len(skipped)} skipped (MultiPL-E {commit})")
        for name, why in skipped:
            print(f"  skipped {name}: {why}")


if __name__ == "__main__":
    main()
