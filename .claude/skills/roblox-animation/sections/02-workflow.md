> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

## Workflow

### 1. Calibrate the rig (any rig you have not used)

```bash
blender --background <rig>.blend --enable-autoexec --python scripts/calibrate_rig.py
blender --background <rig>.blend --enable-autoexec --python scripts/sweep_control.py -- FK_UpperLeg.R:rot TORSO:rot
```

`calibrate_rig.py` reports the deform vs control armature, the Action trap, the
**IK/FK switch state**, and which controls actually move something.
`sweep_control.py` gives each axis's direction, sign and usable range — it measures
bone *direction* as well as position, so rotation-only controls are not missed.

If the `FK_*` bones read inert, that is the IK/FK switch, not a dead rig.

### 2. Author the spec

`fps`, `duration`, `w`, `h`, `margin`, `views`, `properties`, `plain`, `preview`,
`report`, and `keyframes[]` of `{t, ease, bones: {Bone: {rot|loc|target|aim}}}`.

`rot` is what you want almost always. `loc` for controls with no end effector
(`ROOT`). `target` / `aim` are the IK escape hatch — see traps 12–15.

Three things that go wrong every time if you forget them:

- **FK child angles compound with the parent.** Shoulder 50° + elbow 70° puts the
  forearm 120° from vertical, pointing up over the shoulder. Keep shoulder + elbow
  under ~110° for a guard.
- **Lean and twist go on `UpTorso`**, which drives only the upper body. `TORSO`
  drives the legs too, so leaning it tips the figure over and slides the planted
  foot. The rig also *amplifies*: `X = +15` swings the head 23°.
- **Counter-rotate the support ankle**, `FK_Foot.X ≈ -(FK_UpperLeg.X +
  FK_LowerLeg.X)`, or the foot tilts with the leg and the character looks like it is
  standing on a slope.

See `references/example-fk-roundhouse.json` (0.8s kick) and
`references/example-fk-punch.json` (0.5s cross), plus `references/pose-recipes.md`.

### 2a. IF A PROP IS IN THE HAND, RESEARCH HOW IT IS REALLY HELD. FIRST.

**This step happens BEFORE you author a keyframe, and it is not optional.** The
moment a clip has a weapon or a tool in it, "does the pose read" stops being a
question about the rig and becomes a question about that object, which is a fact
about the world and not something to infer from a matrix.

The failure this exists to prevent, from a real build: a glaive was authored with
its head DOWN at the wielder's hip. Every downstream stage then did its job
perfectly - the engine reproduced the authored grip, the pose strip matched the
contact sheet frame for frame, grip error 0.000, zero samples of the weapon
inside the body - and the game shipped a polearm carried upside down. **A wrong
pose authored here is invisible to every check after it, because every check
after it is measuring agreement with THIS.** When a human finally
looked, the verdict was that it was upside down. They were right, and the cost was
an entire session downstream of a decision made in ten seconds here.

Before authoring:

1. **Search for how the weapon class is carried and used.** Photographs of
   practitioners, not concept art, not other games. Ten seconds of reading beats
   four rounds of guessing at numbers.
2. **Write the answer into the spec as `_intent`,** as a sentence about the
   weapon: "head up, shaft crossing the lead shoulder", "blade angled up and
   forward from a lowered hand". That sentence is what the contact sheet gets
   judged against - see step 3.
3. **Sanity-check the obvious ones from the list below** before reaching for a
   search.

| class | at rest | in a swing |
|---|---|---|
| polearm, glaive, naginata, spear | **head UP** - shouldered, planted butt-to-ground, or at a guard with the blade at chest height or above. Never hanging at the feet | the head leads the arc; the shaft crosses in front of the body, never in the same vertical plane as the arm |
| sword | angled up and forward from a **lowered** hand, around +35 degrees. Straight down reads as dropped | edge leads; the wrist is not a hinge, the whole arm carries the arc |
| axe, hammer | head up or shouldered, the weight carried high | the head is the mass - it arrives last and it arrives hardest |
| fist weapon, gauntlet | worn, not gripped; a brawler's guard, both fists up | the hips drive it, not the shoulder |

**Hold the prop in a pose the wearer's own body could get into.** A one-handed
carry of anything longer than the character is tall does not sit in the same
plane as the arm, or it clips.

### 3. Render and verify

```bash
blender --background <rig>.blend --enable-autoexec --python scripts/anim_render.py -- spec.json out/
ffmpeg -start_number 0 -i "out/side_%03d.png" -vf "scale=240:-1,tile=6x6" sheet.png
```

The camera frames itself on the **whole animation's** bounds and solves its distance
from the field of view, so nothing leaves frame; `margin` (default 1.10) is the only
knob. Render **at least two angles** — a right-leg kick is invisible from the left.

**Then judge the sheet against the REFERENCE, not against itself.** Open the
`_intent` sentence from step 2a and check the sheet frame by frame against it:
is the head up, is the blade leading, does the shaft cross in front of the body.
A contact sheet only ever proves that the render matches the spec. It cannot tell
you the spec was right, and every stage downstream will treat it as ground truth
- so this is the last point in the pipeline where a wrong pose is cheap to fix.
If the sheet and the reference disagree, the reference wins and the spec changes.

### 4. Deliver a GIF, then check the GIF

```bash
ffmpeg -framerate 30 -start_number 0 -i "out/side_%03d.png" -framerate 30 -start_number 0 -i "out/tq_%03d.png" -filter_complex "[0]scale=420:-1[a];[1]scale=420:-1[b];[a][b]hstack=2,split[s0][s1];[s0]palettegen=stats_mode=diff[p];[s1][p]paletteuse=dither=bayer:bayer_scale=3" -loop 0 anim.gif
```

**Read the sheet ONCE, at the size you need and no larger.** A contact sheet is
the most expensive object in this pipeline: an image is re-sent on every later
tool call in the same context, so a full-resolution sheet read early costs
hundreds of thousands of tokens by the end of a run. Tile it down, crop to the
limb in question when that is the question, and do not re-open it to re-check
something you could have measured. Where a check can be a NUMBER - does the
weapon leave the hand, does it pass through a limb, what angle does it sit at -
make it a number and read one line of text instead.

Then pull frames back out of the finished GIF and look at them — motion reads
differently from stills, and encode settings fail silently:

```bash
ffmpeg -i anim.gif -vf "select='not(mod(n,2))',tile=4x3" -vsync 0 verify.png
```
