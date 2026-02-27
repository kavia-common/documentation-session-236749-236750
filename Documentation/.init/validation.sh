#!/usr/bin/env bash
set -euo pipefail
WORKSPACE="/tmp/kavia/workspace/code-generation/documentation-session-236749-236750/Documentation"
LOGDIR="$WORKSPACE/logs"
mkdir -p "$LOGDIR"
BUILD_HTML="$WORKSPACE/_build/html"
INDEX_HTML="$BUILD_HTML/index.html"
# build and capture logs
if ! "$WORKSPACE/build.sh" >"$LOGDIR/build.log" 2>&1; then
  echo "build failed; see $LOGDIR/build.log" >&2
  head -n 200 "$LOGDIR/build.log" >&2 || true
  exit 10
fi
# basic artifact checks
if [ ! -f "$INDEX_HTML" ] || [ $(wc -c < "$INDEX_HTML" || echo 0) -lt 100 ]; then
  echo "validation failed: index.html missing or too small" >&2
  head -n 200 "$LOGDIR/build.log" >&2 || true
  exit 11
fi
# start server
"$WORKSPACE/start.sh" || { echo "start failed; see $LOGDIR/sphinx_http.log" >&2; cat "$LOGDIR/sphinx_http.log" >&2 || true; exit 12; }
# wait up to 15s for service
OK=0
for i in $(seq 1 15); do
  if curl -sSf --max-time 2 http://127.0.0.1:8000/ >/dev/null 2>&1; then
    OK=1; break
  fi
  sleep 1
done
if [ "$OK" -ne 1 ]; then
  echo "validation failed: server did not respond" >&2
  echo "-- build log --" >&2; head -n 200 "$LOGDIR/build.log" >&2 || true
  echo "-- http log --" >&2; head -n 200 "$LOGDIR/sphinx_http.log" >&2 || true
  "$WORKSPACE/stop.sh" || true
  exit 13
fi
# fetch and parse title using Python to be robust
TITLE=$(python3 - <<'PY' || true
import sys, urllib.request
try:
    with urllib.request.urlopen('http://127.0.0.1:8000/', timeout=5) as r:
        html = r.read().decode('utf-8', 'ignore')
    from html.parser import HTMLParser
    class TParser(HTMLParser):
        def __init__(self):
            super().__init__(); self.in_title=False; self.title=''
        def handle_starttag(self, tag, attrs):
            if tag.lower()=='title': self.in_title=True
        def handle_endtag(self, tag):
            if tag.lower()=='title': self.in_title=False
        def handle_data(self, data):
            if self.in_title: self.title += data
    p=TParser(); p.feed(html); print(p.title.strip())
except Exception:
    sys.exit(2)
PY
)
if [ -z "${TITLE:-}" ]; then
  # fallback: grep for project name
  if ! curl -sSf --max-time 2 http://127.0.0.1:8000/ | grep -qi 'Documentation'; then
    echo "validation failed: content does not mention 'Documentation'" >&2
    "$WORKSPACE/stop.sh" || true
    exit 14
  fi
else
  echo "$TITLE" | grep -qi 'Documentation' >/dev/null 2>&1 || { echo "validation failed: title does not mention project" >&2; "$WORKSPACE/stop.sh" || true; exit 15; }
fi
# gather evidence (size)
wc -c < "$INDEX_HTML" || true
# stop server
"$WORKSPACE/stop.sh"
exit 0
