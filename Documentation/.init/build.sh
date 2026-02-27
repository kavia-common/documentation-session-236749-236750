#!/usr/bin/env bash
set -euo pipefail
WORKSPACE="/tmp/kavia/workspace/code-generation/documentation-session-236749-236750/Documentation"
SRC="$WORKSPACE/source"
BUILD="$WORKSPACE/_build/html"
LOGDIR="$WORKSPACE/logs"
mkdir -p "$LOGDIR" "$BUILD"
# Use system sphinx-build (preinstalled). Ensure source exists
if [ ! -d "$SRC" ]; then
  echo "source missing; run scaffold" >&2
  exit 2
fi
# clean build dir
rm -rf "$BUILD" && mkdir -p "$BUILD"
# run sphinx-build
sphinx-build -b html "$SRC" "$BUILD"
exit 0
