# Lox test suite

`test/` is the test suite of Robert Nystrom's *Crafting Interpreters*
(https://github.com/munificent/craftinginterpreters, commit
4a840f70f69c6ddd17cfef4f6964f8e1bcd8c3d4), unchanged, under the MIT license
in `LICENSE`. `stage0/tests/lox.rs` runs it against `lox_interpreter` with
the book's own rules for jlox (`tool/bin/test.dart`): every test except the
chapter-specific `scanning` and `expressions` directories, the benchmarks,
NaN equality (`number/nan_equality.lox`, skipped for jlox) and the clox
limits in `limit/` that jlox does not have.
