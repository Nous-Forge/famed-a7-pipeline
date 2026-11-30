# pipeline/content: the content pipeline

This part turns the design sources into one data file the game engine reads.

| File | What it does |
|---|---|
| `run-pipeline.v2.cjs` | Starts the run: calls the steps below in order. |
| `build-content.v2.cjs` | Builds the data file (cards, crew, enemy) from the source files. |
| `audit-sources.v2.cjs` | Checks each source and records its status in the output. |
| `pipeline.v2.js` | The game-side logic that uses the data: set-up, turns, replay. |
| `content.schema.v1.json` | The contract: the shape the data file must have. |
| `INTERFACE.v2.md` | Technical notes written by the agents for each other. |

One real output is in `sample-output/content.v2.json`. I first built this part for Assignment 4.
