[... 53 lines cut ...]

| Method | Since | Rule | Owner's words | File | Do differently |
|---|---|---|---|---|---|
| Merge train | 11-23 22:58 | Up to 10 branches per train. One full suite and one start test. A breaking branch leaves, the rest enter. Record checks refuse no merge. | "one 5,000 pass check for all those 10 branches" (11-24 01:48) | `R/docs/studio/rules/RUN-5B-MERGE-TRAIN-RULE-2026-11-23.md` | Merge first, check after. |
| One gate run `--keep ALL` | 11-26 | The whole test set in one 25-min run (PIE-780). It replaced 4 runs of 25 min. | none | `W/.../2026-11-26_run-5c-c-end/FACTS.md` | Use one run. |
| Valid gate log | 11-26 | A log is valid only with `CHECK|` lines and the result JSON. "50 PASS 0 FAIL" counts scripts, not checks. | none | Reporter handoff MUST-KEEP 5 | Count checks. |
| 0-checks fault: line endings | 11-26 | `run_tests.gd` got Windows line endings. The list did not load and runs counted 0 checks. Fix `78988fc8`. A guard `*.gd text eol=lf` is not added yet. | none | FACTS.md; Terra note `M/rule-studio-source-lf-endings.md` is about `source.html` only | Write LF endings. |
| Engine for tests: Godot 4.5.1 | 11-26 | Tests: `C:/Tools/godot/4.5.1/4.5.1-retained/bin/Godot_v4.5.1-stable_win64_console.exe`. Builds use Godot 4.5. | none | Reporter handoff MUST-KEEP 5 | Use that exe. |
| Build is a folder, never a zip | 11-27 15:03 | Folder with `play.bat`. A zip goes to `X:\_limbo`. The zip step is still in the build tool. | "why are you creating the build and the zip?" (11-27 15:03) | `M/feedback-build-folder-only-no-zip.md` | Say "folder only, no zip". |
| Build for the owner needs the lab synced | 11-26 | Only when `game/godot/addons/slot_lab/SYNCED_FROM.txt` names the newest lab commit. | none | Reporter handoff MUST-KEEP 6 | Check the file first. |
| Builds stay until the owner picks | 11-27 | Keep builds in `X:/FAMED/builds/pc`. He picks first and last (`build-picks-DATE.txt`). | "the owner clears them himself" (11-23) | `M/feedback-owner-checkpoints-cadence.md`, `W/tools/close-out/README.md` | Move no build. |
| Owner checkpoints | 11-23 | A frozen PC build each 3 rows or 3 hours. Production never waits. | "10 rows or 12 hours is a lot" | `M/feedback-owner-checkpoints-cadence.md` | Make the build, write his notes as numbered tickets. |
| Tonight's rules 11-23 | 11-23 | "Understood as" line before coding; v8D reference only `e36f498`; screen PASS on the newest build. | none | `R/docs/studio/rules/TONIGHT-RULES-2026-11-23.md` (rule 6, "only the owner's word closes a process", is replaced, see group 7) | Read the file. |
[... 52 lines cut ...]
