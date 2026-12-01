# Run 6-special job list (Lead Eng). Read before each send. No job goes out 2 times.
| # | Job | Files | Start | End | State | Retry | Tokens |
|---|---|---|---|---|---|---|---|
| S1 | Route test: list board.gd glows (read only) | board.gd (read) | 17:14 | 17:16 | PASS 111 s | 0 | in 330931, out 1694 |
| 7 | R75 poison turn | combat.gd | 17:17 | | DONE 188 s, tests PASS (rerun by Lead Eng), commit 75b04ccc by Lead Eng (sandbox) | 0 | |
| 8 | R77 restart AI | main.gd, L8_shell.gd | 17:17 | | DONE 372 s, tests PASS (rerun by Lead Eng), commit 576f5fc7 by Lead Eng (sandbox) | 0 | |
| 9 | R78 pause event | L8_event_flow.gd | 17:17 | | DONE 432 s, tests PASS (rerun by Lead Eng), commit b6d85675 by Lead Eng (sandbox) | 0 | |
| 10 | R83 layout lock | layout_store.gd | 17:17 | | DONE 230 s, tests PASS (rerun by Lead Eng), commit 1816d718 by Lead Eng (sandbox) | 0 | |
| S2 | Stuck-check script (15/20/25/30 min, stop 35) | run-6-special/stuck_check.sh | 17:15 | 17:16 | done by Lead Eng, runs beside each job | - | 0 |
| 1-2-3 | Screen check: glows tilt (1), Event Deck floats (2), landscape cards out of dungeon demo (3); test scripts only | tests/ (new files) | 17:18 | 17:22 | Codex FAIL (sandbox: Godot log + git index.lock blocked; script written). Lead Eng ran script 17:25: 2 PASS (Event Deck hidden in normal play), 3 PASS (dungeon log: Dungeon Deck only), 1 NOT SHOWN (capture on ENEMY TURN, no glows drawn); new find: stray "ARTIFACTS (hover)" label over ROUND top-left | 0 | in 1059424, out 6869 |
| 4 | Reward icon d6 | - | done by Lead Eng 3b2ed786 | | done | - | 0 |
| 5 | Dice tray words, gold die name | - | done by Lead Eng 6822a775, 0406a657 | | done | - | 0 |
| 6 | Buttons overlap | - | done by Lead Eng 0406a657 (picture to shoot) | | done | - | 0 |
| 11 | Dice marks not centred | - | done by Lead Eng 3847c9f1 | | done | - | 0 |

NOTE 17:25: Codex sandbox cannot run Godot or git commit in X:/FAMED_worktrees (index.lock under X:/FAMED/.git). Lead Eng runs tests, imports and commits for jobs 7-10.
| 13 | Keys: Ctrl+F10 dev mode, F10 lab, console toggles (owner 17:25) | main.gd, hotkey_settings.gd, dev_console.gd | 17:30 | 17:36 | DONE 337 s, 27 checks PASS, commit 78fcc997; open: F10 on the first splash before main.gd loads | 0 | |
| 12+14 | Lab edits menu texts/icons/pixel art live; title texts as data, 3 default lines (owner 17:25) | title page in main.gd, lab_*.gd, new data file | 17:30 | 17:37 | DONE 436 s, 82 checks PASS, commit 368911f1 with designer title texts | 0 | |
| 15 | Encyclopedia window frame, new file scripts/encyclopedia.gd (button wiring by Lead Eng after merge with 12) | r6s-ency, new files only | 17:33 | 17:38 | DONE 270 s, test 15/15 PASS, commit waits for 16a-d | 0 | |
| 16e | Encyclopedia other.json: heroes, items, terms (Manager split 17:30) | r6s-ency, one file | 17:33 | 17:38 | DONE 274 s, 55 entries | 0 | |
| 16 | Encyclopedia content as data files data/encyclopedia/{rules,cards,dice,monsters}.json, 4 Codex agents (owner 17:26 all force) | one file each, r6s-ency | 17:31 | 17:41 | DONE: rules 54 (584 s), cards 82 (342 s), dice 18 (247 s), monsters 18 (222 s); 0 broken links | 0 | |
| 17 | Lore + development section | Lead Designer | | | Lead Designer | - | |
| 18 | Look and form | Lead Designer | | | Lead Designer | - | |
- 17:36 Godot rule (owner 17:32 way 1): all agent Godot runs go through run-6-special/godot_quiet.py; helpers start through quiet_run.py. Cause of the 17:2x crash box: Codex sandbox blocked user://logs, Godot crashed (signal 11) and Windows showed the box.
| 17 | Lore + development (Lead Designer) | data/encyclopedia/lore.json (6), development.json (4) copied to r6s-ency 17:37 | 17:30 | 17:37 | done | - | 0 |
[... 9 lines cut ...]
| Stray "ARTIFACTS (hover)" label over ROUND top-left | found by 1-2-3 | OLD |
| Godot crash on --log-file NUL in sandbox (rerun with repo log passed) | 15 | CODEX BLOCK |
| Job 12 test hard-coded the title text; failed after designer words | 12 | CODEX CODE (test only) |
| Die "?" grew the die 5 px on the first try | 11 | TERRA HAND (fixed before commit) |
| Grey combat die lost its picture on "?" (int("?") = 0 is a face) | 11 | OLD |
| L8_rules_view.gd:98 sets visible on a freed node (log spam) | seen in captures | OLD |
| event_history.gd:94 _join on null at quit | seen in all runs | OLD |
[... 26 lines cut ...]
