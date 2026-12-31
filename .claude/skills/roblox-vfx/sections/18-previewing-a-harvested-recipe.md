> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

## Previewing a harvested recipe

The loop for judging one recipe out of a library. Everything here is measured;
the traps referenced are the numbered ones above.

1. **Sink up, payload assembled.** The sink also serves payloads over localhost.

   ```bash
   python scripts/recipe_server.py --out "<lib>/harvested"
   ```

   ```bash
   python scripts/payload.py build --recipe "<lib>/recipes/X.json" --target "Workspace.__VFXTarget" --out work/b.lua
   ```

2. **Stage a target RELATIVE TO THE CAMERA.** Setting `CurrentCamera.CFrame` in
   edit mode does not stick (trap 14). Read the camera, then place the part at
   `cf.Position + cf.LookVector * d`. The target must be a `BasePart` (trap 3).
   Put a mid-grey backdrop behind it but keep some sky or ground in frame, or the
   capture fails on the solid-colour bug (trap 5).

3. **Run it via `loadstring`,** not by pasting:

   ```lua
   local fn = loadstring(game:GetService("HttpService"):GetAsync("http://127.0.0.1:48752/payload/b.lua"))
   return fn()
   ```

4. **Emit, then phase-freeze, then capture.** Use the emit count the recipe
   carries, not a number you invented:

   ```lua
   for _, e in ipairs(emitters) do e.TimeScale = 1; e:Clear() end
   for _, e in ipairs(emitters) do e:Emit(e:GetAttribute("EmitCount") or 20) end
   task.wait(0.22)                                   -- the phase you want
   for _, e in ipairs(emitters) do e.TimeScale = 0 end
   ```

   Sample early / mid / late. Maximise and foreground the Studio window first
   (trap 5) — `IsIconic == false` is not enough.

**What you are looking for, beyond "does it look nice":**

- **Is the emit count sane?** Almost every harvested recipe is `emit-inferred`:
  the pack recorded no burst window, so the count is a guess from `Rate * 0.1`
  with `harvested_rate` kept beside it. A faithful recipe with an invented count
  can be five times too dense and still pass every check. **This is the single
  most likely reason a harvested effect looks wrong**, and only your eye finds it.
- **Does it read against BOTH a light and a dark surface?** (trap 8)
- **Does it stop?** A burst layer with `Rate > 0` streams forever (trap 7).

Fix by editing the recipe JSON and rebuilding — the JSON is the source of truth,
and `emit_luau.py` reads the same files, so what you tuned and what ships cannot
disagree.
