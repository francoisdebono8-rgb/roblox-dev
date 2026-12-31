> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

## Placement verification

Three checks, and they answer different questions. Only the third can catch a
prop in the wrong place.

| Check | Question |
|---|---|
| `prove.py` | is the SPEC playable? |
| `luau/verify_build.lua` | is the PLACE well formed - anchored, foldered, spawns grounded, no default-grey parts, collidable meshes colliding? |
| **`luau/verify_placement.lua`** | **does the place match the spec, instance by instance?** |

`verify_placement.lua` re-fetches the payload the map was built from and diffs
every instance against it, reporting missing, misplaced, floating and clipping
props. Set `PORT` to the `serve_map.py` port. `luau/verify_ground.lua` checks
that nothing - part or terrain voxel - sits on y=0. **Verify after every build.**
Target is `MISPLACED=0, worstDelta=0.000`.

**Meshes are why placement verification exists.** A Part is placed by CFrame and
is either right or obviously wrong. A Model is placed by its PIVOT, and:

> **A Model's pivot is its bounding-box centre ONLY while it has no
> PrimaryPart.** Set one and the pivot silently becomes that part's centre, so
> every placement shifts by however far that part sits from the middle.

Setting `PrimaryPart` on the cached assets put **all 176 mesh props out by up to
16 studs**, with nothing erroring and every part correct. A wide screenshot did
not show it. The fix is to never trust the pivot: orient the model, read
`GetBoundingBox()`, then translate the measured difference.

```lua
inst:PivotTo(CFrame.Angles(0, math.rad(yaw), 0))
local cf, size = inst:GetBoundingBox()
inst:PivotTo(inst:GetPivot() + (target - cf.Position))
```

The same run also caught four market stalls floating 12.8 studs over the plaza -
a height carried over from a different map's spec - and seven props clipping
into other props, which `_prune_scatter_collisions` in `spec.py` now removes at
resolve time.

### Measure in world space

`Model:GetBoundingBox()` returns the box **in the model's own frame**. Rotating
a model does not change the `size` it reports. Auditing a boundary ring with it
"proved" that every east and west segment had a 21-stud gap between it and its
neighbour, and that the ring was unrotated. Both were false: in world space the
segments measure 17.7 x 43.0, correctly turned, and overlap by 4 studs.

To audit a placement you must build the **world AABB** from part corners:

```lua
for _, d in ipairs(model:GetDescendants()) do
    if d:IsA("BasePart") then
        for _, sx in ipairs({-0.5, 0.5}) do  -- and sy, sz
            local w = d.CFrame:PointToWorldSpace(Vector3.new(
                d.Size.X * sx, d.Size.Y * sy, d.Size.Z * sz))
```

A wrong measurement is worse than no measurement: it sends you rewriting code
that was already correct. **And beware bucketing by proximity.** Classifying
segments into sides with `math.abs(c.Z + 226) < 40` puts the corner segments of
the east side into the north bucket, which makes one side look short and another
look long. If a per-side statistic looks lopsided, suspect the classifier first.

---
