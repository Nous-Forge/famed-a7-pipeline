# Build godot-v8f-trap-3cf72d38 · 2026-11-29 · Run 6-special (no Paperclip)

Folder: X:/FAMED/builds/pc/godot-v8f-trap-3cf72d38 (no zip). Start: play.bat or FAMED.exe. Older builds are kept.
Base: build db6c07a2 plus your notes of 16:05 to 17:26.

## New in this build
- 16:05: tutorial frame and arrow follow the tilted tile in 2.5D; Event Deck and keystone box show only in Dev mode; the dungeon draws only the Dungeon Deck.
- 16:07: the word "reward" in a tip shows the gold reward star.
- 16:18: dice tray shows the hero picture and stat icon with tooltips in place of words; result line under the dice; a bypass reads in plain words.
- 16:18-16:19: the gold die reads "AI die"; action buttons drop the key hint so END TURN fits.
- 16:59: the "?" on each die sits in the middle of the front face, larger.
- 17:25 keys: Ctrl+F10 = Dev mode, F10 = Lab (only in Dev mode); console commands dev_mode and lab (lab turns both on).
- 17:25 Lab: in Dev mode, Lab > Objects > Menu edits the main menu texts and pictures live, with reset.
- 17:25 title: the Lead Designer's title, tagline, party line and demo line.
- 17:25 Rules & Encyclopedia: the title button and a new in-game menu button open it. Quick rules front page, tabs, search, links. 237 entries: rules 54, cards 82, dice 18, monsters 18, other 55, lore 6, development 4.
- Bugs: R75 poison to 0 ends the hero's turn; R77 restart during an AI turn no longer blocks input; R78 a long Pause no longer closes an open event card; R83 a locked layout file keeps your slots A to C.

## Checks run
- Import twice, 200 frames without a window, 300 frames in a window: 0 new script errors (1 old error at quit, event_history.gd:94).
- Build run 200 frames: 0 script errors.
- Job tests: R75 4, R77 5, R78 3, R83 13+, keys 27, menu lab 82, encyclopedia 15: all PASS.

## Not checked yet
[... 4 lines cut ...]
