> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

## Workflow

### 1. Icons

Every icon in this skill is generated or drawn by the skill itself (no third-party icon pack is needed). A page builds before any icon exists: an `icon` element with no matching PNG is skipped in the preview and carries a named placeholder in the emitted tree.

**Generate on Cloudflare, not on a GPU.** Measured on the same prompts:

| | Kaggle / SDXL | Cloudflare / FLUX.1-schnell |
|---|---|---|
| Per icon | 59s | **1.2s** |
| 33-icon set | ~40 min | **~40s** |
| Rejected by the checks | 12 of 38 | **0 of 33** |

The reason is hardware, not prompting. Kaggle hands out a Tesla P100 (sm_60,
2016) or a T4, with no way to choose, and **neither supports bf16** - which every
current model is built around. A 12B FLUX-class model dies with CUDA OOM on that
card even with CPU offload. Cloudflare runs it on their hardware and returns a
PNG.

    python scripts/gen_icons_cf.py --manifest <your icons manifest>.json         --out <project>/_cf_raw
    python scripts/icon_cutout.py --in <project>/_cf_raw --out <project>/icons         --size 256 --sheet <project>/icons_sheet.png
    python scripts/glyphs.py --out <project>/icons --size 256
    python scripts/upload_icons.py --icons <project>/icons --map <project>/icons.json

`references/icons.example.json` shows the manifest format (a shared `style`
anchor plus one short subject prompt per icon). Needs `CF_ACCOUNT_ID` and
`CF_API_TOKEN` (Account > Workers AI > Read). The
budget is **10,000 neurons/day**, and the MEASURED cost is **~141 neurons per
1024px 4-step image**, so about **70 images/day**. The published per-tile formula
predicts 57.6 and is 2.4x optimistic - trust the dashboard, not the price list.

Two operational facts: the endpoint takes **only `prompt` and `steps`** (width,
height and seed return HTTP 400, so there is **no seed** and a reroll is a real
reroll), and the safety filter throws false positives - "one metal grain silo
tower" came back NSFW, which needs a **reword, not a retry**.

Then **look at the sheet**. The check that matters is `extra_objects`: image
models pluralise small nouns, and a sheet of seven chickens passes every colour
statistic ever written. A multi-object generation is CROPPED to the best object
plus anything clustered with it, and flagged `SALVAGED` so it gets looked at.

**SYMBOLS ARE DRAWN, NOT GENERATED**, and that held for every model tried.
`glyphs.py` draws close, tick, heart, star, lock, plus, minus and arrow with a
dilation-based uniform outline. Generated attempts returned a scribble for the X,
a down-arrow for the tick and a games controller for the heart. Geometry is not
an image-generation problem, and a drawn set is consistent by construction.

Kaggle is OFF for everything, icons and meshes alike (see the notice at the top):
its terms ban this use. Use the Cloudflare route above.

### 2. Pages

Write a small spec generator (a Python script that builds the dicts with
`scripts/ui_kit.py`), not five hand-edited JSON files. A typical set is five
pages: HUD, shop, inventory, quests, settings.

```bash
python scripts/ui_build.py <your spec>.json --out mockups --icons icons
# builds all three outputs; pass --png / --model / --luau to build only some
```

Elements: `panel`, `button`, `frame`, `label`, `icon`. Containers take
`layout: {type: list|grid, ...}`, `padding` and `aspect`. Sizes and positions are
UDim2 `[sx, ox, sy, oy]` with an `anchor` - Roblox's rules, not CSS.

Every `panel` and `button` expands to **the depth stack** automatically: a shadow
offset down in a darker, hue-shifted-toward-blue colour, a face with a top-lit
`UIGradient` at rotation -90, and a dark outer `UIStroke` of identical thickness
everywhere. That stack is the whole difference between flat and professional in
both community guides, and it is not a per-element decision.

The guides' **inset bright highlight is OFF by default**. It reads as a lit
edge on a saturated Figma button and as a second border with a visible gap in
Roblox; on cream panels it looked like white lines drawn on everything. The
gradient already carries the top-light. Re-enable per element with
`highlight: true`, or theme-wide.

### 3. Into Studio

Paste `Page.lua` into `execute_luau`, then `capture_screenshot`. A `ScreenGui`
under `StarterGui` renders live in the viewport, so the UI is checkable in EDIT
mode with no playtest: the viewport renders a `ScreenGui` under `StarterGui` live,
so drive the real controller into it and screenshot. Clear the injected
instances afterwards so the saved place carries no drift.

Icons still need real asset IDs. `to_instances` emits
`rbxassetid://ICON_<NAME>` placeholders - upload with `roblox-3d-model`'s
`upload_asset.py` as **assetType Image, never Decal** (a Decal wraps an image and
has a different id; assigning it renders nothing, with no error), then
substitute.

---

### 4. Responsiveness

Pages are authored at a **reference resolution in offset** - which is how the
guides build, and what keeps a design predictable - and mapped to the player's
viewport by **one `UIScale` on the CanvasFrame**, driven by
`references/UIController.client.lua` from `ViewportSize`.

There is deliberately **no floor** on that scale. A floor of 0.60 was tried and
was the wrong lever: it made the page render at 768x432 on a 640x360 phone, so it
stopped FITTING, which is worse than being small.

Touch targets are protected at the source instead. 44pt on a 640x360 phone means
**88px at a 1280x720 reference**, so `ui_kit.TOUCH_H` is 88 and every interactive
control is sized from it. That is what "mobile first" actually costs, and it is
why the shop TILE is the button rather than a small pill inside it.

`verify_ui.py` evaluates every page at four real viewports (640x360, 896x414,
1024x768, 1920x1080), applies the scale, and fails anything under the minimum
with the exact px it needs. Run it before believing a page works anywhere but
your monitor.

---
