> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

## The sim: build and judge effects outside Studio

`sim/` is a browser simulator of Roblox's VFX instances with Roblox's own
property names and value types: ParticleEmitter (every property, flipbooks,
all four orientations, shapes, drag, squash, ZOffset, LightEmission blend),
Beam (Bezier from attachment +X/-X, segments, texture modes, scroll), Trail,
Part/MeshPart (Neon, ForceField, TextureID), PointLight/SpotLight, Highlight,
ColorCorrectionEffect, BloomEffect, plus a timeline (emit / set / tween with
Roblox easing / enable / shake). Deterministic: seek(t) replays at 1/60 s, so
frame N always looks the same.

| Path | What |
|---|---|
| `sim/vfxsim.js` | simulation core, no DOM (runs under node), plus `toLuau()` exporter and `fromRecipe()` importer |
| `sim/vfxrender.js` | three.js r128 renderer, bloom + colour-correction post, `metrics()` (luma / sat / >250 fraction) |
| `sim/index.html` | the workbench page (inspector, timeline, JSON, Luau tabs); lists `sim/effects/index.json` |
| `sim/effects/*.json` | effect definitions (recipe codec values, CFrame = [x,y,z,rxDeg,ryDeg,rzDeg]); yours go here too |
| `sim/effects/build_*.py` | parametric builders, one per effect; three worked examples ship |
| `sim/tex/make_textures.py` | the base textures, generated from maths (white + alpha so Color tints them) |
| `sim/mesh/make_meshes.py` | Blender VFX meshes (U along motion, V across), OBJ shared by sim and Roblox upload |
| `sim/serve.py` | local server; `POST /save?name=x.png` writes a strip to `sim/out/` |

**Cheap check loop:** `python sim/serve.py`, open it in a browser Claude can drive,
then one JavaScript call: `await app.ready(); const s = await
app.strip([3,4,6,8,12].map(f=>f/60)); await fetch('/save?name=s.png',
{method:'POST', body:s.png})` and read ONE strip image plus `s.metrics`.
Judge timing on numbers first (flash frames, luma peak), the image once.

**Behaviour marked CALIBRATE in the code is inferred, not measured:** Drag
(halvings per second), Squash exponent, Disc ShapePartial meaning, flipbook
frame order, beam texture v side, VelocityPerpendicular in-plane axes, bloom
threshold scale. Calibrate each against Studio once (same JSON through
`toLuau`, phase-frozen capture, compare) before trusting fine detail.
