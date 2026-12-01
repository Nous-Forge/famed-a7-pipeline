# How I organize the agents

My planning agents assign jobs; my coding agents finish them.
Open these files to see how they work.
These samples need my private project setup to work.

| File | What it does |
|---|---|
| [The job instructions](run/sample-job/task.txt) | Tell one agent what data to write |
| [The agent's result](run/sample-job/status.txt) | Reports completion |
| [The run guide](run/README.md) | Explains how I start jobs and check progress |
| [The message watcher](agents-messaging/inbox-watch.py) | Announces new messages; another program must wake the agent |
| [The activity check](agents-messaging/heartbeat-check.py) | Checks when agents last reported activity |
| [The conversation-size notice](context-and-handoff/ctx_footer.py) | Warns when a conversation grows large |
| [The saved-note check](context-and-handoff/check-handoff-form.sh) | Checks notes for the next work session |
| [The note archive script](context-and-handoff/trim-handoffs.sh) | Archives older notes |
| [The job-list check](tickets/paperclip_sweep.py) | Checks a separate task service for stalled jobs |
| [The usage counter](cost/chat-footer-costs.py) | Prints a weighted usage total; my cost comparison uses raw text counts |
| [The cost guide](cost/NUMBERS.md) | Explains the measured runs |
