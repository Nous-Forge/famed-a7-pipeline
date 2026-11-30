# Assignment #7: Complete AI Dev Pipeline (answers in the order of the template)

This is the current copy of my answers. The Classroom document was locked at hand-in, so updates are made here.

## Student and game overview
- **Student Name:** Piero L. S. Folly
- **Capstone Game Title:** FAMED
- **Game Concept Brief:** FAMED is a card combat game built in Godot. The player leads heroes across a board, fights encounters with cards, and faces a boss. It runs in the browser.

## Deliverable 1: Playable link
- **Playable Game Link:** https://pierofolly.itch.io/famed-browser-preview (the page asks for a password; it is in my private comment on Classroom)

## Deliverable 2: Pipeline source code and engine integration
- **Pipeline Repository Link:** this repository. The real pipeline tools are in `pipeline/`, the engine link in `engine-godot/`.
- **Pipeline Run Video Link:** see `video/README.md`.
- **Target Game Engine:** Godot 4 (web export).
- **Automated Flow Description:** Each agent writes its fix as Godot scripts, scenes and data files on its own git branch of the game repository. Two checking agents review the branch. The lead agent then merges it into the game trunk, and the engine imports the files as they are, with no manual reformatting. A headless Godot run and a windowed run must pass with 0 script errors before a build folder is made.

## Deliverable 3: Pipeline audit and cost analysis

### Pipeline production and functionality
- **What did the pipeline produce?** 150 fix branches merged into the game in Run 5D-special (2026-11-28 00:28 to 2026-11-29 03:59 PT), after 62 tickets in the three runs before it. Each one is a code, scene or data change that is in the playable build.
- **What manual steps remain?** (1) I play each new build myself before it goes out; my play wins over a code check. (2) I push a build to itch.io by hand with butler.
- **What would it take to eliminate them?** (1) An automated play test: an agent plays the web build in a browser, takes screenshots at fixed points and compares them with approved pictures. (2) A release script that runs butler when all gates pass. I would keep step 1 by choice: the look and feel of the game needs a human eye.

### Architectural reflection
- **Current Architectural Decision to Change:** Long-lived agents with one large shared context. In the 22:51 cut of the run, 97% of all tokens were cache read (the model re-reads the conversation so far). The Lead Engineer agent alone used 711.1M tokens (56%).
- **Specific Alternative:** Give each builder agent a small, fresh context for each task (the task, the files it touches, the rules), and end the agent when the task is merged. Context size drives the cost, so this cuts the largest cost line.

### Cost analysis
- **Total Actual Run Cost:** 1,515,690,725 tokens (list price $720.99) for Run 5D-special: 27.53 hours, 150 fix branches. I run on a flat subscription, so I measure cost in tokens; the dollar figure is the list price of those tokens, not a bill. These are Claude tokens; the numbers file of this run holds no Codex usage. The later Run 6-special did use Codex helpers; it is not in these numbers.
- **Most Expensive Pipeline Step:** The Lead Engineer agent (generation and integration): 711.1M tokens, 56% of the run at the 22:51 cut. Second: messages between agents, 272.0M tokens (22%).
- **Solo/Small-Team Sustainability:** About 55.0M tokens per hour and 10.1M tokens per merged item. On a flat subscription this is sustainable for a solo developer; the real limit is the weekly usage cap, not money. At list price it would not be (about $26 per hour).

### Mid-project cost-reduction change
- **Strategy, Before:** Runs 5C-A, 5C-B and 5C-C: separate builder agents did each ticket (151.1M tokens, 26.8% of the total).
- **Strategy, After:** Run 5D-special: I removed the builder agents and gave the fix work to helper agents started by the lead chats; one merge per fix branch.
- **Token / API Cost, Before:** 9,095,923 tokens per item (563,947,267 tokens, 62 items, 4.00 items per hour; list price $5.12 per item).
- **Token / API Cost, After:** 10,104,605 tokens per item (+11.1%) at 5.45 items per hour (+36%) over the full window (list price $4.81 per item). At the 22:51 cut, before a 30-minute recheck: 8,597,983 tokens per item, a cut of 5.5% (list price $3.78 per item).
