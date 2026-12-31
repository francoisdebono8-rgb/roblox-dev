> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

## Measured in Roblox Studio (2026-10-27): the sim is calibrated to these

The sim was compared against real Studio frames for three hard effects (a water-dragon spell, a
phoenix dive, Crimson Detonation) and fixed until it predicted Studio. Trust these over any earlier note:

- **ParticleEmitter Size = HALF the drawn width** (Size 4 draws 8 studs). The sim
  draws 2 x Size; builders author the width they want to SEE and
  `effects/roblox_units.py` halves Size on write (`sizeConvention: "roblox"`). A
  builder that writes JSON itself must call `to_roblox_units()`.
- **SurfaceAppearance emissive saturates and never blooms**: white-hot comes from
  Neon or LightEmission particles, never from mesh emissive. Emission colour is
  surface colour x EmissiveTint. Unlit surfaces go much darker at night, so give
  night smoke more emissive.
- **PointLights light surfaces in Roblox, not in the sim**: fade them out, or they
  paint bands on nearby meshes.
- **No solid-core texture on a huge plane** (it becomes a solid disc): `glow_falloff`.
- **Preload every template at join**, not right before play.
- **Mesh upload route: OBJ -> FBX turns meshes 180 deg about Y.** Open Cloud rejects
  .obj, and the obvious Blender conversion (import -Z forward / Y up, export -Z / Y)
  lands OBJ -Z on Roblox +Z, so every mesh came in backwards (the phoenix flew
  tail-first; the dragon led horns-first). Use `sim/mesh/obj_to_fbx.py`, which adds a
  half turn before export. Symmetric meshes hide this, so check orientation with an
  asymmetric one (red block at -Z, blue at +Z).
- **To verify a change in Studio**, export the same JSON as a kit (`sim/studio_kit.js`), capture Studio
  at the same times, and lay the frames side by side: old sim | sim | Studio.
