# Choosing and writing a feature for Assignment 5

I built an agent that reads my design sources and looks for features the game still needs.
It ranks each feature by urgency, impact, confidence, and risk.
It writes the highest-ranked change into a separate folder for review.
It checks again and stops after five passes or when no supported feature remains.

| File | What it does |
|---|---|
| [The coding agent](agent.py) | Reads sources, scores features, writes code, and checks again |
| [The feature list](features.json) | Names features, words to search for, and required earlier features |

Open the code to see the scoring rules and safeguards.
The agent needs my private game, design sources, and command setup to run.
I review accepted code, copy it into the game, and test it.
This folder shares the source; the earlier run reports stay in my private project.
