#!/usr/bin/env bash
set -euo pipefail
WORKSPACE="/tmp/kavia/workspace/code-generation/documentation-session-236749-236750/Documentation"
BUILD_HTML="$WORKSPACE/_build/html"
LOGDIR="$WORKSPACE/logs"
PIDFILE="$WORKSPACE/.sphinx_http.pid"
HTTPLOG="$LOGDIR/sphinx_http.log"
mkdir -p "$LOGDIR"
if [ ! -d "$BUILD_HTML" ]; then
  echo "build html dir missing: $BUILD_HTML" >&2
  exit 2
fi
# start simple http.server on 8000 in background, record pid and cmdline
cd "$BUILD_HTML"
# ensure previous pid is cleaned
if [ -f "$PIDFILE" ]; then
  OLDPID=$(cat "$PIDFILE" || true)
  if [ -n "$OLDPID" ] && ps -p "$OLDPID" >/dev/null 2>&1; then
    echo "server already running (pid $OLDPID)" >&2
    exit 0
  else
    rm -f "$PIDFILE"
  fi
fi
# start server
nohup python3 -m http.server 8000 >"$HTTPLOG" 2>&1 &
PID=$!
# verify process launched
sleep 0.2
if ! ps -p "$PID" >/dev/null 2>&1; then
  echo "failed to start http.server; see $HTTPLOG" >&2
  exit 3
fi
echo "$PID" > "$PIDFILE"
# record exact cmdline
tr "$PID" "\n" < /dev/null >/dev/null 2>&1 || true
# store cmdline for verification
ps -p "$PID" -o args= > "$WORKSPACE/.sphinx_http.cmdline" || true
exit 0
