#!/usr/bin/env bash
set -euo pipefail
WORKSPACE="/tmp/kavia/workspace/code-generation/documentation-session-236749-236750/Documentation"
SRC="$WORKSPACE/source"
BUILD="$WORKSPACE/_build/html"
LOGDIR="$WORKSPACE/logs"
mkdir -p "$LOGDIR"
# clean and run sphinx-build with warnings-as-errors
rm -rf "$BUILD" && mkdir -p "$BUILD"
sphinx-build -b html -W "$SRC" "$BUILD" >"$LOGDIR/docs_test.log" 2>&1 || { echo "sphinx test build failed; see $LOGDIR/docs_test.log" >&2; exit 3; }
exit 0
