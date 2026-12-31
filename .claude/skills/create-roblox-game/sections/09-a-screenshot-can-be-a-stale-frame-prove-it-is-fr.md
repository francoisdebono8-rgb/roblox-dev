> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

### A SCREENSHOT CAN BE A STALE FRAME. PROVE IT IS FRESH BEFORE BELIEVING IT.

**Studio's viewport can stop redrawing geometry while its chrome keeps updating,
and `capture_screenshot` will hand you the frozen frame with no indication that
anything is wrong.** Measured 2026-09-09: three consecutive screenshots came back
byte-identical - down to a stuck tooltip - across two camera moves and 897
instances being created. Reading them as evidence produced a confident, wrong
"the map is still boxes" that survived several rounds of investigation. The
meshes had been there the whole time.

**Put a changing witness in every frame you intend to reason from.** Anything
that must differ shot to shot - a wall clock in the corner of the screen, a
counter you increment, the mouse moved to a new position. If the witness has not
moved, the frame is stale and the picture is not evidence.

**And a plugin can be attached to a DIFFERENT DataModel than the one on screen.**
Same session, same day: `execute_luau` reported `selection=0` while the viewport
showed dozens of parts outlined in blue, and reported 897 MeshParts in a map that
visibly had none. Studio was holding a second DataModel from an interrupted
playtest. **Two cheap ways to catch it before it costs an hour:**

- Ask for something you can also see, and compare. Selection count against
  visible outlines is the fastest one.
- `RunService:IsRunning()` against what the toolbar shows.

When they disagree, stop investigating the game and restart Studio. Nothing you
measure in that state means anything. Symptoms: `start_playtest` answering "a
test is already running" while the editor sits in edit mode; toolbar clicks
raising tooltips but never activating; `stop_playtest` reporting success with no
effect.
