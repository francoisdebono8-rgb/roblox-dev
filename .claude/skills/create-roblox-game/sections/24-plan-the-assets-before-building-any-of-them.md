> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

### PLAN THE ASSETS BEFORE BUILDING ANY OF THEM

**Stage 2b, and nothing downstream runs without it.** Before the first line of
code, enumerate what the game NEEDS - not as stage names, but per entity:

```json
"asset_plan": [
  {"entity": "Knight", "needs": [
    {"stage": "meshes",    "name": "KnightSword", "why": "visibly armed; the tier the player fights toward"},
    {"stage": "animation", "name": "KnightSwingA",     "why": "attack"},
    {"stage": "animation", "name": "KnightSwingB",     "why": "alternates with A so a fight is not one looping frame"},
    {"stage": "vfx",       "name": "KnightSlashTrail", "why": "reads the swing arc at distance"},
    {"stage": "sfx",       "name": "knight_swing",     "why": "the swing needs a sound or the hit lands silently"}
  ]}
]
```

Every row carries a **why**. That is not decoration: the reason is what makes an
unbuilt asset an obvious hole three hours later, when the row is still sitting
there unmatched.

`validate.py` requires `asset_plan`, checks every row names a real stage, an
asset and a reason, and **at handover reconciles every planned name against that
stage's manifest.** A stage can be `done`, its artifact can exist, and the
Knight's sword can still be missing from it - that is now a FAIL.

**Why this is the root fix, and the `skip` check was only the symptom.**
Measured 2026-09-02: a run shipped without meshes, animation or VFX, and every
gate agreed. The skip check was added, and it would have caught that particular
run. But it would not have caught a run that built *three of four* swords, or one
that gave every enemy the same single attack animation. The deeper fault was that
**nothing ever wrote down what the game needed**, so "meshes" was an activity
that could be declined rather than four named swords that would visibly be
absent. A pipeline that lists only stage names cannot tell a skipped stage from a
finished one, and cannot tell a half-finished stage from either.

Plan first, and skipping stops being a decision anyone can make.
