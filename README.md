# MissionaryGame

## Running the project

The current development baseline is Godot **4.7.2** (the project originated on Godot 4.1). Open `project.godot` in Godot, let assets import, and press F5 to run the project from the configured main menu. Or run:

```sh
godot --editor --path . --import --quit
godot --path .
```

Click a place to walk; in training click your companion, then walk into the plane. In the field click a person to approach. After a successful first conversation, click that person again to teach. Choose a word, then its matching blank; after all blanks are filled, invite the person to read a pamphlet. The area book's Menu → Retire Early ends the day. Sunday closes the week and returns to the menu.

## Developer smoke checks

Run each command with a **fresh temporary** data directory: the driver creates and overwrites a save named `Test_Companion.save`. Never point it at real player data. Import once before running. The script runs unattended in Godot's headless mode, starts the configured main menu, advances the tutorial with input events, and uses the actual game rules for the person, puzzle, invitation, days, and Sunday screen. It selects menu and puzzle buttons through their `pressed` signals and delivers a mouse event to the target person's hitbox; it therefore does **not** verify rendered coordinates or physical hit-testing for those controls. It seeds the random stream for repeatability and runs at 4× game speed after the lesson in the full-week check. It does not inject lesson completion or day outcomes.

```sh
XDG_DATA_HOME="$(mktemp -d)" godot --headless --path . --script res://dev/playtest.gd
XDG_DATA_HOME="$(mktemp -d)" godot --headless --path . --script res://dev/playtest.gd -- --save-check
XDG_DATA_HOME="$(mktemp -d)" godot --headless --path . --script res://dev/regressions.gd
```

The first command should finish with `PASS: full week complete`, including a named lesson, pamphlet outcome, and Sunday accounting trace. The second exercises the pending invitation and resolved outcome through the main-menu load screen, then checks missing and malformed saves. Both return a nonzero exit on an assertion failure. Run a rendered playtest as well to inspect layout, collision picking, animation, and readability.

Manual checklist: fresh menu and names → tutorial movement, companion and plane → field conversation and area-book record → lesson and pamphlet → retire to next-day outcome → reload → Sunday accounting → return to menu. Check rejection, cancellation, both follow-up outcomes, and restarting with a fresh week. Existing legacy line-oriented saves are not migrated; the load screen marks them unsupported and does not overwrite them.

The focused regression uses a direct field fixture, button signals, seeded randomness and an artificially low person level to exercise cancellation and both commitment outcomes; it is not a player-input playthrough. See `dev/rendered-playtest.md` for the rendered run and remaining gaps.
