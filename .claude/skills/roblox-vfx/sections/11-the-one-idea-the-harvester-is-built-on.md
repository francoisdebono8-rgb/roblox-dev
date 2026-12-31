> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

## The one idea the harvester is built on

**Do not generate particle parameters. Retrieve them.**

(For shipped, high-quality work this is superseded by the authoring route above: the sim makes
generated parameters verifiable offline, and the generated textures and meshes make every asset yours.
Retrieval stays the fast path for prototypes and placeholders.)

Generating a good emitter from a text prompt is unverifiable offline, because
nothing outside Roblox simulates a ParticleEmitter. Retrieving an effect a human
artist already tuned is trivially verifiable and immediately correct. This is the
same T1/T2 logic that makes Creator Store audio the right answer over generated
SFX.

What makes it a skill rather than copy-paste is the layer on top:

```
free VFX pack in Studio
   -> harvest.lua (explicit property walk)  -> recipe JSON (yours, portable)
   -> tune live in Studio, harvest back     -> recipe JSON (updated)
   -> emit_luau.py                          -> VFXKit ModuleScript
   -> VFXKit.build(name, part, {scale, tint, lifetime_mul, rate_mul, offset})
```

Retrieval gives you an explosion. The transform layer gives you "that explosion,
0.6 scale, tinted green, fired at this attachment on this event".

**This skill is the harvester, not the harvest.** Using free pack assets in your
own game is within the Creator Store terms. Extracting their values and
redistributing them as your own pack is a different act, and the textures are
unambiguously someone else's work. So the skill contains the tooling and each
user builds their own library from packs in their own account.

---
