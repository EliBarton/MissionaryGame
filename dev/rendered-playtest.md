# Rendered playtest, PR 9

On Godot 4.7.2 in the Cloud Linux desktop, with a fresh isolated user-data directory and normal speed, using desktop mouse and keyboard (no injected gameplay outcomes):

1. New Game → Smith/Jones → tutorial dialogue → clicked ground to move → clicked companion → walked into plane → Day 1 field.
2. A person declined; dialogue ended and the People list was empty. Clicked General Leefoos; the accepted conversation produced one named record. Clicked him again to open teaching.
3. Selected Restoration, matched all seven words in 3 Nephi 27:7 by clicking words and blanks, and clicked Read a pamphlet. The record showed Invited.
4. Retire Early advanced to Day 2; the record showed Keeping. Retire Early advanced through Days 3–6 to Sunday, which showed zero at church. Accounting showed one new person and zero at church. Finish returned to the main menu; New Game showed blank name fields.

This run did not verify the new week after entering names, the alternate commitment outcome, cancellation, or a nonzero Sunday attendance. It was performed on commit 201cfa7 before the follow-up shader and short ending-label changes. The original ending text and Finish button text were visibly clipped; the follow-up shortens them. The headless tests exercise the follow-up changes but do not validate their visual layout.
