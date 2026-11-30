# pipeline/content: the content pipeline

This part turns the design sources into one data file the game engine reads.

| File | What it does |
|---|---|
| `run-pipeline.v2.cjs` | Runs one pipeline pass: reads and validates the data file, generates three outputs (card text, crew dialogue, boss rules), plants one false fact, lets the critic reject it, repairs it, and rechecks. It writes a trace of each stage. |
| `build-content.v2.cjs` | Builds the data file (cards, crew, enemy) from the source files. |
| `audit-sources.v2.cjs` | Compares each card in the data file with my original card sheet, field by field, and checks the sheet by its hash. It writes an audit file. |
| `pipeline.v2.js` | The shared logic: validation, the critic, game set-up, turns and replay. |
| `content.schema.v1.json` | The contract: the shape the data file must have. |
| `INTERFACE.v2.md` | Technical notes written by the agents for each other. |

One real output is in `sample-output/content.v2.json`. I first built this part for Assignment 4.
