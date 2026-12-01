# My earlier class sample run check

I ran these checks offline. I used Node.js (a program that runs JavaScript), Python (a program that runs Python code), and Godot (the game engine). An exit code is the number a program returns when it stops. Zero usually means it finished, but Godot can print an error and still return zero.

I run the commands below from the `earlier-assignments/` folder. I did not call an AI service. A dry run checks inputs without asking a service to write code. The source comparison uses CSV (a table stored as text). The data files use JSON (a text format for named values and lists).

| Sample | How to run it (the exact command) | What it prints | State |
|---|---|---|---|
| A4 generation and repair | `node a4-content-pipeline/run-pipeline.v2.cjs` | A new output folder. I checked that it made three content files and a record showing one rejected claim and three accepted claims after repair. | runs |
| A4 builder | `node a4-content-pipeline/build-content.v2.cjs` | A missing module error. | cannot run here and why: I cannot include the found boss input because it contains personal folder paths. |
| A4 source comparison | `node a4-content-pipeline/audit-sources.v2.cjs` | A missing module error. | cannot run here and why: I cannot include the found source list because it contains personal folder paths. |
| A4 shared logic | `node a4-content-pipeline/pipeline.v2.js` and `node a4-content-pipeline/pipeline.js` | Nothing. I also checked a full four-character combat round below. | runs |
| A4 later data sample | `node -e "const assert=require('assert/strict'),P=require('./a4-content-pipeline/pipeline.v2.js'),d=require('./a4-sample-output/content.v2.json');assert.deepEqual(P.validate(d),[]);console.log('Version 2 sample: '+d.cards.length+' cards; validation passed.');"` | `Version 2 sample: 16 cards; validation passed.` | runs: I checked the data with the second-version checker. This data file is not a program. |
| A4 Godot combat lab | Open the folder `a4-godot-combat-lab` in Godot 4.5 and press Play | `UI_SMOKE W1 selected=1 round=2 bossHp=147 orbit=0.3 ok=true`. | runs in part: my automatic control check passed without a window. I did not check visible play. This command needs the local Godot wrapper (the program that starts Godot) and Godot 4.5.1. |
| A5 coding agent | `python -I a5-coding-agent/agent.py --help` and `python -I a5-coding-agent/agent.py --dry-run` | Help works. The dry run finds zero source groups, marks all 11 features unverified, and stops. | runs in part: full feature scoring and code writing cannot run here because it needs my private game folder and design sources. |

I restored the original first-version Godot data. I did not replace it with the later data sample. I did not change an existing script or data file.

The builder also refuses to replace `a4-content-pipeline/content.v2.json` when that file already exists. I retained the restored original so the working generation and repair example can read it. Fixing the missing boss input alone would not make the builder safe to rerun over that file.

