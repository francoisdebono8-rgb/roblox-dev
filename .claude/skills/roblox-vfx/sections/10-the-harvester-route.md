> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

## The harvester route

**The harvester is a reference and prototype tool, not a pack.** It ships tooling and no
harvested effects. You build your own library, in this order:

1. **Take free VFX packs into your own Roblox account, by hand.** Find a pack on
   the Creator Store (or in Studio's Toolbox) and press its Get / Add to
   Inventory button while signed in. This step cannot be automated: `insert_asset`
   and `InsertService:LoadAsset` both refuse an asset your account does not own,
   with "User is not authorized to access Asset", **even when the listing says
   free**. Free means free to take, not free to load. (Roblox's own "Particle
   Effects" pack, `228304820`, is the one exception measured: it loads without
   being taken, which makes it the test pack.)
2. **Put the pack in a Studio place** (drag it from your inventory into
   Workspace, in any place you have open).
3. **Run the harvester** (`payload.py harvest` + `recipe_server.py`, below). The
   recipes land in YOUR library folder, outside the skill folder. The path is in
   `LOCAL.md` (`ROBLOX_VFX_LIB`).
4. **Classify, find, curate, emit** from your own library: `classify_lib.py`
   tags it, `find_vfx.py` searches it, `audition.py` compares candidates,
   `curate.py` copies the ones a game uses, `emit_luau.py` writes the
   `VFXKit` ModuleScript (`--compact`, and `--data-dir` once a kit nears Roblox's
   200,000-character Source cap; a bigger file installs as NOTHING).

Keep your library private. Using a free pack's assets in your own game is within
the Creator Store terms; extracting their values and textures and redistributing
them as your own pack is a different act.

**Layout.** The skill and a library are separate on purpose: a library holds
extracted packs, so it lives OUTSIDE the skill directory and every script takes
`--lib` (or reads the `ROBLOX_VFX_LIB` environment variable).

```
<skill>/
  SKILL.md          this file
  LOCAL.md          your machine-specific settings (from LOCAL.template.md)
  scripts/          the harvester tooling (below)
  scripts/luau/     codec + harvest + build bodies, assembled by payload.py
  references/       VFXKit.lua, HitSystem.luau, design + style + corpus notes
  sim/              the simulator, texture and mesh generators, gate tools
  work/             scratch payloads, also served over localhost

<your library folder>/     path set in LOCAL.md, outside the skill folder
  harvested/        raw intake from the harvester. Look at it, then promote.
  recipes/*.json    the recipes you kept
  compositions/     optional: timelines you author over your recipes
  index.json        search index, built by classify_lib.py
  .cache/           texture thumbnails + tag caches, all regenerable
```

**Entry points**, all `--lib`-aware:

| Command | Does |
|---|---|
| `find_vfx.py --lib DIR <words> --layered` | find effects by what they ARE |
| `payload.py build --recipe F --target PATH --out work/b.lua` | assemble a build payload |
| `recipe_server.py` | sink for harvests **and** serves `work/*.lua` over localhost |
| `verify_vfx.py --lib DIR --quiet` | defect checks; `--self-test` proves they can fail |
| `classify_lib.py --lib DIR` | (re)build `index.json`; `--sheet ring` audits labels |
| `payload.py harvest --root PATH --out work/h.lua` | harvest a pack out of Studio |
| `assemble_kit.py`, `contact_grid.py`, `fetch_tex_hires.py` | build a game's kit from many recipes, see a whole kit on one sheet, pull high-res thumbnails of a flipbook |

**Before touching Studio**, confirm your Studio bridge is actually live. A
connected plugin and a working one are different things. With Roblox's official
Studio MCP (recommended), run a trivial `execute_luau` (`return 1`) and take a
`screen_capture`; where this file says `capture_screenshot`, that is the official
server's `screen_capture`. With the older third-party `robloxstudio-mcp` server:

```bash
curl -s localhost:48741/health
```

`"pluginConnected": true` is the only signal that means anything there. If that
looks fine and tools still time out, see *"When the MCP is connected but every call
times out"* below.

**To build and judge effects from a library**, go to *"Previewing a harvested
recipe"*. To add packs to one, go to *"Harvesting a pack"*.

---
