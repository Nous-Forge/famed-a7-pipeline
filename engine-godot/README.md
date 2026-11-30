# engine-godot: the engine link, from the real game

Two real files from FAMED. They show that Godot reads what an agent wrote, with no manual reformatting.

| File | What it is |
|---|---|
| `rules.json` | Written by an agent in Run 6-special (2026-11-29). The job it got is in `pipeline/run/sample-job/task.txt`. It holds the rules entries of the in-game Encyclopedia. |
| `encyclopedia.gd` | The game's Encyclopedia window script. It opens every `.json` file in the data folder (lines 82 to 84) and shows the entries. Nobody edits the agent's file by hand. |

The chain for this one job: `task.txt` (the order) -> agent writes `rules.json` on its own branch -> checks -> merge -> `encyclopedia.gd` loads it in the game.

The full game source stays private. These two files are a sample.
