> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

## Layout hygiene: the three things a human notices in one second

These are the complaints a player makes about a UI that passed every other check
on this list, and they are now enforced by `verify_ui.py` rather than left to
taste. They are measured on the RESOLVED rectangles at the reference resolution,
not read off the property tree, because every one of them is a rendering fact.

**1. ELEMENTS MUST NEVER TOUCH.** Minimum 8px between siblings at the reference
resolution; an overlap is a failure, a gap under 8px is a warning. Two controls
with no space between them read as one control with a line through it, and at the
smallest supported scale a 1px gap is a 0px gap. Anything meant to sit on top of
something else - a sweep over a cooldown dial, a value over a bar - declares
itself with `"overhang": true`, so that "these overlap" always means either a bug
or a decision somebody wrote down. Checks: `sibling_overlap`, `sibling_gap`.

**2. CENTRED IS A MEASUREMENT, NOT A PROPERTY.** An element that asks to be
centred has its rendered centre compared against its parent's, to 1.5px. The
classic Roblox bug is a `0.5` scale position with no `0.5` anchor: the element
lands **half its own size** off centre, which looks almost right, and it is
exactly the error the checker names when it sees it. Never eyeball centring off a
mockup - the mockup is drawn from the same numbers that are wrong. Check:
`off_centre`.

**3. NO BOX DRAWN AROUND A CONTROL.** A frame that exists only to position
something must be `"transparent": true`. An opaque container hugging one child -
within 6px on every side - is not a container, it is an outline nobody asked for,
and it is the box-around-a-button defect. The same
applies to a bar's track hugging its fill. If a control needs a visible border,
that is a stroke or a padded panel with a stated padding, not an accidental
wrapper. Check: `wrapper_box`.

**A note on what these checks cost.** They fire on layouts that were signed off
by eye and by every other gate, which is the point - but a warning is not a
licence to widen every gap to 8px mechanically. Read what it names, then either
fix the spacing or declare the overlap. What is not acceptable is leaving it
unexamined because the page "looks fine" in the mockup at 1280x720.
