# Game rules and the code that reads them

I share game rules and part of the screen that displays them in Godot.
Open these files to see how game data reaches the engine.
This folder is also a small Godot project: open it, press Play, and the 54 rules the agent wrote appear on screen.

![The sample running in Godot](sample-running.png)

| File | What it does |
|---|---|
| [The rule data](rules.json) | Holds 54 rule entries |
| [The rule-reading code](encyclopedia.gd) | Reads JSON (a text format for named data) and builds the entry list |
| [The data-writing instructions](../pipeline/run/sample-job/task.txt) | Tell an agent which rules to write |
| [The saved file comparison](../one-fix-start-to-end/run6/04-identical-blobs.txt) | Compares data in the saved work and build |
| [The build notes](../one-fix-start-to-end/run6/05-build-notes.md) | Describe the Rules & Encyclopedia buttons |
| [How to run the sample](HOW-TO-RUN.md) | Three steps to open this folder in Godot and press Play |

The shared data differs from the data in that comparison.
The original reader needs the full game's other screen code.
The [test with a visible game window](../one-fix-start-to-end/run6/05-windowed300.log) reports an error when the game quits.
