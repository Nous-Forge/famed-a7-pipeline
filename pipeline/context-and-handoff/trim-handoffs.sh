#!/bin/sh
# Usage: sh tools/trim-handoffs.sh ROLE [FILE]   (example: studio-manager)
# Keeps the newest 2 docs/studio/HANDOFF-ROLE-*.md files. Moves older ones to
# docs/studio/handoff-archive/ROLE/ with git mv. Nothing is deleted. Own role only.
role="$1"
[ -z "$role" ] && { echo "need ROLE"; exit 1; }
cd "$(git rev-parse --show-toplevel)" || exit 1
dest="docs/studio/handoff-archive/$role"
mkdir -p "$dest"
ls docs/studio/HANDOFF-"$role"-2*.md 2>/dev/null | sort | head -n -2 | while read -r f; do
  git mv "$f" "$dest/" 2>/dev/null || mv "$f" "$dest/"
  echo "moved $f"
done
# Fixed-name handoff (owner 2026-11-23): save a dated snapshot of the live file before you trim it. Nothing is deleted.
# Usage: sh tools/trim-handoffs.sh ROLE [FILE]. Give FILE when your live file is not docs/studio/HANDOFF-ROLE.md (worktree or another name).
live="${2:-docs/studio/HANDOFF-$role.md}"
if [ -f "$live" ]; then
  ftop=$(git -C "$(dirname "$live")" rev-parse --show-toplevel 2>/dev/null || pwd)
  mkdir -p "$ftop/docs/studio/handoff-archive/$role"
  snap="$ftop/docs/studio/handoff-archive/$role/HANDOFF-$role-$(TZ=PST8PDT,M3.2.0,M11.1.0 date +%Y-%m-%d-%H%M).md"
  [ -f "$snap" ] || { cp "$live" "$snap" && echo "snapshot $snap"; }
else echo "live file not found: $live (give FILE as the second argument)"; fi
