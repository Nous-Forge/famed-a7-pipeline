# FAMED: AI dev pipeline (MAIGD Assignment 7)

Student: Piero L. S. Folly. Game: FAMED. Engine: Godot 4 (web export).

## Play the game (no install)

1. Open https://pierofolly.itch.io/famed-browser-preview
2. Type the password from my private comment on Google Classroom.
3. Click "Run game". It plays in the browser.

Pipeline run video: see `video/README.md`. All template answers in order: `ASSIGNMENT-7.md`.

## What is in this repo

This is a trimmed share copy of my real pipeline: a studio of AI agents that builds FAMED. The full game source and my full studio repo stay private, because the project existed before this class and continues after it.

| Folder | What it holds |
|---|---|
| `pipeline/` | Real tools of the pipeline: one real job as an agent gets it, the stuck check, the Godot check runner, the message system between agents, the context and handoff tools, the ticket sweep and a token counter. See `pipeline/README.md`. |
| `engine-godot/` | The engine link, from the real game: a data file an agent wrote (`rules.json`) and the game script that loads it as it is (`encyclopedia.gd`). |
| `earlier-assignments/` | Not the measured pipeline. The Assignment 4 and 5 steps it grew from. |
| `ASSIGNMENT-7.md` | All answers of the assignment template, in order. This is the current copy: the Classroom document was locked at hand-in, so updates are made here. |
| `video/` | The link to the pipeline run video. |

## Automated flow

1. Generation: each agent writes its fix (Godot scripts, scenes, data) on its own git branch.
2. Validation: two checking agents review the branch.
3. Integration: the lead agent merges the branch into the game trunk. Godot imports the files as they are.
4. Build: a headless Godot run and a windowed run must pass with 0 script errors. Then I make the build folder.

## Pipeline audit (one page)

**What the pipeline produced.** 150 fix branches merged into the game in Run 5D-special (2026-11-28 00:28 to 2026-11-29 03:59 PT), after 62 tickets in the three runs before it. Each one is a code, scene or data change in the playable build.

**Manual steps that remain.**
1. I play each new build myself before it goes out. My play wins over a code check.
2. I push a build to itch.io by hand with butler.

**What would remove them.** An automated play test (an agent plays the web build, takes screenshots at fixed points and compares them with approved pictures) and a release script that runs butler when all gates pass. I keep step 1 by choice: the look and feel needs a human eye.

**One architecture decision I would change.** Long-lived agents with one large shared context. In the 22:51 cut of the run, 97% of all tokens were cache read (the model re-reads the conversation so far). The Lead Engineer agent alone used 711.1M tokens (56%).

**The alternative.** Give each builder agent a small, fresh context for each task (the task, the files it touches, the rules) and end the agent when the task is merged.

## Cost analysis (real run, not a hypothesis)

I measure cost in tokens. I run on flat subscriptions, so I pay almost no money per run. Dollar figures in parentheses are the list price of the same tokens, for reference only.

| Measure | Before: Runs 5C-A, B, C (builder agents) | After: Run 5D-special (helper agents) | Change |
|---|---|---|---|
| Items done | 62 tickets | 150 fix branches | |
| Total tokens | 563,947,267 | 1,515,690,725 | |
| Tokens per item | 9,095,923 | 10,104,605 | +11.1% |
| Tokens per hour | 36.4M | 55.0M | |
| Items per hour | 4.00 | 5.45 | +36% |
| (List price, reference only) | ($317.32; $5.12 per item) | ($720.99; $4.81 per item) | (-6.1% per item) |

At the 22:51 cut, before a 30-minute recheck with many helper agents: 8,597,983 tokens per item, a cut of 5.5% (list price $3.78 per item).

- **Cost-reduction change.** Before: separate builder agents did each ticket (151.1M tokens, 26.8% of the total). After: I removed the builder agents and gave the fix work to helper agents started by the lead chats, with one merge per fix branch.
- **Most expensive step.** The Lead Engineer agent (generation and integration): 711.1M tokens, 56% of the run at the 22:51 cut. Second: messages between agents, 272.0M tokens (22%).
- **Where the tokens go.** At the 22:51 cut, 97% of the tokens were cache read (the model re-reads the conversation so far). Output was 0.5%.
- **Sustainability.** About 55.0M tokens per hour. On a flat subscription this is sustainable for a solo developer; the real limit is the weekly usage cap, not money. At list price it would not be (about $26 per hour).
- **Limits.** These are Claude tokens; the numbers file of this run holds no Codex usage. The later Run 6-special, where the sample job comes from, did use Codex helpers; it is not in these numbers. A fix branch can be smaller than a ticket, so the two sides are not the same job.

© 2026 Piero L. S. Folly | Khi-Rho Studios | All rights reserved. Shared for grading only.
