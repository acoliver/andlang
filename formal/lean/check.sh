#!/bin/sh
# No prover downloads or model calls here. Lake must be installed for the pin.
set -eu
cd "$(dirname "$0")"
case "$(lean --version)" in
  "Lean (version 4.10.0,"*) ;;
  *) echo "Run with the pinned lean-toolchain. Review the replay API before changing versions." >&2; exit 1 ;;
esac
if command -v sha256sum >/dev/null; then
  sha256sum -c inputs.sha256
else
  shasum -a 256 -c inputs.sha256
fi
if [ -n "${ANDC:-}" ]; then
  case "$ANDC" in /*) ;; *) echo "Use an absolute ANDC path" >&2; exit 1;; esac
  (
    cd ../..
    python3 formal/pilot/export_byte_is.py "$ANDC" --check formal/pilot/ByteIsCore.v
    python3 formal/pilot/export_same_bytes.py "$ANDC" --check formal/pilot/SameBytesCore.v
    python3 formal/pilot/export_bytes_at.py "$ANDC" --check formal/pilot/BytesAtCore.v
    python3 formal/pilot/observed_calls.py "$ANDC" --check
    echo "Compiler exports and observed calls refreshed in temporary storage and compared."
  )
else
  echo 'Snapshot only. Set ANDC to check the compiler and interpreter.'
fi
lean --run Port.lean
test "$(grep -c '^theorem ' Pilot/Observed.lean)" -eq 60
lake build
lake env lean --run Replay.lean
