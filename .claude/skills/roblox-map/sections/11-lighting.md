> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

## Lighting

`scripts/lighting.py` - five presets, applied as generated Luau. A theme's own
`lighting` block is layered on top.

```bash
python scripts/lighting.py --list
python scripts/lighting.py golden_hour --theme sky_citadel -o lighting.lua
```

| Preset | Use |
|---|---|
| `stylised_day` | bright cartoon outdoors, the default |
| `golden_hour` | low warm sun, long shadows - the thumbnail preset |
| `flat_cartoon` | unshaded retro. Needs `CastShadow` off on every part |
| `overcast` | neutral and unflattering, for judging form not mood |
| `moonlit` | cold night. Needs light sources IN the map or it is just dark |

**Measured the hard way:**

1. **Atmosphere does nothing without a Sky.** Roblox requires at least one
   `Sky` in Lighting for Atmosphere to affect the scene. Every preset carries one.
2. **`Lighting.Technology` cannot be set OR READ from plugin context** -
   "lacking capability RobloxScript". Everything else writes fine. Each property
   is wrapped in its own pcall and the applier reports what it could not set.
   Set Technology by hand; without `Future` the scene renders noticeably flatter.
3. **Roblox Atmosphere is far stronger than a palette suggests.** Density 0.36
   with Haze 1.7, derived from a sky colour, turned a 300-stud map into a blue
   fog bank. Outdoor presets sit at 0.08-0.15.
4. **A saturated `ColorCorrection.TintColor` multiplies the whole frame** and
   must stay near-white unless a strong grade is the actual intent.
5. **`ColorShift_Top` is ADDITIVE, not a tint.** Set to a near-white
   (255,244,224) it bleached a whole test scene pale icy blue. Working values
   are around (12,10,6) to (18,14,8).
6. **Blue ambient times blue albedo compounds.** With a blue-tinted
   OutdoorAmbient, blue-grey stone in shade rendered as saturated navy. Keep
   ambient near-neutral and let the surface colour carry the hue.
7. **Clear the place's OWN instances by CLASS, not by name.** Roblox places ship
   with their own `Sky`, `Atmosphere`, `Bloom`, `SunRays` and `DepthOfField`; an
   applier that only deletes what it named itself leaves two of each, fighting.

```lua
for _, c in ipairs(Lighting:GetChildren()) do
    if c:IsA("Sky") or c:IsA("Atmosphere") or c:IsA("PostEffect") then c:Destroy() end
end
```

Change one lighting value at a time and compare; do not hand a feedback loop a
knob you have not measured the response of. `ExposureCompensation` is the dial
worth knowing beyond the presets: a negative value with a raised `Brightness`
gives the "crispy" look developers use to kill neon glare.

`scripts/luau/ambient.lua` is installed by the builder: slow, small motion on
tagged instances. **TweenService cannot tween a Model** - only its PrimaryPart
moves; weld to the PrimaryPart or tween a CFrameValue and `PivotTo`.

---
