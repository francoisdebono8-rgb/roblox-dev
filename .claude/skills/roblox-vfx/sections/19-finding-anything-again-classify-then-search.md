> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

## Finding anything again: classify, then search

**A harvested library is unusable without this, and that is not a small caveat.**
Names come from whatever the pack author typed. Measured on a real 1813-recipe
library, **only 29% of names say anything at all** — the rest are `Part`, `78`, or
a texture id. The harvest was complete, verified and impossible to search, which
is the same as not having it.

```bash
python scripts/classify_lib.py --lib "~/Roblox-VFX-Library"     # -> index.json
python scripts/find_vfx.py    --lib "~/Roblox-VFX-Library" ice ring --layered
```

Three signals, because no one of them is enough:

| Signal | Coverage | What only it can answer |
|---|---|---|
| **Values** — motion and timing from the harvested props | 100% | one-shot vs continuous, expanding, high-drag, glowing, colour |
| **Sprite** — shape from the texture's pixels | 97% | ring / streak / star / soft — the ONLY signal for texture swatches |
| **Name** — what the artist called it | 29% | `RasenShuriken`. Not derivable from pixels or numbers, and it outranks both |

Together: **98%**.

**Why values alone fail.** A texture-swatch entry is deliberately neutral —
white, speed 0, spread 0, size 1 — so the pack can show off the image. 1552 of
1813 recipes classified identically on values. Everything that distinguishes them
is in the pixels.

**Why the sprite pass needs the flipbook layout.** Most particle textures are
sprite **sheets**, not sprites — 1481 of 2180 layers here are `Grid4x4`. Measure
the whole image and you measure the geometry of the tiling: a 4x4 grid of rings
reads as dense, round and not hollow no matter what the frames hold. Crop to one
frame using the layout the recipe declares, and pick the frame with the most ink,
because frame 0 of a `OneShot` flipbook is usually near-empty.

**Audit the labels before you trust them.**

```bash
python scripts/classify_lib.py --lib DIR --sheet ring
```

That writes a contact sheet with each sprite's assigned tags printed under it.
Look at it. The first version of this classifier scored well and was reading
tiling geometry; the sheet is what showed it. A classifier nobody eyeballed is a
classifier that says yes.

Tags are honest about their own confidence: `is:explosion` came from a name,
`maybe:shockwave` is an inference from sprite shape, and `emit-inferred` means the
burst count was a guess. Search weights them in that order.
