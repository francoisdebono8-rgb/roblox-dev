> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

## RULE ZERO: no shortcuts, ever

**Every effect is built to the best result possible. If an effect needs a
thing, make the thing.** A spell that is a creature gets a real creature mesh;
a weapon gets a real weapon; a book gets a real book; a new look gets its own
texture. Never substitute an existing generic piece (a beam, a blob, a box, a
reused texture) because it is quicker. Shortcuts are exactly what make effects
boring. This overrides time and token budget.

The failure that set this rule: a water-dragon spell shipped as a layered water
beam with a lumpy sphere for a head, when the spell is an eastern water dragon.
It needed a Blender dragon head, a serpentine segmented body that follows the
head's path, water textures for both, and was rebuilt that way (`sim/mesh/make_dragon.py`).

The audit that followed found the same stand-in in 29 effects, so check these first: craters painted as decals and rocks as flat sprites (use `crater()` + `debris()`), props as boxes (books, swords), a named weapon style with no weapons (a three-sword style needs three swords), a lance that is only a beam, a flower spell with petals but no flowers, a punch barrage whose fists are glow sprites. Sprites are fine as a LAYER (gravel, dust, sparks) on top of the real object, never instead of it.

Before calling any effect done, ask of every visible element: **"is this what
the effect actually IS, or a stand-in for it?"** List each stand-in and replace
it (Blender mesh, programmatic texture, new helper, new sim feature) before
rendering. If the sim cannot show what the effect needs, extend the sim.

A VFX effect is not an asset. It is about thirty numbers per layer plus a texture
reference. That single fact decides this skill's whole architecture: effects are
**definitions you own**, and with the generated textures and meshes, so is everything they draw.

---
