# pipeline: the tools of the real multi-agent pipeline

My pipeline is a studio of AI agents. Lead agents (long chats) plan the work and start helper agents; each helper does one job on its own git branch; checking agents review; the lead agent merges; Godot checks must pass before a build. These are real files from that studio.

| Folder | File | What it does |
|---|---|---|
| `run/` | `sample-job/task.txt`, `status.txt` | One real job as an agent gets it, and its one-line result. |
| `run/` | `stuck_check.sh` | Watches a running agent; reports at 15, 20, 25, 30 minutes; the agent stops at 35. |
| `run/` | `godot_quiet.py`, `quiet_run.py` | Run Godot and helpers for the automated checks, with a log and the exit code. |
| `agents-messaging/` | `inbox-watch.py` | How agents talk: each agent has an inbox folder; this checker wakes the agent when a new file arrives. No model call. |
| `agents-messaging/` | `heartbeat-check.py` | Finds an agent that has gone silent. |
| `context-and-handoff/` | `ctx_footer.py` | Measures how full an agent's context is. Past the limit, the agent writes a handoff and clears. This is the main cost control. |
| `context-and-handoff/` | `check-handoff-form.sh`, `trim-handoffs.sh` | Check that a handoff has the fixed form, and keep only the newest two. |
| `tickets/` | `paperclip_sweep.py` | From the runs with builder agents on tickets (the "before" side): finds stalled tickets and agents in error. |
| `cost/` | `chat-footer-costs.py` | One of my token counting scripts: reads the chat logs and counts each model call once. |

Which run is which:
- The cost numbers in this repo are from Runs 5C (before) and Run 5D-special (after). Those are Claude tokens.
- The sample job in `run/` is from the next run, Run 6-special (2026-11-29), which built the current game build. In that run some helper jobs, this one included, were done by Codex helpers. Its tokens are not in the cost numbers.
