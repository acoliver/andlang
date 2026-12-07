#!/bin/sh
# Build the Pong executable next to this script.
# Usage: ./build.sh   (then ./pong)
set -e
cd "$(dirname "$0")"
ANDLANG="${ANDLANG:-../../target/debug/andlang}"
"$ANDLANG" build . -o pong
echo "built: $(pwd)/pong"
