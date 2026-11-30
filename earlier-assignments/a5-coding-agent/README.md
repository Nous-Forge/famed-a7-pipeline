# pipeline/agent: the goal-oriented coding agent

This is the agent runner of the pipeline. I first built it for Assignment 5, and the text below is from that assignment. In this share repo the file is `earlier-assignments/a5-coding-agent/agent.py`; the paths below (`tools/a5-agent/`, `game/godot`) are the paths in my private game repo.

## 1. What the agent is

`tools/a5-agent/agent.py` is a Python build tool. It reads my RAG (my design sources) instead of one GDD. It scans `game/godot`, my Godot v6 capstone, F.A.M-E.D.

| Step | What the agent does |
|---|---|
| 1 | Reads the RAG and removes duplicates |
| 2 | Scans `game/godot` and checks each feature in `features.json` |
| 3 | Finds confirmed gaps (named in the RAG, not in the code) |
| 4 | Scores each gap |
| 5 | Writes code for the top gap |
| 6 | Scans again |
| 7 | Stops when no confirmed gap is left, or after 5 passes |

How to run:

```
python tools/a5-agent/agent.py --dry-run    (scores only, writes no code)
python tools/a5-agent/agent.py              (full run, writes code)
```

## 2. The reasoning layer

### RAG ladder (from my studio chart)

Weight w = (11 - rank) / 10. The cap is 1.0.

| Source | Rank | Weight |
|---|---|---|
| TTS MVP save 22 (top) | 0 | 1.0 (capped) |
| Owner playtest | 1 | 1.0 |
| GDS downloads | 2 | 0.9 |
| GDS / GDD | 3 | 0.8 |
| Studio repo reports | 4 | 0.7 |
| Class course notes | 7 | 0.4 |
| Studio artifacts | 8 | 0.3 |

### Dedupe

| Rule | What it does |
|---|---|
| 1. Version family | Rulebook 5.0, 5.1 and 5.2 count as one. The newest file wins. |
| 2. Sentence | Each normalized sentence counts once (SHA-1 hash). |

### Score inputs

| Input | Formula | Meaning |
|---|---|---|
| Impact I | 0.7 * (sum w_s*p_s / sum w_s) + 0.3 * min(1, ln(1+mentions)/ln(51)) | p_s = 1 if source group s names the feature (whole-word match) |
| Urgency U | 0.6 * (share of other features this one unblocks) + 0.4 * (named in my owner playtest feedback) | Largest weight, because I rank it first |
| Confidence C | 1.0 if a top source (rank 0-2) names it, else 0.5 | Top sources are more reliable |
| Risk R | min(1, (dependencies + 1) / 5) | More dependencies, more risk |

### Final score

`priority_score = 0.40*U + 0.30*I + 0.20*C - 0.10*R`

| Rule | Effect |
|---|---|
| Dependency gate | Score is 0 until every feature it needs exists in the code |
| Unverified does not mean missing | A feature no RAG sentence names is reported, never built |
| Game Programming Patterns (gameprogrammingpatterns.com, class 6 links) | Guides the style of the write step only. It does not change the score. |

## 3. Guardrail

| Rule | Detail |
|---|---|
| The agent never writes into `game/godot` | It writes to `tools/a5-agent/out/pass_N/` |
| Review | I check the code (or the reviewing agent in my studio chart does) |
| Merge | The reviewer moves accepted code into the game |
| Test | The headless tests run after the merge |

## 4. Final run results (I fill these)

| Item | Result |
|---|---|
| Feature built | Exhaust and reshuffle: when the deck is empty, the discard pile is shuffled with the seeded RNG and becomes the new deck (`game/godot/scripts/agent/exhaust.gd`, class `ExhaustFeature`, Command + State + signal). |
| Why chosen | Pass 1, `exhaust score 0.156 = 0.40*U0.0 + 0.30*I0.386 + 0.20*C0.5 - 0.10*R0.6`, 42 unique RAG mentions, dependencies draw and discard already built. Region was unverified (no text source), loot scored lower (0.121, 3 mentions). Pass 2 then built loot into the review folder; pass 3 found no confirmed gap and stopped. |
| Test result | `tests/agent_exhaust_check.gd`: 9 of 9 checks PASS in Godot 4.5 headless. Full suite: 289 pass, 1 fail. The 1 fail (PIE-117 all-AI fight, seed -1) was already failing before my change (`studio/PIE-179/baseline-run_tests.log`). |

## 5. Manual changes I had to make

| Run | Problem | My fix |
|---|---|---|
| Run 1 | The word "region" matched "interactive regions" in my UI feedback. The agent ranked a Region deck first by mistake (score 0.466, urgency from a false owner mention). | I changed matching to whole words. I changed the region terms to "region deck" and "region card". Region became "unverified" (the Region deck exists only as a PDF, no text source). Exhaust became the top gap (score 0.156). |
| Run 2 | The Claude CLI login had expired. Every write failed. The loop repeated the same choice 4 times. | I added a Codex CLI fallback writer. I added a stop rule for when every writer fails. |
| Merge | I copied the 2 files from `out/pass_1/game/` into `game/godot/` and added 1 line to `tests/run_tests.gd` to run the new check. I did not change the generated code. I did not merge pass 2 (loot): it waits for review. |

Logs of both runs are kept as evidence.

## 6. Files

| Path | Purpose |
|---|---|
| `tools/a5-agent/agent.py` | The agent |
| `tools/a5-agent/features.json` | Feature list: RAG terms, code signs, dependencies. It holds no scores. |
| `tools/a5-agent/out/` | Output of the final run (`pass_N/`, `run-*.log`) |
| `tools/a5-agent/out-run1-region-false-positive/` | Logs of run 1 (region false positive) |
| `tools/a5-agent/out-run2-claude-login-expired/` | Logs of run 2 (login expired) |
| `tools/a5-agent/README.md` | This file |
