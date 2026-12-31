> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

## Read this first: fifteen things that will bite

**1. The MCP's generic property reader sees 18% of a ParticleEmitter.**
`get_instance_properties` and `get_class_info` both return the same nine-field
generic view: `Size`, `Rotation`, `Transparency`, `Color`, `Enabled`,
`Brightness`, Name/ClassName/Parent. **Missing: `Rate`, `Lifetime`, `Speed`,
`SpreadAngle`, `Drag`, `Acceleration`, `Texture`, `LightEmission`,
`EmissionDirection`, `Shape`, `ZOffset`, `Squash`, `FlipbookMode`,
`LockedToPart`** and more. Measured: 6 of 31 real properties. Harvest through
those tools and every recipe looks populated and is three quarters empty,
silently. **Always harvest with `execute_luau` and an explicit property walk**
(`scripts/luau/harvest.lua`). `verify_vfx.py` fails a recipe with a short
property set for exactly this reason.

**2. FIVE stock particle textures exist, and one obvious-looking path is a
trap.** This said "only three" until a real pack was harvested. The first pass
only probed `textures/particles/*.dds` and never looked in `textures/` itself,
so two live paths were being hard-failed as nonexistent. Measured by rendering
each one:

| Path | Looks like | Good for |
|---|---|---|
| `textures/particles/sparkles_main.dds` | soft 8-point star | embers, motes, magic |
| `textures/particles/fire_main.dds` | noisy orange flame | fire bodies, explosions |
| `textures/particles/smoke_main.dds` | soft round puff | smoke, dust, glow cores, auras |
| `textures/explosion.png` | puffy lit explosion cloud | blasts, impacts, cartoon fire |
| `textures/sparkle.png` | hard 8-point star, dark rim | sharp sparks, hit flashes |

**`rbxasset://textures/smoke.png` renders NOTHING** — and Roblox's own
"Particle Effects" pack (`228304820`) ships a Smoke layer pointing straight at
it. A first-party pack contains a permanently invisible emitter. So do
`textures/fire.png` and `textures/particle.png`. Everything under
`textures/particles/` other than the three above (`explosion01_*`,
`light_diffuse`, `smoke_dust`, `burst`, `slash`, `glow`, `star`,
`sparkles_bright`) is also dead.

A wrong texture path is an invisible emitter, not an exception. `verify_vfx.py`
names the three measured-dead paths explicitly rather than reporting them as
generic unknowns, because "not in the stock set" reads like a false positive
when the path came out of a Roblox pack.

**3. An Attachment under a Model or Folder has no world position.** Build targets
must be a `BasePart`. Parent an Attachment anywhere else and the emitters build
silently at the world origin: the effect "works", it is just nowhere near the
thing it belongs to. `VFXKit.build` asserts on this.

**4. A Sphere-shaped emitter on an Attachment spawns from a near-unit volume.**
There is no emitter-size property. On a character that means every particle is
born *inside* the torso and is occluded by it. To surround a character the
particles must either be big enough to overlap the silhouette or be given enough
outward speed to escape it. Use both for an aura.

**5. `capture_screenshot` needs the Studio window FOREGROUNDED, not merely
un-minimised.** A minimised window fails with *"Ensure the Studio viewport is
visible... Known Roblox bug: capture may fail if viewport renders a solid
color."* The message blames the viewport colour. It cost three wrong hypotheses
(backdrop size, `TimeScale`, an over-bright PointLight) before checking
`IsIconic`.

`IsIconic == false` is **not sufficient** — a restored-but-background window
still times out. What reliably works is maximise plus foreground:

```powershell
[W]::ShowWindow($h, 3)          # SW_MAXIMIZE
[W]::SetForegroundWindow($h)
```

The solid-colour failure is real too, so keep some sky or ground in frame rather
than filling it with one flat backdrop.

**6. `execute_luau` silently drops EVERY print if the script yields at all.**
Not just prints after a trailing wait: a script whose *first* statement is a
yielding call (`InsertService:LoadAsset`, `GetKeyframeSequenceAsync`) returns
`success: true` with an EMPTY output array, losing prints that ran long before
the return. "Keep the waits short" does not help when the yield is the work.

The fix is to stop using the return channel for anything that yields: do the
work in `task.spawn`, write progress into a `StringValue`, and read it back in a
**second** `execute_luau` call.

```lua
local sv = Instance.new("StringValue"); sv.Name = "__probe"; sv.Parent = game.ReplicatedStorage
task.spawn(function()
    ...                       -- yields freely
    sv.Value = "DONE :: " .. result
end)
return "spawned"              -- returns immediately, output intact
```

Because it is written on every iteration it also survives a script that dies
half way, which a print does not.

**7. A burst layer with `Rate > 0` bursts AND streams forever.** The commonest
authoring slip, and it reads as "the effect never stops". `VFXKit.build` forces
`Rate = 0` on any layer whose emit mode is `burst`, and the verifier fails it.

**8. Dark smoke on a dark backdrop is invisible, and that is a staging artifact,
not a bug in the effect.** Judge every effect over BOTH a light and a dark
surface before changing a value. A smoke layer was nearly deleted as "not
working" when it was reading perfectly well against the ground.

**9. Real packs parent emitters straight to a Model, where they render
nothing.** Measured on Roblox's own `228304820`: `Model 'Particles'` with three
ParticleEmitters as direct children — no Attachment, no BasePart anywhere. A
ParticleEmitter under a Model has no world position and does not draw at all.
The pack is a *bag of parts* meant to be dragged onto something, not a working
effect. So **an inserted pack looking dead in the viewport tells you nothing
about the recipes inside it**; harvest first and judge after the rebuild.
`harvest.lua` records `parent_class` and `renders_in_place: false`, and the
verifier warns rather than fails, because the values are perfectly good.

**10. Setting `CurrentCamera.CFrame` in edit mode does not stick.** Studio's own
camera controller overwrites it between `execute_luau` calls, so a rig staged at
a fixed world position is often out of frame by the time you capture. Do the
opposite: read `CurrentCamera.CFrame`, then place the rig at
`cf.Position + cf.LookVector * d` and spread it along `cf.RightVector`. Screen
order is then left-to-right in the order you place, which is what makes a
labelled contact sheet trustworthy.

---

**11. `GetFullName()` IS NOT UNIQUE, and using it as a grouping key loses
recipes silently.** Ten sibling Parts all called `Part` under one Folder return
the *same* string. Keying groups on it merges unrelated effects into one giant
recipe AND makes them overwrite each other on write. Measured on a real place:
**366 of 583 recipes vanished**, and what survived included 40- and 55-layer
"effects". Key groups on the **instance itself**, then disambiguate the recorded
path with a `#n` suffix. The sink refuses to overwrite a file whose
`source_path` differs, as a second line of defence.

**12. `PostAsync` refuses a large body, and the fallback print is invisible.** A
1447-recipe pack encodes to ~2MB and the POST throws. The `pcall` catches it,
the code falls back to chunked printing — and if the harvest is running inside
`task.spawn` (which it must be, see trap 6) those prints are dropped too. The
pack reported *"harvested 1447"* and wrote **nothing**. Post in batches of ~40,
and **return the count that reached disk, never the count that was scanned.** A
harvester that reports what it walked rather than what it saved is lying by
construction.

**13. Most pack containers are named `Part`, `Model` or a number.** 61% of
emitters in a real 3100-emitter place. Naming recipes after the nearest
container yields hundreds of files called `Part.json` — complete, verified, and
impossible to search, which is the same as not having harvested it. Climb past
generic names to the nearest ancestor a human actually named, but **never as far
as the harvest root** or the whole pack collapses into one recipe.

**14. Half of what is sold as a "VFX pack" is a TEXTURE LIBRARY.** Shape:
`Part '78'` -> `Attachment` -> `ParticleEmitter 'Images/Lightning'`, one emitter
each, hundreds of them. Single-layer recipes are **correct** here, not a grouping
bug — and the only human-meaningful name is on the **layer**, not the container.
So when the container name is junk and the recipe has one layer, name it from the
layer (`Images/Lightning` -> `Lightning`); when the layer is called `Texture`
too, fall back to the texture asset id, which is at least unique and matches back
to the image. That turned 1660 unfindable files into 1124 human-named ones.


**15. A harvested effect is tuned for the stage it was harvested against, and
`LightEmission = 1` is the trap.** It makes a ParticleEmitter quad ADDITIVE: it
adds to what is behind it instead of covering it. Most packs are shot against a
dark stage, where that reads as glow. Put the same effect over a pale
environment - white stone, snow, an overcast sky - and every quad saturates to
flat white across its whole area the moment it is drawn, because the background
already sits near the top of the range.

Measured in a pale arena map: a finisher hit put **44% of the frame at full
saturation** for a fifth of a second, blanking both fighters at the exact
instant the player needed to see the hit. Two obvious fixes did nothing, and
both were the wrong shape of fix:

| change | frame fully saturated |
|---|---|
| as harvested | 44.1% |
| flash + core quads cut 2.7x | 44.1% |
| spark count 44 -> 24, sizes cut | ~40% |
| pulse lights 9/14 -> 3.0/4.5, ranges halved | 32.5% |
| **`LightEmission` 1 -> 0.35-0.55** | **15.4%** |

Shrinking the quads could not help, because **the saturated area is set by
coverage, not by any single quad's size** - and coverage barely changed.

Two rules fall out of this:

- **Judge a wash by what it is washing.** A floor going evenly white with its
  texture gone is a light or a blend mode. A burst of quads is not even: it has
  edges and spikes. Look at the peak frame at full resolution before changing a
  number, and measure saturation (`fraction of pixels > 250`) rather than
  eyeballing brightness - a pale arena reads as 4% at rest and 44% at peak, and
  the difference between those two is the whole diagnosis.
- **Check the pulse lights against the constant ones in the same file.** One
  build shipped pulse peaks of 9 and 14 alongside constant glows of 2.2 and 3.0. That
  gap was not a decision, it came straight from the harvest. Anything above about
  4 will wash a pale scene on its own.

**16. A harvested LAYER OFFSET can be structure, and the engine scales it.**
Every layer records where its emitter's attachment sat in the pack. For most
packs that is zero or a small tuning nudge; for a BEAM pack it is the far end of
the beam. `Lava-01` layer `#1` (FireSpecs1) sits 6.25 studs out, and
`Lighting-01`'s `Lightning` layer hangs 9.9 up. The engine multiplies layer
offsets by the element's `scale`, so at depth-4 scales the embers of every fire
stream landed **15-27 studs from their own effect** - a detached clump of specks
floating over the caster, which reads as a separate bug and is not.

Two ways out, both used: select a zero-offset twin where the pack has one
(`Lava-01` `#6` is `#1` with offset 0, byte for byte), or set **`centred: true`**
on the recipe element, which builds every layer on its anchor and ignores the
harvested positions. It is opt-in, so existing compositions are unchanged. Worth
writing a small checker that fails on any selected layer more than 0.05 studs off
its anchor, for any composition set that selects layers by hand.

**17. A ring costs `segments` Neon parts, so size its segments by RADIUS.** Rings
are built as a loop of parts, not one mesh. Setting segments by
depth gave a 1.6-stud heal ring the same 66 parts as a 15-stud
shockwave; a regeneration heal that spawned a fresh ring set every beat built
2473 instances for one cast. `24 + 2.4 * radius` (capped at 64) stays smooth at
every size, and a repeating ring should be RE-CUED (show / radius / fade on the
same id) rather than rebuilt - the timeline drops finished tracks, so a later
cue takes over cleanly as long as two uses of one ring do not overlap.

**18. A composition that draws its effect with Parts is not using this skill.**
The engine CAN build Neon rings, part groups and part-segment bolts, and it is
tempting to build the "structure" of an effect (shock rings, pillars, sigils,
bolts, walls) that way and only sprinkle harvested emitters on top. That is
generating, not retrieving. One large effect set did it: 12 of 1813 library
recipes used, 1,696 part-built elements, and all of it was rejected on review. The
rebuild found a harvested effect for every one of those roles once someone
actually looked (flat shockwave textures, magic circles, tornado loops, frost
shells, aura rigs, beam ribbons, toon bolt sprites). Rules that fell out:

- **Survey before you build**: list the library's effects by pack and name
  (index.json is keyed by FILENAME - joining on the display name drops whole
  packs), audition candidates per role side by side, normalised to one size
  (packs are authored from dot-sized to 35 studs), and write the choice down as
  a role map in data.
- **Audit a candidate at SEVERAL phases.** Realistic-Explosion-01 is a white
  flash for three frames and an orange fireball after; judged at 0.3s it went
  into every element's release, and put fireballs over water auras.
- **A harvested floor wave is a FILLED disc**, where a ring was an outline:
  the same radius covers several times the screen. Size them ~1.3r, not 2r.
- **Count, and gate**: harvested elements vs parts per effect; fail the build
  on any visible part that is not an invisible carrier or a copy of the character.

**20. A tint cannot recolour a texture that carries its own colour.** Tint
multiplies the Color property; the texture multiplies after it. WaterBurst's
`ToonLiquidColor` sheet is baked blue, so "gold honey" rendered murky green and
"pink cake" stayed blue, while its grey `ToonLiquidAlpha` twin tinted perfectly.
A layer whose harvested Color is BLACK (Portal-01's `Portal`) cannot be tinted
at all. Measure each kept layer's texture (the `.cache/tex` PNG) before choosing
a tint, and keep only the grey layers of anything you recolour.

**19. A Roblox script Source must be under 200,000 characters.** Assigning a
longer string throws `Unable to assign property Source`. A shipped effect set
with many harvested recipes crosses that fast (54 recipes: 356K). Split data into
child ModuleScripts holding JSON strings and decode them lazily.

### Element kinds (engine.lua)

| kind / field | What |
|---|---|
| `beam` | one harvested **Beam layer** (`recipe`, `layer`) wired between `from`/`to` anchors (+offsets) or moving parts (`parent`/`to_parent`); `width_mul`, `tint`. Before this no harvested Beam could be used at all. |
| Beam layers **inside** a recipe | wired automatically from the `endpoints` offsets the harvester recorded (aura rigs: floor emitter + rising beams). |
| `chain` | one harvested recipe strung at `points` hosts between two anchors, `jitter` - a line drawn by the harvest's own effects (lightning bolts). |
| `centred` | recipe field: build every layer ON its anchor, ignoring harvested layer offsets (trap 16). |
| `rate_mul`, `rate_cap` | stream a harvested effect at a multiple of its OWN pack rate (`harvested_rate` survives a burst harvest), capped. |

---
