> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

## Compositions (optional, you author them)

A recipe is one harvested effect on one part. A **composition** is a timeline over
several of YOUR recipes plus simple geometry, for effects like "orb forms in the
hand, swells, pulses, releases". The skill ships the engine, not any compositions:
you write the JSON yourself, against recipes from your own library.

```jsonc
{
  "name": "my_effect",
  "title": "My Effect",                  // on-screen button label (emit_scenes.py)
  "duration": 3.0,
  "elements": [
    {"id": "core", "kind": "recipe", "recipe": "MyRecipe",   // a file name in your library
     "anchor": "A_Hand", "scale": 0.8, "layers": ["Core", "#3"]},
    {"id": "ring", "kind": "ring", "anchor": "A_Ground", "radius": 2, "segments": 32}
  ],
  "timeline": [
    {"t": 0.0, "id": "core", "act": "enable", "on": true},
    {"t": 1.2, "id": "ring", "act": "radius", "from": 1, "to": 12, "time": 0.6}
  ],
  "camera": {"look": "A_Chest", "offset": [-12, 6, -18], "fov": 50}   // edit mode only
}
```

- **Element kinds:** `recipe`, `beam`, `chain`, `ring`, `part`, `light`, `group`,
  `bolt`, `trail`, `clone`/`model` (see the kinds table below and `engine.lua`).
- **Cue acts:** `emit`, `enable`, `show`, `hide`, `destroy`, `regen`, `warp`,
  `scale`, `radius`, `fade`, `light`, `spin`, `fly`, `spiral`, `burst`,
  `stagger`, `move`. Cues take `t`, `id`, `act`, and `time` / `from` / `to` /
  `style` (an easing name) where they animate.
- **Anchors** are a name (`A_Ground`, `A_Feet`, `A_Waist`, `A_Chest`, `A_Head`,
  `A_Air`, `A_Sky`, `A_Hand`, `A_Far`) or a literal `[x, y, z]`. In play mode a
  literal is character space: x right, y up, -z forward, from the floor point
  under the character. The edit stage (`stage.lua`) builds a dummy and the same
  anchors so what you judge in edit mode is what the runtime builds.
- **Edit-mode loop:** `compose.py my_effect.json --lib <lib> --freeze 0.45 --out
  work/s.lua`, run the payload, screenshot, then repeat at other phases.
  `stage.lua` moves the Baseplate and spawn, so run it only in a scratch place.
  `compose.py my_effect.json --self-test` proves the composition checks can
  fail.
- **Shipping:** `emit_scenes.py --lib <lib> --comps <your compositions folder>
  --out-dir work` writes a `VFXScenes` ModuleScript (compositions plus their
  de-duplicated recipes) and a `VFXDemo` LocalScript with one key and button per
  composition (the first eight get keys 1-8).
- Beware trap 18: a composition that draws its effect with Parts is generating,
  not retrieving. Use the engine's part kinds for glue, and harvested recipes
  for the visible effect.
