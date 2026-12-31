> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

## Harvesting a pack

**Status: the harvester has been run end to end on a real third-party pack and
the round trip is lossless.** Measured on Roblox's own "Particle
Effects" (`228304820`): harvest -> JSON -> rebuild, then a property-by-property
diff of the rebuilt emitters against the originals — **84 of 84 values
identical** across all 31 properties x 3 layers, plus a side-by-side
phase-frozen capture that is indistinguishable. The remaining unknown is pack
*shape*, not fidelity.

### Getting the pack in front of you

**`search_assets` is a dead end. Do not spend time on it.** Through an MCP it
typically returns

```
{"errors":[{"code":0,"message":"Scope not authorized."}]}   # HTTP 403
```

against `/toolbox-service/v2/assets:search`, and renaming the API-key variable
buys nothing. A new Open Cloud key with Creator Store scope would be needed.

**You do not need one.** The endpoint Studio's own toolbox uses takes **no auth
at all**:

```bash
curl "https://apis.roblox.com/toolbox-service/v1/marketplace/10?limit=20&keyword=vfx%20pack&sortType=3"
```

```bash
curl "https://apis.roblox.com/toolbox-service/v1/items/details?assetIds=ID1,ID2"
```

`marketplace/10` returns asset IDs (10 = Model) with a `nextPageCursor`;
`items/details` returns name, creator, `createdUtc`, `categoryPath`,
`fiatProduct.isFree` and `capabilities.shouldSandbox`. That is everything
`search_assets` would have given you.

**The real blocker is insertion, not discovery.** `insert_asset` and
`InsertService:LoadAsset` both fail on an unowned Creator Store asset with
**"User is not authorized to access Asset"** — and this is true even when
`isFree: true` and `purchasable: true`. Free does not mean loadable. The asset
has to be **taken into your account first**, through the Creator Store or the
Studio toolbox, by you, by hand. No script can do that step for you.

Measured across 33 free VFX packs: exactly one loaded without being acquired —
`228304820`, the Roblox-owned one, the only result in the whole sweep with
`shouldSandbox: false`. **Sort candidates by `shouldSandbox` and expect
everything `true` to need acquiring.** So the honest first step of a real
harvest is: *take the packs into your account*, then harvest.

### The run

1. **Start the sink.** It is the real output path — chunked printing works for
   three recipes and falls over for two hundred, and a truncated recipe looks
   exactly like a valid one.

   ```bash
   python scripts/recipe_server.py          # lands in <ROBLOX_VFX_LIB>/harvested
   ```

   It lands harvests in `harvested/`, not your curated `recipes/` folder, on
   purpose. A sink pointed at `recipes/` makes thirty unlooked-at recipes
   indistinguishable from the ones you chose. Promote by hand.

2. **Assemble the payload.**

   ```bash
   python scripts/payload.py harvest --root Workspace.SomePack --out work/h.lua
   ```

3. **Run it via `loadstring`, not by pasting.** `loadstring` **is** available in
   plugin context (measured), and the sink serves `work/*.lua` over localhost,
   so payload size stops being a constraint entirely:

   ```lua
   local src = game:GetService("HttpService"):GetAsync("http://127.0.0.1:48752/payload/h.lua")
   local fn, err = loadstring(src)
   if not fn then print("COMPILE_ERROR " .. tostring(err)) return end
   return fn()
   ```

   Expect `HARVEST_POSTED recipes=N len=M`. If the sink is down it falls back to
   chunked printing and says so, so a forgotten sink is a slow path, not a
   silent truncation.

4. **Verify, then curate, then promote.**

   ```bash
   python scripts/verify_vfx.py --lib "<your library>/harvested" --quiet
   ```

5. Move the keepers from `harvested/` into `recipes/`, run
   `classify_lib.py --lib <your library>`, then `emit_luau.py --lib
   <your library>/recipes` (or `curate.py` first, for a game-sized subset).

**Harvest at the container level, never the individual emitter.** A real effect
is three or four layers (a fast bright core, a slower body, high-drag sparks, a
brief light). Index single emitters and you get a bag of parts with no memory of
what they belonged to.

### What the harvester infers, and why you must look

A pack records **no emit metadata**. It ships emitters `Enabled = false` with a
live `Rate`, which means "turn me on for a moment" — a one-shot in everything
but name, with the window nowhere in the data. So `harvest.lua` guesses:
`count = clamp(round(Rate * 0.1), 1, 250)`, and marks the layer
`"inferred": true` with `burst_window` and `harvested_rate` both kept so nothing
is silently lost. The verifier **warns** on every inferred layer.

Treat that warning as the curation queue. On `228304820`, `Rate = 1000` became
`count = 100`; whether the artist meant 40 or 400 is not recoverable from the
asset, only from looking at it.

### Pack shapes that break grouping

`containerOf` walks to the nearest `Model` or `BasePart`. Measured and predicted
failures:

| Pack shape | What goes wrong | What to do |
|---|---|---|
| **Emitters parented straight to a Model** (MEASURED on `228304820`) | grouping is right, offsets all read `[0,0,0]`, nothing renders in place | correct, not a bug. `parent_class` + `renders_in_place` are recorded; the rebuild puts them on a BasePart and they come back exactly |
| Ten unrelated effects under one Model | all collapse into one giant recipe | group by the nearest ancestor that has a sibling, or split on Attachment when a Part carries several unrelated ones |
| Emitters parented straight to a Part | offsets all read `[0,0,0]` | correct: a Part-parented emitter has no attachment offset |
| Nested Models (effect inside a prop inside a kit) | recipe named after the wrong ancestor | name from the outermost Model whose descendants are ALL vfx classes |

Only the first row has been seen for real. **Do not theorise about which one you
hit. Dump the tree and look** (`get_descendants` with a `classFilter`, or a Luau
walk printing `ClassName/Name/Parent.ClassName`). The input is fully visible.

**Beam and Trail need structure, not values.** `Attachment0`/`Attachment1` are
instance refs, recorded as `{"Ref": "<full name>"}`. Rebuilding means creating
two attachments on the target and pointing the Beam at them, so a Beam recipe
needs an `endpoints` block naming the two offsets. That block does not exist yet
because no Beam has been harvested. Add it when the first one arrives, do not
design it in advance.

**Decide texture provenance at ingest, and expect most packs to fail it.** Good
packs ship their own uploaded textures, so most harvested recipes will come back
`texture_portable: false`. That is fine for use in your own game and it is the
constraint on giving the library away. Sort by it early so the portable ones are
findable. Note that `texture_portable: true` means only *"every ref is an
`rbxasset://` path"* — it does **not** mean the paths resolve. `228304820`
harvested as portable and one of its two textures is dead.

**Curation is the part that is NOT mechanical.** Harvesting thirty recipes
yields thirty recipes, not thirty good ones. Nothing here judges taste. Capture
a preview per recipe, look at them, and delete the dross before indexing.

**If free-pack quality does not clear the bar, the skill does not die.** It
degrades to authoring and applying recipes by hand in the recipe format below.
Harvesting is the accelerator, not the foundation.

---
