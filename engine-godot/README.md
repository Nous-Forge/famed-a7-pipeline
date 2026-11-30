# engine-godot: the engine side of the pipeline

This folder shows the last step of the pipeline: the game engine reads the file the agents made, with no manual reformatting.

| File | What it does |
|---|---|
| `main.gd` | The Godot scene script. At start it reads the pipeline's content file with `JSON.parse_string` (line 21) and builds the fight from it: crew, cards, enemy. |
| `combat_adapter.gd` | The combat rules in Godot. It takes that data (cards, energy, enemy moves) and runs the rounds. |

Honest note: these two scripts come from my Assignment 4 combat laboratory, where this engine link was first built. They read version 1 of the content file (`content.v1.json`). The sample in `sample-output/` is version 2, a later output of the same pipeline. The full game today uses the same idea at a larger scale: agents write Godot scripts, scenes and data files on a branch, and Godot imports them as they are.
