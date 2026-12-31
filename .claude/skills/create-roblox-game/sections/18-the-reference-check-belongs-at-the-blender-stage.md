> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

### THE REFERENCE CHECK BELONGS AT THE BLENDER STAGE, NOT AFTER IT

Everything in the three sections above is about catching a wrong weapon pose in
the ENGINE. All of it is a backstop. **The place a wrong pose is cheap is the
animation stage, before a keyframe is authored** - and once it is authored wrong,
every later check confirms it rather than catching it, because every later check
measures agreement with the authored clip.

That is not hypothetical. A glaive was authored head-DOWN in Blender. The mesh
stage, the grip derivation, the engine weld and the pose strip then all did their
jobs perfectly: the game reproduced the authored grip exactly, grip error 0.000,
zero samples of the weapon inside the body, silhouette matching the contact sheet
frame for frame. It shipped a polearm carried upside down, and a human spotted it
in one second.

So the animation stage must, **before authoring**:

1. **Search for how that weapon class is really carried and used** - photographs
   of practitioners, not concept art and not other games;
2. **write the answer into the spec as `_intent`**, as a sentence about the
   weapon ("head up, shaft crossing the lead shoulder");
3. **judge its own contact sheet against that sentence**, not against itself.

`roblox-animation` carries this as step 3a and the corresponding rule in step 4.
The orchestrator's job is to refuse an animation deliverable that has no `_intent`
naming the carry, because that is the only evidence that the question was asked.

**A CONTACT SHEET IS NOT A REFERENCE FOR "NATURAL".** It proves the render
matches the spec. Treating it as ground truth for how a weapon is held is how the
error above survived four stages.
