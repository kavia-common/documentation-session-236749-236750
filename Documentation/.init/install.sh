#!/usr/bin/env bash
set -euo pipefail
# Install optional python packages into workspace venv per provided script
WORKSPACE="${WORKSPACE:-/tmp/kavia/workspace/code-generation/documentation-session-236749-236750/Documentation}"
cd "$WORKSPACE"
VENV_PIP="$WORKSPACE/.venv/bin/pip"
VENV_PY="$WORKSPACE/.venv/bin/python"
SPHINX_RTD_THEME_SPEC="${SPHINX_RTD_THEME_SPEC:-sphinx-rtd-theme==1.2.2}"
MYST_PARSER_SPEC="${MYST_PARSER_SPEC:-myst-parser==0.20.0}"
REQ_FILE="$WORKSPACE/requirements-dev.txt"
if [ ! -d "$WORKSPACE/.venv" ]; then
  python3 -m venv "$WORKSPACE/.venv"
fi
# upgrade pip quietly
"$VENV_PIP" install --quiet --upgrade pip >/dev/null 2>&1 || true
if [ -f "$WORKSPACE/ENABLE_RTD_THEME" ]; then
  if ! "$VENV_PY" - <<PY
import importlib.util, sys
sys.exit(0 if importlib.util.find_spec('sphinx_rtd_theme') else 1)
PY
  then
    "$VENV_PIP" install --quiet "$SPHINX_RTD_THEME_SPEC" || { echo "install sphinx-rtd-theme failed" >&2; exit 7; }
  fi
fi
if [ -f "$WORKSPACE/ENABLE_MARKDOWN_REQUESTED" ]; then
  if ! "$VENV_PY" - <<PY
import importlib.util, sys
sys.exit(0 if importlib.util.find_spec('myst_parser') else 1)
PY
  then
    "$VENV_PIP" install --quiet "$MYST_PARSER_SPEC" || { echo "install myst-parser failed" >&2; exit 8; }
  fi
fi
"$VENV_PIP" freeze --local > "$REQ_FILE" || true
chmod 0644 "$REQ_FILE" || true
"$VENV_PY" - <<PY
import importlib.util
print('sphinx_rtd_theme=', bool(importlib.util.find_spec('sphinx_rtd_theme')))
print('myst_parser=', bool(importlib.util.find_spec('myst_parser')))
PY
exit 0
