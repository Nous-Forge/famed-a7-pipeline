# FAMED: Assignment 7
My game and the AI development process I built for "Complete AI Dev Pipeline."

## Play the game

1. Open [FAMED in your browser](https://pierofolly.itch.io/famed-browser-preview).
2. Enter the password from my private Classroom comment.
3. Click **Run game**.

## Watch the pipeline run

[Watch the longer video, 29 minutes](https://youtu.be/HvgavfhWPM4), or [the shorter video, 12 minutes](https://youtu.be/08XPfWdkOYE).

## What the pipeline is

I am one person making a game.
Several AI agents plan work, write changes, review code, and prepare game builds (versions ready to play).
My process requires agents to make, review, and join each fix, then test it in Godot (my game engine).
I play each build myself.

## The eight stages of one job

![The eight stages one job passes: order, agent, message, check, merge, build, cost count, close-out](pipeline/job-flow.png)

Each job passes these eight stages, from my order to the close-out (the end-of-day wrap).
The five steps below show one real fix on that path.

## How I watch the pipeline

![My studio board: the latest run, what is still open, and the tokens each run used](pipeline/studio-board.png)

This is the board I open each day. It shows the latest run in a few lines and what I still have to check myself.
The bars show how many tokens (pieces of text the AI reads and writes) each run used.
The board is private; this picture is from November 30.

## How one fix moves through it

1. An agent writes the change: [see four changed game scripts](one-fix-start-to-end/run5d/01-fix-commit.txt).
2. Two agents review it: [see which review records I kept](one-fix-start-to-end/SEARCH-AND-GAPS.txt).
3. The change joins the game: [see the saved game version](one-fix-start-to-end/run5d/03-trunk-commit.txt).
4. Godot reads the files: [see the comparison showing unchanged code](one-fix-start-to-end/run5d/04-identical-blobs.txt).
5. Godot tests the game before packaging: [see the test results and build notes](one-fix-start-to-end/run5d/05-build-notes.md).

## Where to find each graded part

| What the assignment asks | Where to look |
|---|---|
| Playable game | Browser link above |
| Pipeline code and demonstration | [Scripts and their jobs](pipeline/README.md); videos above |
| Connection to the engine | [Game data, the code that reads it, and a small project you can run](engine-godot/README.md) |
| Cost analysis | Table below; [detailed measurements](pipeline/cost/NUMBERS.md) |
| Reflection on the process | Changes and limits below; [my handed-in answers](ASSIGNMENT-7.md) |
| One fix from start to end | [Five steps with saved records](one-fix-start-to-end/README.md) |

## What it cost

A token is a text piece; dollars show list prices (published rates), while I pay a flat subscription.

| Measure | Before: November 25 and 26 | After: November 28 and 29 | Change |
|---|---:|---:|---:|
| Items | 62 jobs | 150 separate code changes | Different item sizes |
| Tokens | 563,947,267 | 1,515,690,725 | |
| Tokens per item | 9,095,924 | 10,104,605 | +11.1% |
| Tokens per hour | 36.4M | 55.1M | |
| Items per hour | 4.00 | 5.45 | +36% |
| List price | $317.32 | $720.99 | |
| List price per item | $5.12 | $4.81 | -6.1% |

M means million.
I replaced separate coding workers with agents that the planning agents start for one job.
The later run lasted 27.53 hours.
The detailed measurements explain the earlier totals and counting times.

## What I would change and what is still manual

I would give each coding agent a fresh conversation with only its task, files, and rules.
This would reduce how much earlier text it reads again.
I still play each build and upload it myself.
I would automate play checks and uploads while keeping my own play review.

## Limits

This repo is a sample of my private project. It follows one fix from start to end.
For that fix I kept the code change, the saved game version and the test results. I did not keep the job text or the two review notes.
The engine sample comes from a later run than the one I measured for cost. In that run the agents shared one copy of the code.
The cost numbers count one AI service. The later run also used a second one. Two numbers in my handed-in answers round slightly differently from the table above.

After hand-in I made this repo easier to read and added a sample that runs. My answers in the assignment file did not change.

© 2026 Piero L. S. Folly | Khi-Rho Studios | All rights reserved. Shared for grading only.
