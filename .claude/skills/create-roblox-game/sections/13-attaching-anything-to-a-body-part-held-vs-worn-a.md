> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

### ATTACHING ANYTHING TO A BODY PART: HELD vs WORN, AND CHECK THE RIGHT ONE

Weapons, tools, carried items, armour, hats, backpacks - anything welded to a
limb - come in two kinds with **different geometric requirements**. Getting the
kind wrong produces something that is attached, passes a coincidence check, and
still looks broken. This cost three consecutive handovers on one project.

| kind | the requirement | example |
|---|---|---|
| **held** | the item's GRIP POINT coincides with the body part's origin, and the item extends away from it | sword, polearm, gun, torch |
| **worn** | the body part is INSIDE the item - the item CONTAINS it, so its centre sits on the part | gauntlet, glove, bracer, helmet, boot |

**Declare the kind per item.** Do not infer it. A gauntlet treated as "held" put
its wrist cuff at the hand and hung the whole item downward, so it dangled past
the fingertips beside the leg - and the grip-point check read a perfect 0.000,
because for a worn item the grip point is not the thing that has to be right.

**Build the transform from the part that is actually in the engine.** An
exporter's derived matrix describes the asset in the exporter's frame; the
importer may rotate it. On this project `grips.json` recorded a glaive as
(0.99, 3.02, 8.60) - long axis Z - while the shipped MeshPart measured
(0.99, 8.60, 3.02) - long axis Y. Only ONE thing survives that safely: a SCALAR
distance such as grip-to-centre. Take the axes from `Part.Size` and assert which
one is the length, rather than reading a column out of the derived matrix.

**A worn item must be BIGGER than the part, and it must be checked as a VOLUME.**
Two separate mistakes hide here and both shipped:

- *Size.* Armour sits ON TOP of a limb, so its cross-section has to exceed the
  limb's. The gauntlet shipped at 1.00 x 1.70 x 1.02 against an R15 arm whose
  cross-section is exactly 1.00 x 1.00 - a margin of ZERO. Its bounding box was
  flush with the arm and, because a fist mesh does not fill its own box, the
  visible armour was NARROWER than the limb. Derive the scale from the two parts
  in the engine and grow the item until it clears by a margin; never type it:

  ```lua
  local need = math.max((part.Size.X + 2 * MARGIN) / item.Size.X,
                        (part.Size.Z + 2 * MARGIN) / item.Size.Z)
  if need > 1 then item.Size = item.Size * need end   -- uniform, only ever grows
  ```

- *Check shape.* Asking whether the part's ORIGIN is inside the item is a
  point-shaped answer to a volume-shaped question - it passes while most of the
  limb hangs out. Test all EIGHT CORNERS of the part.

**Assert the requirement in code, at attach time, per kind:**

```lua
if style == "worn" then
    -- EVERY CORNER of the part must be inside the item, not just its centre
    local half, reach, worst = item.Size / 2, part.Size / 2, 0
    for _, sx in { -1, 1 } do for _, sy in { -1, 1 } do for _, sz in { -1, 1 } do
        local c = c0:PointToObjectSpace(Vector3.new(sx * reach.X, sy * reach.Y, sz * reach.Z))
        worst = math.max(worst, Vector3.new(
            math.max(0, math.abs(c.X) - half.X),
            math.max(0, math.abs(c.Y) - half.Y),
            math.max(0, math.abs(c.Z) - half.Z)).Magnitude)
    end end end
    if worst > 0.01 then warn(...) end
else
    -- the grip point must BE the part's origin
    local grip = (part.CFrame * c0 * CFrame.new(0, -gripToCentre, 0)).Position
    if (grip - part.Position).Magnitude > 0.05 then warn(...) end
end
```

**A WORN ITEM MUST HIDE THE LIMB IT REPLACES, AND ONLY A SCREENSHOT PROVES IT.**

Growing the item is not enough. A gauntlet mesh is an OPEN RING at the cuff, and
an R15 hand is a solid 1.00 x 0.30 x 1.00 slab - so the slab shows THROUGH the
opening no matter what. Proved by sweeping five offsets at two scales with a
bright green hand proxy inside the real mesh: green above the cuff at negative
offsets, green below it at positive ones, never covered at any combination.

**And hide EVERY limb it covers, not just the one it is welded to.** The
gauntlet is 2.20 studs tall and reaches well up the forearm, so hiding only the
hand left the LOWER ARM running straight through it. Which limbs those are is
MEASURED - the fraction of each limb's volume inside the item - never listed:

```lua
for _, limbName in ARM_CHAIN do                    -- hand, lower arm, upper arm
    local limb = character:FindFirstChild(limbName)
    if limb and coveredFraction(limb, item) >= 0.85 then limb.Transparency = 1 end
end
```

On an R15 arm that hides the hand (100% covered) and the lower arm (90.5%) and
leaves the upper arm (0%) alone, so no gap opens at the elbow. Restore the whole
chain whenever the item is removed or swapped, or a later sword inherits an
invisible arm.

**The coverage rig - build this, it takes one minute and it is the only honest
check.** In EDIT mode, away from the map:

1. build proxy parts at the REAL limb dimensions, measured from a running
   character (`RightHand`, `RightLowerArm`, ...), and colour the covered part a
   colour that cannot occur in the scene - bright green, magenta;
2. colour the neighbouring limbs skin tone, so an uncovered FOREARM does not
   read as a failure when only the HAND has to be covered;
3. clone the real mesh, apply the real transform, and lay out several offsets
   and scales side by side in one shot;
4. point the camera at them and `capture_screenshot`.

**Any proxy colour visible is a protrusion.** That is a pixel fact and nothing
else in the pipeline can produce it: bounding-box containment cannot see a mesh
with a hollow cuff, and a corner test cannot either. Both pass while the limb
pokes out.

This loop runs in edit mode in seconds, needs no playtest, no round timer and no
window juggling - which is the difference between iterating four times in a
minute and shipping the wrong answer three times over an afternoon.

**And know what the assertion does NOT cover.** It proves the item is ATTACHED
correctly. It says nothing about whether it is POSED sensibly, because that
depends on the animation the limb is in. Roblox's default idle holds the arms
straight down, and from that pose no transform can make a weapon look gripped by
a posed hand - the best available is "hanging plausibly". If a fighter needs to
look like it is holding something, that is a per-fighter IDLE ANIMATION, and it
is a separate piece of work from the grip.

**The verification, in this order, every time:**

1. compute the per-kind assertion and print it (`GRIP_ERR=0.000`, or
   `hand is inside the item`);
2. put the camera ON THE BODY PART, close, side-on, with nothing else in frame -
   not a wide shot of the character, where a hand-sized error is a few pixels;
3. look at that image at full resolution before claiming anything about it.

Step 2 is not optional. Every wrong version of this shipped after a wide
screenshot in which the defect was three pixels across and the numbers looked
perfect.
