# pipeline/run: scripts from the real multi-agent run

These files come from the run that made the current build (Run 6-special, 2026-11-29). They are the small tools around the agents.

| File | What it does |
|---|---|
| `sample-job/task.txt` | One real job as an agent gets it: the goal, the one file it may write, the data format. This job wrote the rules part of the in-game Encyclopedia. |
| `sample-job/status.txt` | The one-line result that agent sent back. |
| `stuck_check.sh` | Watches a running agent. It reports at 15, 20, 25 and 30 minutes whether the agent's log still grows; the agent is stopped at 35 minutes. |
| `godot_quiet.py` | Runs Godot for the automated checks with no crash pop-up, writes a log, and passes the exit code on. A crash prints `GODOT_CRASH`. |
| `quiet_run.py` | Starts any helper agent the same quiet way. |

How one job flows: the lead agent writes `task.txt`, a helper agent does it on its own git branch, `stuck_check.sh` watches it, the lead agent runs the Godot checks through `godot_quiet.py` (two imports, 200 frames with no window, 300 frames in a window, 0 script errors), a checking agent gives pass or fail, and the branch is merged.
