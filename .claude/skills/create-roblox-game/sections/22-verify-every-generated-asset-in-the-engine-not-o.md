> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

### VERIFY EVERY GENERATED ASSET IN THE ENGINE, NOT ONLY IN ITS OWN TOOL

An asset can be perfect in Blender and wrong in Roblox, because the transfer
changes axes, scale and parenting. Measured: a grip DERIVED correctly in Blender,
whose contact sheets showed the sword sitting properly in the hand, put the blade
through the floor in game - the derivation was right and the axis assumption
across the glTF import was not. The animation worker had even flagged that exact
assumption as untested.

So for every asset class, the run must see it **in the engine, on a character,
mid-motion**:

- **weapons and anything else welded to a limb**: see "ATTACHING ANYTHING TO A
  BODY PART" above - declare held vs worn, assert the right constraint, and put
  the camera on the body part. Attached, at the right offset AND the right
  angle, at rest and at the top of a swing arc. Roblox's default idle hangs the arms down, so a long
  weapon needs a rest pose or a tilt or it clips the floor.
- **animations**: playing on a real character with the real weapon, not the bare
  rig. Judge from frames.
- **VFX**: actually firing. **Grep the game for every effect name in the
  manifest** - on this project FOUR of eleven were referenced by nothing,
  including both always-on effects, so a solo playtest showed no effects at all
  and the reasonable conclusion was that VFX were broken. They were never called.
- **UI**: at the real viewport size, in PLAY, with a character alive.
