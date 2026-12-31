> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

## The verify loop

Nothing offline simulates particles, so the gate is Studio itself, in **edit
mode** (no Play required, confirmed working).

**Phase-frozen capture is the technique that makes this practical.** A burst
lasts under a second, so a screenshot is a coin flip. Instead: emit, `task.wait`
the exact age you want to inspect, then set `TimeScale = 0` on every emitter.
The simulation freezes and stays frozen until you set it back to 1, so the
capture lands on the phase you asked for, every time.

```lua
for _, e in ipairs(handle.emitters) do e.TimeScale = 1; e:Clear() end
handle.emit(1.0)
task.wait(0.22)                       -- the phase you want to judge
for _, e in ipairs(handle.emitters) do e.TimeScale = 0 end
-- now capture_screenshot
```

Sample at least an early phase (is the flash reading), a mid phase (is the shape
right) and a late phase (does it have a tail, or does it just stop).

**The contact sheet ranks candidates. Your eye decides.** No metric in
`verify_vfx.py` judges whether an effect looks good, and none can. What it
catches is the class of defect a still cannot show you: truncated property sets,
emitters transparent for their whole life, burst layers that stream, texture
paths that render as nothing, sequences that do not span t=0..1, portability
flags that contradict the texture refs.

On harvested recipes it also raises two **warnings that are a work queue, not
defects**: layers whose emit mode was inferred rather than recorded, and layers
the source pack had parented somewhere they could not render. Both are things
only a human can settle.

```bash
python scripts/verify_vfx.py --lib DIR --quiet     # your harvested library
python scripts/verify_vfx.py work/harvested/SomePack.json   # one file
python scripts/verify_vfx.py --self-test  # prove the checks can fail (10/10, no library needed)
```

---
