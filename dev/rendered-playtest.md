# Rendered playtest, PR 9

On Godot 4.7.2 in the Cloud Linux desktop, with a fresh isolated user-data directory and normal speed, using desktop mouse and keyboard (no injected gameplay outcomes):

1. New Game → Smith/Jones → tutorial dialogue → clicked ground to move → clicked companion → walked into plane → Day 1 field.
2. A person declined; dialogue ended and the People list was empty. Clicked General Leefoos; the accepted conversation produced one named record. Clicked him again to open teaching.
3. Selected Restoration, matched all seven words in 3 Nephi 27:7 by clicking words and blanks, and clicked Read a pamphlet. The record showed Invited.
4. Retire Early advanced to Day 2; the record showed Keeping. Retire Early advanced through Days 3–6 to Sunday, which showed zero at church. Accounting showed one new person and zero at church. Finish returned to the main menu; New Game showed blank name fields.

This run did not verify the new week after entering names, the alternate commitment outcome, cancellation, or a nonzero Sunday attendance. It was performed on commit 201cfa7 before the follow-up shader and short ending-label changes. The original ending text and Finish button text were visibly clipped; the follow-up shortens them. The headless tests exercise the follow-up changes but do not validate their visual layout.

## Targeted current-head recheck

On Godot 4.7.2 with an isolated test save derived from the automated run and edited to day 6, the normal Load Game menu was used, followed by normal mouse input to view the General Leefoos conversation icon, retire early, open Sunday accounting, and view the ending. This is a targeted visual check, not a fresh-week run. At 50bcd57 the icon rendered and the new Week complete!/Finish labels fit, but JSON-restored counters appeared as decimals, clipping the level value. The follow-up restores integral counter/level types and formats the save-list day as an integer. Repeating the same fixture check with that fix showed the icon, Week complete!, counts 1/0, level 1, and Finish fully visible at 1280×720. The rendered log contained no shader or shader-compilation warning; this desktop used the dummy audio fallback. The person-at-church outcome remains untested and is unreachable through the exposed pamphlet-only invitation.
