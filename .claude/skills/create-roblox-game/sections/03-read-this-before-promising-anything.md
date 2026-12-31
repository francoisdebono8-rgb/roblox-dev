> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

## Read this before promising anything

**The run is not done when the gates are green. It is done when every fighter,
weapon, move, effect, screen and sound has been exercised in a TWO-PLAYER
playtest and the result written down.** See "NOTHING SHIPS UNTESTED" below - it
is a filled-in matrix in `HANDOVER.md`, not a feeling, and a row that could not
be tested says UNTESTED rather than nothing.

Checked live on 2026-08-30, not remembered:

| Stage | State |
|---|---|
| research, design, code, map, ui, sfx, vfx, assembly | **Ready.** Every one has proven tooling. The vfx stage needs a harvested library of your own (see below) |
| animation | Ready. `RegisterKeyframeSequence` ids are session-local, and that is ACCEPTED: you right-click and save the animations at the end. A game testable in Studio counts as created, so this is not a blocker |
| meshes | Ready end to end, upload included - proven 2026-08-26 with a cow and a pig, painted and uploaded. ~102 GPU-s per asset (measured on Kaggle, now OFF). Upload as `Model` never `Mesh`, texture as `Image` never `Decal` |
| meshes: colour | **Ready. PAINT it** (`paint_texture.py`), which is exact because there is no camera to align. The older concept-*projection* route is the broken one and is only for assets that need the concept's actual markings |
| meshes: Kaggle | **OFF (2026-10-19). Do not use.** Its terms ban this use; see the notice in roblox-3d-model |
| playtest | **Studio's built-in MCP does have working play-mode tools.** The play-mode wall measured on this project belongs to the *third-party* server. See `references/mcp.md` - switch servers before build day |
| publish | `ROBLOX_API_KEY` authenticates. The universe and place are **yours to mint by hand**, once, which the pipeline's own rules already count as a free intervention |

So: **the pipeline is ready end to end**, with one human action at the start
(mint the universe and place) and one at the end (press publish, invite people).
Nothing in between needs a human: a dropped MCP link, a duplicated server or a
crashed Studio are all repaired from the screen by the run itself. See
`references/recovery.md`.

**The one prerequisite for that: the place must be SAVED TO DISK before the run
starts and re-saved at every stage boundary.** An unsaved `Place1` at `placeId 0`
cannot be reopened after a crash, and everything in it is gone.

Reading the RUNNING game: the built-in MCP's `execute_luau` runs in the Edit
DataModel by default, which is separate from the game. During Play, target the
game's own DataModels instead with `scripts/studio_mcp.py luau --dm Server` (or
`--dm Client`). Still print from game code and collect it with
`get_console_output`: a log survives a crash and a probe does not.

Run the check rather than trusting this table, because the table ages:

```bash
python ~/.claude/skills/create-roblox-game/scripts/preflight.py
```

---
