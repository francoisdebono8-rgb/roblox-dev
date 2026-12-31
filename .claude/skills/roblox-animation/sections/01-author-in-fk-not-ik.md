> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

## Author in FK. Not IK.

A Roblox `KeyframeSequence` is **a tree of per-joint rotations**, one per Motor6D.
That is FK. Every R15 rig ships one control bone per joint to match. Drive the
character with IK targets and you are round-tripping through a solver Roblox never
asked for, and paying for it:

- **position-only IK targets leave limb ROLL free**, so blocky Roblox parts present
  whatever face the solver picks and snap between frames. On a textured avatar that
  reads as **colours changing instantly** — the symptom that makes an animation look
  buggy
- **the solver hops between equally-good branches** frame to frame, so limbs pop
  while every frame still verifies perfectly
- it is slow

FK has no branches, no singularities, no roll ambiguity, is exactly 1:1 in degrees,
and exports straight to Roblox.

**Most rigs ship in IK mode**, which makes every `FK_*` bone read as inert. Flip the
switch — do not conclude FK is dead:

```json
"properties": {"ARM_IK_FK.L": 0.0, "ARM_IK_FK.R": 0.0,
               "LEG_IK_FK.L": 0.0, "LEG_IK_FK.R": 0.0}
```

Measured on a free community R15 rig, and pleasantly uniform: every limb rests pointing
straight **down**; on every `FK_*` bone **X negative swings forward, Z positive
swings to the character's right**, 1:1 in degrees, **identical on both sides** — no
mirror inversion. Child angles are relative to the parent.

The general lesson, whatever rig you use: **if a control bone is inert, look for a
switch that disables it before writing it off.** Rigify-style R15 rigs carry
`ARM_IK_FK` / `LEG_IK_FK` custom properties that default to `1.0` (IK). Set them to
`0.0`, key them (so `frame_set` cannot flip them back), and author in FK. The
direction conventions above were measured on one rig; `calibrate_rig.py` and
`sweep_control.py` re-measure them on yours, so run them on any rig you have not used.
Your rig's `.blend` path goes in `LOCAL.md`.

Reach for IK only when a limb must hit an exact world point. Then read traps 12–15.
