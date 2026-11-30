# A4 Godot combat laboratory

Five playable Godot scenarios consume the same read-only `../shared/content.v1.json` and `../shared/scenarios.v1.json` used by the web pipeline. This is one Godot adapter and five scenario/interface combinations, alongside the existing JavaScript pipeline. It is not ten independent combat designs.

Captain, Pathfinder, Lorekeeper and Vaultwarden share the same six demo-authored cards, card text, deck rules and provisional Ogre configuration. Source status stays visible. No printed-card statistics or tabletop conformance is claimed.

| Mode | Meaningful scenario difference | Godot interface |
|---|---|---|
| W1 | Baseline 3 energy, five-card hand, Ogre 160 HP; highest-health Smash / all-crew Sweep / guard | Flat crew board and slightly fanned cards |
| W2 | Alternating 22-damage lowest-health strike and 18 block rewards timing attack and protection | Perspective table and visible intent timeline |
| W3 | Repeated all-crew damage 8 / 6 rewards area defence and healing | Procedural pixel crypt and hit flash |
| W4 | Two energy, four-card hands and Ogre 120 HP change affordable combinations | Keyboard command view: 1-4 crew; Q/W/R/T/Y card; E end round |
| W5 | Crew starts at rounded 65% HP, Ogre 140 HP, lowest-health hit 11 / all-crew hit 4 creates rescue pressure | Actual Godot 3D table, colored crew/Ogre pawns, mouse-drag camera orbit |

Select a crew member, choose an ally target if needed, and click a card. Enemy cards automatically target the Ogre. End round resolves the telegraphed Ogre move, resets energy/block and draws the next hand. Combat, rules and policy entries share the visible log. Switching mode starts that scenario again at seed 4107.

## Run locally

Use PowerShell from the repository root. These environment changes apply only to that shell and keep Godot application data in the new A4 output tree. The console executable is the retained official portable engine. There is no installer, export template, server, account, external hosting or network dependency during play.

```powershell
$a4Root = (Resolve-Path 'docs/studio/assignments/a4-content-pipeline').Path
$godotRoot = "$a4Root/godot"
$godotExe = "$a4Root/tools/godot-portable/4.5.1-retained/bin/Godot_v4.5.1-stable_win64_console.exe"
$env:APPDATA = "$godotRoot/evidence/appdata"
$env:LOCALAPPDATA = "$godotRoot/evidence/localappdata"
& $godotExe --path $godotRoot --quit-after 36000 -- --demo=W1
```

The launch above has a finite frame bound. Close the window normally when finished. Choose W1-W5 from the top buttons or change `--demo=`. Retain the entire A4 folder structure because the project loads the shared JSON beside `godot/`.

## Actual validation

Official engine: `4.5.1.stable.official.f62fdbde1`. This is a pinned compatible version, not a claim to be the newest release. See `ENGINE-PROVENANCE.v1.json` and the retained official release metadata/archive.

`evidence/combat-run.v4.log` reports `TEST_RESULT checks=1101 errors=[]`. Checks cover seeded repeatability after each action, invalid-card/invalid-target rejection without gameplay mutation, card conservation, bounded HP, all-crew defeat and post-defeat rejection. The test takes at most eight rounds per scenario and five card attempts per living seat per round. `--quit-after 90` supplies an additional engine frame bound.

`evidence/parity-run.v4.log` replays the Godot action fixtures against the unchanged `../snippets/combat-engine.js` through `../shared/pipeline.js`. All 357 intermediate states and all five initial/final FNV hashes match. Hash excludes display logs and `last` as required by the shared contract. This verifies adapter agreement on these fixtures; it does not prove every possible state.

| Mode | Actions | Crew wins in round | Final hash |
|---|---:|---:|---|
| W1 | 67 | 5 | e771ac6e |
| W2 | 79 | 5 | e527c753 |
| W3 | 65 | 5 | 4fdaf8f8 |
| W4 | 93 | 8 | 39c271ec |
| W5 | 53 | 4 | f662ab30 |

`evidence/W1.v2.png` through `W5.v2.png` are real viewport captures after UI handlers selected Pathfinder, played a card and ended a round. `render-W*.v2.log` reports `UI_SMOKE ... ok=true` for all five modes. W4 used synthetic keyboard events; W5 used synthetic mouse-drag events and verified orbit changed from 0.3 to 0.65. These are automated handler checks, not human usability tests. All five captures were visually inspected. W4 label overlap and W5 table scale were corrected. Rendering used the NVIDIA GeForce RTX 5070 Ti via Godot OpenGL 3.3 compatibility mode. Final combat and rendered logs contain no lines beginning `ERROR:` or `SCRIPT ERROR:`.

Earlier evidence remains: v1 combat evidence revealed serialization/target-contract differences; v3's added wrong-target check exposed a Godot mixed-type comparison error. Both are corrected in v4. v1 screenshots retain the pre-correction W4/W5 layout. A first relative `--log-file` attempt printed a directory error; subsequent runs use absolute paths plus scoped APPDATA/LOCALAPPDATA. No earlier evidence was deleted.

To rerun without overwriting retained evidence, choose new filenames:

```powershell
& $godotExe --headless --path $godotRoot --script test_combat.gd --quit-after 90 --log-file "$godotRoot/evidence/combat-next.log" -- "--evidence=$godotRoot/evidence/godot-next.json"
node "$godotRoot/verify-parity.cjs" "$godotRoot/evidence/godot-next.json"
& $godotExe --path $godotRoot --quit-after 120 --log-file "$godotRoot/evidence/render-next.log" -- --demo=W5 --smoke-ui "--capture=$godotRoot/evidence/W5.next.png"
```

Tests/capture refuse to overwrite an existing JSON/PNG evidence target. Pick fresh log paths as shown.

## Limits and ownership

HP substitutes for deck health; energy, draw reshuffle and crew-first action timing are provisional. Printed dice, grid movement, printed role exceptions, strength and half-health enrage are outside this adapter. Abstract procedural shapes are placeholders; this project does not claim canonical art, imported portraits, audio or voice acting. Godot is local pass-and-play; the web owner's room server is a separate feature. No Godot network client was implemented.

Only NEW A4 `godot/` and A4 `tools/godot-portable/` files were written. Existing snippets, shared files, original artifacts, root logs, Git, hooks and instructions were not changed. Event payloads are in `events-payloads.jsonl` for the lead to ingest. No commit, push or merge was made under the assignment mandate.

Tested input SHA-256:

- `shared/content.v1.json`: `a17812c8cea4e04c7b7135911c4737c4d1972d74c8b77161fa9842fa7e1176c3`
- `shared/scenarios.v1.json`: `942e1cce64ce80e84f9e7ed10cf06936ea9be72d26ddb8d5ed83e0abf20bc6c5`

© 2026 Piero L. S. Folly | Khi-Rho Studios | All rights reserved.
