> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

## Traps, all measured

1. **PathfindingService lies in edit mode.** See the table above.
2. **A WedgePart rises along its own +Z.** Verified by raycasting a 10x10x10
   wedge at five z values: `z=-4.5 -> y=0.50` through `z=+4.5 -> y=9.50`, flat
   across x.
3. **`capture_screenshot` needs the Studio window RESTORED, not merely running.**
   A minimised window fails with a message blaming *viewport colour*. Check
   `IsIconic` before believing anything else.
4. **Aim the edit camera by writing `Camera.Focus` AND `Camera.CFrame`
   together.** Studio re-derives orientation from Focus every frame, so a bare
   CFrame write moves the eye and then re-points it at the stale focus.
5. **The default Baseplate's top face is at y=0.** A deck whose top is also at
   y=0 is coplanar with it and the two z-fight. The builder removes it.
6. **Auto-step does not apply along a continuous ramp.** Sampling the duel-arena
   ramp at 4 studs gives a 2.6-stud rise per node, which read as eight
   unclimbable steps and split one ramp into eight components. Same-part
   neighbours are judged on surface slope instead.
7. **A wall jump throws you AWAY from the wall.** Without a direction test the
   envelope allowed a jump off a ramp's side face to travel 30 studs backwards
   over the wall onto a post - and, because the spurious route depended on
   nearby geometry, it made a perfectly symmetric 4-fold ring return asymmetric
   answers. Asymmetric results on symmetric geometry always mean a bug.
8. **Probe walls at two heights, not one.** A player on a ledge at y=-14 must
   climb the deck's side face, which spans y=-12..0, so a single probe at +1.5
   passes underneath the very wall the recovery depends on.
9. **Boundary detection must count only nodes you could WALK to.** Counting
   every nearby node at any height let a platform hovering over the deck fill
   the deck's grid, so the deck edge beside it stopped registering as an edge
   and no jump was ever tested from there. Found by the self-test, not by
   inspection.
10. **Size the kill plane off the LOWEST ring-out edge.** Solving from the
    highest one sized the plane off the outriggers and left the deck 0.26s
    short.
11. **The kill plane is not the play volume.** Sized off `bounds` it was exactly
    the play volume, so a player launched out of the arena fell past its edge
    forever. `emit.py` sizes it at three times the play volume plus 400 studs.
12. **Stairs are half-height.** Auto-step is about 2 studs; a 3-stud step is an
    unclimbable ladder (`references/movement-numbers.md`). The resolver refuses
    stairs whose step exceeds the profile's `autoStep`.
13. **Asset upload needs credentials the MCP does not have by default.**
    `upload_decal` fails with *No auth configured*; it wants `ROBLOSECURITY` or
    `ROBLOX_OPEN_CLOUD_API_KEY`, and reports "no auth configured" even when a
    perfectly good `ROBLOX_API_KEY` is set. Upload with roblox-3d-model's
    `upload_asset.py` (Open Cloud, `ROBLOX_API_KEY`) instead.

---
