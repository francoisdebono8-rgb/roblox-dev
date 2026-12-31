> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

### VERIFY AGAINST THE CONSTRAINT, NOT A PROXY YOU CAN MEASURE EASILY

A check that cannot fail when the defect is present is not a check. Three of
these shipped on one project, each one reported as a pass:

| the question | the proxy I measured | what the proxy cannot see |
|---|---|---|
| is the weapon IN THE HAND | its lowest point vs the floor | a weapon floating a stud out to the SIDE - height is unchanged |
| did the UI change reach the game | the build printed success | the build wrote to `mockups/` and Rojo serves `src/StarterGui` |
| does the ability work | the swing animation played | the client animates on input; the server had rejected it |

**Write the check as the thing that must be true**, in the units of the thing
itself:

- a grip: the weapon's grip point IS the hand's origin. One 3D distance, and it
  is zero or the grip is wrong. `GRIP_ERR=0.000`.
- a synced file: the SOURCE in Studio contains the string you just wrote.
- an accepted action: the SERVER says it accepted it.
- damage: the VICTIM's own health bar moved.

**Then assert it in the code**, not only in the session. `FighterService`
computes the grip error at attach time and warns above 0.05 studs, so the next
regression announces itself in the Output window instead of waiting to be
noticed in a screenshot. A check that only exists in a transcript protects one
run; a check in the code protects every run after it.

**And when you generate a picture as evidence, LOOK at it.** A screenshot was
cropped, captioned "gauntlet on the fist, glaive held level" and sent, and both
weapons were visibly wrong in the image being captioned. Read your own evidence
before you attach a claim to it - at full resolution, zoomed onto the thing you
are asserting, not at thumbnail size.
