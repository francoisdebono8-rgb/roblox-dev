---
name: roblox-3d-model
description: "Fabriquer un modèle 3D Roblox à partir d'un texte ou d'une image, sans ouvrir Blender : maillage, réduction, UV, couleur peinte, envoi. Aussi pour un maillage trop lourd ou sans UV."
---

# Roblox 3D models, headless

> **KAGGLE IS OFF. Do not use it (2026-10-19).** Kaggle's Terms of Use allow only
> "internal, personal, non-commercial use", and its Acceptable Use Policy
> (kaggle.com/aup) bans using its resources for "server farming" or "activity
> unrelated to ML data science". Running this skill's batch stage on Kaggle got
> the author's account banned for "resource abuse". The Kaggle scripts now stop
> with this message instead of running. Do not route around that, and never make
> a second Kaggle account: the Terms ban that outright.
>
> Until a checked replacement is wired in: hard-surface props go through Kiln
> (`references/kiln-route.md`, runs locally, no GPU). Organic meshes come one at
> a time from the Hugging Face Space (`scripts/image_to_3d.py`). Read Hugging
> Face's terms for your use before relying on it: they have not been checked for
> this. With a 16GB NVIDIA GPU you could run Hi3DGen yourself, but this skill
> does not ship a script for that yet.

> **First time on this machine?** Read `LOCAL.md` in this folder. If it does not exist, run the
> `roblox-skills-setup` skill (or copy `LOCAL.template.md` to `LOCAL.md` and fill it in).
> `LOCAL.md` holds your paths and tool locations; it is yours and is never shared.

Text prompt in, a game-ready MeshPart in Studio out. Six stages, one gate.

```
prompt -> 2D concept image -> [VERIFY] -> Hi3DGen (600k faces) -> Blender (decimate, UV, bake) -> Open Cloud upload -> Studio wire
```

The pipeline is your own toolchain, not Roblox's `generate_mesh`. Cube 3D is the
Tier 1 fallback if a stage fails on the day, nothing more.

**Read the shape-class fork below before starting.** This pipeline is the wrong
tool for hard-surface props and the cost of finding that out at stage 4 is real.

## STATUS: geometry works, texturing works as of 2026-08-26

Read [sections/01-status-geometry-works-texturing-works-as-of-2026.md](sections/01-status-geometry-works-texturing-works-as-of-2026.md) when you get there (6741 characters).

## First decide the shape class. This pipeline is for ORGANIC

Read [sections/02-first-decide-the-shape-class-this-pipeline-is-fo.md](sections/02-first-decide-the-shape-class-this-pipeline-is-fo.md) when you get there (1778 characters).

## The one idea this skill is built on

**Verification is cheap at 2D and expensive at 3D.** A vision model can reliably
answer "is this a revolver, is it one object, is it facing the right way" from a
PNG. It cannot reliably answer that from a screenshot of a raw mesh. So the gate
goes at stage 2, where a bad result costs seconds and nothing else.

Everything downstream of the gate is deterministic. If the image is right and the
mesh comes back wrong, that is a seed problem, not a judgement problem: rerun.

**Never skip the gate to save time.** Skipping it moves the failure to the
expensive end, which is the difference between a thirty-second regenerate and a
dead hour.

## Read this first: five things that will bite

Read [sections/03-read-this-first-five-things-that-will-bite.md](sections/03-read-this-first-five-things-that-will-bite.md) when you get there (2726 characters).

## Before the first run

| Variable | Needed by | Notes |
|---|---|---|
| `HF_TOKEN` | stages 1 and 3 | Raises the ZeroGPU quota above the signed-out floor and buys queue priority. Effectively required. |
| `CF_ACCOUNT_ID`, `CF_API_TOKEN` | stage 1 only | Cloudflare Workers AI. Preferred for images because it costs **no** ZeroGPU quota, leaving all of it for the mesh. |
| `ROBLOX_API_KEY` | stage 5 | Open Cloud key with Assets write. |
| `ROBLOX_USER_ID` or `ROBLOX_GROUP_ID` | stage 5 | Who the asset is created under. |

`gradio_client` must be installed (`pip install gradio_client`). The Blender
commands below use `"$BLENDER"`: set the `BLENDER` environment variable to your
Blender 4.x executable (or put `blender` on PATH and use that). `batch.py` finds
Blender itself from `BLENDER`, then PATH, then the standard install folders.
Your value goes in `LOCAL.md`.

## Stage by stage

Read the one you need, when you need it:

- [1-2. Concept image, then verify](sections/04-1-2-concept-image-then-verify.md) (1918 characters)
- [3. Image to 3D on Hi3DGen](sections/05-3-image-to-3d-on-hi3dgen.md) (941 characters)
- [4. Blender: decimate, unwrap, bake](sections/06-4-blender-decimate-unwrap-bake.md) (1350 characters)
- [4b. Colour. Paint it, do not project it](sections/07-4b-colour-paint-it-do-not-project-it.md) (3716 characters)
- [5b. The permanent route, verified end to end](sections/08-5b-the-permanent-route-verified-end-to-end.md) (1869 characters)
- [5 and 6. Into Studio, with no upload](sections/09-5-and-6-into-studio-with-no-upload.md) (3114 characters)

## Run a whole set

Read [sections/11-run-a-whole-set.md](sections/11-run-a-whole-set.md) when you get there (7097 characters).

## Verify before believing

```bash
"$BLENDER" --background --python scripts/verify.py
"$BLENDER" --background --python scripts/verify_texture.py
```

`verify.py` builds an 82k-triangle high-poly, runs the whole geometry stage on it,
and asserts on the outputs: the split import was detected and welded, triangle
count under budget, UVs exist, lie in range and cover enough of the texture, the
normal map is neither empty nor flat, the exported GLB re-imports at the reported
count. **19 checks.**

`verify_texture.py` uses **Suzanne**, because the test has to be able to fail: a
sphere looks the same from every side, so a view picker would score 100% while
being wrong. It renders her from a known direction as a fake concept and asks the
stage to recover that direction from silhouettes alone, then checks the colour
bake landed. **9 checks.**

**Both suites pass as of 2026-08-24.** They fail loudly rather than exiting 0 on a
broken artifact, which they have already done twice: the flat-normal-map bug in
trap 0 was found by `verify.py` on its first run, and the left/right silhouette
ambiguity by `verify_texture.py` on its first run.

**And then look at the PNG.** The verifier checks that a normal map has variation;
it cannot tell you the seams are ugly. Code exiting 0 is not the artifact being
correct.

## References

- `references/traps.md` - every failure mode found so far, symptom first
- `references/licences.md` - the licence audit, what was read and when
- `scripts/export_for_studio.py` + `scripts/serve_assets.py` + `references/studio_import.lua` - the no-upload route into Studio
- `scripts/make_paint_spec.py` - measured landmarks + palette -> a first-pass spec
- `scripts/orient_sheet.py` - the head-end gate for a whole set in one image
- `scripts/render_check.py` - six views of a textured mesh, for judging by eye
- `scripts/paint_texture.py` - the painter, and `axes_probe.py` for object-space orientation
- `references/example-pig.paint.json` - a hand-tuned spec (solid colour)
- `references/example-manifest.json` - a batch manifest to copy (`--manifest`); names, studs, prompts, optional per-asset `tris`
- `references/example-cow.paint.json` - a GENERATED spec (patterned, patch scatter)
- `scripts/pair_sheet.py` - concept next to the mesh from both sides, the 4b eye check
- `references/kiln-route.md` - HOW: the hard-surface route with Kiln, run end to end to a Roblox-ready GLB
- `scripts/kiln_to_roblox.mjs` - Kiln GLB -> Roblox: -Z front, studs, one mesh per hex-named colour, 20k tri gate
- `references/example-rifle.kiln.js` - a worked hard-surface program
- `references/hard-surface-route.md` - WHY hard surface forks off this pipeline (its Claude Design route is superseded by Kiln)
- `references/studio-wire.lua` - insert, SurfaceAppearance, CollisionFidelity

## Fallback ladder

| Tier | Route | When |
|---|---|---|
| T3 | Kiln program -> `kiln_to_roblox.mjs` -> Studio Import 3D | **Hard-surface objects.** First choice for them, not a fallback |
| T2 | This pipeline | Default for organic, and for any batch |
| T1 | Studio MCP `generate_mesh` (Cube 3D) | Space down, quota gone, or the clock beat you |
| T0 | Primitive parts assembled in code | Always works, never impressive |

Decide which tier you will drop to before you start a long batch. Deciding mid-run wastes the run.

## Quadrupeds: rig, animate, and export as a SKINNED mesh

Read [sections/12-quadrupeds-rig-animate-and-export-as-a-skinned-m.md](sections/12-quadrupeds-rig-animate-and-export-as-a-skinned-m.md) when you get there (1696 characters).

## Mesh verification scripts

| Script | Answers |
|---|---|
| `check_colours.py` | Does the colour map's ACTUAL pixels match the spec hexes? This is the gate for the linear/sRGB trap - a paint pass once shipped every map at half brightness, asking `#969BA0` and writing `#4E545A`, with no metric noticing. Sample the file, never trust the lighting |
| `check_prop.py` | What fraction of a built prop's VISIBLE surface is the thing you meant it to be |
| `landmarks.py` | Dump a mesh's landmarks with the head end STATED, not inferred |
| `zprofile.py` | Per-height slice - how wide is the mesh at each point along its length. Print the whole profile BEFORE writing a rule about its shape; three verifier rewrites came from picking an extreme instead of a landmark |
| `finish_creature.py` | Centre a creature on its own mass, export, and MEASURE the result |
