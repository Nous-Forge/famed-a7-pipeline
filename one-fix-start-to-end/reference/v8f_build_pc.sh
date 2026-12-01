#!/bin/sh
# v8f PC build, folder only (owner rule: no zip in builds/pc until the owner says).
# Use: sh v8f_build_pc.sh [TEMP]   TEMP = any word: build to %TEMP% only (dry run), no copy to builds/pc.
# Steps: package_pc.py on the godot-v8f worktree into a temp FAMED_BUILDS folder (it makes its own
# zip there for its install test), then copy only the folder to X:/FAMED/builds/pc and add release notes.
set -e
WT=X:/FAMED_worktrees/godot-v8f
CHAIN=X:/FAMED/studio/v8f-chain
DEST=X:/FAMED/builds/pc
TIP=$(git -C $WT rev-parse --short HEAD)
[ "$(git -C $WT rev-parse --abbrev-ref HEAD)" = godot-v8f ] || { echo "REFUSED: worktree not on godot-v8f"; exit 1; }
[ -z "$(git -C $WT status --porcelain --untracked-files=no)" ] || { echo "REFUSED: tracked changes in $WT"; exit 1; }
NAME=godot-v8f-$TIP
[ -n "$1" ] && NAME=$NAME-dryrun
TMP=$(cygpath -m "${TEMP:-/tmp}")/famed_v8f_build_$(date +%H%M%S)
mkdir -p "$TMP"
[ -e "$DEST/$NAME" ] && { echo "REFUSED: $DEST/$NAME exists"; exit 1; }
echo "BUILD $NAME from $TIP into $TMP"
cd $WT/game/godot
FAMED_BUILDS="$TMP" python -I -B package_pc.py "$NAME"
[ -n "$1" ] && { echo "DRYRUN OK $TMP/$NAME"; exit 0; }
cp -r "$TMP/$NAME" "$DEST/$NAME"
cp "$CHAIN/v8f-release-notes.md" "$DEST/$NAME/RELEASE-NOTES.md"
sed -i "s/^Build: .*/Build: $NAME (commit $TIP)/" "$DEST/$NAME/RELEASE-NOTES.md"
# OFF owner 02:09 (no milestone moves until session wrap): python -I -B "$CHAIN/keep_current_pc.py" "$(dirname "$DEST")" "$NAME"
echo "BUILT $DEST/$NAME (folder only, no zip)"
ls "$DEST/$NAME"
# Owner 11-24 13:12: long alarm sound when a new build is ready to test (about 30 s).
# Foreground so no helper outlives the build run.
powershell.exe -NoProfile -Command "\$p=New-Object Media.SoundPlayer 'C:\Windows\Media\Alarm01.wav'; 1..6 | % { \$p.PlaySync() }" >/dev/null 2>&1
