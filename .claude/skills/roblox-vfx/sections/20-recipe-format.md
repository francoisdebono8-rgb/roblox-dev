> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

## Recipe format

```jsonc
{
  "name": "MyImpact",
  "duration": 1.9,              // longest tail, for previews
  "texture_portable": true,     // decided at ingest, verified against refs
  "texture_refs": ["rbxasset://textures/particles/fire_main.dds"],
  "layers": [{
    "name": "Fire",
    "class": "ParticleEmitter", // or Beam, Trail, PointLight
    "offset": [0, 0, 0],        // attachment offset from the container origin
    "emit": {"mode": "burst", "count": 16},
    "props": { /* all 31, typed */ }
  }]
}
```

A **harvested** layer carries three extra fields recording where the values came
from. They are provenance, not settings, and hand-authored recipes omit them:

```jsonc
"parent_class": "Model",      // what the emitter hung off in the source pack
"renders_in_place": false,    // ...and whether it could draw there at all
"emit": {
  "mode": "burst", "count": 100,
  "inferred": true,           // NOT recorded by the pack. A guess. Look at it.
  "burst_window": 0.1,        // the guess that produced count
  "harvested_rate": 1000      // the original Rate, which burst mode zeroes
}
```

Typed values, same convention as Rojo `.model.json` so nothing has to be guessed
from a bare array: `{"NumberSequence": [[t, value, envelope], ...]}`,
`{"ColorSequence": [[t, [r, g, b]], ...]}`, `{"NumberRange": [min, max]}`,
`{"Vector3": [x, y, z]}`, `{"Enum": "NormalId.Top"}`.

`emit.mode` is one of `burst` (one-shot `:Emit(count)`), `continuous`
(streams at `Rate`), `pulse` (a light that decays from `from` over `seconds`),
`constant` (a light that stays on).

Beam and Trail `Attachment0`/`Attachment1` are instance references, not values.
They are recorded as `{"Ref": "<full name>"}` and are structure to be rebuilt,
never faked as data.

---
