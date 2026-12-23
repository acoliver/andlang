#!/bin/sh
# Only the isolated research branch uses this runner. It never updates git.
set -eu
cd "$(dirname "$0")/.."
case "${1:-all}" in
  inventory)
    # Needs a full clone: the file list comes from git ls-files, and the
    # retirement checks read history.
    python3 -B formal/port.py
    python3 -B formal/test_port.py
    python3 -B formal/test_coverage.py
    python3 -B formal/test_coverage_audits.py
    python3 -B formal/test_coverage_links.py
    python3 -B formal/port_coverage.py --check
    ;;
  lean)
    sh formal/lean/check.sh
    sh formal/lean/negative.sh
    ;;
  solver)
    : "${ANDC:?use the absolute path to the compiler built from the merged checkout}"
    case "$ANDC" in /*) ;; *) echo "ANDC must be absolute" >&2; exit 2;; esac
    sh formal/z3/check.sh
    python3 -B formal/z3/debit.py
    python3 -B formal/z3/test_byte_is.py
    python3 -B formal/z3/byte_is.py "$ANDC"
    python3 -B formal/z3/bytes_at.py "$ANDC"
    ;;
  pins)
    : "${ANDC:?use the absolute path to the compiler built from the merged checkout}"
    shift
    python3 -B formal/lean/transfer/ownership_pins.py --jobs "${JOBS:-4}" "$@"
    ;;
  angle)
    : "${ANDC:?use the absolute path to the compiler built from the merged checkout}"
    shift
    python3 -B formal/lean/transfer/angle_generics.py "$@"
    ;;
  angle-package)
    : "${ANDC:?use the absolute path to the compiler built from the merged checkout}"
    shift
    python3 -B formal/lean/transfer/angle_package_delta.py "$@"
    ;;
  std-angle)
    : "${ANDC:?use the absolute path to the compiler built from the merged checkout}"
    shift
    python3 -B formal/lean/transfer/std_angle_preview.py "$@"
    ;;
  foreign)
    : "${ANDC:?use the absolute path to the compiler built from the merged checkout}"
    shift
    python3 -B formal/lean/transfer/foreign_calls.py "$@"
    ;;
  blockers)
    : "${ANDC:?use the absolute path to the compiler built from the merged checkout}"
    shift
    python3 -B formal/lean/transfer/census_blockers.py "$@"
    ;;
  host)
    : "${ANDC:?use the absolute path to the compiler built from the merged checkout}"
    shift
    python3 -B formal/lean/transfer/host_bindings.py "$@"
    ;;
  compare)
    # Also support a fresh checkout with no generated Lean sources.
    (cd formal/lean
      if command -v sha256sum >/dev/null; then
        sha256sum -c inputs.sha256
      else
        shasum -a 256 -c inputs.sha256
      fi
      lean --run Port.lean)
    make -C formal -j"${JOBS:-4}" dev
    sh formal/lean/cross.sh
    python3 -B formal/lean/transfer/test_suite.py
    python3 -B formal/lean/transfer/examples.py
    python3 -B formal/lean/transfer/check.py --jobs "${JOBS:-4}" --batch-size "${REPLAY_BATCH_SIZE:-12}"
    if [ -n "${ANDC:-}" ]; then
      python3 -B formal/lean/transfer/long_blocks.py
      python3 -B formal/lean/transfer/scoped_parameters.py
      python3 -B formal/lean/transfer/ownership_mir.py --jobs "${JOBS:-4}" --batch-size "${REPLAY_BATCH_SIZE:-12}"
      python3 -B formal/lean/transfer/foreign_calls.py
    fi
    ;;
  all)
    : "${ANDC:?use the absolute path to the compiler built from the merged checkout}"
    sh formal/verify-conversion.sh inventory
    sh formal/verify-conversion.sh lean
    sh formal/verify-conversion.sh solver
    sh formal/verify-conversion.sh compare
    echo 'Conversion checks passed for the implemented scope. See port.py --pending.'
    ;;
  *) echo 'usage: sh formal/verify-conversion.sh [all|inventory|lean|solver|compare|pins|angle|angle-package|std-angle|foreign|blockers|host]' >&2; exit 2;;
esac
