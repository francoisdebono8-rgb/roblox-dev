> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

### THE REST POSE IS AN IDLE CLIP. AUTHOR IT WITH THE FIRST WEAPON, NOT LAST.

Roblox's default idle holds the arms straight DOWN. No weld rotation makes a limp
downward hand look like it is gripping, so the first instinct is to tilt the
weapon in the weld - and that is the mistake above, which breaks every authored
clip to fix the one pose nobody animated. **Author an Idle instead.** Then the
weld angle is zero, the weapon is held because the HAND is holding it, and the
rest pose is tuned by moving the ARM.

Two things make this cheap:

- **Author it in the engine's joint space, not in Blender.** An idle is one
  static stance plus a breath. Writing it as R15 joint angles skips the export,
  the axis conversion and the import, and it is validated in the same pose strip
  that validates everything else - which renders the real rig with the real grip,
  and is better evidence than a Blender render anyway.
- **Start from the pose the other clips already end on.** Every attack in this project returns to the same neutral stance at its last keyframe. Building the
  idle on that stance makes the blend in and out of an attack seamless for free.

Then **sweep the arm, not the weapon**, and sweep it against numbers the strip
prints: the weapon's `pitch` above horizontal, how low the `hand` sits relative
to the hip, and the `wrist` angle between forearm and weapon.

```
Katana     arm at the side, hand at the hip, RightHand 120 -> blade +38 up-forward
Glaive     same hanging arm,                 RightHand 140 -> head  +57, well up
Gauntlets  a brawler: both fists up in a guard, not hanging
```

**ONE CLIP PER FIGHTER, not one shared clip.** With the authored grip the
weapon's angle is a consequence of the arm, and a sword, a polearm and a pair of
gauntlets are not carried the same way. A single shared stance was tried first:
it put the katana straight out along a raised forearm - `wrist = 180`, the lance
look - and no single set of angles fixes all three at once.

Priority `Idle` and looping, so Movement (walking) and Action (attacks) both
override it on their own.
