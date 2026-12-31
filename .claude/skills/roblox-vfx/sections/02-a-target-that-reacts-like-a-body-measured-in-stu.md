> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

## A target that reacts like a body (measured in Studio)

The proven module is `references/HitSystem.luau`. It drives a knock with a thrown, tumbling R6 body,
and every rule below fixed a defect seen in Studio:
- **Going limp takes three steps:** `PlatformStand = true`, then `ChangeState(Enum.HumanoidStateType.Physics)`,
  then `EvaluateStateMachine = false`. Disabling the state machine alone leaves the Humanoid balancing the
  body. That was the "pushed, then stands upright in the air" bug.
- **A lift VectorForce must include the HumanoidRootPart.** It is 2.8 of an R6's 12.6 mass, so without it
  every throw falls short.
- **Use collision groups.** Every effect part goes in an FX group: the kit folder, its `_Actors` model
  (hooked with DescendantAdded and workspace.ChildAdded) and the caster. The target goes in a target
  group, and the two groups do not collide. Kit debris was sapping the launch speed, and the caster's
  limbs were bumping the body.
- **A body resting upright is toppled.** It counts as resting below 2 studs/s for 0.25 s, or when upright
  (UpVector.Y > 0.35) below 5 studs/s for 0.4 s. An upright body gets a push plus an AngularVelocity at
  6 rad/s for 0.4 s, with a fallback get-up 1.2 s later.
- **The get-up is planted on the floor.** Raycast the floor (the arena first, then the terrain). Build
  the body's boxes from RootJoint and every Motor6D (C0 * C1:Inverse(), half Part1.Size). On every frame
  of the 0.5 s Quad Out rise, put the root where the lowest corner sits on the floor. Place the first
  frame at once, so there is no one-frame pop.
- **A stagger slide never takes the root below floor + 3.**
- **A ragdoll must be the last hit:** a later flinch re-anchors the body.
- **Between moves:** the director calls `HitSystem.recover(target)` and waits for `isStanding` (2 s cap),
  so the body gets up on screen, then holds max(0.3, 0.8 - elapsed) s before the next move.
- **The sim models the same body:** `w.foe` with modes stand, fly, down and getup. `phys_audit.js`
  checks it.
