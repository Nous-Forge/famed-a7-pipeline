# Assignment #7: Complete AI Dev Pipeline

This file holds the same answers as my Google Doc handed in on Classroom, in the same order.

## Student and game overview
- **Student Name:** Piero L. S. Folly
- **Capstone Game Title:** FAMED
- **Game Concept Brief:** FAMED is a card combat game built in Godot. The player leads heroes across a board, fights encounters with cards, and faces a boss. It runs in the browser.

## Deliverable 1: Playable link
- **Playable Game Link:** https://pierofolly.itch.io/famed-browser-preview (the page asks for a password; it is in my private comment on Classroom)

## Deliverable 2: Pipeline source code and engine integration
- **Pipeline Repository Link:** https://github.com/Nous-Forge/famed-a7-pipeline (one trimmed share repo: pipeline scripts, one sample output, the Godot loader, and this audit as the README)
- **Pipeline Run Video Link:** https://github.com/Nous-Forge/famed-a7-pipeline/blob/main/video/README.md (the video link is kept in the repo; the repo also holds all these answers in ASSIGNMENT-7.md and is the current version)

### Integration breakdown
- **Target Game Engine:** Godot 4 (web export)
- **Automated Flow Description:** Each agent writes its fix as Godot scripts, scenes and data files on its own git branch of the game repository. Two checking agents review the branch. A merge script then merges it into the game trunk, and the engine imports the files as they are, with no manual reformatting. A headless Godot run and a windowed run must pass with 0 script errors before a build folder is made.

## Deliverable 3: Pipeline audit and cost analysis

### Pipeline production and functionality
- **What did the pipeline produce?** 150 fix branches merged into the game in Run 5D-special (2026-11-28 00:28 to 2026-11-29 03:59 PT), after 62 tickets in the three runs before it. Each one is a code, scene or data change that is in the playable build.
- **What manual steps remain?** (1) I play each new build myself before it goes out; my play wins over a code check. (2) I push a build to itch.io by hand with butler, and only on my word.
- **What would it take to eliminate them?** (1) An automated play test: an agent plays the web build in a browser, takes screenshots at fixed points and compares them with approved pictures. (2) A release script that runs butler when all gates pass. I would keep step 1 by choice: the look and feel of the game needs a human eye.

### Architectural reflection
- **Current Architectural Decision to Change:** Long-lived agents with one large shared context. In the 22:51 cut of the run, 97% of all tokens were cache read (the model re-reads the conversation so far). The Lead Engineer agent alone used 711.1M tokens (56%).
- **Specific Alternative:** Give each builder agent a small, fresh context for each task (the task, the files it touches, the rules), and end the agent when the task is merged. Context size drives the cost, so this cuts the largest cost line.

### Cost analysis
- **Total Actual Run Cost:** $720.99 at list price for 1,515,690,725 tokens (Run 5D-special, 27.53 hours, 150 fix branches). I run on a subscription, so this is the list price of the tokens, not a bill.
- **Most Expensive Pipeline Step:** The Lead Engineer agent (generation and integration): 711.1M tokens, 56% of the run at the 22:51 cut. Second: messages between agents, 272.0M tokens (22%).
- **Solo/Small-Team Sustainability:** About 55.0M tokens per hour, 26.19 USD per hour at list price, 4.81 USD per merged item. At list price this is not sustainable for a solo developer on long runs. On a flat subscription it is sustainable; the real limit is the weekly usage cap, not money.

### Mid-project cost-reduction change
- **Strategy/Prompting Approach, Before:** Runs 5C-A, 5C-B and 5C-C: separate builder agents did each ticket (151.1M tokens, 26.8% of the total).
- **Strategy/Prompting Approach, After:** Run 5D-special: I removed the builder agents and gave the fix work to helper agents started by the lead chats; one merge per fix branch.
- **Token / API Cost, Before:** 9,095,923 tokens and 5.12 USD per item (563,947,267 tokens, 317.32 USD, 62 items, 4.00 items per hour)
- **Token / API Cost, After:** 4.81 USD per item (-6.1%) and 5.45 items per hour (+36%) over the full window; 10,104,605 tokens per item (+11.1%). At the 22:51 cut, before a 30-minute recheck: 8,597,983 tokens per item (-5.5%) and 3.78 USD per item (-26.1%).
