---
name: roblox-animation
description: "Animer un personnage Roblox (R15 ou R6) dans Blender sans l'ouvrir, à partir de poses en JSON, contrôlées par des chiffres puis une planche. Aussi quand un membre se détache ou saute d'une image à l'autre."
---

# Roblox animation, headless

> **First time on this machine?** Read `LOCAL.md` in this folder. If it does not exist, run the
> `roblox-skills-setup` skill (or copy `LOCAL.template.md` to `LOCAL.md` and fill it in).
> `LOCAL.md` holds your paths and tool locations; it is yours and is never shared.

Author animation as **data** (a JSON spec of poses over time), bake it into a real
Blender Action, render it, and **look at the result** before believing it.

The loop is: **author → render every frame → tile into a contact sheet → look →
correct → repeat.** Everything here exists because some step of that loop caught a
failure that every other check missed.

## Read this first: the trap that wastes the most time

**Most Roblox rigs ship a Blender Action holding their rest pose.** Blender
**re-evaluates that Action during render**. So if you set pose values and then
render:

- every numeric probe reports your pose applied perfectly
- every rendered frame shows the rig's default pose
- the data and the image never reconcile, and there is no error

Clearing the Action does not help either, because **that Action IS the rest pose** —
clear it and the limbs collapse into the torso.

**The fix: insert KEYFRAMES into that same Action**, then `frame_set()` per frame
and render. The animation then *is* the Action, nothing can overwrite it, untouched
bones hold their rest values by constant extrapolation, and you end up with a real
Action — which is what a Roblox export needs anyway. `scripts/anim_render.py`
already does this.

Full list in `references/traps.md` — 28 of them. Read it before debugging anything.

## Author in FK. Not IK.

Read [sections/01-author-in-fk-not-ik.md](sections/01-author-in-fk-not-ik.md) when you get there (1994 characters).

## Make it look like Roblox, not like the reference

- **30 FPS**, and a combat move runs **0.3–0.7s**. The Animation Editor's default is
  30fps. Real-life timing is far too slow for a game. Take
  the **mechanics** from how the move really works; take the **timing** from Roblox.
- **Five poses**: idle, anticipation, contact, follow-through, recovery.
- **Ease per segment** — `"ease": "in"` to accelerate into the strike, `"out"` to
  settle. A fixed smoothstep decelerates into every keyframe, so the strike eases to
  a stop at its own contact frame and the whole thing reads mushy.
- **Exaggerate.** Real Roblox combat animation goes well past human range and reads
  off the silhouette.
- **Render plain grey** (`"plain": true`). A busy avatar texture turns a blocky rig
  into an unreadable jumble and you end up debugging the costume instead of the pose.
  Real Roblox animations are showcased on a plain dummy for exactly this reason.

**`references/pose-recipes.md` has the actual numbers** — measured angle tables for
guard, anticipation, chamber, contact and follow-through, the timing skeleton, and
the two rules that catch people out (shoulder + elbow must stay under ~120 total;
a high kick needs `UpperLeg X` past −120 or the leg merges with the torso). Start
from those and adjust against the preview. Do not re-derive them.

## Be fast — measured, not guessed

The whole loop is **seconds**. If a pass takes minutes, something is wrong.
Measured on a mid-range PC, one animation of 24–36 frames:

| stage | time | notes |
|---|---|---|
| Blender loads the rig | **0.7s** | startup is never the problem |
| numeric probe (whole FK control map) | **0.1s** | ask the rig questions with numbers |
| preview render (`"preview": true`) | **4–6.5s** | 1 view, 320x240, 1 sample |
| full render, 2 views @ 640x560 | **9–17s** | do this once, at the end |
| GIF encode | **0.3s** | |
| `to_roblox.py` → Luau | **0.1s** | |
| build + verify in Studio | **one `execute_luau` call** | |

**Machine time for a finished, in-Studio animation: well under a minute.** What
actually costs time is *authoring iterations*, so spend them on the preview and
never on the full render. With `references/pose-recipes.md` to start from, a
second move should land in 1–3 previews — the punch in `references/` was right on
the **first** try. The wave example was NOT: it passed every number and still read as a
hand on the head, and it took a human eye to say so (fixed 2026-10-23). Numbers prove the
pose matches the spec; only looking proves the spec is the right move.

`"report": true` prints every joint's position at each beat: when a pose looks
wrong it names the joint in one run instead of five render passes of guessing.

**Do not render to answer a question a probe can answer.**

## Non-negotiables

Each is here because skipping it shipped something broken that looked fine:

1. **Never trust a run that exited 0.** `anim_render.py` asserts rig integrity per
   frame, asserts the frames were written, and hard-exits non-zero otherwise.
2. **Look at the frames.** Every pass.
3. **With a reference, build the side-by-side and judge on that** — never on the
   render alone.
4. **Inspect the finished GIF itself**, not the PNGs you encoded it from.
5. **Never relax a tolerance to turn a red light green.** Fix the spec.

## Workflow

Read [sections/02-workflow.md](sections/02-workflow.md) when you get there (6599 characters).

## An authored clip breaks the ones you did not author

Roblox's default `Animate` script plays idle, walk, run, jump, fall and climb at
**Core** priority. Anything you author and play at `Idle` or above **masks them
on every joint it poses**, for as long as it is playing.

So a full-body idle loop - the correct fix for a character standing there with a
weapon - stops the legs from moving when the player walks, because your clip is
posing the legs at a higher priority than the walk cycle. It looks exactly like
"the walk animation is missing", and it appears only on the character you
authored the idle for, which makes it read as a problem with that character's
weapon.

**Pick one and say which:**

- author the idle at **`Core`** priority, so the default walk still wins; or
- **do not pose the legs** in it - author only the arms and torso and let the
  default locomotion drive everything below the hips; or
- **author the locomotion set too** (walk and run at `Movement`), which is the
  only option if the carry pose has to change how the character walks.

**And check it, per character, in a playtest:** stand still, walk, run, jump,
land. Watch the LEGS. This costs about fifteen seconds per fighter and there is
no static check that can see it - the clip is correct, the rig is correct, and
the defect only exists while two clips are playing at once.

## R15 vs R6

**Prefer R15.** R15 has elbows and knees, so it has a joint for every angle a
reference shows, and FK maps one control bone to each.

**A custom-mesh R6 rig with no .blend** (rigid GLB parts + probed Motor6D C0/C1): author in
joint space with `scripts/r6_clip.py` (renders the real parts through the exact Motor6D chain,
grounds the root per key, reports foot y / stance slip / limb overlaps) and emit Luau with
`scripts/r6_luau.py` (verbatim Pose CFrames, R15 specs too, one replaced-wholesale folder).
Conversion lives in `scripts/r6_joint.py`. See traps 39-40.
A **standard R6 avatar** works the same way (proven 2026-10-22): probe the six Motor6Ds of a
`CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R6)` dummy (they exist in edit
mode), build box GLBs at the real part sizes at the chain's rest centres, and write rig.json;
the clip played in Studio matched the render at the contact key to 0.00002 studs.

R6 limbs are **rigid single blocks with no elbow**. A folded boxing guard is not a
pose R6 can hold at all; asking for it raises the whole arm. Use R6 only when the
game requires it, and expect stiff pose-to-pose motion — which is R6's native look,
not a defect.

## Getting it into Roblox — the full pipeline

Read [sections/03-getting-it-into-roblox-the-full-pipeline.md](sections/03-getting-it-into-roblox-the-full-pipeline.md) when you get there (3206 characters).

## Free library fallback

If authoring is not converging, the Creator Store carries free R15 animations and
`search_asset` finds them — free, pre-licensed, no quota, no upload, no moderation,
and already an Animation asset ID. Under an unattended-agent rule, an agent
searching and selecting is not a human intervention.
