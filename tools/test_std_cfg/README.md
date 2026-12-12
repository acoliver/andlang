# test_std_cfg

Andlang replacement for `tools/test_std_cfg.py` (issue #100 step 3).

## Status

The Python original remains as the control; both must produce the same output.
The Andlang version is verified to compile (`andlang check` and `andlang emit-c`
both pass). The runtime differential comparison against the Python version is
deferred to CI, where the binary can be executed.

## Purpose

Checks imported and implicit std sources under `andlang test` with both
compilers (stage0 and self-hosted). For each of the `env` and `list` std
modules, it:

1. Creates a temporary directory and copies the compiler sources.
2. Appends probe functions to the std file (testing `@cfg(test)`,
   `@cfg(debug_assertions)`, and `@cfg(target_os = ...)`).
3. Builds with cargo.
4. Writes an app that imports the std module and tests the probe functions.
5. Runs both compilers in debug and release modes, checking and testing.
6. Restores the original std file.

## Build and run

```sh
andlang build tools/test_std_cfg -o test_std_cfg
./test_std_cfg <self_hosted_compiler>
```

The `<self_hosted_compiler>` argument is the path to the self-hosted compiler
built from this checkout (typically `target/debug/andlang` after building
`compiler/`).

## Why not regex

Andlang's std has no regex, so string patterns are parsed by hand. This tool
does not need regex; it builds strings with `push_str` and compares with
`starts_with`, `ends_with`, and `==`.

## Known limitations

- The `process.Command` API in stage0 does not have a `cwd` method, so the tool
  assumes the caller has set up the environment correctly. In production, this
  would be improved with a shell wrapper or by adjusting paths.
- The temporary directory is not cleaned up automatically (Andlang's std has no
  `remove_dir_all`). The tool prints the directory path at the end.
- Integer-to-string conversion is manual (only handles 1 and 2). In production,
  this would use a proper formatting function.
