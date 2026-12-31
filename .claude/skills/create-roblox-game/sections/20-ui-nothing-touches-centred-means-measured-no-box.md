> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

### UI: NOTHING TOUCHES, CENTRED MEANS MEASURED, NO BOX ROUND A BUTTON

Three defects a player names in one second and no property-tree check can see.
`roblox-ui` enforces all three in `verify_ui.py`; the orchestrator must not accept
a UI deliverable that has not run it.

- **Elements must never touch.** 8px minimum between siblings at the reference
  resolution. Overlap is a failure. Anything deliberately on top says so
  (`"overhang": true`), so an unexplained overlap is always a bug.
- **Centred is a measurement.** Compare the rendered centre against the parent's.
  A `0.5` scale position with no `0.5` anchor lands the element half its own size
  off centre and looks almost right.
- **No frame draws a box around its child.** A container that only positions
  something must be transparent; an opaque one hugging a single child within 6px
  is the classic box-around-the-button defect.

Judge these from the RENDERED page at the real resolution. A mockup is drawn from
the same numbers as the layout, so it agrees with the layout by construction -
including when both are wrong.
