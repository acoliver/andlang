# Pong in Andlang

A console Pong game: you (left paddle, up/down arrows) vs the computer
(right paddle). First to 2 points wins. The ball moves at human speed;
the AI is beatable but hard.

## Files

- `src/main.and` - the game, in Andlang.
- `src/term.and` - the terminal layer, also in Andlang: raw mode,
  non-blocking key reads, window size, sleep, and terminal restore on
  exit. Andlang has no terminal or timing stdlib, so this module talks to
  libc directly through `extern "C"` FFI. There is no C in this package.

## Build and run

This is an Andlang package (`andlang.toml` + `src/`):

```sh
./build.sh   # or: andlang build . -o pong
./pong
```

No C compiler, no static library, no `LIBRARY_PATH` juggling.

## Controls

- Up arrow / Down arrow: move your paddle.
- `q` or Ctrl-C: quit.

The game resizes with the terminal window mid-play. It needs at least
42x15 characters; smaller terminals get a message and exit.

## One difference from the old C-shim version

The C shim restored the terminal from an `atexit` handler, which ran even
when the program crashed. Andlang has no mutable globals and no atexit, so
`src/main.and` restores the terminal with `defer` instead. A panic (exit
code 101) skips `defer` and leaves the terminal in raw mode; if that
happens, run `reset` or `stty sane` to recover. Normal exits and `q`
restore the terminal cleanly.

## How the AI works

The AI predicts where the ball will land, adds a persistent error (so a
wrong estimate stays wrong for the rally), reacts with a delay, moves
slower than you, and occasionally misreads completely. Aim away from
where it thinks the ball will land and it cannot catch up.
