> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

## The spec

Geometry plus **intent**. Intent is what makes the prover possible: without it
the only question available is "is this map good", which has no answer.

```json
{
  "name": "DuelArena",
  "profile": "wallrun_example",
  "ground_is_parts": "a floating sky arena: the deck IS the movement design",
  "volume": { "bounds": [[-110,-40,-110],[110,80,110]],
              "killPlane": -40, "ringOutOffset": 10, "lift": 8 },
  "parts": [
    { "id": "Deck", "size": [140,12,140], "pos": [0,-6,0],
      "roles": ["arena_floor","wallride","ringout_edge"] },
    { "id": "Ramp", "size": [20,26,40], "pos": [0,13,-40], "ramp": "+z",
      "roles": ["core_access"], "grounded": true },
    { "id": "Ledge", "size": [26,3,14], "pos": [78,-15.5,0], "ring": 4,
      "roles": ["crouch_anchor","pocket"] }
  ],
  "spawns": [[0,0,55]],
  "anchors": { "grapple": ["Spine","Post*","Core"] },
  "intent": {
    "reachable": ["Deck","Ramp","Core","Ledge*"],
    "transit": ["Post*"],
    "reachableOnlyBy": { "Spine": "recoil", "Outrigger*": "grapple" },
    "ringOut": { "counterplay": "grapple", "minWindow": 1.0,
                 "from": ["Deck","Ledge*"] }
  },
  "sightlines": { "minClearFraction": 0.30, "maxClearFraction": 0.85 }
}
```

- **`roles` is mandatory.** A part with no declared role is rejected at resolve
  time, not flagged later. This is the "what is this ramp doing in here" defect
  made unrepresentable.
- **`ring: N`** rotates N copies about the map's Y axis (through the origin).
  Symmetry becomes a property of the spec rather than something to remember.
- **`ramp: "+z"`** makes a WedgePart. Measured in Studio: a WedgePart's surface
  rises along its own local **+Z** and is flat across X. Other axes are emitted
  by rotating and swapping the X/Z extents.
- **`transit`** marks a part whose top is not a destination - a post you
  wall-ride, a wall you climb. Without it the prover judges its 4x4 top as a
  floor and complains that nobody can stand there.
- **`reachableOnlyBy`** names the tech a surface is gated behind. If that tech
  is not in the movement profile the prover reports **UNVERIFIABLE**, never PASS
  and never FAIL.

Optional part keys: `yaw`, `shape` (`block`, `cylinder` upright, `ball`),
`material`, `color`, `themeRole` (takes colour and material from the spec's
`theme`), `solid`, `visible`, `grounded`, `decor` (greeble: real for raycasts,
never a destination), `barrier` (an invisible boundary wall, P16), `facing`
(door direction, P12), `terrainWater` + `lobes` + `organic` (a lobed terrain
water body, P14), `mesh` + `meshScale` + `biome` (place one of your models, P21),
`dressing_exempt` (with a reason, P13).

**Stairs.** `{"id": "Stair", "kit": "stairs", "roles": [...], "params": {"pos":
[x, y, z], "rise": 14, "run": 22, "width": 16, "step": 1.5, "yaw": 0}}` builds
half-height treads, each extruded to the base, climbing toward local +Z (`yaw`
180 climbs toward -Z). The resolver refuses a `step` above the profile's
auto-step, because every step would be an unclimbable ledge. `stairs` is the
only built-in kit; write everything else as plain parts.

Spec-level opt-outs, each needing a written reason and never allowed by silence:
`ground_is_parts` (see "Ground is terrain"), `parts_are_deliberate` (see "Mesh
first"), `open_edges` (a map with no boundary wall, P16).

---
