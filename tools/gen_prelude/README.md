# gen_prelude (Andlang)

Andlang replacement for `tools/gen_prelude.py` (issue #100 step 4).
Generates `stage0/std/primitives.and`, `tuple_cmp.and` and
`tuple_clone_fmt_hash.and`. The Python original stays as the control
until the two agree byte for byte in CI.

## Use

From the repository root:

```sh
./target/release/andlang build --release tools/gen_prelude -o /tmp/gen_prelude
/tmp/gen_prelude            # rewrite the three files
/tmp/gen_prelude --check    # exit 1, stderr lists stale names; writes nothing
```

`--check` compares each generated file with what is on disk and reports
`stage0/std/<name> is out of date; run tools/gen_prelude.py` on stderr,
exiting 1 if any differ, matching the Python control's behavior.

## Control comparison

The Python tool resolves its output directory relative to the script
(`Path(__file__).parent.parent / "stage0" / "std"`); this tool uses the
current directory. Both are run from the repository root in CI, so the
paths agree there. Verified:

- all three generated files byte-identical to the checked-in files;
- `--check` exits 0 on fresh output;
- `--check` exits 1 and names exactly the stale file(s) on stderr,
  for each of the three files made stale individually.

## Why not regex

The Python version builds output with `str.format` templates. The
Andlang version builds it with `String.push_str` fragments and emits
quote characters with `push((34 as! u8) as char)`, because a `"` cannot
be nested inside a string literal and `{`/`}` in generated code must be
doubled to survive interpolation.

## Known limitations

- The generated `char` Default uses `'\\0'`, emitted as the four
  characters `'\`, `0`, `'` — matching the Python control byte for byte.
- Path resolution is cwd-relative (see Control comparison).
