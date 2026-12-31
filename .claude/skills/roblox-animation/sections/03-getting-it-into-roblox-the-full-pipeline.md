> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

## Getting it into Roblox — the full pipeline

Verified end to end, and it needs **no upload**.

```bash
# 1. author + preview until it reads right   ("preview": true)
blender --background <rig>.blend --enable-autoexec --python scripts/anim_render.py -- spec.json out/

# 2. generate the Studio builder for one or many specs
python scripts/to_roblox.py kick.json punch.json wave.json > build.lua
```

2b. **Prove the export before Studio:** `blender --background <rig>.blend --enable-autoexec --python scripts/rbx_axis_check.py -- spec.json --mid`.
   It compares every keyed part's full rotation between the render and the Roblox CFrame chain (traps 35-37).
   `to_roblox.py --folder ReplicatedStorage.X.Y --no-verify` emits a yield-free builder that returns a summary; spec `markers` become KeyframeMarkers.

3. Paste `build.lua` into `execute_luau`. It creates
   `ReplicatedStorage.CustomAnims` with one `KeyframeSequence` per spec, replacing
   any of the same name, then **verifies each one loads at its authored duration**
   and prints a report. Anything other than the durations you authored is a
   failure — do not move on.

4. Copy `references/studio-binder.lua` into a LocalScript under
   `StarterPlayer.StarterPlayerScripts`, edit its `BINDS` table, and you have
   key-triggered animations on the player's character (with respawn handling) and
   optionally mirrored onto a dummy.

Spec fields the exporter reads: `rbx_name` (Studio name), `priority` (default
`Action`, which overrides the stock walk/idle), `loop`.

**No upload:** `KeyframeSequenceProvider:RegisterKeyframeSequence(seq)` returns a
ContentId you assign straight to `Animation.AnimationId`. It needs only the
Animation capability, so a LocalScript can call it at runtime — no asset upload,
no moderation, no account. Only the **bare** string works (`hash://` and
`rbxasset://` both fail). Those ids are **session-local**: fine for testing, but
publishing needs real uploaded asset IDs. **`scripts/upload_animation.py` does that
headless** (2026-10-08): dump the KeyframeSequences from Studio, rebuild each as a
real .rbxm with Rojo, upload as Open Cloud assetType `Animation`, poll, and emit
`apply_ids.luau`, which sets an `AnimationId` attribute on each sequence. Verified
lossless (80/80 poses + markers) and playable on a character, with no
right-click "Save to Roblox" by hand.

Things that will catch you (details in traps 29–34):

- Modern rigs may carry **`AnimationConstraint`**, not `Motor6D` — 15 of them and
  zero Motor6D. Animations still bind by part name and play unchanged.
- `Enum.PoseEasingStyle` has **no `Quad`** — Linear/Constant/Cubic/Elastic/Bounce.
- You **cannot** preview a pose by writing `.Transform` in edit mode; that is the
  animation channel and only the Animator applies it. Verify the axis map by
  forward kinematics through the attachments instead.
- Studio tooling has blind spots: `capture_screenshot` fails while a script tab is
  showing rather than the 3D viewport, and play-mode output may be unreachable —
  so make the runtime script **diagnose itself on screen**, as the binder does.

Coordinate systems differ: **Roblox is +Y up / −Z forward, Blender is +Z up / −Y
forward.**
