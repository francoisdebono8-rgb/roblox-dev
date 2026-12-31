---
name: roblox-map
description: "Construire et prouver une carte Roblox à partir d'un JSON : atteignable, pièges, plateformes flottantes, pentes, pièces encastrées. Aussi pour contrôler une carte existante."
---

# Roblox maps, headless

> **First time on this machine?** Read `LOCAL.md` in this folder. If it does not exist, run the
> `roblox-skills-setup` skill (or copy `LOCAL.template.md` to `LOCAL.md` and fill it in).
> `LOCAL.md` holds your paths and tool locations; it is yours and is never shared.

A map is not a pile of parts. It is a **playable volume**, and the only
questions worth automating about it have right answers: can you get there, can
you get back, can you see across it, how long do you fall.

```
map.json
  -> resolve to ONE tree
       |-> plan.png     annotated top-down + elevation, drawn from the tree
       |-> prove        P checks (parts) + T checks (terrain), from raycasts and the movement profile
       |-> terrain/     heightfield, material map, preview (terrain maps)
       |-> build.lua    execute_luau, small maps
       |-> map.rbxmx    Insert from File, large maps
       |-> serve_map    HTTP payload for scripts/luau/build.lua (parts, meshes, terrain, tide)
  -> Studio -> verify the PLACE -> playtest the spawn -> look
```

The plan, the report and every builder come from the same resolved tree. The
preview cannot disagree with what ships.

**Scope.** This skill makes and proves the layout: greybox parts, terrain,
spawns, boundaries, lighting presets. It does not make props, buildings, trees
or textures. Place your own models in the spec as parts that carry a `mesh`
name (see "Meshes: placing your own"), or generate them with the separate
`roblox-3d-model` skill. Greybox is the stage the prover is for: prove the
layout first, then dress it.

Needs Python 3 with `numpy`, `scipy` and `Pillow`. The Studio steps use the
Roblox Studio MCP (`execute_luau`).

---

## Quick start

```bash
python scripts/prove.py minimal                         # START HERE: the smallest valid spec, copy it for your own
python scripts/prove.py sky_citadel                     # check a spec: under a second, no Studio
python scripts/plan.py  sky_citadel --prove -o plan.png # look at it
python scripts/build_map.py meadow_island               # prove + plan + terrain, into work/MeadowIsland/
python scripts/build_map.py sky_citadel --serve         # ...then serve it to Studio and print the bootstrap
python scripts/emit.py  duel_arena --lua build.lua      # small map, paste into execute_luau
python scripts/emit.py  duel_arena --rbxmx Arena.rbxmx  # large map, Insert from File
python scripts/verify_map.py                            # self-test: sabotage a map, the prover must catch it
python scripts/checks_terrain.py --selftest             # self-test the terrain checks
```

A spec is found by path, or by name in `specs/`. The shipped specs:

| Spec | What it shows |
|---|---|
| `specs/minimal.json` | the smallest valid spec: two decks and a jumpable gap. WARNs only on P11 (empty space), which is expected for a test map. Copy this to start |
| `specs/sky_citadel.json` | a greybox sky arena: floating islands, a raised plaza, stair bridges, towers. PASSes |
| `specs/meadow_island.json` | a TERRAIN map: island, beaches, terraces, mesa, a graded road to a flattened pad, a swim-only islet. WARNs on T8 (no cliff panels on the steep rim, since this free version ships no dressing) |
| `specs/duel_arena.json` | a wall-running knockback arena on a custom movement profile. FAILs P9 on purpose (read its FIX line); it is the `verify_map.py` baseline |

`prove.py` exits 0 on PASS and 1 on WARN or FAIL, so read the RESULT line, not
the exit code. Prove first. It runs in under a second with no Studio, so there is no reason to
build a map you have not checked.

---

## The one thing to understand first

**Do not use PathfindingService to decide whether a map is walkable.**

Measured against a live Studio edit session:

| Probe | Result |
|---|---|
| 1.5-stud step | `Success`, 39 waypoints |
| 3.0-stud step | `Success`, 39 waypoints |
| **12-stud unclimbable wall** | **`Success`, 39 waypoints** |
| empty void, nothing to stand on | `NoPath` |
| solid wall across the route | `NoPath` |
| **wide-open doorway** | **`NoPath`** |

The edit-mode navmesh lags geometry edits by more than two seconds and does not
reliably rebuild, so it will tell you a wall is walkable and a corridor is not.
A confident pass on an unclimbable wall is precisely the failure this skill
exists to prevent. Reachability is therefore computed here from raycasts and the
movement profile. Raycasting in edit mode is exact and was verified the same
session (`HIT Ground y=0.00`).

---

## The spec

Read [sections/01-the-spec.md](sections/01-the-spec.md) when you get there (3333 characters).

## The movement profile

`profiles/<name>.json`. `default` is stock Roblox R15 (gravity 196.2, jump apex
6.37); `wallrun_example` is a custom-movement game at gravity 120 with wall
climb, wall jump, slide jump and trimp. Copy one and fill in your own game's
numbers. Every value carries a `src`:

| src | meaning |
|---|---|
| `config` | read straight out of the game's own config file |
| `derived` | computed from a config value plus physics, working shown |
| `measured` | produced by `scripts/luau/calibrate.lua` in a real playtest |
| `assumed` | **not verified** - the report lists these every run |
| `design` | a design intent, not a fact about the running game |

Abilities carry `shipped`. An ability with `shipped: false` is design intent
only, and anything depending on it comes back UNVERIFIABLE. That is how the
duel arena's grapple, dash and double jump are handled: they are in the arena
design and not in the game's movement config.

Run `scripts/luau/calibrate.lua` as a LocalScript in play mode to replace the
assumed values with measured ones. It reports through `print`, because
LogService via the playtest output is the only channel out of a running game
the MCP can read. The derivations, the stairs number and the ring-out
arithmetic are in `references/movement-numbers.md`; layout guidance (POI
spacing, landmarks, cover) is in `references/map-design.md`.

---

## The checks

Read [sections/02-the-checks.md](sections/02-the-checks.md) when you get there (3237 characters).

## GROUND IS TERRAIN. IT IS PROVEN ORGANIC, NOT PROMISED.

Read [sections/03-ground-is-terrain-it-is-proven-organic-not-promi.md](sections/03-ground-is-terrain-it-is-proven-organic-not-promi.md) when you get there (5031 characters).

## Building it in Studio

Read [sections/04-building-it-in-studio.md](sections/04-building-it-in-studio.md) when you get there (3106 characters).

## Placement verification

Read [sections/05-placement-verification.md](sections/05-placement-verification.md) when you get there (3051 characters).

## Traps, all measured

Read [sections/06-traps-all-measured.md](sections/06-traps-all-measured.md) when you get there (3022 characters).

## NEVER LET ANYTHING SIT ON y=0

Read [sections/07-never-let-anything-sit-on-y-0.md](sections/07-never-let-anything-sit-on-y-0.md) when you get there (2067 characters).

## MOST MAPS ARE BOUNDED - BUILD THE BOUNDARY AS TWO THINGS

Read [sections/08-most-maps-are-bounded-build-the-boundary-as-two.md](sections/08-most-maps-are-bounded-build-the-boundary-as-two.md) when you get there (2186 characters).

## Meshes: placing your own

Read [sections/09-meshes-placing-your-own.md](sections/09-meshes-placing-your-own.md) when you get there (4559 characters).

## THE TWO RULES THAT MATTER MOST FOR LOOKS

Read [sections/10-the-two-rules-that-matter-most-for-looks.md](sections/10-the-two-rules-that-matter-most-for-looks.md) when you get there (2599 characters).

## Lighting

Read [sections/11-lighting.md](sections/11-lighting.md) when you get there (2794 characters).

## Round geometry and organic water

Read [sections/12-round-geometry-and-organic-water.md](sections/12-round-geometry-and-organic-water.md) when you get there (2803 characters).

## How this skill is kept honest

Read [sections/13-how-this-skill-is-kept-honest.md](sections/13-how-this-skill-is-kept-honest.md) when you get there (3383 characters).

## Known gaps

- **Dressing is not part of this skill.** It builds and proves layout; props,
  buildings, trees, materials and textures are yours to place (`mesh` parts).
- **Only `stairs` is a built-in kit.** Everything else is written as plain parts.
- **P1 grounds against parts only.** A part standing on terrain takes its y from
  the terrain output (pad heights in `terrain.json`, `height.npy`) plus the
  ~2-stud surface bias; leave `grounded` off it.
- **Rotation is yaw-only.** Roblox greybox is overwhelmingly axis-aligned or
  Y-rotated; arbitrary rotation would need a full SAT for nothing.
- **The wall-tech envelope is an over-approximation** even in the conservative
  pass, because climb budget is modelled as a height allowance rather than as
  the time-based resource it actually is. This is why MAYBE exists.
- **`ragdollRecovery` cannot be measured by `calibrate.lua`** - it belongs to
  the game's own ragdoll code. Time it by hand; P9 is directly sensitive to it.
- **Nothing here judges whether a map is fun.** By design.

## Files

Read [sections/14-files.md](sections/14-files.md) when you get there (1541 characters).
