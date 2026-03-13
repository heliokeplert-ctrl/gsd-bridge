#!/bin/bash
# GSD Bridge Helper — run gsd-tools.cjs with project CWD
# Usage: gsd-exec.sh <command> [args...] [--cwd /path/to/project]

GSD_TOOLS="$HOME/.claude/get-shit-done/bin/gsd-tools.cjs"

if [ ! -f "$GSD_TOOLS" ]; then
    echo "ERROR: GSD not installed. Run: npx get-shit-done-cc@latest"
    exit 1
fi

node "$GSD_TOOLS" "$@"
