# Making game content for Assignment 4

I built this process to turn my design documents into game data.
Open these files to see how I generate content, reject a planted false fact, and repair the result.
This sample needs design inputs and combat code from my private project to run.

| File | What it does |
|---|---|
| [The process runner](run-pipeline.v2.cjs) | Generates three outputs, checks them, repairs an error, and checks again |
| [The data builder](build-content.v2.cjs) | Makes cards, characters, and enemies |
| [The source comparison](audit-sources.v2.cjs) | Compares cards with my chosen design sheet |
| [The shared logic](pipeline.v2.js) | Checks data and runs combat turns |
| [The first data format](content.schema.v1.json) | Defines the first version's required data structure |
| [The second version's notes](INTERFACE.v2.md) | Explain how its parts connect |
| [The generated sample](../a4-sample-output/content.v2.json) | Shows second-version data, which uses a different structure |
