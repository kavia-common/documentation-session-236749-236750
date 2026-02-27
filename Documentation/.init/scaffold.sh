#!/usr/bin/env bash
set -euo pipefail
WORKSPACE="/tmp/kavia/workspace/code-generation/documentation-session-236749-236750/Documentation"
mkdir -p "$WORKSPACE"
# create minimal sphinx source if not present
SRC="$WORKSPACE/source"
mkdir -p "$SRC"
CONF="$SRC/conf.py"
INDEX_RST="$SRC/index.rst"
INTRO_RST="$SRC/intro.rst"
if [ ! -f "$CONF" ]; then
  cat > "$CONF" <<'PY'
project = 'Documentation'
version = '0.1'
master_doc = 'index'
html_static_path = ['_static']
PY
fi
if [ ! -f "$INDEX_RST" ]; then
  cat > "$INDEX_RST" <<'RST'
Documentation
=============

.. toctree::
   :maxdepth: 2

   intro

RST
fi
if [ ! -f "$INTRO_RST" ]; then
  cat > "$INTRO_RST" <<'RST'
Introduction
============

Welcome to the Documentation project.

RST
fi
# helper dirs
mkdir -p "$WORKSPACE/_build/html" "$WORKSPACE/logs" "$WORKSPACE/_static"
# build.sh, start.sh, stop.sh created by other scripts as needed
exit 0
