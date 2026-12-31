> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

### DIRECTION FROM THE ANIMATOR. POSITION FROM THE MESH. NEVER A REST ANGLE IN CODE.

The two halves of a grip fail differently and are fixed from different places.

- **Direction** is the animator's decision. Take it from the derived grip - the
  matrix measured in the same Blender scene the contact sheets were rendered
  from - and let nothing in code override it.
- **Position** is geometry. Construct it so the handle end lands on the hand.
  Do not take it from the derived translation, which describes the weapon's
  centre in a frame the imported part is not in.

**A rest angle invented in code is the single most expensive mistake in this
build.** It rotates the weapon in the HAND's frame, so every authored swing then
renders with the blade somewhere the animator never put it: One game's glaive swung through `M1_A` with its head in the air while the Blender sheet for that
same clip brings the head down, leading. It looked defensible - the weapon
tracked the hand, the grip point was exact, the rest pose read well - and it
quietly broke all eleven clips. The complaint it produces from a player is that the
weapons do not rotate properly during the animations, and no amount of staring
at the weld will find it, because the weld is not where the error is.

**The derived rotation arrives rotated, and it is NOT the GLB importer.** That
was three separate explanations on this project and all of them were wrong. It
arrives rotated because the animation specs rotated the GRIP BONE by a different
amount per weapon when they built each prop - one glaive spec used
`grip_bone.rot = [0,0,0]` and the katana's `[-90,0,0]` - and that rotation is baked
into the derived matrix. **Carry `grip_bone.rot` through to the engine and undo
exactly it.** One line, derived from data you already have, no per-weapon
constant to verify, and it is the difference between a polearm carried head-up
and one dragging its blade at the wielder's feet.

**When the metric and the reference disagree, the reference wins.** The
through-the-body count ranked a katana held straight out in front at 0 and the
authored 45-degree low guard at 2. It is a good metric for "is the pole through
the character's arm" and it is not a substitute for what the animator drew.
