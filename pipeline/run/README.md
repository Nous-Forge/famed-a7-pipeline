# Starting jobs and checking progress

I share one data-writing job from November 29 and the scripts that support this work.
Open the instructions first to see what one agent receives.
The startup scripts need Windows; the progress check needs my private setup.

| File | What it does |
|---|---|
| [The job instructions](sample-job/task.txt) | Describe the data one agent should write |
| [The completion report](sample-job/status.txt) | Gives the agent's result, separate from review or build approval |
| [The progress check](stuck_check.sh) | Reports after 15, 20, 25, and 30 minutes; another program must stop the worker |
| [Starting Godot](godot_quiet.py) | Starts Godot quietly and records its output |
| [Starting other commands](quiet_run.py) | Starts a command quietly and passes back its result code |

Neither startup script checks the text of an error report.
My [five-step guide](../../one-fix-start-to-end/README.md) follows a fix from the earlier measured run.
