> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

## Learned building 100 anime-style moves (2026-10-27 to 10-29)

Silent failures: each looked fine in one place and broke in another.
- **A CFrame tween turns the SHORT way round** (sim slerp = TweenService), so a
  260 deg spin turns -100 deg and a 720 deg spin does not turn at all. Spin with
  `{"do":"spin", target, axis:"X|Y|Z", rate:deg/s, time}`; it layers over a tween
  or path on the same part. `fxmore.circle()` uses it now.
- **Preload SurfaceAppearance maps BY ID.** `PreloadAsync` on the instance did not
  fetch the ColorMap: a crater plane drew as a solid tinted square until the map
  streamed in. The kit's `M.preload` now asks for every map and MeshId string too.
- **A fresh upload can say "Asset content representation is being generated" for
  30+ min, and Studio keeps that failure for the session.** Generation seems to
  start on the first request. Save, restart the window, run again.
- **Additive white stacks to a blown-out disc on a BIG orb** (a 5-stud spinning orb, a
  16-stud spirit orb). Size the core glow down, colour the swirls (no white start),
  and use a non-Neon body under a spinning textured shell.
- **A thin textured crescent band vanishes;** a wave wants a real crescent-moon mesh
  in Neon (`crescent_wall` in `sim/mesh/make_meshes.py`).
- **Frame strips must preload meshes**: a mesh was fetched only when its part first
  showed, asynchronously, so a synchronous strip never drew a NEW mesh. `index.html`
  now fetches every MeshId on load. `app.ready()` returns a Promise: await it.
- **Fit the camera to the WHOLE action**: half the sim fixes were framing (caster
  cropped at the edge, a blade poking into the lens, a camera inside a domain
  sphere). Check the first and last frame of every camera cut.
- **Luau allows 200 locals per function**: a kit with ~200 instances (a part-built shrine, a giant
  spirit armour) failed to compile. `studio_kit.js` now keeps template instances in a table (`I[n]`).
- **An emitter under an Attachment ignores its Shape**: a Box aura or an Inward sphere of motes all
  spawn at ONE point (an aura's flames were born inside the caster's torso; a "storm" of cut sprites
  became starbursts). Shaped emitters go straight under the Part.
- **Impact frames** (anime white/black flash with silhouettes): Neon dome + floor + Highlights on caster and
  target. A Highlight on a mesh does NOT fill seen from inside it, and Highlights switch a frame before a
  part shows. A two-tone silhouette impact frame on an extreme close-up draws one giant blob: on a
  close-up use solid colour frames. Measured: impact frames in 4 of 4 ultimates and 0 of 9 ordinary moves.
- Sim/kit actions for the set-piece layer: `{"do":"fov", by, i, o}` (FOV punch), `{"do":"overlay", kind:"lines"|"bars"}`
  (ScreenGui focus lines / letterbox), `{"do":"bloom"}`; Highlight Adornee "Foe" = the target (h.target);
  shake + FOV go through one camera driver that removes last frame's offset (an earlier shake drifted).
- Anchored ropes (tendrils, whips) are NOT path+lag (that slides like a serpent): pin the root and
  animate the rope's points as their own paths.
- Two stacked greyscale CCs inverted chroma in the sim (saturation summed past -1); clamped now.
- **A camera CUT during a running camera tween is lost in Roblox** (the tween keeps writing CFrame until it
  ends; the sim cancelled it): kits now cancel the running camera tween on every camera event.
- Frame review: `sim/snap.js` (`eval(await (await fetch('snap.js')).text()); await snap(file, name, times)`).
- `{"do":"timescale"}` sets every emitter's TimeScale; 0 = time stop, live particles hang, and particles
  Emit()ted while frozen are born frozen, so a frozen FLARE hangs as a white blob: emit only sparks/bursts
  in stopped time, or `clear` the flare. Also `{"do":"target","hide"}`; actor `model` = another rig or
  `"@target"` (a copy of the real target, joints driven, real clothes); key `move` (Motor6D.Transform with
  a translation: limbs float off their joints), `scale` (Model:ScaleTo per frame, re-read C0/C1/Size
  after), `fade` (LocalTransparencyModifier).
- `Enum.EasingStyle["Constant"]` errors in Roblox: the kit's easeV treats Constant as a step key and falls
  back on unknown styles.
- Close-ups must allow for the rig's props: a hat or a 6.8-stud cloak fills a 3-stud close-up; keep end
  shots at 4-5 studs and look away from the sun. Sim-snap every opener: a 2-3 stud close-up at
  FORM/CHANT/POINT puts the lens inside the caster.
- Linger smoke from a slam at the target drifts over end close-ups: cut `linger` on non-ultimates.
- A DARK aura must not glow: an additive glow layer over black flames reads as red candy floss. Give a dark
  aura LightEmission 0, so the envelope is a non-additive black haze.
- A Neon core inside an energy dome must take the dome's most SATURATED colour. A pale mix blooms to white
  on every dome; `"noCore": True` drops it for a black dome or a self-lit body.
- The sim renders ForceField material as additive white glare whatever its colour. Judge ForceField domes
  in Studio only. In Studio a ForceField dome shows its colour only when the colour is SATURATED: a pale
  tint draws as clear glass with a white rim, dark crimson reads as a real shell. The polish pass gives the
  shell the most saturated colour.
- A Ball part's inside is culled. For a sky you stand inside, use a mesh sphere in Neon: self-lit, so the
  inside faces read even though their normals point away.
- A world gone dark makes a darkness move unreadable. Make the WORLD pale and colourless and let the
  darkness be the black.
- A split-the-sky shot needs a DENSE cloud deck (~100 puffs, 9-15 studs). Thirty scattered puffs read as
  nothing torn.
- A Neon mesh carrying a soft-glow SurfaceAppearance reads as a blob. A plain Neon mesh shows its silhouette.
- A `path` step rebuilds the part's rotation from its travel direction every frame and keeps only its
  `offset`: a tilt set on the starting CFrame is thrown away. Put the tilt in `offset` (a shuriken volley
  flew edge-on, a dark sliver, until it was).
- Streak particles on a SPINNING part come out as vertical "rain" sticks in Studio. Put the streak on a
  Trail on a separate carrier part that rides the same path without spinning.
- A creature summon in Neon with a big flame emitter on it reads as a yellow cloud. Plain Neon, a small
  emitter, and a REAL mesh of that creature (a dog mesh standing in for a fox read as a blob; a modelled
  fox with tall ears read at once).
- A SurfaceAppearance can only be parented to a MeshPart: on a plain Part Studio refuses the whole kit.
  Use a MeshPart (a cube mesh) for a textured slab. The Lune build_check catches it (it stubs
  CreateMeshPartAsync), and so does `sim/tools/sa_parent_check.py`.
- A SurfaceAppearance texture can draw untextured (pale) for ~1 s the first time its part shows, even after
  a warm play. Draw the part from t=0 somewhere hidden (under the floor) so the texture is in before its beat.

Character moves (caster animation) in the sim and `studio_kit.js`: `def.rig` keys
drive the real caster's Motor6Ds; `def.actors` = runtime clones of the caster (shadow
clones); key `stretch: {RightArm: k | [k, width]}` lengthens/thickens a limb with
the joint end held (exact in Lune); `{"do":"ghost", parts, keep}` = afterimages of
chosen parts; a Highlight with Adornee "Dummy" wraps the caster; `{"do":"face"}`
calls `h.setFace`; `{"do":"hit", damage, knock, reaction, stun, time, ultimate}` goes
to the game's hit system (knock = a deterministic displacement, so effects can be
placed where the target WILL be).
