> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

## Building it in Studio

**The runbook is a file.** `scripts/build_map.py <spec> [--out folder]
[--serve] [--asset-ids ids.json]` runs prove -> plan -> terrain in order, writes
`report.json`, `plan.png` and `terrain/`, and stops on a FAIL. With `--serve` it
starts `serve_map.py` and prints the bootstrap and the loaders. Then, through
`execute_luau`:

1. **The bootstrap** (`scripts/luau/build.lua` with the port filled in): parts,
   meshes, spawns, the kill plane, folders; removes the place's template
   SpawnLocation and Baseplate. On a terrain map it leaves the voxels alone.
2. **`/build_terrain.lua`**, **`/horizon_ocean.lua`**, **`/tide.lua`** for a
   terrain map: background tasks, poll their attributes.
3. **Prove the spawn in a playtest.** `scripts/luau/spawn_probe.server.lua` as
   a ServerScriptService Script, start a playtest, read the `SPAWN_PROBE ok|FAIL`
   lines (floor material, humanoid state, drop), stop. An edit-mode check can say
   the spawn is on dry, flat, reachable ground and a player can still fall
   through the world: a new place's template SpawnLocation at (0, 0.5, 0) sat 85
   studs inside an island's ground with every terrain check green, and it was
   the only spawn after the whole map was built. **A playtest does not start
   while the PC is locked or on remote control**: start_playtest reported
   running and the output log had no play session at all.
4. **Verify the place** (below), then **look** at it.

Two transports, chosen by size:

| | Use | Why |
|---|---|---|
| `emit.py --lua` | small maps | paste into `execute_luau`; the map appears in the session you are driving |
| `emit.py --rbxmx` | large maps | Insert from File. Asking Studio to run 20,000 `Instance.new` calls parsed out of a multi-megabyte string takes minutes and can hang the plugin thread; the XML goes through Studio's native deserialiser |
| `serve_map.py` | terrain, meshes, anything big | the geometry goes over HTTP as JSON and the builder fetches it; HttpService works from plugin context |

`scripts/blockout.py --map design/map.json --out src/workspace/Map` is the
smallest playable placeholder for a game's `layout` block (plots on a ring, or a
tower-defense trail with `start` and `goal` markers): plain anchored Parts,
deliberately ugly, written as an `.rbxmx` under the Rojo-synced folder so the
core loop can be PLAYED before any art exists. A placeholder must be visibly one.

**Screenshots for a human:** `capture_receiver.py` + `luau/capture_views.lua`.
When you are away from the PC (remote control), the MCP capture only reaches the
agent and desktop grabs fail unless Studio is foreground. Run the receiver in
the background, emit the tour with `capture_receiver.py --emit-lua views.json`,
run it through execute_luau, poll `workspace:GetAttribute("CaptureTour")`, then
look at the PNGs. Camera, capture and pixel read live in one script, so frames
cannot come back one view late. A capture can also hand back a STALE frame;
`luau/sample_view.lua` proves freshness with a 6-bit witness of neon cubes and
reads rendered colours at world points as numbers.

---
