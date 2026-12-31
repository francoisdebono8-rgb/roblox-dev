> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

## Round geometry and organic water

Roblox `Part.Shape` supports `Cylinder` and `Ball` at the same cost as a
`Block`, so a plaza, silo or well should never be a rectangle. Three measured
facts, and mixing any two of them causes a visible bug:

| Thing | Axis / rule |
|---|---|
| `Part.Shape = Cylinder` | axis along the part's **X**; diameter from `min(Y, Z)`. An upright cylinder needs a 90 degree roll about Z and swapped extents (the builder does this for `"shape": "cylinder"`) |
| `Part.Shape = Ball` | diameter from the **smallest** of the three components. **A squashed dome is impossible** - use a mesh |
| `Terrain:FillCylinder` | axis along the CFrame's **UP (Y)**. Do NOT rotate it |

The last two conventions disagree, and that cost two renders: rotating a
`FillCylinder` by 90 degrees to match the Part convention tipped a lake basin on
its side and pushed a grey dome up through the water. The prover treats every
shape as its bounding box, which is conservative.

A rectangular lake never reads as natural. Keep Terrain water - it has waves,
reflection, buoyancy and swimming that no part can fake - but fill it as a
**ring of overlapping cylinders around a lobed outline** (`"terrainWater": true,
"organic": true, "lobes": 7` on a part), not one `FillBlock`:

```lua
wob = 1 + 0.18*sin(a*lobes + 0.7) + 0.10*sin(a*(lobes+2) + 2.1)
```

**Fill the basin FIRST, as one piece, ending below the water.** Filling a rock
ring per lobe let each lobe's rock intrude into its neighbour's water and punch
grey slabs through the surface.

**One outline, not three copies.** `scripts/outline.py` owns the lake shape.
The builder fills it, whatever dresses the bank places props around it, and P14
checks nothing stands in it - and when each carried its own constants they
disagreed twice in one afternoon: the bank was placed at 0.43-0.49 of the pond
size while the water reached 0.51, so every rock sank; and the builder ignored
the pond's yaw while the bank applied it, so a 12 degree disagreement on a lobed
outline sank the props on one side and stripped the other bare. Derive positions
by MARCHING (`outline.bank_point`), not by arithmetic: adjacent discs bulge
outward between sampled angles, so the true edge is always further out than the
single-disc formula says.

**Flat things block props too.** Water (an invisible, non-solid marker sunk below
the ground) and paths (under a stud thick) both fail a "solid and taller than
the clearance" blocker test, so trees stood in the lake and boulders landed on a
walking route. Both are judged in PLAN now (`_overlaps_plan`, `outline.in_water`)
and checked by P14 and P15. Exempt what belongs there: `outline.FLOATS`
(lilypads) is shared by the prune and by P14, because a second copy of the list
once reported an emptied lake as passing.

---
