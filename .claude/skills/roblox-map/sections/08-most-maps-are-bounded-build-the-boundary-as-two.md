> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

## MOST MAPS ARE BOUNDED - BUILD THE BOUNDARY AS TWO THINGS

Almost every Roblox map is an arena with an edge, and the edge is the piece most
likely to look like a boundary rather than like scenery. Build it as **two
separate things**:

- **scenery** is what the player looks at: your own cliff or wall models, or
  terrain, turned to face inward
- the **invisible wall** is what stops them: one part per side with
  `"barrier": true`, `"visible": false`, running the full length of the declared
  bounds and overlapping at the corners

**Never contain a player with mesh collision.** A tiled ring has a seam at every
segment and mesh collision is per-triangle: a player will find the seam that
lets them through, and the mesh gives them footholds to climb on the way. P16
walks the whole perimeter in 4-stud steps looking for a gap in the BARRIER and
ignores the scenery entirely. It also fails a barrier with ground built up
beside it: a 12-stud wall with a 10-stud terrace against it is a 2-stud wall.

What placing the scenery got wrong first, each caught by looking rather than by
a check:

1. **The ring must stand ON the ground.** Placed at 248 when the ground stopped
   at 235, the whole boundary hung off the edge. Every check passed, because
   boundary scenery is decor and decor is exempt from grounding. There is no
   ground outside the boundary by definition, so nothing may be placed there.
2. **Sink the ring about 7 studs.** Sitting it exactly on the surface leaves
   slivers of open sky under the segments, visible as a bright line along the
   foot of the cliff from anywhere inside the map.
3. **`ScaleTo` is UNIFORM - scale from what you care about.** Scaling a segment
   to fill its span applied the same factor to its height, producing a 63-stud
   cliff from a declared 30. Decide the scale from the dimension that matters
   (here, height), overlap the segments and keep the scale near 1.

**Judge a boundary from INSIDE, at head height.** The outside view is not a view
any player will ever have, and it is the one that looks most alarming. An open
map with no wall at all (a sky arena whose edge is the ring-out) declares
`"open_edges": "<reason>"`.

---
