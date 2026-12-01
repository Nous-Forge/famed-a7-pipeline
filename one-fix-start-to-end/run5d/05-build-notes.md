# Build godot-v8f-trap-93efef05 · 2026-11-28

Folder: X:/FAMED/builds/pc/godot-v8f-trap-93efef05 (no zip). Start: play.bat or FAMED.exe. Log for faults: FAMED_console.exe.
This build is 0ad79a3f plus 2 fix branches. Older builds are kept. Notes for 0ad79a3f: build-notes-0ad79a3f.md.

## New in this build
- Crack arrow in 2.5D: marks the one empty tile next to the hero, same as 2D.
- Check pop-up in 2.5D: stays clear of the view buttons (2D/2.5D, Reset view, -, +), the hand card titles and the hero strip.
- Sleeper: red arrow and Z marks sit over the sleeper's own tile in 2.5D and 2D (no longer over Pathfinder or Lorekeeper).
- Flaps EDIT LAYOUT: a dropped pile moves to the nearest free slot; with no room it returns and says "No room here". No overlap.
- Undo: moving a trap tile can be undone. Field Adjust on an enemy or the party +2 stays blocked by rule; the UNDO tooltip names the reason. Waking a sleeping elite blocks undo.
- Artifact card: the grey "WAIT" ghost text is gone.

## Checks run
- Import twice, 200 frames without a window, 300 frames in a window: 0 script errors. Check pop-up placement sweep: 0 fails.
- Install test in a new folder: PASS, 0 bad log lines.

[... 20 lines cut ...]
