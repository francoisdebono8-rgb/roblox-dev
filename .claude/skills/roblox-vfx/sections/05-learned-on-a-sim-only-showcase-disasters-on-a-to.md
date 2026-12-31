> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

## Learned on a sim-only showcase (disasters on a toy town, MP4 rendered from the sim)

Worth knowing for any "show the effects without Studio" request.
- **`fxpolish.polish()` turns every fire-shell `lumpy_sphere` into a ForceField shell + Neon core, and the sim
  draws a big ForceField as a WHITE BLOB.** A black hole's shock shell and a meteor's fire dome both rendered as
  white ovals. For a sim-rendered video write two files: `<name>.studio.json` with the full polish (right for
  Studio) and `<name>.json` with every step except `domes()` (`smoke(ghosts(auras(craters(d))))`).
- **`TL.flash()` writes Brightness back to 0** on the grade it flashes. If the scene darkens with a grade tween
  (a storm), every flash undoes the darkness: give flashes their own `grade() | {"name": "Flash"}`.
- **A mesh's Size scales its bounding box**, so parts modelled in one shared space (a body, its jaw, its leg)
  stay aligned only if each is placed with `place(origin, centre * K)` and sized `box_of(mesh, K)`.
- **Ragdoll bodies in the sim:** three meshes per body (stand, panic, flail), swapped by Transparency. Fly the
  flail along a `path` with `spin` (deterministic, so the landing spot is known). On landing, lay it flat, emit
  dizzy stars, then swap back to the stand mesh at the landing point (a get-up).
- **Check every camera position against the scene's buildings** before stripping. Four of six first cuts had
  the lens inside a house or a roof filling the frame. A wide set (a 232-stud wave) needs the side camera
  outside its width.
- **A ground plane at y=0.03 z-fights the sim's own floor** at distance (the grass blinked in chunks). Put it at
  y=0.2 and decals at 0.3+.
- **Video:** `app.captureFrame(t, 1920, 1080, q)` POSTed to `/save` runs about 3 frames/s with the tab fronted,
  much slower in a background tab. Start the loop un-awaited in the page (progress in a window variable), wait
  on the frame count from a background shell loop, then `ffmpeg -framerate 60 -i <name>_%05d.jpg` per effect
  plus title cards, concatenated with `-c copy`. A long render can crash the tab (it did at frame 5,343 of
  5,808), so wait on a loop that flags a stall, and resume from the last frame. Retry each frame's POST: a single
  failed fetch killed the first render. Run ffmpeg from Python with `-nostdin`, `stdin=DEVNULL` and
  `capture_output=True`: with inherited handles in a background shell it crashed.
- **A small creature mesh does not scale to a giant boss.** Its 1024 texture bake went scabby and blurry at 30x.
  Build a jointed block version of the design instead, posed by forward kinematics with CFrame tweens, so
  joints can't fight a `swing`.
