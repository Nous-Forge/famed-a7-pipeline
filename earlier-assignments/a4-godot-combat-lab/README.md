# Trying game data in Godot for Assignment 4

I used these two scripts to turn generated content into a combat test.
Open them to see how the engine reads the data and runs a fight.

| File | What it does |
|---|---|
| [The starting script](main.gd) | Reads first-version data and creates the characters, cards, and enemy |
| [The combat script](combat_adapter.gd) | Uses those characters and cards to run combat rounds |
| [The later data sample](../a4-sample-output/content.v2.json) | Shows second-version data from a later format |

These scripts expect first-version data.
The later sample needs changes before these scripts can read it.
This folder also needs the Godot project and scene from my private game to run.
My [Assignment 7 engine guide](../../engine-godot/README.md) shows the newer rules example.
